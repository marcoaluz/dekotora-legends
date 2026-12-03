extends TestCase
## T-600 items 5 and 9: the campaign with the workshop levels, on the REAL game code (TruckConfig/PerfApply, RaceSim,
## BotDriver, the stage's calibrated track). N1 is never impossible (a good bot alone with every category N1 arrives
## before the deadline in the 12 stages); N5 never makes a stage trivial (alone it gains at most ~15% of the time, and
## against the boss the boss follows: from stage 4 on he is at the top of his band, never 2 levels below the player).
## The rivals follow the player as approved (RivalPerf): boss = player - 1 inside the band, difficulty -1/0/+1.

const STAGES: Array[String] = ["f01", "f02", "f03", "f04", "f05", "f06", "f07", "f08", "f09", "f10", "f11", "f12"]


func test_boss_and_rival_levels_follow_the_player() -> void:
	check_eq(RivalPerf.boss_level(PerfCatalog.uniform(1), "f01", 1), 1, "tudo N1: chefe da fase 1 N1")
	check_eq(RivalPerf.boss_level(PerfCatalog.uniform(3), "f01", 1), 2, "jogador N3 na fase 1: chefe no teto (2)")
	check_eq(RivalPerf.boss_level(PerfCatalog.uniform(5), "f06", 1), 4, "N5 na fase 6: chefe N4")
	check_eq(RivalPerf.boss_level(PerfCatalog.uniform(1), "f09", 1), 3, "fase 9: piso 3 mesmo com N1")
	check_eq(RivalPerf.boss_level(PerfCatalog.uniform(3), "f06", 0), 2, "Facil: um nivel abaixo")
	check_eq(RivalPerf.boss_level(PerfCatalog.uniform(3), "f06", 2), 3, "Dificil: um nivel acima (dentro da faixa)")
	var mixed: Dictionary = {"tires": 3, "engine": 3, "turbo": 3, "brakes": 1, "suspension": 1, "chassis": 1}
	check_eq(RivalPerf.boss_level(mixed, "f12", 1), 3, "media 2 -> 1, mas o piso da fase 12 e 3")
	check_eq(RivalPerf.rival_level(PerfCatalog.uniform(1)), 1, "rival de frete nunca abaixo de N1")
	check_eq(RivalPerf.rival_level(PerfCatalog.uniform(4)), 3, "rival de frete = jogador - 1")


func _player(n: int) -> Dictionary:
	var d: Dictionary = TruckConfig.bot_descriptor(3, "base", CabCatalog.DEFAULT)
	d["body"] = "base"
	d["perf"] = PerfCatalog.uniform(n)
	return d


## A good player-bot alone on the stage's calibrated track, no traffic: seconds to finish (or the time it ran out).
func _solo(sid: String, n: int) -> Array:
	var st: StageDef = StageCatalog.find(sid)
	var route: RouteDef = RouteStretch.extended(st.route(), st.extra_length_m, st.time_limit())
	var track: Track = route.build_track()
	track.events = route.build_events(track, 3000)
	var sim := RaceSim.new(track, -1, 3000)
	sim.deadline = route.deadline() + track.events.time_allowance()
	var g: Vector2 = StartGrid.slot(0, 1)
	sim.add_truck(g.x, g.y)
	TruckConfig.apply(sim.trucks[0], _player(n))
	var bot := BotDriver.new(BotDriver.Difficulty.HARD, 100, g.y, false, true)
	var limit: float = sim.deadline + 30.0
	while not sim.is_over() and sim.time < limit:
		sim.set_command(0, bot.command_for(sim, 0, RaceSim.FIXED_DT))
		sim.step()
		if sim.trucks[0].finish_position > 0:
			break
	var t: TruckSim = sim.trucks[0]
	return [t.finish_time if t.finish_time > 0.0 else sim.time, t.finish_time > 0.0 and not t.timed_out, sim.deadline]


func test_n1_never_impossible_n5_never_trivial() -> void:
	for sid in STAGES:
		var a: Array = _solo(sid, 1)
		var b: Array = _solo(sid, 5)
		check(bool(a[1]), "%s: tudo N1 chega no prazo (%.1f s de %.1f s)" % [sid, float(a[0]), float(a[2])])
		var gain: float = 1.0 - float(b[0]) / float(a[0])
		check(gain >= 0.0, "%s: N5 nunca mais lento que N1" % sid)
		check(gain <= 0.15, "%s: N5 ganha so %.0f%% do tempo (nao vira passeio)" % [sid, gain * 100.0])
		var band: Vector2i = PerfTuning.current().band_of(sid)
		var boss5: int = RivalPerf.boss_level(PerfCatalog.uniform(5), sid, 1)
		var want: int = clampi(5 - 1, band.x, band.y)
		check_eq(boss5, want, "%s: com o jogador N5 o chefe fica em N4 ou no teto da fase" % sid)
		if int(sid.substr(1)) >= 4:
			check(boss5 >= 3, "%s: das fases 4 em diante o chefe de quem tem N5 e N3 ou mais" % sid)
