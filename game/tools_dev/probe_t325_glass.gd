extends SceneTree
## T-325 probe: lists the glass surfaces of a truck .glb (name, material, AABB). -- --model=res://...glb


func _init() -> void:
	var path: String = "res://assets/vehicles/dekotora/truck/dekotora_truck_base_chata.glb"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--model="):
			path = a.substr(8)
	var ps: PackedScene = load(path)
	var root: Node = ps.instantiate()
	_walk(root, root)
	root.free()
	quit()


func _walk(n: Node, root: Node) -> void:
	var mi: MeshInstance3D = n as MeshInstance3D
	if mi != null and mi.mesh != null:
		for s in mi.mesh.get_surface_count():
			var m: Material = mi.get_active_material(s)
			var nm: String = m.resource_name if m != null else "?"
			if nm.to_lower().contains("glass") or nm.to_lower().contains("window") or String(mi.name).to_lower().contains("glass"):
				var bm := m as BaseMaterial3D
				print("%s surf %d mat=%s aabb=%s transp=%s cull=%s albedo=%s" % [mi.name, s, nm, mi.mesh.get_aabb(),
					bm.transparency if bm else -1, bm.cull_mode if bm else -1, bm.albedo_color if bm else Color()])
	for c in n.get_children():
		_walk(c, root)
