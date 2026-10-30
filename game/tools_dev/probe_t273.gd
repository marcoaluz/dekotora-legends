extends SceneTree
## Sonda da T-273 (pintura separada cabine x carga). Sem tela.
## Para cada combinacao jogavel lista as malhas de pintura (`paint_white*`) e quantos triangulos ficam na cabine e na
## carga pela linha de corte `PaintSplit.cut_z` (metros do caminhao: traseira = 0, frente negativa).
## Uso: godot --headless --path game -s res://tools_dev/probe_t273.gd -- [--truck=base:chata] [--verbose]


func _initialize() -> void:
	var only: String = ""
	var verbose: bool = false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--truck="):
			only = a.get_slice("=", 1)
		elif a == "--verbose":
			verbose = true
	var split_cls: Variant = load("res://scripts/truck/paint_split.gd")
	for bc in _combos():
		var body: String = bc[0]
		var cab: String = bc[1]
		if only != "" and only != "%s:%s" % [body, cab]:
			continue
		var m: Node3D = TruckNode.instantiate_model(body, cab)
		if m == null:
			print("sem modelo ", body, ":", cab)
			continue
		var data: Dictionary = TruckSockets.for_model(TruckNode.model_path(body, cab))
		var cut: float = split_cls.cut_z(data)
		var line: String = "%s:%s cut=%.2f" % [body, cab, cut]
		var both: int = 0
		for mi in m.find_children("*", "MeshInstance3D", true, false):
			var mm: MeshInstance3D = mi as MeshInstance3D
			if mm.mesh == null or not String(mm.name).contains("paint_white"):
				continue
			var xf: Transform3D = PartFit.rel_xform(mm, m)
			var cnt: Vector2i = split_cls.count(mm.mesh, xf, cut)
			var aabb: AABB = xf * mm.mesh.get_aabb()
			if cnt.x > 0 and cnt.y > 0:
				both += 1
			if verbose or (cnt.x > 0 and cnt.y > 0):
				line += "\n   %s z %.2f..%.2f cab=%d carga=%d" % [mm.name, aabb.position.z, aabb.end.z, cnt.x, cnt.y]
		print(line, "\n   malhas nas duas partes: ", both)
		m.free()
	quit(0)


func _combos() -> Array:
	var out: Array = []
	for b in ["base", "leve", "longo", "graneleira", "alubox", "tarp", "pinkbox", "tanker", "dump"]:
		for c in CabCatalog.IDS:
			out.append([b, c])
	out.append(["canter", "canter"])
	return out
