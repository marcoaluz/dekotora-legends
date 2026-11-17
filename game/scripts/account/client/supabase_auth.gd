class_name SupabaseAuth
extends RefCounted
## T-456: the Supabase Auth endpoints the GAME uses, with the publishable key only (HttpQueue, non-blocking).
## Every `done` receives {"ok": true, "session": AuthSession} or {"ok": false, "error": <code>, "code": <http>}
## (link_start: {"ok": true, "url": String}). Error codes: no_config, offline (no answer), refresh_dead (refresh token
## refused: log in again), anonymous_disabled, already_linked, captcha, rate_limited, bad_answer, http_<n>.
##   sign_in_anonymous   POST /auth/v1/signup {}                         (guest = anonymous user)
##   refresh             POST /auth/v1/token?grant_type=refresh_token    (renews the 1 h access token)
##   exchange_code       POST /auth/v1/token?grant_type=pkce             (end of the browser login)
##   sign_in_id_token    POST /auth/v1/token?grant_type=id_token         (future native Android Google; link = true links)
##   link_start          GET  /auth/v1/user/identities/authorize         (guest -> Google: address for the browser)

var cfg: AuthClientConfig
var http: HttpQueue
var now_unix: Callable = func() -> float: return Time.get_unix_time_from_system()


func _init(cfg_: AuthClientConfig, http_: HttpQueue) -> void:
	cfg = cfg_
	http = http_


func _headers(token: String = "") -> PackedStringArray:
	var h := PackedStringArray(["apikey: " + cfg.publishable_key, "Content-Type: application/json",
			"Accept: application/json"])
	if token != "":
		h.append("Authorization: Bearer " + token)
	return h


func _post(path: String, body: Dictionary, done: Callable, token: String = "") -> void:
	if not cfg.ready():
		done.call({"ok": false, "error": "no_config", "code": 0})
		return
	http.request(HTTPClient.METHOD_POST, cfg.auth_url() + path, _headers(token), JSON.stringify(body),
			func(r: Dictionary) -> void: done.call(_session_result(r)))


func sign_in_anonymous(done: Callable, captcha_token: String = "") -> void:
	var body: Dictionary = {"data": {}}
	if captcha_token != "":
		body["gotrue_meta_security"] = {"captcha_token": captcha_token}
	_post("/signup", body, done)


func refresh(refresh_token: String, done: Callable) -> void:
	_post("/token?grant_type=refresh_token", {"refresh_token": refresh_token}, done)


func exchange_code(code: String, verifier: String, done: Callable) -> void:
	_post("/token?grant_type=pkce", {"auth_code": code, "code_verifier": verifier}, done)


## Native Android Google (Credential Manager gives the Google ID token). `link_token` = guest session to link instead.
func sign_in_id_token(id_token: String, nonce: String, done: Callable, link_token: String = "") -> void:
	var body: Dictionary = {"provider": "google", "id_token": id_token}
	if nonce != "":
		body["nonce"] = nonce
	if link_token != "":
		body["link_identity"] = true
	_post("/token?grant_type=id_token", body, done, link_token)


func link_start(access_token: String, redirect_to: String, challenge: String, done: Callable) -> void:
	if not cfg.ready():
		done.call({"ok": false, "error": "no_config", "code": 0})
		return
	var url: String = Pkce.link_url(cfg.auth_url(), "google", redirect_to, challenge)
	http.request(HTTPClient.METHOD_GET, url, _headers(access_token), "", func(r: Dictionary) -> void:
		var j: Variant = r["json"]
		if bool(r["ok"]) and j is Dictionary and String((j as Dictionary).get("url", "")).begins_with("https://"):
			done.call({"ok": true, "url": String((j as Dictionary)["url"])})
		else:
			done.call(_error_of(r)))


func _session_result(r: Dictionary) -> Dictionary:
	if not bool(r["ok"]):
		return _error_of(r)
	var s: AuthSession = AuthSession.from_token_response(r["json"], now_unix.call())
	if s == null:
		return {"ok": false, "error": "bad_answer", "code": int(r["code"])}
	return {"ok": true, "session": s}


## Maps a failed answer to one short code (GoTrue sends error_code / error / msg in the JSON body).
static func _error_of(r: Dictionary) -> Dictionary:
	var code: int = int(r["code"])
	if code == 0:
		return {"ok": false, "error": "offline", "code": 0}
	var j: Variant = r["json"]
	var ec: String = ""
	var msg: String = ""
	if j is Dictionary:
		ec = String((j as Dictionary).get("error_code", (j as Dictionary).get("error", "")))
		msg = String((j as Dictionary).get("msg", (j as Dictionary).get("error_description", ""))).to_lower()
	var out: String = "http_%d" % code
	if ec in ["refresh_token_not_found", "refresh_token_already_used", "invalid_grant", "session_not_found",
			"session_expired", "user_not_found"] or msg.contains("refresh token"):
		out = "refresh_dead"
	elif ec == "anonymous_provider_disabled" or msg.contains("anonymous sign-ins are disabled"):
		out = "anonymous_disabled"
	elif ec in ["identity_already_exists", "identity_already_linked"] or msg.contains("already linked"):
		out = "already_linked"
	elif ec.begins_with("captcha") or msg.contains("captcha"):
		out = "captcha"
	elif code == 429 or ec == "over_request_rate_limit":
		out = "rate_limited"
	elif ec == "manual_linking_disabled":
		out = "linking_disabled"
	return {"ok": false, "error": out, "code": code}
