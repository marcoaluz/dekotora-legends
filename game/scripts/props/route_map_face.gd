class_name RouteMapFace
extends RefCounted
## T-392: the Meshy `route_map` is a pinned paper map of an invented island (unreadable). We keep only its frame (the
## paper edge and the 4 corner pins) and cover the face with OUR map: the Japan relief of the Campaign screen with the
## campaign roads in red felt-tip, the cities as pins (gold = boss road end). The relief bumps of the invented island
## are pressed flat in the vertex shader, so nothing of it pokes through. One material, no extra mesh.

const JAPAN_TEX := RoadMap.JAPAN_TEX
## Printed area of the face in the prop's space (front to -Z): x and y half sizes, and the flat plane z. The whole
## sheet is pressed flat except the 4 corner pins (|x| > PIN_ZONE.x and |y| > PIN_ZONE.y).
const FACE_HALF := Vector2(0.415, 0.392)
const PIN_ZONE := Vector2(0.385, 0.36)
const FACE_Z: float = -0.006
## Part of the Japan texture shown (u from .. to); the full height is shown (the face is ~square, Japan is wide).
const U_RANGE := Vector2(0.20, 0.955)

const SHADER := """
shader_type spatial;
render_mode cull_back;
uniform sampler2D paper_tex : source_color, filter_linear_mipmap;
uniform sampler2D japan : source_color, filter_linear_mipmap;
uniform vec2 face_half = vec2(0.415, 0.392);
uniform vec2 pin_zone = vec2(0.385, 0.36);
uniform float face_z = -0.006;
uniform vec2 u_range = vec2(0.2, 0.955);
uniform vec4 segs[16];
uniform int n_segs = 0;
uniform vec3 pins[24];
uniform int n_pins = 0;
varying vec2 face_uv;
varying float inside;
float seg(vec2 p, vec2 a, vec2 b) { vec2 pa = p - a, ba = b - a; float t = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0); return length(pa - ba * t); }
void vertex() {
	vec2 q = VERTEX.xy / face_half;
	inside = step(abs(q.x), 1.0) * step(abs(q.y), 1.0);
	// front of the sheet (z < face_z): pressed flat onto one plane (no relief of the invented island pokes through);
	// only the 4 corner pins keep their shape. The torn outline of the sheet stays: it is the "frame".
	bool pin = abs(VERTEX.x) > pin_zone.x && abs(VERTEX.y) > pin_zone.y;
	if (!pin && VERTEX.z < face_z) { VERTEX.z = face_z; NORMAL = vec3(0.0, 0.0, -1.0); }
	// seen from the front (-Z), +X is on the viewer's LEFT: u grows to the viewer's right
	face_uv = vec2((1.0 - q.x) * 0.5, (1.0 - q.y) * 0.5);
}
void fragment() {
	vec3 col = texture(paper_tex, UV).rgb;
	col = mix(col, vec3(0.80, 0.74, 0.60) * dot(col, vec3(0.3, 0.5, 0.2)) * 1.6, 0.6);   // old island in the margin: aged paper
	float k = step(0.0, face_uv.x) * step(face_uv.x, 1.0) * step(0.0, face_uv.y) * step(face_uv.y, 1.0) * step(0.5, inside);
	if (k > 0.5) {
		vec2 m = vec2(mix(u_range.x, u_range.y, face_uv.x), face_uv.y);
		vec3 map = texture(japan, m).rgb * vec3(1.02, 1.0, 0.94);
		float red = 1.0;
		for (int i = 0; i < n_segs; i++) {
			red = min(red, smoothstep(0.0012, 0.0026, seg(m, segs[i].xy, segs[i].zw)));
		}
		map = mix(vec3(0.75, 0.05, 0.08), map, red);
		for (int i = 0; i < n_pins; i++) {
			float d = length((m - pins[i].xy) * vec2(1.416, 1.0));
			vec3 pc = pins[i].z > 0.5 ? vec3(0.95, 0.75, 0.1) : vec3(0.85, 0.08, 0.1);
			map = mix(map, pc, 1.0 - smoothstep(0.0055, 0.0075, d));
		}
		float edge = min(min(face_uv.x, 1.0 - face_uv.x), min(face_uv.y, 1.0 - face_uv.y));
		map = mix(vec3(0.9, 0.87, 0.78), map, smoothstep(0.004, 0.012, edge));   // white margin of the print
		col = map;
	}
	ALBEDO = col;
	ROUGHNESS = 0.82;
	SPECULAR = 0.3;
}
"""

## Texture coordinates (0..1) of a longitude/latitude on the Japan relief.
static func japan_uv(ll: Vector2) -> Vector2:
	var r: Rect2 = RoadMap.JAPAN_RECT
	return Vector2((ll.x - r.position.x) / r.size.x, 1.0 - (ll.y - r.position.y) / r.size.y)


## Material for the route_map mesh, keeping its own albedo (`src`) for the paper edge and pins.
static func material(src: Material) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = SHADER
	var sm := ShaderMaterial.new()
	sm.shader = sh
	var paper: Texture2D = (src as BaseMaterial3D).albedo_texture if src is BaseMaterial3D else null
	sm.set_shader_parameter("paper_tex", paper)
	sm.set_shader_parameter("japan", load(JAPAN_TEX))
	sm.set_shader_parameter("face_half", FACE_HALF)
	sm.set_shader_parameter("pin_zone", PIN_ZONE)
	sm.set_shader_parameter("face_z", FACE_Z)
	sm.set_shader_parameter("u_range", U_RANGE)
	var segs := PackedVector4Array()
	var pins := PackedVector3Array()
	for rid in RoadMap.ROADS:
		var cities: Array = RoadMap.ROADS[rid]
		for i in cities.size() - 1:
			var a: Vector2 = japan_uv(RoadMap.CITY[cities[i]])
			var b: Vector2 = japan_uv(RoadMap.CITY[cities[i + 1]])
			segs.append(Vector4(a.x, a.y, b.x, b.y))
	for c in RoadMap.CITY:
		var uv: Vector2 = japan_uv(RoadMap.CITY[c])
		pins.append(Vector3(uv.x, uv.y, 1.0 if ["Osaka", "Nagoya", "Sendai", "Tóquio"].has(String(c)) else 0.0))
	sm.set_shader_parameter("segs", segs)
	sm.set_shader_parameter("n_segs", mini(segs.size(), 16))
	sm.set_shader_parameter("pins", pins)
	sm.set_shader_parameter("n_pins", mini(pins.size(), 24))
	return sm
