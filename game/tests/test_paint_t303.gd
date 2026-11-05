extends TestCase
## T-303: murais anime soltos de docs/Murais (T-242, do Marco; aprovados em 2026-11-05) no grupo Wallpapers, pela mesma
## ferramenta da T-299 (uma textura por imagem, recortes por peca): 5 murais (um desenho por lado, rosto para a frente;
## espelho so em imagem sem texto), 6 traseiras e 1 teto. `lateral 3.png` = 4 faixas de ~6:1 (so murais).

const IN_TREE := true
const MURALS: Array[String] = ["wall_anime_neon", "wall_anime_quimono", "wall_anime_lua", "wall_anime_cyber", "wall_anime_kitsune"]
const REARS: Array[String] = ["wallrear_anime_neon_a", "wallrear_anime_neon_b", "wallrear_anime_quimono_a",
		"wallrear_anime_quimono_b", "wallrear_anime_lua", "wallrear_anime_cyber"]
const ROOFS: Array[String] = ["wallroof_anime_neon"]
const DIR := "res://assets/vehicles/dekotora/paint_t303/"
## Imagem com texto (placa do carro): nunca espelhada.
const WITH_TEXT: Array[String] = ["anime_cyber"]
const MURAL_RECTS: Array[float] = [2.565, 2.824, 3.206, 3.347, 3.551, 3.663, 3.966, 4.114, 4.468, 4.759, 5.412, 5.794, 6.132,
		6.186, 6.907, 7.054, 11.741, 12.704, 13.556, 20.375, 22.75, 23.0]
const REAR_RECTS: Array[float] = [1.071, 1.151, 1.213, 1.263, 2.227, 3.667, 6.188]
const ROOF_RECTS: Array[float] = [0.182, 0.22, 0.25, 0.276, 0.298, 0.373, 0.406, 0.466]


func _stem(art: Dictionary) -> String:
	return String(art["tex"]).get_file().get_basename()


func test_pieces_in_wallpapers() -> void:
	var c := AccessoryCatalog.get_instance()
	for list in [[MURALS, "mural"], [REARS, "rear_paint"], [ROOFS, "roof_paint"]]:
		for id in list[0]:
			var e: Dictionary = c.entry(id)
			var d: PartDef = TruckConfig.part_def(id)
			check(not e.is_empty() and d != null, "%s no catalogo e .tres" % id)
			if d == null:
				continue
			check_eq(String(d.slot), list[1], "%s: encaixe" % id)
			check_eq(PaintFit.group_of(e), "wallpapers", "%s: grupo Wallpapers" % id)
			check_eq(String(e["t299"]["task"]), "T-303", "%s: tarefa" % id)
			check(String(e.get("license", "")).begins_with("arte do Marco"), "%s: origem = arte do Marco" % id)
			check(d.price > 0 and d.fame > 0 and d.weight_kg == 0.0, "%s: preco/Destaque, peso 0" % id)
			check(Tr.t(d.display_key) != d.display_key, "%s: nome pt-BR" % id)
			check(ResourceLoader.exists("res://assets/ui/thumbs/parts/%s.png" % id), "%s: miniatura da garagem" % id)
	for id in MURALS:
		var e: Dictionary = c.entry(id)
		check(e["paint"].has("R") and e["paint"].has("L"), "%s: os 2 lados" % id)
		var r0: Dictionary = e["paint"]["R"][0]
		var l0: Dictionary = e["paint"]["L"][0]
		check(_stem(r0) != _stem(l0) or r0["crop"] != l0["crop"], "%s: um desenho por lado" % id)
		for side in e["paint"]:
			for art in e["paint"][side]:
				if bool(art.get("flip", false)):
					check(not (_stem(art) in WITH_TEXT), "%s %s: espelho so em imagem sem texto" % [id, side])
				# rosto para a frente: no lado direito na metade da direita, no esquerdo na metade da esquerda
				var fx: float = float(art["focus"][0])
				check(fx >= 0.5 if side == "R" else fx <= 0.5, "%s %s: rosto olhando para a frente (%.2f)" % [id, side, fx])


## Peso do APK (ETC2): 7 imagens = 4,31 MB medidos; limite 5 MB (mantem o orcamento dos wallpapers da T-266).
func test_apk_weight_budget() -> void:
	var total: int = 0
	var n: int = 0
	for f in DirAccess.get_files_at(DIR):
		if not f.ends_with(".import"):
			continue
		var cfg := ConfigFile.new()
		cfg.load(DIR + f)
		check(int(cfg.get_value("params", "compress/mode", 0)) == 2 and bool(cfg.get_value("params", "mipmaps/generate", false)),
				"%s: VRAM + mipmaps" % f)
		var p: String = String(cfg.get_value("remap", "path.etc2", ""))
		if p != "" and FileAccess.file_exists(p):
			total += FileAccess.open(p, FileAccess.READ).get_length()
		n += 1
	check_eq(n, 14, "7 imagens = 7 cores + 7 emissoes")
	check(total > 0 and total < 5 * 1000 * 1000, "ETC2 da T-303 < 5 MB (tem %.2f MB)" % (total / 1.0e6))


func test_every_face_barely_stretches_and_keeps_the_face() -> void:
	var c := AccessoryCatalog.get_instance()
	for id in MURALS + REARS + ROOFS:
		var e: Dictionary = c.entry(id)
		var slot: String = String(TruckConfig.part_def(id).slot)
		var rects: Array[float] = MURAL_RECTS if slot == "mural" else (REAR_RECTS if slot == "rear_paint" else ROOF_RECTS)
		for side in e["paint"]:
			for ra in rects:
				var art: Dictionary = PaintFit.art_for(e, side, ra)
				var w: Rect2 = PaintFit.art_window(art, ra)
				var shown: float = float(art["aspect"]) * w.size.x / w.size.y
				check(ra / shown <= 1.07 and ra / shown >= 0.95, "%s %s em %.2f: estica %.2f" % [id, side, ra, ra / shown])
				var f: Vector2 = Vector2(float(art["focus"][0]), float(art["focus"][1]))
				check(w.grow(0.001).has_point(f), "%s %s em %.2f: rosto dentro do corte" % [id, side, ra])


func test_fits_box_dump_and_gates() -> void:
	var c := AccessoryCatalog.get_instance()
	for bc in [["base", "chata"], ["canter", "canter"], ["dump", "chata"]]:
		var data: Dictionary = DeckStack.truck_data(bc[0], bc[1])
		var model: Node3D = PartFit.load_model(TruckNode.model_path(bc[0], bc[1]), bc[0], bc[1])
		for id in MURALS + REARS + (ROOFS if bc[0] != "dump" else [] as Array[String]):
			var p: Array[String] = PartFit.check_part(model, data, c, id)
			check(p.is_empty(), "%s em %s/%s: %s" % [id, bc[0], bc[1], "; ".join(p)])
		model.free()
	var g := TruckNode.new()
	g.body_kind = "graneleira"
	Engine.get_main_loop().root.add_child(g)
	var defs: Array[PartDef] = [TruckConfig.part_def("gate_paint_r"), TruckConfig.part_def("gate_paint_rear")]
	g.apply_loadout(defs, {"gate_paint_r": {"img": "wall_anime_kitsune"}, "gate_paint_rear": {"img": "wallrear_anime_lua"}})
	for gid in ["gate_paint_r", "gate_paint_rear"]:
		var found: Node3D = null
		for n in g.model.find_children("acc_%s*" % gid, "Node3D", true, false):
			if not n.is_queued_for_deletion():
				found = n
		check(found != null and String(found.get_meta("gate_img", "")) != "color", "graneleira %s: com a imagem da T-303" % gid)
	g.free()
