extends SceneTree
## T-526: geometric audit of the chrome "seat" (ChromeMatcap/ChromeHall: chrome faces turned up get the depth of the
## plane 6 mm lower). Lists, for every .glb that can get the chrome material, the visible faces (turned up) that sit
## from 0 to `seat` UNDER a chrome face turned up, overlapping it seen from above:
##   FLUSH  (|gap| < 0.5 mm): the z-fight that the seat fixes (now the other face always wins, as drawn);
##   REVEAL (0.5 mm .. seat): a face that was hidden by the chrome and now shows through (the risk to check).
## Usage: godot --headless --path game -s res://tools_dev/chrome_seat_audit_t526.gd [-- --dir=res://... --seat=0.006
##        --out=ABS.txt]
## Prints AUDIT_T526 lines; exit code 0. Pure geometry (no render).

const TARGETS: Array[String] = ["chrome", "paint_gold", "tank_shell"]
const UP: float = 0.9
const FLUSH: float = 0.0005
const MIN_AREA: float = 0.0001              # 1 cm2 seen from above

var seat: float = 0.006


func _initialize() -> void:
	var dirs: Array[String] = ["res://assets/vehicles/dekotora/"]
	var out_path: String = ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dir="):
			dirs = [a.substr(6)]
		elif a.begins_with("--seat="):
			seat = float(a.substr(7))
		elif a.begins_with("--out="):
			out_path = a.substr(6)
	var files: Array[String] = []
	for d in dirs:
		_collect(d, files)
	files.sort()
	var lines: PackedStringArray = []
	var n_chrome: int = 0
	var n_flush: int = 0
	var n_reveal: int = 0
	for f in files:
		var res: Dictionary = audit_file(f, seat)
		if int(res["chrome_up"]) == 0:
			continue
		n_chrome += 1
		for p in res["pairs"]:
			var d: Dictionary = p
			var kind: String = "FLUSH" if absf(float(d["gap"])) < FLUSH else "REVEAL"
			if kind == "FLUSH":
				n_flush += 1
			else:
				n_reveal += 1
			lines.append("%s %s | chrome %s/%s y=%.4f | under %s/%s gap=%.2fmm area=%.1fcm2 at(x,z)=%.2f,%.2f" % [kind, f.get_file(),
					d["c_node"], d["c_mat"], float(d["y"]), d["o_node"], d["o_mat"], float(d["gap"]) * 1000.0,
					float(d["area"]) * 10000.0, (d["at"] as Vector2).x, (d["at"] as Vector2).y])
	var head: String = "AUDIT_T526 files=%d with_chrome_up=%d flush_pairs=%d reveal_pairs=%d seat=%.4f" % [
			files.size(), n_chrome, n_flush, n_reveal, seat]
	print(head)
	for l in lines:
		print("  ", l)
	if out_path != "":
		var fa := FileAccess.open(out_path, FileAccess.WRITE)
		fa.store_line(head)
		for l in lines:
			fa.store_line(l)
	quit(0)


func _collect(dir: String, out: Array[String]) -> void:
	var da := DirAccess.open(dir)
	if da == null:
		return
	for f in da.get_files():
		if f.ends_with(".glb"):
			out.append(dir.path_join(f))
	for sub in da.get_directories():
		if not sub.begins_with("_"):
			_collect(dir.path_join(sub), out)


## Triangles of one .glb in the scene root space: {chrome_up: int, pairs: Array[Dictionary]}.
static func audit_file(path: String, seat_m: float) -> Dictionary:
	var ps: PackedScene = load(path) as PackedScene
	if ps == null:
		return {"chrome_up": 0, "pairs": []}
	var root: Node3D = ps.instantiate() as Node3D
	var chrome: Array = []                   # [tri(3 Vector3), node, mat]
	var other: Array = []
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		if m.mesh == null or not m.visible:
			continue
		var xf: Transform3D = _xf_to_root(m, root)
		for s in m.mesh.get_surface_count():
			var mat: Material = m.get_surface_override_material(s)
			if mat == null:
				mat = m.mesh.surface_get_material(s)
			var mname: String = mat.resource_name if mat != null else ""
			var is_chrome: bool = TARGETS.has(mname)
			var arr: Array = m.mesh.surface_get_arrays(s)
			var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var nrm: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var count: int = idx.size() if idx.size() > 0 else v.size()
			for t in range(0, count - 2, 3):
				var i0: int = idx[t] if idx.size() > 0 else t
				var i1: int = idx[t + 1] if idx.size() > 0 else t + 1
				var i2: int = idx[t + 2] if idx.size() > 0 else t + 2
				var a: Vector3 = xf * v[i0]
				var b: Vector3 = xf * v[i1]
				var c: Vector3 = xf * v[i2]
				var nsum: Vector3 = xf.basis * (nrm[i0] + nrm[i1] + nrm[i2]) if nrm.size() > 0 else (b - a).cross(c - a)
				if nsum.length() < 1e-9:
					continue
				var ny: float = nsum.normalized().y
				if is_chrome and ny > UP:
					chrome.append([a, b, c, m.name, mname])
				elif ny > 0.2:                   # visible from above (not moved by the seat)
					other.append([a, b, c, m.name, mname])
	root.free()
	var pairs: Array = []
	var seen: Dictionary = {}
	for ct in chrome:
		var cmin := Vector2(minf(ct[0].x, minf(ct[1].x, ct[2].x)), minf(ct[0].z, minf(ct[1].z, ct[2].z)))
		var cmax := Vector2(maxf(ct[0].x, maxf(ct[1].x, ct[2].x)), maxf(ct[0].z, maxf(ct[1].z, ct[2].z)))
		var cy_lo: float = minf(ct[0].y, minf(ct[1].y, ct[2].y))
		var cy_hi: float = maxf(ct[0].y, maxf(ct[1].y, ct[2].y))
		for ot in other:
			var oy_lo: float = minf(ot[0].y, minf(ot[1].y, ot[2].y))
			var oy_hi: float = maxf(ot[0].y, maxf(ot[1].y, ot[2].y))
			if oy_hi < cy_lo - seat_m - 0.002 or oy_lo > cy_hi + 0.002:
				continue
			var omin := Vector2(minf(ot[0].x, minf(ot[1].x, ot[2].x)), minf(ot[0].z, minf(ot[1].z, ot[2].z)))
			var omax := Vector2(maxf(ot[0].x, maxf(ot[1].x, ot[2].x)), maxf(ot[0].z, maxf(ot[1].z, ot[2].z)))
			if omin.x >= cmax.x or omax.x <= cmin.x or omin.y >= cmax.y or omax.y <= cmin.y:
				continue
			var poly: PackedVector2Array = _clip([_xz(ct[0]), _xz(ct[1]), _xz(ct[2])], [_xz(ot[0]), _xz(ot[1]), _xz(ot[2])])
			var area: float = _area(poly)
			if area < MIN_AREA:
				continue
			# gap = chrome height - other height over the overlap (worst point): in (−0.5 mm, seat] = affected
			var gap_min: float = INF
			for p in poly:
				var g: float = _plane_y(ct, p) - _plane_y(ot, p)
				gap_min = minf(gap_min, g)
			if gap_min <= -FLUSH or gap_min > seat_m:
				continue
			var key: String = "%s|%s|%s|%s|%.4f" % [ct[3], ct[4], ot[3], ot[4], snappedf(gap_min, 0.0005)]
			if seen.has(key):
				seen[key]["area"] = float(seen[key]["area"]) + area
				continue
			var cen := Vector2.ZERO
			for p in poly:
				cen += p / poly.size()
			var d: Dictionary = {"c_node": ct[3], "c_mat": ct[4], "o_node": ot[3], "o_mat": ot[4], "gap": gap_min,
					"area": area, "y": (cy_lo + cy_hi) * 0.5, "at": cen}
			seen[key] = d
			pairs.append(d)
	return {"chrome_up": chrome.size(), "pairs": pairs}


static func _xf_to_root(n: Node3D, root: Node3D) -> Transform3D:
	var xf: Transform3D = Transform3D.IDENTITY
	var cur: Node = n
	while cur != null and cur != root:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf


static func _xz(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


## Height of the triangle's plane over the point (x, z).
static func _plane_y(t: Array, p: Vector2) -> float:
	var a: Vector3 = t[0]
	var n: Vector3 = (t[1] - a).cross(t[2] - a)
	if absf(n.y) < 1e-9:
		return maxf(a.y, maxf(t[1].y, t[2].y))
	return a.y - (n.x * (p.x - a.x) + n.z * (p.y - a.z)) / n.y


static func _area(poly: PackedVector2Array) -> float:
	var s: float = 0.0
	for i in poly.size():
		var a: Vector2 = poly[i]
		var b: Vector2 = poly[(i + 1) % poly.size()]
		s += a.x * b.y - b.x * a.y
	return absf(s) * 0.5


## Convex clip (Sutherland-Hodgman) of triangle `subject` by triangle `clipper` (any winding).
static func _clip(subject: Array, clipper: Array) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array(subject)
	var c0: Vector2 = clipper[0]
	var c1: Vector2 = clipper[1]
	var c2: Vector2 = clipper[2]
	var orient: float = signf((c1 - c0).cross(c2 - c0))
	if orient == 0.0:
		return PackedVector2Array()
	for e in 3:
		var p: Vector2 = clipper[e]
		var q: Vector2 = clipper[(e + 1) % 3]
		var inp: PackedVector2Array = out
		out = PackedVector2Array()
		if inp.is_empty():
			break
		for i in inp.size():
			var cur: Vector2 = inp[i]
			var prev: Vector2 = inp[(i + inp.size() - 1) % inp.size()]
			var cin: bool = orient * (q - p).cross(cur - p) >= 0.0
			var pin: bool = orient * (q - p).cross(prev - p) >= 0.0
			if cin:
				if not pin:
					out.append(_isect(prev, cur, p, q))
				out.append(cur)
			elif pin:
				out.append(_isect(prev, cur, p, q))
	return out


static func _isect(a: Vector2, b: Vector2, p: Vector2, q: Vector2) -> Vector2:
	var r: Vector2 = b - a
	var s: Vector2 = q - p
	var den: float = r.cross(s)
	if absf(den) < 1e-12:
		return a
	return a + r * ((p - a).cross(s) / den)
