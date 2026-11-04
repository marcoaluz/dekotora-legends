extends SceneTree
## T-288: numbers of the 6 Gleditsias (LOD0/LOD1): height, crown box, trunk bottom, leaf-card count and how much of the
## crown silhouette is covered (side view, 64 x 64 grid of rays against the leaf triangles, alpha ignored).
## Usage: godot --headless --path game -s res://tools_dev/probe_trees_t288.gd [-- --only=tree_leafy_d,...]

const ALL: Array[String] = ["tree_leafy", "tree_leafy_b", "tree_leafy_c", "tree_leafy_d", "tree_leafy_e", "tree_leafy_f"]


func _init() -> void:
	var names: Array[String] = ALL.duplicate()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			names.assign(a.substr(7).split(","))
	for n in names:
		for suf in ["", "_lod1"]:
			_probe(n + suf)
	quit(0)


func _probe(name: String) -> void:
	var m: ArrayMesh = BackdropKit.tree_mesh_of(name, TimeOfDay.by_id(&"day"))
	var bark_lo: float = INF
	var bark_hi: float = -INF
	var leaf_box := AABB()
	var leaf_first: bool = true
	var leaf_tris: int = 0
	var bark_tris: int = 0
	var tris: Array[PackedVector3Array] = []
	for s in m.get_surface_count():
		var arr: Array = m.surface_get_arrays(s)
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var is_leaf: bool = m.surface_get_material(s) != null and m.surface_get_material(s).albedo_texture != null
		var nt: int = (idx.size() if idx.size() > 0 else v.size()) / 3
		if is_leaf:
			leaf_tris += nt
			for p in v:
				if leaf_first:
					leaf_box = AABB(p, Vector3.ZERO)
					leaf_first = false
				else:
					leaf_box = leaf_box.expand(p)
			for t in nt:
				var a: int = idx[t * 3] if idx.size() > 0 else t * 3
				var b: int = idx[t * 3 + 1] if idx.size() > 0 else t * 3 + 1
				var c: int = idx[t * 3 + 2] if idx.size() > 0 else t * 3 + 2
				tris.append(PackedVector3Array([v[a], v[b], v[c]]))
		else:
			bark_tris += nt
			for p in v:
				bark_lo = minf(bark_lo, p.y)
				bark_hi = maxf(bark_hi, p.y)
	# coverage: side view along -Z, grid over the leaf box (x, y)
	var cov: int = 0
	var N: int = 32
	for iy in N:
		for ix in N:
			var x: float = leaf_box.position.x + (ix + 0.5) / N * leaf_box.size.x
			var y: float = leaf_box.position.y + (iy + 0.5) / N * leaf_box.size.y
			var o := Vector3(x, y, leaf_box.end.z + 1.0)
			for t in tris:
				if Geometry3D.ray_intersects_triangle(o, Vector3(0, 0, -1), t[0], t[1], t[2]) != null:
					cov += 1
					break
	print("TREE %s bark_tris=%d leaf_tris=%d bark_y=%.2f..%.2f crown_y=%.2f..%.2f crown_w=%.2fx%.2f cover=%.0f%%" % [
		name, bark_tris, leaf_tris, bark_lo, bark_hi, leaf_box.position.y, leaf_box.end.y, leaf_box.size.x,
		leaf_box.size.z, 100.0 * cov / float(N * N)])
