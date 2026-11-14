extends SceneTree
## T-392 probe: vertex profile of the wall clock (dial plane) and of the route map (front relief), from the .glb.

func _init() -> void:
	for id in ["wall_clock", "route_map", "wall_fan"]:
		var n: Node = (load("res://assets/props/workshop/%s.glb" % id) as PackedScene).instantiate()
		for mi in n.find_children("*", "MeshInstance3D", true, false):
			var m: Mesh = (mi as MeshInstance3D).mesh
			var a: Array = m.surface_get_arrays(0)
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var xf: Transform3D = (mi as MeshInstance3D).transform
			var bins: Dictionary = {}
			for p in v:
				var q: Vector3 = xf * p
				var r: float = Vector2(q.x, q.y).length()
				var k: int = int(r / 0.01)
				if not bins.has(k):
					bins[k] = [9.0, -9.0, 0]
				bins[k][0] = minf(bins[k][0], q.z)
				bins[k][1] = maxf(bins[k][1], q.z)
				bins[k][2] += 1
			print(id, " node=", mi.name, " xf=", xf.origin, " verts=", v.size(), " mat=", m.surface_get_material(0))
			var ks: Array = bins.keys()
			ks.sort()
			for k in ks:
				print("  r=%.2f zmin=%.4f zmax=%.4f n=%d" % [k * 0.01, bins[k][0], bins[k][1], bins[k][2]])
		n.free()
	quit()
