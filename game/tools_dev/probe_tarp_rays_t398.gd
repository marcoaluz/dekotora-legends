extends SceneTree
## T-398: raios horizontais/verticais contra cada malha de uma carga (o que fica por fora da lona). Sem tela.
## godot --headless --path game -s res://tools_dev/probe_tarp_rays_t398.gd -- --body=graneleira [--cab=chata] [--z=-4] [--x=0]

func _init() -> void:
	var body: String = "graneleira"
	var cab: String = "chata"
	var z: float = -4.0
	var x: float = 0.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--body="):
			body = a.substr(7)
		elif a.begins_with("--cab="):
			cab = a.substr(6)
		elif a.begins_with("--z="):
			z = float(a.substr(4))
		elif a.begins_with("--x="):
			x = float(a.substr(4))
	var tn: GDScript = load("res://scripts/truck/truck_node.gd")
	var model: Node3D = tn.instantiate_model(body, cab)
	var tms: Array = []
	_collect(model, model, tms)
	print("side rays (from +x) at z=", z)
	for i in 18:
		var y: float = 1.7 + i * 0.1
		print("  y=%.2f %s" % [y, _hits(tms, Vector3(3, y, z), Vector3(-1, 0, 0))])
	print("top rays (from above) at x=", x)
	for i in 21:
		var zz: float = -8.4 + i * 0.42
		print("  z=%.2f %s" % [zz, _hits(tms, Vector3(x, 6, zz), Vector3(0, -1, 0))])
	print("rear rays (from +z) at x=", x)
	for i in 16:
		var y: float = 1.7 + i * 0.1
		print("  y=%.2f %s" % [y, _hits(tms, Vector3(x, y, 3), Vector3(0, 0, -1))])
	model.free()
	quit()


func _hits(tms: Array, from: Vector3, dir: Vector3) -> String:
	var out: Array = []
	for t in tms:
		var r: Dictionary = (t[1] as TriangleMesh).intersect_ray(from, dir)
		if not r.is_empty():
			out.append([from.distance_to(r["position"]), "%s@%s" % [t[0], str((r["position"] as Vector3).snapped(Vector3.ONE * 0.01))]])
	out.sort_custom(func(a, b) -> bool: return a[0] < b[0])
	var s: PackedStringArray = []
	for o in out.slice(0, 3):
		s.append(o[1])
	return ", ".join(s)


func _collect(n: Node, model: Node3D, out: Array) -> void:
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		var mi: MeshInstance3D = n
		var xf: Transform3D = Transform3D.IDENTITY
		var c: Node = n
		while c != null and c != model:
			if c is Node3D:
				xf = (c as Node3D).transform * xf
			c = c.get_parent()
		var faces: PackedVector3Array = mi.mesh.get_faces()
		for i in faces.size():
			faces[i] = xf * faces[i]
		var tm := TriangleMesh.new()
		tm.create_from_faces(faces)
		out.append([String(mi.name), tm])
	for ch in n.get_children():
		_collect(ch, model, out)
