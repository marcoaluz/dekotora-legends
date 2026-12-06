extends TestCase
## T-621 (PROMPT 32 Parte 2, etapa 3): the difficulty only changes DECISIONS. Facil = the rival fights less hard (pedal and
## curve tolerance while fighting, aggression, door closings), with less persistence, no adaptation and the boss engine
## -5% (decision 1 of T-606); Normal, Dificil and Chefao keep the decisions of before. Reproducible: straight road, fixed
## seeds, the conditions in each message. The boss curve (N1 < N2 < Renji < Daichi) is checked in the data.

const DT: float = RaceSim.FIXED_DT
const BOSSES: Array[String] = ["boss_kanto_02", "boss_punk", "boss_veteran", "boss_drift", "boss_geisha", "boss_suit", "boss_oyabun"]


func _straight(len_m: float = 6000.0) -> Track:
	var t := Track.new()
	t.add_section(len_m, 0.0)
	return t


func _hold(t: TruckSim, v: float) -> Commands:
	if t.speed < v - 0.3:
		return Commands.make(0.0, 1.0, 0.0)
	if t.speed > v + 0.3:
		return Commands.make(0.0, 0.0, 0.3)
	return Commands.make(0.0, 0.3, 0.0)


func _behavior(over: Dictionary = {}) -> RivalBehavior:
	var b := RivalBehavior.new()
	b.id = &"teste"
	for k in over:
		b.set(k, over[k])
	return b


func _duo(pz: float, plane: int, rz: float, rlane: int, v: float, beh: RivalBehavior, diff: int) -> Array:
	var sim := RaceSim.new(_straight(), -1, 11)
	sim.add_truck(pz, Lanes.X[plane])
	sim.add_truck(rz, Lanes.X[rlane])
	sim.trucks[0].is_bot = false
	sim.trucks[1].is_bot = true
	for t in sim.trucks:
		t.speed = v
		t.set_mass(0.0)
	var bot := BotDriver.new(BotDriver.Difficulty.HARD, 101, Lanes.X[rlane], true)
	var br: DisputeBrain = RaceAISetup.attach(bot, beh, DisputeContext.new(false, diff), 101, diff)
	br.start_grace = 0.0
	return [sim, bot, br]


func test_only_facil_changes_the_fight() -> void:
	var r: DisputeRules = DisputeRules.current()
	for d in [1, 2, 3]:
		check_eq(r.at(r.fight_ease, d, 0.0), 1.0, "dificuldade %d: briga com todo o caminhao (como antes)" % d)
		check_eq(r.at(r.aggr_mult, d, 0.0), 1.0, "dificuldade %d: agressividade do perfil (como antes)" % d)
		check_eq(r.at(r.defense_mult, d, 0.0), 1.0, "dificuldade %d: defesa do perfil (como antes)" % d)
	check(r.at(r.fight_ease, 0, 1.0) < 1.0 and r.at(r.fight_ease, 0, 1.0) >= 0.85, "Facil: briga com menos pe (%.2f)" % r.at(r.fight_ease, 0, 1.0))
	check(r.at(r.aggr_mult, 0, 1.0) < 1.0, "Facil: menos agressivo")
	check(r.at(r.defense_mult, 0, 1.0) < 1.0 and r.defend_cap[0] == 1, "Facil: fecha a porta menos e no maximo 1 vez por aproximacao")
	check(r.at(r.persistence_frac, 0, 1.0) < 1.0 and r.at(r.adapt_frac, 0, 1.0) == 0.0, "Facil: persiste menos e nao se adapta")
	check(absf(r.at(r.boss_power_diff, 0, 0.0) + 0.05) < 0.0001, "Facil: motor do chefe -5% (decisao 1 da T-606)")
	check(r.cruise_pace[0] < r.cruise_pace[1] and r.cruise_pace[1] < r.cruise_pace[2] and r.cruise_pace[3] == 1.0, "pedal em cruzeiro da tabela aprovada (72/86/97/100%)")


func test_facil_chases_with_less_but_never_above_his_truck() -> void:
	# straight, player 60 m ahead in the same lane, both at 28 m/s: CHASE
	var out: Array[Vector2] = []
	for d in [0, 1]:
		var t: Array = _duo(100.0, 2, 20.0, 2, 28.0, _behavior({"risk": 0.03}), d)
		var sim: RaceSim = t[0]
		var bot: BotDriver = t[1]
		var br: DisputeBrain = t[2]
		sim.set_command(0, _hold(sim.trucks[0], 28.0))
		sim.set_command(1, bot.command_for(sim, 1, DT))
		out.append(Vector2(br.pace, br.curve_margin))
	check(out[0].x < out[1].x and out[0].x > 0.0, "Facil persegue com menos pedal (%.2f x %.2f)" % [out[0].x, out[1].x])
	check(out[0].y < out[1].y, "Facil entra na curva com mais folga (%.3f x %.3f)" % [out[0].y, out[1].y])
	check(out[1].x <= 1.0, "nunca acima do proprio caminhao (pedal <= 100%)")


func test_facil_holds_off_with_less() -> void:
	# rival 20 m ahead (tail to nose) of the player, same lane: he has the player in the mirror (pressed)
	var t: Array = _duo(60.0, 2, 92.0, 2, 26.0, _behavior({"lane_defense": 0.0}), 0)
	var sim: RaceSim = t[0]
	var bot: BotDriver = t[1]
	var br: DisputeBrain = t[2]
	sim.set_command(0, _hold(sim.trucks[0], 26.0))
	sim.set_command(1, bot.command_for(sim, 1, DT))
	check(br.active and br.pace < 1.0, "Facil, com o jogador no retrovisor: nao pisa tudo (%.2f)" % br.pace)
	check(br.curve_margin > 0.0 and br.curve_margin < BotDriver.CURVE_MARGIN[BotDriver.Difficulty.HARD], "Facil: curva com folga")
	var n: Array = _duo(60.0, 2, 92.0, 2, 26.0, _behavior({"lane_defense": 0.0}), 1)
	(n[0] as RaceSim).set_command(0, _hold((n[0] as RaceSim).trucks[0], 26.0))
	(n[0] as RaceSim).set_command(1, (n[1] as BotDriver).command_for(n[0], 1, DT))
	check_eq((n[2] as DisputeBrain).pace, 1.0, "Normal: como antes (todo o caminhao)")


func test_facil_closes_the_door_once_per_approach() -> void:
	# rival ahead at 25 m/s, the player coming up 15 m behind in the next lane, a profile that closes 3 times always
	var beh: RivalBehavior = _behavior({"lane_defense": 1.0, "defend_every_s": 2.0, "defend_moves": 3})
	var counts: Array[int] = []
	for d in [0, 1]:
		var t: Array = _duo(73.0, 3, 100.0, 2, 25.0, beh, d)
		var sim: RaceSim = t[0]
		var bot: BotDriver = t[1]
		var br: DisputeBrain = t[2]
		br.behavior = beh
		for k in 30 * 10:
			var p: TruckSim = sim.trucks[0]
			var q: TruckSim = sim.trucks[1]
			# the player keeps coming up and keeps moving to the free lane beside the rival
			var want: int = 3 if q.lane != 3 else 1
			var tap: float = 0.0
			if p.lane != want and p.lane_change_time <= 0.0 and k % 20 < 2:
				tap = signf(want - p.lane)
			sim.set_command(0, Commands.make(tap, 1.0 if p.speed < 26.5 else 0.3, 0.0))
			sim.set_command(1, bot.command_for(sim, 1, DT))
			sim.step()
			if p.z > q.z - 4.0:
				break
		counts.append(int(br.counts["defend"]))
	check(counts[0] <= 1, "Facil: no maximo 1 porta fechada por aproximacao (%d)" % counts[0])
	check(counts[1] >= counts[0], "Normal fecha pelo menos tanto quanto o Facil (%d x %d)" % [counts[1], counts[0]])


func test_boss_curve_in_data() -> void:
	# N2 harder than N1 for every boss with two levels, Renji and Daichi above every N2, Daichi the hardest (Marco 2026-12-04)
	var score: Dictionary = {}
	for id in BOSSES:
		var prof: BossProfile = BossProfile.find(StringName(id))
		var rv: RivalDef = RivalCatalog.find(id)
		for lv in range(1, rv.level_count() + 1):
			var b: RivalBehavior = prof.behavior(lv)
			score["%s_%d" % [id, lv]] = Vector2(prof.power_add_for(lv), b.risk)
		if rv.level_count() == 2:
			var a: Vector2 = score["%s_1" % id]
			var c: Vector2 = score["%s_2" % id]
			check(c.x > a.x and c.y >= a.y, "%s: N2 com motor maior e risco igual ou maior que o N1 (%s x %s)" % [id, str(c), str(a)])
	var daichi: Vector2 = score["boss_oyabun_1"]
	for k in score:
		if k != "boss_oyabun_1":
			check(daichi.x >= (score[k] as Vector2).x, "Daichi com o motor mais forte (vs %s)" % k)


func _toll_start(with_brain: bool) -> int:
	# the f01 start of the measurement: both from the grid, the player in lane 3 at full pedal, the Dificil boss in lane 1,
	# toll plaza at 150 m (the island closes lane 2). Returns how many times the boss hit the plaza.
	var track := _straight(3000.0)
	track.set_toll(TollPlaza.DEFAULT_Z)
	var sim := RaceSim.new(track, -1, 11)
	sim.add_truck(0.0, Lanes.X[3])
	sim.add_truck(0.0, Lanes.X[1])
	sim.trucks[0].is_bot = false
	sim.trucks[1].is_bot = true
	var bot := BotDriver.new(BotDriver.Difficulty.HARD, 101, Lanes.X[1], true)
	bot.set_boss(BossTuning.current().params(2))
	if with_brain:
		RaceAISetup.attach(bot, _behavior({"aggression": 0.8, "lane_defense": 0.9}), DisputeContext.new(true, 2), 101, 2)
	var hits: int = 0
	for k in 30 * 25:
		sim.set_command(0, Commands.make(0.0, 1.0, 0.0))
		sim.set_command(1, bot.command_for(sim, 1, DT))
		sim.step()
		for e in sim.drain_events():
			if String(e["type"]).begins_with("event_") and int(e.get("truck", -1)) == 1 and String(e.get("event", "")) == "toll":
				hits += 1
	return hits


func test_dificil_boss_never_presses_across_the_toll_island() -> void:
	check_eq(_toll_start(true), 0, "chefe no Dificil, com a IA de disputa: aperta uma faixa por vez e nunca atravessa a ilha do pedagio")
