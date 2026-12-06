extends TestCase
## T-604 (PROMPT 32 Parte 2): the intense race in the simulation (DisputeBrain, PlayerModel, RaceAISetup, BossProfile).
## Every scenario is reproducible: fixed seeds, a straight or the test track, no traffic, the conditions in the message.
## Covers: switches off = nothing attached; the same seed = the same race; the AI never reads the player's command of
## this tick (no future); the rival never goes above his own truck and his attributes never change during the race;
## attack signals first; defend closes the door only with the player behind (never into his side); chase by position
## with a persistence cap; recover after being passed; the player model sees a side pattern and forgets it; temper
## reactions; Easy does not adapt.

const DT: float = RaceSim.FIXED_DT


func _straight(len_m: float = 6000.0) -> Track:
	var t := Track.new()
	t.add_section(len_m, 0.0)
	return t


func _flags(names: Array[String]) -> void:
	var f := EconomyFlags.new()
	for n in names:
		f.set(n, true)
	EconomyFlags.use_for_tests(f)


## Commands that hold speed `v` (m/s) in the current lane.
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


## 1 x 1: player (truck 0, human) and the rival (truck 1, bot with a brain). Returns [sim, bot, brain].
func _duo(track: Track, pz: float, plane: int, rz: float, rlane: int, v: float, beh: RivalBehavior, adapt: bool = false,
		diff: int = 1) -> Array:
	var sim := RaceSim.new(track, -1, 11)
	sim.add_truck(pz, Lanes.X[plane])
	sim.add_truck(rz, Lanes.X[rlane])
	sim.trucks[0].is_bot = false
	sim.trucks[1].is_bot = true
	for t in sim.trucks:
		t.speed = v
		t.set_mass(0.0)
	var bot := BotDriver.new(BotDriver.Difficulty.HARD, 101, Lanes.X[rlane], true)
	var ctx := DisputeContext.new(adapt, diff)
	var br: DisputeBrain = RaceAISetup.attach(bot, beh, ctx, 101, diff)
	br.start_grace = 0.0
	return [sim, bot, br]


func test_switches_off_nothing_attached() -> void:
	EconomyFlags.use_for_tests(EconomyFlags.new())
	check(RaceAISetup.context(1, true) == null, "ritmo_disputa desligado: nenhum rival ganha cerebro")
	for n in RaceAISetup.FLAGS:
		check(n in EconomyFlags.NAMES, "interruptor %s listado nas Opcoes > Avancado" % n)
		check(bool((load(EconomyFlags.PATH) as EconomyFlags).get(n)), "%s LIGADO no flags.tres (T-621, etapa 3)" % n)
	_flags(["ritmo_disputa"])
	var ctx: DisputeContext = RaceAISetup.context(1, false)
	check(ctx != null and not ctx.adapt, "so ritmo_disputa: cerebro sem adaptacao")
	_flags(["ritmo_disputa", "rivais_adaptativos"])
	check(RaceAISetup.context(1, false).adapt, "com rivais_adaptativos: adapta")


func _race_trace(seed_: int) -> String:
	var track: Track = Track.make_test_track()
	var sim := RaceSim.new(track, 2, seed_)
	sim.add_truck(0.0, Lanes.X[1])
	sim.add_truck(-14.0, Lanes.X[3])
	sim.trucks[0].is_bot = false
	sim.trucks[1].is_bot = true
	var pilot := BotDriver.new(BotDriver.Difficulty.HARD, 7, Lanes.X[1], false, true)
	var bot := BotDriver.new(BotDriver.Difficulty.HARD, 101, Lanes.X[3], true)
	var ctx := DisputeContext.new(true, 1)
	RaceAISetup.attach(bot, RivalBehavior.find(&"esquentado"), ctx, 101, 1)
	var out: PackedStringArray = []
	for k in 30 * 90:
		sim.set_command(0, pilot.command_for(sim, 0, DT))
		sim.set_command(1, bot.command_for(sim, 1, DT))
		sim.step()
		sim.drain_events()
		if k % 30 == 0:
			out.append("%.4f,%.4f,%.4f,%.4f" % [sim.trucks[0].z, sim.trucks[0].x, sim.trucks[1].z, sim.trucks[1].x])
	out.append(str(bot.brain.counts))
	return "|".join(out)


func test_same_seed_same_race() -> void:
	var a: String = _race_trace(4242)
	var b: String = _race_trace(4242)
	check_eq(a.md5_text(), b.md5_text(), "semente 4242, pista de teste, 90 s, transito 2, perfil esquentado + adaptacao: 2 corridas iguais")


func test_ai_never_reads_this_tick_command() -> void:
	# seed 1, straight, player 10 m ahead in the same lane at 25 m/s; at tick k the player's command is set BEFORE the bot
	# decides (worst order): with a signal in sim A and nothing in sim B the bot must answer the same.
	var res: Array = []
	for variant in 2:
		var d: Array = _duo(_straight(), 40.0, 2, 18.0, 2, 25.0, _behavior({"aggression": 1.0}), true)
		var sim: RaceSim = d[0]
		var bot: BotDriver = d[1]
		for k in 60:
			sim.set_command(0, _hold(sim.trucks[0], 25.0))
			sim.set_command(1, bot.command_for(sim, 1, DT))
			sim.step()
		var c0: Commands = Commands.make(1.0 if variant == 0 else 0.0, 1.0, 0.0, variant == 0, variant == 0)
		sim.set_command(0, c0)
		var cb: Commands = bot.command_for(sim, 1, DT)
		res.append([cb.steer, cb.throttle, cb.brake, cb.passing, cb.horn, bot.brain.state])
	check_eq(res[0], res[1], "o rival decide igual com ou sem a seta/Passing/buzina do jogador NESTE tick (so ve o tick anterior)")


func _attrs(t: TruckSim) -> Array:
	return [t.engine.max_torque, t.engine.top_speed_mult, t.engine.body_torque, t.grip_mult, t.brake_mult, t.damage_mult,
		t.escape_add, t.agility, t.base_mass, t.length, t.draft_range]


func test_rival_never_above_his_own_truck() -> void:
	# test track (curves), seed 9, traffic 2, 150 s, Chefao (risk +8%), RECOVER/ATTACK all the time against a fast pilot
	var sim := RaceSim.new(Track.make_test_track(), 2, 9)
	sim.add_truck(0.0, Lanes.X[1])
	sim.add_truck(-14.0, Lanes.X[3])
	sim.trucks[0].is_bot = false
	sim.trucks[1].is_bot = true
	var pilot := BotDriver.new(BotDriver.Difficulty.HARD, 7, Lanes.X[1], false, true)
	var bot := BotDriver.new(BotDriver.Difficulty.HARD, 101, Lanes.X[3], true)
	RaceAISetup.attach(bot, _behavior({"risk": 0.08, "aggression": 1.0, "draft_use": 1.0}), DisputeContext.new(true, 3), 101, 3)
	var me: TruckSim = sim.trucks[1]
	var before: Array = _attrs(me)
	var worst: float = 0.0
	for k in 30 * 150:
		sim.set_command(0, pilot.command_for(sim, 0, DT))
		sim.set_command(1, bot.command_for(sim, 1, DT))
		sim.step()
		sim.drain_events()
		worst = maxf(worst, me.speed - (me.engine.max_speed() + TruckSim.DRAFT_SPEED_BONUS))
	check(worst <= 0.35, "velocidade do rival nunca passa do limitador do PROPRIO caminhao + vacuo (passou %.2f m/s)" % worst)
	check_eq(_attrs(me), before, "atributos do caminhao do rival fixos durante a corrida")
	check(int(bot.brain.counts["attack"]) + int(bot.brain.counts["draft"]) + int(bot.brain.counts["recover"]) > 0, "o cerebro agiu")


func test_attack_signals_before_pulling_out() -> void:
	# straight, player 25 m/s in lane 2, rival 16 m behind (nose 4 m from his tail... gap = 16 - 12) at 25 m/s, aggression 1
	var d: Array = _duo(_straight(), 60.0, 2, 44.0, 2, 25.0, _behavior({"aggression": 1.0, "draft_use": 0.0}))
	var sim: RaceSim = d[0]
	var bot: BotDriver = d[1]
	var me: TruckSim = sim.trucks[1]
	var first_signal: int = -1
	var moved: int = -1
	for k in 30 * 6:
		sim.set_command(0, _hold(sim.trucks[0], 25.0))
		sim.set_command(1, bot.command_for(sim, 1, DT))
		sim.step()
		if first_signal < 0 and me.signal_dir != 0:
			first_signal = k
		if moved < 0 and me.lane_changes > 0:
			moved = k
	check(int(bot.brain.counts["attack"]) >= 1, "atacou (colado atras, mesma faixa)")
	check(first_signal >= 0 and moved > first_signal, "seta antes de sair (seta %d, troca %d)" % [first_signal, moved])
	var warn: float = DisputeRules.current().attack_signal_s
	check(moved - first_signal >= int(warn * 30.0) - 1, "aviso de %.1f s antes de sair (%d ticks)" % [warn, moved - first_signal])


func test_defend_closes_the_door_only_with_player_behind() -> void:
	# straight, rival ahead in lane 2 at 25 m/s, player 15 m behind (nose to tail) in lane 3 coming up at 27 m/s, lane_defense 1
	var d: Array = _duo(_straight(), 73.0, 3, 100.0, 2, 25.0, _behavior({"lane_defense": 1.0, "defend_every_s": 3.0}))
	var sim: RaceSim = d[0]
	var bot: BotDriver = d[1]
	sim.trucks[0].speed = 27.0
	for k in 30 * 3:
		sim.set_command(0, _hold(sim.trucks[0], 27.0))
		sim.set_command(1, bot.command_for(sim, 1, DT))
		sim.step()
	check_eq(sim.trucks[1].lane, 3, "fechou a porta: foi para a faixa do jogador (3)")
	check(int(bot.brain.counts["defend"]) >= 1, "contou a defesa")
	# the player NOT coming up (same speed, 15 m behind): nothing to defend yet
	var d3: Array = _duo(_straight(), 73.0, 3, 100.0, 2, 25.0, _behavior({"lane_defense": 1.0}))
	var sim3: RaceSim = d3[0]
	var bot3: BotDriver = d3[1]
	for k in 30 * 2:
		sim3.set_command(0, _hold(sim3.trucks[0], 25.0))
		sim3.set_command(1, bot3.command_for(sim3, 1, DT))
		sim3.step()
	check_eq(int(bot3.brain.counts["defend"]), 0, "jogador parado a 15 m atras (sem chegar): nao fecha")
	# player ALONGSIDE (overlapping): no defend move into his side
	var d2: Array = _duo(_straight(), 96.0, 3, 100.0, 2, 25.0, _behavior({"lane_defense": 1.0}))
	var sim2: RaceSim = d2[0]
	var bot2: BotDriver = d2[1]
	for k in 30 * 2:
		sim2.set_command(0, _hold(sim2.trucks[0], 25.0))
		sim2.set_command(1, bot2.command_for(sim2, 1, DT))
		sim2.step()
	check_eq(int(bot2.brain.counts["defend"]), 0, "com o jogador ao lado nao joga o caminhao em cima (so o duelo empurra)")


func test_chase_by_position_with_persistence_cap() -> void:
	# straight, player 400 m ahead (out of sight, 250 m), persistence 5 s, Normal
	var d: Array = _duo(_straight(9000.0), 420.0, 2, 20.0, 2, 30.0, _behavior({"persistence_s": 5.0}))
	var sim: RaceSim = d[0]
	var bot: BotDriver = d[1]
	var br: DisputeBrain = d[2]
	sim.set_command(0, _hold(sim.trucks[0], 30.0))
	sim.set_command(1, bot.command_for(sim, 1, DT))
	check_eq(br.state, DisputeBrain.State.CHASE, "fora de vista mas atras na corrida: persegue")
	check_eq(br.pace, 1.0, "pedal ate 100% do PROPRIO caminhao")
	for k in 30 * 6:
		sim.set_command(0, _hold(sim.trucks[0], 38.0))
		sim.set_command(1, bot.command_for(sim, 1, DT))
		sim.step()
	check_eq(br.state, DisputeBrain.State.CRUISE, "depois de 5 s sem ver o jogador desiste (persistencia do perfil)")


func test_recover_after_being_passed() -> void:
	var d: Array = _duo(_straight(), 70.0, 3, 100.0, 2, 25.0, _behavior({"lane_defense": 0.0}))
	var sim: RaceSim = d[0]
	var bot: BotDriver = d[1]
	var br: DisputeBrain = d[2]
	for k in 10:
		sim.set_command(0, _hold(sim.trucks[0], 25.0))
		sim.set_command(1, bot.command_for(sim, 1, DT))
		sim.step()
	sim.trucks[0].z = sim.trucks[1].z + 6.0          # the player got past
	sim.set_command(0, _hold(sim.trucks[0], 25.0))
	sim.set_command(1, bot.command_for(sim, 1, DT))
	check_eq(br.state, DisputeBrain.State.RECOVER, "acabou de ser ultrapassado: recuperar")
	check_eq(int(br.counts["recover"]), 1, "contou")


func test_player_model_side_pattern_and_forgetting() -> void:
	var rules := AdaptationRules.new()
	var sim := RaceSim.new(_straight(), -1, 3)
	sim.add_truck(0.0, Lanes.X[1])
	for k in 3:
		sim.add_truck(40.0 + 60.0 * k, Lanes.X[2])
		sim.trucks[k + 1].is_bot = true
	sim.trucks[0].is_bot = false
	var pm := PlayerModel.new(rules, 0, 30)
	var p: TruckSim = sim.trucks[0]
	for k in 30 * 12:                                 # 12 s passing 3 trucks on the LEFT (lane 1)
		p.z += 0.8
		sim.time += DT
		sim.tick += 1
		pm.observe(sim)
	check(pm.passes_total >= 3, "viu as 3 ultrapassagens (%d)" % pm.passes_total)
	check(pm.is_on(PlayerModel.SIDE, rules.forget_side_s, sim.time), "padrao: passa pela esquerda")
	check_eq(pm.side, -1, "lado esquerdo")
	for k in 30 * 50:                                 # 50 s with no pass: the window empties, then the forgetting runs out
		sim.time += DT
		sim.tick += 1
		pm.observe(sim)
	check(not pm.is_on(PlayerModel.SIDE, rules.forget_side_s, sim.time), "esqueceu depois de mudar de padrao")


func test_temper_reactions_to_horn() -> void:
	var model := PlayerModel.new(AdaptationRules.new(), 0, 30)
	model.seen[PlayerModel.HORN] = 10.0
	var sim := RaceSim.new(_straight(), -1, 3)
	sim.time = 12.0
	var ctx := DisputeContext.new(true, 2)
	var hot := DisputeBrain.new(_behavior({"temperament": &"hot"}), ctx, 1)
	var cold := DisputeBrain.new(_behavior({"temperament": &"cold"}), ctx, 1)
	var prec := DisputeBrain.new(_behavior({"temperament": &"precise"}), ctx, 1)
	var a_hot: Vector2 = hot._adapt(sim, 1, hot.behavior, model, 1.0)
	var a_cold: Vector2 = cold._adapt(sim, 1, cold.behavior, model, 1.0)
	prec._reset_outputs()
	prec._adapt(sim, 1, prec.behavior, model, 1.0)
	check(a_hot.x > 0.0 and a_hot.y > 1.0, "esquentado: buzina deixa mais agressivo e erra mais")
	check_eq(a_cold, Vector2(0.0, 1.0), "frio: ignora")
	check(prec.no_press, "preciso: passa a evitar o contato (sem empurrar)")


func test_easy_does_not_adapt() -> void:
	var r := DisputeRules.current()
	check_eq(r.at(r.adapt_frac, 0, 1.0), 0.0, "Facil: adaptacao desligada")
	check(r.at(r.cruise_pace, 0, 0.0) < r.at(r.cruise_pace, 2, 0.0), "Facil anda mais devagar em cruzeiro que Dificil")


func test_daichi_second_phase_at_sixty_percent() -> void:
	var prof: BossProfile = BossProfile.find(&"boss_oyabun")
	check(prof != null and prof.behavior(1).phase2 != null, "Daichi tem a 2a fase em dados")
	var track := _straight(1000.0)
	var d: Array = _duo(track, 650.0, 2, 590.0, 2, 25.0, prof.behavior(1))
	var sim: RaceSim = d[0]
	var bot: BotDriver = d[1]
	var br: DisputeBrain = d[2]
	sim.set_command(0, _hold(sim.trucks[0], 25.0))
	sim.set_command(1, bot.command_for(sim, 1, DT))
	check(br.phase2_t < 0.0, "antes de 60% do trecho: fase 1")
	for k in 30 * 2:
		sim.set_command(0, _hold(sim.trucks[0], 25.0))
		sim.set_command(1, bot.command_for(sim, 1, DT))
		sim.step()
	check(br.phase2_t >= 0.0, "passou de 60%: troca de postura (regra em dados)")
	check_eq(br._behavior_now(sim, sim.trucks[1], 1).temperament, &"cold", "2a fase = frio")


func test_online_only_bots_fight_and_only_humans_are_modelled() -> void:
	# server room, 2 humans + 2 bots, coast, no traffic, seed 11, switches ritmo_disputa + rivais_adaptativos on the server
	_flags(["ritmo_disputa", "rivais_adaptativos"])
	var room := Room.new("T604ON")
	var lo: Dictionary = TruckConfig.basic_descriptor()
	room.add_member(100, "A", "AAAAAAAA", lo.duplicate(true))
	room.add_member(101, "B", "BBBBBBBB", lo.duplicate(true))
	room.set_rules(100, {"bots": 2, "traffic": 0, "route": "kanto_1_coast"})
	room.set_ready(100, true)
	room.set_ready(101, true)
	room.try_start(100, 11)
	room.advance(40.0)
	var humans: Array[int] = [(room.members[100] as Room.Member).truck_idx, (room.members[101] as Room.Member).truck_idx]
	var brains: int = 0
	var ctx: DisputeContext = null
	for idx in room.drivers:
		var d: BotDriver = room.drivers[idx]
		if int(idx) in humans:
			check(d.brain == null, "piloto automatico de humano nao ganha cerebro de disputa")
		elif d.brain != null:
			brains += 1
			ctx = d.brain.ctx
			check(d.brain.prey < 0 or d.brain.prey in humans, "o bot so disputa com humanos")
	check_eq(brains, 2, "os 2 bots do servidor disputam")
	if ctx != null:
		for k in ctx.models:
			check(int(k) in humans, "o modelo de jogador so observa humanos (truck %d)" % int(k))
	EconomyFlags.use_for_tests(EconomyFlags.new())
	var room2 := Room.new("T604OF")
	room2.add_member(100, "A", "AAAAAAAA", lo.duplicate(true))
	room2.set_rules(100, {"bots": 2, "traffic": 0, "route": "kanto_1_coast"})
	room2.set_ready(100, true)
	room2.try_start(100, 11)
	for idx in room2.drivers:
		check((room2.drivers[idx] as BotDriver).brain == null, "interruptor desligado no servidor: bots de antes")
