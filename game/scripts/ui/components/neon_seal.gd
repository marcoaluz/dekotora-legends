class_name NeonSeal
extends Control
## T-300: the 爆走 neon seal of the logo (same kanji and pink as the neon tower of the rest stop backdrop): a vertical
## rounded box of neon tube with 爆 over 走, soft halo in layers and the classic tired-tube flicker on 走 every few
## seconds. 2D only, drawn in _draw (cheap: a few strings and style boxes).

const BOX := Vector2(64, 118)
const PINK := Color("#ff2e88")
const CORE := Color("#ffe1ef")
const KANJI: Array[String] = ["爆", "走"]
## Flicker program of 走 (seconds inside the 5.2 s cycle where the tube dips).
const DIPS: Array[Vector2] = [Vector2(3.10, 3.16), Vector2(3.24, 3.27), Vector2(3.33, 3.45)]
const CYCLE: float = 5.2

var s: float = 1.0
var _font: FontVariation
var _t: float = 0.0
var _lit: Array[float] = [1.0, 1.0]
var _box_frames: Array[StyleBoxFlat] = []


func _init(scale_k: float = 1.0) -> void:
	s = scale_k
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = BOX * s
	size = BOX * s


func _ready() -> void:
	_font = FontVariation.new()
	_font.base_font = load("res://assets/fonts/NotoSansJP.ttf") as Font
	_font.variation_opentype = {2003265652: 700}       # "wght" axis: bold tube
	for layer in [[10.0, 0.10], [6.0, 0.22], [3.0, 0.55], [1.4, 1.0]]:
		var sb := StyleBoxFlat.new()
		sb.draw_center = false
		sb.set_corner_radius_all(int(10 * s))
		sb.set_border_width_all(maxi(int(layer[0] * s), 1))
		sb.border_color = Color(PINK, float(layer[1])) if layer[1] < 1.0 else CORE
		sb.anti_aliasing = true
		_box_frames.append(sb)
	for a in OS.get_cmdline_user_args():          # screenshots: steady tube
		if a == "--logo-steady":
			set_process(false)


func _process(delta: float) -> void:
	_t += delta
	var c: float = fmod(_t, CYCLE)
	var lit: float = 1.0
	for d in DIPS:
		if c >= d.x and c < d.y:
			lit = 0.18
	if lit != _lit[1]:
		_lit[1] = lit
		queue_redraw()


## Light level of each kanji (0..1); tests read it.
func lit_levels() -> Array[float]:
	return _lit.duplicate()


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, BOX * s).grow(-4.0 * s)
	draw_rect(r.grow(-2.0 * s), Color(0.06, 0.02, 0.07, 0.72))   # dark backing plate
	for sb in _box_frames:
		draw_style_box(sb, r)
	var fs: int = int(round(42.0 * s))
	for i in KANJI.size():
		var k: String = KANJI[i]
		var w: float = _font.get_string_size(k, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var p := Vector2((BOX.x * s - w) * 0.5, (14.0 + 50.0 * i) * s + _font.get_ascent(fs) * 0.86)
		var a: float = _lit[i]
		draw_string_outline(_font, p, k, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, int(16 * s), Color(PINK, 0.10 * a))
		draw_string_outline(_font, p, k, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, int(8 * s), Color(PINK, 0.30 * a))
		draw_string_outline(_font, p, k, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, int(3 * s), Color(PINK, 0.85 * a))
		draw_string(_font, p, k, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, CORE.lerp(PINK, 1.0 - a))
