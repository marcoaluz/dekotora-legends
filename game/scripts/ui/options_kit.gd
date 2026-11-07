class_name OptionsKit
extends RefCounted
## T-336: the ROWS of the options screen in the UI kit of the T-328 (docs/DIRECAO_UI.md): the cabin's electric panel.
## Every group is an engraved brass tag on the steel plate over a dark glass window (one material per level); inside:
##  - liga/desliga = MetalSwitch (chrome lever + LED) with the option text beside it (tapping the text flips it too);
##  - volumes / touch size = LedSlider (LED segments + chrome knob) with - / + keys and the % in panel digits;
##  - a level (quality, boss difficulty) = LevelSelector (LED blocks lit up to the chosen one);
##  - other choices = panel keys (GarageKeys.choice: the chosen one is pressed, gold, lamp lit);
##  - hints = small printed text.
## Only how things look: each row receives the `apply` of the old screen and saves the settings right after, as before.

const ROW_H: float = 40.0
const LABEL_RATIO: float = 1.0
const CONTROL_RATIO: float = 1.45
const TAP_SLOP: float = 12.0


## Where a change is saved: "" = user://settings.cfg, as always. The tests point it to a file of their own (the
## settings of the player's PC are never written by a test).
static var save_path: String = ""


static func _settings() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("Settings")


static func save() -> void:
	if save_path != "":
		_settings().save_settings(save_path)
	else:
		_settings().save_settings()


## A group: engraved title on the steel + a glass window. Returns the VBox inside the glass.
static func group(box: Control, title: String) -> VBoxContainer:
	var t: HBoxContainer = GarageKit.engraved(title)
	t.name = "GroupTitle"
	box.add_child(t)
	var w: PanelContainer = GarageKit.well(KitPalette.NAVY, 4)
	w.name = "Group"
	(w.get_theme_stylebox("panel") as StyleBox).content_margin_top = 8
	(w.get_theme_stylebox("panel") as StyleBox).content_margin_bottom = 8
	box.add_child(w)
	return w.get_meta("inner") as VBoxContainer


static func _text(txt: String, px: int = 14, bold: bool = false, col: Color = KitPalette.TEXT) -> Label:
	var l: Label = KitPalette.label(txt, KitPalette.text(bold), px, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(60, 0)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l


## Name on the left, the control on the right (returns the HBox of the control side).
static func row(box: Control, txt: String, row_name: String) -> HBoxContainer:
	var r := HBoxContainer.new()
	r.name = row_name
	r.add_theme_constant_override("separation", 10)
	r.custom_minimum_size.y = ROW_H
	var l: Label = _text(txt, 14, true)
	l.name = "OptionName"
	l.size_flags_stretch_ratio = LABEL_RATIO
	r.add_child(l)
	var side := HBoxContainer.new()
	side.add_theme_constant_override("separation", 4)
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.size_flags_stretch_ratio = CONTROL_RATIO
	side.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.add_child(side)
	box.add_child(r)
	return side


static func hint(box: Control, txt: String) -> Label:
	var l: Label = _text(txt, 13, false, KitPalette.TEXT_DIM)
	l.name = "Hint"
	box.add_child(l)
	return l


## Grid for switches side by side (the long list of effects).
static func grid(box: Control, cols: int = 2) -> GridContainer:
	var g := GridContainer.new()
	g.columns = cols
	g.add_theme_constant_override("h_separation", 14)
	g.add_theme_constant_override("v_separation", 2)
	box.add_child(g)
	return g


## Liga/desliga: switch + text. Flipping the switch (or tapping the text) calls `apply(on)` and saves.
static func toggle(box: Control, txt: String, on: bool, apply: Callable) -> MetalSwitch:
	var r := HBoxContainer.new()
	r.name = "Toggle"
	r.add_theme_constant_override("separation", 8)
	r.custom_minimum_size.y = ROW_H
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.mouse_filter = Control.MOUSE_FILTER_STOP           # set before it enters the TouchScroll (it becomes PASS there)
	var sw: MetalSwitch = MetalSwitch.make("", on)
	sw.name = "Switch"
	sw.custom_minimum_size = Vector2(MetalSwitch.SW.x + 4.0, MetalSwitch.SW.y + 8.0)
	sw.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.add_child(sw)
	var l: Label = _text(txt, 14, false, KitPalette.TEXT if on else KitPalette.TEXT_DIM)
	l.name = "OptionName"
	r.add_child(l)
	sw.toggled.connect(func(v: bool) -> void:
		l.add_theme_color_override("font_color", KitPalette.TEXT if v else KitPalette.TEXT_DIM)
		apply.call(v)
		save())
	var st: Dictionary = {"down": false, "pos": Vector2.ZERO}
	r.gui_input.connect(func(ev: InputEvent) -> void:            # the text is part of the switch (touch and mouse)
		if not (ev is InputEventMouseButton) or (ev as InputEventMouseButton).button_index != MOUSE_BUTTON_LEFT:
			return
		var mb: InputEventMouseButton = ev
		if mb.pressed:
			st["down"] = not sw.get_global_rect().has_point(mb.global_position)   # the switch handles its own click
			st["pos"] = mb.global_position
		elif bool(st["down"]):
			st["down"] = false
			var list: TouchScroll = TouchScroll.of(r)
			if mb.global_position.distance_to(st["pos"]) <= TAP_SLOP and (list == null or not list.scrolling()):
				flip(sw))
	box.add_child(r)
	return sw


## Flip a switch as a tap on its text does (tests use it too).
static func flip(sw: MetalSwitch) -> void:
	sw.button_pressed = not sw.button_pressed                # emits toggled: apply + save
	if sw.is_inside_tree():
		sw.grab_focus()


## Slider as an LED bar: - [LEDs] + 100%. `audio` = the volumes are applied to the buses right away (as before).
static func slider(box: Control, txt: String, value: float, lo: float, hi: float, step: float, apply: Callable,
		audio: bool = false) -> LedSlider:
	var side: HBoxContainer = row(box, txt, "Slider")
	var minus: Button = GarageKeys.key("-", "", false, ROW_H - 4.0, 18, false)
	minus.name = "Minus"
	minus.custom_minimum_size.x = 36
	side.add_child(minus)
	var ls: LedSlider = LedSlider.make(lo, hi, step, value)
	ls.name = "LedSlider"
	side.add_child(ls)
	var plus: Button = GarageKeys.key("+", "", false, ROW_H - 4.0, 18, false)
	plus.name = "Plus"
	plus.custom_minimum_size.x = 36
	side.add_child(plus)
	var pct: Label = KitPalette.label("%d%%" % roundi(value * 100.0), KitPalette.mono(), 16, KitPalette.LED_AMBER)
	pct.name = "Percent"
	pct.custom_minimum_size = Vector2(48, 0)
	pct.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	pct.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	side.add_child(pct)
	ls.value_changed.connect(func(v: float) -> void:
		apply.call(v)
		pct.text = "%d%%" % roundi(v * 100.0)
		save()
		if audio:
			AudioBus.apply_settings())
	minus.pressed.connect(func() -> void: ls.value -= step)
	plus.pressed.connect(func() -> void: ls.value += step)
	return ls


## A choice among names as panel keys (up to 3 in a row; more = rows of 3). `apply(i)` + save when it changes.
## Each key keeps its index in meta "index" and its action in meta "pick" (tests call it without the click sound).
static func choice(box: Control, txt: String, names: Array, selected: int, apply: Callable) -> Array[Button]:
	var side: HBoxContainer = row(box, txt, "Choice")
	var holder: Container = side
	if names.size() > 3:
		var g := GridContainer.new()
		g.columns = 3
		g.add_theme_constant_override("h_separation", 4)
		g.add_theme_constant_override("v_separation", 4)
		g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		side.add_child(g)
		holder = g
	var keys: Array[Button] = []
	var cur: Array = [selected]
	for i in names.size():
		var b: Button = GarageKeys.choice(String(names[i]), i == selected, 0.0, ROW_H - 4.0)
		b.name = "Key%d" % i
		b.tooltip_text = String(names[i])
		b.set_meta("index", i)
		var pick: Callable = func() -> void:
			if i == int(cur[0]):
				return
			cur[0] = i
			for k in keys:
				GarageKeys.style(k, int(k.get_meta("index")) == i)
			apply.call(i)
			save()
		b.set_meta("pick", pick)
		b.pressed.connect(pick)
		holder.add_child(b)
		keys.append(b)
	return keys


## A level as LED blocks (quality, difficulty). `apply(i)` + save when it changes.
static func level(box: Control, txt: String, names: Array, selected: int, apply: Callable, cols: Array[Color] = []) -> LevelSelector:
	var side: HBoxContainer = row(box, txt, "Level")
	var lv: LevelSelector = LevelSelector.make(names, selected, cols)
	lv.name = "LevelSelector"
	lv.chosen.connect(func(i: int) -> void:
		apply.call(i)
		save())
	side.add_child(lv)
	return lv


## A text field (LCD glass, amber letters from GarageKit.theme) + a key beside it. Returns [LineEdit, Button].
static func field(box: Control, value: String, placeholder: String, key_txt: String, max_len: int) -> Array:
	var r := HBoxContainer.new()
	r.name = "Field"
	r.add_theme_constant_override("separation", 8)
	var edit := LineEdit.new()
	edit.text = value
	edit.max_length = max_len
	edit.placeholder_text = placeholder
	edit.custom_minimum_size = Vector2(200, ROW_H)
	edit.add_theme_font_override("font", KitPalette.mono())
	edit.add_theme_font_size_override("font_size", 17)
	r.add_child(edit)
	var b: Button = GarageKeys.key(key_txt, "", false, ROW_H, 15, false)
	b.custom_minimum_size.x = 170
	GarageKeys.fit(b, 15, 11)
	r.add_child(b)
	box.add_child(r)
	return [edit, b]


## A message line under a field (code saved, wrong code, reports copied): amber panel letters.
static func message(box: Control) -> Label:
	var l: Label = _text("", 13, true, KitPalette.LED_AMBER)
	l.name = "Message"
	box.add_child(l)
	return l
