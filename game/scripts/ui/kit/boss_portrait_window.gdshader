// T-479: the portrait window of BossPortrait in ONE draw: studio light behind (two kit colours), the portrait region on
// top, cut to a circle (round) or a chamfered rectangle (rect) with a soft 1 px edge. No blur, Compatibility-safe.
shader_type canvas_item;

uniform sampler2D portrait : source_color, filter_linear_mipmap;
uniform bool has_portrait = false;
uniform vec4 region = vec4(0.0, 0.0, 1.0, 1.0);  // x, y, w, h of the portrait shown (0..1)
uniform int shape = 0;                            // 0 = round, 1 = chamfered rect
uniform vec2 box_px = vec2(336.0, 336.0);         // size of this rect on screen (for the soft edge)
uniform float chamfer_px = 20.0;
uniform vec4 back_inner : source_color = vec4(0.35, 0.06, 0.13, 1.0);
uniform vec4 back_outer : source_color = vec4(0.03, 0.03, 0.05, 1.0);

void fragment() {
	vec2 p = (UV - 0.5) * box_px;
	float d;
	if (shape == 0) {
		d = length(p) - box_px.x * 0.5;
	} else {
		vec2 q = abs(p) - box_px * 0.5;
		d = max(max(q.x, q.y), (q.x + q.y + chamfer_px) * 0.7071);
	}
	float m = clamp(0.5 - d, 0.0, 1.0);
	float g = clamp(length(UV - vec2(0.5, 0.36)) * 1.35, 0.0, 1.0);
	vec3 col = mix(back_inner.rgb, back_outer.rgb, g);
	if (has_portrait) {
		vec4 pc = texture(portrait, region.xy + UV * region.zw);
		col = mix(col, pc.rgb, pc.a);
	}
	COLOR = vec4(col, m);
}
