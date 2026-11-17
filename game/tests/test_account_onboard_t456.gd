extends TestCase
## T-456: account server side of the sign-up (AccountActions through c_action, protocol 35 unchanged) and the name
## rules, against a FAKE Supabase: account_onboard -> srv_complete_onboarding (+ choices on the server profile),
## account_rename -> srv_set_display_name, refusals; NameRules and OnboardingChoice.

const JWT := preload("res://tests/test_account_jwt_t454.gd")
const DIR := "user://test_account_cache_t456/"
const URL := "https://example-ref.supabase.co"

var calls: Array[Dictionary] = []
var onboard_answer: Dictionary = {"ok": true}
var rename_answer: Dictionary = {"ok": true}
var db_rev: int = 0
var sent: Array = []
var logged: Array = []


func _fake(req: Dictionary) -> Dictionary:
	var fn: String = String(req["url"]).get_file().get_slice("?", 0)
	var body: Variant = JSON.parse_string(String(req["body"])) if String(req["body"]) != "" else {}
	calls.append({"fn": fn, "body": body})
	var out: Variant = null
	match fn:
		"jwks.json":
			out = JWT.jwks()
		"srv_ensure_profile":
			out = {"ok": true}
		"srv_get_account":
			out = {"ok": true, "display_name": "Jogador", "name_tag": 1234, "friend_code": "ABCD2345", "role": "player",
					"status": "active", "onboarded": false, "save_rev": 0, "entitlements": [], "gems": 0}
		"srv_put_save":
			db_rev = int((body as Dictionary)["p_base_rev"]) + 1
			out = {"ok": true, "rev": db_rev}
		"srv_complete_onboarding":
			out = onboard_answer
		"srv_set_display_name":
			out = rename_answer
	if out == null:
		return HttpQueue.response(false, 404, "", "http_404")
	return HttpQueue.response(true, 200, JSON.stringify(out), "")


func _server() -> ServerAccounts:
	var d := DirAccess.open(DIR)
	if d != null:
		for f in d.get_files():
			d.remove(f)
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
	acc.on_hello(5, JWT.token(JWT.claims()))
	return acc


func _done(acc: ServerAccounts) -> void:
	acc.store.release_all()
	acc.free()


func _msg(extra: Dictionary = {}) -> String:
	var m: Dictionary = {"name": "Tigre de Osaka", "protagonist": "female_protagonist", "cab": "jac", "body": "leve",
			"cab_paint": "#2b2f3a", "body_paint": "#c8202f", "apply": true}
	m.merge(extra, true)
	return JSON.stringify(m)


func _last_call(fn: String) -> Dictionary:
	for i in range(calls.size() - 1, -1, -1):
		if String(calls[i]["fn"]) == fn:
			return calls[i]["body"]
	return {}


func test_onboard_records_and_applies_choices() -> void:
	var acc: ServerAccounts = _server()
	check(not acc.on_action(5, "buy", "x"), "normal actions are not the account's")
	check(acc.on_action(5, "account_onboard", _msg()), "account action handled")
	var b: Dictionary = _last_call("srv_complete_onboarding")
	check_eq([b["p_user"], b["p_name"], b["p_protagonist"], b["p_cab"], b["p_body"]],
			[JWT.USER, "Tigre de Osaka", "female_protagonist", "jac", "leve"], "database call")
	var prof: Dictionary = JSON.parse_string(String(sent.back()[2][0]))
	check_eq(String(sent.back()[1]), "s_profile", "profile goes back")
	check_eq([prof["body"], prof["cab"], prof["protagonist"]], ["leve", "jac", "female_protagonist"], "choices applied")
	check_eq(String(prof["cab_paint"]).to_lower(), "#2b2f3a", "free colour applied")
	check(String(prof.get("paint", "")).to_lower() != "#c8202f", "colour that asks for Fame is refused")
	check_eq(int(_last_call("srv_put_save").get("p_base_rev", -1)), 1, "server profile saved to the database")
	check_eq(String(logged.back()[2]), "Tigre de Osaka", "name shown in the rooms")
	_done(acc)


func test_onboard_refusals() -> void:
	var acc: ServerAccounts = _server()
	var n: int = calls.size()
	acc.on_action(5, "account_onboard", _msg({"name": "p0rra"}))
	check_eq(calls.size(), n, "blocked name never reaches the database")
	check_eq(String(sent.back()[1]), "s_error", "error to the player")
	acc.on_action(5, "account_onboard", _msg({"cab": "nao_existe"}))
	check(String(sent.back()[2][0]).contains("erro"), "bad choice refused")
	acc.on_action(5, "account_onboard", _msg({"body": "longo"}))
	check_eq(calls.size(), n, "first truck outside leve/base refused before the database")
	onboard_answer = {"ok": false, "error": "body_not_allowed"}
	acc.on_action(5, "account_onboard", _msg({"body": "base"}))
	check(String(sent.back()[2][0]).contains("caminhão inicial"), "database refusal explained")
	var before: int = sent.size()
	onboard_answer = {"ok": false, "error": "already_onboarded"}
	acc.on_action(5, "account_onboard", _msg())
	check_eq(sent.size(), before, "already onboarded: silent (it counted the first time)")
	onboard_answer = {"ok": true}
	acc.on_action(6, "account_onboard", _msg())
	check_eq(sent.size(), before, "peer without login: ignored")
	var prof_body: String = String(acc.store.get_profile(JWT.USER).profile.get("body", "base"))
	onboard_answer = {"ok": true}
	acc.on_action(5, "account_onboard", _msg({"apply": false, "body": "base"}))
	check_eq(String(acc.store.get_profile(JWT.USER).profile.get("body", "base")), prof_body, "apply=false: truck untouched")
	_done(acc)


func test_rename() -> void:
	var acc: ServerAccounts = _server()
	acc.on_action(5, "account_rename", JSON.stringify({"name": "Lobo de Kobe"}))
	var b: Dictionary = _last_call("srv_set_display_name")
	check_eq([b["p_name"], b["p_force"]], ["Lobo de Kobe", false], "rename call (never forced by the player)")
	check_eq(String(logged.back()[2]), "Lobo de Kobe", "new name in the rooms")
	rename_answer = {"ok": false, "error": "name_cooldown"}
	acc.on_action(5, "account_rename", JSON.stringify({"name": "Corvo de Nara"}))
	check(String(sent.back()[2][0]).contains("30 dias"), "30-day rule explained")
	rename_answer = {"ok": true}
	_done(acc)


func test_name_rules() -> void:
	for ok in ["Tigre de Osaka", "João Caminhão", "R2-D2_x", "Curitiba", "Ana", "Maçã Verde 77"]:
		check_eq(NameRules.check(ok), "", "ok: " + ok)
	check_eq(NameRules.check("  Lobo    de   Kobe "), "", "extra spaces are cleaned")
	check_eq(NameRules.clean("  Lobo    de   Kobe "), "Lobo de Kobe", "clean")
	var bad: Dictionary = {"": "empty", "Al": "short", "Nome Muito Comprido X": "long", "<b>oi</b>": "chars",
			"Tigre#1": "chars", "p0rra": "blocked", "C4r4lh0 Total": "blocked", "Rei do cu": "blocked",
			"Admin": "reserved", "Suporte Oficial": "reserved", "日本語名": "chars"}
	for k in bad:
		check_eq(NameRules.check(String(k)), String(bad[k]), "refused: " + String(k))
	var rng := RandomNumberGenerator.new()
	rng.seed = 456
	for i in 30:
		var n: String = NameRules.random_name(rng, "pt-BR" if i % 2 == 0 else "en")
		check(NameRules.check(n) == "" and n.length() <= NameRules.MAX_LEN, "random name ok: " + n)


func test_onboarding_choice() -> void:
	var order: Array[String] = OnboardingChoice.cab_order()
	check_eq(order[0], CabCatalog.DEFAULT, "default cab first")
	check_eq(order.back(), "americana", "paid cab last")
	check_eq(order.size(), CabCatalog.IDS.size(), "every cab listed")
	var combos: Array[Dictionary] = OnboardingChoice.color_combos(0)
	check_eq(combos.size(), 4, "fame 0: white and graphite, 4 pairs")
	for c in combos:
		check(String(c["cab"]) in OnboardingChoice.free_paints(0) and String(c["body"]) in OnboardingChoice.free_paints(0),
				"only free colours")
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	gs.new_profile()
	gs.profile["cab"] = "americana"
	gs.profile["body"] = "longo"
	var p: Dictionary = OnboardingChoice.payload(gs, "  Ana  ", false)
	check_eq([p["name"], p["cab"], p["body"], p["protagonist"]], ["Ana", "chata", "leve", "male_protagonist"],
			"payload clamped to what the sign-up allows")
	check(OnboardingChoice.parse(JSON.stringify(p)).size() > 0, "server reads it")
	check(OnboardingChoice.parse("[1,2]").is_empty() and OnboardingChoice.parse("x".repeat(3000)).is_empty(), "junk refused")
	check(OnboardingChoice.is_returning({"fame": 3}) and not OnboardingChoice.is_returning(gs.profile), "returning player")
	gs.new_profile()
