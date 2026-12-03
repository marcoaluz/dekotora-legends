extends TestCase
## T-594 (Marco: "retira o delay de quando faz ultrapassagem"): passing the route rival / boss in the REAL race scene
## must not hold the race. Before, the "pausa dramática" froze the ticks for 0.2 s and ran at 0.3x for 0.35 s more
## (the race lost 0.53 s on the wall clock at every pass). Now the ticks keep the pace of the clock, the "ULTRAPASSAGEM"
## banner and the camera punch come on the same frame, and the rules stay: the overtake counts (Fama) and the combo
## gets the boss points.

const IN_TREE := true


func _race(route_id: String) -> Node:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.new_profile()
	gs.pending_route = load("res://data/routes/%s.tres" % route_id) as RouteDef
	gs.pending_contract = {}
	var scene: Node = (load("res://scenes/race/race3d.tscn") as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(scene)
	return scene


func test_passing_the_boss_never_holds_the_race() -> void:
	var drama: bool = Settings.fx_drama
	Settings.fx_drama = true                          # the option on (default): the punch must come, the wait must not
	var race: Node = _race("kanto_1_coast")
	var sim: RaceSim = race.sim
	var d: RaceDopamine = race._dopamine
	check(d != null and d.combo != null, "corrida offline com o combo")
	check(sim.trucks.size() > 1 and d.combo.boss == 1, "o rival da rota e o caminhao 1 (chefe do combo)")
	if d == null or d.combo == null or sim.trucks.size() < 2:
		race.free()
		Settings.fx_drama = drama
		return
	race._countdown = 0.0
	race._autoplay = true                             # full throttle, straight
	if race._intro != null and race._intro.running():
		race._intro.skip()
		race._countdown = 0.0
	sim.traffic.cars.clear()
	var me: TruckSim = sim.trucks[race.player]
	var rv: TruckSim = sim.trucks[1]
	me.speed = 22.0
	var lane_x: float = me.x + (0.5 if me.x <= 0.0 else -0.5)
	rv.z = me.z + me.length + 14.0
	rv.x = lane_x
	rv.speed = 4.0
	race._prev[1] = Vector2(rv.z, rv.x)
	var ov0: int = me.overtakes
	var pass_frame: int = -1
	var tick_at_pass: int = 0
	var banner_on_pass: String = ""
	var punch_on_pass: float = 0.0
	var dt: float = 1.0 / 60.0
	for f in 360:
		if pass_frame < 0:
			rv.x = lane_x                             # the rival stays slow in the next lane until the player is past
			rv.speed = 4.0
		race._process(dt)
		if pass_frame < 0 and me.overtakes > ov0:
			pass_frame = f
			tick_at_pass = sim.tick
			banner_on_pass = String(race._hud.banner)
			punch_on_pass = float(race._fov_punch)
		if pass_frame >= 0 and f >= pass_frame + 30:
			break
	check(pass_frame >= 0, "o jogador ultrapassou o chefe")
	if pass_frame >= 0:
		# 30 frames of 1/60 s after the pass = 0.5 s = 15 ticks of 1/30 s (the old pause gave about 3).
		var ticks: int = sim.tick - tick_at_pass
		check(ticks >= 14, "a corrida nao espera depois da ultrapassagem (%d ticks em 0,5 s; esperado 15)" % ticks)
		check_eq(banner_on_pass, Tr.t("hud.overtake"), "o aviso ULTRAPASSAGEM aparece no mesmo quadro")
		check(d.pause.count >= 1, "o soco da camera disparou (efeito visual mantido)")
		check(punch_on_pass > 0.0 or race._fov_punch > 0.0, "a camera levou o soco")
		check_eq(me.overtakes, ov0 + 1, "a ultrapassagem conta (Fama)")
		check(d.combo.chains[race.player].value >= StyleCombo.BOSS_POINTS, "o combo ganhou os pontos do chefe (x%d)" % d.combo.chains[race.player].value)
	race.free()
	Settings.fx_drama = drama


## The pause object itself has no way to change the race time any more (pure camera timeline).
func test_pause_has_no_time_scale() -> void:
	var p := DramaticPause.new()
	check(not p.has_method("scale_at"), "sem escala de tempo")
	check(p.trigger(), "dispara")
	check(p.strength() > 0.99, "efeito imediato (sem espera)")
	check(p.total() < 1.0, "efeito curto (%.2f s)" % p.total())
