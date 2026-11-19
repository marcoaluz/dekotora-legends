extends RefCounted
## T-479: the outline of a frame (round or chamfered rect) offset by `d` from the portrait window, sampled by arc length.
## t = 0 at the top centre, clockwise (screen y down), 0..1. Every ornament is placed with sample(t, d), so the same
## theme code draws both shapes. Numbers come from BossFrames (the game uses the same).

const SvgDoc := preload("res://tools_dev/boss_frames/svg_doc.gd")

var is_round: bool = true
var size: Vector2
var center: Vector2
var _cache: Dictionary = {}                       # d -> [points, cumulative lengths]


func _init(round_flag: bool) -> void:
	is_round = round_flag
	size = BossFrames.ROUND_SIZE if is_round else BossFrames.RECT_SIZE
	center = BossFrames.ROUND_CENTER if is_round else BossFrames.RECT_WIN.get_center()


## Closed polygon of the outline at offset d (clockwise from the top centre, ~3 px steps).
func outline(d: float) -> PackedVector2Array:
	return _data(d)[0]


func _data(d: float) -> Array:
	var key: int = int(round_to(d) * 10.0)
	if _cache.has(key):
		return _cache[key]
	var pts := PackedVector2Array()
	if is_round:
		var r: float = BossFrames.ROUND_WIN_R + d
		var n: int = maxi(48, int(TAU * r / 3.0))
		for i in n:
			var a: float = TAU * float(i) / n
			pts.append(center + Vector2(sin(a), -cos(a)) * r)
	else:
		var rc: Rect2 = BossFrames.RECT_WIN.grow(d)
		var c: float = maxf(2.0, BossFrames.RECT_CHAMFER + d * 0.4142)
		var corners: Array[Vector2] = [Vector2(rc.get_center().x, rc.position.y), Vector2(rc.end.x - c, rc.position.y),
			Vector2(rc.end.x, rc.position.y + c), Vector2(rc.end.x, rc.end.y - c), Vector2(rc.end.x - c, rc.end.y),
			Vector2(rc.position.x + c, rc.end.y), Vector2(rc.position.x, rc.end.y - c), Vector2(rc.position.x, rc.position.y + c),
			Vector2(rc.position.x + c, rc.position.y)]
		for i in corners.size():
			var a: Vector2 = corners[i]
			var b: Vector2 = corners[(i + 1) % corners.size()]
			var steps: int = maxi(1, int(a.distance_to(b) / 3.0))
			for k in steps:
				pts.append(a.lerp(b, float(k) / steps))
	var cum := PackedFloat32Array([0.0])
	for i in pts.size():
		cum.append(cum[i] + pts[i].distance_to(pts[(i + 1) % pts.size()]))
	_cache[key] = [pts, cum]
	return _cache[key]


static func round_to(x: float) -> float:
	return snappedf(x, 0.1)


func perimeter(d: float) -> float:
	var cum: PackedFloat32Array = _data(d)[1]
	return cum[cum.size() - 1]


## {p, n (outward normal), tan (clockwise tangent)} at t on the outline at offset d.
func sample(t: float, d: float) -> Dictionary:
	var dat: Array = _data(d)
	var pts: PackedVector2Array = dat[0]
	var cum: PackedFloat32Array = dat[1]
	var s: float = fposmod(t, 1.0) * cum[cum.size() - 1]
	var lo: int = 0
	var hi: int = pts.size()
	while hi - lo > 1:
		var mid: int = (lo + hi) / 2
		if cum[mid] <= s:
			lo = mid
		else:
			hi = mid
	var a: Vector2 = pts[lo]
	var b: Vector2 = pts[(lo + 1) % pts.size()]
	var seg: float = maxf(0.0001, cum[lo + 1] - cum[lo])
	var p: Vector2 = a.lerp(b, (s - cum[lo]) / seg)
	var tan: Vector2 = (b - a).normalized()
	if is_round:
		var n: Vector2 = (p - center).normalized()
		return {"p": p, "n": n, "tan": Vector2(-n.y, n.x)}
	return {"p": p, "n": Vector2(tan.y, -tan.x), "tan": tan}


## Point at t, offset d, plus a sideways shift along the normal (wobble).
func at(t: float, d: float) -> Vector2:
	return sample(t, d)["p"]


## Path of the band between offsets d0 < d1 (evenodd ring).
func band_d(d0: float, d1: float) -> String:
	var inner: PackedVector2Array = outline(d0)
	inner.reverse()
	return SvgDoc.poly_d(outline(d1)) + " " + SvgDoc.poly_d(inner)


func outline_d(d: float) -> String:
	return SvgDoc.poly_d(outline(d))


## Vertical extent of the outline at d (for top-to-bottom metal gradients).
func y_range(d: float) -> Vector2:
	if is_round:
		return Vector2(center.y - BossFrames.ROUND_WIN_R - d, center.y + BossFrames.ROUND_WIN_R + d)
	var rc: Rect2 = BossFrames.RECT_WIN.grow(d)
	return Vector2(rc.position.y, rc.end.y)


## t of the evenly spaced positions of n items (first at t0).
static func spread(n: int, t0: float = 0.0) -> Array[float]:
	var out: Array[float] = []
	for i in n:
		out.append(fposmod(t0 + float(i) / n, 1.0))
	return out


## Strip along the outline from t0 to t1 (clockwise) centred at d, width w0 at t0 tapering to w1 at t1, with a sideways
## wobble (amp, waves). Used for ropes, dragon bodies, wind trails.
func strip(t0: float, t1: float, d: float, w0: float, w1: float, amp: float = 0.0, waves: float = 0.0, steps: int = 0) -> PackedVector2Array:
	if t1 < t0:
		t1 += 1.0
	var n: int = steps if steps > 0 else maxi(8, int(perimeter(d) * (t1 - t0) / 4.0))
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for i in n + 1:
		var u: float = float(i) / n
		var t: float = lerpf(t0, t1, u)
		var dd: float = d + amp * sin(u * waves * TAU)
		var sm: Dictionary = sample(t, dd)
		var hw: float = lerpf(w0, w1, u) * 0.5
		left.append(sm["p"] + sm["n"] * hw)
		right.append(sm["p"] - sm["n"] * hw)
	right.reverse()
	left.append_array(right)
	return left
