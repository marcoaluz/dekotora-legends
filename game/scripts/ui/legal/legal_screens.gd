class_name LegalScreens
extends RefCounted
## T-541: the contents of the light warning, the age screen (Tela 1), the rules of the band (with the terms line, Tela 4)
## and the under-13 block (Tela 2a), built on the LegalFlow plate. Texts in data/i18n (legal.*).
## Neutral age screen: nothing pre-selected, no hint of the "right" answer; 12 month keys + the year typed (4 digits).

## Tests replace it (FECHAR O JOGO must not close the test run).
static var quit_fn: Callable = func() -> void: (Engine.get_main_loop() as SceneTree).quit()


# ---------------------------------------------------------------- light warning (4.9)

static func lights(f: LegalFlow) -> void:
	f.set_title(Tr.t("legal.lights.title"))
	f.text(Tr.t("legal.lights.text"))
	f.text(Tr.t("legal.lights.where"), KitPalette.TEXT_DIM, 14)
	var s: Node = f.get_node_or_null("/root/Settings")
	var red: Button = f.key(Tr.t("legal.lights.reduce"), "zap", false, false, "Reduce")
	red.custom_minimum_size.x = 230
	red.disabled = s == null or (bool(s.get("fx_reduce_flash")) and bool(s.get("fx_ui_reduce")))
	red.pressed.connect(func() -> void:
		s.set("fx_reduce_flash", true)
		s.set("fx_ui_reduce", true)
		OptionsKit.save()
		red.disabled = true
		f.say(Tr.t("legal.lights.reduced")))
	f.spacer()
	var ok: Button = f.key(Tr.t("legal.lights.ok"), "", true, true, "Ok")
	ok.pressed.connect(func() -> void:
		LegalGate.state().lights_seen = true
		LegalGate.save()
		f.advance())
	f.focus(ok)


# ---------------------------------------------------------------- age (Tela 1)

static func age(f: LegalFlow, fix: bool) -> void:
	f.set_title(Tr.t("legal.age.fix_title" if fix else "legal.age.title"))
	var q: Label = f.text(Tr.t("legal.age.question"), KitPalette.GOLD_LIGHT, 20, true)
	q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var chosen: Array = [0]                                  # month 1..12 (0 = none yet)
	f.set_meta("month", 0)
	var grid := GridContainer.new()
	grid.name = "Months"
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	f.body.add_child(grid)
	var keys: Array[Button] = []
	for m in range(1, 13):
		var b: Button = GarageKeys.choice(Tr.t("legal.month.%d" % m), false, 86.0, 38.0)
		b.name = "Month_%d" % m
		b.pressed.connect(func() -> void:
			chosen[0] = m
			f.set_meta("month", m)
			for k in keys:
				GarageKeys.style(k, k == b))
		grid.add_child(b)
		keys.append(b)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	f.body.add_child(row)
	var yl: Label = KitPalette.label(Tr.t("legal.age.year"), KitPalette.text(true), 17, KitPalette.TEXT)
	yl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(yl)
	var year: LineEdit = digits_field(4, false, 130.0)
	year.name = "Year"
	year.placeholder_text = Tr.t("legal.age.year_hint")
	row.add_child(year)
	var why: Label = f.text(Tr.t("legal.age.why"), KitPalette.TEXT_DIM, 14)
	why.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var links: HBoxContainer = LegalLinks.keys(["privacy"])
	links.alignment = BoxContainer.ALIGNMENT_CENTER
	f.body.add_child(links)
	if fix:
		var back: Button = f.key(Tr.t("menu.back"), "chevron-left", false, true, "Back")
		back.pressed.connect(func() -> void:
			var from: String = String(f.get_meta("fix_from", ""))
			if from == "":
				f.finish(true)
			else:
				f.show_step(from))
	f.spacer()
	var go: Button = f.key(Tr.t("legal.age.continue"), "", true, false, "Continue")
	go.pressed.connect(func() -> void: submit_age(f, int(chosen[0]), year.text, fix))
	year.text_submitted.connect(func(_t: String) -> void: go.grab_focus())
	f.focus(go)                                              # never a month: the focus ring would look like a pick


## CONTINUAR of the age screen. Returns the band ("" = the answer was not accepted; the message says why).
static func submit_age(f: LegalFlow, month: int, year_text: String, fix: bool) -> String:
	var ym: Vector2i = LegalGate.year_month()
	var y: int = int(year_text) if year_text.strip_edges().is_valid_int() else 0
	if month < 1 or y <= 0:
		f.say(Tr.t("legal.age.missing"))
		return ""
	if not AgeRules.valid_birth(y, month, ym.x, ym.y):
		f.say(Tr.t("legal.age.invalid"))
		return ""
	var b: String = LegalGate.declare(month, y)
	if fix:
		f.only_one = false                                  # a correction goes on to the rules of the new band
	f.advance()
	return b


# ---------------------------------------------------------------- the rules of the band (+ Tela 4)

static func rules(f: LegalFlow) -> void:
	var b: String = LegalGate.band()
	var st: LegalState = LegalGate.state()
	f.set_title(Tr.t("legal.rules.title"))
	var head: Label = f.text(Tr.t("legal.rules.band." + b), KitPalette.GOLD, 18, true)
	head.name = "Band"
	var w: PanelContainer = GarageKit.well(KitPalette.NAVY, 4)
	f.body.add_child(w)
	var inner: VBoxContainer = w.get_meta("inner") as VBoxContainer
	var adult: bool = b == AgeRules.ADULT
	var limit: String = ShopTabs.brl(LegalGate.limit_cents())
	inner.add_child(GarageKit.engraved(Tr.t("legal.rules.can"), "", 12))
	for k in (["legal.rules.adult_play", "legal.rules.adult_online", "legal.rules.adult_buy"] if adult
			else ["legal.rules.minor_play"]):
		_lamp(inner, Tr.t(k), KitPalette.LED_GREEN)
	if not adult:
		inner.add_child(GarageKit.engraved(Tr.t("legal.rules.needs"), "", 12))
		_lamp(inner, Tr.t("legal.rules.minor_online"), KitPalette.LED_AMBER)
		_lamp(inner, Tr.t("legal.rules.minor_buy", [limit]), KitPalette.LED_AMBER)
		_lamp(inner, Tr.t("legal.rules.minor_who"), KitPalette.LED_AMBER)
	if adult:
		var t: Label = f.text(Tr.t("legal.rules.terms_line"), KitPalette.TEXT, 15, true)
		t.name = "TermsLine"
		f.body.add_child(LegalLinks.keys(["terms", "privacy", "purchases"]))
	else:
		f.text(Tr.t("legal.rules.minor_next"), KitPalette.TEXT_DIM, 14)
	if st.can_correct(LegalGate.now()):
		var fx: Button = f.key(Tr.t("legal.rules.fix"), "rotate-ccw", false, false, "Fix")
		fx.custom_minimum_size.x = 200
		fx.pressed.connect(func() -> void:
			f.set_meta("fix_from", "rules")
			f.show_step("fix"))
	f.spacer()
	var go: Button = f.key(Tr.t("legal.age.continue"), "", true, false, "Continue")
	go.pressed.connect(func() -> void: confirm_rules(f))
	f.focus(go)


## CONTINUAR of the rules: remembers the band shown; an adult accepts the terms here (version of legal_links.json).
static func confirm_rules(f: LegalFlow) -> void:
	var b: String = LegalGate.band()
	var st: LegalState = LegalGate.state()
	st.rules_seen = b
	if b == AgeRules.ADULT:
		st.accept_terms(LegalLinks.terms_version(), LegalGate.now())
	LegalGate.save()
	f.advance()


static func _lamp(box: Control, txt: String, col: Color) -> void:
	var l: Label = GarageKit.lamp_text(box, txt, col, 15)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 120
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL


# ---------------------------------------------------------------- under 13 (Tela 2a)

static func block(f: LegalFlow) -> void:
	f.set_title(Tr.t("legal.block.title"))
	var t: Label = f.text(Tr.t("legal.block.text"), KitPalette.TEXT, 19)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if LegalGate.state().can_correct(LegalGate.now()):
		var fx: Button = f.key(Tr.t("legal.rules.fix"), "rotate-ccw", false, false, "Fix")
		fx.custom_minimum_size.x = 200
		fx.pressed.connect(func() -> void:
			f.set_meta("fix_from", "block")
			f.show_step("fix"))
	f.spacer()
	var q: Button = f.key(Tr.t("legal.block.quit"), "log-out", false, true, "Quit")
	q.custom_minimum_size.x = 220
	q.pressed.connect(func() -> void:
		quit_fn.call()
		f.finish(false))
	f.focus(q)


## A field that takes only digits (year, PIN): numeric keyboard on the phone, panel font.
static func digits_field(max_len: int, secret: bool, w: float) -> LineEdit:
	var e := LineEdit.new()
	e.max_length = max_len
	e.secret = secret
	e.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	e.alignment = HORIZONTAL_ALIGNMENT_CENTER
	e.custom_minimum_size = Vector2(w, 42)
	e.add_theme_font_override("font", KitPalette.mono())
	e.add_theme_font_size_override("font_size", 22)
	e.text_changed.connect(func(t: String) -> void:
		var clean: String = ""
		for ch in t:
			if ch >= "0" and ch <= "9":
				clean += ch
		if clean != t:
			e.text = clean
			e.caret_column = clean.length())
	return e
