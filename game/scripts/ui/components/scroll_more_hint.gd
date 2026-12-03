class_name ScrollMoreHint
extends Control
## T-592: shows that a list goes on past its edge. At the bottom: a dark shade over the last row plus a small amber
## chevron (the kit's LED colour); at the top, when scrolled down, only the shade. A card cut by the edge then reads
## as "there is more, drag", never as a broken layout (Marco's phone prints of the garage).
## Drawing only: ignores the mouse and the touch (the list under it keeps scrolling and the cards keep their taps).
## It is a top-level child of the ScrollContainer, so the container does not lay it out (one content child still).

const SHADE_H: float = 22.0
const CHEVRON_W: float = 9.0
const CHEVRON_H: float = 5.0

var _sc: ScrollContainer
var _top: bool = false
var _bottom: bool = false
var _rect: Rect2 = Rect2()


## Puts a hint on `sc` (once; returns the one already there).
static func attach(sc: ScrollContainer) -> ScrollMoreHint:
	for c in sc.get_children():
		if c is ScrollMoreHint:
			return c as ScrollMoreHint
	var h := ScrollMoreHint.new()
	h.name = "MoreHint"
	h._sc = sc
	sc.add_child(h)
	return h


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	top_level = true


## true when the list has content below its bottom edge (tests).
func more_below() -> bool:
	return _bottom


func _process(_delta: float) -> void:
	if _sc == null or not is_instance_valid(_sc):
		return
	var shown: bool = _sc.is_visible_in_tree()   # a top-level item does not hide with its parent by itself
	var bar: VScrollBar = _sc.get_v_scroll_bar()
	var room: float = bar.max_value - bar.page
	var b: bool = shown and room - float(_sc.scroll_vertical) > 2.0
	var t: bool = shown and _sc.scroll_vertical > 2
	var r: Rect2 = _sc.get_global_rect()
	if b == _bottom and t == _top and r == _rect:
		return
	_bottom = b
	_top = t
	_rect = r
	global_position = r.position
	size = r.size
	queue_redraw()


func _draw() -> void:
	if size.y < SHADE_H * 2.0:
		return
	var dark := Color(KitPalette.NIGHT, 0.9)
	var clear := Color(KitPalette.NIGHT, 0.0)
	if _bottom:
		var y0: float = size.y - SHADE_H
		draw_polygon(PackedVector2Array([Vector2(0, y0), Vector2(size.x, y0), Vector2(size.x, size.y), Vector2(0, size.y)]),
				PackedColorArray([clear, clear, dark, dark]))
		var cx: float = size.x * 0.5
		var cy: float = size.y - 6.0
		var pill := Rect2(cx - 13.0, cy - CHEVRON_H - 4.0, 26.0, CHEVRON_H + 7.0)   # a little LED window: reads as a sign
		draw_style_box(_pill_box(), pill)
		var pts := PackedVector2Array([Vector2(cx - CHEVRON_W * 0.5, cy - CHEVRON_H), Vector2(cx, cy),
				Vector2(cx + CHEVRON_W * 0.5, cy - CHEVRON_H)])
		draw_polyline(pts, Color(0, 0, 0, 0.6), 4.0, true)
		draw_polyline(pts, KitPalette.LED_AMBER, 2.0, true)
	if _top:
		var h: float = SHADE_H * 0.7
		draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(size.x, 0), Vector2(size.x, h), Vector2(0, h)]),
				PackedColorArray([dark, dark, clear, clear]))


static var _pill: StyleBoxFlat


static func _pill_box() -> StyleBoxFlat:
	if _pill == null:
		_pill = StyleBoxFlat.new()
		_pill.bg_color = Color(KitPalette.NIGHT, 0.95)
		_pill.border_color = Color(KitPalette.LED_AMBER, 0.45)
		_pill.set_border_width_all(1)
		_pill.set_corner_radius_all(4)
	return _pill
