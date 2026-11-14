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
## T-351: arm. The forearm leaves the glove along the glove's own forearm (sleeve end over the cut cuff of the model)
## and the elbow comes from a two-bone reach from the shoulder (it bends and follows the wheel, never stretches off).
const FORE_LEN_M: float = 0.28            # elbow to wrist
const SLEEVE_IN_M: float = 0.015          # the sleeve starts this far up the glove cuff from the wrist (cuff shows)
const ROLL_MAX_DEG: float = 30.0          # the hand turns about the rim at most this much towards the arm (more and
                                          # the back of the hand stops facing the driver)
const ELBOW_AIM := Vector3(-0.05, -0.24, -0.30)   # natural elbow from the shoulder (right side; x mirrored): low, in
## T-348: hand from Marco's model (blender/scripts/build_t348_hands.py) and wheel from the AI model he supplied
## (build_t348_wheel.py). Without the files the T-325 code hand / wheel are used.
const HAND_GLB := "res://assets/vehicles/dekotora/interior/hand_t348.glb"
const WHEEL_GLB := "res://assets/vehicles/dekotora/interior/wheel_t348.glb"
var WRIST: Vector3 = WRIST_CODE
var FORE_DIR: Vector3 = Vector3(0.0, -0.58, 0.81)   # wrist -> elbow in the grip frame (of the right hand)
var cuff_r: float = 0.03
var model_hand: bool = false
var model_wheel: bool = false
var part_wheel: String = ""               # T-391: installed steering wheel part (InteriorParts), "" = wheel_t348
var rim_tube: float = RIM_R               # radius of the rim tube the hands hold (round)

var lay: Dictionary
var deco: Dictionary = {}
var look: CockpitLook
var wheel: Node3D                         # rotates about its local +Z (towards the driver)
var hands: Array[MeshInstance3D] = []     # 0 left, 1 right
var forearms: Array[MeshInstance3D] = []
var uppers: Array[MeshInstance3D] = []
var _wheel_base: Basis
var _grip_local: Array[Transform3D] = []  # hand pose in wheel space
var _upper_len: Array[float] = []        # shoulder to elbow, per hand (from the rest pose)
var _pole: Array[Vector3] = []            # where the elbow points (model space), per hand
var roll_deg: Array[float] = []           # T-351: hand turn about the rim towards the arm (0 left, 1 right)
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
	var pw: String = String(deco.get("wheel", ""))
	var pmd: Array = CockpitParts.load_model(pw, quality) if InteriorParts.has_model(pw) else []
	var wsurf: Array = CockpitKit.load_single(WHEEL_GLB) if pmd.is_empty() else []
	if not pmd.is_empty():
		# T-391: the wheel part (Meshy, steer_t390) on the same rim the gloves hold: its outer edge = WHEEL_R + tube
		part_wheel = pw
		rim_tube = float(CockpitKit.info_of(WHEEL_GLB).get("tube_r", 0.021))
		var ws: float = CockpitFit.wheel_scale(CockpitFit.box_of(InteriorParts.info(pw)), float(lay["wheel_r"]), rim_tube)
		var wm := MeshInstance3D.new()
		wm.name = "WheelMesh"
		wm.mesh = pmd[0]
		wm.transform = Transform3D(Basis.from_scale(Vector3.ONE * ws), Vector3.ZERO)
		wm.material_override = look.textured("part_" + InteriorParts.model_id(pw), pmd[1], float(pmd[2]))
		wm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wm.set_meta("part", pw)
		wheel.add_child(wm)
		tris += CockpitParts.mesh_tris(pmd[0])
	elif not wsurf.is_empty():
		model_wheel = true
		# T-351: the model's own rim came out as a flat band (6.6 x 1.5 cm, tilted) and the gloves could not hold it
		# (fingers through it, hand floating over it): its centre (hub, bar, buttons) stays and the rim is a round
		# tube of the size the hands are made for (wheel_t348.json "tube_r"), same "wheel" region / material.
		var centre: Array = []
		for sf in wsurf:
			if String(sf[0]) != "wheel":
				centre.append(sf)
		CockpitKit.place_single(mb, centre, Transform3D.IDENTITY)
		rim_tube = float(CockpitKit.info_of(WHEEL_GLB).get("tube_r", 0.021))
		var ring := PackedVector3Array()
		for k in 64:
			var a: float = TAU * k / 64.0
			ring.append(Vector3(sin(a), cos(a), 0.0) * float(lay["wheel_r"]))
		mb.tube("wheel", ring, PackedFloat32Array([rim_tube]), sides + 2, true, false, 1.0, Vector3(0, 0, 1))
		var tufted_w: bool = String(deco.get("interior", "")) == "interior_tufted"
		(look.mat("wheel") as ShaderMaterial).set_shader_parameter("stitch_u", -1.0 if tufted_w else rim_tube * 0.9)
		if String(deco.get("interior", "")) != "":               # decorated cab: gold emblem on the horn pad
			mb.ellipsoid("gold", Vector3(0, 0.0, 0.03), Vector3(0.02, 0.02, 0.006), 4, 10)
	else:
		CockpitDriverCode.wheel(mb, lay, deco, look, sides)
	if pmd.is_empty():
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
		WRIST = _v3(hi.get("wrist", [0.0, -0.05, 0.07]))
		FORE_DIR = _v3(hi.get("fore_dir", [0.0, -0.58, 0.81])).normalized()
		cuff_r = float(hi.get("cuff_r", 0.03))
	for i in 2:
		var s: float = -1.0 if i == 0 else 1.0
		var mir := Vector3(s, 1.0, 1.0)                          # the left hand is the right one mirrored
		var phi: float = deg_to_rad(GRIP_DEG) * s
		var rad := Vector3(sin(phi), cos(phi), 0.0)
		var e1: Vector3 = rad.cross(Vector3(0, 0, 1))
		var g := Transform3D(Basis(e1, rad, Vector3(0, 0, 1)), rad * float(lay["wheel_r"]))
		var shoulder: Vector3 = lay["shoulder_l" if i == 0 else "shoulder_r"]
		var roll: float = grip_roll(wheel.transform * g, shoulder + ELBOW_AIM * mir, FORE_DIR * mir)
		roll_deg.append(rad_to_deg(roll))
		g = g * Transform3D(Basis(Vector3.RIGHT, roll), Vector3.ZERO)
		_grip_local.append(g)
		var hb := CockpitMesh.new()
		if model_hand:                                           # a right hand: mirrored for the left
			CockpitKit.place_single(hb, hsurf, Transform3D(Basis.from_scale(mir), Vector3.ZERO))
		else:
			hb.xf = Transform3D(Basis.from_scale(Vector3(-s, 1.0, 1.0)), Vector3.ZERO)
			CockpitDriverCode.hand(hb, sides, WRIST)
		var h: MeshInstance3D = _add_mesh(self, hb, "Hand%d" % i)
		hands.append(h)
		var end_r: float = maxf(0.038, cuff_r + 0.009)             # covers the open cut of the glove cuff
		var fa := CockpitMesh.new()
		fa.tube("sleeve", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 0, 0.55), Vector3(0, 0, 1.0)]),
				PackedFloat32Array([0.05, 0.045, end_r]), sides)
		if not model_hand:                                       # the code hand has no cuff of its own
			fa.tube("glove", PackedVector3Array([Vector3(0, 0, 0.97), Vector3(0, 0, 1.06)]), PackedFloat32Array([0.04, 0.036]), sides)
		forearms.append(_add_mesh(self, fa, "Forearm%d" % i))
		var ua := CockpitMesh.new()
		ua.tube("sleeve", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 0, 1.0)]), PackedFloat32Array([0.065, 0.055]), sides)
		uppers.append(_add_mesh(self, ua, "Upper%d" % i))
		# rest arm: elbow straight up the glove's forearm; the upper arm takes whatever length reaches it
		var gm: Transform3D = wheel.transform * g
		var dir0: Vector3 = (gm.basis * (FORE_DIR * mir)).normalized()
		var elbow0: Vector3 = gm * (WRIST * mir) + dir0 * FORE_LEN_M
		_upper_len.append(clampf(shoulder.distance_to(elbow0), 0.22, 0.42))
		_pole.append(elbow0 - shoulder)
	knob_xf = _knob_grip(knob_xf.origin)
	update_pose(0.0, 0.0)


## T-351: left hand on the gear knob: resting on top of it, back of the hand up, forearm towards a natural elbow
## (the wrist hardly bends while changing gear).
func _knob_grip(at: Vector3) -> Transform3D:
	var mir := Vector3(-1.0, 1.0, 1.0)
	var a: Vector3 = (FORE_DIR * mir).normalized()
	var kb := Vector3(0.0, cos(deg_to_rad(55.0)), sin(deg_to_rad(55.0)))     # knuckles / back of the hand
	kb = (kb - a * kb.dot(a)).normalized()
	var to_elbow: Vector3 = ((lay["shoulder_l"] as Vector3) + ELBOW_AIM * mir - at).normalized()
	var up: Vector3 = (Vector3.UP - to_elbow * Vector3.UP.dot(to_elbow)).normalized()
	var src := Basis(a, kb, a.cross(kb))
	var dst := Basis(to_elbow, up, to_elbow.cross(up))
	return Transform3D(dst * src.inverse(), at)


static func _v3(a: Variant) -> Vector3:
	var arr: Array = a as Array
	return Vector3(float(arr[0]), float(arr[1]), float(arr[2]))


## T-351: turn (rad) of the hand about the rim (grip x) that points its forearm (`fore`, grip frame) at `target`
## (model space) as much as a turn about the rim can; `g` = grip frame in model space.
static func grip_roll(g: Transform3D, target: Vector3, fore: Vector3) -> float:
	var t: Vector3 = g.basis.inverse() * (target - g.origin)
	var r: float = wrapf(atan2(t.z, t.y) - atan2(fore.z, fore.y), -PI, PI)
	return clampf(r, -deg_to_rad(ROLL_MAX_DEG), deg_to_rad(ROLL_MAX_DEG))


## Elbow of a two-bone arm (upper `a`, forearm `b`) from shoulder `s` to wrist `w`, bending towards `pole`.
static func ik_elbow(s: Vector3, w: Vector3, a: float, b: float, pole: Vector3) -> Vector3:
	var d: Vector3 = w - s
	var l: float = d.length()
	if l < 0.001:
		return s + pole.normalized() * a
	var u: Vector3 = d / l
	if l >= a + b:                                # out of reach (the body would lean): the forearm keeps its length,
		return w - u * b                          # the upper arm (out of sight) takes the rest
	var lc: float = maxf(l, absf(a - b) + 0.001)
	var x: float = (a * a - b * b + lc * lc) / (2.0 * lc)
	var p: Vector3 = pole - u * pole.dot(u)
	if p.length() < 0.0001:
		p = Vector3.DOWN - u * u.y
	return s + u * x + p.normalized() * sqrt(maxf(a * a - x * x, 0.0))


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


func _lever(mb: CockpitMesh, sides: int) -> void:
	var base: Vector3 = lay["lever"] - Vector3(0, 0.62, -0.10)
	var top: Vector3 = lay["lever"]
	mb.tube("rubber", PackedVector3Array([base, base.lerp(top, 0.5) + Vector3(0, 0, 0.02), top]),
			PackedFloat32Array([0.04, 0.014, 0.012]), sides)
	mb.ellipsoid("rubber", base + Vector3(0, 0.03, 0), Vector3(0.07, 0.04, 0.07), 5, 10)   # rubber boot
	var deco_on: bool = String(deco.get("interior", "")) != ""
	var shift: String = String(deco.get("shift", ""))
	var knob_y: float = 0.05
	if shift != "":                                                 # T-416: gear knob part (CockpitParts) on the lever
		knob_y = float(InteriorParts.info(shift).get("height", 0.11)) + 0.02
	elif deco_on:                                                   # crystal shift knob (dekotora classic)
		mb.crystal("crystal", top + Vector3(0, 0.035, 0), 0.034, 0.045, 0.03, 8)
	else:
		mb.ellipsoid("rubber", top + Vector3(0, 0.03, 0), Vector3(0.034, 0.03, 0.034), 6, 12)
	knob_xf = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-70.0)) * Basis(Vector3.UP, deg_to_rad(90.0)),
			top + Vector3(0, knob_y, 0.02))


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
		var mir := Vector3(-1.0 if i == 0 else 1.0, 1.0, 1.0)
		var wr: Vector3 = g * (WRIST * mir)
		var sleeve_end: Vector3 = wr + (g.basis * (FORE_DIR * mir)).normalized() * SLEEVE_IN_M
		var shoulder: Vector3 = lay["shoulder_l" if i == 0 else "shoulder_r"]
		var elbow: Vector3 = ik_elbow(shoulder, wr, _upper_len[i], FORE_LEN_M, _pole[i])
		_segment(forearms[i], elbow, sleeve_end)
		_segment(uppers[i], shoulder + Vector3(mir.x * 0.02, 0, 0), elbow)


func wrist_point(i: int) -> Vector3:
	return hands[i].transform * (WRIST * Vector3(-1.0 if i == 0 else 1.0, 1.0, 1.0))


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
