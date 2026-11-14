extends SceneTree
## T-391: where the painted displays of the Meshy instrument clusters are in the MODEL space of the .glb (to put the
## game's own readouts on top). For each texture point (pixel of the 1024 albedo) it finds the triangle whose UV holds
## it and interpolates the 3D position; a circle gives centre + the 3D directions of +u / +v (the island can be turned).
## godot --headless --path game -s res://tools_dev/probe_t391_cluster.gd
## Output lines: PROBE_T391 <model> <name> c=(x,y,z) eu=(...) ev=(...) n=(...)  (eu/ev = 3D metres per texture pixel)

const DIR := "res://assets/vehicles/dekotora/interior/meshy/"
## [model, name, centre px, radius px] (pixels of the 1024 albedo; see docs/capturas/novos/interior/)
const REGIONS: Array = [
	["cluster_digital_t390", "speed", Vector2(607, 660), 58.0],
	["cluster_digital_t390", "rpm", Vector2(607, 887), 58.0],
	["cluster_digital_t390", "gear", Vector2(577, 765), 14.0],
	["cluster_hybrid_t390", "tacho", Vector2(332, 200), 72.0],
	["cluster_hybrid_t390", "speed", Vector2(760, 225), 72.0],
	["cluster_hybrid_t390", "tacho_a", Vector2(332, 240), 30.0],
	["cluster_hybrid_t390", "tacho_b", Vector2(300, 200), 30.0],
	["cluster_hybrid_t390", "speed_a", Vector2(760, 265), 30.0],
	["cluster_hybrid_t390", "speed_b", Vector2(800, 225), 30.0],
	["cluster_hybrid_t390", "gear", Vector2(17, 197), 11.0],
]


func _init() -> void:
	for r in REGIONS:
		var tris: Array = _tris(DIR + String(r[0]) + ".glb")
		var c: Vector2 = r[2]
		var px: float = r[3]
		var p0: Variant = _at(tris, c / 1024.0)
		var pu: Variant = _at(tris, (c + Vector2(px, 0)) / 1024.0)
		var pv: Variant = _at(tris, (c + Vector2(0, px)) / 1024.0)
		var pu2: Variant = _at(tris, (c - Vector2(px, 0)) / 1024.0)
		var pv2: Variant = _at(tris, (c - Vector2(0, px)) / 1024.0)
		if p0 == null:
			print("PROBE_T391 %s %s: centre not on the mesh" % [r[0], r[1]])
			continue
		var eu: Vector3 = ((pu if pu != null else p0) - (pu2 if pu2 != null else p0)) / (2.0 * px)
		var ev: Vector3 = ((pv if pv != null else p0) - (pv2 if pv2 != null else p0)) / (2.0 * px)
		print("PROBE_T391 %s %s c=%s eu=%s ev=%s n=%s r_m=%.4f hits=%s" % [r[0], r[1], _f(p0), _f(eu * 1000.0), _f(ev * 1000.0),
				_f(eu.cross(ev).normalized()), eu.length() * px, [pu != null, pv != null, pu2 != null, pv2 != null]])
	quit()


static func _f(v: Vector3) -> String:
	return "(%.4f, %.4f, %.4f)" % [v.x, v.y, v.z]


static func _tris(path: String) -> Array:
	var ps: PackedScene = load(path) as PackedScene
	var root: Node = ps.instantiate()
	var out: Array = []
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var m: Mesh = (mi as MeshInstance3D).mesh
		var xf: Transform3D = (mi as MeshInstance3D).transform
		for s in m.get_surface_count():
			var arr: Array = m.surface_get_arrays(s)
			var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var uv: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
			for t in range(0, idx.size(), 3):
				out.append([xf * v[idx[t]], xf * v[idx[t + 1]], xf * v[idx[t + 2]], uv[idx[t]], uv[idx[t + 1]], uv[idx[t + 2]]])
	root.free()
	return out


## 3D point of a UV (null when no triangle holds it). The front face wins (largest z).
static func _at(tris: Array, p: Vector2) -> Variant:
	var best: Variant = null
	for t in tris:
		var a: Vector2 = t[3]
		var b: Vector2 = t[4]
		var c: Vector2 = t[5]
		var d: float = (b.y - c.y) * (a.x - c.x) + (c.x - b.x) * (a.y - c.y)
		if absf(d) < 1e-12:
			continue
		var w0: float = ((b.y - c.y) * (p.x - c.x) + (c.x - b.x) * (p.y - c.y)) / d
		var w1: float = ((c.y - a.y) * (p.x - c.x) + (a.x - c.x) * (p.y - c.y)) / d
		var w2: float = 1.0 - w0 - w1
		if w0 >= -1e-4 and w1 >= -1e-4 and w2 >= -1e-4:
			var q: Vector3 = (t[0] as Vector3) * w0 + (t[1] as Vector3) * w1 + (t[2] as Vector3) * w2
			if best == null or q.z > (best as Vector3).z:
				best = q
	return best
