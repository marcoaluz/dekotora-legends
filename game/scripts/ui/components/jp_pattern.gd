class_name JpPattern
extends RefCounted
## T-300: traditional Japanese patterns drawn by one canvas shader (no image files): seigaiha (waves), asanoha (hemp
## leaf), kumo (clouds), sakura (flowers) and kikko (tortoise shell). Colours are uniforms, so the same shader paints
## the menu background (navy / wine / gold) and the banners (kanji plates). `material(kind, ...)` returns a material
## for any Control (ColorRect, Panel...); the pattern is laid out in pixels of the control (`cell` = tile size).

enum Kind { SEIGAIHA, ASANOHA, KUMO, SAKURA, KIKKO }

## Pattern functions shared with other canvas shaders (MenuBanner): they read the uniforms `cell` and `line_w`.
const FUNCS := """
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float seg(vec2 p, vec2 a, vec2 b) {
	vec2 pa = p - a, ba = b - a;
	float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
	return length(pa - ba * h);
}

// returns (line coverage, accent coverage)
vec2 seigaiha(vec2 u) {
	float row = floor(u.y / 0.5);
	float best_y = -1e9;
	float d_best = 1.0;
	for (int dr = 0; dr <= 2; dr++) {
		float r = row + float(dr);
		float off = mod(r, 2.0) * 0.5;
		float ci = floor(u.x - off + 0.5);
		for (int di = -1; di <= 1; di++) {
			vec2 c = vec2(ci + float(di) + off, r * 0.5);
			float d = length(u - c);
			if (d < 0.5 && c.y > best_y) { best_y = c.y; d_best = d; }
		}
	}
	float rings = abs(fract(d_best * 5.0 + 0.5) - 0.5) * 2.0;   // 0 on a ring
	float w = line_w / cell * 5.0;
	float line = 1.0 - smoothstep(w * 0.6, w * 1.4, rings);
	float inner = 1.0 - smoothstep(0.08, 0.1, d_best);
	return vec2(line, inner);
}

vec2 asanoha(vec2 u) {
	// triangular lattice: skew to find the triangle, then its 3 vertices and centroid
	vec2 q = vec2(u.x - u.y * 0.57735, u.y * 1.1547);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 a, b, c;
	if (f.x + f.y < 1.0) { a = i; b = i + vec2(1.0, 0.0); c = i + vec2(0.0, 1.0); }
	else { a = i + vec2(1.0, 1.0); b = i + vec2(1.0, 0.0); c = i + vec2(0.0, 1.0); }
	// back to the plane
	a = vec2(a.x + a.y * 0.5, a.y * 0.8660254);
	b = vec2(b.x + b.y * 0.5, b.y * 0.8660254);
	c = vec2(c.x + c.y * 0.5, c.y * 0.8660254);
	vec2 g = (a + b + c) / 3.0;
	float d = min(min(seg(u, a, b), seg(u, b, c)), seg(u, c, a));
	d = min(d, min(min(seg(u, g, a), seg(u, g, b)), seg(u, g, c)));
	float w = line_w / cell;
	return vec2(1.0 - smoothstep(w * 0.5, w * 1.3, d), 1.0 - smoothstep(0.03, 0.05, length(u - g)));
}

vec2 kumo(vec2 u) {
	// rows of scalloped cloud bands (two lobes per tile), outlined, with a curl at each lobe
	float row = floor(u.y);
	vec2 f = vec2(u.x + mod(row, 2.0) * 0.5, fract(u.y));
	float lobe = abs(sin(f.x * 3.14159 * 2.0));
	float edge = 0.55 - 0.22 * lobe;
	float d = abs(f.y - edge);
	float w = line_w / cell;
	float line = 1.0 - smoothstep(w * 0.6, w * 1.6, d);
	float inner = 1.0 - smoothstep(w * 0.6, w * 1.6, abs(f.y - edge - 0.12));
	vec2 lc = vec2(fract(f.x * 2.0 + 0.25) - 0.5, f.y - 0.42);
	float curl = abs(length(lc * vec2(1.0, 1.4)) - 0.08);
	float c = 1.0 - smoothstep(w * 0.6, w * 1.6, curl);
	return vec2(max(line, inner * 0.6), c * step(f.y, edge));
}

vec2 sakura(vec2 u) {
	vec2 id = floor(u);
	vec2 f = fract(u) - 0.5;
	float h = hash(id);
	f += (vec2(hash(id + 3.1), hash(id + 7.7)) - 0.5) * 0.3;
	float rot = h * 6.2831;
	float an = atan(f.y, f.x) + rot;
	float r = length(f);
	float petal = 0.26 * (0.72 + 0.28 * abs(cos(an * 2.5)));
	float notch = 0.04 * pow(abs(cos(an * 2.5)), 30.0);
	float shape = r - (petal - notch);
	float w = line_w / cell;
	float outline = 1.0 - smoothstep(w * 0.5, w * 1.5, abs(shape));
	float centre = 1.0 - smoothstep(0.035, 0.05, r);
	float fill = 1.0 - smoothstep(-w, w, shape);
	return vec2(max(outline, fill * 0.25), centre) * step(0.35, h);   // not every tile has a flower
}

vec2 kikko(vec2 u) {
	// hexagon grid outlines (tortoise shell) with a smaller hexagon inside
	vec2 r = vec2(1.0, 1.7320508);
	vec2 h = r * 0.5;
	vec2 a = mod(u, r) - h;
	vec2 b = mod(u - h, r) - h;
	vec2 g = dot(a, a) < dot(b, b) ? a : b;
	vec2 p = abs(g);
	float hex = max(dot(p, normalize(vec2(1.0, 1.7320508))), p.x);
	float w = line_w / cell;
	float outer = 1.0 - smoothstep(w * 0.5, w * 1.4, abs(hex - 0.5));
	float inner = 1.0 - smoothstep(w * 0.5, w * 1.4, abs(hex - 0.38));
	return vec2(max(outer, inner * 0.7), 1.0 - smoothstep(0.05, 0.07, hex));
}

"""
const HEAD := """
shader_type canvas_item;
uniform int kind = 0;
uniform vec4 base_color : source_color = vec4(0.05, 0.07, 0.16, 1.0);
uniform vec4 line_color : source_color = vec4(0.12, 0.17, 0.33, 1.0);
uniform vec4 accent_color : source_color = vec4(0.96, 0.80, 0.35, 1.0);
uniform float cell = 48.0;
uniform float line_w = 1.4;
uniform float accent = 0.0;          // 0..1: how much of the accent colour is mixed into the motif
uniform vec2 drift = vec2(0.0);      // px/s: the pattern slides slowly (background); 0 = still
uniform float fade_top = 0.0;        // 0..1 of the height faded to transparent at the top (soft edge)
uniform float fade_bottom = 0.0;
uniform float fade_right = 0.0;       // 0..1 of the width faded to transparent at the right
uniform float opacity = 1.0;
uniform vec2 rect_size = vec2(960.0, 540.0);
varying vec2 lp;
void vertex() { lp = VERTEX; }
"""
const MAIN := """void fragment() {
	vec2 u = (lp + drift * TIME) / cell;
	vec2 m;
	if (kind == 0) m = seigaiha(u);
	else if (kind == 1) m = asanoha(u);
	else if (kind == 2) m = kumo(u);
	else if (kind == 3) m = sakura(u);
	else m = kikko(u);
	vec4 col = base_color;
	col.rgb = mix(col.rgb, line_color.rgb, m.x * line_color.a);
	col.rgb = mix(col.rgb, accent_color.rgb, m.y * accent * accent_color.a);
	float y = lp.y / max(rect_size.y, 1.0);
	float fa = 1.0;
	if (fade_top > 0.0) fa *= smoothstep(0.0, fade_top, y);
	if (fade_bottom > 0.0) fa *= smoothstep(1.0, 1.0 - fade_bottom, y);
	if (fade_right > 0.0) fa *= smoothstep(1.0, 1.0 - fade_right, lp.x / max(rect_size.x, 1.0));
	COLOR = vec4(col.rgb, col.a * fa * opacity * COLOR.a);
}
"""


static var _shader: Shader


static func shader() -> Shader:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = HEAD + FUNCS + MAIN
	return _shader


## Material for a pattern. Colours: base (background), line (motif) and accent (centres / curls), cell in px.
static func material(kind: int, base: Color, line: Color, accent_col: Color = Color("#f5cc5a"), cell: float = 48.0,
		accent_k: float = 0.0, line_w: float = 1.4) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader()
	m.set_shader_parameter("kind", kind)
	m.set_shader_parameter("base_color", base)
	m.set_shader_parameter("line_color", line)
	m.set_shader_parameter("accent_color", accent_col)
	m.set_shader_parameter("cell", cell)
	m.set_shader_parameter("accent", accent_k)
	m.set_shader_parameter("line_w", line_w)
	return m


## A ColorRect filling its parent and painted with the pattern (rect_size follows the control's size).
static func rect(kind: int, base: Color, line: Color, accent_col: Color = Color("#f5cc5a"), cell: float = 48.0,
		accent_k: float = 0.0) -> ColorRect:
	var cr := ColorRect.new()
	cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cr.material = material(kind, base, line, accent_col, cell, accent_k)
	cr.resized.connect(func() -> void: (cr.material as ShaderMaterial).set_shader_parameter("rect_size", cr.size))
	return cr
