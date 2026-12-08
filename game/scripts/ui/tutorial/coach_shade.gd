class_name CoachShade
extends Control
## T-630: the dark layer of the tutorial over a menu screen, with a HOLE around the element Oyassan talks about and a
## gold frame (the lamp-lit edge of the kit) pulsing around it. Blocks every click outside; a tap inside the hole emits
## `hole_pressed` (the coach then moves on, as if the player answered by touching what was pointed at).
## "Reduzir efeitos": the frame does not pulse.

signal hole_pressed

const PAD: float = 6.0
const DARK := Color(0.02, 0.03, 0.06, 0.62)

var hole: Rect2 = Rect2()                  # screen rect of the target (empty = no hole: the whole screen dims)
var reduced: bool = false
var _t: float = 0.0
var _last_tap: float = -1.0


func _ready() -> void:
	name = "CoachShade"
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func set_hole(r: Rect2) -> void:
	var g: Rect2 = r.grow(PAD) if r.has_area() else Rect2()
	if g != hole:
		hole = g
		queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _process(delta: float) -> void:
	_t += delta
	if hole.has_area() and not reduced:
		queue_redraw()


func _draw() -> void:
	var full := Rect2(Vector2.ZERO, size)
	if not hole.has_area():
		draw_rect(full, DARK)
		return
	var h: Rect2 = hole.intersection(full)
	draw_rect(Rect2(0, 0, size.x, h.position.y), DARK)
	draw_rect(Rect2(0, h.end.y, size.x, size.y - h.end.y), DARK)
	draw_rect(Rect2(0, h.position.y, h.position.x, h.size.y), DARK)
	draw_rect(Rect2(h.end.x, h.position.y, size.x - h.end.x, h.size.y), DARK)
	var k: float = 1.0 if reduced else 0.65 + 0.35 * sin(_t * 4.2)
	draw_rect(h.grow(3.0), Color(KitPalette.GOLD, 0.22 * k), false, 4.0)
	draw_rect(h, Color(KitPalette.GOLD, 0.95 * k), false, 2.0)
	for c in [h.position, Vector2(h.end.x, h.position.y), h.end, Vector2(h.position.x, h.end.y)]:   # brass rivets on the corners
		draw_circle(c, 3.0, Color(KitPalette.GOLD, 0.95))


func _gui_input(event: InputEvent) -> void:
	var p: Vector2 = Vector2.INF
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		p = (event as InputEventMouseButton).position
	elif event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		p = (event as InputEventScreenTouch).position
	if p == Vector2.INF:
		return
	accept_event()
	if hole.has_area() and hole.has_point(p) and _t - _last_tap > 0.3:   # mouse + emulated touch = one tap
		_last_tap = _t
		hole_pressed.emit()
