class_name CockpitShell
extends RefCounted
## T-325: the fixed part of the cab interior, built around the measured glass (CockpitLayout): floor and engine hump,
## dashboard (extruded side profile) with vents, radio, CB radio and microphone, the instrument pod facing the
## driver (dial face + chrome bezels), A-pillars, header, headliner, doors with armrests and handles, side window
## openings, the back partition, the passenger seat, sun visors and the inner layer of the windshield glass.
## `skin` maps a surface ("dash_top", "liner", "door", "seat") to the material key used (tufted velvet etc.).

const BIG_BEZEL_R: float = 0.0835
const SMALL_BEZEL_R: float = 0.0315


static func _k(skin: Dictionary, key: String) -> String:
	return String(skin.get(key, key))


## Windshield plane: z at height y.
static func zf(lay: Dictionary, y: float) -> float:
	var b: Vector3 = lay["ws_bot"]
	var t: Vector3 = lay["ws_top"]
	if absf(t.y - b.y) < 0.01:
		return b.z
	return b.z + (y - b.y) * (t.z - b.z) / (t.y - b.y)


## Instrument face frame [centre, right, up, normal, size] in model space (the quad faces the eye).
static func face_frame(lay: Dictionary) -> Array:
	var c: Vector3 = lay["cluster_c"]
	var eye: Vector3 = lay["eye"]
	var n: Vector3 = (eye - c)
	n.x = 0.0
	n = n.normalized()
	var right := Vector3.RIGHT
	var up: Vector3 = n.cross(right).normalized()
	return [c, right, up, n, CockpitDials.PHYS]


## Model-space point of a face pixel (CockpitDials layout).
static func face_point(frame: Array, px: Vector2) -> Vector3:
	var c: Vector3 = frame[0]
	var sz: Vector2 = frame[4]
	var uv: Vector2 = CockpitDials.uv(px)
	return c + (frame[1] as Vector3) * (uv.x - 0.5) * sz.x - (frame[2] as Vector3) * (uv.y - 0.5) * sz.y


static func build(mb: CockpitMesh, lay: Dictionary, skin: Dictionary, quality: int) -> void:
	var iw: float = lay["half_w"]
	var fy: float = lay["floor_y"]
	var cy: float = lay["ceil_y"]
	var eye: Vector3 = lay["eye"]
	var wb: Vector3 = lay["ws_bot"]
	var wt: Vector3 = lay["ws_top"]
	var dd: float = lay["dash_depth"]
	var y0: float = wb.y
	var z0: float = wb.z
	var back: float = minf(float(lay["back_z"]), eye.z + 0.80)
	var wsh: float = lay["ws_half"]
	# --- floor, footwell, engine hump
	mb.quad("floor", Vector3(-iw, fy, back), Vector3(iw, fy, back), Vector3(iw, fy, z0 + 0.32), Vector3(-iw, fy, z0 + 0.32))
	mb.quad("floor", Vector3(-iw, fy, z0 + 0.32), Vector3(iw, fy, z0 + 0.32), Vector3(iw, y0 - 0.44, z0 + 0.06),
			Vector3(-iw, y0 - 0.44, z0 + 0.06))
	var lever: Vector3 = lay["lever"]
	var hump := PackedVector2Array([Vector2(z0 + 0.2, fy), Vector2(eye.z + 0.25, fy), Vector2(eye.z + 0.25, fy + 0.30),
			Vector2(eye.z + 0.05, fy + 0.40), Vector2(z0 + 0.45, fy + 0.44), Vector2(z0 + 0.2, fy + 0.40)])
	mb.extrude("floor", hump, lever.x - 0.22, lever.x + 0.20)
	# --- dashboard body (side profile, extruded across the cab) and its top skin
	var prof := PackedVector2Array([Vector2(z0 + 0.005, y0 - 0.02), Vector2(z0 + dd - 0.09, y0 - 0.03),
			Vector2(z0 + dd - 0.02, y0 - 0.06), Vector2(z0 + dd + 0.01, y0 - 0.12), Vector2(z0 + dd - 0.01, y0 - 0.22),
			Vector2(z0 + dd - 0.06, y0 - 0.34), Vector2(z0 + dd - 0.10, y0 - 0.46), Vector2(z0 + 0.06, y0 - 0.46)])
	mb.extrude("dash", prof, -iw, iw)
	mb.patch(_k(skin, "dash_top"), Vector3(-iw, y0 - 0.016, z0 + dd - 0.085), Vector3(iw, y0 - 0.016, z0 + dd - 0.085),
			Vector3(iw, y0 - 0.006, z0 + 0.01), Vector3(-iw, y0 - 0.006, z0 + 0.01), 8, 2, 0.01)
	_dash_details(mb, lay, iw, y0, z0, dd, quality)
	# --- instrument pod
	_cluster(mb, lay, skin)
	# --- header over the windshield and the headliner
	var hz: float = wt.z + 0.10
	mb.quad(_k(skin, "liner"), Vector3(-iw, wt.y - 0.01, wt.z + 0.01), Vector3(iw, wt.y - 0.01, wt.z + 0.01),
			Vector3(iw, cy, hz), Vector3(-iw, cy, hz))
	mb.patch(_k(skin, "liner"), Vector3(-iw, cy, hz), Vector3(iw, cy, hz), Vector3(iw, cy, back), Vector3(-iw, cy, back),
			6, 6, -0.04)
	# --- A-pillars (cover the edge of the glass) with a rounded trim along the inner edge
	var pin: float = minf(wsh - 0.075, iw - 0.09)
	for s in [-1.0, 1.0]:
		var a := Vector3(s * pin, y0 - 0.02, zf(lay, y0 - 0.02) + 0.012)
		var b := Vector3(s * iw, y0 - 0.02, zf(lay, y0 - 0.02) + 0.03)
		var c := Vector3(s * iw, wt.y + 0.01, zf(lay, wt.y + 0.01) + 0.03)
		var d := Vector3(s * pin, wt.y + 0.01, zf(lay, wt.y + 0.01) + 0.012)
		mb.quad("dash_top", a, b, c, d)
		mb.tube("dash_top", PackedVector3Array([a + Vector3(s * 0.012, 0, 0.01), d + Vector3(s * 0.012, 0, 0.01)]),
				PackedFloat32Array([0.016, 0.016]), 6)
		_side_wall(mb, lay, skin, s, iw, fy, cy, back, quality)
	# --- back partition (behind the seats; sleeper cabs have the bunk behind it)
	mb.quad(_k(skin, "liner"), Vector3(iw, fy, back), Vector3(-iw, fy, back), Vector3(-iw, cy, back), Vector3(iw, cy, back))
	_seat(mb, skin, Vector3(float(lay["passenger_x"]), fy, eye.z))
	if not bool(skin.get("curtain", false)):
		for s in [-1.0, 1.0]:                                   # sun visors folded up against the headliner
			var vx: float = s * iw * 0.48
			mb.box("door", Vector3(vx, cy - 0.025, hz + 0.13), Vector3(iw * 0.78, 0.022, 0.2))
	if quality >= 1:
		var ws := PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
		mb.quad("glass", Vector3(-wsh, y0, zf(lay, y0) + 0.008), Vector3(wsh, y0, zf(lay, y0) + 0.008),
				Vector3(wsh, wt.y, zf(lay, wt.y) + 0.008), Vector3(-wsh, wt.y, zf(lay, wt.y) + 0.008), ws)


static func _side_wall(mb: CockpitMesh, lay: Dictionary, skin: Dictionary, s: float, iw: float, fy: float, cy: float,
		back: float, quality: int) -> void:
	var x: float = s * iw
	var sy: Vector2 = lay["side_y"]
	var sz: Vector2 = lay["side_z"]
	var wy0: float = sy.x + 0.03
	var wy1: float = minf(sy.y - 0.03, cy - 0.05)
	var f0: float = maxf(zf(lay, wy0) + 0.07, sz.x + 0.03)
	var f1: float = maxf(zf(lay, wy1) + 0.07, sz.x + 0.03)
	var wz1: float = minf(sz.y - 0.04, back - 0.02)
	var front_lo: float = zf(lay, fy + 0.4) + 0.03
	var door_k: String = _k(skin, "door")
	var liner_k: String = _k(skin, "liner")
	# quads wound so the normal points into the cab (-s on x)
	var P := func(y: float, z: float) -> Vector3: return Vector3(x, y, z)
	_wall(mb, door_k, s, P.call(fy, back), P.call(fy, front_lo), P.call(wy0, minf(zf(lay, wy0) + 0.03, front_lo)), P.call(wy0, back))
	_wall(mb, liner_k, s, P.call(wy1, back), P.call(wy1, zf(lay, wy1) + 0.03), P.call(cy, zf(lay, cy) + 0.03), P.call(cy, back))
	_wall(mb, "dash_top", s, P.call(wy0, f0), P.call(wy0, zf(lay, wy0) + 0.03), P.call(wy1, zf(lay, wy1) + 0.03), P.call(wy1, f1))
	if wz1 < back - 0.01:
		_wall(mb, liner_k, s, P.call(wy0, back), P.call(wy0, wz1), P.call(wy1, wz1), P.call(wy1, back))
	# window frame: rubber seal around the opening, door top trim
	var seal := PackedVector3Array([P.call(wy0, f0), P.call(wy0, wz1), P.call(wy1, wz1), P.call(wy1, f1), P.call(wy0, f0)])
	for i in seal.size():
		seal[i] = seal[i] - Vector3(s * 0.012, 0, 0)
	mb.tube("rubber", seal, PackedFloat32Array([0.012]), 6)
	# door: armrest, chrome handle, window switch, speaker
	var eye: Vector3 = lay["eye"]
	var ar_y: float = fy + 0.66
	mb.box(door_k, Vector3(x - s * 0.045, ar_y, eye.z - 0.12), Vector3(0.09, 0.05, 0.42))
	mb.box("chrome", Vector3(x - s * 0.02, ar_y + 0.12, eye.z - 0.42), Vector3(0.025, 0.03, 0.12))
	mb.box("metal", Vector3(x - s * 0.07, ar_y + 0.03, eye.z - 0.02), Vector3(0.04, 0.015, 0.07))
	if quality >= 1:
		var sp: Vector3 = Vector3(x - s * 0.006, fy + 0.30, eye.z - 0.30)
		var ring := PackedVector3Array()
		for i in 17:
			var a: float = TAU * i / 16.0
			ring.append(sp + Vector3(0, sin(a), cos(a)) * 0.075)
		mb.tube("chrome", ring, PackedFloat32Array([0.006]), 5, true)
		mb.quad("rubber", sp + Vector3(-s * 0.002, -0.07, 0.07), sp + Vector3(-s * 0.002, -0.07, -0.07),
				sp + Vector3(-s * 0.002, 0.07, -0.07), sp + Vector3(-s * 0.002, 0.07, 0.07))


## Wall quad with its normal into the cab (side `s`: +1 = right wall, normal -x).
static func _wall(mb: CockpitMesh, key: String, s: float, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	var n: Vector3 = (b - a).cross(d - a)
	if n.x * s > 0.0:
		mb.quad(key, a, d, c, b)
	else:
		mb.quad(key, a, b, c, d)


static func _seat(mb: CockpitMesh, skin: Dictionary, base: Vector3) -> void:
	var k: String = _k(skin, "seat")
	mb.box(k, base + Vector3(0, 0.44, 0.02), Vector3(0.5, 0.12, 0.48))
	mb.box("metal", base + Vector3(0, 0.2, 0.02), Vector3(0.36, 0.36, 0.36))
	var old: Transform3D = mb.xf
	mb.xf = old * Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-12.0)), base + Vector3(0, 0.82, 0.32))
	mb.box(k, Vector3.ZERO, Vector3(0.5, 0.66, 0.12))
	mb.box(k, Vector3(0, 0.43, 0.0), Vector3(0.28, 0.17, 0.1))
	mb.xf = old


static func _dash_details(mb: CockpitMesh, lay: Dictionary, iw: float, y0: float, z0: float, dd: float, quality: int) -> void:
	var face_z: float = z0 + dd + 0.012
	# defroster slots along the foot of the windshield
	var slots: int = 14 if quality >= 1 else 7
	for k in slots:
		var x: float = lerpf(-iw + 0.12, iw - 0.12, (float(k) + 0.5) / slots)
		mb.box("rubber", Vector3(x, y0 - 0.004, z0 + 0.06), Vector3((2.0 * iw - 0.24) / slots * 0.8, 0.004, 0.035))
	# vents: two in the middle, one at each end (dark box with chrome slats)
	for vx in [-0.16, 0.16, -iw + 0.16, iw - 0.16]:
		var c := Vector3(vx, y0 - 0.13, face_z - 0.004)
		mb.box("rubber", c, Vector3(0.17, 0.07, 0.01))
		if quality >= 1:
			for k in 4:
				mb.box("chrome", c + Vector3(0, -0.024 + k * 0.016, 0.006), Vector3(0.16, 0.004, 0.006))
	# radio (amber display) and switches in the centre stack
	var rc := Vector3(0.0, y0 - 0.25, face_z - 0.03)
	mb.box("metal", rc, Vector3(0.20, 0.06, 0.02))
	mb.box("led_amber", rc + Vector3(-0.03, 0.0, 0.011), Vector3(0.09, 0.02, 0.002))
	for k in 2:
		mb.tube("chrome", PackedVector3Array([rc + Vector3(0.06 + k * 0.025, 0, 0.01), rc + Vector3(0.06 + k * 0.025, 0, 0.022)]),
				PackedFloat32Array([0.008]), 8, false, true)
	for k in 5:
		mb.box("rubber", Vector3(-0.30 + k * 0.035, y0 - 0.21, face_z - 0.02), Vector3(0.022, 0.03, 0.012))
	# CB radio under the dash (truckers' radio) with the microphone hanging from its hook
	var cb := Vector3(-0.22, y0 - 0.5, z0 + dd - 0.16)
	mb.box("metal", cb, Vector3(0.18, 0.05, 0.16))
	mb.box("led_amber", cb + Vector3(0.03, 0.0, 0.081), Vector3(0.06, 0.015, 0.002))
	mb.tube("chrome", PackedVector3Array([cb + Vector3(-0.06, 0, 0.08), cb + Vector3(-0.06, 0, 0.095)]),
			PackedFloat32Array([0.01]), 8, false, true)
	var mic: Vector3 = cb + Vector3(0.14, -0.04, 0.09)
	mb.ellipsoid("rubber", mic, Vector3(0.022, 0.035, 0.014), 6, 10)
	var cord := PackedVector3Array()
	for i in 13:
		var t: float = float(i) / 12.0
		cord.append(cb.lerp(mic, t) + Vector3(sin(t * 18.0) * 0.006, -sin(t * PI) * 0.05, cos(t * 18.0) * 0.006))
	mb.tube("rubber", cord, PackedFloat32Array([0.003]), 4)


static func _cluster(mb: CockpitMesh, lay: Dictionary, skin: Dictionary) -> void:
	var fr: Array = face_frame(lay)
	var c: Vector3 = fr[0]
	var r: Vector3 = fr[1]
	var u: Vector3 = fr[2]
	var n: Vector3 = fr[3]
	var sz: Vector2 = fr[4]
	var hw: float = sz.x * 0.5
	var hh: float = sz.y * 0.5
	var tl: Vector3 = c - r * hw + u * hh
	var tr: Vector3 = c + r * hw + u * hh
	var br: Vector3 = c + r * hw - u * hh
	var bl: Vector3 = c - r * hw - u * hh
	mb.quad("cluster", bl, br, tr, tl, PackedVector2Array([Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]))
	# pod: back shell, hood over the face (keeps the sun off), cheeks
	var depth: float = 0.07
	var k: String = _k(skin, "dash_top")
	mb.quad(k, tl + u * 0.012 - r * 0.03, tr + u * 0.012 + r * 0.03, tr + u * 0.012 + r * 0.03 + n * 0.09,
			tl + u * 0.012 - r * 0.03 + n * 0.09)
	var old_xf: Transform3D = mb.xf                       # the back shell follows the tilt of the face
	mb.xf = old_xf * Transform3D(Basis(r, u, n), c)
	mb.box(k, Vector3(0.0, -0.01, -(depth * 0.5 + 0.004)), Vector3(sz.x + 0.05, sz.y + 0.03, depth))
	mb.xf = old_xf
	for s in [-1.0, 1.0]:
		var e0: Vector3 = c + r * s * (hw + 0.03)
		mb.quad(k, e0 + u * (hh + 0.012), e0 + u * (hh + 0.012) + n * 0.09, e0 - u * hh + n * 0.02, e0 - u * hh)
	# chrome bezels around the dials (just in front of the face)
	for d in [[CockpitDials.SPEED_C, BIG_BEZEL_R], [CockpitDials.TACHO_C, BIG_BEZEL_R], [CockpitDials.FUEL_C, SMALL_BEZEL_R],
			[CockpitDials.TEMP_C, SMALL_BEZEL_R], [CockpitDials.TURBO_C, SMALL_BEZEL_R], [CockpitDials.AIR_C, SMALL_BEZEL_R]]:
		var cc: Vector3 = face_point(fr, d[0]) + n * 0.004
		var rad: float = d[1]
		var ring := PackedVector3Array()
		var segs: int = 36 if rad > 0.05 else 22
		for i in segs:
			var a: float = TAU * i / segs
			ring.append(cc + (r * cos(a) + u * sin(a)) * rad)
		mb.tube("chrome", ring, PackedFloat32Array([0.0045 if rad > 0.05 else 0.003]), 6, true, false, 1.0, n)
