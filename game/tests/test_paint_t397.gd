extends TestCase
## T-397: as 4 imagens que o Marco fez para o caminhao da Reika Nakamura (docs/Personagens/Reika Nakamura - Gotica/
## Pintura do caminhão) viram 3 pecas de pintura no grupo Wallpapers (mural com um desenho por lado, traseira e teto),
## pela ferramenta da T-299 (`tools/import_murais_t299.py`), para o Marco montar o caminhao dela na garagem e no editor
## de rivais. Lado esquerdo = a imagem "left", direito = a "right"; sem espelho e sem recorte (as imagens ja vem no
## tamanho das texturas). Regra do Marco: pintura de chefe e LENDARIA e so sai na 2a vitoria contra o chefe (Reika Nakamura: f02 +
## revanche f08; BossRewards, RivalDef.reward_wins). Bots e rivais aleatorios nao usam (listas fixas em TruckConfig).

const IN_TREE := true
const MURAL := "wall_reika_gatos"
const REAR := "wallrear_reika_urso"
const ROOF := "wallroof_reika_urso"
const IDS: Array[String] = [MURAL, REAR, ROOF]
const SLOTS: Dictionary = {MURAL: "mural", REAR: "rear_paint", ROOF: "roof_paint"}
## PROPOSTA (lendaria, a faixa das pinturas do chefe 1 da T-337): [preco, Destaque]
const PRICES: Dictionary = {MURAL: [90000, 52], REAR: [45000, 30], ROOF: [36000, 24]}
const DIR := "res://assets/vehicles/dekotora/paint_t397/"
## textura -> tamanho (o mesmo das imagens do Marco: nada reduzido nem cortado)
const TEX: Dictionary = {"reika_gato_l": Vector2i(1536, 512), "reika_gato_r": Vector2i(1536, 512),
		"reika_urso_rear": Vector2i(768, 640), "reika_urso_top": Vector2i(320, 960)}
const MURAL_RECTS: Array[float] = [2.565, 2.824, 3.206, 3.347, 3.551, 3.663, 3.966, 4.114, 4.468, 4.759, 5.412, 5.794, 6.132,
		6.186, 6.907, 7.054, 11.741, 12.704, 13.556, 20.375, 22.75, 23.0]
const REAR_RECTS: Array[float] = [1.071, 1.151, 1.213, 1.263, 2.227, 3.667, 6.188]
const ROOF_RECTS: Array[float] = [0.182, 0.22, 0.25, 0.276, 0.298, 0.373, 0.406, 0.466]


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _stem(art: Dictionary) -> String:
	return String(art["tex"]).get_file().get_basename()


func _en(key: String) -> String:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/en.json"))
	return String((d as Dictionary).get(key, "")) if d is Dictionary else ""


func test_pieces_exist_as_legendary_boss_paints() -> void:
	var c := AccessoryCatalog.get_instance()
	for id in IDS:
		var e: Dictionary = c.entry(id)
		var d: PartDef = TruckConfig.part_def(id)
		check(not e.is_empty() and d != null, "%s no catalogo e .tres" % id)
		if d == null:
			continue
		check_eq(String(d.slot), String(SLOTS[id]), "%s: encaixe" % id)
		check_eq(PaintFit.group_of(e), "wallpapers", "%s: grupo Wallpapers" % id)
		check_eq(String(e["t299"]["task"]), "T-397", "%s: tarefa" % id)
		check(String(e.get("license", "")).begins_with("arte do Marco"), "%s: origem = arte do Marco" % id)
		check_eq([d.price, d.fame], PRICES[id], "%s: preco/Destaque (proposta)" % id)
		check(d.weight_kg == 0.0 and d.durability == 0.0, "%s: pintura (peso 0)" % id)
		check_eq(d.reward_of, "boss_punk", "%s: pintura da chefe Reika Nakamura (boss_punk)" % id)
		check_eq(String(d.rarity), "lendaria", "%s: lendaria" % id)
		check(d.fame_required == 0 and not d.shop_hidden and d.rival_exclusive == "", "%s: sem trava de fama, aparece na garagem" % id)
		check(BossRewards.is_boss_paint(d), "%s: regra das pinturas de chefe" % id)
		check(Tr.t(d.display_key).begins_with("Nakamura · "), "%s: nome pt-BR com a personagem (%s)" % [id, Tr.t(d.display_key)])
		check(_en(d.display_key).begins_with("Nakamura · "), "%s: nome em ingles" % id)
		check(ResourceLoader.exists("res://assets/ui/thumbs/parts/%s.png" % id), "%s: miniatura da garagem" % id)


func test_textures_load_at_the_size_marco_made() -> void:
	for stem in TEX:
		for suf in ["", "_emit"]:
			var path: String = DIR + String(stem) + suf + (".jpg" if suf == "" else ".png")
			var t: Texture2D = load(path) as Texture2D
			check(t != null, "%s carrega" % path)
			if t != null and suf == "":
				check_eq(Vector2i(t.get_width(), t.get_height()), TEX[stem], "%s: tamanho da imagem do Marco" % stem)


func test_left_side_uses_left_image_never_mirrored_nor_cropped() -> void:
	var c := AccessoryCatalog.get_instance()
	var m: Dictionary = c.entry(MURAL)
	check(m["paint"].has("R") and m["paint"].has("L"), "mural: os 2 lados")
	for art in m["paint"]["L"]:
		check_eq(_stem(art), "reika_gato_l", "lado esquerdo = gothic_cat_left")
	for art in m["paint"]["R"]:
		check_eq(_stem(art), "reika_gato_r", "lado direito = gothic_cat_right")
	check_eq(_stem(c.entry(REAR)["paint"]["R"][0]), "reika_urso_rear", "traseira = gothic_bear_rear")
	check_eq(_stem(c.entry(ROOF)["paint"]["R"][0]), "reika_urso_top", "teto = gothic_bear_top")
	for id in IDS:
		var p: Dictionary = c.entry(id)["paint"]
		for side in p:
			for art in p[side]:
				check(not bool(art.get("flip", false)) and not bool(art.get("rot", false)), "%s %s: sem espelho nem giro" % [id, side])
	# a variante principal pega a imagem inteira (3:1 no mural, 1:3 em pe no teto); a traseira 1,17 quase inteira
	for side in ["R", "L"]:
		check_eq(m["paint"][side][0]["crop"], [0.0, 0.0, 1.0, 1.0], "mural %s: imagem inteira" % side)
	check_eq(c.entry(ROOF)["paint"]["R"][0]["crop"], [0.0, 0.0, 1.0, 1.0], "teto: imagem inteira, em pe")
	var rc: Array = c.entry(REAR)["paint"]["R"][0]["crop"]
	check(float(rc[2]) >= 0.97 and float(rc[3]) >= 0.999, "traseira das portas: quase inteira (%s)" % str(rc))


func test_every_face_barely_stretches_and_keeps_the_face() -> void:
	var c := AccessoryCatalog.get_instance()
	for id in IDS:
		var e: Dictionary = c.entry(id)
		var slot: String = String(SLOTS[id])
		var rects: Array[float] = MURAL_RECTS if slot == "mural" else (REAR_RECTS if slot == "rear_paint" else ROOF_RECTS)
		for side in e["paint"]:
			for ra in rects:
				var art: Dictionary = PaintFit.art_for(e, side, ra)
				var w: Rect2 = PaintFit.art_window(art, ra)
				var shown: float = float(art["aspect"]) * w.size.x / w.size.y
				check(ra / shown <= 1.07 and ra / shown >= 0.95, "%s %s em %.2f: estica %.2f" % [id, side, ra, ra / shown])
				var f: Vector2 = Vector2(float(art["focus"][0]), float(art["focus"][1]))
				check(w.grow(0.001).has_point(f), "%s %s em %.2f: rosto dentro do corte" % [id, side, ra])


func test_in_the_right_garage_slots_and_in_the_rival_editor() -> void:
	var gs: Node = _gs()
	for id in IDS:
		var plist: Array[PartDef] = gs.parts_for_slot(String(SLOTS[id]))
		var ids: Array = plist.map(func(d: PartDef) -> String: return String(d.id))
		check(id in ids, "%s na lista do encaixe %s" % [id, SLOTS[id]])
		var wp: Array = GarageShop.filter_paints(plist, "wallpapers").map(func(d: PartDef) -> String: return String(d.id))
		check(id in wp, "%s no filtro Wallpapers" % id)
		var pin: Array = GarageShop.filter_paints(plist, "pinturas").map(func(d: PartDef) -> String: return String(d.id))
		check(not (id in pin), "%s fora do filtro Pinturas" % id)
	# editor de rivais (modo criador, T-314): a garagem do rival tem todas as pecas da loja
	var sp: Dictionary = RivalSandbox.sandbox_profile(gs, null, 1)
	for id in IDS:
		check((sp["owned"] as Dictionary).has(id), "%s na garagem do editor de rivais" % id)


func test_truck_mounts_left_image_on_the_left_side() -> void:
	var gs: Node = _gs()
	var t := TruckNode.new()
	t.body_kind = "base"
	t._ready()                                       # fora da arvore: monta o modelo na hora
	var defs: Array[PartDef] = [gs.part(MURAL), gs.part(REAR), gs.part(ROOF)]
	t.apply_loadout(defs)
	var nodes: Array = t._acc_nodes.get(MURAL, [])
	check_eq(nodes.size(), 2, "mural nos 2 lados")
	check_eq((t._acc_nodes.get(REAR, []) as Array).size(), 1, "traseira montada")
	check_eq((t._acc_nodes.get(ROOF, []) as Array).size(), 1, "teto montado")
	if nodes.size() == 2:
		var data: Dictionary = DeckStack.truck_data("base", "chata")
		var e: Dictionary = AccessoryCatalog.get_instance().entry(MURAL)
		var lx: float = float((PaintFit.rect_of(data, e, "L")["c"] as Array)[0])
		var rx: float = float((PaintFit.rect_of(data, e, "R")["c"] as Array)[0])
		check(signf(lx) != signf(rx), "encaixes esquerdo e direito em lados opostos")
		for n in nodes:
			var mi: MeshInstance3D = (n as Node3D).get_node("paint") as MeshInstance3D
			var cx: float = mi.mesh.get_aabb().get_center().x
			var mat: StandardMaterial3D = (n as Node3D).get_meta("paint_mat")
			var want: String = "reika_gato_l" if signf(cx) == signf(lx) else "reika_gato_r"
			check_eq(mat.albedo_texture.resource_path.get_file().get_basename(), want,
					"lado %s com a imagem %s" % ["esquerdo" if want.ends_with("_l") else "direito", want])
	t.free()


func test_fits_box_canter_and_dump() -> void:
	var c := AccessoryCatalog.get_instance()
	for bc in [["base", "chata"], ["canter", "canter"], ["dump", "chata"]]:
		var data: Dictionary = DeckStack.truck_data(bc[0], bc[1])
		var model: Node3D = PartFit.load_model(TruckNode.model_path(bc[0], bc[1]), bc[0], bc[1])
		for id in ([MURAL, REAR] if bc[0] == "dump" else IDS):
			var p: Array[String] = PartFit.check_part(model, data, c, id)
			check(p.is_empty(), "%s em %s/%s: %s" % [id, bc[0], bc[1], "; ".join(p)])
		model.free()


func test_bots_and_random_rivals_never_use_them() -> void:
	for id in IDS:
		for lst in [TruckConfig.BOT_MURAL, TruckConfig.BOT_REAR_PAINT, TruckConfig.BOT_ROOF_PAINT]:
			check(not (id in lst), "%s fora das listas dos bots" % id)
	for seed_ in 64:
		var got: Array[String] = TruckConfig.bot_part_ids(seed_ * 7919 + 13)
		for id in IDS:
			check(not (id in got), "bot %d sem %s" % [seed_, id])


## Peso do APK (ETC2): 4 imagens (2 laterais 1536x512, traseira 768x640, teto 320x960) + emissoes em 1/4 = 1,68 MB medidos.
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
	check_eq(n, 8, "4 imagens = 4 cores + 4 emissoes")
	check(total > 0 and total < 2000 * 1000, "ETC2 da T-397 < 2 MB (tem %.2f MB)" % (total / 1.0e6))


func _stage(id: String) -> CampaignStageDef:
	for s in CampaignDef.main().all_stages():
		if String(s.id) == id:
			return s
	return null


func _race(gs: Node, id: String, win: bool = true) -> void:
	gs.pending_stage = _stage(id)
	gs.apply_campaign_result({"outcome": "win" if win else "lose", "position": 1 if win else 2, "time": 180.0})
	gs.campaign_outro = {}


func test_reika_rematch_is_the_one_that_unlocks() -> void:
	check_eq(String(_stage("f02").rival_id), "boss_punk", "f02 = 1o encontro com a Reika Nakamura")
	check_eq(String(_stage("f08").rival_id), "boss_punk", "f08 = revanche da Reika Nakamura")
	check_eq(BossRewards.wins_needed("boss_punk"), 2, "Reika Nakamura: 2 vitorias")
	check_eq(BossRewards.paints_of("boss_punk"), IDS, "as 3 pinturas da Reika Nakamura")
	check(BossRewards.unlocked_by(_stage("f02"), CampaignDef.main()).is_empty(), "f02 nao libera")
	check_eq(BossRewards.unlocked_by(_stage("f08"), CampaignDef.main()).size(), 3, "f08 libera as 3 (resumo do premio)")
	# Renji (f11) e Daichi (f12): um encontro so = 1 vitoria (decisao do Marco, 2026-11-14)
	check_eq(BossRewards.wins_needed("boss_suit"), 1, "Renji: 1 vitoria")
	check_eq(BossRewards.wins_needed("boss_oyabun"), 1, "Daichi: 1 vitoria")
	check_eq(BossRewards.items_of("boss_punk"), IDS, "itens da Reika Nakamura = as 3 pinturas (sem extras)")
	# chaves da lista de itens (RivalDef.win_rewards, vazia hoje): "part:x" = peca x, "mech:y" = item mecanico
	check_eq(BossRewards.key_of("part:wall_reika_gatos"), MURAL, "part: vira o id da peca")
	check_eq([BossRewards.kind_of("mech:turbo_twin"), BossRewards.id_of("mech:turbo_twin")], ["mech", "turbo_twin"], "mech:")
	check_eq(BossRewards.kind_of(MURAL), "part", "sem tipo = peca")
	for rid in ["boss_kanto_02", "boss_veteran", "boss_drift", "boss_geisha"]:
		check_eq(BossRewards.wins_needed(rid), 2, "%s: 2 vitorias (padrao)" % rid)


func test_locked_until_the_second_win_against_reika() -> void:
	var gs: Node = _gs()
	var was: bool = Settings.dev_unlock
	Settings.dev_unlock = false
	gs.new_profile()
	var shop := GarageShop.new(gs, Callable(), Callable())
	for id in IDS:
		var d: PartDef = gs.part(id)
		check(not gs.owns(id) and gs.can_buy(d) != "", "%s: nao se compra" % id)
		check(gs.can_install(id) != "" and not gs.install(id), "%s: travada nao monta" % id)
		check_eq(shop.part_state(d), GarageCards.State.LOCKED, "%s: cartao com cadeado" % id)
		check_eq(String(shop.part_info(d, "").get("status", "")), "Vença Reika Nakamura pela 2ª vez", "%s: motivo no cartao" % id)
		check(gs.can_buy(d).contains("pela 2ª vez"), "%s: motivo na ficha (%s)" % [id, gs.can_buy(d)])
	_race(gs, "f02", false)
	_race(gs, "f02")
	for id in IDS:
		check(not gs.owns(id), "%s: 1a vitoria contra a Reika Nakamura (f02) nao libera" % id)
	_race(gs, "f02")
	for id in IDS:
		check(not gs.owns(id), "%s: repetir a f02 nao conta como 2a vitoria" % id)
	_race(gs, "f08", false)
	for id in IDS:
		check(not gs.owns(id), "%s: perder a revanche nao libera" % id)
	gs.pending_stage = _stage("f08")
	var rw: Dictionary = gs.apply_campaign_result({"outcome": "win", "position": 1, "time": 180.0})
	gs.campaign_outro = {}
	for id in IDS:
		check(gs.owns(id), "%s: vencer a revanche (2a vitoria) da de graca" % id)
		check(id in String(rw.get("part", "")).split(","), "%s: a tela do fim mostra a peca" % id)
		check_eq(shop.part_state(gs.part(id)), GarageCards.State.OWNED, "%s: cartao destravado" % id)
		check(gs.can_install(id) == "", "%s: pode montar" % id)
	check(gs.install(MURAL), "monta o mural")
	gs.sell(REAR)
	_race(gs, "f08")
	gs.migrate_profile()
	check(not gs.owns(REAR), "vendida nao volta (dada uma vez so)")
	# salvar/carregar: o registro fica no save
	var saved: Dictionary = JSON.parse_string(JSON.stringify(gs.profile))
	check(((saved["campaign"] as Dictionary)["given"] as Dictionary).has(ROOF), "registro no save (given)")
	Settings.dev_unlock = was
	gs.new_profile()


func test_old_profile_loads_and_gets_them_if_already_won_twice() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	gs.profile.erase("campaign")                     # perfil bem antigo: sem Campanha
	gs.migrate_profile()
	for id in IDS:
		check(not gs.owns(id), "%s: perfil antigo sem vitorias nao ganha" % id)
	gs.new_profile()
	var d: Dictionary = CampaignProgress.data(gs.profile)    # salvo antes da T-397 com as 2 fases da Reika Nakamura vencidas
	(d["stages"] as Dictionary)["f02"] = {"won": true, "tries": 1}
	(d["stages"] as Dictionary)["f08"] = {"won": true, "tries": 3}
	(d["rewarded"] as Dictionary)["f02"] = true
	(d["rewarded"] as Dictionary)["f08"] = true
	gs.migrate_profile()
	for id in IDS:
		check(gs.owns(id), "%s: ganha ao abrir o jogo" % id)
	check(BossRewards.due(gs.profile, CampaignDef.main()).is_empty(), "idempotente")
	gs.new_profile()


func test_test_mode_and_rival_editor_unlock() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	var shop := GarageShop.new(gs, Callable(), Callable())
	var was: bool = Settings.dev_unlock
	Settings.dev_unlock = true
	for id in IDS:
		check(not shop.boss_locked(gs.part(id)), "%s: modo de teste mostra destravada" % id)
		check(gs.can_buy(gs.part(id)) == "", "%s: modo de teste deixa pegar" % id)
	Settings.dev_unlock = was
	var sp: Dictionary = RivalSandbox.sandbox_profile(gs, null, 1)    # editor de rivais: tudo "possuido"
	var keep: Dictionary = gs.profile
	gs.profile = sp
	for id in IDS:
		check(gs.can_install(id) == "", "%s: no editor de rivais o Marco monta mesmo travada" % id)
	gs.profile = keep
	gs.new_profile()
