class_name GoogleLogin
extends Node
## T-456/T-457: "Entrar com Google" (and "Ligar ao Google" for a guest). The screens only call start()/cancel().
##   browser (PC; Android fallback): opens the system browser on the Supabase/Google page with PKCE; Supabase sends
##     the player back to http://127.0.0.1:<port>/auth/<nonce> (OAuthLoopback); the code + verifier become the session.
##     Guest -> Google uses the same path through /user/identities/authorize (linkIdentity): the user id stays the same.
##   native (Android, T-457, the default there): the Google sheet of the phone (GoogleNative -> plugin GdmGoogleSignIn,
##     Credential Manager) gives a Google ID token with sha256(raw nonce); SupabaseAuth.sign_in_id_token sends it with
##     the RAW nonce (guest: link_identity, same user id). Not available (no plugin in this build, no web client id in
##     client_config.json) or failed (no Google account, wrong SHA-1/package, token refused) = the browser path, at once.
##     The player cancelling the sheet is NOT a failure: it ends with "cancelled" (no browser).
## start(link_token, done): done({"ok": true, "session": AuthSession} | {"ok": false, "error": <code>}).
## Extra error codes: busy, unavailable (mode off), no_port, browser_failed, cancelled (+ SupabaseAuth's).

## Supabase answers to the native token that the browser would not fix: end with them instead of falling back.
const NATIVE_FINAL_ERRORS: Array[String] = ["offline", "already_linked", "rate_limited", "linking_disabled",
		"captcha", "cancelled", "busy"]

var cfg: AuthClientConfig
var auth: SupabaseAuth
## Opens an address in the system browser (tests replace it). Returns an Error code.
var open_url: Callable = func(u: String) -> int: return OS.shell_open(u)
## Platform name (tests replace it).
var platform: String = OS.get_name()
var page_text: String = "OK"
var native: GoogleNative = null           # null = found on first use (tests inject one with a fake bridge)
var last_path: String = ""                # "native" | "browser" (the path of the last start)
var last_native_error: String = ""        # why the native path fell back to the browser ("" = it did not)

var _loop: OAuthLoopback
var _pkce: Pkce
var _done: Callable = Callable()
var _link: String = ""
var _raw_nonce: String = ""


func setup(cfg_: AuthClientConfig, auth_: SupabaseAuth) -> void:
	cfg = cfg_
	auth = auth_


func busy() -> bool:
	return _done.is_valid()


func mode() -> String:
	return cfg.android_google if platform == "Android" else "browser"


## Native possible right now (Android + mode native + plugin in this build + web client id configured).
func native_ready() -> bool:
	if mode() != "native" or not GoogleNative.valid_client_id(cfg.google_web_client_id):
		return false
	if native == null:
		native = GoogleNative.new()
	return native.has_bridge()


func start(link_token: String, done: Callable) -> void:
	if busy():
		done.call({"ok": false, "error": "busy"})
		return
	if cfg == null or not cfg.ready():
		done.call({"ok": false, "error": "no_config"})
		return
	if mode() == "off":
		done.call({"ok": false, "error": "unavailable"})
		return
	_done = done
	_link = link_token
	last_native_error = ""
	if mode() == "native":
		if native_ready():
			_start_native()
			return
		_note_fallback("not_configured" if not GoogleNative.valid_client_id(cfg.google_web_client_id) else "no_plugin")
	_start_browser()


func cancel() -> void:
	if native != null and native.busy():
		native.cancel()                      # finishes through _on_native with "cancelled"
	elif _loop != null:
		_loop.cancel()                       # finishes through _on_return with "cancelled"
	elif busy():
		_end({"ok": false, "error": "cancelled"})


## "Sair": the phone's Google sheet forgets the account too (nothing to do on the browser path).
func forget() -> void:
	if native != null:
		native.sign_out()


# ---------------------------------------------------------------- native (Android)

func _start_native() -> void:
	last_path = "native"
	_raw_nonce = GoogleNative.raw_nonce()
	native.request(cfg.google_web_client_id, GoogleNative.hashed_nonce(_raw_nonce), _on_native)


func _on_native(r: Dictionary) -> void:
	if not busy():
		return
	if bool(r["ok"]):
		auth.sign_in_id_token(String(r["id_token"]), _raw_nonce, _on_native_session, _link)
	elif String(r["error"]) in ["cancelled", "busy"]:
		_end({"ok": false, "error": String(r["error"])})
	else:
		_fall_back(String(r["error"]) + ("" if String(r.get("detail", "")) == "" else ":" + String(r["detail"])))


func _on_native_session(res: Dictionary) -> void:
	if bool(res["ok"]) or String(res["error"]) in NATIVE_FINAL_ERRORS:
		_end(res)
	else:
		_fall_back("supabase_" + String(res["error"]))


func _fall_back(reason: String) -> void:
	_raw_nonce = ""
	_note_fallback(reason)
	_start_browser()


func _note_fallback(reason: String) -> void:
	last_native_error = reason
	if platform == "Android":
		print("GOOGLE_NATIVE: %s -> usando o navegador" % reason)


# ---------------------------------------------------------------- browser (PC, Android fallback)

func _start_browser() -> void:
	last_path = "browser"
	_pkce = Pkce.create()
	_loop = OAuthLoopback.new()
	_loop.name = "OAuthLoopback"
	_loop.page_text = page_text
	add_child(_loop)
	if _loop.open(cfg.callback_ports, Pkce.nonce()) == 0:
		_end({"ok": false, "error": "no_port"})
		return
	_loop.finished.connect(_on_return)
	var redirect: String = _loop.redirect_uri()
	if _link == "":
		_open(Pkce.authorize_url(cfg.auth_url(), "google", redirect, _pkce.challenge))
		return
	auth.link_start(_link, redirect, _pkce.challenge, func(r: Dictionary) -> void:
		if bool(r["ok"]):
			_open(String(r["url"]))
		else:
			_end(r))


func _open(url: String) -> void:
	if not busy():
		return
	if int(open_url.call(url)) != OK:
		_end({"ok": false, "error": "browser_failed"})


func _on_return(res: Dictionary) -> void:
	if not bool(res.get("ok", false)):
		_end(res)
		return
	auth.exchange_code(String(res["code"]), _pkce.verifier, _end)


func _end(res: Dictionary) -> void:
	var done: Callable = _done
	_done = Callable()
	_pkce = null
	_link = ""
	_raw_nonce = ""
	if _loop != null:
		_loop.close()
		_loop.queue_free()
		_loop = null
	if done.is_valid():
		done.call(res)
