extends SceneTree
## T-325 probe: every mesh of a .glb whose AABB crosses the windshield area (-- --model=res://...glb --y=2.3 --z=-11.2).


func _init() -> void:
	var path: String = ""
	var y: float = 2.3
	var z: float = -11.2
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--model="):
			path = a.substr(8)
		elif a.begins_with("--y="):
			y = float(a.substr(4))
		elif a.begins_with("--z="):
			z = float(a.substr(4))
	var root: Node = (load(path) as PackedScene).instantiate()
	_walk(root, y, z)
	root.free()
	quit()


func _walk(n: Node, y: float, z: float) -> void:
	var mi: MeshInstance3D = n as MeshInstance3D
	if mi != null and mi.mesh != null:
		var box: AABB = mi.mesh.get_aabb()
		var mats: Array[String] = []
		for s in mi.mesh.get_surface_count():
			var m: Material = mi.get_active_material(s)
			mats.append(m.resource_name if m != null else "?")
		var p := Vector3(0.3, y, z)
		print("%s %s %s %s tris=%d" % ["*" if box.grow(0.05).has_point(p) else " ", mi.name, mats, box,
				mi.mesh.surface_get_array_len(0) / 3 if mi.mesh.get_surface_count() > 0 else 0])
	for c in n.get_children():
		_walk(c, y, z)
