class_name GarageKeys
extends RefCounted
## T-333: the BUTTONS of the garage in the kit (docs/DIRECAO_UI.md): panel keys (Keycap material, compact), the one
## lit neon of the screen (main action of the sheet) and paint chips / lamp lenses (colour choices).
##  - A key that is the CHOSEN one (tab, subcategory, camera view, light pattern, horn, colour option...) stays pressed
##    down, its letters and icon turn gold and its lamp lights (green). Never colour only: the face is down too.
##  - Texts are never cut: `fit()` shrinks the font of a button to its width (like LabelFit) before it would overflow.
##  - "Reduzir efeitos da interface": the neon only fades in (no flicker), no glow pulse on choosing.

const LAMP := KitPalette.LED_GREEN

## Item + text of the last neon that switched on: the neon flickers when the sheet shows something new, not on every
## redraw of the same sheet (buying, refresh).
static var _neon_key: String = ""


## Compact panel key. `icon_name` = line icon (utility, res://assets/ui/icons) or "kamon:<name>" (crest of the game).
## `lamp` = the key has a lamp in the corner (lit when `on`). The sound of the click is the one of UiTheme.button.
static func key(txt: String, icon_name: String = "", on: bool = false, h: float = GarageKit.KEY_H, px: int = 13,
		lamp: bool = true) -> Button:
	var b: Button = UiTheme.button(txt, Vector2(0, h))
	b.add_theme_font_override("font", KitPalette.display())
	b.add_theme_font_size_override("font_size", px)
	b.add_theme_constant_override("h_separation", 5)
	b.add_theme_constant_override("icon_max_width", 14)
	b.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	b.add_theme_constant_override("shadow_offset_y", 1)
	if icon_name.begins_with("kamon:"):
		b.icon = KamonIcon.tex(icon_name.substr(6), false)
		b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		b.add_theme_constant_override("icon_max_width", 18)
	elif icon_name != "":
		b.icon = UiKit.icon(icon_name)
	b.set_meta("kit_lamp", lamp)
	style(b, on)
	return b


## Styles of a key: normal / hover (lighter) / pressed / disabled, all with the chosen look when `on`.
static func style(b: Button, on: bool) -> void:
	var lamp: bool = bool(b.get_meta("kit_lamp", true))
	var top: float = float(b.get_meta("kit_top", 0.0))   # room above the text (crest drawn as a child: the tabs)
	var vertical: bool = top > 0.0
	for st in [["normal", on, 0.0, false], ["hover", on, 0.7, false], ["pressed", true, 0.3, false],
			["hover_pressed", true, 0.5, false], ["disabled", on, 0.0, not on]]:
		var sb: GarageKitStyle = _box(bool(st[1]), float(st[2]), on, lamp, vertical, bool(st[3]))
		sb.content_margin_top += top
		b.add_theme_stylebox_override(String(st[0]), sb)
	var ring := StyleBoxFlat.new()                       # keyboard/controller focus: thin cyan ring
	ring.draw_center = false
	ring.border_color = GarageKit.FOCUS
	ring.set_border_width_all(2)
	ring.set_corner_radius_all(4)
	ring.expand_margin_left = 1
	ring.expand_margin_right = 1
	b.add_theme_stylebox_override("focus", ring)
	var txt: Color = KitPalette.GOLD if on else KitPalette.TEXT
	b.add_theme_color_override("font_color", txt)
	b.add_theme_color_override("font_hover_color", KitPalette.GOLD_LIGHT if on else Color.WHITE)
	b.add_theme_color_override("font_focus_color", KitPalette.GOLD_LIGHT if on else Color.WHITE)
	b.add_theme_color_override("font_pressed_color", KitPalette.GOLD)
	b.add_theme_color_override("font_hover_pressed_color", KitPalette.GOLD)
	b.add_theme_color_override("font_disabled_color", KitPalette.GOLD if on else Color(KitPalette.TEXT_DIM, 0.5))
	var ic: Color = KitPalette.GOLD if on else KitPalette.STEEL.lightened(0.25)
	for c in ["icon_normal_color", "icon_focus_color"]:
		b.add_theme_color_override(c, ic)
	for c in ["icon_hover_color", "icon_pressed_color", "icon_hover_pressed_color"]:
		b.add_theme_color_override(c, KitPalette.GOLD_LIGHT)
	b.add_theme_color_override("icon_disabled_color", KitPalette.GOLD if on else Color(KitPalette.STEEL, 0.4))
	b.set_meta("kit_on", on)


static func _box(down: bool, lit: float, lamp_on: bool, lamp: bool, vertical: bool, dark: bool = false) -> GarageKitStyle:
	var s: GarageKitStyle = GarageKitStyle.of(KitStyle.Kind.KEYCAP, GarageKit.KEY_TINT.darkened(0.35) if dark else GarageKit.KEY_TINT)
	s.pressed = down
	s.lit = lit
	if lamp:
		s.led = LAMP
		s.led_on = lamp_on
	var sink: float = KitStyle.KEY_DEPTH - 1.0 if down else 0.0
	var side: float = 4.0 if vertical else 9.0
	var right: float = side + (8.0 if lamp and not vertical else 0.0)
	return s.pad(side, 4.0 + sink, right, 4.0 + KitStyle.KEY_DEPTH - sink)


## Key of a choice in a list (light pattern, horn, colour option, position...): lamp lit and chosen look when `on`.
static func choice(txt: String, on: bool, min_w: float = 0.0, h: float = GarageKit.KEY_H) -> Button:
	var b: Button = key(txt, "", on, h, 13)
	b.custom_minimum_size.x = min_w
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fit(b, 13, 10)
	return b


## Keeps the whole text of `b` visible: the font shrinks (max_px .. min_px) to the width the layout gives it.
## The button stops asking for the text width (clip_text) so a long name never widens a panel.
## `wrap` = when even `min_px` does not fit, the text breaks into 2 lines (long slot names) instead of "…".
static func fit(b: Button, max_px: int, min_px: int = 10, wrap: bool = false) -> void:
	b.clip_text = true
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS     # last resort only (the tooltip has the full text)
	b.add_theme_font_size_override("font_size", max_px)
	b.set_meta("kit_wrap", wrap)
	b.set_meta("fit_px", Vector2i(max_px, min_px))     # calling fit() again only changes the sizes (one handler)
	if not b.has_meta("fit_on"):
		b.set_meta("fit_on", true)
		b.resized.connect(func() -> void:
			var r: Vector2i = b.get_meta("fit_px")
			_fit_now(b, r.x, r.y))


static func _fit_now(b: Button, max_px: int, min_px: int) -> void:
	if not is_instance_valid(b) or b.size.x <= 2.0 or b.autowrap_mode != TextServer.AUTOWRAP_OFF:
		return
	var sb: StyleBox = b.get_theme_stylebox("normal")
	var w: float = b.size.x - sb.get_margin(SIDE_LEFT) - sb.get_margin(SIDE_RIGHT) - 2.0
	if b.icon != null and b.vertical_icon_alignment != VERTICAL_ALIGNMENT_TOP:
		w -= float(b.get_theme_constant("icon_max_width")) + float(b.get_theme_constant("h_separation"))
	var f: Font = b.get_theme_font("font")
	var px: int = LabelFit.size_for(b.text, f, max_px, min_px, w)
	if bool(b.get_meta("kit_wrap", false)) and f.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > w:
		px = mini(max_px, min_px + 1)                    # 2 lines at a readable size (the key grows in height)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.clip_text = false
	if b.get_theme_font_size("font_size") != px:
		b.add_theme_font_size_override("font_size", px)


## The main action of the sheet as the neon sign of the screen (COMPRAR E INSTALAR, INSTALAR, USAR, REPARAR...).
## Disabled = a dead tube (grey letters, no halo). Switches on (flicker) when the sheet shows a new item; "Reduzir
## efeitos" = only a fade. The caller sets `disabled` right after: the tube decides on the next idle moment.
static func neon(box: Control, txt: String, item: String, h: float = 42.0) -> NeonButton:
	var b: NeonButton = NeonButton.make(txt, Vector2(0, h))
	b.name = "Primary"
	b.pressed.connect(func() -> void: AudioBus.play_ui("ui_select"))
	b.add_theme_color_override("font_disabled_color", Color(0.45, 0.38, 0.44))
	fit(b, 20, 12)
	box.add_child(b)
	b.set_power(0.0)
	_light.call_deferred(b, item + "|" + txt)
	return b


static func _light(obj: Variant, k: String) -> void:
	if not is_instance_valid(obj) or not (obj as Node).is_inside_tree():   # the sheet may be gone (redrawn, closed)
		return
	var b: NeonButton = obj as NeonButton
	if b.disabled:                                      # no money / no Fame: the sign stays off
		b.set_power(0.0)
		return
	if k == _neon_key:
		b.set_power(1.0)
		return
	_neon_key = k
	var reduced: bool = KitPalette.reduced_fx()
	b.create_tween().tween_method(func(v: float) -> void:
		if is_instance_valid(b):
			b.set_power(NeonButton.flicker(v, reduced)), 0.0, 1.0, 0.22 if reduced else 0.5)


## Paint chip (a sample of lacquer) as a button: the colour itself, gold ring when chosen, lighter on hover.
## `col2` = second colour as a stripe (L/R colours); `glow` = a lamp lens in that colour (LED/neon colours).
static func swatch(col: Color, chosen: bool, min_size: Vector2 = Vector2(40, 36), col2: Color = Color(0, 0, 0, 0),
		glow: bool = false) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = min_size
	b.add_theme_font_override("font", KitPalette.mono())
	b.add_theme_font_size_override("font_size", 12)
	var light: bool = col.get_luminance() > 0.55 and not glow
	var txt: Color = KitPalette.INK if light else KitPalette.TEXT
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color"]:
		b.add_theme_color_override(c, txt)
	b.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.35) if light else Color(0, 0, 0, 0.7))
	b.add_theme_constant_override("outline_size", 3)
	b.add_theme_constant_override("icon_max_width", 14)
	for c in ["icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_focus_color", "icon_disabled_color"]:
		b.add_theme_color_override(c, txt)
	for st in [["normal", 0.0], ["hover", 1.0], ["pressed", 0.5], ["disabled", 0.0]]:
		var s: GarageKitStyle = GarageKitStyle.of(KitStyle.Kind.GLASS)
		if glow:
			s.glow = col
		else:
			s.paint = col
			s.paint2 = col2
		s.lit = float(st[1])
		if chosen:
			s.ring = KitPalette.GOLD
		b.add_theme_stylebox_override(String(st[0]), s.pad(3, 3, 3, 3 + (8.0 if col2.a > 0.0 else 0.0)))
	var ring := StyleBoxFlat.new()
	ring.draw_center = false
	ring.border_color = GarageKit.FOCUS
	ring.set_border_width_all(2)
	ring.set_corner_radius_all(4)
	ring.expand_margin_left = 2
	ring.expand_margin_right = 2
	ring.expand_margin_top = 2
	ring.expand_margin_bottom = 2
	b.add_theme_stylebox_override("focus", ring)
	if chosen:
		b.icon = UiKit.icon("check")
	return b
