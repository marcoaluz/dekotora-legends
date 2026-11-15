extends SceneTree
## T-421: sonda do encaixe das pecas novas dos chefes (copia da probe_t419): monta a peca sozinha no modelo (como o PartFit) e imprime a caixa
## da peca, as caixas do encaixe e a caixa dos vertices que ficam fora delas. Uso (raiz do projeto):
##   godot --headless --path game -s res://tools_dev/probe_t421.gd -- [--ids=a,b] [--stem=dekotora_truck_longo_flat_wide]

const PF := preload("res://tests/test_part_fit.gd")


func _initialize() -> void:
	var ids: Array = ["fb_deco_sky_renji", "visor_ryu_uroko_daichi", "visor_deco_sky_renji"]
	var stem: String = "dekotora_truck_longo_flat_wide"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--ids="):
			ids = Array(a.get_slice("=", 1).split(",", false))
		elif a.begins_with("--stem="):
			stem = a.get_slice("=", 1)
	var c := AccessoryCatalog.new()
	c.reload()
	for m in PF.models():
		if String(m["stem"]) != stem:
			continue
		var model: Node3D = PartFit.load_model(m["path"], m["body"], m["cab"])
		root.add_child(model)
		var data: Dictionary = m["data"]
		for id in ids:
			var e: Dictionary = c.entry(id)
			var node: Node3D = c.attach(model, id)
			if node == null:
				print("PROBE %s: nao montou" % id)
				continue
			var s: Dictionary = TruckSockets.socket(data, String(e["socket"]))
			var boxes: Array[AABB] = []
			for b in (s.get("boxes", [s["box"]]) as Array):
				boxes.append(TruckSockets.aabb_of(b).grow(PartFit.TOL))
			var out := AABB()
			var n_out: int = 0
			var all := AABB()
			var n_all: int = 0
			for mi in StripFit._meshes(node):
				var t: Transform3D = PartFit.rel_xform(mi, model)
				for v in mi.mesh.get_faces():
					var w: Vector3 = t * v
					all = AABB(w, Vector3.ZERO) if n_all == 0 else all.expand(w)
					n_all += 1
					var ok: bool = false
					for b in boxes:
						if b.has_point(w):
							ok = true
							break
					if not ok:
						out = AABB(w, Vector3.ZERO) if n_out == 0 else out.expand(w)
						n_out += 1
			print("PROBE %s em %s: k=%s snap=%s escala=%s" % [id, stem, node.get_meta("bumper_k", "-"), node.get_meta("part_snap", "-"), node.scale])
			print("  peca %s" % all)
			if String(e.get("fit", "")) == "bumper":
				_snap_debug(node, model)
			if String(e.get("socket", "")) == "visor":
				_visor_debug(node, model, stem)
			print("  caixa %s (altura %s)" % [boxes[0], s.get("height", "-")])
			print("  fora %d de %d: %s" % [n_out, n_all, out])
			print("  problemas: %s" % "; ".join(PartFit.check_part(model, data, c, id)))
			node.get_parent().remove_child(node)
			node.free()
		model.get_parent().remove_child(model)
		model.free()
	quit()


## Raios do PartSnap (para tras) a partir da face de tras da peca: quantos batem por fora/por dentro e as distancias.
func _snap_debug(node: Node3D, model: Node3D) -> void:
	var dir := Vector3.BACK
	var faces: PackedVector3Array = FrontFit._faces_of(node, model)
	var lead: float = -INF
	for v in faces:
		lead = maxf(lead, v.z)
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for v in faces:
		if v.z >= lead - PartSnap.BAND:
			lo = lo.min(Vector2(v.x, v.y))
			hi = hi.max(Vector2(v.x, v.y))
	var tm: TriangleMesh = PartSnap.truck_mesh(model)
	var tf: PackedVector3Array = PartSnap.truck_faces(model)
	var hits: Array[float] = []
	var inside: int = 0
	var miss: int = 0
	for i in 21:
		for j in 11:
			var o := Vector3(lerpf(lo.x, hi.x, i / 20.0), lerpf(lo.y, hi.y, j / 10.0), lead)
			var r: Dictionary = tm.intersect_ray(o, dir)
			if r.is_empty():
				miss += 1
				continue
			var d: float = ((r["position"] as Vector3) - o).z
			var fi: int = int(r["face_index"])
			if fi >= 0 and fi * 3 + 2 < tf.size() and PartOverlap.outward(tf[fi * 3], tf[fi * 3 + 1], tf[fi * 3 + 2]).dot(dir) > 0.0:
				inside += 1
				continue
			hits.append(d)
	hits.sort()
	print("  snap: lead z=%.3f faixa x %.2f..%.2f y %.2f..%.2f hits=%d dentro=%d nada=%d d=%s" % [lead, lo.x, hi.x, lo.y, hi.y,
		hits.size(), inside, miss, str(hits.slice(0, 8))])


## Viseira: em x = -0,6/0/0,6, a testa (raio da frente para tras), o enchimento e o 1o ponto do tampo visto de cima.
func _visor_debug(node: Node3D, model: Node3D, stem: String) -> void:
	var truck: TriangleMesh = PartFitSeat.truck_mesh(model, stem)
	var full: TriangleMesh = PartFitSeat.part_mesh(node, model, true)
	var bare: TriangleMesh = PartFitSeat.part_mesh(node, model, false)
	var box: AABB = PartFitSeat._aabb_of(node, model, true)
	var y: float = box.position.y + box.size.y * 0.5
	print("  visor box %s  limiar y %.3f" % [box, box.position.y + box.size.y * 0.4])
	for f in node.find_children("*deco_body*", "MeshInstance3D", true, false):
		print("  %s %s" % [f.name, PartFit.rel_xform(f as MeshInstance3D, model) * (f as MeshInstance3D).mesh.get_aabb()])
	for f in node.find_children("SEAT_*", "MeshInstance3D", true, false):
		print("  %s %s" % [f.name, PartFit.rel_xform(f as MeshInstance3D, model) * (f as MeshInstance3D).mesh.get_aabb()])
	for x in [-0.6, 0.0, 0.6]:
		var testa: Variant = PartFitSeat._hit(truck, Vector3(x, y, box.position.z - 1.0), Vector3.BACK)
		if testa == null:
			print("  x=%.1f sem testa" % x)
			continue
		var tz: float = (testa as Vector3).z
		var line: String = "  x=%.1f testa z=%.3f |" % [x, tz]
		for k in 8:
			var z: float = tz - 0.005 - 0.01 * k
			var hf: Variant = PartFitSeat._hit(full, Vector3(x, box.end.y + 0.5, z), Vector3.DOWN)
			var hb: Variant = PartFitSeat._hit(bare, Vector3(x, box.end.y + 0.5, z), Vector3.DOWN)
			line += " %.3f:%s/%s" % [z, "%.3f" % (hf as Vector3).y if hf != null else "-", "%.3f" % (hb as Vector3).y if hb != null else "-"]
		print(line)
