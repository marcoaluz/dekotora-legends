class_name LedBar
extends HBoxContainer
## T-328 kit: segmented LED bar of a truck dashboard: name on the left (text font), N segments that light up to
## `pct` (green >= 80%, amber >= 50%, red below; unlit segments stay as dark glass) and the % in panel numbers on the
## right. `set_fill(k)` lights them one by one (k 0..1 from a ceremony); same API as the T-310 ResultBar
## (`label`, `pct`, `set_fill`, `shown_pct`). Redraws only when the lit count changes.

var label: String = "":
	set(v):
		label = v
		if _name != null:
			_name.text = v
var pct: int = 100:
	set(v):
		pct = clampi(v, 0, 100)
		_refresh()
var segments: int = 14
var fill: float = 1.0
var _name: Label
var _seg: Control
var _num: Label
var _lit: int = -1


static func make(txt: String, p: int, segs: int = 14) -> LedBar:
	var b := LedBar.new()
	b.segments = segs
	b.label = txt
	b.pct = p
	return b


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 6)
	_name = KitPalette.label("", KitPalette.text(true), 13, KitPalette.TEXT_DIM)
	_name.custom_minimum_size = Vector2(58, 0)
	_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_name)
	_seg = Control.new()
	_seg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_seg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_seg.custom_minimum_size = Vector2(90, 12)
	_seg.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_seg.draw.connect(_draw_segments)
	add_child(_seg)
	_num = KitPalette.label("", KitPalette.mono(), 15, KitPalette.LED_GREEN)
	_num.custom_minimum_size = Vector2(40, 0)
	_num.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_num)


func colour() -> Color:
	return KitPalette.led_for(float(pct))


func set_fill(k: float) -> void:
	fill = clampf(k, 0.0, 1.0)
	_refresh()


## Percentage shown now (counts up with the bar).
func shown_pct() -> int:
	return roundi(float(pct) * fill)


## Segments lit now.
func lit_segments() -> int:
	return roundi(float(segments) * float(pct) / 100.0 * fill)


func _refresh() -> void:
	if _num == null:
		return
	_num.text = "%d%%" % shown_pct()
	_num.add_theme_color_override("font_color", colour())
	var n: int = lit_segments()
	if n != _lit:
		_lit = n
		_seg.queue_redraw()


func _draw_segments() -> void:
	var w: float = _seg.size.x
	var h: float = _seg.size.y
	_seg.draw_rect(Rect2(0, 0, w, h), Color(0.02, 0.03, 0.05))
	var gap: float = 2.0
	var sw: float = (w - gap * float(segments + 1)) / float(segments)
	var col: Color = colour()
	for i in segments:
		var r := Rect2(gap + float(i) * (sw + gap), 2.0, sw, h - 4.0)
		if i < _lit:
			_seg.draw_rect(r.grow(1.0), Color(col, 0.18))
			_seg.draw_rect(r, col)
			_seg.draw_rect(Rect2(r.position, Vector2(r.size.x, 1.5)), Color(1, 1, 1, 0.35))
		else:
			_seg.draw_rect(r, Color(col.darkened(0.8), 0.9))
