extends SceneTree
## T-381 (auditoria das pecas, parte 2): sonda sem tela. Monta UMA peca e diz, para cada malha do caminhao em que ela
## entra, quantos pontos, a profundidade, a caixa dos pontos de dentro e (com --axle) o raio deles ate o eixo de tras
## mais perto (para-lamas). Uso (raiz do projeto):
##   godot --headless --path game -s res://tools_dev/probe_who_t381.gd -- --part=ID --body=alubox --cab=chata [--axle]
##   [--tris] (imprime a caixa e o raio dos triangulos da malha que estao perto dos pontos de dentro)

var _t: TruckNode
var _f: int = 0
var _a: Dictionary = {"part": "fender_extension", "body": "base", "cab": "chata"}


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--") and a.contains("="):
			_a[a.substr(2, a.find("=") - 2)] = a.get_slice("=", 1)
		elif a.begins_with("--"):
			_a[a.substr(2)] = true
	_t = TruckNode.new()
	_t.body_kind = String(_a["body"])
	_t.cab_kind = String(_a["cab"])
	root.add_child(_t)


func _process(_d: float) -> bool:
	_f += 1
	if _f == 1:
		var defs: Array[PartDef] = []
		for id in String(_a["part"]).split(",", false):
			defs.append(root.get_node("GameState").part(id))
		_t.apply_loadout(defs, {})
		return false
	if _f < 3:
		return false
	var model: Node3D = _t.model
	var data: Dictionary = _t.sockets_data()
	var axles: Array = []
	for side in ["r", "l"]:
		axles.append_array(TruckSockets.socket(data, "fenders_" + side).get("axles", []))
	for id in String(_a["part"]).split(",", false):
		var f: PackedVector3Array = PartOverlap.faces_of(_t.part_nodes(id), model)
		var pts: PackedVector3Array = PartOverlap.sample(f)
		print("PART %s caixa %s" % [id, PartOverlap.box_of(f)])
		for pn in _t.part_nodes(id):
			for mk in ["part_snap", "part_snap_hide", "part_nudge"]:
				if pn.has_meta(mk):
					print("   %s %s = %s" % [pn.name, mk, pn.get_meta(mk)])
		for mi in model.find_children("*", "MeshInstance3D", true, false):
			var m: MeshInstance3D = mi as MeshInstance3D
			if m.mesh == null or not m.is_visible_in_tree() or m.has_meta("lod") or m.visibility_range_begin > 0:
				continue
			var anc: Node = m
			var skip := false
			while anc != null and anc != model:
				if String(anc.name).begins_with("acc_"):
					skip = true
				anc = anc.get_parent()
			if skip:
				continue
			var s: PartOverlap.Solid = PartOverlap.make_solid(PartOverlap.faces_of([m], model))
			var n: int = 0
			var dmax: float = 0.0
			var box := AABB()
			var rlo: float = INF
			var rhi: float = -INF
			for p in pts:
				if not s.box.grow(0.01).has_point(p) or not PartOverlap.is_inside(PartOverlap.votes(s, p)):
					continue
				var d: float = PartOverlap.surface_dist(s, p, 0.3)
				if d <= PartOverlap.CONTACT:
					continue
				box = AABB(p, Vector3.ZERO) if n == 0 else box.expand(p)
				n += 1
				dmax = maxf(dmax, d)
				if _a.has("axle"):
					for ax in axles:
						var r: float = Vector2(p.z - float(ax["zc"]), p.y - float(ax["yc"])).length()
						if absf(p.z - float(ax["zc"])) < 0.9:
							rlo = minf(rlo, r)
							rhi = maxf(rhi, r)
			if n == 0:
				var cr: Dictionary = PartOverlap.crossings(f, s)
				var ps: PartOverlap.Solid = PartOverlap.make_solid(f)
				var cr2: Dictionary = PartOverlap.crossings(PartOverlap.near_faces(s, ps.box.grow(0.01)), ps)
				if int(cr["edges"]) + int(cr2["edges"]) > 0:
					print("  CRUZA %s: %d arestas da peca, %d da lataria, em %s / %s" % [model.get_path_to(m), cr["edges"],
							cr2["edges"], cr["where"], cr2["where"]])
					if _a.has("tris"):
						var nf: PackedVector3Array = PartOverlap.near_faces(s, (cr2["where"] as AABB).grow(0.01))
						print("     %d triangulos perto, caixa %s" % [nf.size() / 3, PartOverlap.box_of(nf)])
						print("     malha %s, dentro de MOUNT/SOCKET? %s" % [m.get_parent().name, String(model.get_path_to(m)).contains("MOUNT_")])
				continue
			print("  WHO %s: %d pts, ate %.3f m, pontos em %s%s" % [model.get_path_to(m), n, dmax, box,
					(" raio %.3f-%.3f" % [rlo, rhi]) if _a.has("axle") else ""])
			if _a.has("tris"):
				var near: PackedVector3Array = PartOverlap.near_faces(s, box.grow(0.02))
				var tb: AABB = PartOverlap.box_of(near)
				print("     triangulos perto: %d, caixa %s" % [near.size() / 3, tb])
				if _a.has("axle") and not axles.is_empty():
					var ax: Dictionary = axles[0]
					var shown: int = 0
					for i in range(0, near.size(), 3):
						var txt: PackedStringArray = []
						var keep: bool = true
						for k in 3:
							var v: Vector3 = near[i + k]
							var rr: float = Vector2(v.z - float(ax["zc"]), v.y - float(ax["yc"])).length()
							if absf(v.z - float(ax["zc"])) > 0.9 or v.x < 0.0:
								keep = false
							txt.append("x%.2f r%.2f a%d" % [v.x, rr, int(rad_to_deg(atan2(v.y - float(ax["yc"]), v.z - float(ax["zc"]))))])
						if keep and shown < int(_a.get("n", "25")):
							shown += 1
							print("       tri ", " | ".join(txt))
	quit()
	return true
