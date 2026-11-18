class_name LoadingCounter
extends Control
## T-473: the big percentage of the loading screen as a dashboard odometer: three digit columns ("0".."9" stacked,
## Share Tech Mono) seen through clipped windows, plus a smaller "%". A new value only MOVES the columns and changes
## modulates, so it also counts inside the long _ready of the race (force_draw; text changes would wait for the main
## loop, T-445 trap 2). Leading zeros are hidden.

const TIGHT: float = 0.78

var px: int = 48
var value: int = -1
var _cols: Array[Label] = []
var _wins: Array[Control] = []
var _sign: Label
var _line_h: float = 0.0
var _colour: Color = KitPalette.LED_AMBER


func _init(px_: int = 48) -> void:
	px = px_
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var font: Font = KitPalette.mono()
	_line_h = font.get_height(px)
	var adv: float = font.get_string_size("0", HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var cw: float = adv * TIGHT                              # the mono advance has wide side bearings: windows overlap them
	for i in 3:
		var win := Control.new()
		win.mouse_filter = Control.MOUSE_FILTER_IGNORE
		win.clip_contents = true
		win.position = Vector2(float(i) * cw, 0.0)
		win.size = Vector2(cw, _line_h)
		add_child(win)
		var col := KitPalette.label("0\n1\n2\n3\n4\n5\n6\n7\n8\n9", font, px, Color.WHITE)
		col.set_meta("x", -(adv - cw) * 0.5)
		col.add_theme_constant_override("line_spacing", 0)
		col.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
		col.add_theme_constant_override("shadow_offset_y", 2)
		win.add_child(col)
		_wins.append(win)
		_cols.append(col)
	var small: int = roundi(float(px) * 0.5)
	_sign = KitPalette.label("%", font, small, Color.WHITE)
	_sign.position = Vector2(3.0 * cw + 2.0, _line_h - font.get_height(small) - float(px) * 0.12)
	add_child(_sign)
	custom_minimum_size = Vector2(3.0 * cw + 2.0 + font.get_string_size("%", HORIZONTAL_ALIGNMENT_LEFT, -1, small).x, _line_h)
	set_value(0)


## Shows `v` % (0..100). Only positions and modulates change.
func set_value(v: int) -> void:
	v = clampi(v, 0, 100)
	if v == value:
		return
	value = v
	var digits: Array[int] = [v / 100, (v / 10) % 10, v % 10]
	var shown: Array[bool] = [v >= 100, v >= 10, true]
	for i in 3:
		_cols[i].position = Vector2(float(_cols[i].get_meta("x", 0.0)), -float(digits[i]) * _line_h)
		_cols[i].modulate = Color(_colour, 1.0 if shown[i] else 0.0)
	_sign.modulate = _colour


func set_colour(c: Color) -> void:
	_colour = c
	var v: int = value
	value = -1
	set_value(v)


## Digit shown by a column (tests): from its position.
func digit(i: int) -> int:
	return roundi(-_cols[i].position.y / _line_h)


func digit_visible(i: int) -> bool:
	return _cols[i].modulate.a > 0.5
