extends SceneTree
## Sonda da T-272 etapa 2 (caminhao de fabrica limpo). Sem tela.
## Lista as pecas soltas (LampMesh.pieces) das malhas do caminhao de fabrica, por material, com centro e tamanho em
## metros do caminhao (x lado, y altura, z: traseira do bau = 0, frente negativa).
## Uso: godot --headless --path game -s res://tools_dev/probe_t272.gd -- --truck=base:chata [--mats=lamp_,andon_panel]
##        [--clean] (depois da limpeza StockClean: o que sobrou) [--all] (todas as 56 combinacoes, so a contagem)

const LIT_DEFAULT: Array[String] = ["lamp_", "andon_panel"]


func _initialize() -> void:
	var truck: String = "base:chata"
	var mats: Array[String] = LIT_DEFAULT.duplicate()
	var clean: bool = false
	var all: bool = false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--truck="):
			truck = a.get_slice("=", 1)
		elif a.begins_with("--mats="):
			mats.clear()
			for s in a.get_slice("=", 1).split(","):
				mats.append(s)
		elif a == "--clean":
			clean = true
		elif a == "--all":
			all = true
	if all:
		_all(clean)
	else:
		_one(truck.get_slice(":", 0), truck.get_slice(":", 1), mats, clean)
	quit(0)


func _combos() -> Array:
	var out: Array = []
	for b in ["base", "leve", "longo", "graneleira", "alubox", "tarp", "pinkbox", "tanker", "dump"]:
		for c in CabCatalog.IDS:
			out.append([b, c])
	out.append(["canter", "canter"])
	return out


func _model(body: String, cab: String, clean: bool) -> Node3D:
	var m: Node3D = TruckNode.instantiate_model(body, cab)
	if m == null:
		return null
	var path: String = TruckNode.model_path(body, cab)
	var data: Dictionary = TruckSockets.for_model(path)
	if TruckKit.uses_kit(body, CabCatalog.normalize(cab)):     # LODs do kit (como o TruckNode._attach_lods)
		for k in 2:
			var lod: Node3D = TruckKit.lod(body, CabCatalog.normalize(cab), k + 1)
			if lod != null:
				lod.name = "LOD%d" % (k + 1)
				for mi in lod.find_children("*", "MeshInstance3D", true, false):
					mi.set_meta("lod", k + 1)
				m.add_child(lod)
	if clean:
		RearDoorLamps.strip(m, data)
		print("  STRIP ", StockClean.strip(m, data))
	return m


func _one(body: String, cab: String, mats: Array[String], clean: bool) -> void:
	var m: Node3D = _model(body, cab, clean)
	if m == null:
		print("sem modelo ", body, ":", cab)
		return
	print("TRUCK ", body, ":", cab, " ", TruckNode.model_path(body, cab))
	var data: Dictionary = TruckSockets.for_model(TruckNode.model_path(body, cab))
	var meas: Dictionary = data.get("measure", {})
	print("  box ", meas.get("box", {}))
	print("  cab ", (meas.get("cab", {}) as Dictionary).keys(), " front_z=", (meas.get("cab", {}) as Dictionary).get("front_z"))
	print("  headlights ", meas.get("headlights", {}))
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		var mm: MeshInstance3D = mi as MeshInstance3D
		if mm.mesh == null:
			continue
		for s in mm.mesh.get_surface_count():
			var mat: Material = mm.mesh.surface_get_material(s)
			var nm: String = mat.resource_name if mat != null else "?"
			var hit: bool = false
			for p in mats:
				if nm.begins_with(p):
					hit = true
			if not hit:
				continue
			var ps: Array[LampMesh.Piece] = LampMesh.pieces(mm, s, m)
			print("  MESH ", mm.get_parent().name, "/", mm.name, " s", s, " ", nm, " pieces=", ps.size())
			for p in ps:
				if p.box.size.length() <= 0.001:
					continue
				print("     c=", p.box.get_center().snapped(Vector3.ONE * 0.01), " size=", p.box.size.snapped(Vector3.ONE * 0.01),
						" tris=", p.tris.size())
	m.free()


func _all(clean: bool) -> void:
	for c in _combos():
		var m: Node3D = _model(c[0], c[1], clean)
		if m == null:
			print(c, " sem modelo")
			continue
		var counts: Dictionary = StockClean.left(m, TruckSockets.for_model(TruckNode.model_path(c[0], c[1]))) if clean else {}
		for mi in m.find_children("*", "MeshInstance3D", true, false):
			var mm: MeshInstance3D = mi as MeshInstance3D
			if mm.mesh == null or mm.has_meta("lod"):
				continue
			for s in mm.mesh.get_surface_count():
				var mat: Material = mm.mesh.surface_get_material(s)
				var nm: String = mat.resource_name if mat != null else "?"
				if not clean and (nm.begins_with("lamp_") or nm == "andon_panel"):
					counts[nm] = int(counts.get(nm, 0)) + LampMesh.pieces(mm, s, m).size()
		print(c[0], ":", c[1], " ", counts)
		m.free()
