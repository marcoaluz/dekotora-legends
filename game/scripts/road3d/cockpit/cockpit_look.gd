class_name CockpitLook
extends RefCounted
## T-325: materials of the first-person cab. Everything is procedural (shaders / flat colours, no texture files):
## plastic dashboard, headliner, door vinyl, chrome, leather rim, white cotton driving gloves, jacket sleeves,
## button-tufted velvet (botan-hari, the classic dekotora upholstery), gold fringe, chandelier crystals, neon strips.
## Interior surfaces never receive the sun's shadow (the cab roof would make everything black and the shadow map
## flickers at 30 cm); `set_fill` lifts them at night / in tunnels so the cab stays readable.

## Colours per dashboard family (top = anti-glare top, body = lower dash, liner = ceiling, door = door panel).
const FAMILY_COLORS: Dictionary = {
	"jp": {"top": Color("#3a3b40"), "body": Color("#5d5c5a"), "liner": Color("#8d8a84"), "door": Color("#4a4b4f"), "seat": Color("#2f3036")},
	"us": {"top": Color("#2a2522"), "body": Color("#6a4a33"), "liner": Color("#8a7f70"), "door": Color("#3d3530"), "seat": Color("#3a2c25")},
	"hayate": {"top": Color("#1f2125"), "body": Color("#3a3d43"), "liner": Color("#6f7279"), "door": Color("#34373d"), "seat": Color("#25272c")},
}
const TUFT_RED := Color("#6a1424")       # same burgundy as the windshield art of the part (interior_tufted.png)
const CURTAIN_RED := Color("#9c2a3a")    # interior_curtain.png
const GOLD := Color("#d9aa45")
const NEON_PINK := Color("#ff4fd8")
const AMBER := Color("#ffb347")

const TUFT_SHADER := """
shader_type spatial;
render_mode cull_disabled, shadows_disabled;
uniform vec3 base_col : source_color = vec3(0.42, 0.08, 0.14);
uniform float cell = 0.085;
uniform float depth = 0.9;
uniform float fill = 0.0;
void fragment() {
	vec2 p = UV / cell;
	vec2 q = vec2(p.x + p.y, p.x - p.y) * 0.70710678;
	vec2 f = fract(q) - 0.5;
	float h = cos(3.14159 * f.x) * cos(3.14159 * f.y);
	vec2 g = vec2(-sin(3.14159 * f.x) * cos(3.14159 * f.y), -cos(3.14159 * f.x) * sin(3.14159 * f.y)) * depth;
	vec2 gu = vec2(g.x + g.y, g.x - g.y) * 0.70710678;
	NORMAL_MAP = normalize(vec3(-gu * 0.5, 1.0)) * 0.5 + 0.5;
	vec2 b = fract(q + 0.5) - 0.5;
	float btn = 1.0 - smoothstep(0.07, 0.11, length(b));
	float crease = smoothstep(-0.2, 0.6, h);
	vec3 col = base_col * mix(0.45, 1.0, crease);
	col = mix(col, vec3(0.05, 0.04, 0.05), btn * 0.85);
	ALBEDO = col;
	ROUGHNESS = mix(0.82, 0.35, btn);
	METALLIC = btn * 0.6;
	RIM = 0.65;
	RIM_TINT = 0.85;
	EMISSION = col * fill;
}
"""

const CLUSTER_SHADER := """
shader_type spatial;
render_mode cull_disabled, shadows_disabled;
uniform sampler2D face : source_color, filter_linear_mipmap;
uniform float has_face = 0.0;
uniform float aspect = 2.6667;
uniform vec4 centers_a;      // speed (xy), tacho (zw) in face UV
uniform vec4 centers_b;      // turbo, fuel
uniform vec4 centers_c;      // temp, air
uniform vec4 radii;          // big, small, -, -
uniform vec4 ang_a;          // speed, tacho, turbo, fuel (rad from 12 o'clock, clockwise)
uniform vec2 ang_b;          // temp, air
uniform float backlight = 0.0;
uniform float glow_k = 1.4;   // light (cream) faces glow less: they would burn white at night
uniform vec4 lamps_a;        // left, right, high beam, brake
uniform vec2 lamps_b;        // engine, passing
uniform vec4 lamp_rects[6];
uniform vec4 lamp_cols[6];
float needle(vec2 uv, vec2 c, float r, float a, float w) {
	vec2 d = (uv - c) * vec2(aspect, 1.0);
	vec2 dir = vec2(sin(a), -cos(a));
	float along = dot(d, dir);
	float side = abs(d.x * dir.y - d.y * dir.x);
	float wid = w * mix(1.0, 0.35, clamp(along / r, 0.0, 1.0));
	return (1.0 - smoothstep(wid, wid * 1.6, side)) * step(-r * 0.18, along) * (1.0 - step(r * 0.86, along));
}
void fragment() {
	vec2 uv = UV;
	vec3 col = vec3(0.04, 0.045, 0.05);
	vec4 tf = texture(face, uv);
	col = mix(col, tf.rgb, has_face);
	float glow = backlight * dot(tf.rgb, vec3(0.33)) * has_face;
	float n = 0.0;
	n = max(n, needle(uv, centers_a.xy, radii.x, ang_a.x, 0.012));
	n = max(n, needle(uv, centers_a.zw, radii.x, ang_a.y, 0.012));
	n = max(n, needle(uv, centers_b.xy, radii.y, ang_a.z, 0.008));
	n = max(n, needle(uv, centers_b.zw, radii.y, ang_a.w, 0.008));
	n = max(n, needle(uv, centers_c.xy, radii.y, ang_b.x, 0.008));
	n = max(n, needle(uv, centers_c.zw, radii.y, ang_b.y, 0.008));
	vec3 ncol = vec3(1.0, 0.34, 0.08);
	col = mix(col, ncol, n);
	float hub = 0.0;
	hub = max(hub, 1.0 - step(radii.x * 0.08, length((uv - centers_a.xy) * vec2(aspect, 1.0))));
	hub = max(hub, 1.0 - step(radii.x * 0.08, length((uv - centers_a.zw) * vec2(aspect, 1.0))));
	col = mix(col, vec3(0.12), hub);
	vec3 em = col * glow * glow_k + ncol * n * (0.25 + backlight * 1.4);
	float on[6] = float[6](lamps_a.x, lamps_a.y, lamps_a.z, lamps_a.w, lamps_b.x, lamps_b.y);
	for (int i = 0; i < 6; i++) {
		vec4 r = lamp_rects[i];
		if (uv.x > r.x && uv.x < r.z && uv.y > r.y && uv.y < r.w) {
			float m = dot(tf.rgb, vec3(0.33)) * has_face;
			col = mix(col, lamp_cols[i].rgb * m, on[i]);
			em += lamp_cols[i].rgb * m * on[i] * 2.4;
		}
	}
	ALBEDO = col;
	ROUGHNESS = 0.85;            // matte printed face: no sky reflection tinting it brown / white
	SPECULAR = 0.15;
	EMISSION = em;
}
"""

const GLASS_SHADER := """
shader_type spatial;
render_mode blend_mix, cull_disabled, shadows_disabled, depth_draw_never, unshaded;
uniform float strength = 1.0;
uniform vec3 tint : source_color = vec3(0.55, 0.62, 0.66);
void fragment() {
	float edge = smoothstep(0.0, 0.12, UV.y) * smoothstep(1.0, 0.86, UV.y);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	float dash = (1.0 - smoothstep(0.0, 0.35, UV.y)) * 0.06;            // reflection of the dash at the bottom
	float streak = smoothstep(0.985, 1.0, sin((UV.x * 7.0 + UV.y * 2.0) * 3.14159)) * 0.02;
	ALBEDO = tint;
	ALPHA = clamp((0.035 + fres * 0.18 + dash + streak) * strength * mix(1.0, 0.6, edge), 0.0, 0.3);
}
"""

const MIRROR_SHADER := """
shader_type spatial;
render_mode cull_disabled, shadows_disabled, unshaded;
uniform sampler2D view : source_color, filter_linear;
uniform float live = 0.0;
uniform vec3 sky_top : source_color = vec3(0.45, 0.55, 0.68);
uniform vec3 sky_bot : source_color = vec3(0.18, 0.19, 0.21);
uniform float dim = 0.92;
void fragment() {
	vec2 uv = vec2(1.0 - UV.x, UV.y);
	vec3 fake = mix(sky_top, sky_bot, smoothstep(0.35, 0.6, UV.y));
	vec3 c = mix(fake, texture(view, uv).rgb, live);
	vec2 e = abs(UV - 0.5) * 2.0;
	float vig = 1.0 - 0.25 * pow(max(e.x, e.y), 4.0);
	ALBEDO = c * dim * vig;
}
"""

var family: String = "jp"
var mats: Dictionary = {}                 # key -> Material
var _fill_mats: Array[Material] = []
var tufted_color: Color = TUFT_RED


func _init(family_: String = "jp", tufted: bool = false) -> void:
	family = family_ if FAMILY_COLORS.has(family_) else "jp"
	var fc: Dictionary = FAMILY_COLORS[family]
	mats["dash_top"] = _std(fc["top"], 0.9)
	mats["dash"] = _std(fc["body"], 0.75)
	mats["liner"] = _std(fc["liner"], 0.95)
	mats["door"] = _std(fc["door"], 0.7)
	mats["seat"] = _std(fc["seat"], 0.85)
	mats["floor"] = _std(Color("#1b1c1e"), 0.95)
	mats["rubber"] = _std(Color("#141416"), 0.55)
	mats["metal"] = _std(Color("#3b3d42"), 0.45, 0.6)
	mats["chrome"] = _std(Color("#d8dce2"), 0.12, 1.0)
	mats["gold"] = _std(GOLD, 0.25, 1.0)
	mats["glove"] = _std(Color("#cfcabd"), 0.95)
	mats["sleeve"] = _std(Color("#1d2433"), 0.85)
	mats["skin"] = _std(Color("#c48f6a"), 0.6)
	mats["curtain"] = _std(CURTAIN_RED, 0.8)
	(mats["curtain"] as StandardMaterial3D).rim_enabled = true
	(mats["curtain"] as StandardMaterial3D).rim = 0.6
	var cr := StandardMaterial3D.new()                     # cut crystal: clear, very shiny, a warm glint at night
	cr.albedo_color = Color(1.0, 0.95, 0.85, 0.55)
	cr.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cr.metallic = 0.2
	cr.roughness = 0.05
	cr.rim_enabled = true
	cr.rim = 1.0
	cr.emission_enabled = true
	cr.emission = Color("#ffd9a0")
	cr.emission_energy_multiplier = 0.4
	cr.cull_mode = BaseMaterial3D.CULL_DISABLED
	cr.disable_receive_shadows = true
	mats["crystal"] = cr
	mats["bulb"] = _glow_mat(Color("#fff1c9"), 1.2)
	mats["neon"] = _glow_mat(NEON_PINK, 2.0)
	mats["led_blue"] = _glow_mat(Color("#57b7ff"), 1.4)
	mats["led_amber"] = _glow_mat(AMBER, 1.4)
	var tm := ShaderMaterial.new()
	tm.shader = _shader("tuft", TUFT_SHADER)
	tm.set_shader_parameter("base_col", tufted_color)
	mats["tufted"] = tm
	_fill_mats.append(tm)
	var cm := ShaderMaterial.new()
	cm.shader = _shader("cluster", CLUSTER_SHADER)
	cm.set_shader_parameter("glow_k", 0.3 if family == "us" else 1.4)
	mats["cluster"] = cm
	var gm := ShaderMaterial.new()
	gm.shader = _shader("glass", GLASS_SHADER)
	gm.render_priority = -1
	mats["glass"] = gm
	for side in ["mirror_l", "mirror_r"]:
		var mm := ShaderMaterial.new()
		mm.shader = _shader("mirror", MIRROR_SHADER)
		mats[side] = mm


var _shaders: Dictionary = {}              # per instance (a static cache of Resources leaks at exit)


func _shader(key: String, code: String) -> Shader:
	if not _shaders.has(key):
		var s := Shader.new()
		s.code = code
		_shaders[key] = s
	return _shaders[key]


func _std(c: Color, rough: float, metal: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.disable_receive_shadows = true
	m.emission_enabled = true                 # always on (only the energy changes: no shader recompile mid-race)
	m.emission = c
	m.emission_energy_multiplier = 0.0
	_fill_mats.append(m)
	return m


func _glow_mat(c: Color, energy: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = energy
	m.roughness = 0.3
	m.disable_receive_shadows = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func mat(key: String) -> Material:
	return mats.get(key, mats["dash"])


## Night / tunnel fill (0 day .. ~0.12 night): the surfaces glow a little with their own colour (dash backlight,
## city lights through the glass) so the cab is never pitch black. `lights` = night or tunnel (dials lit).
func set_fill(fill: float, lights: bool) -> void:
	for m in _fill_mats:
		if m is StandardMaterial3D:
			(m as StandardMaterial3D).emission_energy_multiplier = fill
		elif m is ShaderMaterial:
			(m as ShaderMaterial).set_shader_parameter("fill", fill)
	(mats["cluster"] as ShaderMaterial).set_shader_parameter("backlight", 1.0 if lights else 0.0)
	for k in ["neon", "crystal", "bulb", "led_blue", "led_amber"]:
		var g: StandardMaterial3D = mats[k]
		g.emission_energy_multiplier = (1.0 if lights else 0.35) * (2.0 if k == "neon" else 1.3)


func set_tufted_color(c: Color) -> void:
	tufted_color = c
	(mats["tufted"] as ShaderMaterial).set_shader_parameter("base_col", c)
