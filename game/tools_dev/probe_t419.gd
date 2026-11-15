extends SceneTree
## T-419: sonda do encaixe das pecas da Meshy (lote 2): monta a peca sozinha no modelo (como o PartFit) e imprime a caixa
## da peca, as caixas do encaixe e a caixa dos vertices que ficam fora delas. Uso (raiz do projeto):
##   godot --headless --path game -s res://tools_dev/probe_t419.gd -- [--ids=a,b] [--stem=dekotora_truck_longo_flat_wide]

const PF := preload("res://tests/test_part_fit.gd")


func _initialize() -> void:
	var ids: Array = ["fb_bullbar_led", "fb_samurai_daichi", "rb_uroko_daichi", "grille_neon_renji"]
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
			print("  caixa %s (altura %s)" % [boxes[0], s.get("height", "-")])
			print("  fora %d de %d: %s" % [n_out, n_all, out])
			print("  problemas: %s" % "; ".join(PartFit.check_part(model, data, c, id)))
			node.get_parent().remove_child(node)
			node.free()
		model.get_parent().remove_child(model)
		model.free()
	quit()
