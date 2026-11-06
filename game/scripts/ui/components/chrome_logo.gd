class_name ChromeLogo
extends Control
## T-300: game logo "CHROME DYNASTY" (big chrome letters with a shine that sweeps across), "TRUCK DEKOTORA" smaller
## in gold underneath and the neon 爆走 seal on the right (NeonSeal). Drawn in _draw with one canvas shader: the
## glyph passes are tagged by vertex colour (magenta = chrome face, cyan = gold face, anything else = drawn as is).
## Used by the main menu, the boot splash generator (tools_dev/make_splash_t300.gd) and the store art.

const CHROME_TAG := Color(1, 0, 1)
const GOLD_TAG := Color(0, 1, 1)
const OUTLINE := Color("#070a1a")
const RIM := Color("#f5cc5a")
const SHADER := """
shader_type canvas_item;
uniform float face_top = 0.0;
uniform float face_h = 64.0;
uniform float sub_top = 80.0;
uniform float sub_h = 24.0;
uniform float width = 500.0;
uniform float shine_period = 4.5;
uniform float shine_offset = 0.0;
uniform float shine_still = -1.0;     // >= 0: shine frozen at this point (screenshots / tests)
varying vec2 lp;
void vertex() { lp = VERTEX; }
vec3 chrome(float t) {
	vec3 sky_hi = vec3(0.97, 0.99, 1.0);
	vec3 sky_lo = vec3(0.45, 0.66, 0.95);
	vec3 horizon = vec3(0.10, 0.07, 0.18);
	vec3 ground = vec3(0.86, 0.46, 0.30);
	vec3 ground_hi = vec3(1.0, 0.90, 0.68);
	vec3 c;
	if (t < 0.5) {
		c = mix(sky_hi, sky_lo, smoothstep(0.0, 0.5, t));
		c += vec3(1.0) * smoothstep(0.40, 0.49, t) * 0.55;          // bright line just above the horizon
	} else {
		float g = (t - 0.5) / 0.5;
		c = mix(horizon, ground, smoothstep(0.0, 0.55, g));
		c = mix(c, ground_hi, smoothstep(0.6, 1.0, g));
	}
	return c;
}
vec3 gold(float t) {
	vec3 a = vec3(1.0, 0.96, 0.72);
	vec3 b = vec3(0.96, 0.78, 0.30);
	vec3 d = vec3(0.50, 0.30, 0.06);
	vec3 e = vec3(1.0, 0.86, 0.48);
	if (t < 0.5) return mix(a, b, t / 0.5);
	if (t < 0.62) return mix(b, d, (t - 0.5) / 0.12);
	return mix(d, e, (t - 0.62) / 0.38);
}
float shine_at(vec2 p, float tt) {
	float s = shine_still >= 0.0 ? shine_still : fract((TIME + shine_offset) / shine_period);
	float pos = mix(-0.25, 1.25, clamp(s * 1.7, 0.0, 1.0));     // sweeps in the first 60% of the period, then rests
	float d = p.x / width - pos + (tt - 0.5) * 0.12;
	return exp(-d * d / 0.0012) + 0.35 * exp(-d * d / 0.012);
}
void fragment() {
	vec4 c = COLOR;
	bool is_chrome = c.r > 0.9 && c.g < 0.1 && c.b > 0.9;
	bool is_gold = c.r < 0.1 && c.g > 0.9 && c.b > 0.9;
	if (is_chrome) {
		float t = clamp((lp.y - face_top) / face_h, 0.0, 1.0);
		vec3 col = chrome(t);
		col += vec3(1.0) * shine_at(lp, t) * 0.85;
		COLOR = vec4(col, c.a);
	} else if (is_gold) {
		float t = clamp((lp.y - sub_top) / sub_h, 0.0, 1.0);
		vec3 col = gold(t) + vec3(1.0, 0.95, 0.8) * shine_at(lp, t) * 0.55;
		COLOR = vec4(col, c.a);
	}
}
"""

## Overall size factor (1.0 = title 64 px in the 960x540 base).
@export var logo_scale: float = 1.0
## Show the neon 爆走 seal on the right.
@export var with_seal: bool = true
## T-328: a faint mirror image of CHROME DYNASTY under the logo, as on a wet/glossy floor (fades down).
@export var reflect: bool = false

const REFLECT_SHADER := """
shader_type canvas_item;
uniform float face_top = 0.0;
uniform float face_h = 64.0;
uniform float strength = 0.32;
varying vec2 lp;
void vertex() { lp = VERTEX; }
void fragment() {
	vec4 c = COLOR;
	if (c.r > 0.9 && c.g < 0.1 && c.b > 0.9) {
		float t = clamp((lp.y - face_top) / face_h, 0.0, 1.0);
		vec3 col = mix(vec3(0.55, 0.66, 0.9), vec3(0.85, 0.5, 0.4), t);
		COLOR = vec4(col, c.a * strength * smoothstep(0.15, 1.0, t));
	} else {
		COLOR = vec4(c.rgb, c.a * strength * 0.5);
	}
}
"""

var title: String = "CHROME DYNASTY"
var subtitle: String = "TRUCK DEKOTORA"
var seal: NeonSeal
var _mat: ShaderMaterial
var _font: Font
var _title_size: int = 64
var _sub_size: int = 22
var _title_w: float = 0.0


func _init(s: float = 1.0, seal_on: bool = true) -> void:
	logo_scale = s
	with_seal = seal_on
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	var t: String = Tr.t("game.title")
	if t != "game.title":
		title = t.to_upper()
	var st: String = Tr.t("game.subtitle")
	if st != "game.subtitle":
		subtitle = st.to_upper()
	_font = UiTheme.heading_font(true, -0.2)
	_title_size = int(round(64.0 * logo_scale))
	_sub_size = int(round(22.0 * logo_scale))
	_title_w = _font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, _title_size).x
	var sh := Shader.new()
	sh.code = SHADER
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	material = _mat
	_layout()
	if with_seal:
		seal = NeonSeal.new(logo_scale)
		add_child(seal)
		seal.position = Vector2(_title_w + 14.0 * logo_scale, 4.0 * logo_scale)
	custom_minimum_size = Vector2(_title_w + (14.0 + NeonSeal.BOX.x) * logo_scale if with_seal else _title_w,
			_sub_top() + _sub_size * 1.25)
	if reflect:
		_add_reflection()
	for a in OS.get_cmdline_user_args():         # screenshots: shine frozen half way
		if a.begins_with("--logo-shine="):
			_mat.set_shader_parameter("shine_still", float(a.substr(13)))


## T-328: the reflection is a flipped child (scale y = -1) drawing the title again with its own fading material.
func _add_reflection() -> void:
	var refl := Control.new()
	refl.name = "Reflection"
	refl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = REFLECT_SHADER
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("face_top", _ascent() - _title_size * 0.70)
	m.set_shader_parameter("face_h", _title_size * 0.70)
	refl.material = m
	refl.draw.connect(func() -> void:
		refl.draw_string(_font, Vector2(0.0, _ascent()), title, HORIZONTAL_ALIGNMENT_LEFT, -1, _title_size, CHROME_TAG))
	add_child(refl)
	var floor_y: float = custom_minimum_size.y + 4.0 * logo_scale
	refl.scale = Vector2(1, -1)
	refl.position = Vector2(0.0, floor_y + _ascent())
	refl.size = Vector2(_title_w, _ascent())
	custom_minimum_size.y = floor_y + _title_size * 0.5


func _ascent() -> float:
	return _font.get_ascent(_title_size)


## Top of the subtitle line: a little under the title's baseline (the font's ascent is taller than its capitals).
func _sub_top() -> float:
	return _ascent() - _font.get_ascent(_sub_size) + _sub_size * 0.70 + 12.0 * logo_scale


func _layout() -> void:
	var asc: float = _ascent()
	# cap height of Rajdhani ~ 0.70 em; the face runs from baseline - cap to baseline
	var cap: float = _title_size * 0.70
	_mat.set_shader_parameter("face_top", asc - cap)
	_mat.set_shader_parameter("face_h", cap)
	var sub_asc: float = _font.get_ascent(_sub_size)
	_mat.set_shader_parameter("sub_top", _sub_top() + sub_asc - _sub_size * 0.70)
	_mat.set_shader_parameter("sub_h", _sub_size * 0.70)
	_mat.set_shader_parameter("width", maxf(_title_w, 1.0))


## Shine phase (s): two logos on the same screen do not sweep together.
func set_shine_offset(s: float) -> void:
	if _mat != null:
		_mat.set_shader_parameter("shine_offset", s)


func _draw() -> void:
	if _font == null:
		return
	var s: float = logo_scale
	var base := Vector2(0.0, _ascent())
	# drop shadow, thick dark outline, thin gold rim, chrome face
	draw_string_outline(_font, base + Vector2(3, 5) * s, title, HORIZONTAL_ALIGNMENT_LEFT, -1, _title_size, int(12 * s), Color(0, 0, 0, 0.55))
	draw_string_outline(_font, base, title, HORIZONTAL_ALIGNMENT_LEFT, -1, _title_size, int(11 * s), OUTLINE)
	draw_string_outline(_font, base, title, HORIZONTAL_ALIGNMENT_LEFT, -1, _title_size, int(4 * s), RIM)
	draw_string(_font, base, title, HORIZONTAL_ALIGNMENT_LEFT, -1, _title_size, CHROME_TAG)
	# subtitle: spaced gold letters centred under the title, with a thin line on each side
	var sub_base_y: float = _sub_top() + _font.get_ascent(_sub_size)
	var spacing: float = 7.0 * s
	var widths: Array[float] = []
	var total: float = 0.0
	for ch in subtitle:
		var w: float = _font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, _sub_size).x
		widths.append(w)
		total += w + spacing
	total -= spacing
	var x: float = (_title_w - total) * 0.5
	var line_y: float = sub_base_y - _sub_size * 0.34
	var gap: float = 12.0 * s
	draw_line(Vector2(6.0 * s, line_y), Vector2(x - gap, line_y), Color(RIM, 0.8), maxf(2.0 * s, 1.0))
	draw_line(Vector2(x + total + gap, line_y), Vector2(_title_w - 6.0 * s, line_y), Color(RIM, 0.8), maxf(2.0 * s, 1.0))
	var i: int = 0
	for ch in subtitle:
		var p := Vector2(x, sub_base_y)
		draw_string_outline(_font, p, ch, HORIZONTAL_ALIGNMENT_LEFT, -1, _sub_size, int(6 * s), OUTLINE)
		draw_string(_font, p, ch, HORIZONTAL_ALIGNMENT_LEFT, -1, _sub_size, GOLD_TAG)
		x += widths[i] + spacing
		i += 1
