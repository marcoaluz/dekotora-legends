class_name MenuBannerLook
extends RefCounted
## T-300: the painted look of each MenuBanner, drawn by one canvas shader (no image files): shape (noren cloth with a
## wooden rod and two slits, workshop plate with a bevel and four brass bolts, or a lit andon box with a chrome frame),
## the JpPattern motif inside, a gold rim, and the "lit" state (brighter, light sweep, warm outer glow). Colours stay in
## the menu palette: navy, wine, lacquer wood, dark steel, gold.

enum { NOREN, PLATE_WOOD, PLATE_STEEL, ANDON }

## Item id -> look. Patterns: JpPattern.Kind. Colours: cloth (base), motif (pattern lines).
const LOOKS: Dictionary = {
	"campaign": {"style": NOREN, "pattern": JpPattern.Kind.SEIGAIHA, "cloth": Color("#5a0f22"), "motif": Color("#a8343f"), "cell": 22.0},
	"freight": {"style": PLATE_WOOD, "pattern": JpPattern.Kind.ASANOHA, "cloth": Color("#3b2214"), "motif": Color("#6e4528"), "cell": 20.0},
	"garage": {"style": PLATE_STEEL, "pattern": JpPattern.Kind.KIKKO, "cloth": Color("#1b2233"), "motif": Color("#33405c"), "cell": 16.0},
	"multiplayer": {"style": ANDON, "pattern": JpPattern.Kind.KUMO, "cloth": Color("#f3e3c0"), "motif": Color("#d9b77c"), "cell": 24.0},
	"shop": {"style": PLATE_WOOD, "pattern": JpPattern.Kind.KIKKO, "cloth": Color("#24100a"), "motif": Color("#6b4a1c"), "cell": 18.0},   # T-494
	"quick": {"style": NOREN, "pattern": JpPattern.Kind.SAKURA, "cloth": Color("#0f1c44"), "motif": Color("#3d5a9e"), "cell": 22.0},
	"settings": {"style": PLATE_STEEL, "pattern": JpPattern.Kind.ASANOHA, "cloth": Color("#151b2a"), "motif": Color("#2b3550"), "cell": 14.0},
	"diary": {"style": NOREN, "pattern": JpPattern.Kind.SEIGAIHA, "cloth": Color("#14234a"), "motif": Color("#2f4a86"), "cell": 14.0},
	"quit": {"style": PLATE_WOOD, "pattern": JpPattern.Kind.KIKKO, "cloth": Color("#3a0d18"), "motif": Color("#5e1a2a"), "cell": 12.0},
}

const SHADER_HEAD := """
shader_type canvas_item;
uniform int style = 0;
uniform int pattern = 0;
uniform vec4 cloth : source_color = vec4(0.35, 0.06, 0.13, 1.0);
uniform vec4 motif : source_color = vec4(0.66, 0.2, 0.25, 1.0);
uniform vec4 rim : source_color = vec4(0.96, 0.8, 0.35, 1.0);
uniform vec4 glow_col : source_color = vec4(1.0, 0.72, 0.32, 1.0);
uniform float cell = 22.0;
uniform float line_w = 1.2;
uniform float lit = 0.0;
uniform float flash = 0.0;
uniform float pad = 12.0;
uniform float seed = 0.0;
uniform vec2 size = vec2(310.0, 74.0);
varying vec2 lp;
void vertex() { lp = VERTEX; }
"""

const SHADER_MAIN := """
float sd_box(vec2 p, vec2 b, float r) {
	vec2 q = abs(p) - b + r;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}
vec2 motif_at(vec2 u) {
	if (pattern == 0) return seigaiha(u);
	if (pattern == 1) return asanoha(u);
	if (pattern == 2) return kumo(u);
	if (pattern == 3) return sakura(u);
	return kikko(u);
}
void fragment() {
	vec2 inner = size - 2.0 * pad;
	vec2 p = lp - pad;
	vec2 c = p - inner * 0.5;
	float rod_h = 5.0;
	float d;
	float rod = 1e3;
	if (style == 0) {
		float sway = sin(p.x * 0.05 + TIME * 1.1 + seed) * 1.3 * clamp(p.y / inner.y, 0.0, 1.0) * (0.4 + 0.6 * lit);
		vec2 cc = c - vec2(0.0, rod_h * 0.5 + sway);
		d = sd_box(cc, vec2(inner.x * 0.5 - 4.0, inner.y * 0.5 - rod_h * 0.5), 1.5);
		for (int k = 1; k <= 2; k++) {
			float sx = inner.x * float(k) / 3.0;
			if (p.y > inner.y * 0.62) d = max(d, 1.1 - abs(p.x - sx));
		}
		rod = sd_box(c - vec2(0.0, -inner.y * 0.5 + rod_h * 0.5), vec2(inner.x * 0.5, rod_h * 0.5), 2.0);
	} else if (style == 3) {
		d = sd_box(c, inner * 0.5, 5.0);
	} else {
		d = sd_box(c, inner * 0.5, 7.0);
	}
	float inside = 1.0 - smoothstep(-0.8, 0.8, d);
	vec2 m = motif_at((p + vec2(seed * 31.0, 0.0)) / cell);
	vec3 col = cloth.rgb;
	if (style == 3) {
		// andon: paper lit from behind; the motif shows as darker fibres
		col = mix(col * vec3(0.62, 0.46, 0.32), col * 1.12, 0.1 + 0.9 * lit);   // unlit: a dim warm lamp
		col = mix(col, motif.rgb * (0.7 + 0.3 * lit), m.x * 0.55);
		float hot = exp(-dot(c / inner, c / inner) * 3.0);
		col += vec3(1.0, 0.75, 0.4) * hot * 0.25 * lit;
	} else {
		col = mix(col, motif.rgb, m.x * 0.85);
		col = mix(col, rim.rgb * 0.8, m.y * 0.35);
		if (style == 0) {
			col *= 0.88 + 0.12 * sin(p.x * 0.22 + seed * 3.0);                       // cloth folds
			col *= mix(1.0, 0.78, smoothstep(0.3, 1.0, p.y / inner.y));               // lower part in shadow
		} else if (style == 1) {
			float grain = sin(p.y * 0.9 + sin(p.x * 0.035 + seed) * 4.0) * 0.5 + 0.5;  // lacquered wood grain
			col *= 0.86 + 0.16 * grain;
		} else {
			float brush = fract(sin(floor(p.y) * 91.7 + seed) * 4375.85);             // brushed steel
			col *= 0.9 + 0.12 * brush;
			col += vec3(0.25, 0.3, 0.4) * (1.0 - smoothstep(0.0, inner.y * 0.35, p.y)) * 0.25;
		}
	}
	// gold rim inset, bevel light on top / shade at the bottom
	float rim_line = 1.0 - smoothstep(0.5, 1.5, abs(d + 4.0));
	col = mix(col, rim.rgb * (0.75 + 0.55 * lit), rim_line * (style == 0 ? 0.55 : 0.9));
	float edge = 1.0 - smoothstep(0.0, 2.2, -d);
	col = mix(col, (c.y < 0.0) ? col * 1.5 + 0.05 : col * 0.45, edge * 0.7);
	// brass bolts on the plates
	if (style == 1 || style == 2) {
		vec2 bc = vec2(inner.x * 0.5 - 9.0, inner.y * 0.5 - 8.0);
		vec2 q = abs(c) - bc;
		float bolt = 1.0 - smoothstep(2.0, 3.0, length(q));
		float bolt_hi = 1.0 - smoothstep(0.0, 1.6, length(q + vec2(0.8, 0.8)));
		col = mix(col, rim.rgb * 0.75, bolt);
		col = mix(col, vec3(1.0, 0.96, 0.8), bolt_hi * 0.6);
	}
	if (style == 3) {   // chrome frame of the light box
		float frame = 1.0 - smoothstep(2.6, 3.4, -d);
		float sheen = 0.55 + 0.45 * sin((p.x + p.y) * 0.06 + 1.0);
		col = mix(col, vec3(0.75, 0.8, 0.88) * sheen, frame);
	}
	// lit state: brighter, a light sweep runs across, flash on confirm
	if (style != 3) col *= 0.74 + 0.36 * lit;
	float sx = mix(-0.3, 1.3, fract(TIME * 0.42 + seed));
	float sw = exp(-pow((p.x / inner.x - sx) * 9.0 - (p.y / inner.y - 0.5) * 1.5, 2.0));
	col += vec3(1.0, 0.9, 0.7) * sw * 0.22 * lit;
	col = mix(col, vec3(1.0, 0.97, 0.9), flash * 0.55);
	// outside: drop shadow + warm glow when lit
	float out_d = max(d, 0.0);
	float shadow = (1.0 - smoothstep(0.0, 6.0, sd_box(c - vec2(2.0, 4.0), inner * 0.5, 7.0))) * 0.45;
	float glow = exp(-out_d / (pad * 0.42)) * lit * 0.6 + exp(-out_d / (pad * 0.8)) * flash * 0.5;
	vec4 outside = vec4(glow_col.rgb, clamp(glow + shadow * (1.0 - lit * 0.5), 0.0, 1.0));
	outside.rgb = mix(vec3(0.0), glow_col.rgb, clamp(glow / max(glow + shadow, 0.001), 0.0, 1.0));
	vec4 res = mix(outside, vec4(col, 1.0), inside);
	if (style == 0) {   // wooden rod with gold caps on top of the cloth
		float rin = 1.0 - smoothstep(-0.8, 0.8, rod);
		vec3 rc = vec3(0.24, 0.13, 0.07) * (0.8 + 0.4 * smoothstep(rod_h, 0.0, p.y + 1.0));
		float cap = step(inner.x * 0.5 - 7.0, abs(c.x));
		rc = mix(rc, rim.rgb * (0.8 + 0.4 * lit), cap);
		res = mix(res, vec4(rc, 1.0), rin);
	}
	COLOR = res;
}
"""

static var _shader: Shader


static func shader() -> Shader:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = SHADER_HEAD + JpPattern.FUNCS + SHADER_MAIN
	return _shader


static func look_of(item_id: String) -> Dictionary:
	return (LOOKS.get(item_id, LOOKS["campaign"]) as Dictionary).duplicate()


static func material(look: Dictionary, small: bool = false) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader()
	m.set_shader_parameter("style", int(look.get("style", NOREN)))
	m.set_shader_parameter("pattern", int(look.get("pattern", 0)))
	m.set_shader_parameter("cloth", look.get("cloth", Color("#5a0f22")))
	m.set_shader_parameter("motif", look.get("motif", Color("#a8343f")))
	m.set_shader_parameter("cell", float(look.get("cell", 22.0)))
	m.set_shader_parameter("line_w", 1.0 if small else 1.2)
	m.set_shader_parameter("pad", MenuBanner.PAD)
	m.set_shader_parameter("seed", float(hash(String(look.get("seed", str(look.get("cloth", ""))))) % 1000) / 97.0)
	return m
