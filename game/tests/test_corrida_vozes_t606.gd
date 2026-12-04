extends TestCase
## T-606 (PROMPT 32 Parte 2, etapa 2): decisions of Marco on the stage 1 (Facil -5% on the boss engine; common rivals'
## parts weigh what the player's weigh) and the VOICES of the intense race (brain events -> voice triggers -> the lines of
## each boss's own voice; the common rivals reuse the lines they have). Reproducible: fixed seeds, straight track, no
## traffic; the conditions in each message. Covers: switch off = no dispute voice at all; every new trigger has a line in
## every voice; each boss's signature line answers his signature; chase/contact/risk/shove fire only when they happen;
## the voice never changes the race (same trace with and without the director).

const DT: float = RaceSim.FIXED_DT
const BOSSES: Array[String] = ["chefe_01", "chefe_02", "chefe_03", "chefe_04", "chefe_05", "chefe_06", "chefe_07"]
const SIGN: Dictionary = {"chefe_01": "door_closed", "chefe_02": "vanish_mirror", "chefe_03": "shove_given",
	"chefe_04": "risk_taken", "chefe_05": "punish_error", "chefe_06": "adapt_noticed", "chefe_07": "phase_two"}


func _straight(len_m: float = 6000.0) -> Track:
	var t := Track.new()
	t.add_section(len_m, 0.0)
	return t


func _flags(names: Array[String]) -> void:
	var f := EconomyFlags.new()
	for n in names:
		f.set(n, true)
	EconomyFlags.use_for_tests(f)


func _hold(t: TruckSim, v: float) -> Commands:
	if t.speed < v - 0.3:
		return Commands.make(0.0, 1.0, 0.0)
	if t.speed > v + 0.3:
		return Commands.make(0.0, 0.0, 0.3)
	return Commands.make(0.0, 0.3, 0.0)


## 1 x 1 on a straight: player (0, human) and rival (1, bot with a brain, profile `beh`). [sim, bot, brain]
func _duo(pz: float, rz: float, v: float, beh: RivalBehavior) -> Array:
	var sim := RaceSim.new(_straight(), -1, 11)
	sim.add_truck(pz, Lanes.X[2])
	sim.add_truck(rz, Lanes.X[2])
	sim.trucks[0].is_bot = false
	sim.trucks[1].is_bot = true
	for t in sim.trucks:
		t.speed = v
		t.set_mass(0.0)
	var bot := BotDriver.new(BotDriver.Difficulty.HARD, 101, Lanes.X[2], true)
	var br: DisputeBrain = RaceAISetup.attach(bot, beh, DisputeContext.new(false, 1), 101, 1)
	br.start_grace = 0.0
	return [sim, bot, br]


func _whats(br: DisputeBrain) -> Array[String]:
	var out: Array[String] = []
	for e in br.take_events():
		out.append(String(e["what"]))
	return out


func test_easy_boss_engine_is_minus_five_percent() -> void:
	var r := DisputeRules.current()
	check_near(r.at(r.boss_power_diff, 0, 9.0), -0.05, 1e-6, "Facil: motor do chefe -5% (Marco, 2026-12-04)")
	check_near(r.at(r.boss_power_diff, 1, 9.0), 0.0, 1e-6, "Normal nao muda")
	check_near(r.at(r.boss_power_diff, 2, 9.0), 0.04, 1e-6, "Dificil nao muda")


func test_common_rival_parts_weigh_like_the_players() -> void:
	EconomyFlags.use_for_tests(EconomyFlags.new())
	check(not RaceAISetup.light_rivals(), "ritmo_disputa desligado: rival comum com o peso de antes")
	_flags(["ritmo_disputa"])
	check(RaceAISetup.light_rivals(), "ritmo_disputa ligado: pecas do rival comum pesam como as do jogador")
	var player := TruckSim.new()
	player.set_loadout([{"id": "a", "weight": 200.0}, {"id": "b", "weight": 100.0}] as Array[Dictionary])
	var rival := TruckSim.new()
	rival.set_loadout([{"id": "x", "weight": 900.0}, {"id": "y", "weight": 300.0}, {"id": "z", "weight": 300.0}] as Array[Dictionary])
	var cargo: float = rival.cargo_kg
	var kg: float = RaceAISetup.match_parts_weight(rival, player)
	check_near(kg, 300.0, 0.01, "pecas do jogador = 300 kg")
	check_near(rival.mass - rival.base_mass - rival.cargo_kg, 300.0, 0.01, "rival: 1500 kg de pecas viram 300 kg")
	check_near(float(rival.loadout[0]["weight"]), 180.0, 0.01, "cada peca guarda a sua parte (900 -> 180)")
	check_near(rival.cargo_kg, cargo, 0.01, "a carga nao muda")
	EconomyFlags.use_for_tests(null)


func test_every_dispute_trigger_has_a_line_in_every_voice() -> void:
	for t in VoiceRules.DISPUTE_TRIGGERS:
		check(t in VoiceRules.TRIGGERS, "%s registrado em VoiceRules.TRIGGERS" % t)
		check(VoiceRules.current().chances.has(t), "%s com chance em voice_rules.tres" % t)
		for vid in VoiceBank.voice_ids():
			check(not VoiceBank.candidates(vid, t, true).is_empty(), "%s: voz %s responde (falas fortes ligadas)" % [t, vid])
			check(not VoiceBank.candidates(vid, t, false).is_empty(), "%s: voz %s responde (falas fortes desligadas)" % [t, vid])


func test_each_boss_has_his_dispute_lines_with_his_voice() -> void:
	for vid in BOSSES:
		var own: VoiceLinesDef = VoiceBank.own(vid)
		check(own != null, "%s tem falas proprias" % vid)
		if own == null:
			continue
		check_eq(own.of_situation("chase").size(), 2, "%s: 2 falas de perseguir" % vid)
		check_eq(own.of_situation("contact").size(), 2, "%s: 2 falas de voltar a encostar" % vid)
		check_eq(own.of_situation("sign").size(), 2, "%s: 2 falas da assinatura" % vid)
		check(own.of_situation("horn").size() >= 1, "%s: reacao a buzina" % vid)
		check_eq(own.of_situation("adapt").size(), 2, "%s: avisa o lado (esquerda e direita)" % vid)
		var sign_ids: Array[String] = VoiceBank.candidates(vid, String(SIGN[vid]), true)
		check_eq(sign_ids, ["sign_1", "sign_2"] as Array[String], "%s: a assinatura (%s) fala as 2 falas dela" % [vid, SIGN[vid]])
		check_eq(VoiceBank.candidates(vid, "adapt_left", true), ["adapt_1"] as Array[String], "%s: lado esquerdo" % vid)
		check_eq(VoiceBank.candidates(vid, "adapt_right", true), ["adapt_2"] as Array[String], "%s: lado direito" % vid)
		for sit in ["chase", "contact", "sign", "horn", "adapt"]:
			for ol in own.of_situation(sit):
				check(not ol.strong, "%s %s: fala leve (aparece com Falas fortes desligada)" % [vid, ol.id])
				check(VoiceBank.text(vid, ol.id)["pt"] != "", "%s %s: legenda em pt-BR (sem arquivo, a legenda aparece)" % [vid, ol.id])
				check(VoiceBank.audio_path(vid, ol.id).ends_with("%s_%s.ogg" % [vid, ol.id]) or VoiceBank.audio_path(vid, ol.id) == "",
					"%s %s: caminho do audio no padrao" % [vid, ol.id])
	check_eq(VoiceBank.candidates("chefe_07", "horn_annoyed", true), ["horn_1"] as Array[String], "Daichi provoca na 1a fase")
	check_eq(VoiceBank.candidates("chefe_07", "horn_ignored", true), ["horn_2"] as Array[String], "Daichi frio na 2a fase")


func test_brain_says_chase_and_recovered_contact_only_when_it_happens() -> void:
	# straight, 25 m/s, player 20 m ahead (in contact) -> 50 m (pulled away) -> 80 m for 4 s (lost) -> 10 m (back)
	var d: Array = _duo(45.0, 10.0, 25.0, RivalBehavior.find(&"estradeiro"))
	var sim: RaceSim = d[0]
	var bot: BotDriver = d[1]
	var br: DisputeBrain = d[2]
	var step := func(n: int) -> void:
		for k in n:
			sim.set_command(0, _hold(sim.trucks[0], 25.0))
			sim.set_command(1, bot.command_for(sim, 1, DT))
			sim.step()
	step.call(5)
	check(not _whats(br).has("chase_start"), "jogador a ~20 m: em contato, nada a dizer")
	sim.trucks[0].z = sim.trucks[1].z + sim.trucks[1].length + 50.0
	step.call(2)
	var w: Array[String] = _whats(br)
	check(w.has("chase_start"), "jogador abriu 50 m: 'nao foge' (chase_start) %s" % str(w))
	sim.trucks[0].z = sim.trucks[1].z + sim.trucks[1].length + 80.0
	step.call(30 * 4)
	check(not _whats(br).has("recovered_contact"), "a 80 m por 4 s: perdeu contato, ainda nada")
	sim.trucks[0].z = sim.trucks[1].z + sim.trucks[1].length + 10.0
	step.call(2)
	check(_whats(br).has("recovered_contact"), "voltou a 10 m: 'te alcancei' (recovered_contact)")


func test_risk_taken_only_passing_in_a_curve_with_risk() -> void:
	var d: Array = _duo(45.0, 10.0, 25.0, RivalBehavior.find(&"esquentado"))
	var sim: RaceSim = d[0]
	var br: DisputeBrain = d[2]
	var r: DisputeRules = br.ctx.rules
	var me: TruckSim = sim.trucks[1]
	var p: TruckSim = sim.trucks[0]
	br._prev_dz = 2.0
	br._voice_marks(sim, 1, me, p, r, -1.0, r.error_curve_min * 3.0, 0.06, DT)
	check(_whats(br).has("risk_taken"), "passou o jogador numa curva com +6% de tolerancia: risk_taken")
	br._prev_dz = 2.0
	br._voice_marks(sim, 1, me, p, r, -1.0, r.error_curve_min * 3.0, 0.02, DT)
	check(_whats(br).is_empty(), "com +2% (pouco risco): nada")
	br._prev_dz = 2.0
	br._voice_marks(sim, 1, me, p, r, -1.0, 0.0, 0.08, DT)
	check(_whats(br).is_empty(), "na reta: nada")


func test_shove_given_only_side_contact_heavier_with_brain() -> void:
	var d: Array = _duo(45.0, 40.0, 25.0, RivalBehavior.find(&"bloqueador"))
	var sim: RaceSim = d[0]
	var bot: BotDriver = d[1]
	sim.trucks[1].set_mass(3000.0)
	var ev: Array[Dictionary] = [{"type": "truck", "a": 1, "b": 0, "zone_a": "left", "zone_b": "right", "force": 3.0}]
	var out: Array[Dictionary] = []
	DisputeVoice.collect(sim, {1: bot}, ev, out)
	check(out.any(func(q: Dictionary) -> bool: return q["trigger"] == "shove_given" and int(q["truck"]) == 1),
		"rival 3 t mais pesado, encostao de lado: shove_given")
	out.clear()
	var front: Array[Dictionary] = [{"type": "truck", "a": 1, "b": 0, "zone_a": "front", "zone_b": "rear", "force": 3.0}]
	DisputeVoice.collect(sim, {1: bot}, front, out)
	check(out.is_empty(), "batida de frente nao e empurrao")
	out.clear()
	DisputeVoice.collect(sim, {1: BotDriver.new(1, 101, 0.0, true)}, ev, out)
	check(out.is_empty(), "sem cerebro (ritmo_disputa desligado): nada")
	out.clear()
	sim.trucks[1].set_mass(0.0)
	sim.trucks[0].set_mass(3000.0)
	DisputeVoice.collect(sim, {1: bot}, ev, out)
	check(out.is_empty(), "rival mais leve: nao empurra")


func _race(seed_: int, with_brain: bool, with_director: bool) -> Array:
	var track: Track = Track.make_test_track()
	var sim := RaceSim.new(track, 2, seed_)
	sim.add_truck(0.0, Lanes.X[1])
	sim.add_truck(-14.0, Lanes.X[3])
	sim.trucks[0].is_bot = false
	sim.trucks[1].is_bot = true
	var pilot := BotDriver.new(BotDriver.Difficulty.HARD, 7, Lanes.X[1], false, true)
	var bot := BotDriver.new(BotDriver.Difficulty.HARD, 101, Lanes.X[3], true)
	if with_brain:
		RaceAISetup.attach(bot, RivalBehavior.find(&"esquentado"), DisputeContext.new(true, 1), 101, 1)
	var vd := VoiceDirector.new()
	vd.setup([VoiceBank.PLAYER_DEFAULT, "chefe_02"] as Array[String], seed_, true, false)
	vd.drivers = {1: bot}
	vd.rules = vd.rules.duplicate()                  # (cached .tres: never change the shared one)
	vd.rules.rival_cooldown = 1.0                    # a talkative rival, so the few dispute moments of 90 s are heard
	vd.rules.state_cooldown = 1.0
	vd.rules.chances = vd.rules.chances.duplicate()
	for t in VoiceRules.DISPUTE_TRIGGERS:
		vd.rules.chances[t] = 1.0
	var trace: PackedStringArray = []
	var trig: Dictionary = {}
	for k in 30 * 90:
		sim.set_command(0, pilot.command_for(sim, 0, DT))
		sim.set_command(1, bot.command_for(sim, 1, DT))
		sim.step()
		var evs: Array[Dictionary] = sim.drain_events()
		if with_director:
			for e in vd.step(sim, evs):
				trig[String(e["trigger"])] = int(trig.get(String(e["trigger"]), 0)) + 1
		if k % 30 == 0:
			trace.append("%.4f,%.4f,%.4f,%.4f" % [sim.trucks[0].z, sim.trucks[0].x, sim.trucks[1].z, sim.trucks[1].x])
	return ["|".join(trace).md5_text(), trig]


func test_voice_never_changes_the_race_and_off_says_nothing_new() -> void:
	# seed 4242, test track, traffic 2, 90 s, the "esquentado" profile + adaptation, Reika Nakamura's voice
	var with_voice: Array = _race(4242, true, true)
	var without: Array = _race(4242, true, false)
	check_eq(with_voice[0], without[0], "a mesma corrida com e sem o diretor de vozes (a voz nunca muda a simulacao)")
	var off: Array = _race(4242, false, true)
	var news: Array = (off[1] as Dictionary).keys().filter(func(t: String) -> bool: return t in VoiceRules.DISPUTE_TRIGGERS)
	check(news.is_empty(), "sem cerebro (interruptor desligado): nenhuma fala da disputa %s" % str(off[1]))
	var said: Array = (with_voice[1] as Dictionary).keys().filter(func(t: String) -> bool: return t in VoiceRules.DISPUTE_TRIGGERS)
	check(not said.is_empty(), "com cerebro: a chefe fala da disputa %s" % str(with_voice[1]))
