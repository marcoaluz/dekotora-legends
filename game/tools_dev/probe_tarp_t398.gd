extends SceneTree
## T-398: sonda da lona (sem tela). Lista as malhas/superficies de cada carga lonada com material, triangulos e caixa
## (espaco do modelo). Uso: godot --headless --path game -s res://tools_dev/probe_tarp_t398.gd -- [--body=tarp] [--cab=chata] [--all]

func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var bodies: Array = ["tarp", "graneleira", "dump"]
	var cab: String = "chata"
	var all: bool = false
	for a in args:
		if a.begins_with("--body="):
			bodies = [a.substr(7)]
		elif a.begins_with("--cab="):
			cab = a.substr(6)
		elif a == "--all":
			all = true
	for b in bodies:
		var tn: GDScript = load("res://scripts/truck/truck_node.gd")
		var model: Node3D = tn.instantiate_model(b, cab)
		if model == null:
			print("PROBE_TARP ", b, " sem modelo")
			continue
		print("PROBE_TARP body=", b, " cab=", cab, " path=", tn.model_path(b, cab))
		_walk(model, model, all)
		model.free()
	quit()


func _walk(n: Node, model: Node3D, all: bool) -> void:
	if n is MeshInstance3D:
		var mi: MeshInstance3D = n
		if mi.mesh != null:
			var xf: Transform3D = _xf(mi, model)
			for s in mi.mesh.get_surface_count():
				var mat: Material = mi.get_active_material(s)
				var mn: String = mat.resource_name if mat != null else "-"
				var low: String = (mn + " " + String(mi.name)).to_lower()
				if not all and not ("tarp" in low or "lona" in low or "rope" in low or "plastic" in low or "canvas" in low or "cloth" in low):
					continue
				var arr: Array = mi.mesh.surface_get_arrays(s)
				var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
				var box := AABB(xf * vs[0], Vector3.ZERO)
				for v in vs:
					box = box.expand(xf * v)
				var idx = arr[Mesh.ARRAY_INDEX]
				var tris: int = (idx.size() if idx != null else vs.size()) / 3
				var col := ""
				if mat is StandardMaterial3D:
					var sm: StandardMaterial3D = mat
					col = " albedo=%s tex=%s rough=%.2f nrm=%s" % [sm.albedo_color.to_html(false), str(sm.albedo_texture != null), sm.roughness, str(sm.normal_enabled)]
				print("  mesh=%s surf=%d mat=%s tris=%d verts=%d box=%s..%s%s" % [mi.name, s, mn, tris, vs.size(),
						str(box.position.snapped(Vector3.ONE * 0.01)), str(box.end.snapped(Vector3.ONE * 0.01)), col])
	for c in n.get_children():
		_walk(c, model, all)


func _xf(n: Node3D, model: Node3D) -> Transform3D:
	var t: Transform3D = Transform3D.IDENTITY
	var c: Node = n
	while c != null and c != model:
		if c is Node3D:
			t = (c as Node3D).transform * t
		c = c.get_parent()
	return t
