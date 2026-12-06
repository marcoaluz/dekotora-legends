extends TestCase
## T-434: the economy module (scripts/economy/) as pure functions: parameters, prices, payment (lines = pay), fuel,
## clock guard and repair queue. The GameState side (save, migration, real races) is in test_economy_game_t434.gd.

const PARAMS_JSON := "../docs/economia/parametros.json"


func _p() -> EconomyParams:
	return EconomyParams.current()


func _proposal() -> Dictionary:
	var path: String = ProjectSettings.globalize_path("res://").path_join(PARAMS_JSON)
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return ((v as Dictionary)["cenarios"] as Dictionary)["proposta"] if v is Dictionary else {}


## T-621 (PROMPT 32 Parte 2, etapa 3): the race switches were turned on; every other one stays off.
const ON_BY_DEFAULT: Array[String] = ["ritmo_disputa", "rivais_adaptativos", "chefes_personalidade", "dificuldade_ajustavel",
		"corrida_cinematica", "corrida_intensa"]


func test_flags_load_and_are_all_off() -> void:
	var f: EconomyFlags = load(EconomyFlags.PATH) as EconomyFlags
	check(f != null, "flags.tres carrega")
	for n in EconomyFlags.NAMES:
		var race: bool = n in ON_BY_DEFAULT                     # T-621: the 6 race switches are ON in flags.tres
		check(bool(f.get(n)) == race, "interruptor %s %s por padrao" % [n, "ligado" if race else "desligado"])
		var forced: bool = EconomyFlags.base_override != null and bool(EconomyFlags.base_override.get(n))   # T-600: --eco-base=
		check(EconomyFlags.is_on(n) == race or forced, "nos testes, %s como no flags.tres" % n)
	EconomyFlags.use_for_tests(EconomyFlags.all_on())
	check(EconomyFlags.is_on("combustivel"), "use_for_tests liga")
	EconomyFlags.reset_cache()
	check(not EconomyFlags.is_on("combustivel"), "reset volta ao flags.tres")


func test_params_match_the_approved_proposal() -> void:
	var p: EconomyParams = _p()
	var j: Dictionary = _proposal()
	check(not j.is_empty(), "parametros.json lido")
	if j.is_empty():
		return
	check_eq(p.start_money, int(j["dinheiro_inicial"]), "dinheiro inicial")
	check_near(p.freight_mult, float(j["multiplicador_frete"]), 1e-6, "frete x0,3")
	check_near(p.position_bonus_win, float(j["bonus_posicao_1"]), 1e-6, "bonus 1o lugar")
	check_near(p.fame_per_destaque, float(j["fama_por_destaque"]), 1e-6, "Fama por Destaque")
	check_eq([int(p.fame_base_win["kanto_1_coast"]), int(p.fame_base_win["kanto_2_viaduct"]), int(p.fame_base_win["kanto_3_mountain"])],
		[int(j["fama_base_vitoria"][0]), int(j["fama_base_vitoria"][1]), int(j["fama_base_vitoria"][2])], "Fama base 6/9/12")
	check_eq(p.fame_loss, int(j["fama_derrota"]), "Fama da derrota")
	check_eq(p.fame_to_yen, int(j["fama_para_iene"]), "Fama -> iene")
	check_near(p.loss_pay, float(j["pagamento_derrota"]), 1e-6, "derrota paga 25%")
	check_eq(p.combo_yen_per_point, int(j["combo_iene_por_ponto"]), "combo por ponto")
	check_eq(p.combo_max, int(j["combo_teto"]), "teto do combo")
	check_near(p.stage_reward_mult, float(j["multiplicador_premio_etapa"]), 1e-6, "premio da etapa")
	check_near(p.repair_paid_factor, float(j["reparo_fator"]), 1e-6, "reparo pago")
	check_near(p.repaint_paid_factor, float(j["repintura_fator"]), 1e-6, "repintura")
	check_eq(int(p.system_repair_price["engine"]), int(j["reparo_sistema"]["engine"]), "motor")
	check_eq(int(p.system_repair_price["steering"]), int(j["reparo_sistema"]["steering"]), "direcao")
	check_near(p.road_repair_free_to, float(j["reparo_estrada_gratis_ate"]), 1e-6, "reparo de estrada")
	for r in ["comum", "incomum", "rara", "lendaria"]:
		check_near(float(p.repair_minutes[r]), float(j["tempo_reparo_min"][r]), 1e-6, "tempo %s" % r)
		check_near(float(p.price_mult_rarity[r]), float(j["preco_mult_raridade"][r]), 1e-6, "preco %s" % r)
	check_eq(p.fuel_tank, int(j["combustivel"]["tanque"]), "tanque 6")
	check_near(p.fuel_recharge_min, float(j["combustivel"]["recarga_min"]), 1e-6, "recarga 60 min")
	check_eq(p.quick_freight, int(j["combustivel"]["treino_frete"]), "corrida rapida 1.500")
	check_near(p.repeat_step, float(j["rendimento_decrescente"]["passo"]), 1e-6, "passo do cansaco")
	check_near(p.repeat_floor, float(j["rendimento_decrescente"]["piso"]), 1e-6, "piso do cansaco")
	check_eq(p.daily_bonus_wins, int(j["bonus_diario"]["vitorias"]), "bonus do dia: vitorias")
	check_near(p.daily_bonus_mult, float(j["bonus_diario"]["mult"]), 1e-6, "bonus do dia: x")
	check_eq(p.level_destaque_step, int(j["nivel_caminhao"]["destaque_por_nivel"]), "nivel: Destaque por nivel")
	check_near(p.level_gain, float(j["nivel_caminhao"]["ganho_por_nivel"]), 1e-6, "nivel: ganho")
	check_eq(p.level_max, int(j["nivel_caminhao"]["nivel_max"]), "nivel maximo")
	check_near(p.price_mult_mech, float(j["preco_mult_mecanica"]), 1e-6, "mecanica")
	check_near(p.price_mult_body, float(j["preco_mult_modelos"]), 1e-6, "modelos")
	for k in (j["destaque_minimo_etapas"] as Dictionary):
		check_eq(int(p.stage_min_destaque.get(k, -1)), int(j["destaque_minimo_etapas"][k]), "Destaque minimo %s" % k)


## The old numbers kept in params_atual.tres are really the ones the old code uses (to go back).
func test_old_params_are_the_game_of_before() -> void:
	var o: EconomyParams = EconomyParams.old()
	check_eq(o.fame_to_yen, RaceRules.FAME_TO_YEN, "Fama x 50")
	check_near(o.position_bonus_win, RaceRules.POSITION_BONUS[0], 1e-6, "+50%")
	check_eq(o.combo_yen_per_point, StyleCombo.BONUS_PER_POINT, "combo 120")
	check_eq(o.combo_max, StyleCombo.BONUS_MAX, "combo 6.000")
	check_eq(o.quick_freight, 25000, "corrida rapida 25.000")
	check_eq(o.start_money, 50000, "dinheiro inicial 50.000")
	check_near(o.repair_paid_factor, 0.5, 1e-6, "reparo 0,5")


func test_price_curve() -> void:
	var p: EconomyParams = _p()
	check_eq(Economy.part_price(56000, "lendaria", p), 616000, "deck_painted_wings lendaria x11")
	check_eq(Economy.part_price(26000, "raro", p), 208000, "fender_checker_led ('raro') x8")
	check_eq(Economy.part_price(9000, "comum", p), 18000, "comum x2")
	check_eq(Economy.part_price(16000, "incomum", p), 72000, "incomum x4,5")
	check_eq(Economy.part_price(3000, "", p), 6000, "classica barata = comum")
	check_eq(Economy.part_price(28000, "", p), 126000, "classica cara = incomum")
	check_eq(Economy.mech_price(150000, p), 600000, "V8 x4")
	check_eq(Economy.body_price(200000, p), 600000, "bau rosa x3")
	check_eq(Economy.sell_value(18000, p), 9000, "revenda 50% do pago")


func _won(dest: int, overtakes: int, loss: float, best: int, outcome: String = "win") -> Dictionary:
	return {"outcome": outcome, "position": 1 if outcome == "win" else 2, "cargo_loss": loss, "destaque": dest,
		"overtakes": overtakes, "style_best": best, "freight": 0, "pay": 0, "fame": 0}


func test_settle_win_matches_the_doc_example() -> void:
	# ECONOMIA.md 4.1: Costa, 1a vitoria do dia, contrato de 1,1x (33.000 hoje -> 9.900), carga -16%, Fama ~25, combo ~10
	var res: Dictionary = _won(190, 0, 0.16, 10)
	Economy.settle(res, {"kind": "freight", "route_id": "kanto_1_coast", "base_freight": 33000, "runs_today": 0,
		"wins_today": 0, "level": 1}, _p())
	check_eq(int(res["freight"]), 17325, "9.900 x 1,75")
	check_eq(int(res["fame"]), 25, "6 + 190 x 0,1")
	check_eq(int(res["pay"]), 14553 + 3465 + 500 + 600, "~19.000")
	check_eq(Economy.lines_total(res["eco_lines"]), int(res["pay"]), "linhas = pagamento")
	check_eq(int(res["eco_lost_yen"]), int(res["cargo_loss_yen"]), "gancho: o que a carga estragada custou")


func test_settle_loss_timeout_quick_repeat_level() -> void:
	var p: EconomyParams = _p()
	var lose: Dictionary = _won(100, 2, 0.1, 30, "lose_rival")
	Economy.settle(lose, {"kind": "freight", "route_id": "kanto_3_mountain", "base_freight": 67500, "runs_today": 0,
		"wins_today": 4, "level": 1}, p)
	check_eq(int(lose["freight"]), 20250, "Montanha x0,3, sem bonus do dia (ja 4 vitorias)")
	check_eq(int(lose["pay"]), roundi(20250.0 * 0.9 * 0.25), "derrota paga 25% do entregue")
	check_eq(int(lose["fame"]), 2, "Fama da derrota")
	check_eq(int(lose["style_bonus"]), 0, "combo so na vitoria")
	check_eq(Economy.lines_total(lose["eco_lines"]), int(lose["pay"]), "linhas da derrota = pagamento")
	var to: Dictionary = _won(100, 0, 0.0, 0, "timeout")
	Economy.settle(to, {"kind": "freight", "route_id": "kanto_1_coast", "base_freight": 30000, "wins_today": 4}, p)
	check_eq(int(to["pay"]), 0, "prazo estourado nao paga")
	check_eq(Economy.lines_total(to["eco_lines"]), 0, "linhas do prazo = 0")
	var q: Dictionary = _won(300, 5, 0.0, 200)
	Economy.settle(q, {"kind": "quick", "route_id": "kanto_1_coast", "base_freight": 25000, "wins_today": 0, "level": 6}, p)
	check_eq(int(q["freight"]), 1500, "corrida rapida 1.500, sem nivel nem bonus do dia")
	check_eq(int(q["fame"]), 2, "corrida rapida: Fama no maximo 2")
	check_eq(Economy.lines_total(q["eco_lines"]), int(q["pay"]), "linhas da rapida = pagamento")
	var pays: Array[int] = []
	for runs in 5:
		var r: Dictionary = _won(0, 0, 0.0, 0)
		Economy.settle(r, {"kind": "freight", "route_id": "kanto_1_coast", "base_freight": 30000, "runs_today": runs,
			"wins_today": 9, "level": 1}, p)
		pays.append(int(r["freight"]))
		check_eq(Economy.lines_total(r["eco_lines"]), int(r["pay"]), "linhas com cansaco = pagamento")
	check_eq(pays, [9000, 6750, 4500, 2250, 2250] as Array[int], "100/75/50/25/25%")
	var lv: Dictionary = _won(0, 0, 0.0, 0)
	Economy.settle(lv, {"kind": "stage", "route_id": "kanto_1_coast", "base_freight": 30000, "runs_today": 3,
		"wins_today": 9, "level": 4}, p)
	check_eq(int(lv["freight"]), int(9000.0 * 1.18), "nivel 4 = +18%; etapa nao cansa")
	check_eq(Economy.truck_level(0, p), 1, "nivel 1")
	check_eq(Economy.truck_level(130, p), 4, "Destaque 130 = nivel 4")
	check_eq(Economy.truck_level(999, p), 6, "teto 6")
	check_eq(Economy.level_missing(130, p), 30, "faltam 30 para o 5")


func test_fuel_tank_and_refill() -> void:
	var p: EconomyParams = _p()
	var st: Dictionary = {"full_at": 0}
	var t: int = 1_800_000_000
	check_eq(FuelTank.amount(st, t, p), 6, "cheio")
	for i in 6:
		check(FuelTank.spend(st, t, p), "gasta %d" % i)
	check_eq(FuelTank.amount(st, t, p), 0, "vazio")
	check(not FuelTank.spend(st, t, p), "vazio nao gasta")
	check_eq(FuelTank.seconds_to_next(st, t, p), 3600, "proxima em 60 min")
	check_eq(FuelTank.amount(st, t + 48 * 60, p), 0, "48 min depois ainda vazio")
	check_eq(FuelTank.seconds_to_next(st, t + 48 * 60, p), 12 * 60, "volta em 12 min")
	check_eq(FuelTank.amount(st, t + 3600, p), 1, "1 h depois: 1")
	check_eq(FuelTank.amount(st, t + 6 * 3600, p), 6, "6 h: cheio")
	check_eq(FuelTank.amount(st, t + 100 * 3600, p), 6, "nunca passa do tanque")


func test_clock_back_gives_no_free_fuel() -> void:
	var p: EconomyParams = _p()
	ClockGuard.reset_session()
	var clock: Dictionary = {}
	var st: Dictionary = {"full_at": 0}
	var t0: int = 1_800_000_000
	var now: int = ClockGuard.observe(clock, t0, 1000, 120)
	for i in 6:
		FuelTank.spend(st, now, p)
	# game open: clock put back 1 day, then 1 min later forward to the real time
	now = ClockGuard.observe(clock, t0 - 86400, 2000, 120)
	check(now >= t0 and now <= t0 + 2, "relogio para tras: o tempo efetivo nao volta (%d)" % (now - t0))
	check_eq(int(clock.get("back", 0)), 1, "save marcado (voltou)")
	check_eq(FuelTank.amount(st, now, p), 0, "sem combustivel de graca")
	now = ClockGuard.observe(clock, t0 + 60, 61000, 120)
	check_eq(now, t0 + 60, "1 min de verdade depois")
	check_eq(int(clock.get("jump", 0)), 0, "voltar ao certo nao e pulo")
	# game open: 10 h forward -> not counted
	now = ClockGuard.observe(clock, t0 + 60 + 36000, 62000, 120)
	check_eq(int(clock.get("jump", 0)), 1, "save marcado (pulou)")
	check_eq(now, t0 + 61, "pulo com o jogo aberto nao conta")
	check_eq(FuelTank.amount(st, now, p), 0, "pulo nao enche o tanque")
	# game closed with the clock still 10 h ahead, opened 2 h later (real): only the 2 real hours count
	ClockGuard.reset_session()
	now = ClockGuard.observe(clock, t0 + 61 + 36000 + 7200, 500, 120)
	check(absi(now - (t0 + 61 + 7200)) <= 2, "abriu de novo: so o tempo real, o pulo fica guardado (%d)" % (now - t0))
	check_eq(FuelTank.amount(st, now, p), 2, "2 h = 2 de combustivel")
	# clock fixed while closed (back to the real time) and opened 1 h later: the kept skew is given back, nothing lost
	ClockGuard.reset_session()
	now = ClockGuard.observe(clock, t0 + 61 + 7200 + 3600, 500, 120)
	check_eq(now, t0 + 61 + 7200 + 3600, "acertou o relogio: tempo certo, nada perdido")
	check_eq(int(clock.get("skew", -1)), 0, "acertou o relogio: sem atraso guardado")
	check_eq(int(clock.get("back", 0)), 1, "acertar o relogio nao marca de novo")
	# clock put back 1 day while closed: frozen, marked, no fuel from it
	ClockGuard.reset_session()
	var before: int = FuelTank.amount(st, now, p)
	var now2: int = ClockGuard.observe(clock, now - 86400, 500, 120)
	check_eq(now2, now, "fechado e voltou 1 dia: congela")
	check_eq(int(clock.get("back", 0)), 2, "marcado de novo")
	check_eq(FuelTank.amount(st, now2, p), before, "nenhum combustivel a mais")
	check(ClockGuard.flagged(clock), "save com aviso de relogio")
	ClockGuard.reset_session()


func test_repair_queue_runs_one_after_the_other() -> void:
	var owned: Dictionary = {"a": {"dur": 0.0, "broken": true, "scratch": 0.0}, "b": {"dur": 5.0, "broken": false, "scratch": 0.0}}
	var t: int = 1_800_000_000
	var ra: int = RepairQueue.enqueue(owned, "a", 30.0, 10.0, t)
	var rb: int = RepairQueue.enqueue(owned, "b", 60.0, 10.0, t)
	check_eq(ra, t + 1800, "a fica pronta em 30 min")
	check_eq(rb, t + 1800 + 3600, "b entra na fila depois de a")
	check(RepairQueue.in_shop(owned["a"], t + 10), "a na oficina")
	check_eq(float(owned["a"]["dur"]), 10.0, "durabilidade cheia ao voltar")
	check_eq(RepairQueue.jobs(owned, t).size(), 2, "2 servicos")
	RepairQueue.finish_now(owned, "a", t + 600)
	check(not RepairQueue.in_shop(owned["a"], t + 600), "gancho: a pronta agora")
	check_eq(int(owned["b"]["ready_at"]), rb - 1200, "b anda na fila o tempo economizado")
	check_eq(RepairQueue.collect(owned, rb + 1), ["b"] as Array[String], "b voltou")
	var p: EconomyParams = _p()
	check_eq(Economy.repair_minutes("lendaria", 50000, 1.0, p), 240.0, "lendaria quebrada 4 h")
	check_eq(Economy.repair_minutes("rara", 30000, 0.5, p), 60.0, "rara amassada pela metade: 1 h")
	check_eq(Economy.repair_minutes("comum", 9000, 0.01, p), 5.0, "amassadinho: minimo 5 min")
	check_eq(Economy.repair_paid_cost(208000, 1.0, false, p), 62400, "pagar agora 30%")
	check_eq(Economy.system_repair_cost("engine", 50.0, p), 6000, "motor 12.000 x 50%")
	check_eq(Economy.road_repair(20.0, p), 60.0, "reparo de estrada ate 60%")


func test_hooks_are_stubs() -> void:
	for use in AdProvider.USES:
		check(not AdProvider.available(use), "anuncio indisponivel: " + use)
		check(not bool(AdProvider.request(use)["ok"]), "anuncio nao concede nada: " + use)
		check(not bool(GemProvider.spend(use)["ok"]), "gemas nao concedem nada: " + use)
	check_eq(GemProvider.balance(), 0, "sem gemas")
