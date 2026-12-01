class_name AccountDeletion
extends RefCounted
## T-542: "Excluir conta" from inside the game (Google Play rule). The player's own token calls the functions that the
## Supabase schema already has (docs/conta/supabase_schema.sql, section 4), by HTTPS with the publishable key:
##   request   POST /rest/v1/rpc/request_account_deletion {"p_via": "app"}  -> marks the account deletion_pending
##   cancel    POST /rest/v1/rpc/cancel_account_deletion {}                 -> gives up while still pending
##   info      GET  /rest/v1/player_profiles?select=friend_code             (RLS: only the own row)
##             GET  /rest/v1/account_deletion_requests?select=requested_at&status=eq.pending
## The account really goes away 7 days later: docs/conta/migracoes/003_apagar_contas_7_dias.sql (database routine).
## Every `done` receives {"ok": true, ...} or {"ok": false, "error": code}; codes: no_config, no_session, offline,
## session (token refused: sign in again), no_profile, http_<n>.
## The device side (end the session, keep or wipe the local progress, never the age record) is in `leave`.

const GRACE_DAYS: int = 7                 # the same as game_config account.deletion.grace_days (that one is not public)
const DAY_S: float = 86400.0

var cfg: AuthClientConfig
var http: HttpQueue


func _init(cfg_: AuthClientConfig, http_: HttpQueue) -> void:
	cfg = cfg_
	http = http_


# ---------------------------------------------------------------- what the account autoload calls

## Asks the deletion with a fresh token. On success the device remembers the date (Opções > Conta shows it).
func request(acc: Node, done: Callable) -> void:
	_with_token(acc, done, func(tok: String) -> void:
		_rpc("request_account_deletion", {"p_via": "app"}, tok, func(r: Dictionary) -> void:
			if bool(r["ok"]):
				var st: AccountState = acc.get("state")
				st.deletion_after = float(r.get("delete_after", 0.0))
				if st.deletion_after <= 0.0:
					st.deletion_after = Time.get_unix_time_from_system() + GRACE_DAYS * DAY_S
				st.deletion_kind = String(acc.call("kind"))
				st.save_state()
				acc.emit_signal("changed")
			done.call(r)))


## Gives up while the deletion is still pending.
func cancel(acc: Node, done: Callable) -> void:
	_with_token(acc, done, func(tok: String) -> void:
		_rpc("cancel_account_deletion", {}, tok, func(r: Dictionary) -> void:
			if bool(r["ok"]):
				var st: AccountState = acc.get("state")
				st.deletion_after = 0.0
				st.deletion_kind = ""
				st.save_state()
				acc.emit_signal("changed")
			done.call(r)))


## Friend code + whether a deletion is pending (and when it ends). Keeps both on the device (shown offline too).
func info(acc: Node, done: Callable) -> void:
	_with_token(acc, done, func(tok: String) -> void:
		_fetch("/player_profiles?select=friend_code&limit=1", tok, func(r1: Dictionary) -> void:
			if not bool(r1["ok"]):
				done.call(r1)
				return
			var rows: Array = r1["rows"]
			var code: String = ""
			if not rows.is_empty() and rows[0] is Dictionary:
				code = String((rows[0] as Dictionary).get("friend_code", ""))
			_info_pending(acc, tok, code, done)))


func _info_pending(acc: Node, tok: String, code: String, done: Callable) -> void:
	_fetch("/account_deletion_requests?select=requested_at&status=eq.pending&limit=1", tok, func(r2: Dictionary) -> void:
		if not bool(r2["ok"]):
			done.call(r2)
			return
		var pend: Array = r2["rows"]
		var after: float = 0.0
		if not pend.is_empty() and pend[0] is Dictionary:
			after = parse_time(String((pend[0] as Dictionary).get("requested_at", ""))) + GRACE_DAYS * DAY_S
		var st: AccountState = acc.get("state")
		st.friend_code = code
		st.deletion_after = after
		if after <= 0.0:
			st.deletion_kind = ""
		elif st.deletion_kind == "":
			st.deletion_kind = String(acc.call("kind"))
		st.save_state()
		done.call({"ok": true, "friend_code": code, "pending": after > 0.0, "delete_after": after}))


## After the request: ends the session on THIS device. The game progress stays unless `wipe_local` (the player chose
## it; default no). The age record (user://account/legal.json) is NEVER erased here: erasing the account must not
## reopen the age screen for a blocked minor. No automatic guest account is created again (state.no_cloud) until the
## player signs in with Google on purpose.
static func leave(acc: Node, wipe_local: bool) -> void:
	acc.call("forget_session", true)
	if wipe_local:
		var loop: SceneTree = Engine.get_main_loop() as SceneTree
		var gs: Node = loop.root.get_node_or_null("GameState") if loop != null else null
		if gs != null:
			gs.call("new_profile")


# ---------------------------------------------------------------- HTTP

func _with_token(acc: Node, done: Callable, go: Callable) -> void:
	if not cfg.ready():
		done.call({"ok": false, "error": "no_config"})
		return
	if acc.get("session") == null:
		done.call({"ok": false, "error": "no_session"})
		return
	acc.call("ensure_fresh", func(_ok: bool) -> void:
		var tok: String = String(acc.call("token"))
		if tok == "":
			done.call({"ok": false, "error": "offline" if acc.get("session") != null else "session"})
			return
		go.call(tok))


func _headers(token: String) -> PackedStringArray:
	return PackedStringArray(["apikey: " + cfg.publishable_key, "Authorization: Bearer " + token,
			"Content-Type: application/json", "Accept: application/json"])


func _rpc(fn: String, body: Dictionary, token: String, done: Callable) -> void:
	http.request(HTTPClient.METHOD_POST, cfg.rest_url() + "/rpc/" + fn, _headers(token), JSON.stringify(body),
			func(r: Dictionary) -> void:
		if not bool(r["ok"]):
			done.call(error_of(r))
			return
		var j: Variant = r["json"]
		if not (j is Dictionary):
			done.call({"ok": false, "error": "http_%d" % int(r["code"])})
			return
		var d: Dictionary = j
		if not bool(d.get("ok", false)):
			done.call({"ok": false, "error": String(d.get("error", "refused"))})
			return
		var out: Dictionary = {"ok": true, "canceled": bool(d.get("canceled", false))}
		if d.has("delete_after"):
			out["delete_after"] = parse_time(String(d["delete_after"]))
		elif d.has("requested_at"):
			out["delete_after"] = parse_time(String(d["requested_at"])) + GRACE_DAYS * DAY_S
		done.call(out))


func _fetch(path: String, token: String, done: Callable) -> void:
	http.request(HTTPClient.METHOD_GET, cfg.rest_url() + path, _headers(token), "", func(r: Dictionary) -> void:
		if not bool(r["ok"]):
			done.call(error_of(r))
			return
		done.call({"ok": true, "rows": r["json"] if r["json"] is Array else []}))


## One short code for a failed answer (PostgREST: 401 = token refused/expired; 0 = no answer).
static func error_of(r: Dictionary) -> Dictionary:
	var code: int = int(r["code"])
	if code == 0:
		return {"ok": false, "error": "offline"}
	if code == 401 or code == 403:
		return {"ok": false, "error": "session"}
	return {"ok": false, "error": "http_%d" % code}


## "2026-12-08T13:05:22.123456+00:00" (PostgREST timestamptz) -> unix seconds (UTC). 0 = could not read it.
static func parse_time(s: String) -> float:
	s = s.strip_edges()
	if s.length() < 19:
		return 0.0
	var base: float = float(Time.get_unix_time_from_datetime_string(s.substr(0, 19).replace(" ", "T")))
	var rest: String = s.substr(19)
	var cut: int = -1
	for i in rest.length():
		if rest[i] in ["+", "-", "Z"]:
			cut = i
			break
	if cut >= 0 and rest[cut] != "Z":
		var tz: String = rest.substr(cut + 1)
		var hh: int = int(tz.substr(0, 2))
		var mm: int = int(tz.substr(3, 2)) if tz.length() >= 5 else 0
		var off: float = float(hh * 3600 + mm * 60)
		base -= off if rest[cut] == "+" else -off
	return base
