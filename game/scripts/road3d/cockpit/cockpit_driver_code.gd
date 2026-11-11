class_name CockpitDriverCode
extends RefCounted
## T-325 code-made steering wheel and gloved hand: used only when the T-348 model files are missing
## (hand_t348.glb / wheel_t348.glb). Split out of CockpitDriver (T-351). Same frames as CockpitDriver: the wheel in
## its own space (z towards the driver), the hand in the GRIP frame (x along the rim, y out, z towards the driver).


static func wheel(mb: CockpitMesh, lay: Dictionary, deco: Dictionary, look: CockpitLook, sides: int) -> void:
	var r: float = lay["wheel_r"]
	var rim := PackedVector3Array()
	for i in 48:
		var a: float = TAU * i / 48.0
		rim.append(Vector3(sin(a), cos(a), 0.0) * r)
	var tufted: bool = String(deco.get("interior", "")) == "interior_tufted"
	mb.tube("wheel", rim, PackedFloat32Array([CockpitDriver.RIM_R * (1.25 if tufted else 1.0)]), sides, true,
			false, 1.0, Vector3(0, 0, 1))
	(look.mat("wheel") as ShaderMaterial).set_shader_parameter("stitch_u", -1.0 if tufted else CockpitDriver.RIM_R * 0.9)
	# T-348 (reference cabs): two wide button bars at a quarter to three, a slim lower spoke, a big padded hub
	for sd in [-1.0, 1.0]:
		var a: float = deg_to_rad(97.0) * sd
		var tip := Vector3(sin(a), cos(a), 0.0) * (r - 0.012)
		var root := Vector3(sd * 0.075, -0.014, -0.028)
		var dvec: Vector3 = tip - root
		var dn: Vector3 = dvec.normalized()
		var old: Transform3D = mb.xf
		mb.xf = old * Transform3D(Basis(dn, Vector3(0, 0, 1).cross(dn), Vector3(0, 0, 1)), (root + tip) * 0.5)
		mb.box("dash", Vector3.ZERO, Vector3(dvec.length(), 0.056, 0.022))
		mb.xf = old
		var bc: Vector3 = root.lerp(tip, 0.42) + Vector3(0, 0, 0.0115)
		var uv: Array = CockpitAtlas.uv("wheel_btn_l" if sd < 0.0 else "wheel_btn_r")
		var h: float = 0.021
		mb.quad("atlas", bc + Vector3(-h, -h, 0), bc + Vector3(h, -h, 0), bc + Vector3(h, h, 0), bc + Vector3(-h, h, 0),
				PackedVector2Array([uv[0], uv[1], uv[2], uv[3]]))
	var low := Vector3(0.0, -1.0, 0.0) * (r - 0.01)
	mb.tube("rubber", PackedVector3Array([Vector3(0, -0.05, -0.04), low * 0.6 + Vector3(0, 0, -0.03), low]),
			PackedFloat32Array([0.02, 0.015, 0.013]), 6, false, false, 0.45, Vector3(0, 0, 1))
	# hub / horn pad (airbag-sized) with a ring and emblem
	mb.ellipsoid("rubber", Vector3(0, -0.012, -0.03), Vector3(0.095, 0.08, 0.042), 7, 16)
	var ring := PackedVector3Array()
	for i in 24:
		var aa: float = TAU * i / 24.0
		ring.append(Vector3(cos(aa) * 0.05, sin(aa) * 0.042 - 0.01, 0.006))
	mb.tube("trim", ring, PackedFloat32Array([0.004]), 5, true, false, 1.0, Vector3(0, 0, 1))
	mb.ellipsoid("gold" if not deco.is_empty() and String(deco.get("interior", "")) != "" else "chrome",
			Vector3(0, -0.01, 0.009), Vector3(0.022, 0.022, 0.006), 4, 10)


## Gloved hand in the grip frame: x = along the rim towards 12 o'clock, y = out from the wheel centre,
## z = towards the driver. Fingers wrap around the rim from the outside to the inside.
static func hand(mb: CockpitMesh, sides: int, wrist: Vector3) -> void:
	var R: float = CockpitDriver.RIM_R + 0.0115
	var fs: int = maxi(sides - 3, 5)
	var fingers: Array = [[0.026, 0.0088, -150.0], [0.009, 0.0092, -160.0], [-0.009, 0.0088, -150.0], [-0.026, 0.0076, -125.0]]
	for f in fingers:
		var t: float = f[0]
		var fr: float = f[1]
		var end: float = f[2]
		var pts := PackedVector3Array()
		var rr := PackedFloat32Array()
		for deg in [52.0, 18.0, -30.0, -80.0, end]:
			var a: float = deg_to_rad(deg)
			pts.append(Vector3(t, cos(a) * R, sin(a) * R))
			rr.append(fr * (1.0 if deg > -60.0 else 0.88))
		mb.tube("glove", pts, rr, fs, false, true, 1.0, Vector3.RIGHT)
	# back of the hand (from the wrist to the knuckles): broad and flat
	var k := Vector3(0.0, cos(deg_to_rad(55.0)) * (R + 0.004), sin(deg_to_rad(55.0)) * (R + 0.004))
	mb.tube("glove", PackedVector3Array([wrist, wrist.lerp(k, 0.55) + Vector3(0, 0.004, 0.004), k]),
			PackedFloat32Array([0.029, 0.037, 0.036]), sides, false, true, 0.42, Vector3.RIGHT)
	# palm under it (inner side of the rim)
	mb.ellipsoid("glove", Vector3(0.0, -0.012, 0.035), Vector3(0.038, 0.022, 0.03), 5, 10)
	# thumb along the near face of the rim, towards 12 o'clock and around to the inside
	mb.tube("glove", PackedVector3Array([Vector3(0.03, -0.035, 0.06), Vector3(0.045, -0.012, 0.035),
			Vector3(0.052, -0.022, 0.016), Vector3(0.05, -0.03, -0.002)]),
			PackedFloat32Array([0.012, 0.0105, 0.0095, 0.0085]), fs, false, true)
	# knuckles: a soft bump at the base of each finger (reads as a hand, not a mitten)
	for f in fingers:
		var a: float = deg_to_rad(50.0)
		mb.ellipsoid("glove", Vector3(float(f[0]), cos(a) * (R + 0.006), sin(a) * (R + 0.006)),
				Vector3(0.0105, 0.009, 0.0095), 4, 8)
