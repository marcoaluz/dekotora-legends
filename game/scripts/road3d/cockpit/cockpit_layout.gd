class_name CockpitLayout
extends RefCounted
## T-325: where everything goes inside the player's cab (first-person camera). Pure code: it reads the cab
## measurements written by the truck build (sockets/<model>.json -> "measure" -> "cab": windshield, side glass, door,
## roof, half width) and returns points in the MODEL space of the truck (metres, front = -Z, up = +Y, right = +X).
## Japanese trucks are right-hand drive: the driver sits on +X.
## The interior is built from these numbers, so every cab (chata, jac, curta, americana, HAYATE, Canter) gets its own
## proportions; the family picks the style of the dashboard.

const FAMILIES: Dictionary = {"chata": "jp", "jac": "jp", "curta": "jp", "canter": "jp", "americana": "us",
		"flat_wide": "hayate", "flat_quad": "hayate"}
## Fallback when a model has no measurement (the standard chata cab of the medium box).
const FALLBACK: Dictionary = {"front_z": -11.364, "half_w": 1.153, "roof_y": 3.175, "roof_shell_y": 3.175,
		"windshield": [[-1.117, 1.648, -11.351], [1.117, 2.71, -10.909]],
		"side_glass": [[-1.131, 1.704, -11.136], [1.131, 2.581, -8.71]],
		"door": {"z": [-11.014, -9.914], "y": [0.62, 2.581]}, "roof_back_z": -8.464}

const EYE_UP: float = 0.50          # eye height between the bottom and the top of the windshield (fraction)
const EYE_UP_US: float = 0.72
const EYE_BACK_M: float = 1.05      # eye this far behind the bottom edge of the windshield
const BACK_CLEAR_M: float = 0.36    # ... but never closer than this to the back wall
const SEATED_EYE_M: float = 1.15    # floor = eye - this
const WHEEL_R: float = 0.235        # big truck steering wheel (47 cm)
const WALL_IN_M: float = 0.07       # interior walls this much inside the measured glass
const PITCH_DEG: float = -7.0       # T-348: -4 -> -7, the wheel hub, hands and dash read like a real cab view


static func family(cab: String) -> String:
	return String(FAMILIES.get(cab, "jp"))


static func _v3(a: Variant) -> Vector3:
	var arr: Array = a as Array
	return Vector3(float(arr[0]), float(arr[1]), float(arr[2]))


## Full layout. `m` = TruckNode.cab_measure() (empty = fallback), `cab` = TruckNode.shown_cab().
static func compute(m: Dictionary, cab: String) -> Dictionary:
	var src: Dictionary = m if m.has("windshield") else FALLBACK
	var fam: String = family(cab)
	var ws: Array = src["windshield"]
	var ws0: Vector3 = _v3(ws[0])
	var ws1: Vector3 = _v3(ws[1])
	var sg: Array = src.get("side_glass", FALLBACK["side_glass"])
	var sg0: Vector3 = _v3(sg[0])
	var sg1: Vector3 = _v3(sg[1])
	var door: Dictionary = src.get("door", FALLBACK["door"])
	var dz: Array = door.get("z", [sg0.z + 0.1, sg0.z + 1.2])
	var roof: float = minf(float(src.get("roof_shell_y", src.get("roof_y", 3.1))), float(src.get("roof_y", 3.1)))
	var half_glass: float = maxf(absf(sg0.x), absf(sg1.x))
	var iw: float = maxf(minf(half_glass, float(src.get("half_w", half_glass))) - WALL_IN_M, 0.7)   # interior half width
	var back_z: float = minf(sg1.z, float(src.get("roof_back_z", sg1.z))) - 0.04
	var eye_z: float = minf(ws0.z + EYE_BACK_M, back_z - BACK_CLEAR_M)
	var eye_y: float = ws0.y + (EYE_UP_US if fam == "us" else EYE_UP) * (ws1.y - ws0.y)   # US: sits higher over the hood
	var ceil_y: float = maxf(roof - 0.12, eye_y + 0.32)
	var drv_x: float = iw * 0.47
	var floor_y: float = eye_y - SEATED_EYE_M
	# glass plane of the windshield: bottom edge (front) to top edge (back)
	var ws_bot := Vector3(0.0, ws0.y, ws0.z)
	var ws_top := Vector3(0.0, ws1.y, ws1.z)
	var dash_top: float = ws0.y - 0.015
	var dash_depth: float = 0.46 if fam != "us" else 0.40
	# steering wheel: in front of the driver, low, tilted (cab-over: almost flat, like a bus; US/HAYATE more upright)
	var tilt_deg: float = 38.0 if fam == "jp" else (52.0 if fam == "us" else 46.0)
	# short cabs (American day cab): the wheel keeps its distance to the driver and the dash gets shallower
	var wheel_z: float = eye_z - 0.52
	if wheel_z < ws0.z + dash_depth + 0.12:
		wheel_z = minf(eye_z - 0.42, ws0.z + dash_depth + 0.12)
		dash_depth = clampf(wheel_z - 0.12 - ws0.z, 0.22, dash_depth)
	var wheel_c := Vector3(drv_x, eye_y - 0.50, wheel_z)
	var cluster_z: float = clampf(eye_z - 0.78, ws0.z + dash_depth * 0.55, wheel_z - 0.16)
	var cluster_c := Vector3(drv_x, eye_y - 0.45, cluster_z)   # pod on the dash, seen through the wheel
	var out: Dictionary = {
		"family": fam, "cab": cab,
		"eye": Vector3(drv_x, eye_y, eye_z), "pitch_deg": PITCH_DEG,
		"half_w": iw, "floor_y": floor_y, "ceil_y": ceil_y, "back_z": back_z,
		"ws_bot": ws_bot, "ws_top": ws_top, "ws_half": maxf(absf(ws0.x), absf(ws1.x)),
		"side_y": Vector2(sg0.y, sg1.y), "side_z": Vector2(sg0.z, minf(float(dz[1]), sg1.z)),
		"dash_top": dash_top, "dash_depth": dash_depth,
		"wheel_c": wheel_c, "wheel_r": WHEEL_R, "wheel_tilt_deg": tilt_deg,
		"cluster_c": cluster_c,
		"shoulder_l": Vector3(drv_x - 0.21, eye_y - 0.24, eye_z + 0.06),
		"shoulder_r": Vector3(drv_x + 0.21, eye_y - 0.24, eye_z + 0.06),
		"lever": Vector3(drv_x - 0.42, floor_y + 0.78, eye_z - 0.30),   # gear knob, left of the driver (RHD)
		"passenger_x": -drv_x,
		"chandelier": Vector3(0.0, ceil_y, lerpf(ws_top.z, eye_z, 0.55)),
	}
	return out


## Mirror glass of each side from the factory mirror boxes (`hide_parts` of the mirror_stay_l/_r sockets): the thin
## chrome plate facing back. Returns {"l": [centre, size(w,h)], "r": [...]} in model space; a side is missing when the
## model has no such box (the view then uses `fallback_mirror`).
static func mirror_glass(sockets: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	var sk: Dictionary = sockets.get("sockets", {}) as Dictionary
	for side in ["l", "r"]:
		var s: Dictionary = sk.get("mirror_stay_" + side, {}) as Dictionary
		var best: Array = []
		var best_a: float = 0.0
		for hp in s.get("hide_parts", []):
			var b: Array = (hp as Dictionary).get("b", []) as Array
			if b.size() < 2:
				continue
			var p0: Vector3 = _v3(b[0])
			var p1: Vector3 = _v3(b[1])
			var d: Vector3 = p1 - p0
			if d.y < 0.2 or d.x < 0.08:
				continue
			var a: float = d.x * d.y * (1.2 if d.z < 0.06 else 1.0)     # the thin chrome plate is the glass itself
			if a > best_a:
				best_a = a
				var inset: float = 1.0 if d.z < 0.06 else 0.86
				best = [Vector3((p0.x + p1.x) * 0.5, (p0.y + p1.y) * 0.5, p1.z + 0.006), Vector2(d.x, d.y) * inset]
		if not best.is_empty():
			out[side] = best
	return out


## Mirror head when the model has no measured one: just outside the door, at the front corner.
static func fallback_mirror(lay: Dictionary, side: String) -> Array:
	var s: float = -1.0 if side == "l" else 1.0
	var sy: Vector2 = lay["side_y"]
	var sz: Vector2 = lay["side_z"]
	return [Vector3(s * (float(lay["half_w"]) + 0.42), lerpf(sy.x, sy.y, 0.55), sz.x + 0.18), Vector2(0.19, 0.42)]
