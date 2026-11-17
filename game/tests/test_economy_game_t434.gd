extends TestCase
## T-434: the new economy inside the game (GameState + EcoGame): save v1 -> v2 migration, prices and resale, fuel gate,
## free repair shop, "never stuck", pay shown = pay credited, and the simulator (docs/economia/) agreeing with real
## bot races within 10%. Each test turns on the switches it needs (EconomyFlags.use_for_tests) and fakes the clock.

const IN_TREE := true
const FIXTURE := "res://tests/fixtures/profile_v1_t273.json"
const PARAMS_JSON := "../docs/economia/parametros.json"
const T0: int = 1_800_000_000


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _flags(names: Array) -> void:
	var f := EconomyFlags.new()
	for n in names:
		f.set(String(n), true)
	EconomyFlags.use_for_tests(f)


func _clock(at: int) -> void:
	TimeProvider.fake_now = at
	TimeProvider.fake_ticks = 0
	ClockGuard.reset_session()


## Real time passes with the game open (wall and monotonic clocks together).
func _advance(seconds: int) -> void:
	TimeProvider.fake_now += seconds
	TimeProvider.fake_ticks += seconds * 1000


func _done() -> void:
	EconomyFlags.reset_cache()
	TimeProvider.reset_fakes()
	ClockGuard.reset_session()


# ---------------------------------------------------------------- save

func _write_save(gs: Node, d: Dictionary) -> void:
	var f := FileAccess.open(gs.save_path, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()


func test_old_save_migrates_and_keeps_money_parts_damage() -> void:
	var gs: Node = _gs()
	# a save exactly like the game wrote before T-434 (version 1, no "eco", no "paid")
	gs.new_profile()
	gs.profile["money"] = 123456
	gs.profile["fame"] = 77
	for id in ["deck_cap_trio", "hub_chrome", "mural_koi"]:
		gs.add_owned(gs.part(id))
	(gs.profile["owned"]["hub_chrome"] as Dictionary)["dur"] = 3.0          # amassada
	(gs.profile["owned"]["deck_cap_trio"] as Dictionary)["broken"] = true   # quebrada
	(gs.profile["owned"]["mural_koi"] as Dictionary)["scratch"] = 0.4       # riscado
	(gs.profile["systems"] as Dictionary)["engine"] = 40.0
	var v1: Dictionary = gs.profile.duplicate(true)
	v1["version"] = 1
	v1.erase("eco")
	_write_save(gs, v1)
	gs.profile = {}
	gs.load_profile()
	check_eq(int(gs.profile["version"]), 2, "save migrou para a versao 2")
	check_eq(String(gs.profile["player_code"]), String(v1["player_code"]), "e o mesmo perfil (nao virou perfil novo)")
	check_eq(int(gs.profile["money"]), 123456, "dinheiro igual")
	check_eq(int(gs.profile["fame"]), 77, "Fama igual")
	check_eq(float(gs.profile["owned"]["hub_chrome"]["dur"]), 3.0, "dano igual")
	check(bool(gs.profile["owned"]["deck_cap_trio"]["broken"]), "peca quebrada continua quebrada")
	check_eq(float(gs.profile["owned"]["mural_koi"]["scratch"]), 0.4, "risco igual")
	check_eq(float(gs.profile["systems"]["engine"]), 40.0, "motor igual")
	for id in v1["owned"]:
		check(gs.owns(String(id)), "peca continua comprada: " + String(id))
		check(not (gs.profile["owned"][id] as Dictionary).has("ready_at"), "nada na oficina: " + String(id))
	check_eq(int(gs.profile["eco"]["fuel"]["full_at"]), 0, "tanque cheio")
	_flags(["combustivel", "reparo_tempo", "curva_preco"])
	_clock(T0)
	check_eq(int(EcoGame.fuel(gs)["amount"]), 6, "com o interruptor: 6 de combustivel")
	check(EcoGame.shop_jobs(gs).is_empty(), "sem reparos pendentes")
	check_eq(EcoGame.sell_value(gs, gs.part("hub_chrome")), 5000, "peca de antes vende pela metade do preco antigo")
	check(not gs.migrate_profile(), "migrar de novo nao muda nada")
	gs.save_profile()
	gs.profile = {}
	gs.load_profile()
	check_eq(int(gs.profile["money"]), 123456, "grava e le de novo igual")
	# an old real save (fixture of T-273) also loads as the same player (its other migrations run as before)
	_write_save(gs, JSON.parse_string(FileAccess.get_file_as_string(FIXTURE)))
	gs.load_profile()
	check_eq(String(gs.profile["player_code"]), "FIXT2730", "save antigo de verdade: mesmo jogador")
	check_eq(int(gs.profile["version"]), 2, "save antigo de verdade: versao 2")
	_done()
	gs.new_profile()


func test_new_profile_start_money_follows_the_switch() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	check_eq(int(gs.profile["money"]), 50000, "desligado: 50.000 como antes")
	check_eq(int(gs.profile["version"]), 2, "perfil novo ja na versao 2")
	_flags(["curva_preco"])
	gs.new_profile()
	check_eq(int(gs.profile["money"]), 20000, "curva nova: 20.000")
	_done()
	gs.new_profile()


# ---------------------------------------------------------------- prices

func test_prices_resale_and_switch_off_is_the_old_game() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	var d: PartDef = gs.part("deck_cap_trio")          # comum 9.000
	check_eq(EcoGame.part_price(d), 9000, "desligado: preco de hoje")
	gs.profile["money"] = 100000
	check(gs.buy(d), "compra")
	check_eq(int(gs.profile["money"]), 91000, "pagou 9.000")
	_flags(["curva_preco"])
	check_eq(EcoGame.part_price(d), 18000, "ligado: x2")
	check_eq(EcoGame.sell_value(gs, d), 4500, "revenda = metade do que PAGOU (9.000), nao do preco novo")
	var r: PartDef = gs.part("fb_wrap_deck_wide")       # lendaria 72.000
	check_eq(EcoGame.part_price(r), 792000, "lendaria x11")
	check(gs.can_buy(r) != "", "nao da para comprar com 91.000")
	gs.profile["money"] = 800000
	check(gs.buy(r), "compra a lendaria")
	check_eq(int(gs.profile["money"]), 8000, "pagou 792.000")
	check_eq(int(gs.profile["owned"]["fb_wrap_deck_wide"]["paid"]), 792000, "guarda o que pagou")
	check_eq(gs.can_buy_mech("eng_v8"), Tr.t("reason.no_money"), "V8 a 600.000")
	_done()
	gs.new_profile()


# ---------------------------------------------------------------- fuel

func test_fuel_gate_and_never_stuck() -> void:
	var gs: Node = _gs()
	_flags(["combustivel", "reparo_tempo", "curva_preco"])
	_clock(T0)
	gs.new_profile()
	gs.profile["money"] = 0
	for i in 6:
		check(bool(EcoGame.race_gate(gs, "freight")["ok"]), "corrida %d liberada" % i)
		check(EcoGame.before_race(gs, "freight"), "gasta 1")
	var g: Dictionary = EcoGame.race_gate(gs, "freight")
	check(not bool(g["ok"]), "tanque vazio bloqueia o frete")
	check_eq(int(g["wait_s"]), 3600, "volta em 60 min")
	check(not bool(EcoGame.race_gate(gs, "stage")["ok"]), "e a Campanha")
	check(bool(EcoGame.race_gate(gs, "quick")["ok"]), "corrida rapida sempre liberada (gratis)")
	check(EcoGame.before_race(gs, "quick"), "corrida rapida nao gasta")
	# no money, empty tank, broken truck: still a way out
	for id in gs.profile["owned"]:
		(gs.profile["owned"][id] as Dictionary)["broken"] = true
	gs.profile["systems"]["engine"] = 5.0
	check(EcoGame.before_race(gs, "quick"), "sem dinheiro e quebrado: corre a rapida")
	check_eq(float(gs.profile["systems"]["engine"]), 60.0, "conserto de estrada gratis ate 60%")
	check(gs.repair_all_free() > 0, "oficina gratis sem dinheiro")
	_advance(48 * 60)
	check_eq(int(EcoGame.race_gate(gs, "freight")["wait_s"]), 12 * 60, "'volta em 12 min'")
	_advance(12 * 60)
	check(bool(EcoGame.race_gate(gs, "freight")["ok"]), "1 h depois: corre de novo")
	# clock put back with the game closed: no free fuel
	ClockGuard.reset_session()
	TimeProvider.fake_now -= 6 * 3600
	check_eq(int(EcoGame.fuel(gs)["amount"]), 1, "relogio para tras nao enche o tanque")
	check(ClockGuard.flagged(gs.profile["eco"]["clock"]), "save marcado")
	_done()
	gs.new_profile()


# ---------------------------------------------------------------- repair

func test_free_repair_queue_takes_the_part_off_the_truck() -> void:
	var gs: Node = _gs()
	_flags(["reparo_tempo", "estrelas"])
	_clock(T0)
	gs.new_profile()
	var d: PartDef = gs.part("fb_basic")
	var d2: PartDef = gs.part("rb_basic")
	var dest0: int = gs.destaque()
	(gs.profile["owned"]["fb_basic"] as Dictionary)["broken"] = true
	(gs.profile["owned"]["rb_basic"] as Dictionary)["dur"] = d2.durability * 0.5
	check_eq(gs.destaque(), dest0 - d.fame, "quebrada nao conta no Destaque")
	check_eq(gs.part_repair_cost("fb_basic"), roundi(float(d.price) * 0.3), "pagar agora: preco x dano x 0,3")
	check(gs.repair_part_free("fb_basic"), "para a oficina")
	check(gs.repair_part_free("rb_basic"), "a outra entra na fila")
	var jobs: Array = EcoGame.shop_jobs(gs)
	check_eq(jobs.size(), 2, "2 na fila")
	check_eq(int(jobs[0]["left_s"]), 30 * 60, "comum quebrada: 30 min")
	check_eq(int(jobs[1]["left_s"]), 30 * 60 + 15 * 60, "a amassada pela metade espera a 1a + 15 min")
	check(not gs.repair_part_free("fb_basic"), "nao entra duas vezes")
	check_eq(gs.part_repair_cost("fb_basic"), 0, "na oficina nao se paga")
	var ids: Array[String] = []
	for p in gs.build_sim_loadout():
		ids.append(String(p["id"]))
	check(not "fb_basic" in ids and not "rb_basic" in ids, "na oficina = fora do caminhao da corrida")
	check_eq(gs.destaque(), dest0 - d.fame - d2.fame, "nem conta no Destaque")
	_advance(30 * 60 + 1)
	check(not EcoGame.in_shop(gs, "fb_basic"), "30 min depois a 1a voltou")
	check_eq(gs.destaque(), dest0 - d2.fame, "e conta de novo")
	check(not bool(gs.profile["owned"]["fb_basic"]["broken"]), "inteira")
	_advance(15 * 60)
	check(EcoGame.shop_jobs(gs).is_empty(), "fila vazia")
	check_eq(gs.destaque(), dest0, "caminhao completo de novo")
	gs.profile["systems"]["steering"] = 50.0
	check_eq(gs.system_repair_cost("steering"), 4000, "direcao 8.000 x 50%")
	_done()
	gs.new_profile()


# ---------------------------------------------------------------- pay shown = pay credited

func _truck(pos: int, cargo_sys: float, style_pts: int, overtakes: int) -> TruckSim:
	var t := TruckSim.new()
	t.systems["cargo"] = cargo_sys
	t.style_points = style_pts
	t.overtakes = overtakes
	t.finish_position = pos
	return t


func test_pay_shown_is_pay_credited() -> void:
	var gs: Node = _gs()
	_flags(["curva_preco", "estrelas", "combustivel"])
	_clock(T0)
	for case in [[1, 80.0, 150, 3, 25], [2, 60.0, 90, 0, 0], [1, 100.0, 300, 5, 0]]:
		gs.new_profile()
		for run in 3:                                  # 1st, 2nd and 3rd time on the same route today
			var t: TruckSim = _truck(int(case[0]), float(case[1]), int(case[2]), int(case[3]))
			var res: Dictionary = RaceRules.build_result(t, int(case[0]), 45000, 150.0, 240.0)
			StyleCombo.apply_to_result(res, int(case[4]))
			var ctx: Dictionary = EcoGame.race_ctx(gs, "freight", "kanto_2_viaduct", 45000)
			check_eq(int(ctx["runs_today"]), run, "cansaco conta as corridas do dia")
			EcoGame.settle(gs, res, ctx)
			var before: int = gs.money()
			gs.apply_race_result(res, "kanto_2_viaduct", t)
			var shown: int = ResultText.breakdown_total(ResultText.pay_breakdown(res))
			check_eq(shown, int(res["pay"]), "linhas da tela = pagamento %s/%d" % [str(case), run])
			check_eq(gs.money() - before, int(res["pay"]), "saldo sobe o que a tela mostra %s/%d" % [str(case), run])
	# only the level switch on: old payment + level line, still adds up
	_flags(["estrelas"])
	gs.new_profile()
	gs.profile["paint"] = "#d4af37"                    # some Destaque so the level is above 1
	var t2: TruckSim = _truck(1, 100.0, 120, 0)
	var r2: Dictionary = RaceRules.build_result(t2, 1, 30000, 150.0, 240.0)
	StyleCombo.apply_to_result(r2, 10)
	var ctx2: Dictionary = EcoGame.race_ctx(gs, "freight", "kanto_1_coast", 30000)
	ctx2["level"] = 3
	EcoGame.settle(gs, r2, ctx2)
	check_eq(int(r2.get("level_bonus", 0)), 3600, "nivel 3 = +12% de 30.000")
	var b2: int = gs.money()
	gs.apply_race_result(r2, "kanto_1_coast", t2)
	check_eq(ResultText.breakdown_total(ResultText.pay_breakdown(r2)), int(r2["pay"]), "linhas = pagamento (so estrelas)")
	check_eq(gs.money() - b2, int(r2["pay"]), "saldo = pagamento (so estrelas)")
	_done()
	gs.new_profile()


func test_stage_prize_half_and_shown_equals_credited() -> void:
	var gs: Node = _gs()
	_flags(["curva_preco"])
	_clock(T0)
	gs.new_profile()
	var stage: CampaignStageDef = gs.campaign().all_stages()[0]
	check_eq(EcoGame.stage_reward_money(stage.reward_money), stage.reward_money / 2, "premio x0,5")
	var t: TruckSim = _truck(1, 100.0, 0, 0)
	var res: Dictionary = RaceRules.build_result(t, 1, 67500, 150.0, 240.0)
	EcoGame.settle(gs, res, EcoGame.race_ctx(gs, "stage", String(stage.race_route_id()), 67500))
	var before: int = gs.money()
	gs.pending_stage = stage
	gs.apply_race_result(res, "", t)
	var rw: Dictionary = gs.apply_campaign_result(res)
	check_eq(int(rw["money"]), stage.reward_money / 2, "a tela do premio mostra a metade")
	check_eq(gs.money() - before, int(res["pay"]) + int(rw["money"]), "saldo = corrida + premio mostrados")
	var f03: CampaignStageDef = gs.campaign().stage("f03")
	if f03 != null:
		gs.profile["fame"] = 999
		var ref: Dictionary = gs.stage_refusal(f03)
		check(not bool(ref["ok"]), "f03 pede Destaque 80")
		check_eq(int(ref["min_destaque"]), 80, "Destaque minimo da fase")
	_done()
	gs.new_profile()


# ---------------------------------------------------------------- simulator x real races

## The simulator's formula (docs/economia/modelo.py, Jogador.race) with the approved numbers read from
## parametros.json, NOT from params.tres: if the game and the simulator disagree, this catches it.
func _sim_pay(res: Dictionary, route_idx: int, base: int, runs: int, wins: int, lvl: int, cen: Dictionary) -> int:
	var rd: Dictionary = cen["rendimento_decrescente"]
	var freight: int = int(float(base) * float(cen["multiplicador_frete"]))
	freight = int(float(freight) * maxf(float(rd["piso"]), 1.0 - float(rd["passo"]) * float(runs)))
	var nv: Dictionary = cen["nivel_caminhao"]
	freight = int(float(freight) * (1.0 + float(nv["ganho_por_nivel"]) * float(lvl - 1)))
	if wins < int(cen["bonus_diario"]["vitorias"]):
		freight = int(float(freight) * float(cen["bonus_diario"]["mult"]))
	var loss: float = float(res["cargo_loss"])
	if String(res["outcome"]) == "win":
		var fame: int = roundi(float(cen["fama_base_vitoria"][route_idx]) + float(res["destaque"]) * float(cen["fama_por_destaque"])
			+ float(res["overtakes"]) * float(cen["fama_por_ultrapassagem"]))
		var combo: int = mini(int(res.get("style_best", 0)) * int(cen["combo_iene_por_ponto"]), int(cen["combo_teto"]))
		return roundi(float(freight) * (1.0 - loss)) + roundi(float(freight) * float(cen["bonus_posicao_1"])) + fame * int(cen["fama_para_iene"]) + combo
	if String(res["outcome"]) == "timeout":   # T-436: the simulator has no timeouts (they are rare); the game pays timeout_pay
		return roundi(float(freight) * (1.0 - loss) * EconomyParams.current().timeout_pay)
	return roundi(float(freight) * (1.0 - loss) * float(cen["pagamento_derrota"]))


func _bot_race(route: RouteDef, seed_: int) -> Dictionary:
	var rv: RivalDef = RivalCatalog.find(String(route.rival_id))
	var track: Track = route.build_track()
	track.events = route.build_events(track, seed_)
	var sim := RaceSim.new(track, route.traffic, seed_)
	sim.deadline = route.deadline() + track.events.time_allowance()
	sim.freight = route.freight
	var drivers: Array[BotDriver] = []
	var mine: Array = ["fb_basic", "rb_basic", "hub_chrome", "visor_lamp_row", "grille_bars_led"]
	for i in 2:
		var g: Vector2 = StartGrid.slot(i, 2)
		sim.add_truck(g.x, g.y)
		var t: TruckSim = sim.trucks[i]
		t.is_bot = i != 0
		var parts: Array[Dictionary] = []
		for pid in (Array(rv.part_ids) if i == 1 else mine):
			var d: PartDef = load("res://data/parts/%s.tres" % String(pid)) as PartDef if ResourceLoader.exists("res://data/parts/%s.tres" % String(pid)) else null
			if d != null:
				parts.append(d.to_sim_part())
		t.set_loadout(parts)
		drivers.append(BotDriver.new(rv.difficulty if i == 1 else BotDriver.Difficulty.NORMAL, 100 + i, g.y, i == 1, i == 0))
	var combo := StyleCombo.new()
	combo.setup(2, route.tunnels, 1)
	while not sim.is_over() and sim.time < 420.0:
		for i in 2:
			sim.set_command(i, drivers[i].command_for(sim, i, RaceSim.FIXED_DT))
		sim.step()
		combo.step(sim, sim.drain_events())
		if sim.trucks[0].finish_position > 0 and sim.trucks[1].finish_position > 0:
			break
	var res: Dictionary = sim.result_for(0)
	StyleCombo.apply_to_result(res, combo.best_of(0))
	return res


func test_simulator_matches_real_bot_races_within_10pct() -> void:
	var path: String = ProjectSettings.globalize_path("res://").path_join(PARAMS_JSON)
	var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	check(j is Dictionary, "parametros.json lido")
	if not (j is Dictionary):
		return
	var cen: Dictionary = (j as Dictionary)["cenarios"]["proposta"]
	var p: EconomyParams = EconomyParams.current()
	var routes: Array[String] = ["kanto_1_coast", "kanto_2_viaduct", "kanto_3_mountain"]
	var game_sum: int = 0
	var sim_sum: int = 0
	var ctxs: Array = [[0, 0, 1], [1, 2, 2], [2, 5, 3]]   # (runs today, wins today, level): casual's day
	for k in routes.size():
		var route: RouteDef = load("res://data/routes/%s.tres" % routes[k]) as RouteDef
		var res: Dictionary = _bot_race(route, 7000 + k * 31)
		var c: Array = ctxs[k]
		var ref: int = _sim_pay(res, k, route.freight, int(c[0]), int(c[1]), int(c[2]), cen)
		var mine: Dictionary = res.duplicate(true)
		Economy.settle(mine, {"kind": "freight", "route_id": routes[k], "base_freight": route.freight,
			"runs_today": int(c[0]), "wins_today": int(c[1]), "level": int(c[2])}, p)
		print("T434_SIM %s %s carga=%.2f dest=%d ult=%d combo=%d jogo=%d simulador=%d" % [routes[k], String(res["outcome"]),
			float(res["cargo_loss"]), int(res["destaque"]), int(res["overtakes"]), int(res.get("style_best", 0)), int(mine["pay"]), ref])
		check(absf(float(int(mine["pay"]) - ref)) <= 0.10 * maxf(float(ref), 1.0),
			"%s: jogo %d x simulador %d (ate 10%%)" % [routes[k], int(mine["pay"]), ref])
		game_sum += int(mine["pay"])
		sim_sum += ref
	check(absf(float(game_sum - sim_sum)) <= 0.10 * float(maxi(sim_sum, 1)), "soma: jogo %d x simulador %d" % [game_sum, sim_sum])
