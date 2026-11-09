class_name CockpitShaders
extends RefCounted
## T-348: shader code of the first-person cab. One INTERIOR shader paints every surface (a `finish` per region:
## plastic, soft-touch, fabric, leather, carpet, rubber mat, brushed aluminium, wood, tufted velvet, label atlas) with
##  - the small tileable detail texture (grain / leather / weave / dirt), bumped without tangents (screen derivatives);
##  - ambient occlusion = the kit's baked vertex AO x a cab-wide falloff (floor, roof, walls, under the dash);
##  - SUN GATE: the sun only lights what it can reach through the windshield and the side windows (the real shadow map
##    is off inside: the roof would make it all black and it flickers at 30 cm), so the dash top gets the sun patch and
##    the footwell stays in the shade, as in a real cab;
##  - night: instrument backlight and the cab lamp as cheap fake lights (no real light node: phones).
## Cab numbers come in uniforms (CockpitLook.set_cab) in the space of the CockpitView (`cab_inv` per frame), so the
## moving wheel and hands use the same shade as the shell.

const INTERIOR := """
shader_type spatial;
render_mode cull_disabled, shadows_disabled;
uniform vec3 base_col : source_color = vec3(0.4);
uniform vec3 alt_col : source_color = vec3(0.2);
uniform int finish = 0;
uniform float rough = 0.7;
uniform float metal = 0.0;
uniform float spec = 0.35;
uniform float scale = 8.0;
uniform float bump = 0.4;
uniform float tone = 0.1;
uniform vec4 ch = vec4(1.0, 0.0, 0.0, 0.0);
uniform float wear = 0.0;
uniform float detail_on = 1.0;
uniform float use_vcol = 1.0;
uniform float stitch_u = -1.0;
uniform float cell = 0.085;
uniform sampler2D detail : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D atlas : source_color, hint_default_white, filter_linear_mipmap;
uniform float fill = 0.0;
uniform vec3 bounce = vec3(0.0);
uniform mat4 cab_inv = mat4(1.0);
uniform vec4 cab_a = vec4(1.0, 0.0, 3.0, 0.0);
uniform vec4 cab_b = vec4(1.6, -11.3, 2.7, -10.9);
uniform vec4 cab_c = vec4(1.7, 2.6, -11.1, -9.9);
uniform vec4 cab_d = vec4(1.1, -10.9, 1.2, 1.0);
uniform vec4 glow_a = vec4(0.0);
uniform vec3 glow_col : source_color = vec3(1.0, 0.55, 0.25);
uniform vec4 lamp_a = vec4(0.0);
uniform vec3 lamp_col : source_color = vec3(1.0, 0.85, 0.6);
varying vec3 lp;
varying vec3 ln;

void vertex() {
	lp = (cab_inv * (MODEL_MATRIX * vec4(VERTEX, 1.0))).xyz;
	ln = normalize(mat3(cab_inv) * (mat3(MODEL_MATRIX) * NORMAL));
}

float env_ao(vec3 p) {
	float a = 1.0;
	a *= 1.0 - 0.55 * exp(-max(p.y - cab_a.y, 0.0) / 0.24);
	a *= 1.0 - 0.30 * exp(-max(cab_a.z - p.y, 0.0) / 0.10);
	a *= 1.0 - 0.26 * exp(-max(cab_a.x - abs(p.x), 0.0) / 0.07);
	a *= 1.0 - 0.32 * exp(-max(cab_a.w - p.z, 0.0) / 0.16);
	float under = (1.0 - smoothstep(cab_d.z - 0.14, cab_d.z + 0.03, p.y)) * (1.0 - smoothstep(cab_d.y - 0.18, cab_d.y + 0.10, p.z));
	return a * (1.0 - 0.45 * under);
}

float sun_gate(vec3 p, vec3 d) {
	float big = 10000.0;
	float iw = cab_a.x + 0.07;
	float tr = d.y > 0.0001 ? (cab_a.z + 0.12 - p.y) / d.y : big;
	float ts = abs(d.x) > 0.0001 ? (sign(d.x) * iw - p.x) / d.x : big;
	float tb = d.z > 0.0001 ? (cab_a.w + 0.02 - p.z) / d.z : big;
	vec2 e = vec2(cab_b.z - cab_b.x, cab_b.w - cab_b.y);
	vec2 nf = normalize(vec2(e.y, -e.x));
	if (nf.y > 0.0) { nf = -nf; }
	float den = dot(nf, d.yz);
	float tf = den > 0.0001 ? dot(nf, cab_b.xy - p.yz) / den : big;
	float t = min(min(tr, ts), min(tb, tf));
	vec3 h = p + d * max(t, 0.0);
	float lit = 0.0;
	if (t == tf) {
		lit = smoothstep(cab_b.x - 0.04, cab_b.x + 0.03, h.y) * (1.0 - smoothstep(cab_b.z - 0.04, cab_b.z + 0.03, h.y))
				* (1.0 - smoothstep(cab_d.x - 0.10, cab_d.x, abs(h.x)));
	} else if (t == ts) {
		lit = smoothstep(cab_c.x - 0.03, cab_c.x + 0.04, h.y) * (1.0 - smoothstep(cab_c.y - 0.05, cab_c.y + 0.02, h.y))
				* smoothstep(cab_c.z - 0.02, cab_c.z + 0.07, h.z) * (1.0 - smoothstep(cab_c.w - 0.07, cab_c.w + 0.02, h.z));
	}
	return lit;
}

vec3 perturb(vec3 n, vec3 pos, vec2 uv, vec2 g) {
	vec3 dp1 = dFdx(pos);
	vec3 dp2 = dFdy(pos);
	vec2 du1 = dFdx(uv);
	vec2 du2 = dFdy(uv);
	vec3 p2 = cross(dp2, n);
	vec3 p1 = cross(n, dp1);
	vec3 t = p2 * du1.x + p1 * du2.x;
	vec3 b = p2 * du1.y + p1 * du2.y;
	float inv = inversesqrt(max(max(dot(t, t), dot(b, b)), 1e-12));
	return normalize(n - (t * g.x + b * g.y) * inv);
}

float hgt(vec2 uv) {
	return dot(texture(detail, uv), ch);
}

void fragment() {
	vec3 col = base_col;
	float r = rough;
	vec2 g = vec2(0.0);
	float dirt = texture(detail, UV * 0.3).a;
	if (finish == 11) {
		col = texture(atlas, UV).rgb;
	} else if (finish == 8) {
		vec2 p = UV / cell;
		vec2 q = vec2(p.x + p.y, p.x - p.y) * 0.70710678;
		vec2 f = fract(q) - 0.5;
		float h = cos(3.14159 * f.x) * cos(3.14159 * f.y);
		vec2 gq = vec2(-sin(3.14159 * f.x) * cos(3.14159 * f.y), -cos(3.14159 * f.x) * sin(3.14159 * f.y));
		g = vec2(gq.x + gq.y, gq.x - gq.y) * 0.70710678 * 0.9;
		vec2 b = fract(q + 0.5) - 0.5;
		float btn = 1.0 - smoothstep(0.07, 0.11, length(b));
		col = base_col * mix(0.45, 1.0, smoothstep(-0.2, 0.6, h));
		col = mix(col, alt_col, btn * 0.9);
		r = mix(rough, 0.3, btn);
	} else if (finish == 12) {
		vec2 p = UV / cell;
		vec2 q = vec2(p.x + p.y, p.x - p.y) * 0.70710678;
		vec2 f = abs(fract(q) - 0.5);
		float line = 1.0 - smoothstep(0.0, 0.035, 0.5 - max(f.x, f.y));
		float puff = 1.0 - max(f.x, f.y) * 2.0;
		g = vec2(fract(q.x) - 0.5, fract(q.y) - 0.5) * -0.35 * (1.0 - line);
		float h = detail_on > 0.5 ? hgt(UV * scale) : 0.5;
		col = base_col * (0.82 + 0.18 * smoothstep(0.0, 0.6, puff)) * (1.0 + (h - 0.5) * tone * 2.0);
		col = mix(col, alt_col, line * step(0.5, fract((q.x + q.y) * 9.0)) * 0.9);
	} else if (detail_on > 0.5) {
		vec2 uv = UV * scale;
		float e = 1.0 / 512.0;
		float h = hgt(uv);
		g = vec2(h - hgt(uv + vec2(e, 0.0)), h - hgt(uv + vec2(0.0, e))) * bump * 12.0;
		col *= 1.0 + (h - 0.5) * tone * 2.0;
		if (finish == 5) {
			float rib = abs(fract(UV.x * 24.0) - 0.5) * 2.0;
			col *= mix(0.7, 1.0, smoothstep(0.2, 0.6, rib));
			g.x += (smoothstep(0.15, 0.5, rib) - smoothstep(0.5, 0.85, rib)) * 0.6 * sign(fract(UV.x * 24.0) - 0.5);
		} else if (finish == 7) {
			float w = sin((UV.x * 2.0 + h * 0.9 + sin(UV.y * 3.0) * 0.25) * 55.0);
			col = mix(base_col, alt_col, smoothstep(-0.4, 0.95, w)) * (1.0 + (h - 0.5) * 0.3);
			g *= 0.25;
		} else if (finish == 6) {
			float s = texture(detail, vec2(UV.x * 0.4, UV.y * 30.0)).r;
			col *= 0.85 + s * 0.3;
			g *= 0.2;
		}
	}
	if (stitch_u > 0.0) {
		float d = abs(UV.x - stitch_u);
		float st = (1.0 - smoothstep(0.0011, 0.002, d)) * step(0.42, fract(UV.y / 0.0085));
		col = mix(col, alt_col, st);
		r = mix(r, 0.85, st);
	}
	col = mix(col, col * 0.72 + vec3(0.035, 0.03, 0.022), wear * smoothstep(0.55, 0.78, dirt));
	float ao = env_ao(lp) * mix(1.0, COLOR.r, use_vcol);
	if (g != vec2(0.0)) {
		NORMAL = perturb(NORMAL, VERTEX, UV * ((finish == 8 || finish == 12) ? 1.0 : scale), g);
	}
	ALBEDO = col * mix(1.0, ao, 0.6);
	AO = ao;
	AO_LIGHT_AFFECT = 0.3;
	ROUGHNESS = r;
	METALLIC = metal;
	SPECULAR = spec;
	vec3 em = col * (fill + bounce) * ao;
	if (glow_a.w > 0.0) {
		vec3 v = glow_a.xyz - lp;
		float dd = length(v);
		em += col * glow_col * glow_a.w * max(dot(ln, v / max(dd, 0.001)) * 0.7 + 0.3, 0.0) * exp(-dd * 3.2) * ao;
	}
	if (lamp_a.w > 0.0) {
		vec3 v = lamp_a.xyz - lp;
		float dd = length(v);
		em += col * lamp_col * lamp_a.w * max(dot(ln, v / max(dd, 0.001)) * 0.6 + 0.4, 0.0) * exp(-dd * 1.6) * ao;
	}
	EMISSION = em;
}

void light() {
	float gt = 1.0;
	if (LIGHT_IS_DIRECTIONAL && cab_d.w > 0.5) {
		vec3 dw = (INV_VIEW_MATRIX * vec4(LIGHT, 0.0)).xyz;
		gt = sun_gate(lp, normalize(mat3(cab_inv) * dw));
	}
	float ndl = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * ndl * gt / PI;
	vec3 hv = normalize(VIEW + LIGHT);
	float shin = exp2(11.0 * (1.0 - ROUGHNESS) + 1.0);
	float s = pow(clamp(dot(NORMAL, hv), 0.0, 1.0), shin) * (shin + 8.0) / (8.0 * PI);
	vec3 f0 = mix(vec3(0.08 * SPECULAR_AMOUNT), ALBEDO, METALLIC);
	SPECULAR_LIGHT += LIGHT_COLOR * ATTENUATION * ndl * gt * s * f0;
}
"""

const CLUSTER := """
shader_type spatial;
render_mode cull_disabled, shadows_disabled;
uniform sampler2D face : source_color, filter_linear_mipmap;
uniform float has_face = 0.0;
uniform float aspect = 2.6667;
uniform vec4 centers_a;
uniform vec4 centers_b;
uniform vec4 centers_c;
uniform vec4 radii;
uniform vec4 ang_a;
uniform vec2 ang_b;
uniform float backlight = 0.0;
uniform float glow_k = 1.4;
uniform vec3 needle_col : source_color = vec3(1.0, 0.34, 0.08);
uniform vec4 lamps_a;
uniform vec2 lamps_b;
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
float rim(vec2 uv, vec2 c, float r) {
	float d = length((uv - c) * vec2(aspect, 1.0)) / r;
	return smoothstep(0.80, 1.02, d) * (1.0 - step(1.08, d));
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
	col = mix(col, needle_col, n);
	float hub = 0.0;
	hub = max(hub, 1.0 - smoothstep(radii.x * 0.07, radii.x * 0.095, length((uv - centers_a.xy) * vec2(aspect, 1.0))));
	hub = max(hub, 1.0 - smoothstep(radii.x * 0.07, radii.x * 0.095, length((uv - centers_a.zw) * vec2(aspect, 1.0))));
	col = mix(col, vec3(0.62, 0.63, 0.66), hub);
	// the deep gauge tubes: a soft shadow ring just inside each bezel
	float sh = max(max(rim(uv, centers_a.xy, radii.x), rim(uv, centers_a.zw, radii.x)),
			max(max(rim(uv, centers_b.xy, radii.y), rim(uv, centers_b.zw, radii.y)),
			max(rim(uv, centers_c.xy, radii.y), rim(uv, centers_c.zw, radii.y))));
	col *= 1.0 - 0.55 * sh * (1.0 - backlight * 0.5);
	vec3 em = col * glow * glow_k + needle_col * n * (0.25 + backlight * 1.6);
	float on[6] = float[6](lamps_a.x, lamps_a.y, lamps_a.z, lamps_a.w, lamps_b.x, lamps_b.y);
	for (int i = 0; i < 6; i++) {
		vec4 rr = lamp_rects[i];
		if (uv.x > rr.x && uv.x < rr.z && uv.y > rr.y && uv.y < rr.w) {
			float m = dot(tf.rgb, vec3(0.33)) * has_face;
			col = mix(col, lamp_cols[i].rgb * m, on[i]);
			em += lamp_cols[i].rgb * m * on[i] * 2.4;
		}
	}
	ALBEDO = col;
	ROUGHNESS = 0.85;
	SPECULAR = 0.15;
	EMISSION = em;
}
"""

## Gauge glass over the dials: a clear cover that only shows a sky streak (it sits in the cowl, under the hood).
const GAUGE_GLASS := """
shader_type spatial;
render_mode blend_mix, cull_disabled, shadows_disabled, depth_draw_never, unshaded;
uniform float night = 0.0;
void fragment() {
	float streak = smoothstep(0.0, 0.04, 0.05 - abs(UV.x * 0.9 + UV.y * 0.55 - 0.62));
	float top = smoothstep(0.55, 0.0, UV.y);
	ALBEDO = vec3(0.85, 0.9, 0.95);
	ALPHA = (0.025 + streak * 0.07 + top * 0.05) * (1.0 - night * 0.6);
}
"""

## Windshield seen from inside: fresnel sheen, faint reflection of the dash at the bottom, light dust (stronger at the
## edges and outside the two wiper arcs) and a few dry streaks; the sun makes the dust glow a little.
const GLASS := """
shader_type spatial;
render_mode blend_mix, cull_disabled, shadows_disabled, depth_draw_never, unshaded;
uniform float strength = 1.0;
uniform vec3 tint : source_color = vec3(0.55, 0.62, 0.66);
uniform vec2 size_m = vec2(2.2, 1.1);
uniform vec4 wipers = vec4(0.62, 0.0, 1.62, 0.0);
uniform float wiper_r = 0.95;
uniform float dust = 1.0;
uniform float night = 0.0;
uniform sampler2D detail : hint_default_white, filter_linear_mipmap, repeat_enable;
float swept(vec2 p, vec2 c) {
	vec2 d = p - c;
	float r = length(d);
	float a = abs(atan(d.x, d.y));
	return smoothstep(wiper_r + 0.04, wiper_r - 0.06, r) * smoothstep(0.10, 0.18, r) * smoothstep(1.5, 1.32, a);
}
void fragment() {
	vec2 p = vec2(UV.x, UV.y) * size_m;
	float edge = smoothstep(0.0, 0.12, UV.y) * smoothstep(1.0, 0.86, UV.y);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	float dash = (1.0 - smoothstep(0.0, 0.35, UV.y)) * 0.06;
	float n = texture(detail, p * 0.9).a;
	float fine = texture(detail, p * 4.0).g;
	float clean = max(swept(p, wipers.xy), swept(p, wipers.zw));
	float border = 1.0 - smoothstep(0.0, 0.10, min(min(UV.x, 1.0 - UV.x) * size_m.x, min(UV.y, 1.0 - UV.y) * size_m.y));
	float d = (smoothstep(0.45, 0.8, n) * 0.6 + fine * 0.25) * mix(1.0, 0.25, clean) + border * 0.7;
	d *= dust;
	float streak = smoothstep(0.985, 1.0, sin((UV.x * 7.0 + UV.y * 2.0) * 3.14159)) * 0.02;
	vec3 dust_col = mix(vec3(0.72, 0.66, 0.56), vec3(0.18, 0.17, 0.16), night);
	float a = (0.03 + fres * 0.16 + dash + streak) * strength * mix(1.0, 0.6, edge);
	ALBEDO = mix(tint, dust_col, clamp(d * 1.5, 0.0, 1.0));
	ALPHA = clamp(a + d * 0.10, 0.0, 0.34);
}
"""

const MIRROR := """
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
