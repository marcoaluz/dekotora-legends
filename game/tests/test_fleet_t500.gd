extends TestCase
## T-500 (Marco, 2026-11-24): truck = CAB + BOX; "peças únicas por vaga" (each PAID cab/box is one unit on ONE truck at a
## time; free ones unlimited); EDIT any truck without making it the principal (principal = race truck only, also on the
## server); MECHANICS per truck. All behind `vagas_caminhao` (off = the game as before).
## Run: godot --headless --path game -s res://tests/run_tests.gd -- --only=fleet_t500

const DIR := "user://test_profiles_t500/"


func _store() -> ProfileStore:
	DirAccess.make_dir_recursive_absolute(DIR)
	for f in DirAccess.get_files_at(DIR):
		DirAccess.remove_absolute(DIR + f)
	return ProfileStore.new(DIR)


func _on() -> void:
	ShopFlags.use_for_tests(ShopFlags.all_on())
	TimeProvider.fake_now = 1_800_000_000


func _off() -> void:
	ShopFlags.use_for_tests(null)
	ShopCatalog.use_for_tests(null)
	TimeProvider.reset_fakes()


func _gs(store: ProfileStore, code: String, slots: int = 1) -> Node:
	var gs: Node = store.get_profile(code)
	gs.profile["money"] = 5_000_000
	gs.profile["fame"] = 900
	for n in slots:
		(Wallet.ensure(gs.profile)["items"] as Dictionary)["slot:truck:t%d" % (50 + n)] = "t%d" % (50 + n)
	FleetOps.ensure(gs)
	return gs


## A copy of the catalog with the American cab paid (no cab is paid today: the rule must already work).
func _paid_cab() -> void:
	var c: ShopCatalog = ShopCatalog.main().duplicate() as ShopCatalog
	c.truck_cab_yen = {"americana": 5000}
	ShopCatalog.use_for_tests(c)


func test_switch_off_buy_body_as_before() -> void:
	ShopFlags.use_for_tests(ShopFlags.new())
	var store: ProfileStore = _store()
	var gs: Node = store.get_profile("TST500OF")
	gs.profile["money"] = 5_000_000
	gs.profile["fame"] = 900
	check(gs.buy_body("alubox"), "compra como sempre")
	check_eq(String(gs.profile["cab"]), "flat_wide", "desligado: o modelo comprado vem com a cabine de fabrica (como antes)")
	check(not gs.buy_body("alubox"), "desligado: nao se compra o mesmo modelo 2 vezes")
	check(not gs.profile.has(TruckFleet.KEY), "sem frota")
	check_eq(gs.refusal_reason("select_body", "pinkbox"), "", "desligado: motivo como antes")
	store.release_all()
	_off()


func test_paid_box_is_one_unit_per_truck() -> void:
	_on()
	var store: ProfileStore = _store()
	var gs: Node = _gs(store, "TST500UN")
	check(gs.buy_body("alubox"), "o principal leva um baú de alumínio")
	check_eq(TruckUnits.owned(gs.profile, TruckUnits.BODY, "alubox"), 1, "1 unidade")
	var money: int = gs.money()
	var price: int = TruckUnits.price(TruckUnits.BODY, "alubox")
	check(gs.apply_action("fleet_add", "1:alubox"), "outro caminhao com baú de alumínio = compra mais um")
	check_eq(gs.money(), money - price, "pagou o 2o baú")
	check_eq(TruckUnits.owned(gs.profile, TruckUnits.BODY, "alubox"), 2, "2 unidades")
	check(gs.apply_action("fleet_edit", "1"), "edita o 2o caminhao")
	check(gs.select_body("base"), "troca o baú dele pelo medio (gratis)")
	check_eq(FleetOps.spare(gs, TruckUnits.BODY, "alubox", TruckFleet.edit_slot(gs.profile)), 1, "uma unidade ficou livre")
	check(gs.select_body("alubox"), "volta ao alumínio sem pagar (a sua livre)")
	check(gs.apply_action("fleet_edit", "0"), "edita o principal")
	check(gs.select_body("leve"), "o principal larga o alumínio")
	check(gs.select_body("alubox"), "e pega de volta (a unidade dele)")
	gs.profile["owned_bodies"]["pinkbox"] = true
	(TruckFleet.data(gs.profile)["units"] as Dictionary)["body:pinkbox"] = 1
	check(gs.apply_action("fleet_edit", "1"), "edita o 2o")
	check(gs.select_body("pinkbox"), "rosa no 2o")
	check(gs.apply_action("fleet_edit", "0"), "edita o principal")
	check(not gs.select_body("pinkbox"), "o rosa (pago, 1 unidade) ja esta no outro caminhao: recusa")
	check_eq(gs.refusal_reason("select_body", "pinkbox"), Tr.t("fleet.reason.in_use"), "motivo: em uso em outro caminhao")
	check(FleetOps.needs_unit(gs, TruckUnits.BODY, "pinkbox"), "a garagem oferece comprar mais um")
	check_eq(gs.can_buy_body("pinkbox"), "", "pode comprar mais um (ja e seu, mas esta em uso)")
	check(gs.apply_action("buy_body", "pinkbox"), "comprou mais um rosa (acao de sempre, o servidor confere)")
	check_eq(TruckUnits.owned(gs.profile, TruckUnits.BODY, "pinkbox"), 2, "2 rosas")
	check_eq(TruckUnits.users(gs.profile, TruckUnits.BODY, "pinkbox"), [0, 1] as Array[int], "um em cada caminhao")
	store.release_all()
	_off()


func test_change_box_keeps_cab_and_cab_keeps_box() -> void:
	_on()
	var store: ProfileStore = _store()
	var gs: Node = _gs(store, "TST500CB")
	check(gs.select_cab("jac"), "cabine jac")
	check(gs.buy(gs.part("visor_single_line")) and gs.install("visor_single_line"), "viseira na cabine")
	check(gs.buy_body("tarp"), "comprou o baú de lona (so o tamanho/tipo do baú)")
	check_eq(String(gs.profile["cab"]), "jac", "a cabine ficou (nao virou a de fabrica do modelo)")
	check_eq(gs.installed_id("visor"), "visor_single_line", "a montagem da cabine ficou")
	check(gs.select_cab("americana"), "trocar a cabine (gratis hoje)")
	check_eq(String(gs.profile["body"]), "tarp", "o baú ficou")
	store.release_all()
	_off()


func test_paid_cab_one_per_truck_and_canter_uses_none() -> void:
	_on()
	_paid_cab()
	var store: ProfileStore = _store()
	var gs: Node = _gs(store, "TST500PC")
	check(not gs.select_cab("americana"), "cabine paga sem ter: recusa")
	check_eq(gs.refusal_reason("select_cab", "americana"), Tr.t("fleet.reason.not_owned"), "motivo: nao tem")
	var money: int = gs.money()
	check(gs.apply_action("fleet_buy", "cab:americana"), "compra a cabine americana para o caminhao em edicao")
	check_eq(gs.money(), money - 5000, "preco do catalogo")
	check_eq(String(gs.profile["cab"]), "americana", "instalada, o baú ficou")
	check(not gs.apply_action("fleet_buy", "cab:chata"), "cabine gratis nao se compra")
	check(gs.apply_action("fleet_add", "1:base"), "2o caminhao")
	check_eq(String(TruckFleet.truck_at(gs.profile, 1)["cab"]), "chata", "o 2o nao leva a americana (a unica esta no 1o)")
	check(gs.apply_action("fleet_edit", "1"), "edita o 2o")
	check(not gs.select_cab("americana"), "a americana esta no 1o: recusa")
	check_eq(gs.refusal_reason("select_cab", "americana"), Tr.t("fleet.reason.in_use"), "motivo: em uso")
	check(gs.apply_action("fleet_edit", "0"), "edita o 1o")
	check(gs.select_body("canter"), "o 1o vira Canter (a cabine vem com o baú)")
	check(not FleetOps.needs_unit(gs, TruckUnits.CAB, "americana"), "Canter nao usa cabine: a americana ficou livre")
	check(gs.apply_action("fleet_edit", "1"), "edita o 2o")
	check(gs.select_cab("americana"), "agora o 2o pode usar a americana")
	store.release_all()
	_off()


func test_edit_any_truck_and_mechanics_per_truck() -> void:
	var eco: EconomyFlags = EconomyFlags.current().duplicate() as EconomyFlags
	eco.progressao_desempenho = false               # T-600: motor/turbo por item so sem a Oficina com niveis (com ela,
	EconomyFlags.use_for_tests(eco)                 # os niveis por caminhao: test_perf_profile_t600)
	_on()
	var store: ProfileStore = _store()
	var gs: Node = _gs(store, "TST500MC")
	check(gs.buy_mech("eng_v8") and gs.install_mech("eng_v8"), "V8 no principal")
	check(gs.apply_action("fleet_add", "1:leve"), "2o caminhao")
	check(gs.apply_action("fleet_edit", "1"), "edita o 2o sem virar principal")
	check_eq(TruckFleet.main_slot(gs.profile), 0, "o principal continua o 1o")
	check_eq(String(gs.profile["engine"]), "eng_i6_std", "o 2o tem a mecanica dele (de fabrica)")
	check(gs.install_mech("eng_v8"), "o V8 comprado pode ir no 2o tambem (o item e do jogador)")
	check(gs.buy_mech("turbo_single") and gs.install_mech("turbo_single"), "turbo so no 2o")
	var d: Dictionary = gs.truck_descriptor()
	check_eq([d["body"], d["engine"], d["turbo"]], ["base", "eng_v8", "turbo_none"], "a corrida usa o principal, sem o turbo do 2o")
	check_eq(String(gs.profile["turbo"]), "turbo_single", "o descritor nao mexe no perfil")
	check(gs.fleet_end_edit(), "sair da garagem: a edicao volta ao principal")
	check_eq(String(gs.profile["turbo"]), "turbo_none", "o principal sem turbo")
	check_eq(String((TruckFleet.truck_at(gs.profile, 1)["mech"] as Dictionary)["turbo"]), "turbo_single", "o 2o guardou o turbo")
	check(not gs.fleet_end_edit(), "ja no principal: nada")
	check(gs.apply_action("fleet_main", "1"), "o 2o vira o principal")
	check_eq(String(gs.truck_descriptor()["turbo"]), "turbo_single", "a corrida agora usa o turbo dele")
	check_eq(String(gs.profile["turbo"]), "turbo_none", "Definir como principal nao troca o que se edita")
	store.release_all()
	_off()
	EconomyFlags.use_for_tests(null)


func test_migration_copies_mechanics_and_units() -> void:
	ShopFlags.use_for_tests(ShopFlags.new())
	var store: ProfileStore = _store()
	var gs: Node = store.get_profile("TST500MG")
	gs.profile["money"] = 5_000_000
	gs.profile["fame"] = 900
	check(gs.buy_body("alubox") and gs.buy_mech("eng_v8") and gs.install_mech("eng_v8"), "antes: alumínio e V8")
	gs.select_body("base")
	_on()
	gs.migrate_profile()
	var t: Dictionary = TruckFleet.truck_at(gs.profile, 1)
	check_eq(String(t.get("body", "")), "alubox", "o alumínio virou o 2o caminhao")
	check_eq(String((t.get("mech", {}) as Dictionary).get("engine", "")), "eng_v8", "com uma copia da mecanica de antes")
	check_eq(TruckUnits.owned(gs.profile, TruckUnits.BODY, "alubox"), 1, "1 unidade (a compra de antes)")
	check_eq(TruckUnits.spare(gs.profile, TruckUnits.BODY, "alubox"), 0, "e ela esta no 2o caminhao")
	check_eq(String(gs.profile["engine"]), "eng_v8", "o principal ficou com a mecanica do perfil")
	store.release_all()
	_off()


func test_t493_fleet_upgrades_to_schema_2() -> void:
	_on()
	var store: ProfileStore = _store()
	var gs: Node = store.get_profile("TST500S1")
	gs.profile["owned_bodies"] = {"alubox": true}
	gs.profile["engine"] = "eng_i6_tuned"
	(gs.profile["owned_mech"] as Dictionary)["eng_i6_tuned"] = true
	gs.profile[TruckFleet.KEY] = {"schema": 1, "main": 0, "courtesy": 0, "pending": true, "parked": {},
		"locked": ["alubox"], "trucks": [{"slot": 0, "body": "base", "cab": "chata", "used": 5},
		{"slot": 1, "body": "alubox", "cab": "flat_wide", "used": 0, "cab_build": {"installed": {}, "paint": "#112233", "decals": []}}]}
	FleetOps.ensure(gs)
	var f: Dictionary = TruckFleet.data(gs.profile)
	check_eq(int(f["schema"]), 2, "schema 2")
	check_eq(int(f["edit"]), 0, "em edicao = o principal")
	check_eq(Array(f["locked"]), [1], "trancado por vaga (era por modelo)")
	var t: Dictionary = TruckFleet.truck_at(gs.profile, 1)
	check(t.get("body_build", null) is Dictionary, "montagem do baú passou para o caminhao")
	check_eq(String((t["cab_build"] as Dictionary)["paint"]), "#112233", "a cabine guardada ficou igual")
	check_eq(String((t["mech"] as Dictionary)["engine"]), "eng_i6_tuned", "copia da mecanica")
	check_eq(int((f["units"] as Dictionary).get("body:alubox", 0)), 1, "unidade do alumínio")
	store.release_all()
	_off()


func test_server_principal_while_editing_and_load_resets() -> void:
	_on()
	var store: ProfileStore = _store()
	var gs: Node = _gs(store, "TST500SV")
	check(gs.apply_action("fleet_add", "1:graneleira"), "servidor: 2o caminhao")
	check(not gs.apply_action("fleet_edit", "2"), "servidor recusa editar vaga vazia")
	check(not gs.apply_action("fleet_edit", "x"), "servidor recusa pedido invalido")
	check(gs.apply_action("fleet_edit", "1"), "servidor: editando o 2o")
	check(gs.apply_action("install_mech", "turbo_none"), "acoes da garagem vao para o caminhao em edicao")
	check_eq(String(gs.truck_descriptor()["body"]), "base", "o servidor monta a corrida com o PRINCIPAL")
	gs.save_profile()
	store.release_all()
	var again: Node = store.get_profile("TST500SV")
	check_eq(TruckFleet.edit_slot(again.profile), TruckFleet.main_slot(again.profile), "ao carregar, a edicao volta ao principal")
	check_eq(String(again.profile.get("body", "base")), "base", "campos de sempre = o principal")
	check_eq(String(TruckFleet.truck_at(again.profile, 1)["body"]), "graneleira", "o 2o continua la")
	var client: Dictionary = again.profile.duplicate(true)
	TruckSwap.swap_edit(client, 1)
	client["rev"] = int(again.profile.get("rev", 0)) + 3
	var won: Node = store.sync_from_client("TST500SV", client)
	check_eq(TruckFleet.edit_slot(won.profile), 0, "perfil do cliente em edicao: o servidor adota com o principal")
	check_eq(String(won.profile.get("body", "base")), "base", "e os campos do principal")
	store.release_all()
	_off()


func test_locked_truck_in_editing_goes_back_to_main() -> void:
	_on()
	var store: ProfileStore = _store()
	var gs: Node = _gs(store, "TST500LK", 2)
	Wallet.set_entitlement(gs.profile, VipDef.ENTITLEMENT, "active", TimeProvider.now() + 100)
	for a in ["1:leve", "2:longo", "3:graneleira"]:
		check(gs.apply_action("fleet_add", a), "caminhao " + a)
	check(gs.apply_action("fleet_edit", "3"), "edita o da vaga do VIP")
	Wallet.set_entitlement(gs.profile, VipDef.ENTITLEMENT, "expired")
	gs.fleet_refresh()
	var locked: Array = TruckFleet.data(gs.profile)["locked"]
	check_eq(locked, [3], "a vaga do VIP fechou")
	check_eq(TruckFleet.edit_slot(gs.profile), 0, "o trancado nao fica em edicao: volta ao principal")
	check_eq(String(gs.profile.get("body", "base")), "base", "campos do principal")
	store.release_all()
	_off()
