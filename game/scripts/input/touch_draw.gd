class_name TouchDraw
extends RefCounted
## T-362: drawing of the on-screen controls, all by code (no image): steel PEDALS with ribs, a pivot bar at the base
## and a LED (the language of the UI kit: brushed steel, brass bolts, LEDs), small dark-glass round buttons with a
## steel ring and drawn icons (no emoji, no text). Static helpers; TouchControls calls them from its `_draw`.
## `press` 0..1 = how far the control is pushed (animated by TouchControls), `led` 0..1 = LED brightness.

const GLASS := Color(0.027, 0.031, 0.047, 0.46)          # KitPalette.NIGHT, see-through
const GLASS_ON := Color(0.11, 0.13, 0.20, 0.62)
const RING := Color(0.54, 0.58, 0.66, 0.62)              # KitPalette.STEEL
const ICON := Color(0.91, 0.93, 0.96, 0.92)              # KitPalette.TEXT
const PLATE_HI := Color(0.56, 0.60, 0.69, 0.86)
const PLATE_LO := Color(0.13, 0.16, 0.24, 0.90)
const PLATE_ON_HI := Color(0.44, 0.48, 0.57, 0.92)
const RIB_DARK := Color(0.03, 0.03, 0.05, 0.70)
const RIB_LIGHT := Color(0.89, 0.91, 0.95, 0.30)
const BRASS := Color(0.96, 0.80, 0.35, 0.90)
const PIVOT_H: float = 0.13                               # pivot bar height / plate height


## Pedal inside `r`: plate hinged on the pivot bar at the base. Pushed = the top edge sinks and narrows (the plate
## leans away), the shadow shrinks and the LED at the top lights up. `amount` < 0 = no level marks; 0..1 = level
## marks on the side (progressive throttle).
static func pedal(ci: CanvasItem, r: Rect2, press: float, led: float, led_col: Color, amount: float = -1.0) -> void:
	var u: float = r.size.x / 34.0                         # drawing unit (plate width 34 at scale 1)
	var ph: float = maxf(r.size.y * PIVOT_H, 3.0)
	var yb: float = r.end.y - ph                            # hinge line
	var yt: float = r.position.y + press * r.size.y * 0.17
	var half_t: float = r.size.x * 0.5 * (1.0 - 0.09 * press)
	var cx: float = r.get_center().x
	var cut: float = 3.0 * u
	# shadow: far from the floor when free, tucked under the plate when pushed
	var sh: float = (3.5 - 2.5 * press) * u
	ci.draw_colored_polygon(_plate(cx + sh * 0.5, yt + sh, yb + sh * 0.6, half_t, r.size.x * 0.5, cut), Color(0, 0, 0, 0.30))
	# plate (lit from above)
	var pts: PackedVector2Array = _plate(cx, yt, yb, half_t, r.size.x * 0.5, cut)
	var hi: Color = PLATE_HI.lerp(PLATE_ON_HI, press)
	var cols := PackedColorArray()
	for p in pts:
		cols.append(hi.lerp(PLATE_LO, clampf((p.y - yt) / maxf(yb - yt, 1.0), 0.0, 1.0)))
	ci.draw_polygon(pts, cols)
	# ribs (grooves across the plate)
	var n: int = maxi(int(round((yb - yt) / (6.5 * u))) - 1, 3)
	for i in n:
		var k: float = (float(i) + 1.0) / (float(n) + 1.0)
		var y: float = lerpf(yt + 7.0 * u, yb - 3.0 * u, k)
		var hw: float = lerpf(half_t, r.size.x * 0.5, clampf((y - yt) / maxf(yb - yt, 1.0), 0.0, 1.0)) - 4.0 * u
		ci.draw_line(Vector2(cx - hw, y), Vector2(cx + hw, y), RIB_DARK, 1.6 * u)
		ci.draw_line(Vector2(cx - hw, y + 1.2 * u), Vector2(cx + hw, y + 1.2 * u), RIB_LIGHT, 0.7 * u)
	# rim + top bevel
	var rim: PackedVector2Array = pts.duplicate()
	rim.append(pts[0])
	ci.draw_polyline(rim, Color(0.89, 0.91, 0.95, 0.42), 1.0, true)
	ci.draw_line(Vector2(cx - half_t + cut, yt + 0.8), Vector2(cx + half_t - cut, yt + 0.8), Color(1, 1, 1, 0.55 - 0.25 * press), 1.0)
	# pivot bar with two brass bolts
	var bar := Rect2(r.position.x - 2.0 * u, yb, r.size.x + 4.0 * u, ph)
	ci.draw_rect(bar, Color(0.07, 0.08, 0.12, 0.92))
	ci.draw_line(bar.position + Vector2(1, ph * 0.3), Vector2(bar.end.x - 1, bar.position.y + ph * 0.3), Color(1, 1, 1, 0.34), 1.0)
	ci.draw_rect(bar, Color(0.54, 0.58, 0.66, 0.5), false, 1.0)
	for bx in [bar.position.x + 3.0 * u, bar.end.x - 3.0 * u]:
		ci.draw_circle(Vector2(bx, bar.position.y + ph * 0.5), 1.2 * u, BRASS)
	# LED
	var lc := Vector2(cx, yt + 3.6 * u)
	ci.draw_circle(lc, 2.0 * u, Color(0.02, 0.02, 0.03, 0.85))
	ci.draw_circle(lc, 1.5 * u, Color(led_col.darkened(0.72), 0.9).lerp(led_col, led))
	if led > 0.02:
		ci.draw_circle(lc, 4.6 * u, Color(led_col, 0.13 * led))
		ci.draw_circle(lc, 2.9 * u, Color(led_col, 0.26 * led))
		ci.draw_circle(lc - Vector2(0.4, 0.5) * u, 0.5 * u, Color(1, 1, 1, 0.8 * led))
	if amount >= 0.0:                                       # level marks (progressive throttle)
		for i in 4:
			var on: bool = amount >= 0.5 + 0.125 * float(i) + 0.06 and press > 0.2
			var my: float = lerpf(yb - 5.0 * u, yt + 9.0 * u, float(i) / 3.0)
			ci.draw_rect(Rect2(r.end.x + 2.5 * u, my - 1.2 * u, 2.2 * u, 2.4 * u), Color(led_col, 0.95) if on else Color(1, 1, 1, 0.16))


static func _plate(cx: float, yt: float, yb: float, half_t: float, half_b: float, cut: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(cx - half_t + cut, yt), Vector2(cx + half_t - cut, yt), Vector2(cx + half_t, yt + cut),
		Vector2(cx + half_b, yb), Vector2(cx - half_b, yb), Vector2(cx - half_t, yt + cut)])


## Round button: dark glass, steel ring; held = lighter glass, ring in the accent colour, a little smaller.
static func round_base(ci: CanvasItem, c: Vector2, r: float, press: float, accent: Color) -> void:
	var rr: float = r * (1.0 - 0.06 * press)
	ci.draw_circle(c + Vector2(0, 1.2), rr, Color(0, 0, 0, 0.22 * (1.0 - press)))
	ci.draw_circle(c, rr, GLASS.lerp(GLASS_ON, press))
	ci.draw_arc(c, rr, 0.0, TAU, 40, RING.lerp(Color(accent, 0.95), press), 1.2, true)
	ci.draw_arc(c, rr - 1.6, PI * 1.12, PI * 1.88, 14, Color(1, 1, 1, 0.20), 1.0, true)      # light from above
	if press > 0.02:
		ci.draw_arc(c, rr + 1.6, 0.0, TAU, 40, Color(accent, 0.22 * press), 2.0, true)


static func icon(ci: CanvasItem, id: String, c: Vector2, r: float, col: Color = ICON) -> void:
	var k: float = r / 15.0
	match id:
		"left", "right":
			var d: float = -1.0 if id == "left" else 1.0
			var a: float = r * 0.34
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(d * a * 1.05, 0), c + Vector2(-d * a * 0.75, -a * 1.15),
				c + Vector2(-d * a * 0.25, 0), c + Vector2(-d * a * 0.75, a * 1.15)]), col)
		"horn":                                              # trumpet + two sound waves
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-7, -2.2) * k, c + Vector2(-2.5, -2.2) * k, c + Vector2(2.5, -6) * k,
				c + Vector2(2.5, 6) * k, c + Vector2(-2.5, 2.2) * k, c + Vector2(-7, 2.2) * k]), col)
			ci.draw_arc(c + Vector2(2.5, 0) * k, 4.0 * k, -0.9, 0.9, 8, col, 1.3 * k, true)
			ci.draw_arc(c + Vector2(2.5, 0) * k, 7.0 * k, -0.8, 0.8, 10, Color(col, col.a * 0.7), 1.3 * k, true)
		"camera":                                            # film camera (the one of the HUD icon)
			ci.draw_rect(Rect2(c + Vector2(-7.5, -2.5) * k, Vector2(10, 7.5) * k), col, false, 1.5 * k)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(2.5, 0.2) * k, c + Vector2(7.5, -2.6) * k, c + Vector2(7.5, 5.2) * k,
				c + Vector2(2.5, 2.4) * k]), col)
			ci.draw_circle(c + Vector2(-5.0, -4.6) * k, 1.9 * k, col)
			ci.draw_circle(c + Vector2(0.0, -4.6) * k, 1.9 * k, col)
		"look":                                              # eye
			var pts := PackedVector2Array()
			for i in 13:
				var t: float = float(i) / 12.0
				pts.append(c + Vector2(lerpf(-8.0, 8.0, t), -sin(t * PI) * 5.0) * k)
			for i in 13:
				var t2: float = 1.0 - float(i) / 12.0
				pts.append(c + Vector2(lerpf(-8.0, 8.0, t2), sin(t2 * PI) * 5.0) * k)
			ci.draw_polyline(pts, col, 1.4 * k, true)
			ci.draw_circle(c, 2.6 * k, col)
		"voice":                                             # speech balloon with three dots (the CB radio line)
			ci.draw_rect(Rect2(c + Vector2(-7.5, -6.5) * k, Vector2(15, 10) * k), col, false, 1.5 * k)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-3.5, 3.5) * k, c + Vector2(1.0, 3.5) * k, c + Vector2(-5.0, 8.0) * k]), col)
			for dx in [-3.6, 0.0, 3.6]:
				ci.draw_circle(c + Vector2(dx, -1.5) * k, 1.15 * k, col)
		"passing":                                           # double chevron up: go past
			for dy in [-1.5, 4.0]:
				ci.draw_polyline(PackedVector2Array([c + Vector2(-5.5, dy + 1.5) * k, c + Vector2(0, dy - 4.0) * k,
					c + Vector2(5.5, dy + 1.5) * k]), col, 2.2 * k, true)
		"pause":
			ci.draw_rect(Rect2(c + Vector2(-4.4, -5.0) * k, Vector2(3.0, 10.0) * k), col)
			ci.draw_rect(Rect2(c + Vector2(1.4, -5.0) * k, Vector2(3.0, 10.0) * k), col)
