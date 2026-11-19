// T-479: the shine that travels over an N2 boss frame (a diagonal light band), stronger on the bright metal. `sweep` is
// set by BossPortrait from BossPortraitFx.shine(t); below -0.5 = no shine (also "Reduzir efeitos").
shader_type canvas_item;

uniform float sweep = -1.0;
uniform float strength = 0.5;
uniform float width = 0.09;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (sweep > -0.5) {
		float k = (UV.x + UV.y) * 0.5;
		float b = 1.0 - smoothstep(0.0, width, abs(k - sweep));
		float lum = dot(c.rgb, vec3(0.299, 0.587, 0.114));
		c.rgb += vec3(b * strength * (0.25 + lum));
	}
	COLOR = c * COLOR;
}
