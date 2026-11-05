extends TestCase
## T-299: imagens do Marco (docs/Murais/Pinturas: Animal, Demon, Dragon, Mascara) como murais (um desenho por lado),
## traseiras e tetos do grupo Pinturas. UMA textura por imagem; cada peca usa recortes dela (`crop`, PaintFit.tex_uv),
## espelho so em imagem sem texto (`flip`) e o teto e o recorte girado (`rot`). Variantes por proporcao: mural 3:1 +
## faixa 20:1 (tampas), traseira 1,17 (portas) + 2,2 (cacamba) + 5:1 (tampa de tras), teto 1:3.

const IN_TREE := true
const MURALS: Array[String] = ["mural_pantera_lua", "mural_tigre_branco", "mural_oni_lua", "mural_oni_templo", "mural_dragao_lua",
		"mural_dragao_celeste", "mural_mascara_sakura", "mural_mascara_azul", "mural_mascara_hannya"]
const ROOFS: Array[String] = ["roofpaint_dragao_lua_dourada", "roofpaint_dragao_montanhas"]
const DIR := "res://assets/vehicles/dekotora/paint_t299/"
## Imagens com texto/kanji/simbolo (nunca espelhadas): banner 鬼, 鬼神, placa do torii, simbolo dourado da galeria.
const WITH_TEXT: Array[String] = ["pantera_lua", "oni_lua_cheia", "oni_sakura", "oni_templo", "oni_lua_vermelha", "mascara_galeria"]
## Proporcoes reais das faces (truck/sockets/*.json): baus, cacamba (mural 6,2; traseira 2,23) e tampas.
const MURAL_RECTS: Array[float] = [2.565, 2.824, 3.206, 3.347, 3.551, 3.663, 3.966, 4.114, 4.468, 4.759, 5.412, 5.794, 6.132,
		6.186, 6.907, 7.054]
const GATE_RECTS: Array[float] = [11.741, 12.704, 13.556, 20.375, 22.75, 23.0]
const REAR_RECTS: Array[float] = [1.071, 1.151, 1.213, 1.263, 2.227]
const GATE_REAR_RECTS: Array[float] = [3.667, 6.188]
const ROOF_RECTS: Array[float] = [0.182, 0.22, 0.25, 0.276, 0.298, 0.373, 0.406, 0.466]


static func ids(slot: String = "") -> Array[String]:
	var out: Array[String] = []
	for e in AccessoryCatalog.get_instance().data.get("accessories", []):
		# T-303 usa a mesma ferramenta (chave `t299` com task "T-303"): teste proprio (test_paint_t303)
		if PaintFit.handles(e) and e.has("t299") and String((e["t299"] as Dictionary).get("task", "T-299")) == "T-299":
			var d: PartDef = TruckConfig.part_def(String(e["id"]))
			if d != null and (slot == "" or String(d.slot) == slot):
				out.append(String(e["id"]))
	return out


func _stem(art: Dictionary) -> String:
	return String(art["tex"]).get_file().get_basename()


func test_pieces_in_the_catalog() -> void:
	check_eq(ids("mural").size(), 9, "9 murais")
	check_eq(ids("rear_paint").size(), 20, "20 traseiras (uma por imagem + galeria e 3 paineis dela)")
	check_eq(ids("roof_paint").size(), 2, "2 tetos")
	for id in MURALS + ROOFS:
		check(id in ids(), "%s no catalogo" % id)
	var c := AccessoryCatalog.get_instance()
	for id in ids():
		var e: Dictionary = c.entry(id)
		var d: PartDef = TruckConfig.part_def(id)
		check_eq(PaintFit.group_of(e), "pinturas", "%s: grupo Pinturas (pasta do Marco)" % id)
		check(String(e.get("license", "")).begins_with("arte do Marco"), "%s: origem = arte do Marco" % id)
		check(d.price > 0 and d.fame > 0 and d.weight_kg == 0.0 and d.fame_required == 0, "%s: preco/Destaque, peso 0" % id)
		check(Tr.t(d.display_key) != d.display_key, "%s: nome pt-BR" % id)
		check(ResourceLoader.exists("res://assets/ui/thumbs/parts/%s.png" % id), "%s: miniatura da garagem" % id)
		if String(d.slot) == "mural":
			check(e["paint"].has("R") and e["paint"].has("L") and bool(e["mirror_for_left"]), "%s: os 2 lados" % id)


func test_one_texture_per_image_compressed_and_light() -> void:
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
	check_eq(n, 34, "17 imagens = 17 cores (.jpg) + 17 emissoes")
	# Peso do APK (ETC2, o que vai no Android): medido 14,0 MB para as 31 pecas (a mesma imagem no mural, traseira e
	# teto nao pesa nada a mais). Limite com folga pequena: imagem nova exige rever o orcamento.
	check(total > 0 and total < 15 * 1000 * 1000, "ETC2 da T-299 < 15 MB (tem %.2f MB)" % (total / 1.0e6))
	for id in ids():
		for side in AccessoryCatalog.get_instance().entry(id)["paint"]:
			for art in AccessoryCatalog.get_instance().entry(id)["paint"][side]:
				var px: Array = art["px"]
				check(int(px[0]) <= 1536 and int(px[1]) <= 1024, "%s: textura no maximo 1536 x 1024" % id)
				check(String(art["tex"]).begins_with(DIR) and ResourceLoader.exists(String(art["tex"])) and ResourceLoader.exists(String(art["emit"])),
						"%s: cor e emissao" % id)


func test_crops_are_inside_and_never_mirror_text() -> void:
	for id in ids():
		var e: Dictionary = AccessoryCatalog.get_instance().entry(id)
		for side in e["paint"]:
			for art in e["paint"][side]:
				var c: Array = art["crop"]
				check(float(c[0]) >= -0.0001 and float(c[1]) >= -0.0001 and float(c[0]) + float(c[2]) <= 1.0001
						and float(c[1]) + float(c[3]) <= 1.0001, "%s %s: recorte dentro da imagem" % [id, side])
				var px: Array = art["px"]
				var crop_aspect: float = float(c[2]) * float(px[0]) / (float(c[3]) * float(px[1]))
				var shown: float = 1.0 / crop_aspect if bool(art.get("rot", false)) else crop_aspect
				check(absf(shown / float(art["aspect"]) - 1.0) < 0.01, "%s %s: proporcao = a do recorte (%.3f x %.3f)" % [id, side, shown, art["aspect"]])
				if bool(art.get("flip", false)):
					check(not (_stem(art) in WITH_TEXT), "%s %s: espelho so em imagem sem texto (%s)" % [id, side, _stem(art)])
		if e["paint"].has("L"):
			var l0: Dictionary = e["paint"]["L"][0]
			var r0: Dictionary = e["paint"]["R"][0]
			check(_stem(l0) != _stem(r0) or bool(l0.get("flip", false)) or not (_stem(l0) in WITH_TEXT),
					"%s: lado esquerdo com outra imagem ou a mesma espelhada" % id)


## Cada face pega a variante certa e nao estica (o rosto/cabeca fica no corte).
func test_each_face_picks_its_variant_and_barely_stretches() -> void:
	var c := AccessoryCatalog.get_instance()
	for id in ids():
		var e: Dictionary = c.entry(id)
		var slot: String = String(TruckConfig.part_def(id).slot)
		var sets: Array = [[MURAL_RECTS, 3.0], [GATE_RECTS, 20.0]] if slot == "mural" else (
				[[REAR_RECTS.slice(0, 4), 1.17], [[2.227], 2.2], [GATE_REAR_RECTS, 5.0]] if slot == "rear_paint" else [[ROOF_RECTS, 0.3333]])
		for side in e["paint"]:
			for s in sets:
				for ra in s[0]:
					var art: Dictionary = PaintFit.art_for(e, side, ra)
					check(absf(float(art["aspect"]) / float(s[1]) - 1.0) < 0.02, "%s %s em %.2f: variante %.2f (pegou %.2f)" % [id, side, ra, s[1], art["aspect"]])
					var w: Rect2 = PaintFit.art_window(art, ra)
					var shown: float = float(art["aspect"]) * w.size.x / w.size.y
					check(ra / shown <= 1.07 and ra / shown >= 0.95, "%s %s em %.2f: estica %.2f" % [id, side, ra, ra / shown])
					var f: Vector2 = Vector2(float(art["focus"][0]), float(art["focus"][1]))
					check(w.grow(0.001).has_point(f), "%s %s em %.2f: rosto dentro do corte" % [id, side, ra])


func test_tex_uv_crop_flip_and_rot() -> void:
	check(PaintFit.tex_uv({}, Vector2(0.2, 0.7)).is_equal_approx(Vector2(0.2, 0.7)), "sem campos = textura inteira")
	var a: Dictionary = {"crop": [0.5, 0.25, 0.5, 0.5]}
	check(PaintFit.tex_uv(a, Vector2(0, 0)).is_equal_approx(Vector2(0.5, 0.25)) and PaintFit.tex_uv(a, Vector2(1, 1)).is_equal_approx(Vector2(1, 0.75)), "recorte")
	a["flip"] = true
	check(PaintFit.tex_uv(a, Vector2(0, 0)).is_equal_approx(Vector2(1.0, 0.25)), "espelho: a esquerda vem da direita do recorte")
	var r: Dictionary = {"rot": true}
	check(PaintFit.tex_uv(r, Vector2(0, 0)).is_equal_approx(Vector2(1, 0)), "giro: canto de cima-esquerda = cima-direita da imagem")
	check(PaintFit.tex_uv(r, Vector2(0, 1)).is_equal_approx(Vector2(0, 0)), "giro: baixo-esquerda = cima-esquerda")
	check(PaintFit.tex_uv(r, Vector2(1, 1)).is_equal_approx(Vector2(0, 1)), "giro: baixo-direita = baixo-esquerda")


func _uv_x_span(node: Node3D) -> Vector2:
	var mi: MeshInstance3D = node.get_child(0) as MeshInstance3D
	var arr: Array = mi.mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var uvs: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
	return Vector2(uvs[0].x, uvs[uvs.size() - 1].x) if verts.size() > 0 else Vector2.ZERO


func test_mounts_on_box_dump_and_gates() -> void:
	var t := TruckNode.new()
	t.body_kind = "base"
	Engine.get_main_loop().root.add_child(t)
	var defs: Array[PartDef] = [TruckConfig.part_def("mural_tigre_branco"), TruckConfig.part_def("rearpaint_mascara_galeria"),
			TruckConfig.part_def("roofpaint_dragao_lua_dourada")]
	t.apply_loadout(defs, {})
	var m: Array = t._acc_nodes.get("mural_tigre_branco", [])
	check_eq(m.size(), 2, "mural nos 2 lados")
	check_eq((t._acc_nodes.get("rearpaint_mascara_galeria", []) as Array).size(), 1, "traseira")
	check_eq((t._acc_nodes.get("roofpaint_dragao_lua_dourada", []) as Array).size(), 1, "teto")
	if m.size() == 2:
		var mr: StandardMaterial3D = (m[0] as Node3D).get_meta("paint_mat")
		var ml: StandardMaterial3D = (m[1] as Node3D).get_meta("paint_mat")
		check(mr == ml, "tigre: a MESMA textura/material nos 2 lados (sem peso a mais)")
		var a: Vector2 = _uv_x_span(m[0])
		var b: Vector2 = _uv_x_span(m[1])
		check(signf(a.y - a.x) != signf(b.y - b.x), "lado esquerdo espelhado pela UV")
		t.set_mural_glow(0.8)
		check(mr.emission_enabled and mr.emission_energy_multiplier > 0.5, "acende a noite")
	t.free()
	var c := AccessoryCatalog.get_instance()
	for cab in ["chata", "americana"]:
		var data: Dictionary = DeckStack.truck_data("dump", cab)
		var model: Node3D = PartFit.load_model(TruckNode.model_path("dump", cab), "dump", cab)
		for id in ids("mural") + ids("rear_paint"):
			var p: Array[String] = PartFit.check_part(model, data, c, id)
			check(p.is_empty(), "%s na cacamba/%s: %s" % [id, cab, "; ".join(p)])
		model.free()
	var g := TruckNode.new()
	g.body_kind = "graneleira"
	Engine.get_main_loop().root.add_child(g)
	var gdefs: Array[PartDef] = [TruckConfig.part_def("gate_paint_r"), TruckConfig.part_def("gate_paint_l"), TruckConfig.part_def("gate_paint_rear")]
	g.apply_loadout(gdefs, {"gate_paint_r": {"img": "mural_dragao_lua"}, "gate_paint_l": {"img": "mural_dragao_lua"},
			"gate_paint_rear": {"img": "rearpaint_oni_templo"}})
	for gid in ["gate_paint_r", "gate_paint_l", "gate_paint_rear"]:
		var found: Node3D = null
		for n in g.model.find_children("acc_%s*" % gid, "Node3D", true, false):
			if not n.is_queued_for_deletion():
				found = n
		check(found != null and String(found.get_meta("gate_img", "")) != "color", "graneleira %s: com a imagem da T-299" % gid)
		if found != null:
			var win: Rect2 = (found.get_meta("paint_window", Rect2()) as Rect2)
			check(win.size.x > 0.0, "graneleira %s: janela da arte" % gid)
	g.free()
