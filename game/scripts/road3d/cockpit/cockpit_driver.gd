class_name CockpitDriver
extends Node3D
## T-325: the driver's part of the cab that moves: steering wheel (turns with the real steering), both hands in white
## cotton driving gloves gripping the rim at ten-to-two, jacket sleeves (forearm + upper arm that follow the hands),
## the steering column and the gear lever (the left hand goes to it on every gear change: right-hand drive).
## Built in the truck model space (child of the CockpitView root).

const RIM_R: float = 0.019
const GRIP_DEG: float = 62.0              # clock angle of each hand from 12 o'clock (ten-to-two)
## Wrist point in the grip frame (t towards 12 o'clock, a radial out, b towards the driver), metres.
const WRIST_CODE := Vector3(0.0, -0.05, 0.07)
## T-348: hand from Marco's model (blender/scripts/build_t348_hands.py) and wheel from the AI model he supplied
## (build_t348_wheel.py). Without the files the T-325 code hand / wheel are used.
const HAND_GLB := "res://assets/vehicles/dekotora/interior/hand_t348.glb"
const WHEEL_GLB := "res://assets/vehicles/dekotora/interior/wheel_t348.glb"
const WHEEL_STITCH_U: float = 0.149        # rim UV (metres around the tube) of the stitch line, inner side
var WRIST: Vector3 = WRIST_CODE
var model_hand: bool = false
var model_wheel: bool = false

var lay: Dictionary
var deco: Dictionary = {}
var look: CockpitLook
var wheel: Node3D                         # rotates about its local +Z (towards the driver)
var hands: Array[MeshInstance3D] = []     # 0 left, 1 right
var forearms: Array[MeshInstance3D] = []
var uppers: Array[MeshInstance3D] = []
var _wheel_base: Basis
var _grip_local: Array[Transform3D] = []  # hand pose in wheel space
var _elbow_rest: Array[Vector3] = []
var _wrist_rest: Array[Vector3] = []
var knob_xf: Transform3D
var tris: int = 0


func build(lay_: Dictionary, look_: CockpitLook, deco_: Dictionary, quality: int) -> void:
	lay = lay_
	look = look_
	deco = deco_
	var tilt: float = deg_to_rad(float(lay["wheel_tilt_deg"]))
	var w := Vector3(0.0, cos(tilt), sin(tilt))            # wheel normal, up and back to the driver
	var v := Vector3(0.0, sin(tilt), -cos(tilt))           # 12 o'clock direction in the wheel plane
	_wheel_base = Basis(Vector3.RIGHT, v, w)
	wheel = Node3D.new()
	wheel.name = "SteeringWheel"
	wheel.transform = Transform3D(_wheel_base, lay["wheel_c"])
	add_child(wheel)
	var sides: int = 10 if quality >= 1 else 7
	var mb := CockpitMesh.new()
	var wsurf: Array = CockpitKit.load_single(WHEEL_GLB)
	if not wsurf.is_empty():
		model_wheel = true
		CockpitKit.place_single(mb, wsurf, Transform3D.IDENTITY)
		var tufted_w: bool = String(deco.get("interior", "")) == "interior_tufted"
		(look.mat("wheel") as ShaderMaterial).set_shader_parameter("stitch_u", -1.0 if tufted_w else WHEEL_STITCH_U)
		if String(deco.get("interior", "")) != "":               # decorated cab: gold emblem on the horn pad
			mb.ellipsoid("gold", Vector3(0, 0.0, 0.03), Vector3(0.02, 0.02, 0.006), 4, 10)
	else:
		_build_wheel(mb, sides)
	_add_mesh(wheel, mb, "WheelMesh")
	# column (fixed) from the hub down into the dash
	var col := CockpitMesh.new()
	var c: Vector3 = lay["wheel_c"]
	col.tube("rubber", PackedVector3Array([c - w * 0.03, c - w * 0.30, c - w * 0.42 - Vector3(0, 0.02, 0)]),
			PackedFloat32Array([0.035, 0.042, 0.06]), sides)
	col.box("rubber", c - w * 0.09 + Vector3(0.07, 0, 0), Vector3(0.09, 0.015, 0.02))   # wiper / turn-signal stalk
	col.box("rubber", c - w * 0.09 - Vector3(0.07, 0, 0), Vector3(0.09, 0.015, 0.02))
	_lever(col, sides)
	_add_mesh(self, col, "ColumnMesh")
	# hands, forearms, upper arms
	var hsurf: Array = CockpitKit.load_single(HAND_GLB)
	if not hsurf.is_empty():
		model_hand = true
		var hi: Dictionary = CockpitKit.info_of(HAND_GLB)
		var wr: Array = hi.get("wrist", [0.0, -0.05, 0.07])
		WRIST = Vector3(float(wr[0]), float(wr[1]), float(wr[2]))
	for i in 2:
		var phi: float = deg_to_rad(GRIP_DEG) * (-1.0 if i == 0 else 1.0)
		var rad := Vector3(sin(phi), cos(phi), 0.0)
		var e1: Vector3 = rad.cross(Vector3(0, 0, 1))
		var g := Transform3D(Basis(e1, rad, Vector3(0, 0, 1)), rad * float(lay["wheel_r"]))
		_grip_local.append(g)
		var hb := CockpitMesh.new()
		if model_hand:                                           # a right hand: mirrored for the left
			CockpitKit.place_single(hb, hsurf, Transform3D(Basis.from_scale(Vector3(-1.0 if i == 0 else 1.0, 1.0, 1.0)), Vector3.ZERO))
		else:
			hb.xf = Transform3D(Basis.from_scale(Vector3(1.0 if i == 0 else -1.0, 1.0, 1.0)), Vector3.ZERO)
			_build_hand(hb, sides)
		var h: MeshInstance3D = _add_mesh(self, hb, "Hand%d" % i)
		hands.append(h)
		var fa := CockpitMesh.new()
		fa.tube("sleeve", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 0, 0.55), Vector3(0, 0, 1.0)]),
				PackedFloat32Array([0.05, 0.045, 0.038]), sides)
		fa.tube("glove", PackedVector3Array([Vector3(0, 0, 0.97), Vector3(0, 0, 1.06)]), PackedFloat32Array([0.04, 0.036]), sides)
		forearms.append(_add_mesh(self, fa, "Forearm%d" % i))
		var ua := CockpitMesh.new()
		ua.tube("sleeve", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 0, 1.0)]), PackedFloat32Array([0.065, 0.055]), sides)
		uppers.append(_add_mesh(self, ua, "Upper%d" % i))
		var eye: Vector3 = lay["eye"]
		var s: float = -1.0 if i == 0 else 1.0
		_elbow_rest.append(Vector3(float((lay["wheel_c"] as Vector3).x) + s * 0.30, eye.y - 0.66, eye.z - 0.16))
		_wrist_rest.append(Vector3.ZERO)
	update_pose(0.0, 0.0)
	for i in 2:
		_wrist_rest[i] = wrist_point(i)


func _add_mesh(parent: Node3D, mb: CockpitMesh, nm: String) -> MeshInstance3D:
	var res: Array = mb.commit()
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = res[0]
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var keys: Array = res[1]
	for s in keys.size():
		mi.set_surface_override_material(s, look.mat(String(keys[s])))
	parent.add_child(mi)
	tris += mb.tris
	return mi


func _build_wheel(mb: CockpitMesh, sides: int) -> void:
	var r: float = lay["wheel_r"]
	var rim := PackedVector3Array()
	for i in 48:
		var a: float = TAU * i / 48.0
		rim.append(Vector3(sin(a), cos(a), 0.0) * r)
	var tufted: bool = String(deco.get("interior", "")) == "interior_tufted"
	mb.tube("wheel", rim, PackedFloat32Array([RIM_R * (1.25 if tufted else 1.0)]), sides, true,
			false, 1.0, Vector3(0, 0, 1))
	(look.mat("wheel") as ShaderMaterial).set_shader_parameter("stitch_u", -1.0 if tufted else RIM_R * 0.9)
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
func _build_hand(mb: CockpitMesh, sides: int) -> void:
	var R: float = RIM_R + 0.0115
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
	mb.tube("glove", PackedVector3Array([WRIST, WRIST.lerp(k, 0.55) + Vector3(0, 0.004, 0.004), k]),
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


func _lever(mb: CockpitMesh, sides: int) -> void:
	var base: Vector3 = lay["lever"] - Vector3(0, 0.62, -0.10)
	var top: Vector3 = lay["lever"]
	mb.tube("rubber", PackedVector3Array([base, base.lerp(top, 0.5) + Vector3(0, 0, 0.02), top]),
			PackedFloat32Array([0.04, 0.014, 0.012]), sides)
	mb.ellipsoid("rubber", base + Vector3(0, 0.03, 0), Vector3(0.07, 0.04, 0.07), 5, 10)   # rubber boot
	var deco_on: bool = String(deco.get("interior", "")) != ""
	if deco_on:                                                     # crystal shift knob (dekotora classic)
		mb.crystal("crystal", top + Vector3(0, 0.035, 0), 0.034, 0.045, 0.03, 8)
	else:
		mb.ellipsoid("rubber", top + Vector3(0, 0.03, 0), Vector3(0.034, 0.03, 0.034), 6, 12)
	knob_xf = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-70.0)) * Basis(Vector3.UP, deg_to_rad(90.0)),
			top + Vector3(0, 0.05, 0.02))


## Wheel angle (rad, > 0 = right) and how much the left hand is on the gear knob (0..1).
func update_pose(angle: float, shift: float) -> void:
	if wheel == null:
		return
	wheel.basis = _wheel_base * Basis(Vector3(0, 0, 1), -angle)
	for i in 2:
		var g: Transform3D = wheel.transform * _grip_local[i]
		if i == 0 and shift > 0.0:
			var k: Transform3D = knob_xf
			var e: float = smoothstep(0.0, 1.0, shift)
			var q: Quaternion = g.basis.get_rotation_quaternion().slerp(k.basis.get_rotation_quaternion(), e)
			var mid: Vector3 = g.origin.lerp(k.origin, e) + Vector3(0, 0.06 * sin(PI * e), 0)
			g = Transform3D(Basis(q), mid)
		hands[i].transform = g
		var wr: Vector3 = g * WRIST
		var elbow: Vector3 = _elbow_rest[i]
		if _wrist_rest.size() > i and _wrist_rest[i] != Vector3.ZERO:
			elbow += (wr - _wrist_rest[i]) * 0.35
		_segment(forearms[i], elbow, wr)
		var s: float = -1.0 if i == 0 else 1.0
		var shoulder: Vector3 = lay["shoulder_l" if i == 0 else "shoulder_r"]
		_segment(uppers[i], shoulder + Vector3(s * 0.02, 0, 0), elbow)


func wrist_point(i: int) -> Vector3:
	return hands[i].transform * WRIST


## Places a unit tube (0..1 on +Z) from a to b.
static func _segment(mi: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var d: Vector3 = b - a
	var l: float = d.length()
	if l < 0.001:
		return
	var z: Vector3 = d / l
	var x: Vector3 = Vector3.UP.cross(z)
	if x.length() < 0.01:
		x = Vector3.RIGHT
	x = x.normalized()
	var y: Vector3 = z.cross(x)
	mi.transform = Transform3D(Basis(x, y, z * l), a)
