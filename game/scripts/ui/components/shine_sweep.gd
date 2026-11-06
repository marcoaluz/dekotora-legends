class_name ShineSweep
extends Control
## T-310: a diagonal band of light crossing the control every `every` seconds (button "glint", record banner). Drawn
## clipped to the rect inside `inset` px (no shader, two small polygons). `t` = seconds of the effect (set it from a
## deterministic clock, e.g. the result ceremony, or leave `auto` on and it runs by itself).

@export var every: float = 2.4
@export var sweep_s: float = 0.6
@export var alpha: float = 0.28
@export var inset: float = 3.0
var auto: bool = false
var t: float = -1.0                       # < 0 = off
var _x: float = -1.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	if auto and t >= 0.0:
		set_time(t + delta)


func set_time(s: float) -> void:
	t = s
	var x: float = -1.0
	if s >= 0.0:
		var ph: float = fmod(s, every)
		x = ph / sweep_s if ph < sweep_s else -1.0
	if x != _x:
		_x = x
		queue_redraw()


func _draw() -> void:
	if _x < 0.0 or size.x <= 2.0 * inset:
		return
	var w: float = size.x
	var h: float = size.y
	var x: float = lerpf(-0.3 * h - 40.0, w + 40.0, _x)
	var lean: float = h * 0.45
	var band := PackedVector2Array([Vector2(x - 18, h), Vector2(x + 6, h), Vector2(x + 6 + lean, 0), Vector2(x - 18 + lean, 0)])
	var thin := PackedVector2Array([Vector2(x + 10, h), Vector2(x + 14, h), Vector2(x + 14 + lean, 0), Vector2(x + 10 + lean, 0)])
	var r := PackedVector2Array([Vector2(inset, inset), Vector2(w - inset, inset), Vector2(w - inset, h - inset), Vector2(inset, h - inset)])
	for pair in [[band, Color(1.0, 0.95, 0.8, alpha)], [thin, Color(1, 1, 1, alpha * 1.25)]]:
		for poly in Geometry2D.intersect_polygons(pair[0], r):
			if poly.size() >= 3:
				draw_colored_polygon(poly, pair[1])
