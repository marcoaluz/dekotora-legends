extends TestCase
## T-456: the game side of the account, WITHOUT network: client config (never a secret key), session + encrypted
## store, PKCE, Supabase Auth calls against a FAKE Supabase (HttpQueue.fake), the local browser return
## (OAuthLoopback, real TCP on 127.0.0.1), GoogleLogin, the Account autoload logic (guest, refresh, hello gate)
## and the messages to an account server.

const JWT := preload("res://tests/test_account_jwt_t454.gd")
const URL := "https://example-ref.supabase.co"
const PUB := "sb_publishable_TEST_ONLY"
const DIR := "user://test_account_t456/"

var calls: Array[Dictionary] = []          # {method, url, headers, body}
var answers: Array[Dictionary] = []        # queued fake answers (front first); empty = a fresh session


func _fake(req: Dictionary) -> Dictionary:
	var body: Variant = JSON.parse_string(String(req["body"])) if String(req["body"]) != "" else {}
	calls.append({"method": int(req["method"]), "url": String(req["url"]), "headers": req["headers"], "body": body})
	if not answers.is_empty():
		return answers.pop_front()
	return _ok(_session_json("rt-" + str(calls.size()), true))


static func _ok(text: String) -> Dictionary:
	return HttpQueue.response(true, 200, text, "")


static func _fail(code: int, j: Dictionary) -> Dictionary:
	return HttpQueue.response(false, code, JSON.stringify(j), "http_%d" % code)


static func _session_json(rt: String, anon: bool, expires_in: float = 3600.0) -> String:
	return JSON.stringify({"access_token": JWT.token(JWT.claims({"is_anonymous": anon})), "token_type": "bearer",
			"expires_in": expires_in, "expires_at": JWT.NOW + expires_in, "refresh_token": rt,
			"user": {"id": JWT.USER, "is_anonymous": anon,
				"app_metadata": {"provider": "anonymous" if anon else "google", "providers": [] if anon else ["google"]}}})


func _cfg() -> AuthClientConfig:
	return AuthClientConfig.from_sources(func(n: String) -> String:
		return {"SUPABASE_URL": URL, "SUPABASE_PUBLISHABLE_KEY": PUB}.get(n, ""), {}, {})


func _http() -> HttpQueue:
	var h := HttpQueue.new()
	h.fake = _fake
	return h


func _clean_dir() -> void:
	var d := DirAccess.open(DIR)
	if d != null:
		for f in d.get_files():
			d.remove(f)


func _account() -> Node:
	_clean_dir()
	var acc: Node = load("res://scripts/autoload/account.gd").new()
	acc.manual = true
	acc.demo = true
	acc.now_unix = func() -> float: return JWT.NOW
	acc.setup(_cfg(), AccountState.new(DIR + "state.json"), SessionStore.new(DIR), _http())
	return acc


func _header(c: Dictionary, name: String) -> String:
	for h in c["headers"]:
		if String(h).begins_with(name + ": "):
			return String(h).substr(name.length() + 2)
	return ""


# ---------------------------------------------------------------- config

func test_config_sources_and_secret_key_refused() -> void:
	var c: AuthClientConfig = _cfg()
	check(c.ready() and c.source == "env", "env wins")
	check(not c.summary().contains(PUB), "summary never shows the key")
	var none := AuthClientConfig.from_sources(func(_n: String) -> String: return "", {}, {})
	check(not none.ready(), "no config = not ready (guest offline)")
	var res := AuthClientConfig.from_sources(func(_n: String) -> String: return "",
			{}, {"url": URL + "/", "publishable_key": PUB, "android_google": "native", "callback_ports": [50000]})
	check(res.ready() and res.url == URL and res.source == "res", "file in res:// (trailing / removed)")
	check_eq(res.android_google, "native", "android mode from the file")
	check_eq(res.callback_ports, [50000] as Array[int], "ports from the file")
	var secret := AuthClientConfig.from_sources(func(_n: String) -> String: return "",
			{"url": URL, "publishable_key": "sb_secret_NEVER"}, {})
	check(not secret.ready() and secret.refused == "secret_key", "secret key refused")
	check(secret.publishable_key == "", "refused key not kept in memory")
	var role_jwt: String = JWT.token({"role": "service_role", "iss": "supabase"})
	var legacy := AuthClientConfig.from_sources(func(_n: String) -> String: return "",
			{"url": URL, "publishable_key": role_jwt}, {})
	check(not legacy.ready(), "legacy service_role JWT refused")
	var plain := AuthClientConfig.from_sources(func(_n: String) -> String: return "",
			{"url": "http://example.com", "publishable_key": PUB}, {})
	check(not plain.ready(), "http (no TLS) refused except the local test server")


# ---------------------------------------------------------------- session + store

func test_session_from_answers() -> void:
	var s: AuthSession = AuthSession.from_token_response(JSON.parse_string(_session_json("rt1", true)), JWT.NOW)
	check(s != null and s.anonymous and s.provider == "anonymous", "guest session")
	check_eq(s.user_id, JWT.USER, "user id")
	check_near(s.expires_in(JWT.NOW), 3600.0, 0.5, "expires in 1 h")
	var g: AuthSession = AuthSession.from_token_response(JSON.parse_string(_session_json("rt2", false)), JWT.NOW)
	check(g != null and not g.anonymous and g.provider == "google", "google session")
	check(not g.describe().contains(g.access_token) and not g.describe().contains("rt2"), "describe has no token")
	check(AuthSession.from_token_response({"access_token": "x"}, JWT.NOW) == null, "incomplete answer = null")


func test_store_encrypted_round_trip() -> void:
	_clean_dir()
	var st := SessionStore.new(DIR)
	var s: AuthSession = AuthSession.from_token_response(JSON.parse_string(_session_json("rt-secret-123", true)), JWT.NOW)
	check(st.save(s), "saved")
	var raw: String = FileAccess.get_file_as_bytes(DIR + "session.dat").get_string_from_ascii()
	check(not raw.contains("rt-secret-123") and not raw.contains(JWT.USER), "file is not plain text")
	var back: AuthSession = st.load_session()
	check(back != null and back.refresh_token == "rt-secret-123" and back.user_id == JWT.USER, "read back")
	var f := FileAccess.open(DIR + "device.salt", FileAccess.WRITE)      # other install/device = other password
	f.store_string("0".repeat(48))
	f.close()
	check(st.load_session() == null, "another device cannot open it")
	st.clear()
	check(not st.has_file(), "cleared")


# ---------------------------------------------------------------- PKCE + addresses

func test_pkce_rfc7636_vector_and_urls() -> void:
	check_eq(Pkce.challenge_of("dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk"),
			"E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM", "RFC 7636 appendix B")
	var p: Pkce = Pkce.create()
	check_eq(p.verifier.length(), 43, "43-char verifier")
	var u: String = Pkce.authorize_url(URL + "/auth/v1", "google", "http://127.0.0.1:47365/auth/ab", p.challenge)
	check(u.begins_with(URL + "/auth/v1/authorize?provider=google"), "authorize address")
	check(u.contains("redirect_to=http%3A%2F%2F127.0.0.1%3A47365%2Fauth%2Fab"), "return address encoded")
	check(u.contains("code_challenge_method=s256") and u.contains(p.challenge), "PKCE S256")
	check(not u.contains(p.verifier), "the verifier never leaves the game")
	var l: String = Pkce.link_url(URL + "/auth/v1", "google", "http://127.0.0.1:1/x", p.challenge)
	check(l.contains("/user/identities/authorize?") and l.contains("skip_http_redirect=true"), "link address")


# ---------------------------------------------------------------- Supabase Auth (fake)

func test_auth_calls_and_errors() -> void:
	calls.clear()
	var auth := SupabaseAuth.new(_cfg(), _http())
	auth.now_unix = func() -> float: return JWT.NOW
	var got: Array = []
	auth.sign_in_anonymous(func(r: Dictionary) -> void: got.append(r))
	check(bool(got[0]["ok"]) and (got[0]["session"] as AuthSession).anonymous, "guest signed in")
	check_eq(calls[0]["url"], URL + "/auth/v1/signup", "POST /signup")
	check_eq(_header(calls[0], "apikey"), PUB, "publishable key only")
	check_eq(_header(calls[0], "Authorization"), "", "no bearer on sign-up")
	auth.refresh("rt-old", func(r: Dictionary) -> void: got.append(r))
	check(String(calls[1]["url"]).ends_with("/token?grant_type=refresh_token"), "refresh grant")
	check_eq((calls[1]["body"] as Dictionary)["refresh_token"], "rt-old", "refresh token sent")
	auth.exchange_code("code-1", "verif-1", func(r: Dictionary) -> void: got.append(r))
	check_eq(calls[2]["body"], {"auth_code": "code-1", "code_verifier": "verif-1"}, "pkce exchange body")
	answers = [_fail(400, {"error_code": "refresh_token_not_found", "msg": "Invalid Refresh Token"}),
			HttpQueue.response(false, 0, "", "connect"),
			_fail(422, {"error_code": "anonymous_provider_disabled"}),
			_fail(422, {"error_code": "identity_already_exists"}), _fail(429, {}),
			_ok(JSON.stringify({"url": "https://accounts.google.com/o/oauth2/x"}))]
	for i in 5:
		auth.refresh("rt", func(r: Dictionary) -> void: got.append(r))
	var errs: Array = got.slice(3).map(func(r: Dictionary) -> String: return String(r["error"]))
	check_eq(errs, ["refresh_dead", "offline", "anonymous_disabled", "already_linked", "rate_limited"], "error codes")
	auth.link_start("tok-guest", "http://127.0.0.1:1/auth/n", "ch", func(r: Dictionary) -> void: got.append(r))
	check(bool(got.back()["ok"]) and String(got.back()["url"]).begins_with("https://accounts.google.com"), "link url")
	check_eq(_header(calls.back(), "Authorization"), "Bearer tok-guest", "link uses the guest token")
	var off := SupabaseAuth.new(AuthClientConfig.new(), _http())
	off.sign_in_anonymous(func(r: Dictionary) -> void: got.append(r))
	check_eq(String(got.back()["error"]), "no_config", "no config = no call")


# ---------------------------------------------------------------- browser return

func test_loopback_parse() -> void:
	var pre: String = "/auth/abc"
	check_eq(OAuthLoopback.parse_request("GET /auth/abc?code=XY%2BZ HTTP/1.1", pre), {"ok": true, "code": "XY+Z"}, "code")
	check(OAuthLoopback.parse_request("GET /auth/zzz?code=1 HTTP/1.1", pre).is_empty(), "other nonce ignored")
	check(OAuthLoopback.parse_request("GET /favicon.ico HTTP/1.1", pre).is_empty(), "favicon ignored")
	check(OAuthLoopback.parse_request("POST /auth/abc?code=1 HTTP/1.1", pre).is_empty(), "only GET")
	check_eq(String(OAuthLoopback.parse_request("GET /auth/abc?error=server_error&error_code=identity_already_exists HTTP/1.1",
			pre)["error"]), "already_linked", "Google already used")
	check_eq(String(OAuthLoopback.parse_request("GET /auth/abc?error=access_denied HTTP/1.1", pre)["error"]), "denied", "denied")
	check_eq(String(OAuthLoopback.parse_request("GET /auth/abc HTTP/1.1", pre)["error"]), "no_code", "no code")


func test_loopback_real_tcp() -> void:
	var loop := OAuthLoopback.new()
	var port: int = loop.open([47391, 47392, 47393] as Array[int], "n0nce")
	check(port > 0, "listening on 127.0.0.1")
	var got: Array = []
	loop.finished.connect(func(r: Dictionary) -> void: got.append(r))
	var c := StreamPeerTCP.new()
	c.connect_to_host("127.0.0.1", port)
	var sent: bool = false
	var reply: String = ""
	for i in 400:
		c.poll()
		if c.get_status() == StreamPeerTCP.STATUS_CONNECTED and not sent:
			c.put_data("GET /auth/n0nce?code=abc123 HTTP/1.1\r\nHost: 127.0.0.1\r\n\r\n".to_ascii_buffer())
			sent = true
		loop._process(0.01)
		if c.get_status() == StreamPeerTCP.STATUS_CONNECTED:
			reply += (c.get_partial_data(4096)[1] as PackedByteArray).get_string_from_utf8()
		if not got.is_empty() and reply.contains("</h2>"):
			break
		OS.delay_msec(5)
	check_eq(got.size(), 1, "one result")
	if not got.is_empty():
		check_eq(got[0], {"ok": true, "code": "abc123"}, "code received")
	check(reply.begins_with("HTTP/1.1 200"), "browser gets a page")
	loop.free()


func test_google_login_flows() -> void:
	calls.clear()
	var auth := SupabaseAuth.new(_cfg(), _http())
	var g := GoogleLogin.new()
	g.setup(_cfg(), auth)
	g.platform = "Windows"
	var opened: Array = []
	g.open_url = func(u: String) -> int:
		opened.append(u)
		return OK
	var got: Array = []
	g.start("", func(r: Dictionary) -> void: got.append(r))
	check(g.busy() and opened.size() == 1 and String(opened[0]).contains("/auth/v1/authorize?provider=google"), "browser opened")
	g.start("", func(r: Dictionary) -> void: got.append(r))
	check_eq(String(got.back()["error"]), "busy", "one login at a time")
	g._loop.finished.emit({"ok": true, "code": "c-77"})          # the browser came back
	check(bool(got.back()["ok"]) and not g.busy(), "session from the code")
	check_eq((calls.back()["body"] as Dictionary)["auth_code"], "c-77", "code exchanged with the verifier")
	answers = [_ok(JSON.stringify({"url": "https://accounts.google.com/link"}))]
	g.start("guest-token", func(r: Dictionary) -> void: got.append(r))
	check_eq(String(opened.back()), "https://accounts.google.com/link", "link: opens the address Supabase gave")
	g.cancel()
	check_eq(String(got.back()["error"]), "cancelled", "cancel")
	g.platform = "Android"
	g.cfg.android_google = "native"
	var n_open: int = opened.size()
	g.start("", func(r: Dictionary) -> void: got.append(r))
	check(g.busy() and opened.size() == n_open + 1 and g.last_path == "browser",
			"native Android without plugin/client id falls back to the browser (T-457)")
	g.cancel()
	g.free()


# ---------------------------------------------------------------- Account autoload logic

func test_guest_refresh_and_hello_gate() -> void:
	calls.clear()
	var acc: Node = _account()
	check_eq(String(acc.kind()), "local", "starts as a local guest")
	acc.play_as_guest()
	check_eq(String(acc.kind()), "guest", "anonymous Supabase user created")
	check(acc.state.welcome_done and acc.state.mode == "guest", "welcome answered")
	check(SessionStore.new(DIR).load_session() != null, "session kept on disk")
	var n: int = calls.size()
	acc.ensure_fresh(func(_ok: bool) -> void: pass)
	check_eq(calls.size(), n, "fresh token: no call")
	acc.now_unix = func() -> float: return JWT.NOW + 3500.0      # 100 s left
	var sent: Array = []
	acc.before_hello(func() -> void: sent.append(acc.token()))
	check_eq(calls.size(), n + 1, "refreshed before the hello")
	check(String(calls.back()["url"]).contains("grant_type=refresh_token"), "refresh call")
	check_eq(sent.size(), 1, "hello sent once")
	check_eq(acc.session.refresh_token, "rt-" + str(calls.size()), "rotated refresh token stored")
	acc.now_unix = func() -> float: return JWT.NOW + 9000.0
	answers = [HttpQueue.response(false, 0, "", "connect")]
	acc.before_hello(func() -> void: sent.append(acc.token()))
	check_eq(sent.size(), 2, "offline: the hello still goes")
	check(acc.session != null, "offline keeps the session")
	answers = [_fail(400, {"error_code": "refresh_token_not_found"})]
	acc.ensure_fresh(func(_ok: bool) -> void: pass)
	check(acc.session == null and not SessionStore.new(DIR).has_file(), "dead refresh token: session dropped")
	acc.free()


func test_no_config_never_blocks() -> void:
	var acc: Node = load("res://scripts/autoload/account.gd").new()
	acc.manual = true
	acc.demo = true
	_clean_dir()
	acc.setup(AuthClientConfig.new(), AccountState.new(DIR + "state.json"), SessionStore.new(DIR), _http())
	calls.clear()
	acc.play_as_guest()
	var sent: Array = []
	acc.before_hello(func() -> void: sent.append(true))
	check(calls.is_empty() and sent.size() == 1, "no config: no network, the hello goes at once")
	var got: Array = []
	acc.sign_in_google(func(r: Dictionary) -> void: got.append(r))
	check_eq(String(got[0]["error"]), "no_config", "Google says why")
	acc.free()


func test_signup_payload_and_server_messages() -> void:
	var acc: Node = _account()
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	gs.new_profile()
	gs.select_body("leve")
	gs.select_cab("jac")
	acc.finish_onboarding("Tigre de Osaka")
	var ob: Dictionary = acc.state.onboard
	check_eq([ob["name"], ob["cab"], ob["body"], ob["apply"]], ["Tigre de Osaka", "jac", "leve", true], "choices kept")
	var out: Array = []
	var send := func(a: String, arg: String) -> void: out.append([a, JSON.parse_string(arg)])
	AccountServerSync.on_account(acc.state, {"onboarded": false}, gs, "Lobo de Kobe", send)
	check_eq(String(out[0][0]), "account_onboard", "sign-up sent to the account server")
	check_eq(String(out[0][1]["name"]), "Lobo de Kobe", "with the newest name")
	acc.state.pending_rename = "Corvo de Nara"
	AccountServerSync.on_account(acc.state, {"onboarded": true}, gs, "Corvo de Nara", send)
	check_eq(out.back(), ["account_rename", {"name": "Corvo de Nara"}], "rename after the sign-up")
	check_eq(acc.state.pending_rename, "", "sent once")
	var fresh := AccountState.new(DIR + "other.json")
	AccountServerSync.on_account(fresh, {"onboarded": false}, gs, "Lobo de Kobe", send)
	check_eq(out.size(), 2, "nothing sent before this device finished the sign-up")
	gs.new_profile()
	acc.free()
