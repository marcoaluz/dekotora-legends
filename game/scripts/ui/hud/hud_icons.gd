class_name HudIcons
extends RefCounted
## T-410: the icons of the HUD and of the touch buttons, drawn by code (no texture, no import): more detailed than the
## old outlines (filled body + dark inner detail + a light edge), one colour in, same look everywhere. Replaces the
## per-class drawings of IndicatorStrip, RaceCamButton, RouteClocks and TouchDraw. No brand, no copy of another game.
## `draw(ci, id, c, r, col)`: `c` = centre, `r` = half size in the caller's units (the icons are designed in a box of +-8).
## `lit` false draws the same icon dimmed (an off lamp keeps its details). Ids: see IDS.

const IDS: PackedStringArray = ["headlight", "hazard", "horn", "brake", "camera", "wheel", "clock", "hourglass", "flag", "pin",
		"turbo", "bolt", "draft", "left", "right", "eye", "mic", "pause", "chevrons"]
const DARK := Color(0.02, 0.03, 0.06, 0.62)


static func draw(ci: CanvasItem, id: String, c: Vector2, r: float, col: Color = Color.WHITE, lit: bool = true) -> void:
	var k: float = r / 8.0
	var d: Color = DARK if lit else Color(0, 0, 0, 0.35)
	match id:
		"headlight":
			_poly(ci, c, k, [Vector2(-7, -5.5), Vector2(-1, -6), Vector2(2, -3.5), Vector2(2, 3.5), Vector2(-1, 6), Vector2(-7, 5.5)], col)
			ci.draw_circle(c + Vector2(-3.4, 0) * k, 3.0 * k, d)
			ci.draw_circle(c + Vector2(-3.4, 0) * k, 1.5 * k, Color(col, col.a * 0.9))
			ci.draw_line(c + Vector2(-6.2, -4.0) * k, c + Vector2(-2.0, -4.6) * k, Color(1, 1, 1, 0.5 * col.a), 0.8 * k)
			for i in 3:
				var y: float = -4.5 + 4.5 * float(i)
				ci.draw_line(c + Vector2(4.0, y) * k, c + Vector2(8.0, y + 1.2) * k, col, 1.5 * k)
		"hazard":
			_poly(ci, c, k, [Vector2(0, -7.5), Vector2(8, 6.5), Vector2(-8, 6.5)], col)
			_poly(ci, c, k, [Vector2(0, -4.0), Vector2(4.6, 4.2), Vector2(-4.6, 4.2)], d)
			ci.draw_line(c + Vector2(0, -1.8) * k, c + Vector2(0, 1.0) * k, col, 1.5 * k)
			_dot(ci, c + Vector2(0, 2.6) * k, 0.85 * k, col)
		"horn":
			_poly(ci, c, k, [Vector2(-8, -1.8), Vector2(-3.5, -2.2), Vector2(2.5, -6.2), Vector2(2.5, 6.2), Vector2(-3.5, 2.2), Vector2(-8, 1.8)], col)
			ci.draw_line(c + Vector2(-3.0, -2.0) * k, c + Vector2(-3.0, 2.0) * k, d, 1.2 * k)
			ci.draw_rect(Rect2(c + Vector2(-5.6, 2.0) * k, Vector2(2.2, 3.4) * k), Color(col, col.a * 0.8))
			if lit:
				ci.draw_arc(c + Vector2(3.0, 0) * k, 3.6 * k, -0.95, 0.95, 8, col, 1.3 * k)
				ci.draw_arc(c + Vector2(3.0, 0) * k, 6.4 * k, -0.85, 0.85, 10, Color(col, col.a * 0.7), 1.3 * k)
		"brake":
			ci.draw_arc(c, 5.6 * k, 0.0, TAU, 22, col, 2.4 * k)
			ci.draw_circle(c, 2.4 * k, col)
			_dot(ci, c, 1.0 * k, d)
			for i in 5:
				_dot(ci, c + Vector2.from_angle(TAU * float(i) / 5.0 + 0.3) * 3.9 * k, 0.55 * k, d)
			ci.draw_arc(c, 7.6 * k, 2.35, 3.95, 6, col, 1.2 * k)
			ci.draw_arc(c, 7.6 * k, -0.8, 0.8, 6, col, 1.2 * k)
		"camera":
			ci.draw_rect(Rect2(c + Vector2(-7.5, -2.0) * k, Vector2(10.5, 8.0) * k), col)
			_poly(ci, c, k, [Vector2(3.0, 0.4), Vector2(8.0, -2.4), Vector2(8.0, 6.4), Vector2(3.0, 3.6)], col)
			ci.draw_circle(c + Vector2(-4.6, -4.4) * k, 2.2 * k, col)
			ci.draw_circle(c + Vector2(0.4, -4.4) * k, 2.2 * k, col)
			_dot(ci, c + Vector2(-4.6, -4.4) * k, 0.8 * k, d)
			_dot(ci, c + Vector2(0.4, -4.4) * k, 0.8 * k, d)
			ci.draw_circle(c + Vector2(-2.2, 2.0) * k, 2.1 * k, d)
			_dot(ci, c + Vector2(-2.2, 2.0) * k, 1.0 * k, Color(col, col.a * 0.7))
		"wheel":
			ci.draw_arc(c, 6.4 * k, 0.0, TAU, 24, col, 1.9 * k)
			ci.draw_circle(c, 2.0 * k, col)
			ci.draw_line(c + Vector2(-6.0, 1.0) * k, c + Vector2(-1.6, 0.6) * k, col, 1.5 * k)
			ci.draw_line(c + Vector2(6.0, 1.0) * k, c + Vector2(1.6, 0.6) * k, col, 1.5 * k)
			ci.draw_line(c + Vector2(0, 2.0) * k, c + Vector2(0, 6.2) * k, col, 1.5 * k)
			ci.draw_arc(c, 6.4 * k, deg_to_rad(250.0), deg_to_rad(290.0), 4, d, 2.0 * k)
		"clock":
			ci.draw_arc(c + Vector2(0, 1.0) * k, 5.8 * k, 0.0, TAU, 22, col, 1.7 * k)
			ci.draw_rect(Rect2(c + Vector2(-1.4, -7.4) * k, Vector2(2.8, 1.6) * k), col)
			ci.draw_line(c + Vector2(4.4, -3.6) * k, c + Vector2(5.8, -5.0) * k, col, 1.5 * k)
			ci.draw_line(c + Vector2(0, 1.0) * k, c + Vector2(2.8, -2.0) * k, col, 1.5 * k)
			_dot(ci, c + Vector2(0, 1.0) * k, 1.0 * k, col)
			for i in 4:
				_dot(ci, c + Vector2(0, 1.0) * k + Vector2.from_angle(TAU * float(i) / 4.0) * 4.0 * k, 0.5 * k, Color(col, col.a * 0.7))
		"hourglass":
			ci.draw_rect(Rect2(c + Vector2(-5.5, -7.0) * k, Vector2(11, 1.6) * k), col)
			ci.draw_rect(Rect2(c + Vector2(-5.5, 5.4) * k, Vector2(11, 1.6) * k), col)
			_poly(ci, c, k, [Vector2(-4.4, -5.4), Vector2(4.4, -5.4), Vector2(0.6, 0), Vector2(4.4, 5.4), Vector2(-4.4, 5.4), Vector2(-0.6, 0)], Color(col, col.a * 0.35))
			_poly(ci, c, k, [Vector2(-3.4, -5.4), Vector2(3.4, -5.4), Vector2(0, -1.6)], col)
			_poly(ci, c, k, [Vector2(-3.8, 5.4), Vector2(3.8, 5.4), Vector2(0, 2.0)], col)
			ci.draw_line(c + Vector2(0, -1.2) * k, c + Vector2(0, 3.6) * k, col, 0.8 * k)
		"flag":
			ci.draw_line(c + Vector2(-5.5, -7.0) * k, c + Vector2(-5.5, 7.5) * k, col, 1.4 * k)
			for yy in 3:
				for xx in 4:
					var on: bool = (xx + yy) % 2 == 0
					ci.draw_rect(Rect2(c + Vector2(-4.4 + xx * 3.0, -6.6 + yy * 3.0 + sin(float(xx)) * 0.5) * k, Vector2(3.0, 3.0) * k),
							col if on else d)
		"pin":
			_poly(ci, c, k, [Vector2(0, 7.6), Vector2(-4.6, 0.8), Vector2(-5.0, -2.0), Vector2(-3.2, -5.6), Vector2(0, -7.0), Vector2(3.2, -5.6),
					Vector2(5.0, -2.0), Vector2(4.6, 0.8)], col)
			ci.draw_circle(c + Vector2(0, -2.4) * k, 2.0 * k, d)
		"turbo":
			for i in 6:
				var a: float = TAU * float(i) / 6.0
				var u := Vector2.from_angle(a)
				var v := Vector2.from_angle(a + 1.0)
				_poly(ci, c, k, [u * 1.6, u * 7.0 + v * 0.8, v * 4.6 + u * 3.0], col)
			ci.draw_circle(c, 1.6 * k, d)
			ci.draw_arc(c, 7.6 * k, 0.0, TAU, 20, Color(col, col.a * 0.55), 0.9 * k)
		"bolt":
			_poly(ci, c, k, [Vector2(1.6, -8), Vector2(-5.0, 1.2), Vector2(-0.8, 1.2), Vector2(-2.0, 8), Vector2(5.4, -2.0), Vector2(0.8, -2.0)], col)
		"draft":
			for i in 3:
				var y: float = -4.4 + 4.4 * float(i)
				var xs: float = -7.0 + (2.0 if i == 1 else 0.0)
				ci.draw_line(c + Vector2(xs, y) * k, c + Vector2(4.5, y) * k, Color(col, col.a * (1.0 - 0.18 * float(i))), 1.5 * k)
				ci.draw_polyline(PackedVector2Array([c + Vector2(2.4, y - 1.8) * k, c + Vector2(4.8, y) * k, c + Vector2(2.4, y + 1.8) * k]), col, 1.3 * k)
		"left", "right":
			var s: float = -1.0 if id == "left" else 1.0
			_poly(ci, c, k, [Vector2(s * 8.0, 0), Vector2(s * 1.0, -6.4), Vector2(s * 1.0, -2.8), Vector2(-s * 7.0, -2.8), Vector2(-s * 7.0, 2.8),
					Vector2(s * 1.0, 2.8), Vector2(s * 1.0, 6.4)], col)
			ci.draw_line(c + Vector2(-s * 5.4, -1.2) * k, c + Vector2(s * 0.0, -1.2) * k, Color(1, 1, 1, 0.35 * col.a), 0.8 * k)
		"eye":
			var pts := PackedVector2Array()
			for i in 13:
				var t: float = float(i) / 12.0
				pts.append(c + Vector2(lerpf(-8.0, 8.0, t), -sin(t * PI) * 5.2) * k)
			for i in 13:
				var t2: float = 1.0 - float(i) / 12.0
				pts.append(c + Vector2(lerpf(-8.0, 8.0, t2), sin(t2 * PI) * 5.2) * k)
			ci.draw_polyline(pts, col, 1.4 * k, true)
			ci.draw_circle(c, 3.0 * k, col)
			_dot(ci, c, 1.2 * k, d)
			_dot(ci, c + Vector2(-0.9, -1.0) * k, 0.6 * k, Color(1, 1, 1, 0.8 * col.a))
		"mic":
			ci.draw_rect(Rect2(c + Vector2(-2.6, -7.0) * k, Vector2(5.2, 8.6) * k), col)
			ci.draw_arc(c + Vector2(0, 1.4) * k, 4.8 * k, 0.0, PI, 12, col, 1.4 * k)
			ci.draw_line(c + Vector2(0, 6.2) * k, c + Vector2(0, 8.0) * k, col, 1.4 * k)
			ci.draw_line(c + Vector2(-2.8, 8.0) * k, c + Vector2(2.8, 8.0) * k, col, 1.4 * k)
			for yy in 3:
				ci.draw_line(c + Vector2(-1.6, -5.2 + yy * 2.2) * k, c + Vector2(1.6, -5.2 + yy * 2.2) * k, d, 0.8 * k)
		"pause":
			ci.draw_rect(Rect2(c + Vector2(-4.6, -5.2) * k, Vector2(3.2, 10.4) * k), col)
			ci.draw_rect(Rect2(c + Vector2(1.4, -5.2) * k, Vector2(3.2, 10.4) * k), col)
			ci.draw_line(c + Vector2(-3.8, -4.4) * k, c + Vector2(-3.8, 4.4) * k, Color(1, 1, 1, 0.35 * col.a), 0.8 * k)
		"chevrons":
			for dy in [-2.4, 3.2]:
				ci.draw_polyline(PackedVector2Array([c + Vector2(-6.0, dy + 2.0) * k, c + Vector2(0, dy - 3.6) * k, c + Vector2(6.0, dy + 2.0) * k]),
						col, 2.4 * k, true)
			ci.draw_line(c + Vector2(0, -7.4) * k, c + Vector2(0, -6.4) * k, Color(col, col.a * 0.0), 1.0)


## Tiny dots are rects (batched by the canvas renderer); a circle is a draw call of its own.
static func _dot(ci: CanvasItem, p: Vector2, r: float, col: Color) -> void:
	ci.draw_rect(Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), col)


static func _poly(ci: CanvasItem, c: Vector2, k: float, pts: Array, col: Color) -> void:
	var out := PackedVector2Array()
	for p in pts:
		out.append(c + (p as Vector2) * k)
	ci.draw_colored_polygon(out, col)
