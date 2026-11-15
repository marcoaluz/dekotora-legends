extends TestCase
## T-398: (A) as 4 imagens que o Marco fez para o caminhao do Takeshi Mori (docs/Personagens/Takeshi Mori - Gordinho/
## Pintura Caminhão, JPEG, pasta sem o "do") viram 3 pecas de pintura lendarias (mural com um desenho por lado, traseira,
## teto), premio da 2a vitoria contra o chefe (f03 + revanche f07; BossRewards/RivalDef.reward_wins da T-397).
## (B) LONA ESTAMPADA: nas cargas lonadas a pintura vai NA LONA (TarpSkin + TarpMeasure): Lona verde e graneleira =
## mural nos 2 lados, traseira e teto da lona; cacamba tapada = teto em cima da lona (precisa da Lona da cacamba).
## Bots nao usam. Peso do APK conferido.

const IN_TREE := true
const MURAL := "wall_mori_tigre"
const REAR := "wallrear_mori_tigre"
const ROOF := "wallroof_mori_tigre"
const IDS: Array[String] = [MURAL, REAR, ROOF]
const SLOTS: Dictionary = {MURAL: "mural", REAR: "rear_paint", ROOF: "roof_paint"}
const PRICES: Dictionary = {MURAL: [90000, 52], REAR: [45000, 30], ROOF: [36000, 24]}    # PROPOSTA (faixa lendaria)
const DIR := "res://assets/vehicles/dekotora/paint_t398/"
const FABRIC := "res://assets/vehicles/dekotora/tarp_t398/"
const TEX: Dictionary = {"mori_vale_l": Vector2i(1536, 508), "mori_tigre_r": Vector2i(1536, 508),
		"mori_tigre_rear": Vector2i(768, 640), "mori_tigre_top": Vector2i(316, 960)}
const LONA_BODIES: Array[String] = ["tarp", "graneleira"]


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _stem(art: Dictionary) -> String:
	return String(art["tex"]).get_file().get_basename()


func _en(key: String) -> String:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/en.json"))
	return String((d as Dictionary).get(key, "")) if d is Dictionary else ""


func _stage(id: String) -> CampaignStageDef:
	for s in CampaignDef.main().all_stages():
		if String(s.id) == id:
			return s
	return null


func _race(gs: Node, id: String, win: bool = true) -> Dictionary:
	gs.pending_stage = _stage(id)
	var rw: Dictionary = gs.apply_campaign_result({"outcome": "win" if win else "lose", "position": 1 if win else 2, "time": 180.0})
	gs.campaign_outro = {}
	return rw


func _truck(body: String, ids: Array) -> TruckNode:
	var gs: Node = _gs()
	var t := TruckNode.new()
	t.body_kind = body
	t.cab_kind = "chata"
	t._ready()
	var defs: Array[PartDef] = []
	for id in ids:
		defs.append(gs.part(String(id)))
	t.apply_loadout(defs)
	return t


# ---------------------------------------------------------------- parte A: pecas do Takeshi Mori

func test_pieces_exist_as_legendary_boss_paints() -> void:
	var c := AccessoryCatalog.get_instance()
	for id in IDS:
		var e: Dictionary = c.entry(id)
		var d: PartDef = TruckConfig.part_def(id)
		check(not e.is_empty() and d != null, "%s no catalogo e .tres" % id)
		if d == null:
			continue
		check_eq(String(d.slot), String(SLOTS[id]), "%s: encaixe" % id)
		check_eq(String(e["t299"]["task"]), "T-398", "%s: tarefa" % id)
		check(String(e.get("license", "")).begins_with("arte do Marco"), "%s: origem = arte do Marco" % id)
		check_eq([d.price, d.fame], PRICES[id], "%s: preco/Destaque (proposta)" % id)
		check(d.weight_kg == 0.0 and d.durability == 0.0, "%s: pintura (peso 0)" % id)
		check_eq(d.reward_of, "boss_veteran", "%s: pintura do chefe Takeshi Mori (boss_veteran)" % id)
		check_eq(String(d.rarity), "lendaria", "%s: lendaria" % id)
		check(BossRewards.is_boss_paint(d), "%s: regra das pinturas de chefe" % id)
		check(Tr.t(d.display_key).begins_with("Mori · ") and Tr.t(d.display_key).contains("Tigre branco"),
				"%s: nome pt-BR com o sobrenome e o tigre (%s)" % [id, Tr.t(d.display_key)])
		check(_en(d.display_key).begins_with("Mori · ") and _en(d.display_key).contains("White tiger"), "%s: nome em ingles" % id)
		check(ResourceLoader.exists("res://assets/ui/thumbs/parts/%s.png" % id), "%s: miniatura da garagem" % id)


func test_jpeg_sources_in_the_folder_without_do() -> void:
	var base: String = ProjectSettings.globalize_path("res://").path_join("../docs/Personagens/Takeshi Mori - Gordinho/Pintura Caminhão")
	for f in ["esquerdo.jpeg", "direito.jpeg", "atras.jpeg", "topo.jpeg"]:
		check(FileAccess.file_exists(base.path_join(f)), "imagem do Marco %s (JPEG) na pasta" % f)
	var c := AccessoryCatalog.get_instance()
	var src: Array = []
	for id in IDS:
		src.append_array(c.entry(id)["t299"]["src"] as Array)
	for f in ["esquerdo.jpeg", "direito.jpeg", "atras.jpeg", "topo.jpeg"]:
		check(f in src, "%s usada por uma peca" % f)
	for stem in TEX:
		for suf in ["", "_emit"]:
			var path: String = DIR + String(stem) + suf + (".jpg" if suf == "" else ".png")
			var t: Texture2D = load(path) as Texture2D
			check(t != null, "%s carrega" % path)
			if t != null and suf == "":
				check_eq(Vector2i(t.get_width(), t.get_height()), TEX[stem], "%s: tamanho" % stem)


func test_left_side_uses_esquerdo_never_mirrored() -> void:
	var c := AccessoryCatalog.get_instance()
	var m: Dictionary = c.entry(MURAL)
	for art in m["paint"]["L"]:
		check_eq(_stem(art), "mori_vale_l", "lado esquerdo = esquerdo.jpeg")
	for art in m["paint"]["R"]:
		check_eq(_stem(art), "mori_tigre_r", "lado direito = direito.jpeg")
	check_eq(_stem(c.entry(REAR)["paint"]["R"][0]), "mori_tigre_rear", "traseira = atras.jpeg")
	check_eq(_stem(c.entry(ROOF)["paint"]["R"][0]), "mori_tigre_top", "teto = topo.jpeg")
	for id in IDS:
		for side in c.entry(id)["paint"]:
			for art in c.entry(id)["paint"][side]:
				check(not bool(art.get("flip", false)) and not bool(art.get("rot", false)), "%s %s: sem espelho nem giro" % [id, side])
	for side in ["R", "L"]:
		check_eq(m["paint"][side][0]["crop"], [0.0, 0.0, 1.0, 1.0], "mural %s: a imagem inteira (nada cortado por nos)" % side)
	check_eq(c.entry(ROOF)["paint"]["R"][0]["crop"], [0.0, 0.0, 1.0, 1.0], "teto: imagem inteira, em pe")


func test_takeshi_rematch_f07_is_the_one_that_unlocks() -> void:
	check_eq(String(_stage("f03").rival_id), "boss_veteran", "f03 = 1o encontro com o Takeshi Mori")
	check_eq(String(_stage("f07").rival_id), "boss_veteran", "f07 = revanche do Takeshi Mori")
	check_eq(BossRewards.wins_needed("boss_veteran"), 2, "Takeshi Mori: 2 vitorias (mecanismo da T-397)")
	check_eq(BossRewards.paints_of("boss_veteran"), [MURAL, REAR, ROOF], "as 3 pinturas do Takeshi Mori")
	check(BossRewards.unlocked_by(_stage("f03"), CampaignDef.main()).is_empty(), "f03 nao libera")
	check_eq(BossRewards.unlocked_by(_stage("f07"), CampaignDef.main()).size(), 3, "f07 libera as 3")
	var gs: Node = _gs()
	var was: bool = Settings.dev_unlock
	Settings.dev_unlock = false
	gs.new_profile()
	var shop := GarageShop.new(gs, Callable(), Callable())
	for id in IDS:
		check(gs.can_buy(gs.part(id)) != "" and shop.part_state(gs.part(id)) == GarageCards.State.LOCKED, "%s: travada" % id)
		check_eq(String(shop.part_info(gs.part(id), "").get("status", "")), "Vença Takeshi Mori pela 2ª vez", "%s: cartao" % id)
	_race(gs, "f03")
	_race(gs, "f03")
	for id in IDS:
		check(not gs.owns(id), "%s: f03 (mesmo repetida) nao libera" % id)
	_race(gs, "f07", false)
	for id in IDS:
		check(not gs.owns(id), "%s: perder a revanche nao libera" % id)
	var rw: Dictionary = _race(gs, "f07")
	for id in IDS:
		check(gs.owns(id), "%s: vencer a revanche f07 (2a vitoria) da de graca" % id)
		check(id in String(rw.get("part", "")).split(","), "%s: a tela do fim mostra a peca" % id)
	Settings.dev_unlock = was
	gs.new_profile()


func test_bots_never_use_them_nor_stamp_the_tarp() -> void:
	for id in IDS:
		for lst in [TruckConfig.BOT_MURAL, TruckConfig.BOT_REAR_PAINT, TruckConfig.BOT_ROOF_PAINT]:
			check(not (id in lst), "%s fora das listas dos bots" % id)
	for body in ["tarp", "graneleira", "dump"]:
		for seed_ in 48:
			var got: Array[String] = TruckConfig.bot_part_ids(seed_ * 7919 + 13, body, "chata")
			for pid in got:
				var d: PartDef = TruckConfig.part_def(pid)
				var on_tarp: bool = d != null and TarpSkin.takes(body, String(d.slot)) and \
						not DeckStack.truck_data(body, "chata").get("sockets", {}).has(String(AccessoryCatalog.get_instance().entry(d.accessory_id).get("socket", "")))
				check(not on_tarp, "bot %d (%s) sem pintura na lona (%s)" % [seed_, body, pid])
			for id in IDS:
				check(not (id in got), "bot %d (%s) sem %s" % [seed_, body, id])


# ---------------------------------------------------------------- parte B: lona estampada

func test_tarp_accepts_the_pictures() -> void:
	var gs: Node = _gs()
	for body in LONA_BODIES:
		for id in IDS:
			check_eq(PartRules.reason_key(gs.part(id), body, "chata"), "", "%s cabe na lona da %s" % [id, body])
		check_eq(PartRules.reason_key(gs.part("mural_tigre_branco"), body, "jac"), "", "mural antigo tambem vai na lona (%s)" % body)
	check_eq(PartRules.reason_key(gs.part(ROOF), "dump", "chata"), "reason.needs_dump_tarp", "cacamba aberta: teto pede a lona")
	check_eq(PartRules.reason_key(gs.part(ROOF), "dump", "chata", {"dump_cover": "dump_tarp_roll"}), "", "cacamba tapada: teto na lona")
	check_eq(PartRules.reason_key(gs.part(ROOF), "tanker", "chata"), "reason.unfit_box", "tanque continua sem")
	var inst: Dictionary = {"roof_paint": ROOF}
	check_eq(PartRules.drop_dependents(inst, "dump", "chata"), ["roof_paint"] as Array[String], "tirar a lona da cacamba tira o teto")
	check(Tr.t("reason.needs_dump_tarp") != "reason.needs_dump_tarp" and Tr.t("garage.tarp_art_hint") != "garage.tarp_art_hint", "textos")


func test_lona_verde_left_side_uses_esquerdo_and_follows_the_tarp() -> void:
	var t: TruckNode = _truck("tarp", IDS)
	var nodes: Array = t._acc_nodes.get(MURAL, [])
	check_eq(nodes.size(), 2, "mural nos 2 lados da lona")
	check_eq((t._acc_nodes.get(REAR, []) as Array).size(), 1, "traseira da lona")
	check_eq((t._acc_nodes.get(ROOF, []) as Array).size(), 1, "teto da lona")
	var tarp: MeshInstance3D = t.model.find_child("truck_tarp", true, false) as MeshInstance3D
	check(tarp != null and tarp.visible, "a lona de fabrica continua (a estampa fica por fora, cordas e arcos por cima)")
	var tarp_box: AABB = TarpMeasure._xf(tarp, t.model) * tarp.mesh.get_aabb() if tarp != null else AABB()
	for n in nodes:
		var mi: MeshInstance3D = (n as Node3D).get_node("tarp_art") as MeshInstance3D
		var box: AABB = mi.mesh.get_aabb()
		var mat: StandardMaterial3D = (n as Node3D).get_meta("paint_mat")
		var want: String = "mori_vale_l" if box.get_center().x < 0.0 else "mori_tigre_r"
		check_eq(mat.albedo_texture.resource_path.get_file().get_basename(), want, "lado %s com %s" % ["esquerdo" if box.get_center().x < 0.0 else "direito", want])
		check_eq(String((n as Node3D).get_meta("tarp_face")), "L" if box.get_center().x < 0.0 else "R", "face certa")
		check(box.position.y >= tarp_box.position.y - 0.02 and box.end.y <= tarp_box.end.y + 0.04, "estampa na altura da lona (%s)" % str(box))
		check(absf(absf(box.end.x if box.get_center().x > 0.0 else box.position.x) - absf(tarp_box.end.x)) < 0.04, "colada na lona (x)")
		check(box.size.z > 7.0, "estampa no comprimento da lona (%.2f m)" % box.size.z)
		check(mi.mesh.get_surface_count() == 2, "ilhoses na barra")
	t.free()


func test_tarp_material_looks_like_fabric_and_glows_at_night() -> void:
	var t: TruckNode = _truck("graneleira", IDS)
	var n: Node3D = (t._acc_nodes.get(ROOF, []) as Array)[0] if not (t._acc_nodes.get(ROOF, []) as Array).is_empty() else null
	check(n != null, "teto na lona da graneleira")
	if n != null:
		var m: StandardMaterial3D = n.get_meta("paint_mat")
		check(m.roughness >= 0.7 and m.metallic == 0.0, "fosca (lona), sem metal")
		check(m.rim_enabled and m.detail_enabled and m.detail_uv_layer == BaseMaterial3D.DETAIL_UV_2, "brilho de borda + tecido")
		check(m.detail_normal != null and m.detail_albedo != null, "textura de tecido")
		check(m.vertex_color_use_as_albedo, "barra/costuras pelo tom da grade")
		check(m.albedo_color.v >= 0.99, "nao escurece a arte")
		check(m.emission_enabled, "emissao ligada (MuralGlow)")
		t.set_mural_glow(0.5)
		check(m.emission_energy_multiplier > 0.0, "acende a noite como os murais")
		t.set_mural_glow(0.0)
		check_eq(m.emission_energy_multiplier, 0.0, "de dia sem luz")
		check(bool(n.get_meta("paint", false)), "estampa nao amassa nem cai")
	t.free()


func test_dump_cover_takes_the_roof_picture() -> void:
	var t: TruckNode = _truck("dump", ["dump_tarp_roll", ROOF, MURAL])
	var roof: Array = t._acc_nodes.get(ROOF, [])
	check_eq(roof.size(), 1, "teto em cima da lona da cacamba")
	check_eq((t._acc_nodes.get(MURAL, []) as Array).size(), 2, "mural continua na chapa da cacamba")
	if roof.size() == 1:
		var box: AABB = ((roof[0] as Node3D).get_node("tarp_art") as MeshInstance3D).mesh.get_aabb()
		check(box.position.y > 2.9 and box.size.z > 5.5, "na lona, por cima da cacamba (%s)" % str(box))
	t.free()
	var t2: TruckNode = _truck("dump", [ROOF])
	check((t2._acc_nodes.get(ROOF, []) as Array).is_empty(), "cacamba aberta: nada no teto")
	t2.free()


func test_all_lona_trucks_measure_and_stay_in_budget() -> void:
	for body in LONA_BODIES:
		for cab in ["chata", "jac", "curta", "americana", "flat_wide", "flat_quad"]:
			var model: Node3D = TruckNode.instantiate_model(body, cab)
			if model == null:
				continue
			var path: String = TruckNode.model_path(body, cab)
			var box: Dictionary = (TruckSockets.for_model(path).get("measure", {}) as Dictionary).get("box", {})
			var faces: Dictionary = TarpMeasure.measure(model, body, path.get_file().get_basename() + "|" + body, box)
			check_eq(faces.keys().size(), 4, "%s/%s: lados, traseira e teto medidos" % [body, cab])
			var tris: int = 0
			for f in faces:
				var fd: Dictionary = faces[f]
				var ext: Rect2 = TarpSkin._extent(fd)
				var mesh: ArrayMesh = TarpSkin.build_mesh(fd, {"aspect": 3.0}, Rect2(0, 0, 1, 1), ext, TarpSkin.OFFSET)
				for s in mesh.get_surface_count():
					tris += (mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3 if s == 0 else \
							(mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
				var holes: int = 0
				for o in (fd["ok"] as PackedByteArray):
					holes += 1 if o == 0 else 0
				check(holes <= 2, "%s/%s %s: sem buracos (%d)" % [body, cab, f, holes])
			check(tris > 2000 and tris < 9000, "%s/%s: estampa das 4 faces = %d triangulos (celular)" % [body, cab, tris])
			model.free()


## Peso do APK (ETC2): as 4 imagens do Takeshi Mori + emissoes e o tecido da lona (2 texturas 256x256).
func test_apk_weight_budget() -> void:
	var total: int = 0
	var n: int = 0
	for dir in [DIR, FABRIC]:
		for f in DirAccess.get_files_at(dir):
			if not f.ends_with(".import"):
				continue
			var cfg := ConfigFile.new()
			cfg.load(dir + f)
			check(int(cfg.get_value("params", "compress/mode", 0)) == 2 and bool(cfg.get_value("params", "mipmaps/generate", false)),
					"%s: VRAM + mipmaps" % f)
			if f.contains("_nrm"):
				check(int(cfg.get_value("params", "compress/normal_map", 0)) == 1, "%s: mapa de normais" % f)
			var p: String = String(cfg.get_value("remap", "path.etc2", ""))
			if p != "" and FileAccess.file_exists(p):
				total += FileAccess.open(p, FileAccess.READ).get_length()
			n += 1
	check_eq(n, 10, "4 cores + 4 emissoes + 2 do tecido")
	check(total > 0 and total < 2200 * 1000, "ETC2 da T-398 < 2,2 MB (tem %.2f MB)" % (total / 1.0e6))
