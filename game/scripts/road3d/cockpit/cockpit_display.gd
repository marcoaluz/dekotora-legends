class_name CockpitDisplay
extends RefCounted
## T-391: the game's own readouts on the instrument clusters (speed and gear), drawn by ONE small shader on flat quads:
## no texture, no SubViewport, no Label3D (works without a screen and costs one draw call per readout). Three looks:
##   ARC  = digital round gauge (track + lit arc up to the value + the number in 7 segments),
##   DIAL = analogue dial (ticks, red zone, needle, small digital speed in the lower half),
##   BOX  = one character (the gear: 1..9, "n" neutral, "r" reverse).
## The light of the readouts comes from the game (unshaded, a bit brighter with the dash lights on); the emission maps of
## the Meshy models were dropped in T-390. The painted readouts of the Meshy clusters (invented "65 / 12", painted
## needles) are covered by these quads: positions measured on the .glb by tools_dev/probe_t391_cluster.gd.

const ARC := 0
const DIAL := 1
const BOX := 2
const GEAR_N := 0
const GEAR_BLANK := -1
const GEAR_R := 10

## Readouts of each Meshy cluster, in the space of its .glb (metres, face towards +Z): [look, what, centre, normal,
## size (diameter or w x h)]. `what` = "speed" | "rpm" | "gear".
const LAYOUTS: Dictionary = {
	"digital": [
		[ARC, "speed", Vector3(-0.0911, 0.0075, 0.0657), Vector3(0.0293, 0.0760, 0.9967), Vector2(0.102, 0.102)],
		[ARC, "rpm", Vector3(0.1002, 0.0076, 0.0659), Vector3(0.0421, 0.0651, 0.9970), Vector2(0.102, 0.102)],
		[BOX, "gear", Vector3(-0.0026, -0.0174, 0.0721), Vector3(0.0061, 0.0299, 0.9995), Vector2(0.050, 0.027)],
	],
	"hybrid": [
		[DIAL, "speed", Vector3(-0.1450, -0.0030, 0.0402), Vector3(0.0, 0.0, 1.0), Vector2(0.134, 0.134)],
		[DIAL, "rpm", Vector3(0.1413, -0.0040, 0.0400), Vector3(0.0, 0.0, 1.0), Vector2(0.134, 0.134)],
		[BOX, "gear", Vector3(-0.0011, -0.0439, 0.0373), Vector3(0.0, 0.0, 1.0), Vector2(0.025, 0.025)],
	],
}
const LIFT_M: float = 0.0016               # quads just in front of the painted face

const SHADER := """
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, depth_draw_opaque;
uniform int mode = 0;
uniform float value01 = 0.0;
uniform float red01 = 2.0;
uniform int num = -1;
uniform int ch = -1;
uniform float ticks = 7.0;
uniform float lit = 0.8;
uniform float ghost = 0.07;                 // unlit segments (LCD ghost): faint, or the digits read as "88"
uniform float aspect = 1.0;
uniform vec3 col_a : source_color = vec3(0.2, 0.85, 1.0);
uniform vec3 col_b : source_color = vec3(0.62, 0.35, 1.0);
uniform vec3 face : source_color = vec3(0.025, 0.03, 0.045);

const float SWEEP = 4.71238898;            // 270 degrees
const float START = -2.35619449;           // -135 degrees from 12 o'clock

int seg_mask(int d) {
	if (d == 0) { return 63; }
	if (d == 1) { return 6; }
	if (d == 2) { return 91; }
	if (d == 3) { return 79; }
	if (d == 4) { return 102; }
	if (d == 5) { return 109; }
	if (d == 6) { return 125; }
	if (d == 7) { return 7; }
	if (d == 8) { return 127; }
	if (d == 9) { return 111; }
	if (d == 20) { return 84; }            // n
	if (d == 21) { return 80; }            // r
	return 0;
}

// 7 segments in a cell p (0..1, y up). Returns 1 on a lit segment, `ghost` on an unlit one, 0 outside.
float seven(vec2 p, int d) {
	if (p.x < 0.0 || p.x > 1.0 || p.y < 0.0 || p.y > 1.0) { return 0.0; }
	int m = seg_mask(d);
	float t = 0.15;
	float h = 0.5 * t;
	float best = 0.0;
	// a, b, c, d, e, f, g
	vec4 r[7] = vec4[7](vec4(t, 1.0 - t, 1.0 - h, 1.0), vec4(1.0 - t, 1.0, 0.5, 1.0 - h), vec4(1.0 - t, 1.0, h, 0.5),
			vec4(t, 1.0 - t, 0.0, t), vec4(0.0, t, h, 0.5), vec4(0.0, t, 0.5, 1.0 - h), vec4(t, 1.0 - t, 0.5 - h, 0.5 + h));
	for (int i = 0; i < 7; i++) {
		vec4 q = r[i];
		if (p.x >= q.x && p.x <= q.y && p.y >= q.z && p.y <= q.w) {
			best = max(best, ((m >> i) & 1) == 1 ? 1.0 : ghost);
		}
	}
	return best;
}

// Number n (0..999), right aligned in 3 cells inside rect (x0, y0, w, h).
float number(vec2 p, vec4 rc, int n) {
	if (n < 0) { return 0.0; }
	vec2 q = (p - rc.xy) / rc.zw;
	if (q.x < 0.0 || q.x > 1.0 || q.y < 0.0 || q.y > 1.0) { return 0.0; }
	int cell = clamp(int(floor(q.x * 3.0)), 0, 2);
	vec2 c = vec2(fract(q.x * 3.0) * 1.3 - 0.15, q.y);
	int place = 2 - cell;
	int dv = place == 0 ? 1 : (place == 1 ? 10 : 100);
	if (place > 0 && n < dv) { return 0.0; }
	return seven(c, (n / dv) % 10);
}

void fragment() {
	vec2 p = (UV - 0.5) * vec2(aspect, 1.0) * vec2(1.0, -1.0);   // centred, y up
	vec3 col = face;
	float on = 0.0;
	if (mode == 2) {
		vec2 hb = vec2(aspect * 0.5, 0.5);
		vec2 e = abs(p) - (hb - 0.06);
		float edge = max(e.x, e.y);
		if (edge > 0.06) { discard; }
		col = edge > 0.0 ? col_a * 0.5 : face;
		int d = ch == 0 ? 20 : (ch == 10 ? 21 : ch);
		float s = ch >= 0 ? seven((p - vec2(-0.25, -0.36)) / vec2(0.5, 0.72), d) : 0.0;
		col = mix(col, col_a, s);
	} else {
		float rr = length(p);
		if (rr > 0.5) { discard; }
		float a = atan(p.x, p.y);
		float k = (a - START) / SWEEP;
		bool in_sweep = k >= 0.0 && k <= 1.0;
		if (mode == 0) {
			bool band = rr > 0.37 && rr < 0.46;
			if (band && in_sweep) {
				vec3 lc = mix(col_a, col_b, k);
				if (k >= red01) { lc = vec3(1.0, 0.18, 0.2); }
				col = k <= value01 ? lc : lc * 0.16;
			}
			if (rr > 0.475) { col = col_a * 0.28; }
			float s = number(p, vec4(-0.3, -0.16, 0.6, 0.32), num);
			col = mix(col, vec3(0.92, 0.97, 1.0), s);
		} else {
			if (in_sweep && rr > 0.395 && rr < 0.47) {
				float kk = k * ticks;
				float f = abs(fract(kk + 0.5) - 0.5) / ticks * SWEEP * rr;
				float fm = abs(fract(kk * 2.0 + 0.5) - 0.5) / (ticks * 2.0) * SWEEP * rr;
				if (f < 0.012) { col = vec3(0.93); }
				else if (fm < 0.007 && rr > 0.43) { col = vec3(0.75); }
			}
			if (in_sweep && k >= red01 && rr > 0.465 && rr < 0.49) { col = vec3(0.9, 0.12, 0.1); }
			if (rr > 0.49) { col = vec3(0.55); }
			float s = number(p, vec4(-0.17, -0.34, 0.34, 0.15), num);
			col = mix(col, col_a, s);
			float na = START + SWEEP * clamp(value01, 0.0, 1.0);
			vec2 nd = vec2(sin(na), cos(na));
			float along = dot(p, nd);
			float side = abs(p.x * nd.y - p.y * nd.x);
			if (along > -0.06 && along < 0.43 && side < 0.016 - along * 0.02) { col = vec3(1.0, 0.32, 0.08); }
			if (rr < 0.05) { col = vec3(0.12); }
		}
	}
	ALBEDO = col * lit;
}
"""

## One Shader per cab (CockpitParts keeps it; a static cache of Resources leaks at exit, see CockpitLook).
static func new_shader() -> Shader:
	var sh := Shader.new()
	sh.code = SHADER
	return sh


## A readout quad (MeshInstance3D) at `centre` facing `normal` (+Y kept up), `size` in metres. Its material is unique
## (each readout has its own value).
static func make(sh: Shader, look: int, what: String, centre: Vector3, normal: Vector3, size: Vector2) -> MeshInstance3D:
	var n: Vector3 = normal.normalized()
	var right: Vector3 = Vector3.UP.cross(n).normalized()
	if right.length() < 0.5:
		right = Vector3.RIGHT
	var up: Vector3 = n.cross(right).normalized()
	var qm := QuadMesh.new()
	qm.size = size
	var mi := MeshInstance3D.new()
	mi.name = "Readout_" + what
	mi.mesh = qm
	mi.transform = Transform3D(Basis(right, up, n), centre + n * LIFT_M)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("mode", look)
	m.set_shader_parameter("value01", 0.0)
	m.set_shader_parameter("red01", 2.0)
	m.set_shader_parameter("num", -1)
	m.set_shader_parameter("ch", -1)
	m.set_shader_parameter("aspect", size.x / maxf(size.y, 0.001))
	if what == "rpm":
		m.set_shader_parameter("ticks", 5.0)
		m.set_shader_parameter("col_a", Color(0.25, 0.8, 1.0))
	elif what == "speed":
		m.set_shader_parameter("ticks", 7.0)
	mi.material_override = m
	mi.set_meta("what", what)
	mi.set_meta("look", look)
	return mi


## Gear shown on a readout: 1..9 as is, neutral (0 or less while stopped) "n", reverse "r".
static func gear_char(gear: int, kmh: float) -> int:
	if gear < 0:
		return GEAR_R
	if gear == 0 or (gear == 1 and kmh < 0.5):
		return GEAR_N
	return clampi(gear, 1, 9)


## Feeds a readout. `rpm01` = rpm / tacho max, `red01` = redline / tacho max.
static func feed(mi: MeshInstance3D, kmh: float, gear: int, rpm: float, rpm01: float, red01: float, lights: bool) -> void:
	var m: ShaderMaterial = mi.material_override as ShaderMaterial
	if m == null:
		return
	var what: String = String(mi.get_meta("what", ""))
	var look: int = int(mi.get_meta("look", BOX))
	m.set_shader_parameter("lit", 1.0 if lights else 0.82)
	match what:
		"speed":
			m.set_shader_parameter("value01", clampf(kmh / CockpitMotion.SPEEDO_MAX_KMH, 0.0, 1.0))
			m.set_shader_parameter("num", int(roundf(clampf(kmh, 0.0, 999.0))))
		"rpm":
			m.set_shader_parameter("value01", clampf(rpm01, 0.0, 1.0))
			m.set_shader_parameter("red01", red01)
			m.set_shader_parameter("num", int(roundf(clampf(rpm, 0.0, 9999.0) / 100.0)) if look == ARC else -1)   # x100 r/min
		"gear":
			m.set_shader_parameter("ch", gear_char(gear, kmh))


## What a readout shows now (tests): {"value01", "num", "ch"}.
static func shown(mi: MeshInstance3D) -> Dictionary:
	var m: ShaderMaterial = mi.material_override as ShaderMaterial
	if m == null:
		return {}
	return {"value01": float(m.get_shader_parameter("value01")), "num": int(m.get_shader_parameter("num")),
		"ch": int(m.get_shader_parameter("ch"))}
