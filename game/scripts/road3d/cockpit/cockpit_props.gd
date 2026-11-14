class_name CockpitProps
extends RefCounted
## T-348: places the Blender kit modules (CockpitKit) on the cab measured by CockpitLayout, so ONE detailed interior
## serves all 7 cabs (chata, JAC, curta, americana, the 2 flat HAYATE and the Canter): instrument cowl around the
## dials, centre stack and side vents on the dash face, door armrest / pull handle / pocket / speaker on both doors,
## the passenger seat, sun visors (the driver's one half down), interior mirror with a traffic-safety amulet, phone
## navigation, freight papers, tissue box, canned coffee, CB radio, grab handle on the A-pillar, tweeters, stickers,
## wipers outside the glass, the cab lamp and, in sleeper cabs, the bunk with its curtain. Low quality keeps only what
## is seen while driving. Returns what it placed (tests, triangle budget).

const LOW_ONLY: Array[String] = ["cowl", "door_hw", "seat", "visor", "mirror_in"]
const VIEW_TOP_DEG: float = 23.0           # the driver's visor comes down to this angle above the eye (top of view)
const VISOR_UP_DEG: float = 82.0           # folded up against the headliner
const VISOR_MIN_DEG: float = 48.0          # never lower than this: short cabs keep it folded (it would cover the road)


static func _basis_zy(z: Vector3, y_hint: Vector3) -> Basis:
	var zz: Vector3 = z.normalized()
	var xx: Vector3 = y_hint.cross(zz).normalized()
	return Basis(xx, zz.cross(xx), zz)


static func _yaw_to(from: Vector3, to: Vector3) -> Basis:
	var d: Vector3 = to - from
	d.y = 0.0
	return _basis_zy(d if d.length() > 0.01 else Vector3.BACK, Vector3.UP)


## Everything. `q` = quality (0 = Baixa). Returns {"placed": [names], "charm": Transform3D or null, "lamp": Vector3,
## "xf": [[name, Transform3D], ...]}. T-391: `skip` = kit modules replaced by installed interior parts (CockpitFit.kit_skip).
static func build(mb: CockpitMesh, kit: CockpitKit, lay: Dictionary, interior: String, q: int, skip: Array[String] = []) -> Dictionary:
	var out: Dictionary = {"placed": [], "charm": null, "lamp": Vector3.ZERO, "xf": []}
	var iw: float = lay["half_w"]
	var fy: float = lay["floor_y"]
	var cy: float = lay["ceil_y"]
	var eye: Vector3 = lay["eye"]
	var wb: Vector3 = lay["ws_bot"]
	var wt: Vector3 = lay["ws_top"]
	var dd: float = lay["dash_depth"]
	var y0: float = wb.y
	var z0: float = wb.z
	var sy: Vector2 = lay["side_y"]
	var sz: Vector2 = lay["side_z"]
	var back: float = lay["back_z"]
	var P := func(name: String, at: Transform3D) -> void:
		if kit != null and kit.has(name) and (q >= 1 or name in LOW_ONLY) and not name in skip:
			kit.place(mb, name, at)
			(out["placed"] as Array).append(name)
			(out["xf"] as Array).append([name, at])
	# --- instrument cowl (frame of the dial face)
	var fr: Array = CockpitShell.face_frame(lay)
	P.call("cowl", Transform3D(Basis(fr[1], fr[2], fr[3]), fr[0]))
	# --- centre stack "wing": raised beside the binnacle, leaning back and turned to the driver (reference cabs);
	# its top stays below the binnacle so the road stays in view
	var cc: Vector3 = lay["cluster_c"]
	var tilt: float = deg_to_rad(52.0)
	var yaw: float = deg_to_rad(24.0)
	var wing_b := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -tilt)
	var wz: float = minf(cc.z + 0.03, z0 + dd - 0.06)
	var wpos := Vector3(eye.x - 0.50, top_of(lay, wz) + 0.01, wz)
	P.call("stack", Transform3D(wing_b.scaled(Vector3.ONE * 0.72), wpos))
	# round vents at both ends of the dash top, tilted up to the occupants
	for s in [-1.0, 1.0]:
		var vz: float = z0 + dd - 0.11
		var vb: Basis = _basis_zy(Vector3(-s * 0.35, 0.9, 0.55), Vector3.BACK)
		P.call("vent_round", Transform3D(vb.scaled(Vector3.ONE * 0.8), Vector3(s * (iw - 0.13), top_of(lay, vz) + 0.012, vz)))
	# --- doors (the kit is the right door: wall at x = 0, cab towards -x; the left one is mirrored)
	var door_len: float = sz.y - sz.x
	var arm_y: float = minf(fy + 0.66, sy.x - 0.09)
	var arm_z: float = maxf(sz.x + 0.50, lerpf(sz.x, sz.y, 0.62))
	arm_z = minf(arm_z, sz.y - 0.24)
	for s in [-1.0, 1.0]:
		var mir := Basis.from_scale(Vector3(s, 1.0, 1.0))
		P.call("door_hw", Transform3D(mir, Vector3(s * (iw - 0.012), arm_y, arm_z)))
		if door_len > 0.95 and arm_y - (fy + 0.30) > 0.14:
			P.call("door_pocket", Transform3D(mir, Vector3(s * (iw - 0.012), fy + 0.30, sz.y - 0.06)))
		var sp := Vector3(s * (iw - 0.006), clampf(fy + 0.22, fy + 0.10, arm_y - 0.14), sz.x + 0.17)
		P.call("speaker", Transform3D(_basis_zy(Vector3(-s, 0, 0), Vector3.UP), sp))
		# tweeter on the dash top, in the corner by the A-pillar
		var tw := Vector3(s * (iw - 0.11), CockpitShell.top_y(lay, z0 + 0.12) + 0.004, z0 + 0.12)
		P.call("speaker", Transform3D(_basis_zy(Vector3(-s * 0.25, 1.0, 0.35), Vector3.BACK).scaled(Vector3.ONE * 0.38), tw))
	# --- passenger seat (left: right-hand drive)
	var seat_z: float = minf(eye.z + 0.05, back - 0.36)
	P.call("seat", Transform3D(Basis.IDENTITY, Vector3(float(lay["passenger_x"]), fy, seat_z)))
	# --- sun visors: hinge just above the glass; the driver's comes down to the top of the view
	var hy: float = minf(wt.y + 0.03, cy - 0.025)
	var hz: float = CockpitShell.zf(lay, hy) + 0.06
	for s in [-1.0, 1.0]:
		var hinge := Vector3(s * iw * 0.48, hy, hz)
		var th: float = deg_to_rad(82.0)
		if s > 0.0:
			th = visor_angle(hinge, eye)
		P.call("visor", Transform3D(Basis(Vector3.RIGHT, th), hinge))
	# --- interior mirror stuck under the header, aimed between the driver and the back; the amulet hangs from it
	var my: float = minf(wt.y - 0.02, cy - 0.04)
	var mpos := Vector3(0.04, my, CockpitShell.zf(lay, my) + 0.035)
	var aim := _yaw_to(mpos, Vector3(eye.x * 0.5, eye.y, eye.z + 1.0))
	P.call("mirror_in", Transform3D(aim, mpos))
	if q >= 1 and kit != null and kit.has("charm") and eye.z - mpos.z > 0.45:   # short cabs: it would hang in the eye
		out["charm"] = Transform3D(Basis.IDENTITY, mpos + aim * Vector3(0.07, -0.135, 0.012))
	# --- on the dash top
	var tz: float = z0 + dd - 0.17
	var ph := Vector3(eye.x - 0.86, CockpitShell.top_y(lay, tz), tz)
	P.call("phone", Transform3D(_yaw_to(ph, eye), ph))
	var cz: float = z0 + minf(0.24, dd * 0.5)
	P.call("clipboard", Transform3D(Basis(Vector3.UP, deg_to_rad(8.0)), Vector3(-iw * 0.52, CockpitShell.top_y(lay, cz), cz)))
	var tiz: float = z0 + minf(0.20, dd * 0.45)
	P.call("tissue", Transform3D(Basis(Vector3.UP, deg_to_rad(-6.0)), Vector3(-0.16, CockpitShell.top_y(lay, tiz), tiz)))
	var cuz: float = z0 + dd - 0.11
	P.call("cup", Transform3D(Basis.IDENTITY, Vector3(iw - 0.30, CockpitShell.top_y(lay, cuz), cuz)))
	P.call("cb", Transform3D(Basis.IDENTITY, Vector3(-0.24, y0 - 0.46, z0 + dd - 0.17)))
	# --- grab handle on the driver's A-pillar (follows the pillar slope)
	var pin: float = minf(float(lay["ws_half"]) - 0.075, iw - 0.09)
	var pa := Vector3(pin + 0.035, y0 + 0.1, CockpitShell.zf(lay, y0 + 0.1) + 0.05)
	var pb := Vector3(pin + 0.035, wt.y - 0.1, CockpitShell.zf(lay, wt.y - 0.1) + 0.05)
	if pb.y - pa.y > 0.36:
		var up: Vector3 = (pb - pa).normalized()
		var gb := Basis(Vector3.RIGHT.cross(up).cross(up).normalized() * -1.0, up, Vector3.RIGHT.cross(up).normalized())
		gb = _basis_zy(Vector3(-1.0, 0.0, 0.6), up)
		P.call("grab", Transform3D(gb, (pa + pb) * 0.5))
	if q >= 1:
		_stickers(mb, lay)
		_bunk(mb, lay)
	_wipers(mb, lay)
	var lamp := Vector3(0.0, cy - 0.01, lerpf(wt.z, eye.z, 0.55))
	_lamp(mb, lamp)
	out["lamp"] = lamp - Vector3(0, 0.08, 0)
	return out


static func top_of(lay: Dictionary, z: float) -> float:
	return CockpitShell.top_y(lay, z)


## Visor angle (rad about +x from hanging straight down towards the driver): its lower edge reaches VIEW_TOP_DEG.
static func visor_angle(hinge: Vector3, eye: Vector3) -> float:
	var th_deg: float = VISOR_UP_DEG
	while th_deg >= VISOR_MIN_DEG:
		var th: float = deg_to_rad(th_deg)
		var edge: Vector3 = hinge + Vector3(0.0, -cos(th), sin(th)) * 0.2
		if eye.z - edge.z < 0.12:                         # the edge would be over the driver's head
			return deg_to_rad(VISOR_UP_DEG)
		var elev: float = rad_to_deg(atan2(edge.y - eye.y, eye.z - edge.z))
		if elev <= VIEW_TOP_DEG:
			return th
		th_deg -= 2.0
	return deg_to_rad(VISOR_UP_DEG)


static func _decal(mb: CockpitMesh, cell: String, c: Vector3, r: Vector3, u: Vector3) -> void:
	var uv: Array = CockpitAtlas.uv(cell)
	mb.quad("atlas", c - r - u, c + r - u, c + r + u, c - r + u,
			PackedVector2Array([uv[0], uv[1], uv[2], uv[3]]))


## Stickers: "safe driving" on the passenger side of the windshield, the company sticker beside it, the inspection
## sticker behind the mirror (Japanese only inside the world).
static func _stickers(mb: CockpitMesh, lay: Dictionary) -> void:
	var wb: Vector3 = lay["ws_bot"]
	var wt: Vector3 = lay["ws_top"]
	var gl: Vector3 = (Vector3(0, wt.y, wt.z) - Vector3(0, wb.y, wb.z)).normalized()   # up along the glass
	var wsh: float = lay["ws_half"]
	var y: float = wb.y + 0.09
	var p := Vector3(-wsh + 0.36, y, CockpitShell.zf(lay, y) + 0.012)
	_decal(mb, "sticker_safe", p, Vector3(0.105, 0, 0), gl * 0.034)
	var y2: float = wb.y + 0.10
	_decal(mb, "company", Vector3(-wsh + 0.17, y2, CockpitShell.zf(lay, y2) + 0.012), Vector3(0.06, 0, 0), gl * 0.03)
	var y3: float = wt.y - 0.09
	_decal(mb, "inspect", Vector3(-0.08, y3, CockpitShell.zf(lay, y3) + 0.012), Vector3(0.035, 0, 0), gl * 0.035)


## Two wiper arms resting at the foot of the windshield, outside the glass (dark, seen through it).
static func _wipers(mb: CockpitMesh, lay: Dictionary) -> void:
	var wb: Vector3 = lay["ws_bot"]
	var wsh: float = lay["ws_half"]
	var eye: Vector3 = lay["eye"]
	for k in 2:
		var x0: float = eye.x + 0.05 if k == 0 else -wsh * 0.12
		var x1: float = x0 - wsh * 0.78
		var ya: float = wb.y + 0.035
		var yb: float = wb.y + 0.055
		mb.tube("rubber", PackedVector3Array([Vector3(x0, ya, CockpitShell.zf(lay, ya) - 0.03),
				Vector3(x1, yb, CockpitShell.zf(lay, yb) - 0.03)]), PackedFloat32Array([0.009, 0.006]), 5, false, true)


## Cab lamp lens in the headliner (lit a little at night).
static func _lamp(mb: CockpitMesh, p: Vector3) -> void:
	mb.box("rubber", p + Vector3(0, -0.006, 0), Vector3(0.20, 0.012, 0.09))
	mb.box("bulb", p + Vector3(0, -0.0125, 0), Vector3(0.16, 0.003, 0.06))


## Sleeper cabs: bunk across the back with a dark curtain pulled open to both sides.
static func _bunk(mb: CockpitMesh, lay: Dictionary) -> void:
	var eye: Vector3 = lay["eye"]
	var back: float = lay["back_z"]
	if back - eye.z < 0.9:
		return
	var iw: float = lay["half_w"]
	var fy: float = lay["floor_y"]
	var cy: float = lay["ceil_y"]
	var z0: float = eye.z + 0.52
	mb.box("bunk", Vector3(0, fy + 0.62, (z0 + back) * 0.5), Vector3(iw * 2.0 - 0.02, 0.14, back - z0))
	mb.box("metal", Vector3(0, fy + 0.53, (z0 + back) * 0.5), Vector3(iw * 2.0 - 0.02, 0.04, back - z0 - 0.02))
	mb.tube("chrome", PackedVector3Array([Vector3(-iw, cy - 0.03, z0), Vector3(iw, cy - 0.03, z0)]),
			PackedFloat32Array([0.008]), 6)
	for s in [-1.0, 1.0]:                                     # gathered curtain at each side
		var w: float = iw * 0.32
		var nx: int = 10
		for i in nx:
			var xa: float = s * (iw - w * float(i) / nx)
			var xb: float = s * (iw - w * float(i + 1) / nx)
			var za: float = z0 + 0.03 * sin(float(i) * 2.2)
			var zb: float = z0 + 0.03 * sin(float(i + 1) * 2.2)
			mb.quad("bunk", Vector3(xa, fy + 0.70, za), Vector3(xb, fy + 0.70, zb), Vector3(xb, cy - 0.03, zb),
					Vector3(xa, cy - 0.03, za))
