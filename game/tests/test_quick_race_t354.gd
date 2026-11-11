extends TestCase
## T-354 etapa 2 (decisoes do Marco): CORRIDA RAPIDA com trecho e clima (sem recorde, sem encontro, paga como antes);
## recordes guardam o comprimento do trecho (os dos trechos curtos ficam escondidos, sem apagar); frete e premio de
## etapa +50% nos trechos mais longos.

const IN_TREE := true


func _gs() -> Node:
	return Engine.get_main_loop().root.get_node("GameState")


func _len(id: String) -> float:
	return RaceRecord.route_length(id)


# ---------------------------------------------------------------- recordes

func test_old_record_is_hidden_not_deleted() -> void:
	var rid := "kanto_1_coast"
	var old: Dictionary = {"won": true, "best_time": 125.4, "best_position": 1}   # save de antes da T-354
	check(not RaceRecord.same_stretch(old, rid), "recorde sem comprimento = trecho antigo")
	check_eq(RaceRecord.best_time(old, rid), -1.0, "recorde antigo escondido")
	check_eq(RaceRecord.shown(old, rid, "--"), "--", "diario mostra sem recorde")
	check(RaceRecord.improves(old, rid, 240.0), "a 1a vitoria no trecho novo vira recorde")
	RaceRecord.store(old, rid, 240.0)
	check_near(float(old["best_time"]), 240.0, 0.001, "recorde novo")
	check_near(float(old[RaceRecord.LEN_KEY]), _len(rid), 0.01, "recorde novo leva o comprimento")
	check_near(float((old[RaceRecord.OLD_KEY] as Dictionary)["time"]), 125.4, 0.001, "o antigo continua guardado")
	check_near(RaceRecord.best_time(old, rid), 240.0, 0.001, "recorde novo aparece")
	check(not RaceRecord.improves(old, rid, 241.0), "mais lento nao melhora")
	RaceRecord.store(old, rid, 230.0)
	check_near(float((old[RaceRecord.OLD_KEY] as Dictionary)["time"]), 125.4, 0.001, "old_best nao e sobrescrito")
	check_eq(old["won"], true, "vitoria e posicao intactas")


func test_wrong_length_is_hidden_too() -> void:
	var rec: Dictionary = {"best_time": 200.0, RaceRecord.LEN_KEY: 3000.0}
	check_eq(RaceRecord.best_time(rec, "kanto_1_coast"), -1.0, "outro comprimento = escondido")
	rec[RaceRecord.LEN_KEY] = _len("kanto_1_coast")
	check_near(RaceRecord.best_time(rec, "kanto_1_coast"), 200.0, 0.001, "mesmo comprimento = vale")
	check_near(RaceRecord.best_time({"best_time": 50.0}, ""), 50.0, 0.001, "rota desconhecida: como antes")


func test_route_win_writes_the_length() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	(gs.profile["routes_done"] as Dictionary)["kanto_2_viaduct"] = {"won": true, "best_time": 118.0, "best_position": 1}
	var t := TruckSim.new()
	gs.apply_race_result({"position": 1, "time": 301.5, "outcome": "win", "pay": 0, "fame": 0, "cargo": 1.0}, "kanto_2_viaduct", t)
	var rec: Dictionary = (gs.profile["routes_done"] as Dictionary)["kanto_2_viaduct"]
	check_near(float(rec["best_time"]), 301.5, 0.001, "recorde do trecho novo")
	check_near(float(rec[RaceRecord.LEN_KEY]), _len("kanto_2_viaduct"), 0.01, "com comprimento")
	check_near(float((rec[RaceRecord.OLD_KEY] as Dictionary)["time"]), 118.0, 0.001, "antigo guardado")
	gs.new_profile()


func test_campaign_record_writes_the_length() -> void:
	var p: Dictionary = {}
	var st: CampaignStageDef = load("res://data/campaign/ch1_s3_mountain.tres") as CampaignStageDef
	CampaignProgress.record(p, st, {"outcome": "win", "position": 1, "time": 212.0})
	var rec: Dictionary = CampaignProgress.stats(p, String(st.id))
	check_near(float(rec["best_time"]), 212.0, 0.001, "tempo da etapa")
	check_near(float(rec[RaceRecord.LEN_KEY]), _len("kanto_3_mountain"), 0.01, "comprimento da etapa")
	var old: Dictionary = {"campaign": {"stages": {String(st.id): {"won": true, "best_time": 140.0}}, "rewarded": {String(st.id): true}}}
	check_eq(RaceRecord.best_time(CampaignProgress.stats(old, String(st.id)), "kanto_3_mountain"), -1.0, "etapa antiga escondida")
	CampaignProgress.record(old, st, {"outcome": "win", "position": 1, "time": 215.0})
	var r2: Dictionary = CampaignProgress.stats(old, String(st.id))
	check_near(float(r2["best_time"]), 215.0, 0.001, "1a vitoria no trecho novo vira o recorde")
	check_near(float((r2[RaceRecord.OLD_KEY] as Dictionary)["time"]), 140.0, 0.001, "antigo guardado")


# ---------------------------------------------------------------- pagamento

func test_pay_up_fifty_percent() -> void:
	var want: Dictionary = {"kanto_1_coast": 30000, "kanto_2_viaduct": 45000, "kanto_3_mountain": 67500}
	for id in want:
		check_eq((load("res://data/routes/%s.tres" % id) as RouteDef).freight, int(want[id]), "%s: frete +50%%" % id)
	var stages: Dictionary = {"ch1_s1_coast": 12000, "ch1_s2_viaduct": 18000, "ch1_s3_mountain": 24000, "ch1_boss_ryu": 60000}
	for id in stages:
		check_eq((load("res://data/campaign/%s.tres" % id) as CampaignStageDef).reward_money, int(stages[id]), "%s: premio +50%%" % id)
	var fame: Dictionary = {"ch1_s1_coast": 5, "ch1_s2_viaduct": 8, "ch1_s3_mountain": 10, "ch1_boss_ryu": 25}
	for id in fame:
		check_eq((load("res://data/campaign/%s.tres" % id) as CampaignStageDef).reward_fame, int(fame[id]), "%s: Fama igual (desbloqueio no mesmo ritmo)" % id)


# ---------------------------------------------------------------- corrida rapida

func test_picker_lists_only_unlocked_stretches() -> void:
	var gs: Node = _gs()
	var s: Node = Engine.get_main_loop().root.get_node("Settings")
	var keep: bool = s.dev_unlock
	s.dev_unlock = false
	gs.new_profile()
	gs.profile["fame"] = 0
	check_eq(QuickRacePicker.available_routes(gs), ["test", "kanto_1_coast"] as Array[String], "Fama 0: treino + Litoral")
	gs.profile["fame"] = 999
	check_eq(QuickRacePicker.available_routes(gs).size(), 4, "Fama alta: treino + 3 trechos")
	s.dev_unlock = keep
	gs.new_profile()


func test_picker_screen_prepares_the_quick_race() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	gs.profile["fame"] = 999
	var qp := QuickRacePicker.new()
	Engine.get_main_loop().root.add_child(qp)
	check_eq((qp.ui["route_keys"] as Array).size(), qp.routes.size(), "uma tecla por trecho")
	check_eq((qp.ui["climate_keys"] as Array).size(), 5, "horario do trecho + 4 climas")
	((qp.ui["route_keys"] as Array)[3] as Button).get_meta("pick").call()
	((qp.ui["climate_keys"] as Array)[2] as Button).get_meta("pick").call()
	var fired: Array = [false]
	qp.race_pressed.connect(func() -> void: fired[0] = true)
	qp.press_go()
	check(fired[0], "CORRER avisa o menu")
	check_eq(String((gs.pending_route as RouteDef).id), qp.routes[3], "trecho escolhido")
	check_eq(gs.pending_climate, "night_rain", "clima escolhido")
	check(gs.pending_quick, "marcada como corrida rapida")
	check(gs.pending_stage == null and gs.pending_contract.is_empty() and gs.rival_test.is_empty(), "sem etapa, frete nem teste")
	qp.free()
	QuickRacePicker.prepare(gs, QuickRacePicker.TEST, "")
	check(gs.pending_route == null, "treino = pista de sempre")
	gs.accept_contract({"route": "kanto_1_coast", "reward": 1000})
	check(not gs.pending_quick and gs.pending_climate == "", "frete desliga a corrida rapida")
	gs.pending_contract = {}
	gs.pending_route = null
	gs.new_profile()


func test_quick_race_on_a_stretch_has_no_rival_no_deadline_and_old_pay() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	QuickRacePicker.prepare(gs, "kanto_3_mountain", "dusk")
	var race: Node = (load("res://scenes/race/race3d.tscn") as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(race)
	check(race._quick(), "modo corrida rapida")
	check(race._route_rival() == null, "sem rival (nem encontro)")
	check_eq(race.sim.trucks.size(), 4, "1 + 3 bots, como antes")
	check_eq(race.sim.freight, race.QUICK_FREIGHT, "frete de sempre")
	check_eq(race.sim.deadline, 0.0, "sem prazo")
	check_eq(race.tod.id, &"dusk", "clima escolhido")
	check_eq(String(race.route.id), "kanto_3_mountain", "no trecho escolhido")
	race.free()
	gs.pending_quick = false
	gs.pending_route = null
	gs.pending_climate = ""
	gs.new_profile()
