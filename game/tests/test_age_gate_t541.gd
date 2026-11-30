extends TestCase
## T-541: age screen, rules of each band, guardian's authorization and PIN, online / shop rules, the 24-hour correction,
## an old profile asked once, and the automations never stopped by it. LegalGate runs on a test file of its own
## (user://test_age_gate_t541/): the real legal.json, settings.cfg and the save of the player are never written.

const IN_TREE := true
const DIR := "user://test_age_gate_t541/"

var _now: int = 0


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func _unix(y: int, m: int, d: int = 15) -> int:
	return int(Time.get_unix_time_from_datetime_dict({"year": y, "month": m, "day": d, "hour": 12, "minute": 0, "second": 0}))


## A clean legal state on the test file, the rules on, the clock at 15/11/2026.
func _begin(enforce: bool = true) -> LegalState:
	DirAccess.make_dir_recursive_absolute(DIR)
	var d := DirAccess.open(DIR)
	if d != null:
		for f in d.get_files():
			d.remove(f)
	_now = _unix(2026, 11)
	LegalGate.clock = func() -> int: return _now
	LegalLinks.testing = true
	LegalLinks.test_opened.clear()
	LegalScreens.quit_fn = func() -> void: pass
	return LegalGate.use_for_tests(DIR + "legal.json", enforce)


func _end() -> void:
	LegalGate.reset_tests()
	LegalLinks.testing = false
	LegalScreens.quit_fn = func() -> void: (Engine.get_main_loop() as SceneTree).quit()


func _press(root: Node, n: String) -> bool:
	var b: Button = root.find_child(n, true, false) as Button
	if b == null:
		return false
	b.pressed.emit()
	return true


func _file() -> String:
	return FileAccess.get_file_as_string(DIR + "legal.json")


# ---------------------------------------------------------------- pure rules

func test_bands_and_month_borders() -> void:
	var cat: ShopCatalog = ShopCatalog.main()
	check_eq([AgeRules.MIN_AGE, AgeRules.ADULT_AGE], [cat.min_age, cat.adult_age], "ages = data/shop/catalog.tres")
	check_eq(AgeRules.band_for(2013, 11, 2026, 11), AgeRules.UNDER13, "13th birthday month: not yet (day unknown)")
	check_eq(AgeRules.band_for(2013, 11, 2026, 12), AgeRules.TEEN_LOW, "the month after: 13")
	check_eq(AgeRules.band_for(2013, 10, 2026, 11), AgeRules.TEEN_LOW, "born a month earlier: 13")
	check_eq(AgeRules.band_for(2010, 11, 2026, 11), AgeRules.TEEN_LOW, "15 in the 16th birthday month")
	check_eq(AgeRules.band_for(2010, 11, 2026, 12), AgeRules.TEEN_HIGH, "16 the month after")
	check_eq(AgeRules.band_for(2008, 11, 2026, 11), AgeRules.TEEN_HIGH, "17 in the 18th birthday month")
	check_eq(AgeRules.band_for(2008, 11, 2027, 1), AgeRules.ADULT, "18 later")
	check_eq(AgeRules.band_for(2008, 12, 2026, 11), AgeRules.TEEN_HIGH, "17")
	check_eq(AgeRules.band_for(1980, 1, 2026, 11), AgeRules.ADULT, "adult")
	check_eq(AgeRules.band_for(2026, 12, 2026, 11), "", "future date refused")
	check_eq(AgeRules.band_for(2000, 13, 2026, 11), "", "month 13 refused")
	check_eq(AgeRules.band_for(2000, 0, 2026, 11), "", "month 0 refused")
	check_eq(AgeRules.band_for(1925, 5, 2026, 11), "", "older than 100 years refused")
	check_eq(AgeRules.band_from_range(18, -1), AgeRules.ADULT, "Play signal 18+")
	check_eq(AgeRules.band_from_range(16, 17), AgeRules.TEEN_HIGH, "Play signal 16-17")
	check_eq(AgeRules.band_from_range(13, 15), AgeRules.TEEN_LOW, "Play signal 13-15")
	check_eq(AgeRules.band_from_range(0, 12), AgeRules.UNDER13, "Play signal 0-12")
	check_eq(AgeRules.band_from_range(-1, -1), "", "no signal")


func test_rules_of_each_band() -> void:
	var lim: int = ShopCatalog.main().minor_monthly_limit_brl_cents
	check_eq(lim, 10000, "R$ 100 a month (Marco, T-491)")
	var u: Dictionary = AgeRules.rules(AgeRules.UNDER13, {}, lim)
	check(not bool(u["play"]) and not bool(u["online"]) and not bool(u["purchases"]), "under 13: blocked")
	var a: Dictionary = AgeRules.rules(AgeRules.ADULT, {}, lim)
	check(bool(a["online"]) and bool(a["purchases"]) and bool(a["big_pack"]) and int(a["limit_cents"]) == 0, "adult: everything")
	var m: Dictionary = AgeRules.rules(AgeRules.TEEN_LOW, {}, lim)
	check(bool(m["play"]) and not bool(m["online"]) and not bool(m["purchases"]) and bool(m["needs_guardian"]),
			"13-17 without authorization: offline, no purchases")
	var c: Dictionary = {"at": 5, "online": true, "purchases": false}
	var ma: Dictionary = AgeRules.rules(AgeRules.TEEN_HIGH, c, lim)
	check(bool(ma["online"]) and not bool(ma["purchases"]) and not bool(ma["needs_guardian"]) and not bool(ma["big_pack"]),
			"authorized: online on, purchases off by default, no R$ 250 pack")
	c["revoked"] = true
	check(not bool(AgeRules.rules(AgeRules.TEEN_HIGH, c, lim)["online"]), "taken back: online off again")
	check_eq([AgeRules.shop_age(AgeRules.ADULT), AgeRules.shop_age(AgeRules.TEEN_LOW), AgeRules.shop_age("")], [18, 13, -1], "shop ages")


func test_pin_only_as_hash() -> void:
	check(AgeRules.valid_pin("0427") and not AgeRules.valid_pin("123") and not AgeRules.valid_pin("12a4")
			and not AgeRules.valid_pin("12345") and not AgeRules.valid_pin("-123"), "4 numbers")
	var st: LegalState = _begin()
	LegalGate.declare(3, 2012)
	st.authorize("0427", true, false, 10000, "1.0", _now)
	LegalGate.save()
	check(AgeRules.pin_ok("0427", st.consent) and not AgeRules.pin_ok("0428", st.consent), "PIN checks")
	check(not _file().contains("0427"), "the PIN itself is never written")
	check(String(st.consent["method"]) == "pin_device" and String(st.consent["version"]) == "1.0", "method and terms version kept")
	st.change_pin("9911")
	check(AgeRules.pin_ok("9911", st.consent) and not AgeRules.pin_ok("0427", st.consent), "PIN changed")
	_end()


# ---------------------------------------------------------------- state, correction, birthday

func test_minimal_record_and_24h_correction() -> void:
	var st: LegalState = _begin()
	check_eq(LegalGate.declare(5, 2016), AgeRules.UNDER13, "10 years old")
	var d: Dictionary = JSON.parse_string(_file())
	check(not d.has("birth_year") and not d.has("birth_month") and String(d["band"]) == AgeRules.UNDER13,
			"under 13: only the band (and when) is kept")
	check(st.can_correct(_now + 3600), "first correction free within 24 h")
	check_eq(LegalGate.declare(5, 2006), AgeRules.ADULT, "corrected")
	check(st.corrected and not st.can_correct(_now + 3600), "only once")
	var st2: LegalState = _begin()
	LegalGate.declare(5, 2011)
	check(not st2.can_correct(_now + 25 * 3600), "after 24 h: only by support")
	var d2: Dictionary = JSON.parse_string(_file())
	check_eq([int(d2["birth_month"]), int(d2["birth_year"]), String(d2["source"])], [5, 2011, "declared"], "13-17: month/year + origin")
	var again := LegalState.new(DIR + "legal.json")
	again.load_state()
	check_eq([again.band, again.birth_year, again.declared_at], [AgeRules.TEEN_LOW, 2011, _now], "read back")
	_end()


func test_birthday_moves_the_band() -> void:
	var st: LegalState = _begin()
	st.lights_seen = true
	LegalGate.declare(11, 2008)                  # 17 in November 2026
	check_eq(LegalGate.band(), AgeRules.TEEN_HIGH, "17")
	st.rules_seen = AgeRules.TEEN_HIGH
	st.deferred_at = _now
	check_eq(LegalGate.needed_step(), "", "nothing to ask")
	_now = _unix(2026, 12)
	check_eq(LegalGate.band(), AgeRules.ADULT, "birthday month passed: 18")
	check_eq(LegalGate.needed_step(), "rules", "the rules of the new band (and the terms) show once")
	check(LegalGate.online_ok(), "an adult: online follows the band")
	_end()


# ---------------------------------------------------------------- the gate

func test_opening_steps() -> void:
	var st: LegalState = _begin()
	check_eq(LegalGate.needed_step(), "lights", "light warning first")
	st.lights_seen = true
	check_eq(LegalGate.needed_step(), "age", "then the age (old profiles too: no record = ask once)")
	check(LegalGate.wanted(PackedStringArray()), "the screen shows")
	LegalGate.declare(4, 2011)
	check_eq(LegalGate.needed_step(), "rules", "rules of the band")
	st.rules_seen = LegalGate.band()
	check_eq(LegalGate.needed_step(), "guardian", "13-17: guardian")
	st.deferred_at = _now
	check_eq(LegalGate.needed_step(), "", "played without authorization: not again at the opening")
	check_eq(LegalGate.online_reason(), "guardian", "... but the online asks it again")
	var st2: LegalState = _begin()
	st2.lights_seen = true
	LegalGate.play_signal = func() -> Dictionary: return {"lower": 18, "upper": -1}
	check_eq(LegalGate.needed_step(), "rules", "a Play signal skips the age screen")
	check_eq(st2.source, AgeRules.SOURCE_PLAY, "origin play_signal")
	_end()


func test_automations_are_never_stopped() -> void:
	LegalGate.reset_tests()
	check(not LegalGate.enforced(PackedStringArray()), "headless (tests, server, bots): not enforced")
	check(not LegalGate.wanted(PackedStringArray()), "no screen")
	check(LegalGate.online_ok(), "online open")
	check_eq(LegalGate.shop_age(), -1, "shop as before")
	check(not LegalGate.enforced(PackedStringArray(["--server"])), "--server")
	_begin()
	LegalGate._debug = 1
	check(LegalGate.skip_args(PackedStringArray(["--shot=/tmp/a.png"])), "debug build: captures skip")
	check(LegalGate.skip_args(PackedStringArray(["--cinema=x"])), "debug build: cinema skips")
	check_eq(LegalGate.forced_step(PackedStringArray(["--legal=guardian"])), "guardian", "debug capture of a step")
	LegalGate._debug = 0
	check(not LegalGate.skip_args(PackedStringArray(["--shot=/tmp/a.png", "--no-welcome", "--screen=options"])),
			"public build: no argument skips the screen")
	check_eq(LegalGate.forced_step(PackedStringArray(["--legal=guardian"])), "", "public build: no capture entry")
	check(not TitleLayout.should_show(PackedStringArray(["--legal=age"]), false, false), "captures of these screens skip the title")
	_end()


func test_online_and_shop_rules() -> void:
	var st: LegalState = _begin()
	st.lights_seen = true
	check_eq(LegalGate.online_reason(), "age", "no age: online asks it")
	check_eq(LegalGate.real_money_refusal(499, null, {}), "age", "no age: no purchase")
	LegalGate.declare(1, 2012)
	check(not LegalGate.online_ok() and LegalGate.online_reason() == "guardian", "13-17 w/o authorization: online closed")
	check_eq(LegalGate.shop_age(), 13, "shop treats as minor")
	var cat: ShopCatalog = ShopCatalog.main()
	var big: GemPackDef = null
	for p in cat.packs:
		if p.hidden_for_minors:
			big = p
	check(big != null and not cat.visible_packs(LegalGate.shop_age()).has(big), "R$ 250 pack hidden for 13-17")
	check_eq(LegalGate.real_money_refusal(499, null, {}), "needs_guardian", "purchases off")
	check(ShopEntry.legal_step("loja") == "" or ShopFlags.is_on("loja_gemas"), "the 'Em breve' door asks nothing")
	st.authorize("1234", false, true, 10000, "1.0", _now)
	check_eq(LegalGate.online_reason(), "guardian_off", "guardian kept the online off")
	check_eq(LegalGate.real_money_refusal(499, null, {}), "", "purchases on: small purchase ok")
	check_eq(LegalGate.real_money_refusal(big.brl_ref_cents, big, {}), "hidden_for_minors", "never the R$ 250 pack")
	var prof: Dictionary = {}
	var w: Dictionary = Wallet.ensure(prof)
	w["receipts"] = {"t1": {"product": cat.season_pass.premium_product_id, "state": "purchased", "at": _now - 3600},
		"t2": {"product": cat.season_pass.premium_product_id, "state": "purchased", "at": _unix(2026, 9)}}
	check_eq(LegalGate.spent_month_cents(prof), cat.season_pass.premium_brl_ref_cents, "only this month counts")
	check_eq(LegalGate.real_money_refusal(5500, null, prof), "monthly_limit", "R$ 100 a month")
	st.set_choice("online", true, 10000)
	check(LegalGate.online_ok(), "guardian turned the online on")
	LegalGate.declare(1, 1990)
	check(LegalGate.online_ok() and LegalGate.shop_age() == 18 and cat.visible_packs(18).has(big), "adult: online, R$ 250 pack shown")
	check_eq(LegalGate.real_money_refusal(big.brl_ref_cents, big, prof), "", "adult: no age refusal (real money stays locked by ShopFlags)")
	var st3: LegalState = _begin()
	st3.lights_seen = true
	LegalGate.declare(1, 2018)
	check_eq(LegalGate.online_reason(), "blocked", "under 13")
	_end()


func test_links() -> void:
	_begin()
	check_eq(LegalLinks.url("terms", "pt-BR"), "https://chrome-dynasty.vercel.app/legal/termos.html", "terms pt")
	check_eq(LegalLinks.url("privacy", "en"), "https://chrome-dynasty.vercel.app/legal/privacidade-en.html", "privacy en")
	check_eq(LegalLinks.url("guardian", "pt-BR"), "https://chrome-dynasty.vercel.app/legal/responsavel.html", "guardian page")
	check_eq(LegalLinks.terms_version(), "1.0", "version = docs/legal/dados.json")
	_end()


# ---------------------------------------------------------------- the screens

func test_adult_flow_on_screen() -> void:
	_begin()
	var f: LegalFlow = LegalFlow.make()
	_root().add_child(f)
	var done: Array = []
	f.finished.connect(func(ok: bool) -> void: done.append(ok))
	check_eq(f.step, "lights", "light warning")
	check(_press(f, "Ok"), "ENTENDI")
	check_eq(f.step, "age", "age screen")
	check(int(f.get_meta("month")) == 0 and (f.find_child("Year", true, false) as LineEdit).text == "", "nothing pre-selected")
	_press(f, "Continue")
	check_eq(f.message.text, Tr.t("legal.age.missing"), "both needed")
	_press(f, "Month_5")
	(f.find_child("Year", true, false) as LineEdit).text = "1990"
	_press(f, "Continue")
	check_eq(f.step, "rules", "rules")
	check(f.find_child("TermsLine", true, false) != null, "terms line for adults")
	_press(f, "Link_terms")
	check_eq(LegalLinks.test_opened, ["https://chrome-dynasty.vercel.app/legal/termos.html"], "Termos opens the page")
	_press(f, "Continue")
	check_eq(done, [true], "goes on")
	check_eq([LegalGate.state().terms_version, LegalGate.needed_step()], ["1.0", ""], "terms accepted, nothing left")
	_end()


func test_minor_flow_authorization() -> void:
	var st: LegalState = _begin()
	st.lights_seen = true
	var f: LegalFlow = LegalFlow.make()
	_root().add_child(f)
	var done: Array = []
	f.finished.connect(func(ok: bool) -> void: done.append(ok))
	LegalScreens.submit_age(f, 2, "2012", false)
	check_eq(f.step, "rules", "rules")
	check(f.find_child("TermsLine", true, false) == null, "a minor does not accept the terms himself")
	_press(f, "Continue")
	check_eq(f.step, "guardian", "guardian screen")
	check(not GuardianScreens.authorize(f, "1234", "1234") and f.message.text == Tr.t("legal.guardian.need_declare"), "declaration first")
	(f.find_child("Declare", true, false) as MetalSwitch).button_pressed = true
	check(not GuardianScreens.authorize(f, "12", "12") and f.message.text == Tr.t("legal.guardian.pin_bad"), "4 numbers")
	check(not GuardianScreens.authorize(f, "1234", "1235") and f.message.text == Tr.t("legal.guardian.pin_diff"), "same PIN twice")
	_press(f, "Buy1")
	check(GuardianScreens.authorize(f, "1234", "1234"), "authorized")
	check_eq(done, [true], "goes on")
	var c: Dictionary = LegalGate.state().consent
	check(bool(c["online"]) and bool(c["purchases"]) and int(c["limit_cents"]) == 10000, "choices kept")
	check(LegalGate.online_ok(), "online open now")
	check(not _file().contains("\"1234\""), "no PIN in the file")
	_end()


func test_minor_plays_later_and_panel() -> void:
	var st: LegalState = _begin()
	st.lights_seen = true
	LegalGate.declare(2, 2012)
	st.rules_seen = LegalGate.band()
	var f: LegalFlow = LegalFlow.make("guardian", true)
	_root().add_child(f)
	_press(f, "Later")
	check(st.deferred_at > 0 and not LegalGate.online_ok(), "offline, the screen comes back at the online")
	st.authorize("4321", true, false, 10000, "1.0", _now)
	st.add_play(2400, LegalGate.local_unix())
	var p: LegalFlow = LegalFlow.make("pin", true)
	_root().add_child(p)
	check(not GuardianScreens.check_pin(p, "0000") and p.message.text == Tr.t("legal.panel.pin_wrong"), "wrong PIN")
	check(GuardianScreens.check_pin(p, "4321") and p.step == "panel", "panel")
	check(p.find_child("PlayTime", true, false) != null, "play time row")
	st.add_play(600, LegalGate.local_unix() - 86400)
	check_eq(AgeRules.play_totals(st.play, LegalGate.local_unix()), Vector2i(2400, 3000), "adding an older day keeps today")
	_press(p, "Online1")
	check(not bool(st.consent["online"]) and not LegalGate.online_ok(), "guardian turns the online off")
	check(GuardianScreens.change_pin(p, "5555", "5555") and AgeRules.pin_ok("5555", st.consent), "PIN changed")
	GuardianScreens.revoke(p)
	check(not AgeRules.authorized(st.consent) and LegalGate.needed_step() == "guardian", "taken back: asked again")
	check_eq(AgeRules.play_totals({AgeRules.day_key(_now): 2400, AgeRules.day_key(_now - 86400): 600,
			AgeRules.day_key(_now - 8 * 86400): 999}, _now), Vector2i(2400, 3000), "today and 7 days")
	_end()


func test_block_keeps_profile() -> void:
	var st: LegalState = _begin()
	st.lights_seen = true
	var gs: Node = _root().get_node("GameState")
	var before: String = JSON.stringify(gs.profile)
	var quits: Array = [0]
	LegalScreens.quit_fn = func() -> void: quits[0] += 1
	var f: LegalFlow = LegalFlow.make()
	_root().add_child(f)
	var done: Array = []
	f.finished.connect(func(ok: bool) -> void: done.append(ok))
	LegalScreens.submit_age(f, 6, "2016", false)
	check_eq(f.step, "block", "under 13: block screen")
	check(f.find_child("Fix", true, false) != null, "first 24 h: the date can be fixed")
	_press(f, "Quit")
	check_eq([quits[0], done], [1, [false]], "FECHAR O JOGO")
	check_eq(JSON.stringify(gs.profile), before, "the profile is not touched")
	check_eq(LegalGate.needed_step(), "block", "next opening: blocked again")
	_end()


func test_touched_scripts_compile() -> void:
	for p in ["res://scripts/ui/lobby_screen.gd", "res://scripts/ui/shop/vip_screen.gd", "res://scripts/ui/shop/shop_entry.gd",
			"res://scripts/ui/shop/shop_screen.gd", "res://scripts/ui/main_menu.gd", "res://scripts/account/legal/play_clock.gd",
			"res://scripts/ui/legal/legal_options.gd", "res://scripts/ui/options_pages.gd"]:
		var s: GDScript = load(p) as GDScript
		check(s != null and s.can_instantiate(), "compiles: " + p)
