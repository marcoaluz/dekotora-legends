// T-380: rain drops on the camera lens (chase camera) or on the windshield (cab camera, with the wiper).
// Procedural: a grid of cells, each with one drop that grows, slides down (the big ones), joins the trail and fades.
// Full version: the drop refracts the screen behind it (hint_screen_texture); cheap version (phone): no screen read,
// only a soft dark body and a light rim. Drops are cleared where the wiper blade already passed (sweep 0..1) and grow back
// (regrow 0..1). Presentation only.
shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float intensity : hint_range(0.0, 1.0) = 0.6;
uniform float density : hint_range(0.0, 1.5) = 1.0;
uniform bool cheap = false;
uniform bool windshield = false;
uniform float sweep = -1.0;          // -1 = no wiper moving; 0..1 = blade position in the current stroke
uniform int wipe_phase = 0;          // 1 = going (clears what is below the blade), 2 = coming back
uniform float regrow : hint_range(0.0, 1.0) = 1.0;
uniform float slide_speed = 0.06;
uniform float flash = 0.0;

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

// One layer of drops. Returns (offset.xy, mask, rim).
vec4 layer(vec2 uv, float aspect, float cells, float t, float big) {
	vec2 g = vec2(cells * aspect, cells);
	vec2 p = uv * g;
	vec2 id = floor(p);
	float slide = 0.0;
	float h0 = hash(id);
	if (big > 0.5 && h0 > 0.55) {                      // the big ones slide down their column
		slide = fract(t * slide_speed * (0.6 + h0) + h0) ;
		p.y -= slide * 3.0;
		id = floor(p);
	}
	vec2 f = fract(p) - 0.5;
	float h = hash(id + 7.0);
	float life = fract(t * (0.08 + 0.12 * h) + h * 3.0);   // appears, grows, fades
	float grow = smoothstep(0.0, 0.25, life) * (1.0 - smoothstep(0.75, 1.0, life));
	vec2 c = (vec2(hash(id + 1.3), hash(id + 2.7)) - 0.5) * 0.6;
	float r = (0.12 + 0.18 * hash(id + 5.1)) * grow * (big > 0.5 ? 1.25 : 0.8);
	vec2 d = (f - c) * vec2(1.0, 0.8);
	float dist = length(d);
	float m = smoothstep(r, r * 0.7, dist) * step(hash(id + 9.9), (big > 0.5 ? 0.32 : 0.4) * density);
	// a small light spot up-left inside the drop (no hollow ring)
	float rim = smoothstep(r * 0.35, r * 0.1, length(d + vec2(r * 0.35, r * 0.35)));
	vec2 off = -d / max(r, 0.001) * m;
	// the trail a sliding drop leaves above itself
	if (big > 0.5 && slide > 0.0) {
		float trail = smoothstep(0.06, 0.0, abs(f.x - c.x)) * smoothstep(0.5, 0.0, f.y - c.y) * step(c.y, f.y) * 0.35;
		m = max(m, trail * grow);
	}
	return vec4(off, m, rim * m);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	float t = TIME;
	vec4 a = layer(uv, aspect, windshield ? 9.0 : 6.0, t, 1.0);
	vec4 b = cheap ? vec4(0.0) : layer(uv + 0.37, aspect, windshield ? 16.0 : 11.0, t * 1.3, 0.0);
	float m = max(a.z, b.z);
	vec2 off = a.xy * 0.03 + b.xy * 0.015;
	float rim = max(a.w, b.w);
	float keep = intensity;
	float blade = 0.0;
	if (windshield) {
		keep *= 1.0 - smoothstep(0.58, 0.66, uv.y);          // only on the glass, not on the dashboard
		// wiper: pivot under the bottom of the glass, sweeping an arc from the left (angle 0) to the right (angle 1)
		vec2 piv = vec2(0.32 * aspect, 1.08);
		vec2 q = vec2(uv.x * aspect, uv.y) - piv;
		float ang = clamp((atan(q.x, -q.y) + 1.25) / 2.5, 0.0, 1.0);
		float rad = length(q);
		float inside = step(rad, 1.05);
		float cleared = 0.0;
		if (wipe_phase == 1) cleared = step(ang, sweep);
		else if (wipe_phase == 2) cleared = 1.0;
		keep *= mix(1.0, 0.05, cleared * inside);
		keep *= mix(1.0, regrow, inside);
		if (sweep >= 0.0) {                                 // the blade itself (dark rubber)
			float bang = sweep * 2.5 - 1.25;
			vec2 dir = vec2(sin(bang), -cos(bang));
			float along = dot(q, dir);
			float across = abs(q.x * dir.y - q.y * dir.x);
			blade = smoothstep(0.012, 0.004, across) * step(0.15, along) * step(along, 1.0);
		}
	}
	m *= keep;
	vec4 outc = vec4(0.0);
	if (m >= 0.01) {
		if (cheap) {
			vec3 col = vec3(0.6, 0.66, 0.75) * 0.25 + vec3(1.0) * rim * 0.5;
			outc = vec4(col, clamp(m * 0.35 + rim * keep * 0.4, 0.0, 0.6));
		} else {
			vec3 col = textureLod(screen_tex, uv + off, 1.5).rgb * 0.92 + vec3(0.9, 0.95, 1.0) * rim * (0.35 + flash);
			outc = vec4(col * 1.04, clamp(m, 0.0, 1.0) * 0.9);
		}
	}
	COLOR = mix(outc, vec4(0.02, 0.02, 0.025, 0.9), blade);
}
