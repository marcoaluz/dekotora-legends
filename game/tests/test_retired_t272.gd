extends TestCase
## T-272 etapa 3: pecas retiradas (reembolso do preco cheio, migracao segura), compatibilidade real (compra/instalacao
## recusadas no GameState = no servidor), grade x frisos frontais exclusivos e bots/rivais com mais pecas (P7).

const IN_TREE := true                            # a ficha da garagem e montada de verdade
const FIXTURE := "res://tests/fixtures/profile_v1_t273.json"
const GRILLE := "grille_bars_led"
const TRIM := "front_trim_set"


func _gs() -> Node:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.new_profile()
	gs.profile["money"] = 5000000
	gs.profile["fame"] = 900
	return gs


func _new_state(path: String) -> Node:
	var gs: Node = load("res://scripts/autoload/game_state.gd").new()
	gs.save_path = path
	return gs


func _ids(defs: Array) -> Array[String]:
	var out: Array[String] = []
	for d in defs:
		out.append(String((d as PartDef).id))
	return out


# ---------------------------------------------------------------- remocoes

func test_retired_parts_leave_shop_garage_bots_and_rivals() -> void:
	var gs: Node = _gs()
	check_eq(RetiredParts.T272.size(), 15, "15 pecas retiradas na etapa 3")
	var shop: Array[String] = _ids(gs.all_parts())
	for id in RetiredParts.T272:
		check(RetiredParts.has(id), "%s na lista de fora de linha" % id)
		check(gs.part(id) != null, "%s: .tres continua (preco do reembolso, saves antigos)" % id)
		check(not id in shop, "%s fora da loja" % id)
		check(gs.can_buy(gs.part(id)) != "", "%s nao se compra" % id)
		gs.add_owned(gs.part(id))
		check(not gs.install(id), "%s nao se instala" % id)
	for s in ["front_ornament", "side_trim", "side_box", "side_ornament", "body_ornament", "rear_lamps", "mudflaps", "rear_ornament"]:
		check(s in RetiredParts.SLOTS and not (s in gs.slots()), "encaixe %s fora da garagem" % s)
	for s in gs.slots():
		check(not gs.parts_for_slot(s).is_empty(), "encaixe %s com peca na loja" % s)
	for sub in ["front", "roof", "side", "rear", "wheels", "interior"]:
		check(not GarageCategories.slots_of(gs, sub).is_empty(), "subcategoria %s nao ficou vazia" % sub)
	check(gs.part("mural_geisha_pinkbox") != null and not RetiredParts.has("mural_geisha_pinkbox"), "a gueixa de fabrica fica")
	for s in range(0, 400):
		for id in TruckConfig.bot_part_ids(s):
			check(not RetiredParts.has(id), "bot %d sem peca retirada (%s)" % [s, id])
	for r in ["boss_kanto_02", "rival_coast", "rival_mountain", "rival_urban"]:
		var rv: RivalDef = RivalCatalog.find(String(r))
		for id in rv.part_ids:
			check(not RetiredParts.has(String(id)), "rival %s sem peca retirada (%s)" % [r, id])
	gs.new_profile()


func test_refund_full_price_and_clean_builds_once() -> void:
	var gs: Node = _gs()
	gs.profile["money"] = 1000
	var refund: int = 0
	for id in ["fb_gold_wing", "mural_lightning", "jac_toolbox", "rear_ornament_metal"]:
		var d: PartDef = gs.part(id)
		gs.add_owned(d)
		gs.profile["installed"][String(d.slot)] = id
		refund += d.price
	gs.add_owned(gs.part("visor_single_line"))        # T-389: era visor_basic (classica que saiu com substituta)
	gs.profile["installed"]["visor"] = "visor_single_line"
	gs.profile["part_style"] = {"fb_gold_wing": {"color": "x"}, "visor_single_line": {"color": "y"}}
	gs.profile["builds"] = {"cab": {"jac": {"installed": {"front_bumper": "fb_chrome_steps", "visor": "visor_single_line"}}},
		"body": {"leve": {"installed": {"mural": "mural_waves", "side_box": "kw_fuel_tank"}}}}
	gs.profile["presets"] = {"cab": [{"name": "Velho", "from": "chata", "installed": {"front_bumper": "fb_gold_wing"}}], "body": []}
	check(gs.migrate_profile(), "migracao mexeu no perfil")
	check_eq(int(gs.profile["money"]), 1000 + refund, "reembolso do preco CHEIO (%d)" % refund)
	for id in ["fb_gold_wing", "mural_lightning", "jac_toolbox", "rear_ornament_metal"]:
		check(not gs.owns(id), "%s saiu do perfil" % id)
	var inst: Dictionary = gs.profile["installed"]
	check(not inst.has("front_bumper") and not inst.has("mural") and not inst.has("side_box") and not inst.has("rear_ornament"),
		"encaixes das retiradas vazios")
	check_eq(String(inst.get("visor", "")), "visor_single_line", "as outras pecas ficam")
	check(gs.owns("visor_single_line") and (gs.profile["part_style"] as Dictionary).has("visor_single_line"), "peca que fica mantem a cor")
	check(not (gs.profile["part_style"] as Dictionary).has("fb_gold_wing"), "cor da retirada apagada")
	var jac: Dictionary = gs.profile["builds"]["cab"]["jac"]["installed"]
	check(not jac.has("front_bumper") and String(jac.get("visor", "")) == "visor_single_line", "montagem guardada da JAC limpa")
	check((gs.profile["builds"]["body"]["leve"]["installed"] as Dictionary).is_empty(), "montagem guardada do leve limpa")
	var pl: Dictionary = gs.preset_plan("cab", "Velho")
	check(bool(pl["ok"]) and String((pl["missing"] as Array)[0]["why"]) == "gone", "modelo salvo lista a peca como 'saiu do jogo'")
	check(not gs.migrate_profile(), "rodar de novo nao muda nada")
	check_eq(int(gs.profile["money"]), 1000 + refund, "nao paga de novo")
	check_eq(gs.take_retired_notice(), refund, "garagem avisa o valor uma vez")
	check_eq(gs.take_retired_notice(), 0, "aviso so uma vez")
	check(Tr.t("garage.retired_refund", ["X"]).contains("X"), "texto do aviso com o valor")
	gs.new_profile()


func test_refund_goes_to_real_money_in_test_mode() -> void:
	var gs: Node = _gs()
	gs.profile["money"] = GameState.DEV_CASH            # modo de teste ligado (T-268): o dinheiro real fica guardado
	gs.profile["money_real"] = 113244
	gs.add_owned(gs.part("side_trim_set"))
	check(gs.migrate_profile(), "migrou")
	check_eq(int(gs.profile["money_real"]), 113244 + gs.part("side_trim_set").price, "reembolso no dinheiro de verdade")
	check_eq(int(gs.profile["money"]), GameState.DEV_CASH, "o dinheiro do modo de teste nao muda")
	gs.new_profile()


func test_old_profile_fixture_migrates_with_refund() -> void:
	var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE)) as Dictionary
	var path: String = "user://test_t272e3_fixture.json"
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(old, "\t"))
	f.close()
	var gs: Node = _new_state(path)
	gs.load_profile()
	var p: Dictionary = gs.profile
	# T-283: a fixture esta na graneleira: a migracao tambem da as 3 tampas de fabrica (test_open_t283); fora daqui
	for gid in ["gate_paint_r", "gate_paint_l", "gate_paint_rear"]:
		(p["owned"] as Dictionary).erase(gid)
	for gsl in ["gate_r", "gate_l", "gate_rear"]:
		(p["installed"] as Dictionary).erase(gsl)
	check_eq(String(p.get("player_code", "")), "FIXT2730", "perfil antigo carregou (nao virou perfil novo)")
	check_eq(int(p["rev"]), int(old["rev"]), "rev igual")
	# T-389: a grade com moldura (classica) saiu com substituta: devolvida e trocada pela de barras com LED (guardada
	# como a classica: nenhuma das duas cabe na HAYATE, o caminhao fica igual)
	var refund: int = gs.part("jac_toolbox").price + gs.part("side_trim_set").price + gs.part("grille_frame_chrome").price
	check_eq(int(p["money"]), int(old["money"]) + refund, "caixa de ferramentas + frisos laterais + grade devolvidos (%d)" % refund)
	check_eq((p["owned"] as Dictionary).size(), (old["owned"] as Dictionary).size() - 2, "so as 2 retiradas sairam (a grade virou a substituta)")
	var want: Dictionary = (old["installed"] as Dictionary).duplicate()
	want["grille"] = "grille_bars_led"
	check_eq(JSON.stringify(p["installed"]), JSON.stringify(want), "montagem igual (so a grade classica trocada)")
	for k in ["fame", "routes_done", "owned_bodies", "owned_mech", "decals", "body", "cab", "engine", "turbo"]:
		check_eq(JSON.stringify(p[k]), JSON.stringify(old[k]), "campo %s intacto" % k)
	for pid in (old["part_style"] as Dictionary):          # T-340: so ganha o modo das luzes (padrao antigo "breathing")
		var got: Dictionary = ((p["part_style"] as Dictionary).get(pid, {}) as Dictionary).duplicate()
		got.erase("pattern")
		check_eq(JSON.stringify(got), JSON.stringify(old["part_style"][pid]), "estilo de %s intacto (fora o modo)" % pid)
	gs.free()
	var gs2: Node = _new_state(path)
	gs2.load_profile()
	check(not gs2.migrate_profile(), "carregar de novo nao muda nada")
	check_eq(int(gs2.profile["money"]), int(old["money"]) + refund, "nao paga duas vezes")
	gs2.free()


# ---------------------------------------------------------------- compatibilidade real

func test_unfit_part_cannot_be_bought_or_installed() -> void:
	var gs: Node = _gs()
	check(gs.select_body("graneleira"), "graneleira")
	var rocket: PartDef = gs.part("rocket_round")
	var why: String = gs.can_buy(rocket)
	check(why == Tr.t("reason.unfit_box"), "motivo em pt-BR: %s" % why)
	check(not gs.buy(rocket) and not gs.owns("rocket_round"), "nao compra o foguete na graneleira")
	check(not gs.apply_action("buy_part", "rocket_round"), "servidor (apply_action) tambem recusa a compra")
	check_eq(gs.refusal_reason("buy_part", "rocket_round"), why, "servidor sabe o motivo")
	gs.add_owned(rocket)                              # comprou no baú (ou chegou de um perfil antigo)
	check(gs.can_install("rocket_round") != "", "instalar na graneleira: motivo (%s)" % gs.can_install("rocket_round"))
	check(not gs.apply_action("install", "rocket_round"), "servidor recusa instalar")
	check(not (gs.profile["installed"] as Dictionary).has("rocket"), "nao entrou")
	check(gs.select_body("base"), "baú medio")
	check(gs.install("rocket_round"), "no baú cabe")
	var m_box: float = gs.total_mass()
	check(gs.select_body("graneleira") and gs.select_body("base"), "vai e volta")
	check_eq(String(gs.installed_id("rocket")), "rocket_round", "o baú guardou o foguete")
	# peca comprada que nao cabe: guardada na montagem, sem aparecer nem contar
	gs.profile["body"] = "graneleira"                 # (escrita direta: a peca vai junto, como no perfil antigo)
	check(not "rocket_round" in _ids(gs.installed_part_defs()), "guardada: nao aparece")
	check(not JSON.stringify(gs.truck_descriptor()["parts"]).contains("rocket_round"), "nem vai para a rede")
	check(gs.owns("rocket_round"), "continua sua (P19, sem reembolso)")
	gs.profile["body"] = "base"
	check_near(gs.total_mass(), m_box, 0.01, "de volta ao baú conta de novo")
	# buzina na americana, gueixa fora do baú rosa
	check(gs.select_cab("americana"), "americana")
	check_eq(gs.can_buy(gs.part("horn_ship")), Tr.t("reason.unfit_horn"), "buzina: a americana nao tem lugar")
	check(gs.can_buy(gs.part("mural_geisha_pinkbox")) != "", "gueixa so com o baú rosa")
	gs.new_profile()


func test_fit_lists_per_part() -> void:
	var d := PartDef.new()
	d.id = &"teste_lista"
	d.slot = &"grille"
	d.fit_cabs = PackedStringArray(["americana"])
	check(PartRules.fits(d, "base", "americana"), "lista de cabines: cabe na americana")
	check(not PartRules.fits(d, "base", "chata"), "lista de cabines: nao cabe na chata")
	check_eq(PartRules.reason_key(d, "base", "chata"), "reason.unfit_cab", "motivo: feita para outra cabine (T-272 e4a)")
	d.fit_cabs = PackedStringArray(["canter"])
	check(PartRules.fits(d, "canter", "chata"), "Canter usa a cabine fixa dele na regra")
	d.fit_cabs = PackedStringArray()
	d.fit_bodies = PackedStringArray(["tanker"])
	check(PartRules.fits(d, "tanker", "jac") and not PartRules.fits(d, "base", "jac"), "lista de modelos")
	for t in ["reason.unfit", "reason.unfit_box", "reason.unfit_horn", "reason.factory_only", "reason.not_owned",
			"garage.unfit_kept", "garage.exclusive_swap", "garage.exclusive_grille", "garage.exclusive_front_trim", "garage.presets.why.conflict"]:
		check(Tr.t(t) != t, "texto pt-BR %s" % t)


# ---------------------------------------------------------------- grade x frisos (P9)

func test_grille_and_front_trim_are_exclusive() -> void:
	var gs: Node = _gs()
	check(gs.buy(gs.part(GRILLE)) and gs.buy(gs.part(TRIM)), "comprou grade e frisos")
	check(gs.install(TRIM), "frisos")
	check(gs.install(GRILLE), "grade")
	check_eq(gs.installed_id("grille"), GRILLE, "grade instalada")
	check_eq(gs.installed_id("front_trim"), "", "a grade tirou os frisos")
	check(gs.owns(TRIM), "os frisos continuam comprados")
	check(gs.apply_action("install", TRIM), "acao do servidor")
	check(gs.installed_id("grille") == "" and gs.installed_id("front_trim") == TRIM, "os frisos tiraram a grade (servidor igual)")
	var pv: Dictionary = gs.preview({"install": GRILLE})
	check(pv.has("mass"), "previa da grade")
	var ui := GaragePreview.new()
	ui.set_part(GRILLE)
	var shown: Array[String] = _ids(ui.loadout(gs))
	check(GRILLE in shown and not TRIM in shown, "previa na garagem: a grade aparece sem os frisos")
	gs.profile["installed"]["grille"] = GRILLE         # perfil antigo com os dois
	check(not TRIM in _ids(gs.installed_part_defs()), "com os dois instalados, os frisos nao contam")
	check(gs.migrate_profile(), "migracao separa os dois")
	check(gs.installed_id("grille") == GRILLE and gs.installed_id("front_trim") == "", "fica a grade")
	gs.profile["presets"] = {"cab": [{"name": "Dois", "from": "chata", "installed": {"grille": GRILLE, "front_trim": TRIM}}], "body": []}
	var pl: Dictionary = gs.load_preset("cab", "Dois")
	check(gs.installed_id("grille") == GRILLE and gs.installed_id("front_trim") == "", "modelo salvo com os dois: entra a grade")
	check(String((pl["missing"] as Array)[0]["why"]) == "conflict", "os frisos aparecem em 'O que falta'")
	gs.new_profile()


func test_garage_sheet_warns_what_the_swap_removes() -> void:
	var gs: Node = _gs()
	check(gs.buy(gs.part(GRILLE)) and gs.install(GRILLE), "grade instalada")
	var scene: Node = (load("res://scenes/garage/garage.tscn") as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(scene)
	scene.set_tab("parts")
	scene._pick_slot("front_trim", true)
	scene._select(TRIM)
	var l: Label = scene._right.find_child("ExclusiveSwap", true, false) as Label
	check(l != null and l.text.contains(Tr.t("part." + GRILLE)), "ficha dos frisos avisa que a grade sai (%s)" % (l.text if l != null else "-"))
	check(scene._right.find_child("Primary", true, false) != null, "ficha com os botoes")
	scene.free()
	gs.new_profile()


# ---------------------------------------------------------------- bots e rivais (P7)

func test_bots_get_more_lit_parts_that_fit() -> void:
	var visors: int = 0
	var decks: int = 0
	var lights: int = 0
	for s in range(0, 300):
		var ids: Array[String] = TruckConfig.bot_part_ids(s)
		check(TruckConfig.bot_part_ids(s) == ids, "sorteio repete pela semente")
		for id in ids:
			check(TruckConfig.part_def(id) != null, "peca do bot existe: %s" % id)
		visors += 1 if ids.any(func(x: String) -> bool: return x in TruckConfig.BOT_VISOR) else 0
		decks += 1 if ids.any(func(x: String) -> bool: return x in TruckConfig.BOT_DECK) else 0
		lights += 1 if "boxlight_dash_r" in ids else 0
	check_eq(visors, 300, "viseira em todo bot")
	check(decks > 150 and decks < 250, "deque em ~2 de 3 (%d de 300)" % decks)
	check(lights > 100 and lights < 200, "contorno do baú em ~1 de 2 (%d de 300)" % lights)
	for body in ["dump", "tanker", "graneleira", "tarp"]:
		for s in range(0, 60):
			for id in TruckConfig.bot_part_ids(s, body, BodyDef.default_cab(body, "chata")):
				# T-283: na cacamba cabem murais, pinturas da traseira e contornos (D2/D4); nas outras abertas so o contorno
				var ok_open: bool = (body == "dump" and (id.begins_with("mural_") or id.begins_with("rearpaint_"))) 						or (body != "tanker" and id.begins_with("boxlight_") and not id.ends_with("_top"))
				check(ok_open or not (id.begins_with("boxlight_") or id.begins_with("rocket_") or id.begins_with("mural_") or id.begins_with("rearpaint_")
						or id.begins_with("roofpaint_")), "%s: bot sem peca de baú fechado (%s)" % [body, id])
	var some: Array[String] = TruckConfig.bot_part_ids(34, "base", "chata")
	check(some.size() >= 4, "baú medio: bot bem enfeitado (%s)" % ", ".join(some))
	check(Protocol.VERSION >= 25, "protocolo 25 ou mais (descritor dos bots mudou)")


func test_rivals_wear_more_parts_that_fit() -> void:
	var cabs: Dictionary = {"rival_coast": "flat_wide", "rival_mountain": "flat_wide", "rival_urban": "flat_quad"}
	for r in ["rival_coast", "rival_mountain", "rival_urban", "boss_kanto_02"]:
		var rv: RivalDef = RivalCatalog.find(String(r))
		var visor: bool = false
		for id in rv.part_ids:
			check(TruckConfig.part_def(String(id)) != null, "%s: peca %s existe" % [r, id])
			visor = visor or String(TruckConfig.part_def(String(id)).slot) == "visor"
		check(visor, "%s com viseira" % r)
		if rv.body != "":
			var cab: String = BodyDef.default_cab(rv.body, String(cabs.get(r, "chata")))
			var fit: Array[String] = PartRules.fitting_ids(Array(rv.part_ids), rv.body, cab)
			check(fit.size() >= 5, "%s: %d pecas que cabem no %s" % [r, fit.size(), rv.body])
