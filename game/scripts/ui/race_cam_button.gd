class_name RaceCamButton
extends Control
## T-198: small camera icon on the race HUD (under the position panel). Click/tap = next camera. When the camera
## changes, its name shows next to the icon for a moment. Drawn in the 480x270 HUD layer.
## T-325: a second icon (steering wheel) to its right = camera inside the cab on/off (`cockpit_pressed`).

signal pressed
signal cockpit_pressed

const ICON_SIZE := Vector2(26, 17)
const TOAST_S: float = 1.4
const GOLD := Color("#f5cc5a")

var label: String = ""
var cockpit_icon: bool = false            # T-325: show the steering-wheel icon
var cockpit_on: bool = false              # T-325: icon lit while inside the cab
var compact: bool = false:                # T-362: phone = no icon boxes, only the camera name for a moment
	set(v):
		compact = v
		mouse_filter = Control.MOUSE_FILTER_IGNORE if v else Control.MOUSE_FILTER_STOP
		queue_redraw()
const COCKPIT_X: float = 30.0
var _toast: float = 0.0
var _font: Font


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	size = ICON_SIZE
	_font = UiTheme.heading_font(true)


func show_name(text: String) -> void:
	label = text
	_toast = TOAST_S
	queue_redraw()


func _process(delta: float) -> void:
	if _toast > 0.0:
		_toast = maxf(_toast - delta, 0.0)
		queue_redraw()


func _has_point(p: Vector2) -> bool:
	if compact:
		return false
	if cockpit_icon and _cockpit_rect().grow(5.0).has_point(p):
		return true
	return Rect2(Vector2.ZERO, ICON_SIZE).grow(5.0).has_point(p)


func _cockpit_rect() -> Rect2:
	return Rect2(Vector2(COCKPIT_X, 0), ICON_SIZE)


func _gui_input(event: InputEvent) -> void:
	var mb: InputEventMouseButton = event as InputEventMouseButton      # touch arrives as an emulated mouse click
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		if cockpit_icon and mb.position.x >= COCKPIT_X - 2.0:
			cockpit_pressed.emit()
		else:
			pressed.emit()
		accept_event()


func set_cockpit(on: bool) -> void:
	cockpit_on = on
	queue_redraw()


func _draw() -> void:
	if compact:
		_draw_toast(0.0)
		return
	var r := Rect2(Vector2.ZERO, ICON_SIZE)
	draw_rect(r, Color(0.03, 0.04, 0.09, 0.5))
	draw_rect(r, Color(1, 1, 1, 0.35), false, 1.0)
	var c: Color = Color(1, 1, 1, 0.85)
	draw_rect(Rect2(5, 6, 12, 8), c, false, 1.5)                      # camera body
	draw_colored_polygon(PackedVector2Array([Vector2(17, 9), Vector2(22, 6), Vector2(22, 14), Vector2(17, 11)]), c)
	draw_circle(Vector2(8, 4.5), 1.6, c)                              # film reels
	draw_circle(Vector2(13, 4.5), 1.6, c)
	var tx: float = ICON_SIZE.x + 3
	if cockpit_icon:                                                  # T-325: steering wheel = view from the cab
		var cr: Rect2 = _cockpit_rect()
		draw_rect(cr, Color(0.03, 0.04, 0.09, 0.5) if not cockpit_on else Color(0.35, 0.26, 0.05, 0.7))
		draw_rect(cr, Color(1, 1, 1, 0.35) if not cockpit_on else Color(GOLD, 0.9), false, 1.0)
		var wc: Color = c if not cockpit_on else GOLD
		var ctr: Vector2 = cr.position + Vector2(13, 9)
		draw_arc(ctr, 6.0, 0.0, TAU, 20, wc, 1.5)
		draw_circle(ctr, 1.6, wc)
		draw_line(ctr + Vector2(-5.5, 1), ctr + Vector2(5.5, 1), wc, 1.2)
		draw_line(ctr, ctr + Vector2(0, 5.5), wc, 1.2)
		tx = cr.end.x + 3
	_draw_toast(tx)


func _draw_toast(tx: float) -> void:
	if _toast > 0.0 and label != "":
		var a: float = clampf(_toast / 0.4, 0.0, 1.0)
		var fs: int = 9
		var w: float = _font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_rect(Rect2(tx, 2, w + 8, 13), Color(0.03, 0.04, 0.09, 0.6 * a))
		draw_string(_font, Vector2(tx + 4, 12), label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(GOLD, a))
