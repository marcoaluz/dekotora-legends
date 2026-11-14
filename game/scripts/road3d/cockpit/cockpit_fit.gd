class_name CockpitFit
extends RefCounted
## T-391: where each interior part of InteriorParts goes in a cab and how big it gets, from the CockpitLayout of that cab
## (pure code: the same numbers in the race, in the garage "ver por dentro" and in the tests). Every part keeps its real
## proportions and only SHRINKS when the cab is too small for it (never grows past the size measured in T-390):
##   seat    -> driver (+x, right-hand drive) and passenger, base on the floor, a hand's width from the gear lever and the
##              door; the T-348 kit seat of the passenger leaves;
##   wheel   -> in CockpitDriver (rim on the T-348 rim: the hands keep their grip);
##   cluster -> on the dial face frame (CockpitShell.face_frame), its face 1 cm in front of the drawn one, which leaves
##              together with the kit cowl;
##   console -> the centre stack: standing on the front of the engine hump (CockpitShell), its back on the dash face, top
##              no higher than the dial face (the road stays in view), in front of the gear lever; the kit wing leaves;
##   hang    -> the CB radio hung upside down from the headliner, passenger side, behind the folded sun visor;
##   chandelier (T-416, slot int_hang) -> hung from the headliner where the T-234 chandelier hangs (centre, a little
##              towards the driver's view), its bottom above the eye line;
##   shifter (T-416, slot int_shift) -> on top of the gear lever, turned to the driver (the lever knob leaves).
## Model space of the truck (front -Z, up +Y, driver +X); `box` = the model's AABB (InteriorParts.info -> aabb_min/max).

const DOOR_CLEAR_M: float = 0.10        # door hardware (8.5 cm) + 1.5 cm
const LEVER_CLEAR_M: float = 0.09       # gear lever boot (7 cm) + 2 cm
const SEAT_BACK_M: float = 0.12         # seat centre behind the eye (T-390 inventory)
const CONSOLE_IN_M: float = 0.04        # back of the console this far into the dash face (contact)
const HUMP_TOP_M: float = 0.43          # top of the engine hump over the floor, at the front (CockpitShell: 0.40 .. 0.44)
const GAP_M: float = 0.03
const MIN_SCALE: float = 0.35
const MIRROR_CLEAR_M: float = 0.16      # T-416: the chandelier hangs this far behind the interior mirror (it swings)


static func box_of(info: Dictionary) -> AABB:
	var a: Array = info.get("aabb_min", [-0.1, 0.0, -0.1]) as Array
	var b: Array = info.get("aabb_max", [0.1, 0.1, 0.1]) as Array
	var p0 := Vector3(float(a[0]), float(a[1]), float(a[2]))
	var p1 := Vector3(float(b[0]), float(b[1]), float(b[2]))
	return AABB(p0, p1 - p0)


static func _scaled(b: Basis, s: float) -> Basis:
	return Basis(b.x * s, b.y * s, b.z * s)


## Gear lever (boot at the floor, knob on top) as a box in model space (CockpitDriver._lever).
static func lever_box(lay: Dictionary) -> AABB:
	var top: Vector3 = lay["lever"]
	var base: Vector3 = top - Vector3(0, 0.62, -0.10)
	var p0 := Vector3(top.x - 0.07, float(lay["floor_y"]), top.z - 0.04)
	var p1 := Vector3(top.x + 0.07, top.y + 0.07, base.z + 0.07)
	return AABB(p0, p1 - p0)


## [driver, passenger] seat transforms (scale inside).
static func seats(lay: Dictionary, box: AABB) -> Array[Transform3D]:
	var iw: float = lay["half_w"]
	var fy: float = lay["floor_y"]
	var eye: Vector3 = lay["eye"]
	var hw: float = maxf(-box.position.x, box.end.x)
	var s_h: float = (float(lay["ceil_y"]) - fy - 0.03) / box.size.y
	var lo: float = (lay["lever"] as Vector3).x + LEVER_CLEAR_M
	var hi: float = iw - DOOR_CLEAR_M
	var s_w: float = (hi - lo) / (2.0 * hw)
	var s: float = clampf(minf(minf(1.0, s_h), s_w), MIN_SCALE, 1.0)
	# the seat front stays behind the bottom of the steering wheel rim (short cabs: the American day cab)
	var tilt: float = deg_to_rad(float(lay["wheel_tilt_deg"]))
	var rim_z: float = (lay["wheel_c"] as Vector3).z + (float(lay["wheel_r"]) + 0.03) * cos(tilt)
	var z_min: float = rim_z + 0.05 - box.position.z * s
	var z_max: float = float(lay["back_z"]) - box.end.z * s - 0.02
	while z_min > z_max and s > MIN_SCALE:
		s = maxf(s - 0.02, MIN_SCALE)
		z_min = rim_z + 0.05 - box.position.z * s
		z_max = float(lay["back_z"]) - box.end.z * s - 0.02
	var x: float = clampf(float(eye.x), lo + hw * s, hi - hw * s) if lo + hw * s <= hi - hw * s else (lo + hi) * 0.5
	var z: float = clampf(eye.z + SEAT_BACK_M, z_min, maxf(z_min, z_max))
	var px: float = clampf(-x, -hi + hw * s, -0.05 - hw * s)
	var b: Basis = _scaled(Basis.IDENTITY, s)
	return [Transform3D(b, Vector3(x, fy, z)), Transform3D(b, Vector3(px, fy, z))]


## Front (smallest z) of a seat placed at `xf` (installed part) or of the T-348 kit seat of the passenger.
static func seat_front(lay: Dictionary, seat_xf: Variant, box: AABB) -> float:
	if seat_xf is Transform3D:
		var xf: Transform3D = seat_xf
		return xf.origin.z + box.position.z * xf.basis.get_scale().z
	var eye: Vector3 = lay["eye"]
	return minf(eye.z + 0.05, float(lay["back_z"]) - 0.36) - 0.32


static func console(lay: Dictionary, box: AABB, seat_fronts: Array) -> Transform3D:
	var wb: Vector3 = lay["ws_bot"]
	var lever: Vector3 = lay["lever"]
	var base_y: float = float(lay["floor_y"]) + HUMP_TOP_M
	var back: float = wb.z + float(lay["dash_depth"]) - CONSOLE_IN_M
	var front: float = lever_box(lay).position.z - 0.02
	for f in seat_fronts:
		front = minf(front, float(f) - GAP_M)
	var fr: Array = CockpitShell.face_frame(lay)
	var top: float = (fr[0] as Vector3).y + (fr[4] as Vector2).y * 0.5          # top of the dial face
	var s_h: float = (top - base_y) / box.size.y
	var s_d: float = (front - back) / box.end.z
	var s_w: float = 0.42 / box.size.x                                            # engine hump width (CockpitShell)
	var s: float = clampf(minf(minf(1.0, s_h), minf(s_d, s_w)), MIN_SCALE, 1.0)
	var cx: float = lever.x - 0.01 - (box.position.x + box.end.x) * 0.5 * s
	return Transform3D(_scaled(Basis.IDENTITY, s), Vector3(cx, base_y, back - box.position.z * s))


static func cluster(lay: Dictionary, box: AABB) -> Transform3D:
	var fr: Array = CockpitShell.face_frame(lay)
	var size: Vector2 = fr[4]
	var s: float = clampf(size.x * 1.02 / box.size.x, MIN_SCALE, 1.0)
	var n: Vector3 = fr[3]
	var b := Basis(fr[1] as Vector3, fr[2] as Vector3, n)
	return Transform3D(_scaled(b, s), (fr[0] as Vector3) - n * (box.end.z * s - 0.012))


## CB radio upside down under the headliner, over the passenger, just behind the folded sun visor, turned to the driver
## (seen when the driver looks left and in the garage "ver por dentro"; it never covers the road).
static func hang(lay: Dictionary, box: AABB) -> Transform3D:
	var iw: float = lay["half_w"]
	var cy: float = lay["ceil_y"]
	var eye: Vector3 = lay["eye"]
	var wt: Vector3 = lay["ws_top"]
	var hy: float = minf(wt.y + 0.03, cy - 0.025)
	var visor_end: float = CockpitShell.zf(lay, hy) + 0.06 + 0.21     # hinge + folded visor (CockpitProps)
	var hd: float = maxf(maxf(-box.position.z, box.end.z), maxf(-box.position.x, box.end.x))   # it turns: any side
	var z_max: float = minf(float(lay["back_z"]) - 0.05, eye.z + 0.45)          # (sleeper cabs: the bunk curtain rail)
	var room: float = z_max - visor_end - 0.02
	var s: float = clampf(minf(1.0, room / (2.0 * hd)), MIN_SCALE, 1.0)
	var pos := Vector3(-iw * 0.48, cy - 0.004, visor_end + 0.02 + hd * s)
	var flip := Basis(Vector3(0, 0, 1), PI)                     # base up (against the headliner), front still +Z
	var to_eye: Vector3 = eye - pos
	var yaw: float = atan2(to_eye.x, to_eye.z)
	return Transform3D(_scaled(Basis(Vector3.UP, yaw) * flip, s), pos)


## T-416: chandelier hook at the headliner (near the T-234 chandelier's place, CockpitDeco.chandelier, but behind the
## interior mirror so the swing never hits it), scaled down until its
## bottom stays above the eye line (+ a margin, more in the short American day cab). Pivot = the hook (model top, y 0).
static func chandelier(lay: Dictionary, box: AABB) -> Transform3D:
	var wt: Vector3 = lay["ws_top"]
	var eye: Vector3 = lay["eye"]
	var cy: float = lay["ceil_y"]
	var my: float = minf(wt.y - 0.02, cy - 0.04)                  # interior mirror under the header (CockpitProps)
	var behind_mirror: float = CockpitShell.zf(lay, my) + 0.035 + MIRROR_CLEAR_M
	var hang := Vector3(eye.x * 0.3, cy - 0.004, maxf(wt.z + 0.05, behind_mirror))
	var short_cab: bool = eye.z - hang.z < 0.45
	var drop: float = maxf(cy - (eye.y + (0.24 if short_cab else 0.14)), 0.10)
	var s: float = clampf(drop / maxf(-box.position.y, 0.01), MIN_SCALE, 1.0)
	return Transform3D(_scaled(Basis.IDENTITY, s), hang)


## T-416: gear knob on the lever top (CockpitDriver._lever: lay["lever"] + 1 cm), turned so its face (+Z) looks at the
## driver's eye. Real size (11 cm; a lever knob never shrinks).
static func shifter(lay: Dictionary, box: AABB) -> Transform3D:
	var top: Vector3 = (lay["lever"] as Vector3) + Vector3(0.0, 0.01, 0.0)
	var to_eye: Vector3 = (lay["eye"] as Vector3) - top
	var yaw: float = atan2(to_eye.x, to_eye.z)
	return Transform3D(Basis(Vector3.UP, yaw), top)


## Scale of the installed wheel model so its rim lies on the rim the hands hold (CockpitLayout.WHEEL_R + tube).
static func wheel_scale(box: AABB, wheel_r: float, tube_r: float) -> float:
	var r: float = maxf(maxf(-box.position.x, box.end.x), maxf(-box.position.y, box.end.y))
	return clampf((wheel_r + tube_r) / maxf(r, 0.01), 0.6, 1.2)


## Every installed part: {slot: [Transform3D, ...]} (the seat has 2). `fit` = InteriorParts.fit_of(...).
static func place_all(lay: Dictionary, fit: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	var seat_xf: Array = [null, null]
	var seat_box := AABB()
	if fit.has(InteriorParts.SEAT):
		seat_box = box_of(InteriorParts.info(String(fit[InteriorParts.SEAT])))
		var ss: Array[Transform3D] = seats(lay, seat_box)
		seat_xf = [ss[0], ss[1]]
		out[InteriorParts.SEAT] = [ss[0], ss[1]]
	if fit.has(InteriorParts.CLUSTER):
		out[InteriorParts.CLUSTER] = [cluster(lay, box_of(InteriorParts.info(String(fit[InteriorParts.CLUSTER]))))]
	if fit.has(InteriorParts.CONSOLE):
		var fronts: Array = [seat_front(lay, seat_xf[1], seat_box)]
		if seat_xf[0] != null:
			fronts.append(seat_front(lay, seat_xf[0], seat_box))
		out[InteriorParts.CONSOLE] = [console(lay, box_of(InteriorParts.info(String(fit[InteriorParts.CONSOLE]))), fronts)]
	if fit.has(InteriorParts.HANG):
		var hid: String = String(fit[InteriorParts.HANG])
		var hb: AABB = box_of(InteriorParts.info(hid))
		out[InteriorParts.HANG] = [chandelier(lay, hb) if InteriorParts.kind(hid) == "chandelier" else hang(lay, hb)]
	if fit.has(InteriorParts.SHIFT):
		out[InteriorParts.SHIFT] = [shifter(lay, box_of(InteriorParts.info(String(fit[InteriorParts.SHIFT]))))]
	return out


## Kit modules (CockpitProps) that an installed part replaces.
static func kit_skip(fit: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if fit.has(InteriorParts.SEAT):
		out.append("seat")
	if fit.has(InteriorParts.CLUSTER):
		out.append("cowl")
		out.append("cup")                  # the coffee can sat beside the drawn face; the cluster housing is wider
	if fit.has(InteriorParts.CONSOLE):
		out.append("stack")                # the kit's centre stack wing stood in the same place
	if fit.has(InteriorParts.HANG) and InteriorParts.kind(String(fit[InteriorParts.HANG])) == "hang":
		out.append("cb")                   # one CB radio in the cab (the T-416 chandelier keeps the factory radio)
	return out
