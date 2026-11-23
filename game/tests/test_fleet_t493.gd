extends TestCase
## T-493: truck slots behind `vagas_caminhao` (docs/LOJA_PROPOSTA.md 1.6). One truck = one cargo model on a slot with
## its cab and its build; the principal is the profile's usual truck (races). Switch off = the game exactly as before.
## Run: godot --headless --path game -s res://tests/run_tests.gd -- --only=fleet_t493

const GAME_STATE_SCRIPT := preload("res://scripts/autoload/game_state.gd")
const DIR := "user://test_profiles_t493/"


func _store() -> ProfileStore:
	DirAccess.make_dir_recursive_absolute(DIR)
	for f in DirAccess.get_files_at(DIR):
		DirAccess.remove_absolute(DIR + f)
	return ProfileStore.new(DIR)


func _on(vip_flag: bool = true) -> void:
	var f: ShopFlags = ShopFlags.all_on()
	f.vip = vip_flag
	ShopFlags.use_for_tests(f)
	TimeProvider.fake_now = 1_800_000_000


func _off() -> void:
	ShopFlags.use_for_tests(null)
	TimeProvider.reset_fakes()


func _gs(store: ProfileStore, code: String) -> Node:
	var gs: Node = store.get_profile(code)
	gs.profile["money"] = 2_000_000
	gs.profile["fame"] = 900
	return gs


func _buy_slot(gs: Node) -> bool:
	return gs.apply_action("shop_buy", JSON.stringify({"offer": TruckFleet.OFFER, "pay": "gem", "price": 1}))


func test_switch_off_changes_nothing() -> void:
	ShopFlags.use_for_tests(ShopFlags.new())
	var store: ProfileStore = _store()
	var gs: Node = _gs(store, "TST493OF")
	gs.profile["owned_bodies"] = {"alubox": true}
	gs.migrate_profile()
	check(gs.select_body("graneleira"), "troca de modelo como sempre")
	check(gs.buy_body("tarp"), "compra de modelo como sempre (fica escolhido)")
	check_eq(String(gs.profile.get("body", "base")), "tarp", "o modelo comprado e o do caminhao")
	check(gs.select_cab("jac"), "troca de cabine como sempre")
	check(not gs.profile.has(TruckFleet.KEY), "sem campo de frota no perfil")
	check(not gs.apply_action("fleet_add", "1:base"), "acao de vaga recusada")
	check_eq(gs.refusal_reason("fleet_main", "1"), Tr.t("fleet.reason.off"), "motivo: desligado")
	Wallet.credit_gems(gs.profile, 5000, false, "test")
	check(not _buy_slot(gs), "vaga de gema nao vende desligada")
	check_eq(Wallet.gems(gs.profile), 5000, "nenhuma gema gasta")
	check(not gs.profile.has(TruckFleet.KEY), "continua sem frota")
	store.release_all()
	_off()


func test_migration_keeps_every_truck_as_courtesy() -> void:
	ShopFlags.use_for_tests(ShopFlags.new())
	var store: ProfileStore = _store()
	var gs: Node = _gs(store, "TST493MG")
	check(gs.buy_body("alubox") and gs.buy_body("pinkbox"), "comprou 2 de homenagem com o interruptor desligado")
	gs.select_body("base")
	var owned_before: Dictionary = (gs.profile["owned_bodies"] as Dictionary).duplicate()
	var builds_before: String = JSON.stringify(gs.profile["builds"])
	_on()
	check(gs.migrate_profile(), "ligou: a migracao cria a frota")
	var cat: ShopCatalog = ShopCatalog.main()
	check_eq(TruckFleet.trucks(gs.profile).size(), 3, "3 caminhoes: o atual + os 2 comprados")
	check_eq(String(TruckFleet.truck_at(gs.profile, 0)["body"]), "base", "o atual e o principal, vaga 1")
	check_eq(TruckFleet.main_slot(gs.profile), 0, "principal na vaga 1")
	check_eq(TruckFleet.courtesy(gs.profile), 3, "3 vagas de cortesia")
	check_eq(TruckFleet.cap(gs.profile, cat, false), 3, "cabem os 3 sem pagar nada")
	check(TruckFleet.data(gs.profile)["locked"].is_empty(), "nenhum trancado")
	check_eq(gs.profile["owned_bodies"], owned_before, "nada tirado dos modelos")
	check_eq(JSON.stringify(gs.profile["builds"]), builds_before, "montagens guardadas iguais")
	check(not gs.migrate_profile(), "migracao idempotente")
	store.release_all()
	_off()


func test_new_player_slot_states() -> void:
	_on()
	var store: ProfileStore = _store()
	var gs: Node = _gs(store, "TST493NW")
	FleetOps.ensure(gs)
	var cat: ShopCatalog = ShopCatalog.main()
	check_eq(TruckFleet.slot_count(gs.profile, cat), 4, "4 vagas na tela (1 + 2 de gema + 1 VIP)")
	var s0: Dictionary = TruckFleet.state(gs.profile, 0, cat, false)
	check_eq([s0["state"], s0["main"]], [TruckFleet.OCCUPIED, true], "vaga 1 ocupada pelo principal")
	var s1: Dictionary = TruckFleet.state(gs.profile, 1, cat, false)
	check_eq([s1["state"], s1["kind"], s1["gems"], s1["next"]], [TruckFleet.BLOCKED, "gem", 800, true], "vaga 2: 800, a proxima")
	var s2: Dictionary = TruckFleet.state(gs.profile, 2, cat, false)
	check_eq([s2["state"], s2["gems"], s2["next"]], [TruckFleet.BLOCKED, 1500, false], "vaga 3: 1.500, depois da 2")
	var s3: Dictionary = TruckFleet.state(gs.profile, 3, cat, false)
	check_eq([s3["state"], s3["kind"]], [TruckFleet.BLOCKED, "vip"], "vaga 4: do VIP, bloqueada sem VIP")
	check_eq(TruckFleet.courtesy(gs.profile), 0, "jogador novo sem cortesia")
	store.release_all()
	_off()


func test_server_sells_slots_in_order_at_catalog_price() -> void:
	_on()
	var store: ProfileStore = _store()
	var gs: Node = _gs(store, "TST493GM")
	Wallet.credit_gems(gs.profile, 2500, false, "test")
	check_eq(gs.refusal_reason("shop_buy", JSON.stringify({"offer": TruckFleet.OFFER, "pay": "yen"})), Tr.t("shop.reason.bad_offer"),
		"vaga nao se compra com iene")
	check(_buy_slot(gs), "1a vaga")
	check_eq(Wallet.gems(gs.profile), 1700, "800 do catalogo (o preco do pedido e ignorado)")
	var cat: ShopCatalog = ShopCatalog.main()
	check_eq(String(TruckFleet.state(gs.profile, 1, cat, false)["state"]), TruckFleet.FREE, "a vaga abre VAZIA (caminhao e outro passo)")
	check_eq(TruckFleet.trucks(gs.profile).size(), 1, "comprar a vaga nao da caminhao")
	check(_buy_slot(gs), "2a vaga")
	check_eq(Wallet.gems(gs.profile), 200, "1.500 a 2a")
	check(not _buy_slot(gs), "nao ha 3a vaga de gema")
	check_eq(gs.refusal_reason("shop_buy", JSON.stringify({"offer": TruckFleet.OFFER, "pay": "gem"})), Tr.t("fleet.reason.all_bought"),
		"motivo: todas compradas")
	check_eq(TruckFleet.cap(gs.profile, cat, false), 3, "teto 3 sem VIP")
	var gs2: Node = _gs(store, "TST493G2")
	Wallet.credit_gems(gs2.profile, 500, false, "test")
	check(not _buy_slot(gs2), "sem gemas suficientes")
	check_eq(Wallet.gems(gs2.profile), 500, "nada gasto")
	store.release_all()
	_off()


func test_add_truck_principal_and_independent_cabs() -> void:
	_on()
	var store: ProfileStore = _store()
	var gs: Node = _gs(store, "TST493AD")
	Wallet.credit_gems(gs.profile, 800, false, "test")
	_buy_slot(gs)
	check(not gs.apply_action("fleet_add", "2:graneleira"), "vaga fechada recusa")
	check(gs.buy(gs.part("visor_single_line")) and gs.install("visor_single_line"), "peca de cabine no caminhao 1")
	check(gs.apply_action("fleet_add", "1:graneleira"), "graneleira (gratis) na vaga 2")
	check_eq(String(gs.profile.get("body", "base")), "base", "o principal nao muda ao adquirir")
	check(not gs.apply_action("fleet_add", "1:leve"), "vaga ocupada recusa")
	check_eq(gs.truck_descriptor()["body"], "base", "a corrida usa o principal")
	check(gs.apply_action("fleet_main", "1"), "Definir como principal")
	check_eq(String(gs.profile.get("body", "base")), "graneleira", "agora o principal e a graneleira")
	check_eq(gs.truck_descriptor()["body"], "graneleira", "a corrida usa o novo principal")
	check(gs.installed_id("visor") == "", "a cabine do caminhao 2 nao tem a viseira do 1 (mesma cabine, montagem propria)")
	check(gs.apply_action("fleet_main", "0"), "volta ao 1")
	check_eq(gs.installed_id("visor"), "visor_single_line", "a viseira do caminhao 1 voltou")
	check(not gs.apply_action("fleet_remove", "0"), "nao tira o principal da vaga")
	store.release_all()
	_off()


func test_buy_model_straight_into_a_slot() -> void:
	_on()
	var store: ProfileStore = _store()
	var gs: Node = _gs(store, "TST493BY")
	Wallet.credit_gems(gs.profile, 800, false, "test")
	_buy_slot(gs)
	var money: int = gs.money()
	var price: int = EcoGame.body_price(BodyDef.find("alubox").price)
	check(gs.apply_action("fleet_add", "1:alubox"), "compra o baú de alumínio com ¥ direto na vaga")
	check_eq(gs.money(), money - price, "pagou o preco do modelo em ¥")
	check(bool(gs.profile["owned_bodies"].get("alubox", false)), "modelo comprado")
	check_eq(String(TruckFleet.truck_at(gs.profile, 1)["cab"]), "flat_wide", "veio com a cabine de fabrica")
	check_eq(String(gs.profile.get("body", "base")), "base", "o principal nao mudou")
	var gs2: Node = _gs(store, "TST493B2")
	gs2.profile["money"] = 10
	Wallet.credit_gems(gs2.profile, 800, false, "test")
	_buy_slot(gs2)
	check(not gs2.apply_action("fleet_add", "1:alubox"), "sem ¥ recusa")
	check_eq(gs2.refusal_reason("fleet_add", "1:alubox"), Tr.t("garage.body_no_money"), "motivo da garagem")
	store.release_all()
	_off()


func test_vip_ends_player_picks_locked_truck() -> void:
	_on()
	var store: ProfileStore = _store()
	var gs: Node = _gs(store, "TST493VP")
	var cat: ShopCatalog = ShopCatalog.main()
	Wallet.credit_gems(gs.profile, 2300, false, "test")
	_buy_slot(gs)
	_buy_slot(gs)
	Wallet.set_entitlement(gs.profile, VipDef.ENTITLEMENT, "active", TimeProvider.now() + 86400)
	gs.fleet_refresh()
	check_eq(TruckFleet.cap(gs.profile, cat, true), 4, "4 com VIP")
	check(gs.apply_action("fleet_add", "1:leve"), "leve na 2")
	TimeProvider.fake_now += 10
	check(gs.apply_action("fleet_add", "2:longo"), "longo na 3")
	check(gs.apply_action("fleet_add", "3:graneleira"), "graneleira na vaga do VIP")
	check(gs.apply_action("fleet_main", "3"), "a graneleira vira principal (usada agora)")
	TimeProvider.fake_now += 10
	check(gs.apply_action("fleet_main", "2"), "o longo vira principal")
	TimeProvider.fake_now += 10
	check(gs.apply_action("fleet_main", "0"), "volta ao base: o leve e o usado ha mais tempo")
	Wallet.set_entitlement(gs.profile, VipDef.ENTITLEMENT, "expired")
	gs.fleet_refresh()
	var f: Dictionary = TruckFleet.data(gs.profile)
	check_eq(TruckFleet.trucks(gs.profile).size(), 4, "nenhum caminhao some")
	check_eq(Array(f["locked"]), ["leve"], "fica trancado o usado ha mais tempo (padrao)")
	check(bool(f["pending"]), "a tela pede a escolha do jogador")
	check_eq(String(TruckFleet.state(gs.profile, 3, cat, false)["state"]), TruckFleet.LOCKED_TRUCK, "trancado fica na vaga do VIP")
	check(not gs.select_body("leve"), "trancado nao vira principal pela lista de modelos")
	check(not gs.apply_action("fleet_main", str(TruckFleet.slot_of_body(gs.profile, "leve"))), "nem pela vaga")
	check(not gs.apply_action("fleet_lock", "base"), "o principal nunca fica trancado")
	check(gs.apply_action("fleet_lock", "graneleira"), "o jogador escolhe a graneleira")
	check_eq(Array(TruckFleet.data(gs.profile)["locked"]), ["graneleira"], "agora a graneleira e a trancada")
	check(not bool(TruckFleet.data(gs.profile)["pending"]), "escolha feita")
	check(gs.select_body("leve"), "o leve voltou a poder ser principal")
	check(gs.select_body("base"), "e volta ao base")
	check(gs.apply_action("fleet_remove", str(TruckFleet.slot_of_body(gs.profile, "longo"))), "liberou uma vaga")
	check(TruckFleet.data(gs.profile)["locked"].is_empty(), "liberar uma vaga destranca a graneleira")
	Wallet.set_entitlement(gs.profile, VipDef.ENTITLEMENT, "active", TimeProvider.now() + 86400)
	check(gs.apply_action("fleet_add", "%d:longo" % TruckFleet.first_free(gs.profile, cat, true)), "assinou de novo: cabe o longo")
	store.release_all()
	_off()


func test_select_body_and_parked_truck_comes_back() -> void:
	_on()
	var store: ProfileStore = _store()
	var gs: Node = _gs(store, "TST493SB")
	Wallet.credit_gems(gs.profile, 800, false, "test")
	_buy_slot(gs)
	gs.apply_action("fleet_add", "1:leve")
	check(gs.select_body("leve"), "escolher na lista um modelo de outra vaga = esse caminhao vira principal")
	check_eq(TruckFleet.main_slot(gs.profile), 1, "principal na vaga 2")
	check_eq(TruckFleet.trucks(gs.profile).size(), 2, "continua com 2 caminhoes")
	check(gs.buy(gs.part("visor_single_line")) and gs.install("visor_single_line"), "viseira no leve")
	check(gs.select_body("longo"), "modelo fora da frota: troca o modelo do principal (como hoje)")
	check_eq(String(TruckFleet.truck_at(gs.profile, 1)["body"]), "longo", "a vaga 2 agora tem o longo")
	check_eq(gs.installed_id("visor"), "visor_single_line", "a cabine continua a mesma (so a carga trocou)")
	gs.select_body("base")
	check(gs.apply_action("fleet_remove", "1"), "tira o longo da vaga")
	check_eq(TruckFleet.trucks(gs.profile).size(), 1, "vaga livre")
	check(gs.apply_action("fleet_add", "1:longo"), "poe de volta")
	check(gs.apply_action("fleet_main", "1"), "principal")
	check_eq(gs.installed_id("visor"), "visor_single_line", "voltou como estava (nada se perde)")
	store.release_all()
	_off()


func test_refund_of_gem_slot_locks_never_deletes() -> void:
	_on()
	var store: ProfileStore = _store()
	var gs: Node = _gs(store, "TST493RF")
	Wallet.credit_gems(gs.profile, 800, true, "pack", "tok_t493")
	_buy_slot(gs)
	gs.apply_action("fleet_add", "1:leve")
	var r: Dictionary = Wallet.refund_credit(gs.profile, "tok_t493")
	ShopActions.apply_revocations(gs, r.get("revoked_tx", []) as Array)
	check_eq(TruckFleet.gem_slots(gs.profile), 0, "vaga estornada")
	check_eq(TruckFleet.trucks(gs.profile).size(), 2, "o caminhao continua guardado")
	check_eq(Array(TruckFleet.data(gs.profile)["locked"]), ["leve"], "trancado")
	store.release_all()
	_off()


func test_client_cannot_raise_its_courtesy() -> void:
	_on()
	var store: ProfileStore = _store()
	var gs: Node = _gs(store, "TST493SY")
	FleetOps.ensure(gs)
	gs.save_profile()
	var client: Dictionary = gs.profile.duplicate(true)
	client["rev"] = int(gs.profile.get("rev", 0)) + 5
	(client[TruckFleet.KEY] as Dictionary)["courtesy"] = 9
	var won: Node = store.sync_from_client("TST493SY", client)
	check_eq(TruckFleet.courtesy(won.profile), 0, "cortesia e a do servidor")
	var fresh: Dictionary = gs.profile.duplicate(true)
	(fresh[TruckFleet.KEY] as Dictionary)["courtesy"] = 9
	TruckFleet.keep_server_copy(fresh, {})
	check_eq(TruckFleet.courtesy(fresh), 1, "sem copia no servidor: no maximo o que a migracao daria")
	store.release_all()
	_off()
