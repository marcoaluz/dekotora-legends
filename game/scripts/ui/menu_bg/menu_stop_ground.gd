class_name MenuStopGround
extends RefCounted
## T-300: wet asphalt of the truck-stop yard (one spatial shader): puddles from noise (dark, glossy), rain ripples in
## the puddles and the neon reflected in the water. On Ultra (PC) the real reflections come from SSR and the shader
## only adds a faint glint; below Ultra (phone) the reflections are FAKE: each registered light (neon sign, lamp,
## headlight) is mirrored under the ground and drawn as a vertical streak where the camera would see it reflected.
## No render-to-texture, no extra pass: cheap on the phone.

const MAX_LIGHTS: int = 12
const SHADER := """
shader_type spatial;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_enable;
uniform float rain = 1.0;
uniform float puddles = 0.55;
uniform float fake = 1.0;               // strength of the fake reflections (1 below Ultra, ~0.25 on Ultra)
uniform vec4 lpos[12];                  // xyz = light, w = streak width factor
uniform vec4 lcol[12];                  // rgb = colour, a = strength
uniform int lcount = 0;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p) { float s = 0.0; float a = 0.5; for (int i = 0; i < 4; i++) { s += a * vn(p); p *= 2.07; a *= 0.5; } return s; }
void fragment() {
	vec3 base = texture(tex, wp.xz * 0.12).rgb * 0.34;
	float n = fbm(wp.xz * 0.16) + vn(wp.xz * 1.3) * 0.06;
	float thr = 0.62 - puddles * 0.22;
	float pud = smoothstep(thr, thr + 0.035, n);
	// ripples: one drop per cell, rings growing and fading
	vec2 cp = wp.xz * 2.4;
	vec2 id = floor(cp);
	vec2 f = fract(cp) - 0.5 - (vec2(h(id + 1.7), h(id + 4.3)) - 0.5) * 0.5;
	float t = fract(TIME * 0.85 + h(id));
	float r = length(f);
	float ring = exp(-pow((r - t * 0.42) * 38.0, 2.0)) * (1.0 - t) * rain * pud;
	vec2 dir = r > 0.001 ? f / r : vec2(0.0);
	NORMAL_MAP = vec3(0.5 + dir.x * ring * 0.6, 0.5 + dir.y * ring * 0.6, 1.0);
	ALBEDO = mix(base, base * 0.42, pud);
	ROUGHNESS = mix(0.42, 0.05, pud);
	SPECULAR = 0.65;
	// fake reflections: mirror each light under the plane and compare view angles (streaks stretched vertically)
	vec3 v1 = (VIEW_MATRIX * vec4(normalize(wp - CAMERA_POSITION_WORLD), 0.0)).xyz;
	vec3 acc = vec3(0.0);
	for (int i = 0; i < lcount; i++) {
		vec3 lm = vec3(lpos[i].x, -lpos[i].y, lpos[i].z);
		vec3 v2 = (VIEW_MATRIX * vec4(normalize(lm - CAMERA_POSITION_WORLD), 0.0)).xyz;
		float ax = v1.x / -v1.z - v2.x / -v2.z;
		float ay = v1.y / -v1.z - v2.y / -v2.z;
		float w = lpos[i].w;
		acc += lcol[i].rgb * lcol[i].a * exp(-ax * ax / (0.00035 * w) - ay * ay / (0.03 * w));
	}
	float wobble = 0.85 + 0.15 * sin(wp.x * 7.0 + TIME * 2.0) * sin(wp.z * 5.0 - TIME * 1.3);
	EMISSION = acc * fake * mix(0.18, 1.0, pud) * wobble;
}
"""

var material: ShaderMaterial
var _pos: PackedVector4Array = PackedVector4Array()
var _col: PackedVector4Array = PackedVector4Array()


## The ground plane (size m) with the shader; `ultra` = real SSR reflections are on, so the fake ones are faint.
func build(parent: Node3D, size: float, ultra: bool, rain: bool) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = "WetGround"
	var pm := PlaneMesh.new()
	pm.size = Vector2(size, size)
	mi.mesh = pm
	material = ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = SHADER
	material.shader = sh
	material.set_shader_parameter("tex", load("res://assets/textures/asphalt_albedo.png"))
	material.set_shader_parameter("rain", 1.0 if rain else 0.0)
	material.set_shader_parameter("fake", 0.25 if ultra else 1.0)
	mi.material_override = material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


## Registers a light to be reflected in the puddles; returns its index (set_light changes it later, e.g. headlights).
func add_light(pos: Vector3, col: Color, strength: float, width: float = 1.0) -> int:
	if _pos.size() >= MAX_LIGHTS:
		return -1
	_pos.append(Vector4(pos.x, pos.y, pos.z, width))
	_col.append(Vector4(col.r, col.g, col.b, strength))
	_push()
	return _pos.size() - 1


func set_light(i: int, strength: float) -> void:
	if i < 0 or i >= _col.size():
		return
	var c: Vector4 = _col[i]
	c.w = strength
	_col[i] = c
	_push()


func light_count() -> int:
	return _pos.size()


func _push() -> void:
	if material == null:
		return
	var p: PackedVector4Array = _pos.duplicate()
	var c: PackedVector4Array = _col.duplicate()
	p.resize(MAX_LIGHTS)
	c.resize(MAX_LIGHTS)
	material.set_shader_parameter("lpos", p)
	material.set_shader_parameter("lcol", c)
	material.set_shader_parameter("lcount", _pos.size())
