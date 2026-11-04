extends SceneTree
## T-272 etapa 4a: medidas das pecas da frente feitas no jogo (sem tela).
##   godot --headless --path game -s res://tools_dev/front_t272.gd -- --room=ABS.json [--tris=ABS.json] [--verbose]
## --room: para cada para-choque (encaixe front_bumper), monta nas 7 cabines (bau medio + Canter), mede a frente da peca
##         montada (BumperFace) e procura o lugar dos farois auxiliares (FrontShape.aux_place com o menor farol; T-281: frente, embaixo ou apertada). Grava
##         {id: [cabines com lugar]} (abaixo do farol da cabine). Depois: python tools/apply_aux_room_t272.py ABS.json
##         (escreve `aux_room` no catalog.json).
## --tris: pior caso de triangulos de cada extensao/farol (com cada para-choque) e friso (nas linhas de cada cabine),
##         para o catalogo (blender/scripts/build_t272e4a_parts.py -- --tris ABS.json).

const STEMS: Array[String] = ["base_chata", "base_jac", "base_curta", "base_americana", "base_flat_wide", "base_flat_quad", "canter"]


func _initialize() -> void:
	var room_out: String = ""
	var tris_out: String = ""
	var verbose: bool = false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--room="):
			room_out = a.get_slice("=", 1)
		elif a.begins_with("--tris="):
			tris_out = a.get_slice("=", 1)
		elif a == "--verbose":
			verbose = true
	var c := AccessoryCatalog.get_instance()
	var bumpers: Array[String] = [""]                # ids do CATALOGO (fb_basic = fb_standard_chrome)
	var front: Array[String] = []
	for f in DirAccess.get_files_at("res://data/parts"):
		var d: PartDef = load("res://data/parts/" + f.trim_suffix(".remap")) as PartDef
		if d != null and String(d.slot) == "front_bumper" and not RetiredParts.has(String(d.id)):
			bumpers.append(d.accessory_id)
	for e in c.data.get("accessories", []):
		if String(e.get("fit", "")) in FrontFit.FITS:
			front.append(String(e["id"]))
	var room: Dictionary = {}
	var tris: Dictionary = {}
	for b in bumpers:
		if b != "":
			room[b] = []
	for stem in STEMS:
		var path: String = TruckNode.MODEL_DIR + "dekotora_truck_" + stem + ".glb"
		var data: Dictionary = TruckSockets.for_model("dekotora_truck_" + stem + ".glb")
		for b in bumpers:
			var model: Node3D = PartFit.load_model(path, String(data["body"]), String(data["cab"]))
			root.add_child(model)
			if b != "":
				c.attach(model, b, "R")
			var f: Dictionary = BumperFace.of_model(model, data)
			var spot: Dictionary = FrontShape.aux_place(f, FrontShape.AUX_R_MIN, FrontShape.aux_cap(data), FrontShape.aux_x_cap(data))
			if b != "" and not spot.is_empty():
				(room[b] as Array).append(PartRules.cab_of(String(data["body"]), String(data["cab"])))
			if b == "":                                # T-281: para-choque de fabrica + extensao: sobra lugar para os farois?
				for lid in front:
					if String(c.entry(lid).get("fit", "")) != "lip":
						continue
					var ln: Node3D = c.attach(model, lid, "R")
					var fl: Dictionary = BumperFace.of_model_with_lip(model, data)
					if FrontShape.aux_place(fl, FrontShape.AUX_R_MIN, FrontShape.aux_cap(data), FrontShape.aux_x_cap(data)).is_empty():
						var blk: Dictionary = room.get("__stock_lip_block__", {})
						if not blk.has(lid):
							blk[lid] = []
						(blk[lid] as Array).append(PartRules.cab_of(String(data["body"]), String(data["cab"])))
						room["__stock_lip_block__"] = blk
					if ln != null:
						ln.get_parent().remove_child(ln)
						ln.free()
			if verbose:
				print("%-16s %-22s fundo %.2f topo %.2f farol %s" % [stem, b if b != "" else "(fabrica)", FrontShape.mid_bottom(f),
						float(f.get("y", [0, 0])[1]), str(spot) if not spot.is_empty() else "SEM LUGAR"])
			for id in front:
				var e: Dictionary = c.entry(id)
				if String(e["fit"]) == "trim" and b != "":
					continue
				var n: Node3D = c.attach(model, id, "R")
				if n != null:
					tris[id] = maxi(int(tris.get(id, 0)), int(n.get_meta("front_tris", 0)))
					n.get_parent().remove_child(n)
					n.free()
			root.remove_child(model)
			model.free()
	print("FRONT_T272 lugar dos farois: ", room)
	print("FRONT_T272 triangulos: ", tris)
	if room_out != "":
		var fa := FileAccess.open(room_out, FileAccess.WRITE)
		fa.store_string(JSON.stringify(room, "  ", true))
		fa.close()
	if tris_out != "":
		var fb := FileAccess.open(tris_out, FileAccess.WRITE)
		fb.store_string(JSON.stringify(tris, "  ", true))
		fb.close()
	quit(0)
