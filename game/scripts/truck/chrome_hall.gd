class_name ChromeHall
extends RefCounted
## T-522: chrome inside the garage hall (GarageStage). Two fixes for the box roof that "looked glued":
## 1. z-fight: the chrome slab and the steel roof panel of the box have their tops at the same height (see vertex()).
## 2. The matcap (ChromeMatcap) reads a painted sphere by the normal SEEN FROM THE CAMERA, so a big flat chrome face showed
## one fixed patch of the painted "softbox ceiling" that followed the camera instead of the hall, plus a hot pin-point
## highlight of the invisible studio spot light. Here the chrome faces turned UP reflect the real hall
## instead: the reflected ray (world space) hits the ceiling plane of the LED panels, the trusses and the walls of
## garage_hall.glb (blender/scripts/build_garage_env.py), so the reflection slides across the roof when the camera turns,
## like a real mirror. The other faces keep the matcap exactly as before. Only arithmetic: no probe, no extra texture,
## no extra draw call (same cost on the phone).

const SHADER := """
shader_type spatial;
uniform sampler2D matcap : source_color, filter_linear, repeat_disable;
uniform vec3 tint : source_color = vec3(1.0);
uniform float strength = 1.0;
uniform float hall_strength = 1.0;
uniform float seat = 0.001;
uniform vec3 panel_color : source_color = vec3(0.93, 0.95, 1.0);
uniform float panel_energy = 1.6;
uniform float panel_y = 11.5;
uniform vec2 panel_center = vec2(0.0, -6.0);
uniform float panel_step = 9.0;
uniform vec2 panel_half = vec2(2.5, 0.25);
uniform float truss_y = 12.5;
uniform float truss_z0 = 2.5;
uniform float halo_energy = 0.32;
uniform float halo_size = 1.6;
uniform vec3 ceil_color : source_color = vec3(0.2, 0.205, 0.225);       // ceiling lit by the panels (sRGB)
uniform vec3 truss_color : source_color = vec3(0.06, 0.08, 0.14);
uniform vec3 wall_low : source_color = vec3(0.32, 0.33, 0.36);
uniform vec3 wall_high : source_color = vec3(0.12, 0.125, 0.14);
uniform vec3 window_color : source_color = vec3(0.10, 0.16, 0.36);
uniform float hall_half = 36.0;
uniform vec2 hall_mid = vec2(0.0, -6.0);
uniform float ceil_y = 13.9;

// The hall seen along the ray P + R t (world space, R.y > 0).
vec3 hall_color(vec3 P, vec3 R) {
	vec2 lo = hall_mid - vec2(hall_half);
	vec2 hi = hall_mid + vec2(hall_half);
	vec2 side = step(0.0, R.xz);                            // 1 = ray goes to +x / +z
	vec2 rs = mix(vec2(-1.0), vec2(1.0), side) * max(abs(R.xz), vec2(1e-4));
	vec2 tx = (mix(lo, hi, side) - P.xz) / rs;
	float t_wall = min(tx.x, tx.y);                         // distance to the first wall along the ray
	float t_ceil = (ceil_y - P.y) / max(R.y, 1e-4);
	vec3 c;
	if (t_ceil < t_wall) {
		c = ceil_color;
	} else {                                                // wall: lighter at the bottom, windows band on the long walls
		float y = P.y + R.y * t_wall;
		c = mix(wall_low, wall_high, smoothstep(1.5, 12.0, y));
		float win = step(9.1, y) * step(y, 10.9) * step(tx.x, tx.y);
		c = mix(c, window_color, win * 0.8);
		c = mix(c, ceil_color, smoothstep(11.0, ceil_y, y));    // no hard seam where the wall meets the ceiling
	}
	float t_truss = (truss_y - P.y) / max(R.y, 1e-4);
	if (t_truss < t_wall) {                                 // blue trusses across the hall (every 9 m along z)
		vec2 h = P.xz + R.xz * t_truss;
		float dz = abs(mod(h.y - truss_z0 + 4.5, panel_step) - 4.5);
		float aa = fwidth(h.y) + 0.02;
		c = mix(c, truss_color, 1.0 - smoothstep(0.18 - aa, 0.18 + aa, dz));
	}
	float t_panel = (panel_y - P.y) / max(R.y, 1e-4);
	if (t_panel < t_wall) {                                 // the 5 x 5 hanging LED panels (5 m x 0.5 m)
		vec2 h = P.xz + R.xz * t_panel;
		vec2 rel = h - panel_center;
		vec2 cell = clamp(round(rel / panel_step), vec2(-2.0), vec2(2.0));
		vec2 d = abs(rel - cell * panel_step);
		vec2 aa = fwidth(h) + vec2(0.03);
		float p = (1.0 - smoothstep(panel_half.x - aa.x, panel_half.x + aa.x, d.x))
				* (1.0 - smoothstep(panel_half.y - aa.y, panel_half.y + aa.y, d.y));
		float halo = exp(-length(max(d - panel_half, vec2(0.0))) / halo_size);   // soft light around the panel
		c += panel_color * halo_energy * halo;              // (polished chrome, not a perfect mirror)
		c = mix(c, panel_color * panel_energy, p);
	}
	return c;
}

// The box roof (blender/scripts/truck3d/body.py `_box`) is a chrome slab (trim_top) with a steel panel (roof_panel) whose
// top is EXACTLY at the same height: the two faces z-fought, and the chrome won in a pattern of triangles that changed
// with the camera (the "glued" white patch). In the hall the chrome faces turned up sit 1 mm lower, so flush parts on top
// of chrome (the steel roof panel) always win, as the model was drawn. T-526: was 6 mm, which sank the chrome strips that
// the part scripts lift 2 mm over a surface (`off=0.002`); 1 mm keeps them (tools_dev/chrome_seat_audit_t526.gd).
void vertex() {
	VERTEX -= NORMAL * seat * step(0.9, NORMAL.y);
}

void fragment() {
	vec3 n = normalize(NORMAL);                            // camera space (matcap, as before)
	vec2 uv = vec2(n.x, -n.y) * 0.49 + 0.5;
	vec3 m = texture(matcap, uv).rgb * tint;
	vec3 nw = normalize((INV_VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float up = smoothstep(0.62, 0.9, nw.y);                 // faces turned up: real hall reflection
	vec3 emit = m * strength;
	if (up > 0.0) {
		vec3 P = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
		vec3 V = normalize(P - INV_VIEW_MATRIX[3].xyz);
		vec3 R = reflect(V, nw);
		R.y = max(R.y, 0.0005);
		emit = mix(emit, hall_color(P, normalize(R)) * tint * hall_strength, up);
	}
	ALBEDO = vec3(0.9) * tint * mix(1.0, 0.35, up);         // weaker direct highlight of the lamps on the roof...
	METALLIC = 1.0;
	ROUGHNESS = mix(0.12, 0.42, up);                         // ...and spread out (no hot pin-point "lamp")
	EMISSION = emit;
}
"""
## Strength of the hall reflection per chrome mode (the garage uses "studio"; the daylight preview uses "day").
const STRENGTH: Dictionary = {"studio": 1.3, "day": 2.0, "night": 1.3}

static var _shader: Shader


static func shader() -> Shader:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = SHADER
	return _shader


## Hall chrome material (same parameters as the matcap one, plus the hall reflection on the faces turned up).
static func material(mode: String, target: String, matcap: Texture2D, tint: Color, strength: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader()
	m.resource_name = target
	m.set_shader_parameter("matcap", matcap)
	m.set_shader_parameter("tint", tint)
	m.set_shader_parameter("strength", strength)
	m.set_shader_parameter("hall_strength", float(STRENGTH.get(mode, 1.0)))
	return m
