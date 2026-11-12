extends SceneTree
## T-373 parte 2: sonda de UMA peca num caminhao (sem tela). Monta com TruckNode.apply_loadout e imprime a caixa da
## peca, o veredito do PartOverlap (entra/folga) e o ponto da lataria mais perto (para saber para onde mover).
## Uso: godot --headless --path game -s res://tools_dev/probe_t373.gd -- --part=ID[,ID2] --cab=chata [--body=base]
##   [--slab=0.15] (imprime a lataria numa fatia de 15 cm em volta da peca: caixa por eixo)

var _args: Dictionary = {"part": "", "cab": "chata", "body": "base", "slab": "0.15"}
var _t: TruckNode
var _frames: int = 0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--") and a.contains("="):
			_args[a.substr(2, a.find("=") - 2)] = a.get_slice("=", 1)
	_t = TruckNode.new()
	_t.body_kind = String(_args["body"])
	_t.cab_kind = String(_args["cab"])
	root.add_child(_t)


func _process(_dt: float) -> bool:
	_frames += 1
	if _frames == 1:
		var gs: Node = root.get_node("GameState")
		var defs: Array[PartDef] = []
		for id in String(_args["part"]).split(",", false):
			defs.append(gs.part(id))
		_t.apply_loadout(defs, {})
		return false
	if _frames < 3:
		return false
	var model: Node3D = _t.model
	var truck: PackedVector3Array = PartOverlap.faces_of([model], model, func(n: Node) -> bool: return String(n.name).begins_with("acc_"))
	var s: PartOverlap.Solid = PartOverlap.make_solid(truck)
	for id in String(_args["part"]).split(",", false):
		var f: PackedVector3Array = PartOverlap.faces_of(_t.part_nodes(id), model)
		if f.is_empty():
			print("T373P %s: nao montou" % id)
			continue
		var box: AABB = PartOverlap.box_of(f)
		for pn in _t.part_nodes(id):
			if pn.has_meta("bumper_snap") or pn.has_meta("part_snap"):
				print("    encosto automatico: %s" % [pn.get_meta("part_snap", pn.get_meta("bumper_snap", 0.0))])
		var r: Dictionary = PartOverlap.against(f, s)
		print("T373P %s %s/%s caixa %s veredito=%s gravidade=%s entra=%.3f (%d pts) folga=%s cruza=%d" % [id, _args["cab"],
			_args["body"], _b(box), r["verdict"], r["severity"], r["depth_max"], r["inside"],
			"%.3f" % r["gap"] if float(r["gap"]) < INF else "inf", r["cross_edges"]])
		if int(r["inside"]) > 0:
			print("    pontos dentro em %s" % _b(r["sunk_box"]))
		var best: float = INF
		var bp := Vector3.ZERO
		var bq := Vector3.ZERO
		for p in PartOverlap.sample(f):
			var near: PackedVector3Array = PartOverlap.near_faces(s, AABB(p, Vector3.ZERO).grow(0.3))
			for i in range(0, near.size() - 2, 3):
				var q: Vector3 = PartOverlap.closest_on_tri(p, near[i], near[i + 1], near[i + 2])
				if p.distance_to(q) < best:
					best = p.distance_to(q)
					bp = p
					bq = q
		if best < INF:
			print("    mais perto: peca %s -> lataria %s (%.3f m, mover %s)" % [_v(bp), _v(bq), best, _v(bq - bp)])
		var slab: float = float(_args["slab"])
		var nf: PackedVector3Array = PartOverlap.near_faces(s, box.grow(slab))
		print("    lataria em volta (+%.2f): %s (%d tri)" % [slab, _b(PartOverlap.box_of(nf)), nf.size() / 3])
	quit()
	return true


static func _b(b: AABB) -> String:
	return "(%.3f,%.3f,%.3f)-(%.3f,%.3f,%.3f)" % [b.position.x, b.position.y, b.position.z, b.end.x, b.end.y, b.end.z]


static func _v(v: Vector3) -> String:
	return "(%.3f,%.3f,%.3f)" % [v.x, v.y, v.z]
