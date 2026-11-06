class_name CockpitDials
extends Control
## T-325: face of the instrument cluster (dials, scales, numbers, warning-lamp icons), drawn ONCE into a SubViewport
## when the race starts (no texture file in the APK). The needles and the lamps are drawn by the cluster shader on
## top (CockpitLook.CLUSTER_SHADER), so this image never changes. Only Latin text (T-309).
## Layout in pixels of the 1024x384 face; `uv_*` give the same numbers in UV for the shader.

const SIZE := Vector2i(1024, 384)
const PHYS := Vector2(0.56, 0.21)          # metres on the dashboard
const SPEED_C := Vector2(300, 200)
const TACHO_C := Vector2(724, 200)
const BIG_R: float = 150.0
const SMALL_R: float = 56.0
const FUEL_C := Vector2(70, 112)
const TEMP_C := Vector2(70, 282)
const TURBO_C := Vector2(954, 112)
const AIR_C := Vector2(954, 282)
## Lamps: left arrow, right arrow, high beam, brake, engine, passing (rects in px: x, y, w, h).
const LAMPS: Array[Rect2] = [Rect2(462, 26, 44, 36), Rect2(518, 26, 44, 36), Rect2(462, 300, 44, 34),
		Rect2(518, 300, 44, 34), Rect2(462, 340, 44, 34), Rect2(518, 340, 44, 34)]
const LAMP_COLORS: Array[Color] = [Color("#39ff6a"), Color("#39ff6a"), Color("#4aa8ff"), Color("#ff3b30"),
		Color("#ffb020"), Color("#ffb020")]
const FACE_COLORS: Dictionary = {
	"jp": [Color("#08090b"), Color("#f2f2ee"), Color("#e8402a")],
	"us": [Color("#e9dfc6"), Color("#1a1612"), Color("#b0261c")],
	"hayate": [Color("#070b14"), Color("#8fe6ff"), Color("#ff3d6e")],
}

var family: String = "jp"
var redline: float = 2400.0
var _font: Font


static func uv(p: Vector2) -> Vector2:
	return p / Vector2(SIZE)


## Shader uniforms that describe this layout.
static func shader_layout() -> Dictionary:
	var rects: Array = []
	for r in LAMPS:
		rects.append(Vector4(r.position.x / SIZE.x, r.position.y / SIZE.y, r.end.x / SIZE.x, r.end.y / SIZE.y))
	var cols: Array = []
	for c in LAMP_COLORS:
		cols.append(Vector4(c.r, c.g, c.b, 1.0))
	return {
		"aspect": float(SIZE.x) / float(SIZE.y),
		"centers_a": Vector4(uv(SPEED_C).x, uv(SPEED_C).y, uv(TACHO_C).x, uv(TACHO_C).y),
		"centers_b": Vector4(uv(TURBO_C).x, uv(TURBO_C).y, uv(FUEL_C).x, uv(FUEL_C).y),
		"centers_c": Vector4(uv(TEMP_C).x, uv(TEMP_C).y, uv(AIR_C).x, uv(AIR_C).y),
		"radii": Vector4(BIG_R / SIZE.y, SMALL_R / SIZE.y, 0.0, 0.0),
		"lamp_rects": rects, "lamp_cols": cols,
	}


## Builds the SubViewport (renders once) under `parent`; returns its texture (empty without a screen).
static func make(parent: Node, family_: String, redline_: float) -> ViewportTexture:
	var vp := SubViewport.new()
	vp.name = "CockpitDialsVP"
	vp.size = SIZE
	vp.disable_3d = true
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	var d := CockpitDials.new()
	d.family = family_
	d.redline = redline_
	d.size = Vector2(SIZE)
	vp.add_child(d)
	parent.add_child(vp)
	return vp.get_texture()


func _ready() -> void:
	_font = ThemeDB.fallback_font


func _col(i: int) -> Color:
	return (FACE_COLORS.get(family, FACE_COLORS["jp"]) as Array)[i]


func _text(p: Vector2, s: String, fs: int, c: Color) -> void:
	var w: float = _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(_font, p + Vector2(-w * 0.5, fs * 0.36), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, c)


## Point on a dial at needle angle `a` (from 12 o'clock, clockwise) and radius `r`.
static func at(c: Vector2, a: float, r: float) -> Vector2:
	return c + Vector2(sin(a), -cos(a)) * r


func _dial(c: Vector2, r: float, lo: float, hi: float, major: float, minor: float, label_div: float, sweep: float,
		red_from: float, unit: String, title: String) -> void:
	var fg: Color = _col(1)
	var red: Color = _col(2)
	draw_circle(c, r, _col(0).lightened(0.04))
	draw_arc(c, r - 2.0, 0.0, TAU, 96, fg.darkened(0.55), 3.0)
	var steps: int = int(roundf((hi - lo) / minor))
	for i in steps + 1:
		var v: float = lo + minor * i
		var a: float = CockpitMotion.needle(v, lo, hi, sweep)
		var is_major: bool = absf(fmod(v - lo, major)) < 0.001 or absf(fmod(v - lo, major) - major) < 0.001
		var r0: float = r * (0.80 if is_major else 0.87)
		var col: Color = red if red_from > 0.0 and v >= red_from else fg
		draw_line(at(c, a, r0), at(c, a, r * 0.94), col, 4.0 if is_major else 2.0, true)
		if is_major and label_div > 0.0:
			_text(at(c, a, r * 0.64), str(int(roundf(v / label_div))), int(r * 0.15), col)
	if red_from > 0.0:
		var a0: float = CockpitMotion.needle(red_from, lo, hi, sweep)
		var a1: float = CockpitMotion.needle(hi, lo, hi, sweep)
		draw_arc(c, r * 0.965, a0 - PI * 0.5, a1 - PI * 0.5, 24, red, r * 0.05)
	if unit != "":
		_text(c + Vector2(0, r * 0.38), unit, int(r * 0.11), fg.darkened(0.2))
	if title != "":
		_text(c + Vector2(0, r * 0.58), title, int(r * 0.09), fg.darkened(0.35))


func _small(c: Vector2, l: String, rgt: String, title: String, red_right: bool) -> void:
	var fg: Color = _col(1)
	draw_circle(c, SMALL_R, _col(0).lightened(0.05))
	draw_arc(c, SMALL_R - 1.5, 0.0, TAU, 64, fg.darkened(0.55), 2.5)
	for i in 5:
		var a: float = -CockpitMotion.SMALL_SWEEP_RAD * 0.5 + CockpitMotion.SMALL_SWEEP_RAD * i / 4.0
		var col: Color = _col(2) if red_right and i == 4 else fg
		draw_line(at(c, a, SMALL_R * (0.72 if i % 2 == 0 else 0.8)), at(c, a, SMALL_R * 0.92), col, 3.0, true)
	_text(at(c, -CockpitMotion.SMALL_SWEEP_RAD * 0.5, SMALL_R * 0.5), l, 15, fg)
	_text(at(c, CockpitMotion.SMALL_SWEEP_RAD * 0.5, SMALL_R * 0.5), rgt, 15, _col(2) if red_right else fg)
	_text(c + Vector2(0, SMALL_R * 0.42), title, 13, fg.darkened(0.25))


func _arrow(r: Rect2, left: bool) -> void:
	var c: Vector2 = r.get_center()
	var s: float = r.size.y * 0.42
	var d: float = -1.0 if left else 1.0
	var pts := PackedVector2Array([c + Vector2(d * s * 1.1, 0), c + Vector2(0, -s), c + Vector2(0, -s * 0.45),
			c + Vector2(-d * s, -s * 0.45), c + Vector2(-d * s, s * 0.45), c + Vector2(0, s * 0.45), c + Vector2(0, s)])
	if not left:
		pts.reverse()
	draw_colored_polygon(pts, Color(0.85, 0.85, 0.85))


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(SIZE)), _col(0))
	var tmax: float = CockpitMotion.tacho_max(redline)
	_dial(SPEED_C, BIG_R, 0.0, CockpitMotion.SPEEDO_MAX_KMH, 20.0, 10.0, 1.0, CockpitMotion.SWEEP_RAD, 0.0, "km/h", "")
	_dial(TACHO_C, BIG_R, 0.0, tmax, 500.0, 250.0, 100.0, CockpitMotion.SWEEP_RAD, redline, "x100 r/min", "DIESEL")
	_small(FUEL_C, "E", "F", "FUEL", false)
	_small(TEMP_C, "C", "H", "TEMP", true)
	_small(TURBO_C, "0", "2", "TURBO", true)
	_small(AIR_C, "0", "10", "AIR", false)
	var lc := Color(0.85, 0.85, 0.85)
	_arrow(LAMPS[0], true)
	_arrow(LAMPS[1], false)
	var hb: Rect2 = LAMPS[2]                                        # high beam: lamp + rays
	draw_circle(hb.get_center() + Vector2(-6, 0), 9.0, lc)
	for k in 4:
		var y: float = hb.get_center().y - 9.0 + k * 6.0
		draw_line(Vector2(hb.get_center().x + 6, y), Vector2(hb.get_center().x + 18, y), lc, 2.5)
	var br: Rect2 = LAMPS[3]                                        # brake: (!) in a circle
	draw_arc(br.get_center(), 12.0, 0.0, TAU, 32, lc, 3.0)
	_text(br.get_center(), "!", 20, lc)
	var en: Rect2 = LAMPS[4]                                        # engine block
	draw_rect(Rect2(en.get_center() - Vector2(13, 8), Vector2(26, 16)), lc)
	draw_rect(Rect2(en.get_center() + Vector2(-7, -13), Vector2(14, 5)), lc)
	var ps: Rect2 = LAMPS[5]                                        # passing (turbo boost on)
	_text(ps.get_center(), "P", 22, lc)
	# odometer window between the dials
	draw_rect(Rect2(472, 170, 80, 26), Color(0.02, 0.02, 0.02))
	_text(Vector2(512, 183), "045127", 17, Color(0.9, 0.9, 0.85))
