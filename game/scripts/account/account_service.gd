class_name AccountService
extends Node
## T-454: server side of the Supabase account (CONTA_LOJA E2, part 1). Checks the player's access token and loads
## the account: srv_ensure_profile -> srv_get_account -> player_saves. Saves go back with srv_put_save.
## Everything is asynchronous (HttpQueue): login()/put_save() return at once and call `done` later.
## login() result: {"ok": true, "user_id", "anonymous", "account": {...srv_get_account...}, "save": {rev, profile}}
##              or {"ok": false, "error": "<code>"} (JwtVerifier codes, keys_unavailable, no_profile, account_banned...).

const JWKS_REFRESH_S: float = 600.0       # public keys are re-read every 10 min (Supabase key rotation)
const JWKS_RETRY_S: float = 30.0          # unknown kid / failed fetch: at most one new fetch per 30 s

var cfg: AccountConfig
var http: HttpQueue
var api: SupabaseApi
var verifier := JwtVerifier.new()
## Clock in unix seconds (tests replace it).
var now_unix: Callable = func() -> float: return Time.get_unix_time_from_system()

var _jwks_loading: bool = false
var _jwks_at: float = -1.0e9             # last fetch attempt (unix s)
var _jwks_ok_at: float = -1.0e9          # last successful fetch
var _waiting: Array[Callable] = []       # logins waiting for the keys: Callable(ready: bool)


func setup(cfg_: AccountConfig, http_: HttpQueue = null) -> void:
	cfg = cfg_
	http = http_ if http_ != null else HttpQueue.new()
	if http.get_parent() == null:
		http.name = "AccountHttp"
		add_child(http)
	api = SupabaseApi.new(cfg, http)
	verifier.issuer = cfg.issuer()


## Loads the public keys right away (the first login does not wait for them).
func start() -> void:
	if cfg.verify_mode == "jwks":
		refresh_keys()


func _process(_delta: float) -> void:
	if cfg != null and cfg.verify_mode == "jwks" and not _jwks_loading and now_unix.call() - _jwks_ok_at > JWKS_REFRESH_S \
			and now_unix.call() - _jwks_at > JWKS_RETRY_S:
		refresh_keys()


func refresh_keys() -> void:
	if _jwks_loading:
		return
	_jwks_loading = true
	_jwks_at = now_unix.call()
	api.get_jwks(_on_jwks)


func _on_jwks(r: Dictionary) -> void:
	_jwks_loading = false
	var n: int = 0
	if bool(r["ok"]):
		var before: Dictionary = verifier.keys
		n = verifier.load_jwks(r["json"])
		if n == 0:
			verifier.keys = before                  # an empty/odd answer never wipes keys that worked
	if n > 0:
		_jwks_ok_at = now_unix.call()
		print("[servidor] conta: %d chave(s) publica(s) do Supabase carregada(s)" % n)
	else:
		push_warning("conta: nao consegui ler as chaves publicas do Supabase (%s)" % String(r["error"]))
	var waiting: Array[Callable] = _waiting
	_waiting = []
	for w in waiting:
		w.call(verifier.has_keys())


# ---------------------------------------------------------------- login

func login(access_token: String, done: Callable) -> void:
	if cfg.verify_mode == "remote":
		api.get_user(access_token, func(r: Dictionary) -> void: _on_remote_user(r, done))
		return
	_verify_local(access_token, done, true)


func _verify_local(token: String, done: Callable, may_refresh: bool) -> void:
	if not verifier.has_keys():
		if not may_refresh:
			done.call(_fail("keys_unavailable"))
			return
		_waiting.append(func(_ok: bool) -> void: _verify_local(token, done, false))
		if not _jwks_loading:
			refresh_keys()
		return
	var v: Dictionary = verifier.verify(token, now_unix.call())
	if not bool(v["ok"]) and String(v["error"]) == "unknown_kid" and may_refresh \
			and now_unix.call() - _jwks_at > JWKS_RETRY_S:
		_waiting.append(func(_ok: bool) -> void: _verify_local(token, done, false))   # key rotated: read again once
		refresh_keys()
		return
	if not bool(v["ok"]):
		done.call(v)
		return
	var claims: Dictionary = v["claims"]
	_load_account(String(claims["sub"]), bool(claims.get("is_anonymous", false)), done)


func _on_remote_user(r: Dictionary, done: Callable) -> void:
	var u: Variant = r["json"]
	if not bool(r["ok"]) or not (u is Dictionary):
		done.call(_fail("bad_token" if int(r["code"]) in [401, 403] else "auth_unreachable"))
		return
	var id: String = String((u as Dictionary).get("id", ""))
	if not JwtVerifier.is_uuid(id):
		done.call(_fail("no_subject"))
		return
	_load_account(id, bool((u as Dictionary).get("is_anonymous", false)), done)


func _load_account(user: String, anonymous: bool, done: Callable) -> void:
	api.call_srv("srv_ensure_profile", {"p_user": user}, _on_ensured.bind(user, anonymous, done))


func _on_ensured(r: Dictionary, user: String, anonymous: bool, done: Callable) -> void:
	var e: String = _rpc_error(r)
	if e != "":
		done.call(_fail(e))
		return
	api.call_srv("srv_get_account", {"p_user": user}, _on_account.bind(user, anonymous, done))


func _on_account(r: Dictionary, user: String, anonymous: bool, done: Callable) -> void:
	var e: String = _rpc_error(r)
	if e != "":
		done.call(_fail(e))
		return
	var acc: Dictionary = r["json"]
	if String(acc.get("status", "active")) in ["banned", "merged"]:
		done.call(_fail("account_" + String(acc["status"])))
		return
	var base: Dictionary = {"ok": true, "user_id": user, "anonymous": anonymous, "account": acc,
			"save": {"rev": 0, "profile": {}}}
	if int(acc.get("save_rev", 0)) <= 0:
		done.call(base)
		return
	api.get_save(user, _on_save.bind(base, done))


func _on_save(r: Dictionary, base: Dictionary, done: Callable) -> void:
	var rows: Variant = r["json"]
	if not bool(r["ok"]) or not (rows is Array):
		done.call(_fail("save_unreachable"))         # never start from an empty garage when the save exists
		return
	if not (rows as Array).is_empty() and (rows as Array)[0] is Dictionary:
		var row: Dictionary = (rows as Array)[0]
		var prof: Variant = row.get("profile", {})
		base["save"] = {"rev": int(row.get("rev", 0)), "profile": prof if prof is Dictionary else {}}
	done.call(base)


## Writes a save the server already checked. done: {"ok": true, "rev": N} | {"ok": false, "error", "rev"?}.
func put_save(user: String, base_rev: int, profile: Dictionary, done: Callable) -> void:
	var args: Dictionary = {"p_user": user, "p_base_rev": base_rev,
			"p_save_version": int(profile.get("version", 0)), "p_profile": profile}
	api.call_srv("srv_put_save", args, _on_put.bind(base_rev, done))


func _on_put(r: Dictionary, base_rev: int, done: Callable) -> void:
	var e: String = _rpc_error(r)
	if e != "":
		var out: Dictionary = _fail(e)
		if r["json"] is Dictionary and (r["json"] as Dictionary).has("rev"):
			out["rev"] = int((r["json"] as Dictionary)["rev"])
		done.call(out)
		return
	done.call({"ok": true, "rev": int((r["json"] as Dictionary).get("rev", base_rev + 1))})


## "" when the srv_* call worked ({"ok": true}); otherwise the error code (from the function or the transport).
static func _rpc_error(r: Dictionary) -> String:
	var j: Variant = r["json"]
	if not bool(r["ok"]):
		if int(r["code"]) in [401, 403]:
			return "server_key_refused"                # wrong/rotated secret key, or a function not granted
		return "db_" + String(r["error"])
	if not (j is Dictionary):
		return "db_bad_answer"
	if not bool((j as Dictionary).get("ok", false)):
		return String((j as Dictionary).get("error", "db_error"))
	return ""


static func _fail(code: String) -> Dictionary:
	return {"ok": false, "error": code}
