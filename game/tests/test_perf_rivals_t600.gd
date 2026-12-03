extends TestCase
## T-600 item 5 in the REAL race scene (race3d.tscn): with the workshop on, the campaign boss gets the level of
## RivalPerf (player level - 1 inside the stage band; no more engine copy +10%) and the quick race / freight rivals get
## player level - 1 (min 1). Switch off = the boss copies the player's engine + power_bonus, exactly as before.

const IN_TREE := true


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func _flags(on: bool) -> void:
	var f := EconomyFlags.new()
	f.progressao_desempenho = on
	EconomyFlags.use_for_tests(f)


func _race(gs: Node, stage: CampaignStageDef) -> Node:
	gs.pending_contract = {}
	gs.pending_stage = stage
	gs.pending_route = stage.route() if stage != null else null
	var race: Node = (load("res://scenes/race/race3d.tscn") as PackedScene).instantiate()
	_root().add_child(race)
	return race


func _end(gs: Node, race: Node) -> void:
	race.queue_free()
	_root().remove_child(race)
	gs.pending_stage = null
	gs.pending_route = null
	gs.new_profile()


func _torque(lv: int) -> float:
	var id: String = PerfCatalog.level_def("engine", lv).engine_id
	return (load("res://data/engines/%s.tres" % id) as EngineDef).max_torque_nm


func test_quick_race_rivals_follow_the_player() -> void:
	_flags(true)
	var gs: Node = _root().get_node("GameState")
	gs.new_profile()
	PerfProfile.set_level(gs.profile, "engine", 4)
	for c in ["tires", "turbo", "brakes", "suspension", "chassis"]:
		PerfProfile.set_level(gs.profile, c, 4)
	var race: Node = _race(gs, null)
	var sim: RaceSim = race.sim
	check_near(sim.trucks[0].engine.max_torque, _torque(4), 0.01, "jogador corre com Motor N4")
	for i in range(1, sim.trucks.size()):
		check_near(sim.trucks[i].engine.max_torque, _torque(3), 0.01, "rival %d = jogador - 1 (N3)" % i)
		check_near(sim.trucks[i].grip_mult, PerfCatalog.level_def("tires", 3).grip_mult, 0.0001, "rival %d com Pneus N3" % i)
	_end(gs, race)
	EconomyFlags.use_for_tests(null)


func test_campaign_boss_band_and_old_rule_when_off() -> void:
	var gs: Node = _root().get_node("GameState")
	var st: CampaignStageDef = CampaignDef.main().stage("f01")
	var settings: Node = _root().get_node("Settings")
	var diff_was: int = int(settings.get("boss_difficulty"))
	settings.set("boss_difficulty", 1)
	_flags(true)
	gs.new_profile()
	for c in PerfCatalog.categories():
		PerfProfile.set_level(gs.profile, c, 5)
	var race: Node = _race(gs, st)
	var boss: TruckSim = race.sim.trucks[1]
	check_near(boss.engine.max_torque, _torque(2), 0.01, "fase 1, jogador N5: chefe no teto da faixa (N2), sem copiar o V8")
	check_near(boss.brake_mult, PerfCatalog.level_def("brakes", 2).brake_mult, 0.0001, "chefe com Freios N2")
	_end(gs, race)
	_flags(false)
	gs.new_profile()
	var race2: Node = _race(gs, st)
	var bonus: float = float(BossTuning.current().params(1)["power_bonus"])
	check_near(race2.sim.trucks[1].engine.max_torque, 1400.0 * (1.0 + bonus), 0.5, "desligado: regra de antes (motor do jogador +10%)")
	_end(gs, race2)
	settings.set("boss_difficulty", diff_was)
	EconomyFlags.use_for_tests(null)
