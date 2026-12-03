extends TestCase
## T-600 items 4 and 9: buying a level is a server action ("perf_up" <category>, P64): price, money and the campaign lock
## of the server's profile; gems never buy a level; a tampered client (edited save, fake descriptor) is refused; the room
## rule "igual para todos" levels everyone; the client and the server build the same truck.

const DIR := "user://test_profiles_t600s/"


func _store() -> ProfileStore:
	DirAccess.make_dir_recursive_absolute(DIR)
	for f in DirAccess.get_files_at(DIR):
		DirAccess.remove_absolute(DIR + f)
	return ProfileStore.new(DIR)


func _flags(locks: bool = true, equal: bool = true) -> void:
	var f := EconomyFlags.new()
	f.progressao_desempenho = true
	f.progressao_travas_campanha = locks
	f.progressao_sala_igual = equal
	EconomyFlags.use_for_tests(f)


func _win(gs: Node, sid: String) -> void:
	CampaignProgress.record(gs.profile, CampaignDef.main().stage(sid), {"outcome": "win", "position": 1, "time": 230.0})


func test_buy_level_price_money_and_lock() -> void:
	_flags()
	var store := _store()
	var gs: Node = store.get_profile("SRV600AA")
	gs.profile["money"] = 100000
	check(gs.apply_action("perf_up", "tires"), "N2 sem trava")
	check_eq(int(gs.profile["money"]), 100000 - PerfRules.price("tires", 2), "pagou o preco do N2")
	check_eq(PerfProfile.level(gs.profile, "tires"), 2, "pneu N2")
	check(not gs.apply_action("perf_up", "tires"), "N3 trancado sem vencer a fase 3")
	check_eq(PerfOps.block(gs, "tires"), "lock", "motivo: trava")
	check(gs.refusal_reason("perf_up", "tires").contains("3"), "motivo traduzido cita a fase 3")
	_win(gs, "f03")
	check(gs.apply_action("perf_up", "tires"), "N3 depois de vencer a fase 3")
	gs.profile["money"] = 10
	check(not gs.apply_action("perf_up", "engine"), "sem dinheiro: recusado")
	check_eq(PerfProfile.level(gs.profile, "engine"), 1, "motor continua N1")
	check(not gs.apply_action("perf_up", "nitro"), "categoria que nao existe")
	store.release_all()
	EconomyFlags.use_for_tests(null)


func test_switch_off_and_demo_cap_and_locks_off() -> void:
	EconomyFlags.use_for_tests(EconomyFlags.new())
	var store := _store()
	var gs: Node = store.get_profile("SRV600AB")
	gs.profile["money"] = 9999999
	check(not gs.apply_action("perf_up", "engine"), "interruptor desligado: nada se compra")
	_flags(false)
	for i in 2:
		check(gs.apply_action("perf_up", "engine"), "sem travas: N%d" % (i + 2))
	GameEdition.use_for_tests(GameEdition.demo_def())
	check(not gs.apply_action("perf_up", "engine"), "demo: N4 nao existe")
	check_eq(PerfOps.block(gs, "engine"), "edition", "motivo: versao completa")
	GameEdition.use_for_tests(null)
	check(gs.apply_action("perf_up", "engine"), "jogo completo, sem travas: N4")
	check(gs.apply_action("perf_up", "engine"), "N5")
	check_eq(PerfOps.block(gs, "engine"), "max", "N5 e o maximo")
	store.release_all()
	EconomyFlags.use_for_tests(null)


func test_gems_never_buy_a_level() -> void:
	_flags(false)
	ShopFlags.use_for_tests(ShopFlags.all_on())
	var store := _store()
	var gs: Node = store.get_profile("SRV600AC")
	gs.profile["money"] = 0
	Wallet.credit_gems(gs.profile, 99999, false, "test")
	for offer in ["perf:engine", "perf_up:engine", "level:engine", "mech:eng_v8"]:
		var arg: String = JSON.stringify({"offer": offer, "pay": "gem"})
		check(not gs.apply_action("shop_buy", arg), "gema nao compra %s" % offer)
	check_eq(PerfProfile.level(gs.profile, "engine"), 1, "motor continua N1")
	check_eq(Wallet.gems(gs.profile), 99999, "nenhuma gema gasta")
	check(not gs.apply_action("perf_up", "engine"), "sem iene: recusado (gema nao conta)")
	ShopFlags.use_for_tests(null)
	store.release_all()
	EconomyFlags.use_for_tests(null)


func test_tampered_client_is_refused() -> void:
	_flags()
	var store := _store()
	var code: String = "SRV600AD"
	var gs: Node = store.get_profile(code)
	gs.profile["money"] = 100000
	check(gs.apply_action("perf_up", "brakes"), "servidor: freio N2 comprado")
	var client: Dictionary = gs.profile.duplicate(true)
	client["rev"] = int(client.get("rev", 0)) + 5
	client["perf"] = PerfProfile.record(PerfCatalog.uniform(5))    # save editado: tudo N5
	var money_c: int = int(client["money"])
	gs = store.sync_from_client(code, client)
	check_eq(PerfProfile.levels(gs.profile)["brakes"], 2, "servidor manteve os niveis dele")
	check_eq(PerfProfile.level(gs.profile, "engine"), 1, "N5 do save editado nao passou")
	check(int(gs.profile["money"]) > money_c, "nivel comprado offline volta em iene (regra E2 do dinheiro)")
	var host := ServerHost.new()
	host.store = store
	var desc: Dictionary = host._sanitize_loadout(code, {"perf": PerfCatalog.uniform(5), "engine": "eng_v8", "paint": "#112233"})
	check_eq(int((desc["perf"] as Dictionary)["engine"]), 1, "descritor do cliente com N5 ignorado")
	check_eq(int((desc["perf"] as Dictionary)["brakes"]), 2, "servidor usa os niveis do perfil dele")
	check_eq(String(desc["paint"]), "#112233", "a tinta continua aceita")
	host.free()                                   # Node fora da arvore: sem isso vaza no fim dos testes
	store.release_all()
	EconomyFlags.use_for_tests(null)


func test_equal_room_levels_everyone_and_client_matches_server() -> void:
	_flags()
	var rules: Dictionary = Protocol.default_rules()
	check_eq(String(rules.get("perf", "")), "free", "padrao: livre")
	var a: Dictionary = TruckConfig.basic_descriptor()
	a["perf"] = PerfCatalog.uniform(5)
	var b: Dictionary = TruckConfig.basic_descriptor()
	b["perf"] = PerfCatalog.uniform(1)
	var la: Dictionary = RoomPerf.loadout_for(a, "equal")
	var lb: Dictionary = RoomPerf.loadout_for(b, "equal")
	check_eq(la["perf"], PerfCatalog.uniform(3), "sala igual: N5 vira N3")
	check_eq(lb["perf"], PerfCatalog.uniform(3), "sala igual: N1 vira N3")
	check_eq(RoomPerf.loadout_for(a, "free")["perf"], PerfCatalog.uniform(5), "sala livre: cada um com os seus")
	check_eq(RoomPerf.sanitize_rule("hack"), "free", "regra desconhecida = livre")
	var srv := TruckSim.new()
	TruckConfig.apply(srv, la)
	var cli := TruckSim.new()
	TruckConfig.apply(cli, JSON.parse_string(JSON.stringify(la)) as Dictionary)
	var tr := Track.new()
	tr.add_section(500.0, 0.0)
	tr.add_section(400.0, 1.6, 0.02, 20.0)
	for i in 600:
		var cmd := Commands.make(1.0 if i == 200 or i == 204 else 0.0, 1.0)
		srv.step(1.0 / 30.0, cmd, tr)
		cli.step(1.0 / 30.0, cmd, tr)
	check_eq([cli.z, cli.x, cli.speed, cli.rpm], [srv.z, srv.x, srv.speed, srv.rpm], "cliente = servidor, passo a passo")
	EconomyFlags.use_for_tests(null)
