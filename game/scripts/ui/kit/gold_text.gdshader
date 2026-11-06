shader_type canvas_item;
uniform int metal = 0;
uniform float face_top = 0.0;
uniform float face_h = 40.0;
uniform float width = 300.0;
uniform float period = 4.0;
uniform float offset = 0.0;
uniform float still = -1.0;
uniform float shine_on = 1.0;
varying vec2 lp;
void vertex() { lp = VERTEX; }
vec3 band(float t, vec3 a, vec3 b, vec3 d, vec3 e) {
	if (t < 0.48) return mix(a, b, t / 0.48);
	if (t < 0.6) return mix(b, d, (t - 0.48) / 0.12);
	return mix(d, e, (t - 0.6) / 0.4);
}
vec3 metal_at(float t) {
	if (metal == 1) return band(t, vec3(0.97, 0.99, 1.0), vec3(0.55, 0.7, 0.95), vec3(0.12, 0.1, 0.2), vec3(0.9, 0.66, 0.5));
	if (metal == 2) return band(t, vec3(0.9, 0.92, 0.96), vec3(0.58, 0.62, 0.7), vec3(0.25, 0.27, 0.32), vec3(0.62, 0.66, 0.74));
	if (metal == 3) return band(t, vec3(1.0, 0.62, 0.58), vec3(0.88, 0.16, 0.2), vec3(0.42, 0.04, 0.08), vec3(0.78, 0.2, 0.22));
	return band(t, vec3(1.0, 0.96, 0.72), vec3(0.96, 0.78, 0.3), vec3(0.5, 0.3, 0.06), vec3(1.0, 0.86, 0.48));
}
void fragment() {
	vec4 c = COLOR;
	if (c.r > 0.9 && c.g < 0.1 && c.b > 0.9) {
		float t = clamp((lp.y - face_top) / max(face_h, 1.0), 0.0, 1.0);
		vec3 col = metal_at(t);
		float s = still >= 0.0 ? still : fract((TIME + offset) / period);
		float pos = mix(-0.25, 1.25, clamp(s * 1.8, 0.0, 1.0));
		float d = lp.x / max(width, 1.0) - pos + (t - 0.5) * 0.14;
		col += vec3(1.0, 0.97, 0.88) * (exp(-d * d / 0.0015) + 0.3 * exp(-d * d / 0.015)) * 0.8 * shine_on;
		COLOR = vec4(col, c.a);
	}
}
