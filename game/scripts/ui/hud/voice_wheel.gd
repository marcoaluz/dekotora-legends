class_name VoiceWheel
extends Control
## T-276: the player's quick-lines wheel (hold the voice button / the V key). Four slots around a centre:
## up = provoke, right = polite, left = thanks, down = insult (VoiceBank.WHEEL). Touch: slide the finger toward
## a slot and let go; PC: keys 1-4 (or the mouse) while V is held. Drawn in HUD units (480x270).

const DIRS: Array[Vector2] = [Vector2(0, -1), Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1)]   # same order as VoiceBank.WHEEL
const RADIUS: float = 42.0
const DEAD: float = 14.0                 # finger closer than this to the centre = cancel

var center := Vector2(240, 135)
var labels: Array[String] = []           # 4 texts (subtitle of the line each slot would say)
var selected: int = -1
var open: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_TOP_LEFT)


func show_at(c: Vector2, texts: Array[String]) -> void:
	center = c
	labels = texts
	selected = -1
	open = true
	queue_redraw()


func close() -> void:
	open = false
	selected = -1
	queue_redraw()


## Slot for a finger/mouse `offset` from the centre (-1 = inside the dead zone). Pure (tests).
static func slot_at(offset: Vector2, dead: float = DEAD) -> int:
	if offset.length() < dead:
		return -1
	var best: int = -1
	var best_dot: float = -2.0
	for i in DIRS.size():
		var d: float = offset.normalized().dot(DIRS[i])
		if d > best_dot:
			best_dot = d
			best = i
	return best


func point(offset: Vector2) -> void:
	var s: int = slot_at(offset)
	if s != selected:
		selected = s
		queue_redraw()


## Where the wheel opens: around the touch button, but always fully inside the HUD.
static func clamp_center(c: Vector2, hud: Vector2) -> Vector2:
	var m: float = RADIUS + 34.0
	return Vector2(clampf(c.x, m, hud.x - m), clampf(c.y, RADIUS + 14.0, hud.y - RADIUS - 14.0))


func _draw() -> void:
	if not open:
		return
	draw_circle(center, RADIUS + 22.0, Color(0.02, 0.03, 0.07, 0.35))
	draw_arc(center, DEAD, 0.0, TAU, 24, Color(1, 1, 1, 0.4), 1.0, true)
	for i in DIRS.size():
		var p: Vector2 = center + DIRS[i] * RADIUS
		var on: bool = i == selected
		var text: String = "%d  %s" % [i + 1, labels[i] if i < labels.size() else ""]
		var tw: float = HudStyle.text_width(text, 8, false)
		var r := Rect2(p - Vector2(tw * 0.5 + 5.0, 8.0), Vector2(tw + 10.0, 15.0))
		draw_rect(r, Color(1, 0.18, 0.53, 0.75) if on else Color(0.03, 0.04, 0.09, 0.8))
		draw_rect(r, UiTheme.GOLD if on else Color(1, 1, 1, 0.3), false, 1.0)
		HudStyle.lbl(self, Vector2(p.x - tw * 0.5, p.y + 3.0), text, 8, Color.WHITE)
