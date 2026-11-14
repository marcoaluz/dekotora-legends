extends SceneTree
## T-398: mede a lona estampada sem tela: tempo da medida por raios, colunas x linhas e triangulos de cada face, por carga
## e cabine. Linhas `TARP_T398 body=.. cab=.. face=.. cols=.. rows=.. tris=.. ms=..`.
## godot --headless --path game -s res://tools_dev/probe_tarp_skin_t398.gd -- [--bodies=tarp,graneleira,dump] [--cabs=chata,jac]

func _init() -> void:
	var bodies: PackedStringArray = ["tarp", "graneleira", "dump"]
	var cabs: PackedStringArray = ["chata", "jac", "curta", "americana", "flat_wide", "flat_quad"]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--bodies="):
			bodies = a.substr(9).split(",", false)
		elif a.begins_with("--cabs="):
			cabs = a.substr(7).split(",", false)
	var tn: GDScript = load("res://scripts/truck/truck_node.gd")
	var art: Dictionary = {"aspect": 3.0, "tex": "", "focus": [0.5, 0.5]}
	for b in bodies:
		for c in cabs:
			var model: Node3D = tn.instantiate_model(b, c)
			if model == null:
				continue
			if b == "dump":                           # a lona da cacamba e feita no jogo
				var mount: Node3D = model.find_child("SOCKET_dump_cover", true, false) as Node3D
				var stem0: String = String(tn.model_path(b, c)).get_file().get_basename()
				var bed: Dictionary = TruckSockets.socket(TruckSockets.for_model(tn.model_path(b, c)).get("sockets", {}) if false else {}, "dump_cover")
				var data: Dictionary = TruckSockets.for_model(tn.model_path(b, c))
				bed = TruckSockets.socket(data.get("sockets", {}), "dump_cover").get("bed", {})
				if mount != null and not bed.is_empty():
					var node: Node3D = DumpCover.build(bed)
					mount.add_child(node)
					node.position = -mount.position
				else:
					print("TARP_T398 body=%s cab=%s sem lona da cacamba (%s)" % [b, c, stem0])
			var stem: String = String(tn.model_path(b, c)).get_file().get_basename()
			var box: Dictionary = (TruckSockets.for_model(tn.model_path(b, c)).get("measure", {}) as Dictionary).get("box", {})
			var t0: int = Time.get_ticks_usec()
			var faces: Dictionary = TarpMeasure.measure(model, b, stem + "|" + b, box)
			var ms: float = (Time.get_ticks_usec() - t0) / 1000.0
			var total: int = 0
			for f in faces:
				var fd: Dictionary = faces[f]
				var ext: Rect2 = TarpSkin._extent(fd)
				var mesh: ArrayMesh = TarpSkin.build_mesh(fd, art, Rect2(0, 0, 1, 1), ext, 0.004)
				var tris: int = 0
				for s in mesh.get_surface_count():
					var arr: Array = mesh.surface_get_arrays(s)
					var idx = arr[Mesh.ARRAY_INDEX]
					tris += (idx.size() if idx != null else (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
				total += tris
				var bad: int = 0
				for o in (fd["ok"] as PackedByteArray):
					bad += 1 if o == 0 else 0
				print("TARP_T398 body=%s cab=%s face=%s cols=%d rows=%d tris=%d buracos=%d area=%.2fx%.2f m ridges=%d" % [b, c, f,
						int(fd["cols"]), int(fd["rows"]), tris, bad, ext.size.x, ext.size.y, (fd["ridges"] as PackedFloat32Array).size()])
			print("TARP_T398 body=%s cab=%s faces=%d tris=%d medida_ms=%.1f" % [b, c, faces.size(), total, ms])
			model.free()
	quit()
