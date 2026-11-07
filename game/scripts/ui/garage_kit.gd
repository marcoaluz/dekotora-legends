class_name GarageKit
extends RefCounted
## T-333: the UI kit of the T-328 (docs/DIRECAO_UI.md) as the GARAGE uses it. The two side panels are steel plates
## with rivets; inside them every group is dark LCD glass or printed paper ("one material per level"); the choices are
## panel keys (pressed face + gold letters + a lamp when chosen); numbers are panel digits (Share Tech Mono, LED
## colours); the main action of the sheet is the one lit neon of the screen. Only KitPalette colours and the 3 kit
## fonts. Logic, prices and rules stay in the garage scripts: here there is only how things look.

const KEY_H: float = 32.0
const KEY_TINT := KitPalette.STEEL_DARK
const FOCUS := KitPalette.CYAN                  # keyboard/controller focus (the only big use of cyan is none)

static var _theme: Theme


## Theme of the garage root: the UiTheme (sliders, LineEdit, popups, scroll bars keep working) with the kit fonts, LCD
## glass fields and thin steel scroll bars. Kit fonts have no Japanese fallback on purpose (T-309, T-328).
static func theme() -> Theme:
	if _theme != null:
		return _theme
	var t: Theme = UiTheme.make().duplicate() as Theme
	t.default_font = KitPalette.text()
	t.default_font_size = 14
	for ty in ["Label", "LineEdit", "PopupMenu", "TooltipLabel", "CheckButton", "OptionButton"]:
		t.set_font("font", ty, KitPalette.text())
	t.set_font("font", "Button", KitPalette.display())
	t.set_font_size("font_size", "Button", 15)
	t.set_color("font_disabled_color", "Button", Color(KitPalette.TEXT_DIM, 0.55))
	t.set_stylebox("normal", "LineEdit", glass_box(KitPalette.NIGHT).pad(8, 4, 8, 4))
	var lf: GarageKitStyle = glass_box(KitPalette.NIGHT).pad(8, 4, 8, 4)
	lf.ring = FOCUS
	t.set_stylebox("focus", "LineEdit", lf)
	t.set_color("font_color", "LineEdit", KitPalette.LED_AMBER)
	t.set_color("caret_color", "LineEdit", KitPalette.LED_AMBER)
	t.set_color("font_placeholder_color", "LineEdit", Color(KitPalette.TEXT_DIM, 0.6))
	t.set_stylebox("panel", "TooltipPanel", glass_box(KitPalette.NIGHT).pad(8, 5, 8, 5))
	t.set_color("font_color", "TooltipLabel", KitPalette.TEXT)
	var track := StyleBoxFlat.new()
	track.bg_color = Color(KitPalette.NIGHT, 0.6)
	track.set_corner_radius_all(2)
	var grab := StyleBoxFlat.new()
	grab.bg_color = KitPalette.STEEL.darkened(0.2)
	grab.set_corner_radius_all(2)
	var grab_h: StyleBoxFlat = grab.duplicate() as StyleBoxFlat
	grab_h.bg_color = KitPalette.GOLD
	for sc in ["VScrollBar", "HScrollBar"]:
		t.set_stylebox("scroll", sc, track)
		t.set_stylebox("grabber", sc, grab)
		t.set_stylebox("grabber_highlight", sc, grab_h)
		t.set_stylebox("grabber_pressed", sc, grab_h)
	var slot := StyleBoxFlat.new()                       # slider: a groove of glass with an amber LED fill
	slot.bg_color = KitPalette.NIGHT
	slot.set_corner_radius_all(2)
	slot.content_margin_top = 3
	slot.content_margin_bottom = 3
	var fill: StyleBoxFlat = slot.duplicate() as StyleBoxFlat
	fill.bg_color = KitPalette.LED_AMBER
	for sl in ["HSlider", "VSlider"]:
		t.set_stylebox("slider", sl, slot)
		t.set_stylebox("grabber_area", sl, fill)
		t.set_stylebox("grabber_area_highlight", sl, fill)
		t.set_icon("grabber", sl, UiTheme._disc(18, KitPalette.CHROME, KitPalette.GOLD_DARK))
		t.set_icon("grabber_highlight", sl, UiTheme._disc(20, KitPalette.GOLD_LIGHT, KitPalette.GOLD))
	_theme = t
	return t


# ------------------------------------------------------------------ materials

static func glass_box(tint: Color = KitPalette.NAVY) -> GarageKitStyle:
	return GarageKitStyle.of(KitStyle.Kind.GLASS, tint)


## Steel plate with brass rivets (the 2 side panels of the garage). Stops the mouse (the truck does not turn under it).
static func plate(rivets: int = 8) -> PanelContainer:
	var p := PanelContainer.new()
	var s: GarageKitStyle = GarageKitStyle.of(KitStyle.Kind.PLATE, KitPalette.STEEL_DARK)
	s.rivets = rivets
	s.shadow = 4.0
	p.add_theme_stylebox_override("panel", s.pad(15, 15, 15, 15))
	return p


## Dark LCD window sunk in the plate (a group). Children go in `get_meta("inner")` (a VBox).
static func well(tint: Color = KitPalette.NAVY, sep: int = 1) -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", glass_box(tint).pad(9, 6, 9, 6))
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", sep)
	p.add_child(v)
	p.set_meta("kit_well", true)
	p.set_meta("inner", v)
	return p


## The VBox of the glass well at the end of `box` (a new one when the last child is something else).
static func well_box(box: Control) -> VBoxContainer:
	var n: int = box.get_child_count()
	var last: Node = box.get_child(n - 1) if n > 0 else null
	if last != null and last.has_meta("kit_well") and not last.is_queued_for_deletion():
		return last.get_meta("inner") as VBoxContainer
	var w: PanelContainer = well()
	box.add_child(w)
	return w.get_meta("inner") as VBoxContainer


## A groove cut in the steel (dark line over a light one): separates the fixed part of a panel from the list.
static func groove() -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.custom_minimum_size = Vector2(0, 4)
	c.draw.connect(func() -> void:
		c.draw_line(Vector2(2, 1), Vector2(c.size.x - 2, 1), Color(0, 0, 0, 0.55), 1.0)
		c.draw_line(Vector2(2, 2), Vector2(c.size.x - 2, 2), Color(1, 1, 1, 0.09), 1.0))
	return c


## Group title: the crest of the subject (kamon) + an engraved brass tag (like DESEMPENHO on the result screen).
static func engraved(txt: String, kamon: String = "", px: int = 11) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 5)
	if kamon != "":
		h.add_child(KamonIcon.make(kamon, 20.0, KitPalette.GOLD))
	var t: EngravedTag = EngravedTag.make(txt, px)
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(t)
	return h


## One line of an LCD group: name on the left (text font, dim), value in panel digits on the right. A long value
## (names, lists) goes on its own line under the name, so the panel never gets wider than its share of the screen.
static func lcd_row(label: String, value: String, col: Color) -> BoxContainer:
	var long: bool = value.length() > 13
	var row: BoxContainer = VBoxContainer.new() if long else HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", -2 if long else 6)
	var l: Label = KitPalette.label(label, KitPalette.text(), 13, KitPalette.TEXT_DIM)
	l.custom_minimum_size = Vector2(30, 0)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if not long:
		l.clip_text = true
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	else:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(l)
	var v: Label = KitPalette.label(value, KitPalette.mono() if not long else KitPalette.text(true), 15 if not long else 13, col)
	v.name = "Value"
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if long:
		v.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.custom_minimum_size = Vector2(30, 0)
	row.add_child(v)
	return row


## Colour of a value on the LCD: the garage callers pass the old meaning colours; on glass they become LED colours.
static func led_colour(c: Color) -> Color:
	if c.is_equal_approx(KitPalette.TEXT) or c.is_equal_approx(KitPalette.GOLD):
		return KitPalette.LED_AMBER
	if c.is_equal_approx(KitPalette.TEXT_DIM):
		return KitPalette.TEXT_DIM
	if c.is_equal_approx(UiTheme.BAD) or c.is_equal_approx(KitPalette.LED_RED):
		return KitPalette.LED_RED
	if c.is_equal_approx(UiTheme.GOOD) or c.is_equal_approx(KitPalette.LED_GREEN):
		return KitPalette.LED_GREEN
	if c.r > 0.9 and c.b > 0.5 and c.g < 0.75:          # the old pink of the Destaque: amber digits like the result
		return KitPalette.LED_AMBER
	return c


## A lamp (LED) of any colour (StatusLed only has green/amber/red): preview = cyan, missing = red...
class Lamp extends StatusLed:
	var col: Color = KitPalette.CYAN

	func colour() -> Color:
		return col


static func lamp(col: Color, r: float = 4.0) -> StatusLed:
	var l := Lamp.new()
	l.col = col
	l.radius = r
	l.custom_minimum_size = Vector2(r, r) * 2.0 + Vector2(6, 6)
	return l


## Row: a lamp + a text (lists of the sheet: what is missing, what goes in, notes). The Label is returned.
static func lamp_text(box: Control, txt: String, col: Color, px: int = 13, text_col: Color = KitPalette.TEXT) -> Label:
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 4)
	var lp: StatusLed = lamp(col, 3.5)
	lp.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	h.add_child(lp)
	var l: Label = KitPalette.label(txt, KitPalette.text(), px, text_col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(40, 0)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	box.add_child(h)
	return l
