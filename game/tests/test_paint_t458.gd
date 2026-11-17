extends TestCase
## T-458: as pinturas que o Marco fez para os caminhoes de 3 chefes (docs/Personagens/<chefe>/Pintura_caminhao ou
## pintura_Caminhão, PNG) viram 3 pecas cada (mural com um desenho por lado, traseira, teto), grupo Wallpapers, pela
## ferramenta da T-299 (`tools/import_murais_t299.py`, bloco T-458 de lib/t299_murais.py). Sem espelho e sem recorte nosso.
## Regra do Marco (T-397): pintura de chefe e LENDARIA e sai de graca na 2a vitoria contra ele (Miyuki f05 + f10, Ren f04 +
## f09); Renji (f11, um encontro so) na 1a. Bots e rivais aleatorios nao usam. Peso do APK conferido.

const IN_TREE := true
const DIR := "res://assets/vehicles/dekotora/paint_t458/"
const PRICE: Dictionary = {"mural": [90000, 52], "rear_paint": [45000, 30], "roof_paint": [36000, 24]}  # padrao das de chefe
const SIZE: Dictionary = {"mural": Vector2i(1536, 512), "rear_paint": Vector2i(768, 640), "roof_paint": Vector2i(320, 960)}
## chefe -> dados (ids na ordem mural, traseira, teto; texturas do lado esquerdo/direito/traseira/teto)
const BOSSES: Dictionary = {
	"boss_geisha": {"who": "Miyuki Kanzaki", "prefix": "Kanzaki · ", "stages": ["f05", "f10"],
		"folder": "Miyuki Kanzaki - Queixa/Pintura_caminhao",
		"ids": ["wall_kanzaki_gueixa", "wallrear_kanzaki_princesa", "wallroof_kanzaki_jardim"],
		"tex": ["kanzaki_gueixa_l", "kanzaki_gueixa_r", "kanzaki_princesa_rear", "kanzaki_jardim_top"],
		"src": ["Elegância sob as cerejeiras do Japão.png", "Gueixa sob Cerejeiras Douradas.png",
			"Retrato da Princesa sob as Cerejeiras.png", "Jardim Japonês ao Luar com Cerejeiras.png"]},
	"boss_drift": {"who": "Ren Kurogane", "prefix": "Kurogane · ", "stages": ["f04", "f09"],
		"folder": "Ren Kurogane - Jovem/pintura_Caminhão",
		"ids": ["wall_kurogane_fenix", "wallrear_kurogane_fenix", "wallroof_kurogane_fenix"],
		"tex": ["kurogane_fenix_l", "kurogane_fenix_r", "kurogane_fenix_rear", "kurogane_fenix_top"],
		"src": ["Fênix Neon sob a Lua Cheia.png", "Fênix Neon Sob a Lua Japonesa.png", "Fênix Elétrica Sob a Lua Cheia.png",
			"Fênix Neon Ascendendo sob a Lua Celestial.png"]},
	"boss_suit": {"who": "Renji Kuroda", "prefix": "Kuroda · ", "stages": ["f11"],
		"folder": "Renji Kuroda - Homem com terno/Pintura_caminhao",
		"ids": ["wall_kuroda_dragao", "wallrear_kuroda_dragao", "wallroof_kuroda_escamas"],
		"tex": ["kuroda_dragao_l", "kuroda_dragao_r", "kuroda_dragao_rear", "kuroda_escamas_top"],
		"src": ["Dragão Oriental Entre Montanhas e Nuvens.png", "Dragão Oriental sob a Lua Tempestuosa.png",
			"Dragão Oriental entre Montanhas Tempestuosas.png", "Escamas de Dragão e Nuvens Douradas.png"]},
}


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _stem(art: Dictionary) -> String:
	return String(art["tex"]).get_file().get_basename()


func _en(key: String) -> String:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/en.json"))
	return String((d as Dictionary).get(key, "")) if d is Dictionary else ""


func _ids(rid: String) -> Array[String]:
	var out: Array[String] = []
	out.assign(BOSSES[rid]["ids"])
	return out


func _all_ids() -> Array[String]:
	var out: Array[String] = []
	for rid in BOSSES:
		out.append_array(_ids(rid))
	return out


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
	for rid in BOSSES:
		for id in _ids(rid):
			var e: Dictionary = c.entry(id)
			var d: PartDef = TruckConfig.part_def(id)
			check(not e.is_empty() and d != null, "%s no catalogo e .tres" % id)
			if d == null or e.is_empty():
				continue
			check_eq(PaintFit.group_of(e), "wallpapers", "%s: grupo Wallpapers" % id)
			check_eq(String(e["t299"]["task"]), "T-458", "%s: tarefa" % id)
			check(String(e.get("license", "")).begins_with("arte do Marco"), "%s: origem = arte do Marco" % id)
			check_eq([d.price, d.fame], PRICE[String(d.slot)], "%s: preco/Destaque (padrao das pinturas de chefe)" % id)
			check(d.weight_kg == 0.0 and d.durability == 0.0, "%s: pintura (peso 0)" % id)
			check_eq(d.reward_of, rid, "%s: pintura do chefe %s" % [id, rid])
			check_eq(String(d.rarity), "lendaria", "%s: lendaria" % id)
			check(d.fame_required == 0 and not d.shop_hidden and d.rival_exclusive == "", "%s: aparece na garagem" % id)
			check(BossRewards.is_boss_paint(d), "%s: regra das pinturas de chefe" % id)
			var pre: String = String(BOSSES[rid]["prefix"])
			check(Tr.t(d.display_key).begins_with(pre), "%s: nome pt-BR com o sobrenome (%s)" % [id, Tr.t(d.display_key)])
			check(_en(d.display_key).begins_with(pre), "%s: nome em ingles (%s)" % [id, _en(d.display_key)])
			check(ResourceLoader.exists("res://assets/ui/thumbs/parts/%s.png" % id), "%s: miniatura da garagem" % id)
		var ids: Array[String] = _ids(rid)
		check_eq([String(TruckConfig.part_def(ids[0]).slot), String(TruckConfig.part_def(ids[1]).slot),
				String(TruckConfig.part_def(ids[2]).slot)], ["mural", "rear_paint", "roof_paint"], "%s: mural, traseira, teto" % rid)


func test_the_four_pictures_of_each_boss_are_used_whole() -> void:
	var c := AccessoryCatalog.get_instance()
	for rid in BOSSES:
		var b: Dictionary = BOSSES[rid]
		var base: String = ProjectSettings.globalize_path("res://").path_join("../docs/Personagens/" + String(b["folder"]))
		var used: Array = []
		for id in _ids(rid):
			used.append_array(c.entry(id)["t299"]["src"] as Array)
		for f in b["src"]:
			check(FileAccess.file_exists(base.path_join(String(f))), "original %s continua na pasta" % f)
			check(String(f) in used, "%s usada por uma peca (nenhuma sobra)" % f)
		var ids: Array[String] = _ids(rid)
		var tex: Array = b["tex"]
		var m: Dictionary = c.entry(ids[0])
		for art in m["paint"]["L"]:
			check_eq(_stem(art), String(tex[0]), "%s: lado esquerdo" % rid)
		for art in m["paint"]["R"]:
			check_eq(_stem(art), String(tex[1]), "%s: lado direito" % rid)
		check_eq(_stem(c.entry(ids[1])["paint"]["R"][0]), String(tex[2]), "%s: traseira" % rid)
		check_eq(_stem(c.entry(ids[2])["paint"]["R"][0]), String(tex[3]), "%s: teto" % rid)
		for id in ids:
			for side in c.entry(id)["paint"]:
				for art in c.entry(id)["paint"][side]:
					check(not bool(art.get("flip", false)) and not bool(art.get("rot", false)), "%s %s: sem espelho nem giro" % [id, side])
		for side in ["R", "L"]:
			check_eq(m["paint"][side][0]["crop"], [0.0, 0.0, 1.0, 1.0], "%s mural %s: a imagem inteira" % [rid, side])
		check_eq(c.entry(ids[2])["paint"]["R"][0]["crop"], [0.0, 0.0, 1.0, 1.0], "%s teto: imagem inteira, em pe" % rid)
		var rc: Array = c.entry(ids[1])["paint"]["R"][0]["crop"]    # 1,2:1 nas portas 1,17:1: so a sobra das bordas (2,5%)
		check(float(rc[3]) == 1.0 and float(rc[2]) >= 0.97, "%s traseira: quase inteira nas portas (%s)" % [rid, str(rc)])
		var slots: Array[String] = ["mural", "mural", "rear_paint", "roof_paint"]
		for i in 4:
			for suf in ["", "_emit"]:
				var path: String = DIR + String(tex[i]) + suf + (".jpg" if suf == "" else ".png")
				var t: Texture2D = load(path) as Texture2D
				check(t != null, "%s carrega" % path)
				if t != null and suf == "":
					check_eq(Vector2i(t.get_width(), t.get_height()), SIZE[slots[i]], "%s: tamanho" % tex[i])


func test_unlock_on_the_rematch_and_renji_on_the_first_win() -> void:
	var camp: CampaignDef = CampaignDef.main()
	for rid in BOSSES:
		var st: Array = BOSSES[rid]["stages"]
		for s in st:
			check_eq(String(_stage(String(s)).rival_id), rid, "%s = chefe %s" % [s, rid])
		check_eq(BossRewards.wins_needed(rid), st.size(), "%s: %d vitoria(s)" % [rid, st.size()])
		check_eq(BossRewards.paints_of(rid), _ids(rid), "%s: as 3 pinturas" % rid)
		check_eq(BossRewards.unlocked_by(_stage(String(st[st.size() - 1])), camp).size(), 3, "%s libera as 3" % st[st.size() - 1])
		if st.size() > 1:
			check(BossRewards.unlocked_by(_stage(String(st[0])), camp).is_empty(), "%s (1o encontro) nao libera" % st[0])
	var gs: Node = _gs()
	var was: bool = Settings.dev_unlock
	Settings.dev_unlock = false
	gs.new_profile()
	var shop := GarageShop.new(gs, Callable(), Callable())
	for rid in BOSSES:
		var st: Array = BOSSES[rid]["stages"]
		var want: String = "Vença %s" % BOSSES[rid]["who"] + (" pela 2ª vez" if st.size() > 1 else "")
		for id in _ids(rid):
			var d: PartDef = gs.part(id)
			check(not gs.owns(id) and gs.can_buy(d) != "", "%s: nao se compra" % id)
			check(gs.can_install(id) != "" and not gs.install(id), "%s: travada nao monta" % id)
			check_eq(shop.part_state(d), GarageCards.State.LOCKED, "%s: cartao com cadeado" % id)
			check_eq(String(shop.part_info(d, "").get("status", "")), want, "%s: texto do cartao" % id)
	for rid in BOSSES:
		var st: Array = BOSSES[rid]["stages"]
		if st.size() > 1:
			_race(gs, String(st[0]))
			_race(gs, String(st[0]))
			for id in _ids(rid):
				check(not gs.owns(id), "%s: 1a vitoria (mesmo repetida) nao libera" % id)
		_race(gs, String(st[st.size() - 1]), false)
		for id in _ids(rid):
			check(not gs.owns(id), "%s: perder nao libera" % id)
		var rw: Dictionary = _race(gs, String(st[st.size() - 1]))
		for id in _ids(rid):
			check(gs.owns(id), "%s: a vitoria que libera da de graca" % id)
			check(id in String(rw.get("part", "")).split(","), "%s: a tela do fim mostra a peca" % id)
			check_eq(shop.part_state(gs.part(id)), GarageCards.State.OWNED, "%s: cartao destravado" % id)
			check(gs.can_install(id) == "", "%s: pode montar" % id)
	Settings.dev_unlock = was
	gs.new_profile()


func test_old_profile_that_already_won_gets_them_once() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	var d: Dictionary = CampaignProgress.data(gs.profile)
	for s in ["f04", "f09", "f05", "f10", "f11"]:
		(d["stages"] as Dictionary)[s] = {"won": true, "tries": 1}
		(d["rewarded"] as Dictionary)[s] = true
	gs.migrate_profile()
	for id in _all_ids():
		check(gs.owns(id), "%s: ganha ao abrir o jogo" % id)
	check(BossRewards.due(gs.profile, CampaignDef.main()).is_empty(), "idempotente")
	gs.sell("wallrear_kuroda_dragao")
	gs.migrate_profile()
	check(not gs.owns("wallrear_kuroda_dragao"), "vendida nao volta (dada uma vez so)")
	gs.new_profile()


func test_test_mode_and_rival_editor_unlock() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	var shop := GarageShop.new(gs, Callable(), Callable())
	var was: bool = Settings.dev_unlock
	Settings.dev_unlock = true
	for id in _all_ids():
		check(not shop.boss_locked(gs.part(id)), "%s: modo de teste mostra destravada" % id)
		check(gs.can_buy(gs.part(id)) == "", "%s: modo de teste deixa pegar" % id)
	Settings.dev_unlock = was
	var keep: Dictionary = gs.profile
	gs.profile = RivalSandbox.sandbox_profile(gs, null, 1)    # editor de rivais: tudo "possuido"
	for id in _all_ids():
		check(gs.can_install(id) == "", "%s: no editor de rivais o Marco monta" % id)
	gs.profile = keep
	gs.new_profile()


func test_fit_box_canter_and_dump() -> void:
	var c := AccessoryCatalog.get_instance()
	for bc in [["base", "chata"], ["canter", "canter"], ["dump", "chata"], ["alubox", "chata"]]:
		var data: Dictionary = DeckStack.truck_data(bc[0], bc[1])
		var model: Node3D = PartFit.load_model(TruckNode.model_path(bc[0], bc[1]), bc[0], bc[1])
		if model == null:
			continue
		for rid in BOSSES:
			var ids: Array[String] = _ids(rid)
			for id in (ids.slice(0, 2) if bc[0] == "dump" else ids):
				var p: Array[String] = PartFit.check_part(model, data, c, id)
				check(p.is_empty(), "%s em %s/%s: %s" % [id, bc[0], bc[1], "; ".join(p)])
		model.free()


func test_bots_and_random_rivals_never_use_them() -> void:
	var ids: Array[String] = _all_ids()
	for id in ids:
		for lst in [TruckConfig.BOT_MURAL, TruckConfig.BOT_REAR_PAINT, TruckConfig.BOT_ROOF_PAINT]:
			check(not (id in lst), "%s fora das listas dos bots" % id)
	for seed_ in 64:
		var got: Array[String] = TruckConfig.bot_part_ids(seed_ * 7919 + 13)
		for id in ids:
			check(not (id in got), "bot %d sem %s" % [seed_, id])


## Peso do APK (ETC2): 12 imagens (6 laterais 1536x512, 3 traseiras 768x640, 3 tetos 320x960) + emissoes em 1/4.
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
	check_eq(n, 24, "12 imagens = 12 cores + 12 emissoes")
	check(total > 0 and total < 5400 * 1000, "ETC2 da T-458 < 5,4 MB (tem %.2f MB)" % (total / 1.0e6))
