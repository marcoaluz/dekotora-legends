class_name MenuStopTerrace
extends RefCounted
## T-323: the small things of the drive-in terrace (Campaign spot) that are made in the game, not in the .glb: the
## paper road map of Kantō on the table (the relief of the Campaign map with the real campaign roads drawn in red
## marker, the boss road in blue, folds and a coffee ring), the concrete tile floor under the awning (so the table no
## longer floats over the black wet asphalt), the pendant lamp and the thin smoke of the cigarette on the ashtray.
## All positions are local to the shop-front node (MenuStopT323.store_front).

const MAP_TEX := "res://assets/ui/map/kanto_relief.png"
const MAP_SIZE := Vector2(1.18, 0.84)
const MAP_ROUTES: Array[String] = ["kanto_1_coast", "kanto_2_viaduct", "kanto_3_mountain"]
## Terrace floor under the awning (local x 0.08..3.4, z = table z +- 3): concrete tiles of 45 cm.
const DECK_SIZE := Vector3(3.32, 0.06, 6.0)
const DECK_X: float = 1.74

const MAP_SHADER := """
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D relief : source_color, filter_linear_mipmap;
uniform vec4 segs[16];
uniform int n_segs = 0;
uniform vec3 pins[8];
uniform int n_pins = 0;
float seg(vec2 p, vec2 a, vec2 b) { vec2 pa = p - a, ba = b - a; float t = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0); return length(pa - ba * t); }
void vertex() {
	// folded paper: tent folds in 4 x 2 panels, the centre a little higher
	float fu = abs(fract(UV.x * 2.0) - 0.5) * 2.0;
	float fv = abs(fract(UV.y * 1.0) - 0.5) * 2.0;
	VERTEX.y += 0.006 * (1.0 - fu) * (1.0 - 0.4 * fv) + 0.003 * sin(UV.x * 12.566) * (1.0 - fv);
}
void fragment() {
	vec2 uv = UV;
	vec3 paper = vec3(0.92, 0.88, 0.78);
	float edge = min(min(uv.x, 1.0 - uv.x), min(uv.y, 1.0 - uv.y));
	vec2 m = (uv - 0.04) / 0.92;
	vec3 col = texture(relief, clamp(m, 0.0, 1.0)).rgb;
	col = mix(col, paper, 0.18) * vec3(1.02, 1.0, 0.94);
	col = mix(paper, col, step(0.04, edge) * step(m.x, 1.0) * step(0.0, m.x));
	col = mix(col, vec3(0.25, 0.2, 0.15), (1.0 - smoothstep(0.0, 0.002, abs(edge - 0.04))) * 0.6);
	// creases: 3 across, 1 along; panels tilt to the light alternately
	float cu = fract(uv.x * 4.0);
	float cv = fract(uv.y * 2.0);
	float panel = mod(floor(uv.x * 4.0) + floor(uv.y * 2.0), 2.0);
	col *= 0.965 + 0.05 * panel;
	col *= 1.0 - 0.22 * (exp(-pow(min(cu, 1.0 - cu) * 90.0, 2.0)) + exp(-pow(min(cv, 1.0 - cv) * 60.0, 2.0)));
	// roads in red felt-tip (the boss road in blue) and the pins
	float red = 1.0;
	float blue = 1.0;
	for (int i = 0; i < n_segs; i++) {
		float d = seg(m, segs[i].xy, segs[i].zw);
		float ink = 1.0 - smoothstep(0.0035, 0.0065, d);
		if (i >= n_segs - 4) { blue = min(blue, 1.0 - ink * 0.85); } else { red = min(red, 1.0 - ink * 0.85); }
	}
	col = mix(vec3(0.70, 0.05, 0.08), col, red);
	col = mix(vec3(0.08, 0.16, 0.55), col, blue);
	for (int i = 0; i < n_pins; i++) {
		float d = length((m - pins[i].xy) * vec2(1.0, 0.71));
		vec3 pc = pins[i].z > 0.5 ? vec3(0.95, 0.75, 0.1) : vec3(0.85, 0.08, 0.1);
		col = mix(col, pc, 1.0 - smoothstep(0.009, 0.012, d));
		col = mix(col, vec3(1.0), (1.0 - smoothstep(0.002, 0.004, length(m - pins[i].xy + vec2(0.003, 0.004)))) * 0.8);
	}
	// coffee ring in a corner
	float ring = abs(length((uv - vec2(0.86, 0.80)) * vec2(1.42, 1.0)) - 0.055);
	col *= 1.0 - 0.18 * (1.0 - smoothstep(0.0, 0.006, ring));
	ALBEDO = col;
	ROUGHNESS = 0.88;
	SPECULAR = 0.25;
}
"""

## Concrete tiles in world space (no UVs needed on the box): grout lines, a slightly different grey per tile, soft
## stains, a few tiles still wet (shinier) and the outer edge darker where the rain reaches under the awning.
const DECK_SHADER := """
shader_type spatial;
uniform vec3 tint = vec3(0.27, 0.255, 0.235);
uniform float tile = 0.45;
uniform float wet_x = 3.0;
varying vec3 wp;
varying vec3 lp;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	lp = VERTEX;
}
void fragment() {
	vec2 p = wp.xz / tile;
	vec2 id = floor(p);
	vec2 f = fract(p);
	float g = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y));
	float grout = 1.0 - smoothstep(0.006, 0.02, g);
	float v = h(id);
	vec3 col = tint * (0.84 + 0.22 * v);
	col *= 0.78 + 0.3 * vn(wp.xz * 2.3) * vn(wp.xz * 7.9 + 4.0) + 0.1 * vn(wp.xz * 19.0);
	float wet = smoothstep(wet_x - 0.6, wet_x + 0.2, lp.x + 1.66) + step(0.86, v) * 0.6;
	col *= 1.0 - 0.4 * clamp(wet, 0.0, 1.0);
	col = mix(col, vec3(0.1, 0.095, 0.09), grout * 0.6);
	ALBEDO = col;
	ROUGHNESS = mix(mix(0.72, 0.22, clamp(wet, 0.0, 1.0)), 0.95, grout);
	SPECULAR = 0.5;
}
"""


## The paper road map, lying on the table top `table` (local position of the top centre).
static func road_map(table: Vector3) -> MeshInstance3D:
	var map := MeshInstance3D.new()
	map.name = "RoadMapPaper"
	var pm := PlaneMesh.new()
	pm.size = MAP_SIZE
	pm.subdivide_width = 15
	pm.subdivide_depth = 7
	map.mesh = pm
	var sm := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = MAP_SHADER
	sm.shader = sh
	sm.set_shader_parameter("relief", load(MAP_TEX))
	var segs := PackedVector4Array()
	var pins := PackedVector3Array()
	for rid in MAP_ROUTES:
		var cities: Array = RoadMap.ROADS[rid]
		for i in cities.size() - 1:
			var a: Vector2 = map_uv(RoadMap.CITY[cities[i]])
			var b: Vector2 = map_uv(RoadMap.CITY[cities[i + 1]])
			segs.append(Vector4(a.x, a.y, b.x, b.y))
		pins.append(_pin(RoadMap.CITY[cities[0]], 0.0))
		pins.append(_pin(RoadMap.CITY[cities[cities.size() - 1]], 1.0 if rid == "kanto_3_mountain" else 0.0))
	sm.set_shader_parameter("segs", segs)
	sm.set_shader_parameter("n_segs", segs.size())
	sm.set_shader_parameter("pins", pins)
	sm.set_shader_parameter("n_pins", pins.size())
	map.material_override = sm
	map.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	map.position = table + Vector3(-0.04, 0.003, 0.02)
	map.rotation_degrees.y = 96.0                              # north away from the Campaign camera, east to its right
	return map


## Concrete tile floor of the terrace, centred on the table along z. On the phone renderer (Media/Baixa) the omni
## lights fall off faster, so the tiles are a little lighter there.
static func deck(table: Vector3, q: int = 2) -> MeshInstance3D:
	var d := MeshInstance3D.new()
	d.name = "TerraceDeck"
	var bm := BoxMesh.new()
	bm.size = DECK_SIZE
	d.mesh = bm
	var sm := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = DECK_SHADER
	sm.shader = sh
	if q <= 1:
		sm.set_shader_parameter("tint", Vector3(0.36, 0.34, 0.31))
	d.material_override = sm
	d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	d.position = Vector3(DECK_X, DECK_SIZE.y * 0.5, table.z)
	return d


## Pendant lamp hanging from the awning over the table (enamel shade, white inside, warm bulb and its light). The scene
## swings it a little in the wind.
static func pendant(table: Vector3) -> Node3D:
	var pend := Node3D.new()
	pend.name = "PendantLamp"
	pend.position = table + Vector3(0.0, 2.95 - table.y, 0.0)
	var cord := MenuBackdrop.box(pend, Vector3(0.012, 0.75, 0.012), Vector3(0, -0.375, 0), Color(0.05, 0.05, 0.05))
	cord.name = "Cord"
	var outer := StandardMaterial3D.new()
	outer.albedo_color = Color("#2a6a50")
	outer.metallic = 0.3
	outer.roughness = 0.35
	var inner := StandardMaterial3D.new()                      # the lit white enamel inside the shade
	inner.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	inner.albedo_color = Color(0.95, 0.88, 0.72)
	inner.cull_mode = BaseMaterial3D.CULL_FRONT
	for k in 2:
		var shade := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.035
		cm.bottom_radius = 0.2 - 0.004 * k
		cm.height = 0.16
		cm.radial_segments = 20
		cm.rings = 1
		cm.cap_bottom = false
		shade.mesh = cm
		shade.material_override = outer if k == 0 else inner
		shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		shade.position = Vector3(0, -0.82, 0)
		pend.add_child(shade)
	var bulb := MeshInstance3D.new()
	var bm := SphereMesh.new()
	bm.radius = 0.05
	bm.height = 0.09
	bulb.mesh = bm
	var bmat := StandardMaterial3D.new()
	bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bmat.albedo_color = Color(1.25, 1.05, 0.75)
	bulb.material_override = bmat
	bulb.position = Vector3(0, -0.9, 0)
	pend.add_child(bulb)
	MenuBackdrop.omni(pend, Vector3(0, -0.98, 0), MenuStopBuild.WARM, 0.9, 4.0)
	return pend


## Map coordinates (0..1 inside the printed area) of a longitude/latitude of the Kantō relief texture.
static func map_uv(ll: Vector2) -> Vector2:
	var r: Rect2 = RoadMap.KANTO_RECT
	return Vector2((ll.x - r.position.x) / r.size.x, 1.0 - (ll.y - r.position.y) / r.size.y)


static func _pin(ll: Vector2, gold: float) -> Vector3:
	var uv: Vector2 = map_uv(ll)
	return Vector3(uv.x, uv.y, gold)


## Thin smoke of the cigarette left on the ashtray (soft puffs that rise, widen and fade; few on the phone).
static func cigarette_smoke(q: int) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = "AshtraySmoke"
	p.amount = 14 if q <= 1 else 22
	p.lifetime = 3.6
	p.preprocess = 3.6
	p.local_coords = false
	p.direction = Vector3(0, 1, 0)
	p.spread = 6.0
	p.initial_velocity_min = 0.06
	p.initial_velocity_max = 0.1
	p.gravity = Vector3(0.012, 0.035, 0.0)
	p.damping_min = 0.02
	p.damping_max = 0.05
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.0
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 0.25))
	curve.add_point(Vector2(1.0, 1.0))
	p.scale_amount_curve = curve
	var grad := Gradient.new()
	grad.set_color(0, Color(0.85, 0.86, 0.9, 0.0))
	grad.set_color(1, Color(0.8, 0.82, 0.86, 0.0))
	grad.add_point(0.12, Color(0.85, 0.86, 0.9, 0.32))
	grad.add_point(0.6, Color(0.8, 0.82, 0.86, 0.14))
	p.color_ramp = grad
	var quad := QuadMesh.new()
	quad.size = Vector2(0.07, 0.07)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.billboard_keep_scale = true
	var gt := GradientTexture2D.new()
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	var g2 := Gradient.new()
	g2.set_color(0, Color(1, 1, 1, 1))
	g2.set_color(1, Color(1, 1, 1, 0))
	gt.gradient = g2
	gt.width = 32
	gt.height = 32
	mat.albedo_texture = gt
	quad.material = mat
	p.mesh = quad
	return p
