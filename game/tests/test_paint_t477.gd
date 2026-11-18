extends TestCase
## T-477: as 4 pinturas que o Marco fez para o caminhao do Daichi Shirogane (docs/Personagens/Daichi Shirogane - Yakuza/
## Pintura Caminha, PNG) viram 3 pecas (mural com um desenho por lado, traseira, teto), grupo Wallpapers, pela ferramenta da
## T-299 (`tools/import_murais_t299.py`, bloco T-477 de lib/t299_murais.py), no mesmo padrao da T-458. Sem espelho e sem
## recorte nosso; kanji (鬼神, 修羅, 鬼王, 血) nunca espelhado. Regra do Marco (T-397): pintura de chefe e LENDARIA e sai de
## graca na vitoria que libera; o Daichi (boss_oyabun, f12, um encontro so) libera na 1a vitoria. Bots nao usam.
## Encaixe medido em TODOS os caminhoes (truck/sockets/*.json) que tem a face. Peso do APK conferido.

const IN_TREE := true
const PF := preload("res://tests/test_part_fit.gd")
const DIR := "res://assets/vehicles/dekotora/paint_t477/"
const BOSS := "boss_oyabun"
const WHO := "Daichi Shirogane"
const PREFIX := "Shirogane · "
const STAGE := "f12"
const FOLDER := "Daichi Shirogane - Yakuza/Pintura Caminha"
const PRICE: Dictionary = {"mural": [90000, 52], "rear_paint": [45000, 30], "roof_paint": [36000, 24]}  # padrao das de chefe
const SIZE: Dictionary = {"mural": Vector2i(1536, 512), "rear_paint": Vector2i(768, 640), "roof_paint": Vector2i(320, 960)}
const IDS: Array[String] = ["wall_shirogane_samurai", "wallrear_shirogane_oni", "wallroof_shirogane_sangue"]
## texturas: lado esquerdo, lado direito, traseira, teto (na mesma ordem das imagens em SRC)
const TEX: Array[String] = ["shirogane_samurai_l", "shirogane_samurai_r", "shirogane_oni_rear", "shirogane_sangue_top"]
const SRC: Array[String] = ["Samurai Oni sob a Lua Cheia.png", "Samurai Oni Sob o Kanji Dourado.png",
	"Máscara do Oni Rei Sob a Lua.png", "Máscara Oni e Kanji do Sangue.png"]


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


func test_pieces_exist_as_legendary_boss_paints() -> void:
	var c := AccessoryCatalog.get_instance()
	for id in IDS:
		var e: Dictionary = c.entry(id)
		var d: PartDef = TruckConfig.part_def(id)
		check(not e.is_empty() and d != null, "%s no catalogo e .tres" % id)
		if d == null or e.is_empty():
			continue
		check_eq(PaintFit.group_of(e), "wallpapers", "%s: grupo Wallpapers" % id)
		check_eq(String(e["t299"]["task"]), "T-477", "%s: tarefa" % id)
		check(String(e.get("license", "")).begins_with("arte do Marco"), "%s: origem = arte do Marco" % id)
		check_eq([d.price, d.fame], PRICE[String(d.slot)], "%s: preco/Destaque (padrao das pinturas de chefe)" % id)
		check(d.weight_kg == 0.0 and d.durability == 0.0, "%s: pintura (peso 0)" % id)
		check_eq(d.reward_of, BOSS, "%s: pintura do chefe %s" % [id, BOSS])
		check_eq(String(d.rarity), "lendaria", "%s: lendaria" % id)
		check(d.fame_required == 0 and not d.shop_hidden and d.rival_exclusive == "", "%s: aparece na garagem" % id)
		check(BossRewards.is_boss_paint(d), "%s: regra das pinturas de chefe" % id)
		check(Tr.t(d.display_key).begins_with(PREFIX), "%s: nome pt-BR com o sobrenome (%s)" % [id, Tr.t(d.display_key)])
		check(_en(d.display_key).begins_with(PREFIX), "%s: nome em ingles (%s)" % [id, _en(d.display_key)])
		check(ResourceLoader.exists("res://assets/ui/thumbs/parts/%s.png" % id), "%s: miniatura da garagem" % id)
	check_eq([String(TruckConfig.part_def(IDS[0]).slot), String(TruckConfig.part_def(IDS[1]).slot),
			String(TruckConfig.part_def(IDS[2]).slot)], ["mural", "rear_paint", "roof_paint"], "mural, traseira, teto")


func test_the_four_pictures_are_used_whole_never_mirrored() -> void:
	var c := AccessoryCatalog.get_instance()
	var base: String = ProjectSettings.globalize_path("res://").path_join("../docs/Personagens/" + FOLDER)
	var used: Array = []
	for id in IDS:
		used.append_array(c.entry(id)["t299"]["src"] as Array)
	for f in SRC:
		check(FileAccess.file_exists(base.path_join(f)), "original %s continua na pasta" % f)
		check(f in used, "%s usada por uma peca (nenhuma sobra)" % f)
	var m: Dictionary = c.entry(IDS[0])
	for art in m["paint"]["L"]:
		check_eq(_stem(art), TEX[0], "lado esquerdo = samurai sob a lua (鬼神 na frente)")
	for art in m["paint"]["R"]:
		check_eq(_stem(art), TEX[1], "lado direito = samurai sob o kanji (修羅 na frente)")
	check_eq(_stem(c.entry(IDS[1])["paint"]["R"][0]), TEX[2], "traseira = mascara do Oni Rei")
	check_eq(_stem(c.entry(IDS[2])["paint"]["R"][0]), TEX[3], "teto = mascaras e o kanji do sangue")
	for id in IDS:
		for side in c.entry(id)["paint"]:
			for art in c.entry(id)["paint"][side]:
				check(not bool(art.get("flip", false)) and not bool(art.get("rot", false)), "%s %s: sem espelho nem giro" % [id, side])
	for side in ["R", "L"]:
		check_eq(m["paint"][side][0]["crop"], [0.0, 0.0, 1.0, 1.0], "mural %s: a imagem inteira" % side)
	check_eq(c.entry(IDS[2])["paint"]["R"][0]["crop"], [0.0, 0.0, 1.0, 1.0], "teto: imagem inteira, em pe")
	var rc: Array = c.entry(IDS[1])["paint"]["R"][0]["crop"]    # 1,2:1 nas portas 1,17:1: so a sobra das bordas (2,5%)
	check(float(rc[3]) == 1.0 and float(rc[2]) >= 0.97, "traseira: quase inteira nas portas (%s)" % str(rc))
	var slots: Array[String] = ["mural", "mural", "rear_paint", "roof_paint"]
	for i in 4:
		for suf in ["", "_emit"]:
			var path: String = DIR + TEX[i] + suf + (".jpg" if suf == "" else ".png")
			var t: Texture2D = load(path) as Texture2D
			check(t != null, "%s carrega" % path)
			if t != null and suf == "":
				check_eq(Vector2i(t.get_width(), t.get_height()), SIZE[slots[i]], "%s: tamanho" % TEX[i])


func test_unlock_on_the_first_win_against_daichi() -> void:
	var camp: CampaignDef = CampaignDef.main()
	check_eq(String(_stage(STAGE).rival_id), BOSS, "%s = chefe %s" % [STAGE, BOSS])
	check_eq(BossRewards.wins_needed(BOSS), 1, "Daichi: 1 vitoria (um encontro so)")
	check_eq(BossRewards.paints_of(BOSS), IDS, "Daichi: as 3 pinturas")
	check_eq(BossRewards.unlocked_by(_stage(STAGE), camp).size(), 3, "%s libera as 3" % STAGE)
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
		check_eq(String(shop.part_info(d, "").get("status", "")), "Vença %s" % WHO, "%s: texto do cartao" % id)
	_race(gs, STAGE, false)
	for id in IDS:
		check(not gs.owns(id), "%s: perder nao libera" % id)
	var rw: Dictionary = _race(gs, STAGE)
	for id in IDS:
		check(gs.owns(id), "%s: a vitoria na f12 da de graca" % id)
		check(id in String(rw.get("part", "")).split(","), "%s: a tela do fim mostra a peca" % id)
		check_eq(shop.part_state(gs.part(id)), GarageCards.State.OWNED, "%s: cartao destravado" % id)
		check(gs.can_install(id) == "", "%s: pode montar" % id)
	Settings.dev_unlock = was
	gs.new_profile()


func test_old_profile_that_already_won_gets_them_once() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	var d: Dictionary = CampaignProgress.data(gs.profile)
	(d["stages"] as Dictionary)[STAGE] = {"won": true, "tries": 1}
	(d["rewarded"] as Dictionary)[STAGE] = true
	gs.migrate_profile()
	for id in IDS:
		check(gs.owns(id), "%s: ganha ao abrir o jogo" % id)
	check(BossRewards.due(gs.profile, CampaignDef.main()).is_empty(), "idempotente")
	gs.sell("wallrear_shirogane_oni")
	gs.migrate_profile()
	check(not gs.owns("wallrear_shirogane_oni"), "vendida nao volta (dada uma vez so)")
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
	var keep: Dictionary = gs.profile
	gs.profile = RivalSandbox.sandbox_profile(gs, null, 1)    # editor de rivais: tudo "possuido"
	for id in IDS:
		check(gs.can_install(id) == "", "%s: no editor de rivais o Marco monta" % id)
	gs.profile = keep
	gs.new_profile()


## Encaixe medido em TODOS os caminhoes (56 modelos: 7 cabines x carrocerias, Canter...): cada peca monta no retangulo
## medido da face, sem sair dela nem entrar nas zonas protegidas. Caminhao sem a face (carroceria aberta) e pulado.
func test_fits_every_truck_that_has_the_face() -> void:
	var c := AccessoryCatalog.get_instance()
	var faces: Dictionary = {IDS[0]: ["mural_r", "mural_l"], IDS[1]: ["rear_paint"], IDS[2]: ["roof_paint"]}
	var checked: Dictionary = {IDS[0]: 0, IDS[1]: 0, IDS[2]: 0}
	var trucks: int = 0
	for m in PF.models():
		var todo: Array[String] = []
		for id in IDS:
			var has_all: bool = true
			for k in faces[id]:
				if not TruckSockets.socket(m["data"], String(k)).has("rect"):
					has_all = false
			if has_all:
				todo.append(id)
		if todo.is_empty():
			continue
		var model: Node3D = PartFit.load_model(m["path"], m["body"], m["cab"])
		if model == null:
			continue
		trucks += 1
		for id in todo:
			var p: Array[String] = PartFit.check_part(model, m["data"], c, id)
			check(p.is_empty(), "%s em %s: %s" % [id, m["stem"], "; ".join(p)])
			checked[id] = int(checked[id]) + 1
		model.free()
	# (2026-11-18: 56 modelos; 38 com laterais e traseira medidas (baus fechados + cacambas), 32 com teto (so bau fechado))
	check(PF.models().size() >= 56, "%d modelos de caminhao" % PF.models().size())
	check(trucks >= 38, "%d caminhoes com face medida conferidos" % trucks)
	check(int(checked[IDS[0]]) >= 38 and int(checked[IDS[1]]) >= 38, "laterais e traseira em %s caminhoes" % str(checked))
	check(int(checked[IDS[2]]) >= 32, "teto em %d caminhoes (bau fechado)" % checked[IDS[2]])


func test_bots_and_random_rivals_never_use_them() -> void:
	for id in IDS:
		for lst in [TruckConfig.BOT_MURAL, TruckConfig.BOT_REAR_PAINT, TruckConfig.BOT_ROOF_PAINT]:
			check(not (id in lst), "%s fora das listas dos bots" % id)
	for seed_ in 64:
		var got: Array[String] = TruckConfig.bot_part_ids(seed_ * 7919 + 13)
		for id in IDS:
			check(not (id in got), "bot %d sem %s" % [seed_, id])


## Peso do APK (ETC2): 4 imagens (2 laterais 1536x512, 1 traseira 768x640, 1 teto 320x960) + emissoes em 1/4.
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
		check(p != "" and FileAccess.file_exists(p), "%s: tem versao ETC2 (celular)" % f)
		if p != "" and FileAccess.file_exists(p):
			total += FileAccess.open(p, FileAccess.READ).get_length()
		n += 1
	check_eq(n, 8, "4 imagens = 4 cores + 4 emissoes")
	check(total > 0 and total < 1800 * 1000, "ETC2 da T-477 < 1,8 MB (tem %.2f MB)" % (total / 1.0e6))
