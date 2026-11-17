class_name GoogleLogin
extends Node
## T-456: "Entrar com Google" (and "Ligar ao Google" for a guest). Isolated here so the Android native flow can be
## plugged in later without touching the screens.
##   browser (PC, and Android for now): opens the system browser on the Supabase/Google page with PKCE; Supabase sends
##     the player back to http://127.0.0.1:<port>/auth/<nonce> (OAuthLoopback); the code + verifier become the session.
##     Guest -> Google uses the same path through /user/identities/authorize (linkIdentity): the user id stays the same.
##   native (Android, LATER): Credential Manager plugin -> Google ID token -> SupabaseAuth.sign_in_id_token. Needs the
##     final package name + SHA-1 of the signing key in Google Cloud and a Gradle build; today answers native_unavailable.
## start(link_token, done): done({"ok": true, "session": AuthSession} | {"ok": false, "error": <code>}).
## Extra error codes: busy, unavailable (mode off), native_unavailable, no_port, browser_failed (+ SupabaseAuth's).

var cfg: AuthClientConfig
var auth: SupabaseAuth
## Opens an address in the system browser (tests replace it). Returns an Error code.
var open_url: Callable = func(u: String) -> int: return OS.shell_open(u)
## Platform name (tests replace it).
var platform: String = OS.get_name()
var page_text: String = "OK"

var _loop: OAuthLoopback
var _pkce: Pkce
var _done: Callable = Callable()


func setup(cfg_: AuthClientConfig, auth_: SupabaseAuth) -> void:
	cfg = cfg_
	auth = auth_


func busy() -> bool:
	return _done.is_valid()


func mode() -> String:
	return cfg.android_google if platform == "Android" else "browser"


func start(link_token: String, done: Callable) -> void:
	if busy():
		done.call({"ok": false, "error": "busy"})
		return
	if cfg == null or not cfg.ready():
		done.call({"ok": false, "error": "no_config"})
		return
	match mode():
		"off":
			done.call({"ok": false, "error": "unavailable"})
			return
		"native":
			done.call({"ok": false, "error": "native_unavailable"})   # TODO(E4): Credential Manager plugin
			return
	_done = done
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
	if link_token == "":
		_open(Pkce.authorize_url(cfg.auth_url(), "google", redirect, _pkce.challenge))
		return
	auth.link_start(link_token, redirect, _pkce.challenge, func(r: Dictionary) -> void:
		if bool(r["ok"]):
			_open(String(r["url"]))
		else:
			_end(r))


func cancel() -> void:
	if _loop != null:
		_loop.cancel()                       # finishes through _on_return with "cancelled"
	elif busy():
		_end({"ok": false, "error": "cancelled"})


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
	if _loop != null:
		_loop.queue_free()
		_loop = null
	if done.is_valid():
		done.call(res)
