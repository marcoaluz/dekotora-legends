class_name PerfSegments
extends Control
## T-600: the level of a workshop category in 5 segments (Oficina list and sheet). Amber = levels the truck has, green =
## the next one (can be bought), red outline = the next one is locked (stage), dashed = outside this edition (demo: N4/N5,
## "versao completa"), dark = later levels.

var level: int = 1
var top: int = 5                 # levels this edition sells
var count: int = 5               # levels in the data
var next_state: String = ""      # "" (buyable) | lock | edition | max | no_money


static func make(level_: int, top_: int, count_: int, next_state_: String, h: float = 10.0) -> PerfSegments:
	var s := PerfSegments.new()
	s.level = level_
	s.top = top_
	s.count = count_
	s.next_state = next_state_
	s.custom_minimum_size = Vector2(70, h)
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return s


func _draw() -> void:
	var gap: float = 3.0
	var w: float = (size.x - gap * float(count - 1)) / float(count)
	for i in count:
		var n: int = i + 1
		var r := Rect2(float(i) * (w + gap), 0.0, w, size.y)
		if n <= level:
			draw_rect(r, KitPalette.LED_AMBER)
		elif n > top:
			_dashed(r, KitPalette.STEEL)
		elif n == level + 1 and next_state in ["", "no_money"]:
			draw_rect(r, Color(KitPalette.LED_GREEN, 0.35 if next_state == "no_money" else 0.85))
		elif n == level + 1 and next_state == "lock":
			draw_rect(r, Color(0.08, 0.06, 0.06, 0.9))
			draw_rect(r, KitPalette.LED_RED, false, 1.0)
		else:
			draw_rect(r, Color(0.06, 0.07, 0.09, 0.9))
			draw_rect(r, KitPalette.STEEL.darkened(0.35), false, 1.0)


func _dashed(r: Rect2, col: Color) -> void:
	var pts: Array[Vector2] = [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y), r.position]
	for k in 4:
		var a: Vector2 = pts[k]
		var b: Vector2 = pts[k + 1]
		var steps: int = maxi(int(a.distance_to(b) / 4.0), 1)
		for j in steps:
			if j % 2 == 0:
				draw_line(a.lerp(b, float(j) / steps), a.lerp(b, float(j + 1) / steps), col, 1.0)
