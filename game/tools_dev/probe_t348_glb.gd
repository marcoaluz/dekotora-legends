extends SceneTree
## T-348: lists the nodes / surfaces / materials of the interior .glb files.
## godot --headless --path game -s res://tools_dev/probe_t348_glb.gd

const FILES: Array[String] = ["res://assets/vehicles/dekotora/interior/wheel_t348.glb",
		"res://assets/vehicles/dekotora/interior/hand_t348.glb", "res://assets/vehicles/dekotora/interior/interior_kit_t348.glb"]


func _init() -> void:
	for f in FILES:
		var ps: PackedScene = load(f)
		var root: Node = ps.instantiate()
		_walk(root, f.get_file())
		root.free()
	quit()


func _walk(n: Node, tag: String) -> void:
	var mi: MeshInstance3D = n as MeshInstance3D
	if mi != null and mi.mesh != null:
		var info: Array = []
		for s in mi.mesh.get_surface_count():
			var m: Material = mi.mesh.surface_get_material(s)
			var arr: Array = mi.mesh.surface_get_arrays(s)
			info.append("%s(v=%d col=%s)" % [m.resource_name if m else "?", (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(), arr[Mesh.ARRAY_COLOR] != null])
		print("GLB %s %s %s" % [tag, mi.name, info])
	for c in n.get_children():
		_walk(c, tag)
