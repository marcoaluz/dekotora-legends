extends TestCase
## T-454: account mode of the server (ServerAccounts + AccountService) against a FAKE Supabase (HttpQueue.fake):
## no network, no real keys. Checks: token -> srv_ensure_profile -> srv_get_account -> save -> s_welcome with the
## account; the client profile is never adopted; test mode ignored; saves go back with srv_put_save (rev).

const JWT := preload("res://tests/test_account_jwt_t454.gd")
const DIR := "user://test_account_cache/"
const URL := "https://example-ref.supabase.co"

var calls: Array[Dictionary] = []         # requests the fake Supabase received {fn, body}
var db_rev: int = 0
var db_save: Dictionary = {}
var status: String = "active"
var put_answer: Dictionary = {}           # {} = accept
var sent: Array = []                      # [peer, method, args]
var logged: Array = []


func _fake(req: Dictionary) -> Dictionary:
	var url: String = String(req["url"])
	var fn: String = url.get_file().get_slice("?", 0)
	var body: Variant = JSON.parse_string(String(req["body"])) if String(req["body"]) != "" else {}
	calls.append({"fn": fn, "body": body, "headers": req["headers"]})
	match fn:
		"jwks.json":
			return _ok(JSON.stringify(JWT.jwks()))
		"srv_ensure_profile":
			return _ok('{"ok": true}')
		"srv_get_account":
			return _ok(JSON.stringify({"ok": true, "display_name": "Tigre de Osaka", "name_tag": 4821,
					"friend_code": "ABCD2345", "role": "player", "status": status, "onboarded": false,
					"save_rev": db_rev, "entitlements": ["cab:americana"], "gems": 7, "deletion_pending": false}))
		"player_saves":
			return _ok(JSON.stringify([{"rev": db_rev, "save_version": 2, "profile": db_save}]))
		"srv_put_save":
			if not put_answer.is_empty():
				return _ok(JSON.stringify(put_answer))
			db_rev = int((body as Dictionary)["p_base_rev"]) + 1
			return _ok(JSON.stringify({"ok": true, "rev": db_rev}))
	return HttpQueue.response(false, 404, "", "http_404")


static func _ok(text: String) -> Dictionary:
	return HttpQueue.response(true, 200, text, "")


func _server() -> ServerAccounts:
	var d := DirAccess.open("user://")
	if d != null and d.dir_exists("test_account_cache"):
		var sub := DirAccess.open(DIR)
		for f in sub.get_files():
			sub.remove(f)
	var cfg: AccountConfig = AccountConfig.from_sources(PackedStringArray(["--account=on"]),
			func(n: String) -> String: return {"SUPABASE_URL": URL, "SUPABASE_SECRET_KEY": "sb_secret_TEST_ONLY"}.get(n, ""))
	var http := HttpQueue.new()
	http.fake = _fake
	var acc := ServerAccounts.new()
	acc.setup(cfg, http, AccountProfileStore.new(DIR))
	acc.service.now_unix = func() -> float: return JWT.NOW
	acc.send = func(peer: int, method: String, args: Array) -> void: sent.append([peer, method, args])
	acc.on_logged_in = func(peer: int, user: String, shown: String) -> void: logged.append([peer, user, shown])
	acc.start()
	return acc


func _done(acc: ServerAccounts) -> void:
	acc.store.release_all()
	acc.free()


func _fns() -> PackedStringArray:
	var out := PackedStringArray()
	for c in calls:
		out.append(String(c["fn"]))
	return out


func test_config_off_by_default_and_safe_summary() -> void:
	var env := func(n: String) -> String: return {"SUPABASE_URL": URL, "SUPABASE_SECRET_KEY": "sb_secret_XYZ"}.get(n, "")
	check(not AccountConfig.from_sources(PackedStringArray(["--server"]), env).enabled, "off without --account=on")
	var on: AccountConfig = AccountConfig.from_sources(PackedStringArray(["--account=on"]), env)
	check(on.enabled and on.problems().is_empty(), "on with URL and key")
	check(not on.summary().contains("sb_secret_XYZ"), "summary never shows the key")
	check(not on.server_headers()[0].is_empty() and on.server_headers().size() == 3, "sb_secret only in apikey")
	var bad: AccountConfig = AccountConfig.from_sources(PackedStringArray(["--account=on"]), func(_n: String) -> String: return "")
	check_eq(bad.problems().size(), 2, "missing URL and key are reported")


func test_new_account_login_ignores_client_and_creates_save() -> void:
	db_rev = 0
	var settings: Node = (Engine.get_main_loop() as SceneTree).root.get_node_or_null("Settings")
	if settings != null:
		settings.set("dev_unlock", true)                  # test mode ON in the server process...
	var acc: ServerAccounts = _server()
	if settings != null:
		check(not bool(settings.get("dev_unlock")), "...is forced off by the account mode")
	acc.on_hello(5, JWT.token(JWT.claims()))
	check_eq(_fns(), PackedStringArray(["jwks.json", "srv_ensure_profile", "srv_get_account", "srv_put_save"]),
			"keys, profile, account, first save (no save read: rev 0)")
	check_eq(logged.size(), 1, "logged in")
	check_eq(String(logged[0][1]), JWT.USER, "identity = sub of the token")
	check_eq(String(logged[0][2]), "Tigre de Osaka", "name from the database")
	var w: Array = sent.back()
	check_eq(String(w[1]), "s_welcome", "welcome sent")
	check_eq((w[2] as Array).size(), 4, "welcome with the account as 4th argument")
	var prof: Dictionary = JSON.parse_string(String(w[2][2]))
	check_eq(int(prof["money"]), EcoGame.start_money(), "fresh server profile (real money, not test-mode money)")
	check_eq(String(prof["player_code"]), "ABCD2345", "player code = friend code of the account")
	var account: Dictionary = JSON.parse_string(String(w[2][3]))
	check_eq(account["entitlements"], ["cab:americana"], "entitlements from the database")
	check_eq(int(account["gems"]), 7, "gems from the database")
	check(bool(account["anonymous"]), "guest flag from the token")
	var put: Dictionary = calls.back()["body"]
	check_eq(int(put["p_base_rev"]), 0, "first save on rev 0")
	check_eq(String(put["p_user"]), JWT.USER, "save of the logged user")
	check(not (put["p_profile"] as Dictionary).has("entitlements"), "no entitlements in the save")
	_done(acc)


func test_existing_save_comes_from_database() -> void:
	db_rev = 3
	var acc0: ServerAccounts = _server()
	db_save = acc0.store.get_profile(JWT.USER).profile.duplicate(true)
	db_save["money"] = 123456
	_done(acc0)
	calls.clear()
	var acc: ServerAccounts = _server()
	acc.on_hello(9, JWT.token(JWT.claims()))
	check(_fns().has("player_saves"), "save read from the database")
	check(not _fns().has("srv_put_save"), "nothing written on a plain login")
	var prof: Dictionary = JSON.parse_string(String(sent.back()[2][2]))
	check_eq(int(prof["money"]), 123456, "money from the database save")
	# a server-side change goes back with the database rev
	var gs: Node = acc.store.get_profile(JWT.USER)
	gs.profile["money"] = 120000
	acc.mark_dirty(JWT.USER)
	var put: Dictionary = calls.back()["body"]
	check_eq(int(put["p_base_rev"]), 3, "compare-and-swap on rev 3")
	check_eq(int(put["p_profile"]["money"]), 120000, "the server's profile is written")
	put_answer = {"ok": false, "error": "rev_conflict", "rev": 9}
	gs.profile["money"] = 1
	acc.mark_dirty(JWT.USER)
	var n: int = calls.size()
	acc.mark_dirty(JWT.USER)
	check_eq(calls.size(), n, "after a rev_conflict the server stops writing over the other save")
	put_answer = {}
	db_save = {}
	_done(acc)


func test_refusals() -> void:
	db_rev = 0
	var acc: ServerAccounts = _server()
	acc.on_hello(1, "")
	check_eq(String(sent.back()[1]), "s_error", "no token = error")
	acc.on_hello(2, JWT.token(JWT.claims({"exp": JWT.NOW - 120.0})))
	check(String(sent.back()[2][0]).contains("expired"), "expired token refused: " + str(sent.back()))
	acc.on_hello(3, JWT.token(JWT.claims(), JWT.es_key("jwt_test_es256_other_private.pem")))
	check(String(sent.back()[2][0]).contains("bad_signature"), "forged token refused")
	check(not _fns().has("srv_ensure_profile"), "the database is not touched for a bad token")
	status = "banned"
	acc.on_hello(4, JWT.token(JWT.claims()))
	check(String(sent.back()[2][0]).contains("account_banned"), "banned account refused")
	status = "active"
	db_save = {"money": 5, "version": 99}
	db_rev = 2
	acc.on_hello(6, JWT.token(JWT.claims()))
	check(String(sent.back()[2][0]).contains("save_unreadable"), "save from a newer game is not overwritten")
	db_save = {}
	check(logged.is_empty(), "nobody logged in")
	_done(acc)
