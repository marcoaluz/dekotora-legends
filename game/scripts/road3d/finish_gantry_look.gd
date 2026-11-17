class_name FinishGantryLook
extends RefCounted
## T-446: materials of the finish gantry (FinishGantry). Three cheap shaders, no textures:
## - STRUCTURE: fake chrome (reflection of a sky gradient with a bright horizon line, from the view and the normal;
##   works the same in Compatibility and Forward+), lacquer and matte paint picked per vertex (GantryMesh), cloth wave;
## - LIGHTS: unshaded bulbs with a running chase, steady neon and flat lit squares (HDR at night -> bloom);
## - POOL (night only): additive light on the asphalt under the gantry, gold in the middle and neon pink at the rim.

const STRUCTURE := """
shader_type spatial;
render_mode cull_disabled;
uniform vec3 env_top : source_color;
uniform vec3 env_hor : source_color;
uniform vec3 env_low : source_color;
uniform vec3 env_glint : source_color;
uniform float env_energy = 1.0;
uniform float wave_amp = 0.12;
varying float v_mat;
void vertex() {
	v_mat = UV.x;
	if (UV2.x > 0.0) {
		float ph = TIME * 2.4 + VERTEX.x * 1.1 + VERTEX.y * 0.8 + UV2.y;
		VERTEX.z += (sin(ph) * 0.7 + sin(ph * 2.3 + 1.7) * 0.3) * wave_amp * UV2.x;
	}
}
void fragment() {
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	float y = reflect(-v, n).y;
	vec3 env = y >= 0.0 ? mix(env_hor, env_top, smoothstep(0.0, 0.6, y)) : mix(env_hor * 0.3, env_low, smoothstep(0.0, -0.3, y));
	env += env_glint * exp(-abs(y - 0.03) * 22.0);
	if (v_mat < 0.5) {
		ALBEDO = COLOR.rgb * 0.12;
		ROUGHNESS = 0.22;
		SPECULAR = 0.9;
		EMISSION = env * COLOR.rgb * env_energy;
	} else if (v_mat < 1.5) {
		ALBEDO = COLOR.rgb;
		ROUGHNESS = 0.28;
		SPECULAR = 0.7;
		EMISSION = env * 0.07 * env_energy;
	} else {
		ALBEDO = COLOR.rgb;
		ROUGHNESS = 0.85;
		SPECULAR = 0.25;
	}
}
"""

const LIGHTS := """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform float level = 1.0;
uniform float flat_level = 1.0;
uniform float chase_speed = 3.0;
varying vec2 v_k;
void vertex() {
	v_k = UV;
}
void fragment() {
	float b = level;
	if (v_k.y < 0.5) {
		float s = fract((v_k.x - TIME * chase_speed) / 6.0);
		b *= mix(0.42, 1.0, smoothstep(0.62, 0.7, s) * (1.0 - smoothstep(0.92, 1.0, s)) + step(s, 0.02));
	} else if (v_k.y < 1.5) {
		b *= 0.94 + 0.06 * sin(TIME * 5.0 + v_k.x);
	} else {
		b = flat_level;
	}
	ALBEDO = COLOR.rgb * b;
}
"""

const POOL := """
shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 col_mid : source_color;
uniform vec3 col_rim : source_color;
uniform float energy = 0.5;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float f = clamp(1.0 - r, 0.0, 1.0);
	f *= f;
	ALBEDO = mix(col_rim, col_mid, smoothstep(0.15, 0.75, f)) * f * energy;
}
"""

const CHROME := Color("#dfe6f0")
const CHROME_DARK := Color("#7a8597")
const GOLD := Color("#f5cc5a")
const GOLD_DARK := Color("#d29a2e")
const LACQUER_BLACK := Color("#14122a")
const LACQUER_RED := Color("#8e1b2a")
const RED := Color("#d1303f")
const WHITE := Color("#f4f1ea")
const INK := Color("#0b0a14")
const NEON_PINK := Color("#ff2e88")
const NEON_CYAN := Color("#21e6ff")
const BULB_WARM := Color("#ffe9c2")
const BULB_AMBER := Color("#ffb347")
const SIGN_GOLD := Color("#fff35c")


## 0 = night, 1 = day (dusk in between).
static func day_of(tod: TimeOfDay) -> float:
	return tod.day_amount if tod != null else 1.0


static func structure(tod: TimeOfDay) -> ShaderMaterial:
	var d: float = day_of(tod)
	var m := ShaderMaterial.new()
	m.shader = _shader(STRUCTURE)
	m.set_shader_parameter("env_top", Color("#1e1b3d").lerp(Color("#4a7cc0"), d))
	m.set_shader_parameter("env_hor", Color("#3c3a73").lerp(Color("#e4ecf5"), d))
	m.set_shader_parameter("env_low", Color("#0b0a14").lerp(Color("#26262b"), d))
	var glint: Color = NEON_PINK.lerp(Color(1, 1, 1), maxf(d, 0.3))
	if tod != null and d > 0.2 and d < 0.8:
		glint = tod.horizon_glow.lerp(Color(1, 0.8, 0.5), 0.5)        # dusk: the sunset in the chrome
	m.set_shader_parameter("env_glint", glint * lerpf(0.6, 0.55, d))
	m.set_shader_parameter("env_energy", lerpf(0.75, 1.0, d))
	return m


static func lights(tod: TimeOfDay) -> ShaderMaterial:
	var d: float = day_of(tod)
	var neon: float = tod.neon_energy if tod != null else 1.0
	var m := ShaderMaterial.new()
	m.shader = _shader(LIGHTS)
	m.set_shader_parameter("level", lerpf(2.6 * neon, 1.05, d))
	m.set_shader_parameter("flat_level", lerpf(1.25, 0.95, d))
	return m


static func pool(tod: TimeOfDay) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _shader(POOL)
	m.set_shader_parameter("col_mid", Color("#ffb347"))
	m.set_shader_parameter("col_rim", NEON_PINK)
	m.set_shader_parameter("energy", 0.55 * (1.0 - day_of(tod)))
	return m


static var _cache: Dictionary = {}


static func _shader(code: String) -> Shader:
	if not _cache.has(code):
		var s := Shader.new()
		s.code = code
		_cache[code] = s
	return _cache[code]
