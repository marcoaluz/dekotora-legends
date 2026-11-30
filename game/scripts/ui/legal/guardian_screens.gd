class_name GuardianScreens
extends RefCounted
## T-541: the guardian's screens on the LegalFlow plate (docs/TERMOS_LEGAIS.md 2.3):
##   guardian  Tela 2b: declaration, a 4-number PIN (kept only as a salted hash), online on/off, purchases off or on
##             up to the monthly limit (data/shop/catalog.tres), the links; or "play without authorization now".
##   pin       asks the PIN, then `panel`.
##   panel     Tela 3: online, purchases and limit, spent this month, play time today / 7 days, change the PIN, take the
##             authorization back. Every change is saved at once. No daily time limit in this version.


# ---------------------------------------------------------------- Tela 2b

static func guardian(f: LegalFlow) -> void:
	f.set_title(Tr.t("legal.guardian.title"))
	var g: Dictionary = {"declare": false, "online": true, "buy": false}
	f.set_meta("guardian", g)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 16)
	f.body.add_child(cols)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 1.15
	left.add_theme_constant_override("separation", 6)
	cols.add_child(left)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 6)
	cols.add_child(right)
	f.text(Tr.t("legal.guardian.ask"), KitPalette.GOLD, 15, true, left)
	f.text(Tr.t("legal.guardian.what"), KitPalette.TEXT, 14, false, left)
	f.text(Tr.t("legal.guardian.data"), KitPalette.TEXT, 14, false, left)
	var links: HBoxContainer = LegalLinks.keys(["terms", "privacy", "guardian"], 30.0, 12)
	left.add_child(links)
	var dr := HBoxContainer.new()
	dr.name = "DeclareRow"
	dr.add_theme_constant_override("separation", 8)
	left.add_child(dr)
	var sw: MetalSwitch = MetalSwitch.make("", false)
	sw.name = "Declare"
	sw.custom_minimum_size = Vector2(MetalSwitch.SW.x + 4.0, MetalSwitch.SW.y + 8.0)
	sw.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sw.toggled.connect(func(on: bool) -> void: g["declare"] = on)
	dr.add_child(sw)
	f.text(Tr.t("legal.guardian.declare"), KitPalette.TEXT, 14, true, dr)
	f.text(Tr.t("legal.guardian.pin"), KitPalette.TEXT, 14, true, right)
	var pr := HBoxContainer.new()
	pr.add_theme_constant_override("separation", 8)
	right.add_child(pr)
	var pa: LineEdit = LegalScreens.digits_field(AgeRules.PIN_LEN, true, 110.0)
	pa.name = "PinA"
	pa.placeholder_text = Tr.t("legal.guardian.pin_new")
	pr.add_child(pa)
	var pb: LineEdit = LegalScreens.digits_field(AgeRules.PIN_LEN, true, 110.0)
	pb.name = "PinB"
	pb.placeholder_text = Tr.t("legal.guardian.pin_again")
	pr.add_child(pb)
	var limit: String = ShopTabs.brl(LegalGate.limit_cents())
	pair(right, Tr.t("legal.guardian.buy"), [Tr.t("legal.guardian.buy_off"), Tr.t("legal.guardian.buy_on", [limit])],
			0, "Buy", func(i: int) -> void: g["buy"] = i == 1)
	pair(right, Tr.t("legal.guardian.online"), [Tr.t("legal.on"), Tr.t("legal.off")], 0, "Online",
			func(i: int) -> void: g["online"] = i == 0)
	f.text(Tr.t("legal.guardian.later_hint"), KitPalette.TEXT_DIM, 13, false, right)
	var later: Button = f.key(Tr.t("legal.guardian.later"), "", false, true, "Later")
	later.custom_minimum_size.x = 300
	later.pressed.connect(func() -> void: play_later(f))
	f.spacer()
	var go: Button = f.key(Tr.t("legal.guardian.authorize"), "", true, false, "Authorize")
	go.pressed.connect(func() -> void: authorize(f, pa.text, pb.text))
	f.focus(sw)


## AUTORIZAR. Returns true when the authorization was recorded (else the message says what is missing).
static func authorize(f: LegalFlow, pin_a: String, pin_b: String) -> bool:
	var g: Dictionary = f.get_meta("guardian", {}) as Dictionary
	if not bool(g.get("declare", false)):
		f.say(Tr.t("legal.guardian.need_declare"))
		return false
	if not AgeRules.valid_pin(pin_a):
		f.say(Tr.t("legal.guardian.pin_bad"))
		return false
	if pin_a != pin_b:
		f.say(Tr.t("legal.guardian.pin_diff"))
		return false
	LegalGate.state().authorize(pin_a, bool(g["online"]), bool(g["buy"]), LegalGate.limit_cents(),
			LegalLinks.terms_version(), LegalGate.now())
	LegalGate.save()
	f.advance()
	return true


## "Jogar sem autorização agora": offline, no purchases; the screen comes back at the online or the shop.
static func play_later(f: LegalFlow) -> void:
	LegalGate.state().deferred_at = LegalGate.now()
	LegalGate.save()
	f.advance()


## Two panel keys side by side under a caption (the chosen one pressed). Node names <prefix>0 / <prefix>1.
static func pair(box: Control, caption: String, names: Array, selected: int, prefix: String, apply: Callable) -> Array[Button]:
	var cap: Label = KitPalette.label(caption, KitPalette.text(true), 14, KitPalette.TEXT)
	cap.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cap.custom_minimum_size.x = 120
	box.add_child(cap)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)
	var keys: Array[Button] = []
	for i in names.size():
		var b: Button = GarageKeys.choice(String(names[i]), i == selected, 0.0, 36.0)
		b.name = "%s%d" % [prefix, i]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		GarageKeys.fit(b, 13, 10)
		b.pressed.connect(func() -> void:
			for k in keys:
				GarageKeys.style(k, k == b)
			apply.call(i))
		row.add_child(b)
		keys.append(b)
	return keys


# ---------------------------------------------------------------- PIN and Painel do responsável (Tela 3)

static func pin(f: LegalFlow) -> void:
	f.set_title(Tr.t("legal.panel.title"))
	var t: Label = f.text(Tr.t("legal.panel.pin_ask"), KitPalette.TEXT, 17, true)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var e: LineEdit = LegalScreens.digits_field(AgeRules.PIN_LEN, true, 140.0)
	e.name = "Pin"
	e.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	f.body.add_child(e)
	var fg: Label = f.text(Tr.t("legal.panel.forgot"), KitPalette.TEXT_DIM, 13)
	fg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var back: Button = f.key(Tr.t("menu.back"), "chevron-left", false, true, "Back")
	back.pressed.connect(func() -> void: f.finish(true))
	f.spacer()
	var go: Button = f.key(Tr.t("legal.panel.open"), "", true, false, "Open")
	go.pressed.connect(func() -> void: check_pin(f, e.text))
	e.text_submitted.connect(func(txt: String) -> void: check_pin(f, txt))
	f.focus(e)


static func check_pin(f: LegalFlow, txt: String) -> bool:
	if AgeRules.pin_ok(txt, LegalGate.state().consent):
		f.show_step("panel")
		return true
	f.say(Tr.t("legal.panel.pin_wrong"))
	return false


static func panel(f: LegalFlow) -> void:
	var st: LegalState = LegalGate.state()
	var c: Dictionary = st.consent
	f.set_title(Tr.t("legal.panel.title"))
	var w: PanelContainer = GarageKit.well(KitPalette.NAVY, 6)
	f.body.add_child(w)
	var inner: VBoxContainer = w.get_meta("inner") as VBoxContainer
	pair(inner, Tr.t("legal.guardian.online"), [Tr.t("legal.on"), Tr.t("legal.off")],
			0 if bool(c.get("online", false)) else 1, "Online", func(i: int) -> void:
				st.set_choice("online", i == 0, LegalGate.limit_cents())
				LegalGate.save()
				f.say(Tr.t("legal.panel.saved")))
	var limit: String = ShopTabs.brl(LegalGate.limit_cents())
	pair(inner, Tr.t("legal.guardian.buy"), [Tr.t("legal.guardian.buy_off"), Tr.t("legal.guardian.buy_on", [limit])],
			1 if bool(c.get("purchases", false)) else 0, "Buy", func(i: int) -> void:
				st.set_choice("purchases", i == 1, LegalGate.limit_cents())
				LegalGate.save()
				f.say(Tr.t("legal.panel.saved")))
	f.text(Tr.t("legal.panel.no_shop"), KitPalette.TEXT_DIM, 13, false, inner)
	var gs: Node = f.get_node_or_null("/root/GameState")
	var prof: Dictionary = gs.get("profile") if gs != null and gs.get("profile") is Dictionary else {}
	inner.add_child(GarageKit.lcd_row(Tr.t("legal.panel.spent"), ShopTabs.brl(LegalGate.spent_month_cents(prof)),
			KitPalette.LED_AMBER))
	var pt: Vector2i = AgeRules.play_totals(st.play, LegalGate.local_unix())
	var tl: BoxContainer = GarageKit.lcd_row(Tr.t("legal.panel.time"),
			Tr.t("legal.panel.time_value", [AgeRules.hours_text(pt.x), AgeRules.hours_text(pt.y)]), KitPalette.LED_AMBER)
	tl.name = "PlayTime"
	inner.add_child(tl)
	f.text(Tr.t("legal.panel.pin_change"), KitPalette.TEXT, 14, true)
	var pr := HBoxContainer.new()
	pr.add_theme_constant_override("separation", 8)
	f.body.add_child(pr)
	var pa: LineEdit = LegalScreens.digits_field(AgeRules.PIN_LEN, true, 110.0)
	pa.name = "NewPinA"
	pa.placeholder_text = Tr.t("legal.guardian.pin_new")
	pr.add_child(pa)
	var pb: LineEdit = LegalScreens.digits_field(AgeRules.PIN_LEN, true, 110.0)
	pb.name = "NewPinB"
	pb.placeholder_text = Tr.t("legal.guardian.pin_again")
	pr.add_child(pb)
	var save: Button = GarageKeys.key(Tr.t("legal.panel.pin_save"), "lock", false, 42.0, 14, false)
	save.name = "SavePin"
	save.pressed.connect(func() -> void: change_pin(f, pa.text, pb.text))
	pr.add_child(save)
	var rv: Button = f.key(Tr.t("legal.panel.revoke"), "trash", false, false, "Revoke")
	rv.custom_minimum_size.x = 240
	rv.pressed.connect(func() -> void:
		var d: DialogoDekotora = Dialogos.confirmar(Tr.t("legal.panel.revoke_q"), Tr.t("legal.panel.revoke_text"),
				Tr.t("legal.panel.revoke_yes"), Tr.t("menu.cancel"), true, {"nome": "RevokeConfirm", "pai": f})
		d.answered.connect(func(id: String) -> void:
			if id == "sim":
				revoke(f)))
	f.spacer()
	var done: Button = f.key(Tr.t("legal.panel.done"), "", true, true, "Done")
	done.pressed.connect(func() -> void: f.finish(true))
	f.focus(done)


static func change_pin(f: LegalFlow, a: String, b: String) -> bool:
	if not AgeRules.valid_pin(a):
		f.say(Tr.t("legal.guardian.pin_bad"))
		return false
	if a != b:
		f.say(Tr.t("legal.guardian.pin_diff"))
		return false
	LegalGate.state().change_pin(a)
	LegalGate.save()
	f.say(Tr.t("legal.panel.pin_changed"))
	return true


static func revoke(f: LegalFlow) -> void:
	LegalGate.state().revoke(LegalGate.now())
	LegalGate.save()
	f.finish(true)
