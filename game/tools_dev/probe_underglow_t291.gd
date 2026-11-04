extends SceneTree
## T-291: sonda do neon de chao entre as rodas (UnderglowFit) em todos os caminhoes, sem tela.
## Uso: godot --headless --path game -s res://tools_dev/probe_underglow_t291.gd -- [--only=STEM1,STEM2] [--parts=id1,id2]
##        [--no-check]  (so trechos e triangulos, sem a conferencia por triangulos, mais rapido)
## Imprime por caminhao: altura da linha, trechos de cada lado (m), comprimento e triangulos de cada modelo e os
## problemas (PartFit.check_part); no fim o pior caso (triangulos dos 2 lados e maior lado) dos caminhoes jogaveis.

const IDS: Array[String] = ["underglow_tube", "underglow_dash", "underglow_twin", "underglow_led"]


func _initialize() -> void:
	var only: PackedStringArray = []
	var ids: Array[String] = IDS.duplicate()
	var check: bool = true
	var why: bool = false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.get_slice("=", 1).split(",", false)
		elif a.begins_with("--parts="):
			ids.assign(Array(a.get_slice("=", 1).split(",", false)))
		elif a == "--no-check":
			check = false
		elif a == "--why":
			why = true
	var c := AccessoryCatalog.new()
	c.reload()
	var worst_tris: Dictionary = {}
	var worst_len: float = 0.0
	var fails: int = 0
	var files: Array = Array(DirAccess.get_files_at(TruckSockets.DIR))
	files.sort()
	for f in files:
		if not String(f).ends_with(".json") or String(f).ends_with(".surf.json"):
			continue
		var stem: String = String(f).get_basename()
		if not only.is_empty() and not stem in only and not stem.replace("dekotora_truck_", "") in only:
			continue
		var data: Dictionary = TruckSockets.for_model(stem + ".glb")
		var body: String = String(data.get("body", ""))
		var cab: String = String(data.get("cab", ""))
		var txt: PackedStringArray = []
		for side in ["R", "L"]:
			var lay: Dictionary = UnderglowFit.layout(data, side)
			var sp: PackedStringArray = []
			for v in lay.get("spans", []):
				sp.append("%.2f..%.2f" % [(v as Vector2).x, (v as Vector2).y])
			txt.append("%s x=%.3f y=%.3f [%s]" % [side, float(lay.get("x", 0.0)), float(lay.get("y", 0.0)), " ".join(sp)])
		print("UG_T291 %s | %s" % [stem.replace("dekotora_truck_", ""), " | ".join(txt)])
		var model: Node3D = PartFit.load_model(TruckNode.MODEL_DIR + stem + ".glb", body, cab)
		for id in ids:
			var tris: int = 0
			var lens: PackedStringArray = []
			for side in ["R", "L"]:
				var n: Node3D = c.attach(model, id, side)
				if n == null:
					continue
				tris += int(n.get_meta("underglow_tris", 0))
				var ln: float = float(n.get_meta("underglow_len", 0.0))
				lens.append("%.2f" % ln)
				if body != "carreta":
					worst_len = maxf(worst_len, ln)
				n.get_parent().remove_child(n)
				n.free()
			if body != "carreta":
				worst_tris[id] = maxi(int(worst_tris.get(id, 0)), tris)
			var probs: Array[String] = PartFit.check_part(model, data, c, id) if check else []
			if not probs.is_empty():
				fails += 1
				if why:
					_why(model, c, id)
			print("UG_T291   %s tris=%d comprimento=%s %s" % [id, tris, "/".join(lens), "ok" if probs.is_empty() else "PROBLEMA: " + "; ".join(probs)])
		model.free()
	print("UG_T291 PIOR tris=%s maior_lado=%.2f falhas=%d" % [JSON.stringify(worst_tris), worst_len, fails])
	quit(0 if fails == 0 else 1)


## --why: qual malha do caminhao (nome e material) cada elemento cruza, e onde.
func _why(model: Node3D, c: AccessoryCatalog, id: String) -> void:
	for side in ["R", "L"]:
		var n: Node3D = c.attach(model, id, side)
		if n == null:
			continue
		var boxes: Array[AABB] = []
		for mi in StripFit._meshes(n):
			if not UnderglowFit.is_floor_glow(mi):
				boxes.append_array(UnderglowCheck.element_boxes(mi.mesh.get_faces(), PartFit.rel_xform(mi, model)))
		for b in boxes:
			var bb: AABB = UnderglowCheck.shrunk(b)
			for cm in model.find_children("*", "MeshInstance3D", true, false):
				var m: MeshInstance3D = cm as MeshInstance3D
				if m.mesh == null or PartFitSeat._skip_truck(m, model) or m.has_meta("lod"):
					continue
				var t: Transform3D = PartFit.rel_xform(m, model)
				for s in m.mesh.get_surface_count():
					var mat: Material = m.get_active_material(s)
					var nm: String = mat.resource_name if mat != null else ""
					if nm.begins_with("lamp_") or nm.begins_with("glow_"):
						continue
					var f: PackedVector3Array = (m.mesh as ArrayMesh).surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
					var idx: PackedInt32Array = (m.mesh as ArrayMesh).surface_get_arrays(s)[Mesh.ARRAY_INDEX]
					var hit: Vector3 = Vector3.INF
					for i in range(0, idx.size() - 2, 3):
						var a: Vector3 = t * f[idx[i]]
						var b2: Vector3 = t * f[idx[i + 1]]
						var d: Vector3 = t * f[idx[i + 2]]
						if UnderglowCheck.tri_hits_box(a, b2, d, bb):
							hit = (a + b2 + d) / 3.0
							break
					if hit != Vector3.INF:
						print("UG_T291_WHY %s %s caixa z=%.2f..%.2f y=%.2f..%.2f x=%.2f..%.2f -> malha %s mat %s em %s" % [id, side,
							bb.position.z, bb.end.z, bb.position.y, bb.end.y, bb.position.x, bb.end.x, m.name, nm, str(hit)])
		n.get_parent().remove_child(n)
		n.free()
