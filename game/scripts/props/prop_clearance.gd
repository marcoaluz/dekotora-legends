class_name PropClearance
extends RefCounted
## T-392: geometry checks for the decoration (pure; the tests and the layout tools use it). Props only turn about Y, so a
## placed prop is an oriented box on the floor plan (xz) plus a height interval; round props (drums, mugs...) are circles.
## The mechanic is a vertical cylinder of radius MECH_R swept along his walking path.

const ROUND: Array[String] = ["oil_drum", "enamel_mug", "soda_can", "ashtray"]
const MECH_R: float = 0.4              # Oyassan's body (shoulders ~0.5 m) + the swing of the arms while walking
const MECH_H: float = 1.9
const TURNTABLE_C := Vector2(0.0, -6.0)
const TURNTABLE_R: float = 9.8         # outer edge of the LED ring of the hall's turntable


## Floor-plan shape of a placed piece: {"kind": "obb"|"circle", "c": Vector2, "ax": [Vector2, Vector2], "h": Vector2
## (half sizes along ax), "r": float, "y": Vector2 (bottom, top)}. `xf` places the pivot-space `box`.
static func shape(id: String, xf: Transform3D, box: AABB) -> Dictionary:
	var cl: Vector3 = box.get_center()
	var cw: Vector3 = xf * cl
	var y0: float = (xf * box).position.y
	var y1: float = (xf * box).end.y
	if ROUND.has(id):
		return {"kind": "circle", "c": Vector2(cw.x, cw.z), "r": maxf(box.size.x, box.size.z) * 0.5, "y": Vector2(y0, y1)}
	var bx: Vector3 = xf.basis.x.normalized()
	var bz: Vector3 = xf.basis.z.normalized()
	return {"kind": "obb", "c": Vector2(cw.x, cw.z), "ax": [Vector2(bx.x, bx.z), Vector2(bz.x, bz.z)],
			"h": Vector2(box.size.x * 0.5, box.size.z * 0.5), "y": Vector2(y0, y1)}


## Shape of a world axis-aligned box (fixed obstacles, the code-built frame).
static func aabb_shape(b: AABB) -> Dictionary:
	return {"kind": "obb", "c": Vector2(b.get_center().x, b.get_center().z), "ax": [Vector2(1, 0), Vector2(0, 1)],
			"h": Vector2(b.size.x * 0.5, b.size.z * 0.5), "y": Vector2(b.position.y, b.end.y)}


static func circle_shape(c: Vector2, r: float, y: Vector2) -> Dictionary:
	return {"kind": "circle", "c": c, "r": r, "y": y}


## Projection radius of an OBB on axis `n`.
static func _radius(s: Dictionary, n: Vector2) -> float:
	var ax: Array = s["ax"]
	var h: Vector2 = s["h"]
	return h.x * absf(n.dot(ax[0])) + h.y * absf(n.dot(ax[1]))


## Closest point of an OBB to `p` (floor plan).
static func _closest(s: Dictionary, p: Vector2) -> Vector2:
	var d: Vector2 = p - (s["c"] as Vector2)
	var ax: Array = s["ax"]
	var h: Vector2 = s["h"]
	var u: float = clampf(d.dot(ax[0]), -h.x, h.x)
	var v: float = clampf(d.dot(ax[1]), -h.y, h.y)
	return (s["c"] as Vector2) + (ax[0] as Vector2) * u + (ax[1] as Vector2) * v


## True when the two shapes overlap by more than `eps` (m) both on the floor plan and in height (touching is fine).
static func overlap(a: Dictionary, b: Dictionary, eps: float = 0.004) -> bool:
	var ya: Vector2 = a["y"]
	var yb: Vector2 = b["y"]
	if minf(ya.y, yb.y) - maxf(ya.x, yb.x) <= eps:
		return false
	if a["kind"] == "circle" and b["kind"] == "circle":
		return (a["c"] as Vector2).distance_to(b["c"]) < float(a["r"]) + float(b["r"]) - eps
	if a["kind"] == "circle" or b["kind"] == "circle":
		var c: Dictionary = a if a["kind"] == "circle" else b
		var o: Dictionary = b if a["kind"] == "circle" else a
		return _closest(o, c["c"]).distance_to(c["c"]) < float(c["r"]) - eps
	var d: Vector2 = (b["c"] as Vector2) - (a["c"] as Vector2)
	for n in [a["ax"][0], a["ax"][1], b["ax"][0], b["ax"][1]]:
		if absf(d.dot(n)) >= _radius(a, n) + _radius(b, n) - eps:
			return false
	return true


## The garage truck of `body` (TruckNode.LENGTH_DELTA) as a world box, with the room its parts take (mirrors,
## bumpers, ladders, the tallest roof pieces).
static func truck_box(body: String) -> AABB:
	var d: float = float(TruckNode.LENGTH_DELTA.get(body, 0.0))
	var front: float = -11.8 - d - 0.6
	return AABB(Vector3(-1.75, 0.0, front), Vector3(3.5, 5.0, 0.6 + 0.8 - front))


## Points of Oyassan's walking ellipse in the garage for a truck `len_delta` m longer than the base (GarageMechanic).
static func mechanic_path(len_delta: float, samples: int = 720) -> PackedVector2Array:
	var cz: float = GarageMechanic.TRUCK_MID_Z - len_delta * 0.5
	var b: float = GarageMechanic.RING_B_BASE + len_delta * 0.5
	var out := PackedVector2Array()
	for i in samples:
		var th: float = TAU * float(i) / float(samples)
		out.append(Vector2(sin(th) * GarageMechanic.RING_A, cz + cos(th) * b))
	return out


## Shapes of `decor` (built) in world space: [{"id", "shape"}].
static func decor_shapes(decor: PropDecor) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var base: Transform3D = decor.global_transform if decor.is_inside_tree() else decor.transform
	for p in decor.placed:
		var id: String = String(p["id"])
		var s: Dictionary = aabb_shape(base * (p["box"] as AABB)) if id == "frame" else shape(id, base * (p["xf"] as Transform3D), p["box"])
		out.append({"id": id, "shape": s})
	return out


## Pairs of overlapping pieces, as "a x b" strings (empty = clean).
static func overlaps(items: Array[Dictionary], eps: float = 0.004) -> Array[String]:
	var bad: Array[String] = []
	for i in items.size():
		for j in range(i + 1, items.size()):
			if String(items[i]["id"]) == "frame" and String(items[j]["id"]) == "frame":
				continue                                    # the pieces of the frame are one welded mesh
			if overlap(items[i]["shape"], items[j]["shape"], eps):
				bad.append("%s x %s" % [items[i]["id"], items[j]["id"]])
	return bad
