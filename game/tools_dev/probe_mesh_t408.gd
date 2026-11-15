extends SceneTree
## T-408 (remodelagem): normais invertidas e faces no mesmo plano (z-fighting) de pecas, sem montar no caminhao.
## Uso (raiz do projeto):
##   "$GODOT" --headless --path game -s res://tools_dev/probe_mesh_t408.gd -- --ids=id1,id2 [--files=ABS.glb,ABS2.glb]
##     [--tarp] [--where]
## --ids: modelo do catalogo (o que o jogo carrega); --files: .glb fora do projeto (ex.: build novo numa pasta temporaria,
## para comparar ANTES de copiar); --tarp: a lona da cacamba feita no jogo (DumpCover.build); --where: caixa dos virados.
## Linha por modelo: PROBE408 <nome> tris=N flipped=N degenerate=N zfight=N dup=N vol=<volume com sinal por malha>

func _init() -> void:
	var ids: PackedStringArray = PackedStringArray()
	var files: PackedStringArray = PackedStringArray()
	var tarp: bool = false
	var where: bool = false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--ids="):
			ids = a.substr(6).split(",", false)
		elif a.begins_with("--files="):
			files = a.substr(8).split(",", false)
		elif a == "--tarp":
			tarp = true
		elif a == "--where":
			where = true
	var cat: AccessoryCatalog = AccessoryCatalog.get_instance()
	for id in ids:
		var node: Node3D = cat.instantiate(id)
		if node == null:
			print("PROBE408 %s nao abre" % id)
			continue
		_report(id, node, where)
		node.free()
	for f in files:
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		if doc.append_from_file(f, st) != OK:
			print("PROBE408 %s nao abre" % f)
			continue
		var node: Node3D = doc.generate_scene(st) as Node3D
		_report(f.get_file(), node, where)
		node.free()
	if tarp:
		var bed: Dictionary = {"half_w": 1.15, "top_y": 1.9, "front_z": -3.0, "rear_z": 1.5}
		var node: Node3D = DumpCover.build(bed)
		_report("dump_tarp_roll(jogo)", node, where)
		node.free()
	print("PROBE408 OK")
	quit(0)


func _report(name: String, node: Node3D, where: bool) -> void:
	var list: Array = []
	var vols: PackedStringArray = PackedStringArray()
	for n in [node] + node.find_children("*", "MeshInstance3D", true, false):
		if not (n is MeshInstance3D) or (n as MeshInstance3D).mesh == null:
			continue
		var m: MeshInstance3D = n as MeshInstance3D
		if m.visibility_range_begin > 0.0 or String(m.name).contains("_lod"):
			continue
		var own: Array = MeshAudit.tris(m.mesh, PartFit.rel_xform(m, node))
		var v: float = 0.0
		for t in own:
			var a: Vector3 = t[0]
			var b: Vector3 = t[1]
			var c: Vector3 = t[2]
			v -= a.dot(b.cross(c)) / 6.0      # (Godot: frente no sentido horario)
		vols.append("%s:%+.4f" % [m.name, v])
		list.append_array(own)
	var w: Dictionary = MeshAudit.winding(list)
	var cp: Dictionary = MeshAudit.coplanar(list)
	print("PROBE408 %s tris=%d flipped=%d degenerate=%d zfight=%d dup=%d vol=%s" % [name, list.size(), int(w["flipped"]),
		int(w["degenerate"]), int(cp["mixed"]), int(cp["same"]), " ".join(vols)])
	if where and int(w["flipped"]) > 0:
		print("PROBE408   virados em %s" % [w["flipped_box"]])
	if where and int(cp["pairs"]) > 0:
		print("PROBE408   coplanares em %s por material %s" % [cp["where"], cp["by_mat"]])
