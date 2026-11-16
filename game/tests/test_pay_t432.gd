extends TestCase
## T-432 (bug do pagamento 66.520 x 54.720): o valor mostrado na vitoria e o dinheiro que entra no saldo sao o MESMO
## numero, e as linhas do Financeiro somam esse numero.
##  - a tela de demonstracao (`--demo=result`, a do print do Marco) calcula tudo pela regra real (sem total escrito a mao);
##  - corrida de verdade: build_result + combo -> o saldo sobe exatamente `pay` (o que a tela mostra);
##  - etapa da Campanha: o premio da 1a vitoria entra a parte (pay + reward_money), so uma vez.

const IN_TREE := true


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _won_truck(cargo_sys: float, penalty: float, style_pts: int, overtakes: int) -> TruckSim:
	var t := TruckSim.new()
	t.systems["cargo"] = cargo_sys
	t.cargo_penalty = penalty
	t.style_points = style_pts
	t.overtakes = overtakes
	t.finish_position = 1
	return t


func test_demo_result_follows_the_real_rule() -> void:
	var res: Dictionary = ResultDemo.make("result")
	var freight: int = int(res["freight"])
	check_eq(int(res["position_bonus"]), RaceRules.position_bonus(freight, 1), "bonus de posicao do 1o lugar (50%)")
	check_eq(int(res["cargo_loss_yen"]), roundi(float(freight) * float(res["cargo_loss"])), "perda da carga")
	var expected: int = freight - int(res["cargo_loss_yen"]) + int(res["position_bonus"]) + int(res["fame"]) * RaceRules.FAME_TO_YEN
	check_eq(int(res["pay"]), expected, "pagamento = frete - perda + posicao + Fama x 50")
	check_eq(int(res["pay"]), 75020, "48.000 - 2.880 + 24.000 + 5.900")
	check(int(res["pay"]) != 66520, "o total antigo escrito a mao sumiu")
	check_eq(ResultText.breakdown_total(ResultText.pay_breakdown(res)), int(res["pay"]), "linhas somam o total")
	for kind in ["result_first", "result_wreck", "result_long"]:
		var r2: Dictionary = ResultDemo.make(kind)
		check_eq(ResultText.breakdown_total(ResultText.pay_breakdown(r2)), int(r2["pay"]), "linhas somam o total (%s)" % kind)


func test_balance_goes_up_by_the_shown_pay() -> void:
	var gs: Node = _gs()
	for combo in [0, 12, 80]:
		gs.new_profile()
		var before: int = gs.money()
		var t: TruckSim = _won_truck(85.0, 0.03, 20, 3)
		var res: Dictionary = RaceRules.build_result(t, 1, 48000, 150.0, 240.0)
		StyleCombo.apply_to_result(res, combo)
		StyleCombo.apply_to_result(res, combo)           # a cena pode chamar duas vezes: nao soma de novo
		var shown: int = ResultText.breakdown_total(ResultText.pay_breakdown(res))
		check_eq(shown, int(res["pay"]), "tela = pay (combo %d)" % combo)
		gs.apply_race_result(res, "", t)
		check_eq(gs.money() - before, int(res["pay"]), "saldo sobe o que a tela mostra (combo %d)" % combo)


func test_stage_reward_is_paid_apart_and_once() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	var stage: CampaignStageDef = gs.campaign().all_stages()[0]
	var before: int = gs.money()
	var t: TruckSim = _won_truck(100.0, 0.0, 0, 0)
	var res: Dictionary = RaceRules.build_result(t, 1, 30000, 150.0, 240.0)
	gs.pending_stage = stage
	gs.apply_race_result(res, "", t)
	var rw: Dictionary = gs.apply_campaign_result(res)
	check(bool(rw.get("first", false)), "primeira vitoria")
	check_eq(gs.money() - before, int(res["pay"]) + stage.reward_money, "saldo = pagamento + premio da etapa")
	var mid: int = gs.money()
	var t2: TruckSim = _won_truck(100.0, 0.0, 0, 0)
	var res2: Dictionary = RaceRules.build_result(t2, 1, 30000, 149.0, 240.0)
	gs.pending_stage = stage
	gs.apply_race_result(res2, "", t2)
	gs.apply_campaign_result(res2)
	check_eq(gs.money() - mid, int(res2["pay"]), "revanche: so o pagamento da corrida")
