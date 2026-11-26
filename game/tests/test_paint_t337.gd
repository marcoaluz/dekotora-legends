extends TestCase
## T-337: as 4 imagens que o Marco fez para o caminhao do Chefe 1 (docs/Referencias/chefe_01) viram 3 pecas de pintura
## EXCLUSIVAS do chefe 1 (Daigo Tanaka) (mural com um desenho por lado, traseira e teto), pela ferramenta da T-299/T-303.
## T-397 (regra do Marco): pintura de chefe e lendaria e fica travada ate a 2a vitoria contra ele (f01 + revanche f06;
## PartDef.reward_of = "boss_kanto_02", BossRewards); dada uma vez so. Kanji nunca espelhado; dragao olhando para a frente.

const IN_TREE := true
const MURAL := "mural_ryu_t337"
const REAR := "rearpaint_ryu_t337"
const ROOF := "roofpaint_ryu_t337"
const IDS: Array[String] = [MURAL, REAR, ROOF]
const DIR := "res://assets/vehicles/dekotora/paint_t337/"
const MURAL_RECTS: Array[float] = [2.565, 2.824, 3.206, 3.347, 3.551, 3.663, 3.966, 4.114, 4.468, 4.759, 5.412, 5.794, 6.132,
		6.186, 6.907, 7.054, 11.741, 12.704, 13.556, 20.375, 22.75, 23.0]
const REAR_RECTS: Array[float] = [1.071, 1.151, 1.213, 1.263, 2.227, 3.667, 6.188]
const ROOF_RECTS: Array[float] = [0.182, 0.22, 0.25, 0.276, 0.298, 0.373, 0.406, 0.466]


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _boss_stage() -> CampaignStageDef:
	return _stage("f01")


func _stage(id: String) -> CampaignStageDef:
	for s in CampaignDef.main().all_stages():
		if String(s.id) == id:
			return s
	return null


func _win(gs: Node, id: String) -> void:
	gs.pending_stage = _stage(id)
	gs.apply_campaign_result({"outcome": "win", "position": 1, "time": 180.0})


func _stem(art: Dictionary) -> String:
	return String(art["tex"]).get_file().get_basename()


func test_pieces_are_exclusive_boss_paints() -> void:
	var c := AccessoryCatalog.get_instance()
	var slots: Dictionary = {MURAL: "mural", REAR: "rear_paint", ROOF: "roof_paint"}
	for id in IDS:
		var e: Dictionary = c.entry(id)
		var d: PartDef = TruckConfig.part_def(id)
		check(not e.is_empty() and d != null, "%s no catalogo e .tres" % id)
		if d == null:
			continue
		check_eq(String(d.slot), String(slots[id]), "%s: encaixe" % id)
		check_eq(d.reward_of, "boss_kanto_02", "%s: premio do chefe 1 (Daigo)" % id)
		check_eq(String(d.rarity), "lendaria", "%s: lendaria" % id)
		check(d.price > 0 and d.fame > 0 and d.weight_kg == 0.0, "%s: valor/Destaque, peso 0" % id)
		check_eq(String(e["t299"]["task"]), "T-337", "%s: tarefa" % id)
		check(String(e.get("license", "")).begins_with("arte do Marco"), "%s: origem = arte do Marco" % id)
		check(Tr.t(d.display_key) != d.display_key, "%s: nome pt-BR" % id)
		check(ResourceLoader.exists("res://assets/ui/thumbs/parts/%s.png" % id), "%s: miniatura da garagem" % id)
	var rematch: CampaignStageDef = _stage("f06")
	check(rematch != null, "revanche do chefe existe")
	for id in IDS:
		check(id in BossRewards.unlocked_by(rematch, CampaignDef.main()), "%s: vem na revanche (2a vitoria)" % id)
		check(not (id in BossRewards.unlocked_by(_boss_stage(), CampaignDef.main())), "%s: nao vem na 1a vitoria" % id)


func test_murals_face_forward_and_kanji_is_never_mirrored() -> void:
	var e: Dictionary = AccessoryCatalog.get_instance().entry(MURAL)
	check(e["paint"].has("R") and e["paint"].has("L"), "os 2 lados")
	check_eq(_stem(e["paint"]["L"][0]), "ryu_mural_l", "lado esquerdo = Esquerdo.png (dragao + kanji colado)")
	check_eq(_stem(e["paint"]["R"][0]), "ryu_mural_r", "lado direito = Direito.png (決意)")
	for id in IDS:
		var p: Dictionary = AccessoryCatalog.get_instance().entry(id)["paint"]
		for side in p:
			for art in p[side]:
				check(not bool(art.get("flip", false)), "%s %s: sem espelho (as 4 imagens tem kanji)" % [id, side])
	for art in e["paint"]["L"]:
		check(float(art["focus"][0]) <= 0.5, "esquerdo: rosto do dragao na metade da frente (%.2f)" % float(art["focus"][0]))
	var roof: Dictionary = AccessoryCatalog.get_instance().entry(ROOF)["paint"]["R"][0]
	check(not bool(roof.get("rot", false)), "teto em pe: sem giro (cabeca na frente, kanji atras)")
	check_near(float(roof["aspect"]), 1.0 / 3.0, 0.01, "teto 1:3")


## Peso do APK (ETC2): 4 imagens (2 laterais compostas, traseira 768x640, teto 320x960).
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
	check(total > 0 and total < 1500 * 1000, "ETC2 da T-337 < 1,5 MB (tem %.2f MB)" % (total / 1.0e6))


func test_every_face_barely_stretches_and_keeps_the_face() -> void:
	var c := AccessoryCatalog.get_instance()
	for id in IDS:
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
	# bau comum (3,5-4,2:1): o mural mostra pelo menos 70% da altura da composicao (kanji 龍 e 決意 inteiros)
	var m: Dictionary = c.entry(MURAL)
	for side in ["L", "R"]:
		for ra in [3.551, 3.663, 4.114]:
			var w2: Rect2 = PaintFit.art_window(PaintFit.art_for(m, side, ra), ra)
			check(w2.size.y >= 0.7, "mural %s em %.2f mostra %.0f%% da altura" % [side, ra, w2.size.y * 100.0])


func test_fits_box_canter_and_dump() -> void:
	var c := AccessoryCatalog.get_instance()
	for bc in [["base", "chata"], ["canter", "canter"], ["dump", "chata"]]:
		var data: Dictionary = DeckStack.truck_data(bc[0], bc[1])
		var model: Node3D = PartFit.load_model(TruckNode.model_path(bc[0], bc[1]), bc[0], bc[1])
		for id in ([MURAL, REAR] if bc[0] == "dump" else IDS):
			var p: Array[String] = PartFit.check_part(model, data, c, id)
			check(p.is_empty(), "%s em %s/%s: %s" % [id, bc[0], bc[1], "; ".join(p)])
		model.free()


func test_locked_until_the_boss_is_beaten() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	var shop := GarageShop.new(gs, Callable(), Callable())
	for id in IDS:
		var d: PartDef = gs.part(id)
		check(not gs.owns(id), "%s: perfil novo nao tem" % id)
		check(gs.can_buy(d) != "", "%s: nao se compra (premio do chefe)" % id)
		check_eq(shop.part_state(d), GarageCards.State.LOCKED, "%s: cartao travado (cadeado)" % id)
		check(String(shop.part_info(d, "").get("status", "")).begins_with("Vença"), "%s: cartao diz quem vencer" % id)
	_win(gs, "f01")
	for id in IDS:
		check(not gs.owns(id), "%s: 1a vitoria contra o Daigo ainda nao da (T-397)" % id)
		check(String(shop.part_info(gs.part(id), "").get("status", "")).contains("2ª vez"), "%s: cartao diz pela 2a vez" % id)
	_win(gs, "f06")
	for id in IDS:
		check(gs.owns(id), "%s: na garagem depois de vencer o Daigo pela 2a vez" % id)
		check_eq(shop.part_state(gs.part(id)), GarageCards.State.OWNED, "%s: cartao destravado" % id)
		check(gs.can_install(id) == "", "%s: pode instalar" % id)
	check(CampaignProgress.late_rewards(gs.profile).is_empty(), "vitoria nova: nada a dar de novo")
	gs.campaign_outro = {}
	gs.new_profile()


func test_marco_test_mode_unlocks_without_owning() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	var shop := GarageShop.new(gs, Callable(), Callable())
	var was: bool = Settings.dev_unlock
	Settings.dev_unlock = true
	for id in IDS:
		check(not shop.boss_locked(gs.part(id)), "%s: modo de teste mostra destravada" % id)
		check(gs.can_buy(gs.part(id)) == "", "%s: modo de teste deixa pegar (%s)" % [id, gs.can_buy(gs.part(id))])
	Settings.dev_unlock = was
	gs.new_profile()


## T-397: perfil salvo que ja tinha vencido as 2 fases do Daigo ganha as 3 ao abrir o jogo, uma vez so (vendida nao volta);
## quem so venceu a f01 nao ganha.
func test_players_who_already_beat_boss1_get_them_once() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	var d: Dictionary = CampaignProgress.data(gs.profile)
	(d["stages"] as Dictionary)["f01"] = {"won": true, "tries": 1}
	(d["rewarded"] as Dictionary)["f01"] = true
	gs.migrate_profile()
	for id in IDS:
		check(not gs.owns(id), "%s: so a f01 vencida: ainda nao" % id)
	(d["stages"] as Dictionary)["f06"] = {"won": true, "tries": 2}
	(d["rewarded"] as Dictionary)["f06"] = true
	gs.migrate_profile()
	for id in IDS:
		check(gs.owns(id), "%s: ganhou ao abrir o jogo" % id)
	gs.sell(MURAL)
	check(not gs.owns(MURAL), "vendeu o mural")
	gs.migrate_profile()
	check(not gs.owns(MURAL), "peca vendida nao volta (dada uma vez so)")
	gs.new_profile()
