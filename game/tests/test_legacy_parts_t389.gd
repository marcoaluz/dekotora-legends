extends TestCase
## T-389 (decisao 1 do Marco, opcao a): as pecas classicas com substituta da oficina saem da loja; o perfil antigo
## troca cada uma pela substituta (montagem em uso, guardadas e modelos salvos), ganha a substituta onde ela estava
## montada e recebe o preco cheio da classica UMA vez (registro no perfil), com backup antes. As classicas sem
## substituta (degraus, rodas) ficam; o para-choque de fabrica (fb_basic) continua com o mesmo id e passa a usar o
## modelo da oficina.

const FIXTURE := "res://tests/fixtures/profile_t389_beto.json"
const BACKUPS := "user://test_backups_t389/"
## As 23 classicas da auditoria (docs/AUDITORIA_PECAS.md secao 5.B1).
const CLASSICS_23: Array[String] = ["fb_basic", "kw_bumper", "kw_grille", "grille_frame_chrome", "kw_steps", "kw_steps_led",
	"step_lit_dx", "step_metal", "step_metal_led", "skirt_chrome", "skirt_light_bar", "side_bumper_dx", "underglow_neon_dx",
	"kw_exhaust_stacks", "kw_visor", "visor_basic", "visor_gold_lights", "hub_chrome", "hub_chrome_pink", "hub_gold",
	"hub_steel_cyan", "fumi_sport_rims", "jac_steel_rims"]
const STAY: Array[String] = ["fb_basic", "kw_steps", "kw_steps_led", "step_lit_dx", "step_metal", "step_metal_led",
	"hub_chrome", "hub_chrome_pink", "hub_gold", "hub_steel_cyan", "fumi_sport_rims", "jac_steel_rims"]


func _gs() -> Node:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.backups_root = BACKUPS
	gs.new_profile()
	gs.profile["money"] = 1000
	gs.profile["fame"] = 900
	return gs


func _new_state(path: String) -> Node:
	var gs: Node = load("res://scripts/autoload/game_state.gd").new()
	gs.save_path = path
	gs.backups_root = BACKUPS
	return gs


func _price(ids: Array) -> int:
	var t: int = 0
	for id in ids:
		t += TruckConfig.part_def(String(id)).price
	return t


func _shop_ids(gs: Node) -> Array[String]:
	var out: Array[String] = []
	for d in gs.all_parts():
		out.append(String(d.id))
	return out


## Todo id de toda montagem do perfil (em uso, guardadas, modelos salvos).
func _all_mounted(p: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for ctx in LegacyParts._contexts(p):
		for slot in (ctx["inst"] as Dictionary):
			out.append(String((ctx["inst"] as Dictionary)[slot]))
	return out


# ---------------------------------------------------------------- catalogo

func test_classics_mapped_retired_or_kept() -> void:
	var gs: Node = _gs()
	var shop: Array[String] = _shop_ids(gs)
	check_eq(RetiredParts.T389.size() + STAY.size(), CLASSICS_23.size(), "as 23 classicas: 11 saem + 12 ficam")
	for id in CLASSICS_23:
		check(RetiredParts.T389.has(id) != (id in STAY), "%s: ou sai ou fica" % id)
	for id in RetiredParts.T389:
		var d: PartDef = gs.part(id)
		check(d != null, "%s: .tres continua (reembolso, saves antigos)" % id)
		check(RetiredParts.has(id) and not id in shop, "%s fora da loja" % id)
		check(gs.can_buy(d) != "", "%s nao se compra" % id)
		gs.add_owned(d)
		check(not gs.install(id), "%s nao se instala" % id)
		check(ResourceLoader.exists(String(AccessoryCatalog.get_instance().entry(d.accessory_id).get("model", ""))),
			"%s: modelo .glb continua no projeto" % id)
		var subs: Array = RetiredParts.T389[id]
		check(not subs.is_empty(), "%s tem substituta" % id)
		for s in subs:
			var sd: PartDef = gs.part(String(s))
			check(sd != null and String(sd.slot) == String(d.slot), "%s -> %s: existe e e do mesmo encaixe" % [id, s])
			check(sd != null and String(s) in shop and sd.reward_of == "" and sd.factory_of == "" and not sd.shop_hidden,
				"%s -> %s: substituta esta a venda" % [id, s])
			check(AccessoryCatalog.get_instance().entry(sd.accessory_id).has("socket"), "%s: da oficina (encaixe medido)" % s)
	for id in STAY:
		check(id in shop, "%s continua na loja" % id)
	for s in gs.slots():
		check(not gs.parts_for_slot(s).is_empty(), "encaixe %s com peca na loja" % s)
	check("steps" in gs.slots(), "degraus continuam na garagem")
	gs.new_profile()


func test_factory_bumper_keeps_id_and_numbers_with_workshop_model() -> void:
	var gs: Node = _gs()
	var d: PartDef = gs.part("fb_basic")
	check_eq(d.accessory_id, "fb_smooth_chrome", "para-choque de fabrica no modelo da oficina")
	check(AccessoryCatalog.get_instance().entry(d.accessory_id).has("socket"), "encaixe medido por caminhao")
	check(d.price == 8000 and is_equal_approx(d.weight_kg, 120.0) and is_equal_approx(d.durability, 80.0) and d.fame == 5,
		"mesmo preco, peso, durabilidade e destaque")
	check_eq(gs.installed_id("front_bumper"), "fb_basic", "caminhao novo vem com ele")
	check(gs.owns("rb_basic") and gs.installed_id("rear_bumper") == "rb_basic", "para-choque traseiro de fabrica igual")
	check_eq(TruckConfig.basic_descriptor()["parts"][0]["id"], "fb_basic", "bots e caminhao basico iguais")
	gs.new_profile()


func test_no_retired_classic_in_bots_rivals_or_editor() -> void:
	var gs: Node = _gs()
	for s in range(0, 400):
		for id in TruckConfig.bot_part_ids(s):
			check(not RetiredParts.has_substitute(id), "bot %d sem classica retirada (%s)" % [s, id])
	for r in RivalCatalog.ids():
		var rv: RivalDef = RivalCatalog.find(r)
		for id in RivalCatalog.all_part_ids(rv):
			check(not RetiredParts.has_substitute(String(id)), "rival %s sem classica retirada (%s)" % [r, id])
	var lv := RivalLevelDef.new()                       # editor de rivais: nivel vazio = so pecas da loja
	var sp: Dictionary = RivalSandbox.sandbox_profile(gs, lv, 1)
	for id in (sp.get("owned", {}) as Dictionary):
		check(not RetiredParts.has_substitute(String(id)), "editor de rivais nao oferece %s" % id)
	gs.new_profile()


# ---------------------------------------------------------------- migracao

func _old_profile(gs: Node) -> void:
	for id in ["kw_bumper", "visor_gold_lights", "skirt_chrome", "side_bumper_dx", "underglow_neon_dx", "kw_exhaust_stacks",
			"grille_frame_chrome"]:
		gs.add_owned(gs.part(id))
	var inst: Dictionary = gs.profile["installed"]
	inst["front_bumper"] = "kw_bumper"
	inst["visor"] = "visor_gold_lights"
	inst["side_skirts"] = "skirt_chrome"
	inst["underglow"] = "underglow_neon_dx"
	inst["exhaust_stacks"] = "kw_exhaust_stacks"
	gs.profile["part_style"] = {"visor_gold_lights": {"pattern": "breathing"}}
	gs.profile["builds"] = {"cab": {"americana": {"installed": {"grille": "kw_grille", "visor": "kw_visor"}}},
		"body": {"leve": {"installed": {"side_skirts": "side_bumper_dx"}}}}
	gs.profile["presets"] = {"cab": [{"name": "Velho", "from": "chata", "installed": {"visor": "visor_basic", "front_bumper": "kw_bumper"}}],
		"body": [{"name": "Saia", "from": "base", "installed": {"side_skirts": "skirt_light_bar"}}]}


func test_migration_swaps_grants_and_refunds_once() -> void:
	var gs: Node = _gs()
	_old_profile(gs)
	var refund: int = _price(["kw_bumper", "visor_gold_lights", "skirt_chrome", "side_bumper_dx", "underglow_neon_dx",
		"kw_exhaust_stacks", "grille_frame_chrome"])
	check_eq(refund, 216000, "caso completo: 7 classicas compradas = 216.000")
	check(LegacyParts.needs(gs.profile), "perfil antigo precisa migrar")
	check(gs.migrate_profile(), "migrou")
	check_eq(int(gs.profile["money"]), 1000 + refund, "reembolso do preco cheio")
	var inst: Dictionary = gs.profile["installed"]
	check_eq(String(inst["front_bumper"]), "fb_smooth_chrome", "para-choque americano -> cromado liso")
	check_eq(String(inst["visor"]), "visor_lamp_row", "quebra-sol com luzes -> viseira com 8 lanternas")
	check_eq(String(inst["side_skirts"]), "skirt_chrome_rails", "saia cromada -> trilhos cromados")
	check_eq(String(inst["underglow"]), "underglow_tube", "neon de chao -> neon continuo")
	check_eq(String(inst["exhaust_stacks"]), "stack_neon_twin", "escapamentos altos -> chamine dupla")
	var am: Dictionary = gs.profile["builds"]["cab"]["americana"]["installed"]
	check_eq(String(am["grille"]), "grille_rad_chrome", "cabine guardada (americana): grade americana -> radiador cromado")
	check_eq(String(am["visor"]), "visor_chrome_v", "cabine guardada: para-sol cromado -> viseira cromada em V")
	check_eq(String(gs.profile["builds"]["body"]["leve"]["installed"]["side_skirts"]), "skirt_chrome_rails", "carga guardada (leve)")
	for id in ["fb_smooth_chrome", "visor_lamp_row", "skirt_chrome_rails", "underglow_tube", "stack_neon_twin", "grille_rad_chrome",
			"visor_chrome_v"]:
		check(gs.owns(id), "substituta %s de graca (estava montada)" % id)
	check(not gs.owns("grille_bars_led"), "classica so comprada (sem montagem) nao vira substituta: so reembolso")
	check(not gs.owns("visor_single_line") and not gs.owns("skirt_neon_twin"), "modelo salvo de peca que nao tinha: sem presente")
	for id in RetiredParts.T389:
		check(not gs.owns(id), "%s saiu do perfil" % id)
	for id in _all_mounted(gs.profile):
		check(gs.part(id) != null and not RetiredParts.has(id), "nenhuma montagem aponta para peca sumida/retirada (%s)" % id)
	check_eq(String(gs.part_style("visor_lamp_row").get("pattern", "")), "breathing", "modo das luzes passou para a substituta")
	check(not (gs.profile["part_style"] as Dictionary).has("visor_gold_lights"), "estilo da classica apagado")
	var desc: Dictionary = gs.truck_descriptor()
	var shown: String = JSON.stringify(desc["parts"])
	check(shown.contains("fb_smooth_chrome") and shown.contains("visor_lamp_row") and not shown.contains("kw_bumper"),
		"caminhao (rede/simulacao) com as substitutas")
	var pl: Dictionary = gs.preset_plan("cab", "Velho")
	check(bool(pl["ok"]) and String((pl["install"] as Dictionary).get("front_bumper", "")) == "fb_smooth_chrome",
		"modelo salvo carrega a substituta que o jogador ganhou")
	check(String((pl["missing"] as Array)[0]["id"]) == "visor_single_line" and String((pl["missing"] as Array)[0]["why"]) == "not_owned",
		"modelo salvo: a substituta que ele nao tem aparece como 'falta comprar' (nao 'saiu do jogo')")
	var led: Dictionary = gs.profile[LegacyParts.KEY]
	check_eq(int(led["total"]), refund, "registro: total devolvido")
	check_eq((led["refunded"] as Dictionary).size(), 7, "registro: as 7 devolvidas")
	check(int((led["refunded"] as Dictionary)["kw_bumper"]) == 38000, "registro: preco de cada uma")
	# idempotente
	check(not gs.migrate_profile(), "rodar de novo nao muda nada")
	check_eq(int(gs.profile["money"]), 1000 + refund, "nao paga de novo")
	# uma copia antiga devolve a classica ao perfil (rede): sai de novo, sem pagar
	gs.add_owned(gs.part("kw_bumper"))
	check(gs.migrate_profile(), "classica voltou: sai de novo")
	check(not gs.owns("kw_bumper") and int(gs.profile["money"]) == 1000 + refund, "registro impede o 2o reembolso")
	var n: Dictionary = gs.take_legacy_notice()
	check(int(n["refund"]) == refund and int(n["swapped"]) == 11, "aviso: total e trocas (%s)" % str(n))
	check(gs.take_legacy_notice().is_empty(), "aviso so uma vez")
	var txt: String = load("res://scripts/ui/garage_screen.gd").legacy_text(n)
	check(txt.contains("11") and txt.contains(Tr.yen(refund)), "texto do aviso com trocas e valor: %s" % txt)
	gs.new_profile()


func test_refund_goes_to_real_money_in_test_mode() -> void:
	var gs: Node = _gs()
	gs.profile["money"] = GameState.DEV_CASH
	gs.profile["money_real"] = 80000
	gs.add_owned(gs.part("visor_basic"))
	gs.profile["installed"]["visor"] = "visor_basic"
	check(gs.migrate_profile(), "migrou")
	check_eq(int(gs.profile["money_real"]), 85000, "modo de teste: 5.000 no dinheiro de verdade")
	check_eq(int(gs.profile["money"]), GameState.DEV_CASH, "o dinheiro do modo de teste nao muda")
	check_eq(gs.installed_id("visor"), "visor_single_line", "quebra-sol simples -> viseira de 1 linha")
	gs.new_profile()


func test_substitute_follows_the_truck_and_missing_ids_do_not_crash() -> void:
	check_eq(LegacyParts.substitute("grille_frame_chrome", "base", "jac"), "grille_bars_led", "cabine japonesa: barras com LED")
	check_eq(LegacyParts.substitute("grille_frame_chrome", "base", "flat_wide"), "grille_bars_led",
		"HAYATE: a classica nao aparecia (guardada) -> a substituta tambem fica guardada (o caminhao nao ganha grade do nada)")
	check_eq(LegacyParts.substitute("kw_grille", "base", "americana"), "grille_rad_chrome", "americana: radiador cromado")
	check_eq(LegacyParts.substitute("kw_grille", "base", "jac"), "grille_rad_chrome", "grade americana guardada na JAC: continua guardada")
	check_eq(LegacyParts.substitute("kw_grille"), "grille_rad_chrome", "sem caminhao: a 1a da lista")
	check_eq(LegacyParts.substitute("nao_existe"), "", "id desconhecido: nenhuma")
	check_eq(LegacyParts.substitute("fb_basic"), "", "fb_basic nao e trocado")
	var gs: Node = _gs()
	gs.profile["installed"]["visor"] = "kw_visor"           # montada sem estar em "owned" (perfil estragado)
	gs.profile["installed"]["andon"] = "peca_que_nao_existe"
	gs.profile["owned"]["peca_que_nao_existe"] = {"dur": 1.0, "broken": false, "scratch": 0.0}
	check(gs.migrate_profile(), "migrou")
	check(gs.installed_id("visor") == "visor_chrome_v" and gs.owns("visor_chrome_v"), "montada sem posse: ganha a substituta")
	check_eq(int(gs.profile["money"]), 1000, "nao tinha a classica: nada a devolver")
	var desc: Dictionary = gs.truck_descriptor()
	check(JSON.stringify(desc["parts"]).contains("visor_chrome_v"), "descritor sem travar com id que nao existe")
	gs.new_profile()


func test_old_save_file_loads_with_backup() -> void:
	var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE)) as Dictionary
	var path: String = "user://test_t389_fixture.json"
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(old, "\t"))
	f.close()
	var before: int = DirAccess.get_files_at(BACKUPS + "t389/").size() if DirAccess.dir_exists_absolute(BACKUPS + "t389/") else 0
	var gs: Node = _new_state(path)
	gs.load_profile()
	var p: Dictionary = gs.profile
	check_eq(String(p.get("player_code", "")), "BETO3333", "save antigo carregou (nao virou perfil novo)")
	check_eq(int(p["rev"]), int(old["rev"]), "rev igual (carregar nao grava)")
	check_eq(int(p["money"]), int(old["money"]) + 5000, "save do teste de rede: quebra-sol simples devolvido (5.000)")
	check_eq(gs.installed_id("visor"), "visor_single_line", "montagem em uso (JAC): viseira de 1 linha")
	check_eq(String(p["builds"]["cab"]["chata"]["installed"]["visor"]), "visor_single_line", "cabine guardada (chata)")
	check_eq(String(p["presets"]["cab"][0]["installed"]["visor"]), "visor_single_line", "modelo salvo 'Rede: teste'")
	check(gs.owns("visor_single_line") and not gs.owns("visor_basic"), "ganhou a substituta, a classica saiu")
	check_eq((p["owned"] as Dictionary).size(), (old["owned"] as Dictionary).size(), "mesmo numero de pecas (1 sai, 1 entra)")
	for k in ["fame", "routes_done", "owned_mech", "decals", "body", "cab", "engine", "turbo"]:   # (campaign: a T-380 renomeia as etapas)
		check_eq(JSON.stringify(p.get(k)), JSON.stringify(old.get(k)), "campo %s intacto" % k)
	for slot in old["installed"]:
		if String(old["installed"][slot]) != "visor_basic":
			check_eq(gs.installed_id(String(slot)), String(old["installed"][slot]), "encaixe %s igual" % slot)
	for id in _all_mounted(p):
		check(gs.part(id) != null and not RetiredParts.has(id), "nenhuma peca sumida referenciada (%s)" % id)
	var files: PackedStringArray = DirAccess.get_files_at(BACKUPS + "t389/")
	check(files.size() > before, "backup gravado antes de migrar")
	var newest: String = ""
	for fn in files:
		if fn.begins_with("test_t389_fixture_") and fn > newest:
			newest = fn
	var bk: Variant = JSON.parse_string(FileAccess.get_file_as_string(BACKUPS + "t389/" + newest)) if newest != "" else null
	check(bk is Dictionary and String((bk as Dictionary)["installed"]["visor"]) == "visor_basic", "o backup e o perfil ANTES da troca")
	gs.save_profile()
	gs.free()
	var gs2: Node = _new_state(path)
	gs2.load_profile()
	check(not LegacyParts.needs(gs2.profile), "depois de gravado nao precisa migrar")
	check(not gs2.migrate_profile(), "carregar de novo nao muda nada")
	check_eq(int(gs2.profile["money"]), int(old["money"]) + 5000, "nao paga duas vezes")
	gs2.free()
