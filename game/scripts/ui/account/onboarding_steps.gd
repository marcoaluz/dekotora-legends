class_name OnboardingSteps
extends RefCounted
## T-456: the content of each sign-up step (OnboardingFlow builds the plate, the keys and the order).
## Choices go straight to GameState (select_cab, select_body, set_paint), the same calls of the garage.


static func _hint(box: VBoxContainer, txt: String) -> Label:
	var l: Label = KitPalette.label(txt, KitPalette.text(), 14, KitPalette.TEXT_DIM)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 300
	box.add_child(l)
	return l


static func _choice(box: VBoxContainer, txt: String, icon_name: String, on: bool) -> Button:
	var b: Button = GarageKeys.key(txt, icon_name, on, 42.0, 16, true)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	box.add_child(b)
	return b


## Lights the lamp of the chosen key only.
static func _light(keys: Array[Button], chosen: Button) -> void:
	for k in keys:
		if is_instance_valid(k):
			GarageKeys.style(k, k == chosen)


# ---------------------------------------------------------------- name

static func name_step(f: OnboardingFlow, box: VBoxContainer) -> void:
	var edit := LineEdit.new()
	edit.name = "NameEdit"
	edit.text = f.name_text
	edit.placeholder_text = Tr.t("onboard.name_placeholder")
	edit.max_length = NameRules.MAX_LEN
	edit.custom_minimum_size = Vector2(0, 48)
	edit.add_theme_font_size_override("font_size", 20)
	edit.text_changed.connect(func(t: String) -> void:
		f.name_text = t
		f.say(""))
	edit.text_submitted.connect(func(_t: String) -> void: f.go_next())
	box.add_child(edit)
	var roll: Button = GarageKeys.key(Tr.t("onboard.name_random"), "rotate-ccw", false, 44.0, 16, false)
	roll.name = "Random"
	roll.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	roll.custom_minimum_size.x = 180
	roll.pressed.connect(func() -> void:
		edit.text = NameRules.random_name(f.rng, Tr.language())
		f.name_text = edit.text
		f.say(""))
	box.add_child(roll)
	_hint(box, Tr.t("onboard.name_hint"))
	edit.grab_focus.call_deferred()


# ---------------------------------------------------------------- voice (T-461; T-484: kit VoicePicker)

static func voice_step(f: OnboardingFlow, box: VBoxContainer) -> void:
	_hint(box, Tr.t("onboard.voice_hint"))
	var vp: VoicePicker = VoicePicker.make(f.gs, 15)
	box.add_child(vp)
	vp.apply_debug_args()


# ---------------------------------------------------------------- cab

static func cab_step(f: OnboardingFlow, box: VBoxContainer) -> void:
	var keys: Array[Button] = []
	var current: String = CabCatalog.normalize(f.gs.profile.get("cab", CabCatalog.DEFAULT))
	for id in OnboardingChoice.cab_order():
		var locked: bool = OnboardingChoice.is_premium_cab(id)
		var txt: String = Tr.t("onboard.cab_locked_tag", [Tr.t("cab." + id)]) if locked else Tr.t("cab." + id)
		var b: Button = _choice(box, txt, "lock" if locked else "truck", false)
		b.name = "Cab_" + id
		b.tooltip_text = Tr.t("cab.desc." + id)
		keys.append(b)
		b.pressed.connect(func() -> void:
			if locked:
				f.say(Tr.t("onboard.cab_locked"))        # never opens the shop during the sign-up
				return
			f.gs.select_cab(id)
			f.changed_truck()
			_light(keys, b)
			f.say(""))
		if id == current and not locked:
			_light.call_deferred(keys, b)
	_hint(box, Tr.t("onboard.cab_hint"))


# ---------------------------------------------------------------- first truck

static func body_step(f: OnboardingFlow, box: VBoxContainer) -> void:
	var keys: Array[Button] = []
	var current: String = String(f.gs.profile.get("body", "base"))
	if not current in OnboardingChoice.START_BODIES:
		current = OnboardingChoice.START_BODIES[0]
		f.gs.select_body(current)
		f.changed_truck()
	for id in OnboardingChoice.START_BODIES:
		var bd: BodyDef = BodyDef.find(id)
		var cap: int = int(bd.capacity_t) if bd != null else 0
		var b: Button = _choice(box, "%s  ·  %s" % [Tr.t("onboard.body." + id), Tr.t("onboard.body_cap", [cap])],
				"truck", false)
		b.name = "Body_" + id
		keys.append(b)
		b.pressed.connect(func() -> void:
			f.gs.select_body(id)
			f.changed_truck()
			_light(keys, b))
		if id == current:
			_light.call_deferred(keys, b)
	_hint(box, Tr.t("onboard.body_hint"))


# ---------------------------------------------------------------- colours

static func colors_step(f: OnboardingFlow, box: VBoxContainer) -> void:
	var keys: Array[Button] = []
	var cab_now: String = String(f.gs.paint_of("cab")).to_lower()
	var body_now: String = String(f.gs.paint_of("body")).to_lower()
	for c in OnboardingChoice.color_combos(int(f.gs.fame())):
		var cab_hex: String = String(c["cab"])
		var body_hex: String = String(c["body"])
		var b: Button = _choice(box, Tr.t("onboard.color_combo", [_paint_name(cab_hex), _paint_name(body_hex)]),
				"paintbrush", false)
		b.name = "Colors_%s_%s" % [cab_hex.trim_prefix("#"), body_hex.trim_prefix("#")]
		b.icon = _swatch(cab_hex, body_hex)
		b.add_theme_constant_override("icon_max_width", 34)
		keys.append(b)
		b.pressed.connect(func() -> void:
			f.gs.set_paint("cab", cab_hex)
			f.gs.set_paint("body", body_hex)
			f.changed_truck()
			_light(keys, b))
		if cab_hex == cab_now and body_hex == body_now:
			_light.call_deferred(keys, b)
	_hint(box, Tr.t("onboard.colors_hint"))


static func _paint_name(hex: String) -> String:
	for p in StyleCatalog.PAINTS:
		if String(p["hex"]).to_lower() == hex:
			return Tr.t("paint." + String(p["id"]))
	return hex


## Two-colour chip (cab | box) for the colour keys.
static func _swatch(cab_hex: String, body_hex: String) -> ImageTexture:
	var img := Image.create(34, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0.8))
	img.fill_rect(Rect2i(1, 1, 15, 14), Color(cab_hex))
	img.fill_rect(Rect2i(18, 1, 15, 14), Color(body_hex))
	return ImageTexture.create_from_image(img)


# ---------------------------------------------------------------- summary

static func summary_step(f: OnboardingFlow, box: VBoxContainer) -> void:
	var prot: String = String(f.gs.protagonist())
	var lines: Array = [
		["onboard.summary_name", NameRules.clean(f.name_text)],
		["onboard.summary_char", Tr.t("character.%s.name" % prot) if prot != "" else "-"],
		["onboard.summary_voice", VoicePickList.label(VoiceBank.voice(String(f.gs.player_voice())))],   # T-461
		["onboard.summary_cab", Tr.t("cab." + CabCatalog.normalize(f.gs.profile.get("cab", CabCatalog.DEFAULT)))],
		["onboard.summary_body", Tr.t("onboard.body." + String(f.gs.profile.get("body", "base")))],
	]
	var well: PanelContainer = GarageKit.well(KitPalette.NIGHT, 4)
	box.add_child(well)
	var inner: VBoxContainer = well.get_meta("inner")
	for ln in lines:
		var row := HBoxContainer.new()
		row.add_child(KitPalette.label(Tr.t(String(ln[0])), KitPalette.text(), 15, KitPalette.TEXT_DIM))
		row.add_child(UiKit.spacer())
		row.add_child(KitPalette.label(String(ln[1]), KitPalette.text(true), 16, KitPalette.TEXT))
		inner.add_child(row)
	_hint(box, Tr.t("onboard.summary_hint"))
