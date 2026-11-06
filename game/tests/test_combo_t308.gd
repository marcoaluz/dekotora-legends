extends TestCase
## T-308 etapa 2 (A1-A4): style combo (StyleCombo, pure observer: pass, close pass, very close, far lane does not
## count, tunnel x2, rival/boss, drift, clean streak, any hit breaks), the style bonus in the result (only on a win,
## capped), the observer never changes the simulation, the dramatic pause timeline (offline scale, online = 1,
## cooldown) and the new rival voice triggers (retake after being passed, reactions to the player's close pass,
## scrape and combo) that reuse the existing lines.

const IN_TREE := true


func _sim(traffic: bool = true) -> RaceSim:
	var s := RaceSim.new(Track.make_test_track(), TrafficSim.Density.LIGHT if traffic else -1, 7)
	s.add_truck(100.0, 0.0)
	if traffic:
		s.traffic.cars.clear()
	return s


func _car(s: RaceSim, z: float, x: float, speed: float = 15.0) -> TrafficSim.Car:
	var c := TrafficSim.Car.new()
	c.z = z
	c.x = x
	c.speed = speed
	s.traffic.cars.append(c)
	return c


## Truck at 25 m/s drives past a car at 15 m/s; returns the combo events.
func _drive_past(s: RaceSim, combo: StyleCombo, car_x: float) -> Array[Dictionary]:
	var t: TruckSim = s.trucks[0]
	t.speed = 25.0
	var c: TrafficSim.Car = _car(s, t.z + 20.0, car_x)
	var out: Array[Dictionary] = []
	for i in 150:
		t.z += t.speed / 30.0
		c.z += c.speed / 30.0
		out.append_array(combo.step(s, [], 1.0 / 30.0))
	return out


func _combo(s: RaceSim, tunnels: Array[Vector2] = [], boss: int = -1) -> StyleCombo:
	var c := StyleCombo.new()
	c.setup(s.trucks.size(), tunnels, boss)
	return c


func _gains(evs: Array[Dictionary]) -> Array:
	return evs.filter(func(e: Dictionary) -> bool: return String(e["type"]) == "combo" and String(e["why"]) != "clean")


func test_passes_close_passes_and_far_lane() -> void:
	var s: RaceSim = _sim()
	var c: StyleCombo = _combo(s)
	var g: Array = _gains(_drive_past(s, c, 0.5))
	check_eq(g.size(), 1, "carro na faixa ao lado = 1 ultrapassagem")
	check_eq(String(g[0]["why"]), "pass", "normal")
	check_eq(int(g[0]["gain"]), 1, "+1")
	g = _gains(_drive_past(s, c, 0.38))
	check_eq(String(g[0]["why"]), "close", "rente (%.2f m)" % StyleCombo.gap_m(0.38, TrafficSim.CAR_WIDTH_X))
	check_eq(int(g[0]["gain"]), 3, "rente +3")
	check(not bool(g[0]["very"]), "rente mas nao muito")
	g = _gains(_drive_past(s, c, 0.36))
	check(bool(g[0]["very"]), "muito rente = pausa dramatica")
	check_eq(int(g[0]["value"]), 7, "corrente soma 1 + 3 + 3")
	check(_gains(_drive_past(s, c, 1.0)).is_empty(), "duas faixas longe nao conta")
	check(c.best_of(0) >= 7, "melhor corrente (%d)" % c.best_of(0))


func test_car_that_stays_ahead_does_not_count() -> void:
	var s: RaceSim = _sim()
	var c: StyleCombo = _combo(s)
	var t: TruckSim = s.trucks[0]
	t.speed = 20.0
	var car: TrafficSim.Car = _car(s, t.z + 2.0, 0.5, 26.0)      # alongside, then pulls away
	var evs: Array[Dictionary] = []
	for i in 120:
		t.z += t.speed / 30.0
		car.z += car.speed / 30.0
		evs.append_array(c.step(s, [], 1.0 / 30.0))
	check(_gains(evs).is_empty(), "carro que vai embora na frente nao conta")


func test_tunnel_doubles_and_hits_break() -> void:
	var s: RaceSim = _sim()
	var c: StyleCombo = _combo(s, [Vector2(0.0, 5000.0)])
	var g: Array = _gains(_drive_past(s, c, 0.38))
	check(bool(g[0]["tunnel"]), "dentro do tunel")
	check_eq(int(g[0]["gain"]), 6, "rente no tunel = x2")
	var br: Array[Dictionary] = c.step(s, [{"type": "traffic", "truck": 0, "force": 3.0}], 1.0 / 30.0)
	check_eq(String(br[0]["type"]), "combo_break", "batida quebra a corrente")
	check_eq(int(br[0]["value"]), 6, "valor perdido")
	check_eq(c.chains[0].value, 0, "zerou")
	check_eq(c.best_of(0), 6, "o melhor fica")
	check(c.step(s, [{"type": "event_cone", "truck": 0}], 1.0 / 30.0).is_empty(), "corrente zerada: nada a anunciar")


func test_rival_boss_drift_and_clean() -> void:
	var s: RaceSim = _sim(false)
	s.add_truck(50.0, 0.5)
	s.trucks[1].is_bot = true
	var c: StyleCombo = _combo(s, [], 1)
	var e: Array[Dictionary] = c.step(s, [{"type": "overtake", "truck": 0, "over": 1}], 1.0 / 30.0)
	check_eq(String(e[0]["why"]), "boss", "passou o chefe")
	check_eq(int(e[0]["gain"]), 5, "+5")
	check(c.step(s, [{"type": "overtake", "truck": 1, "over": 0}], 1.0 / 30.0).is_empty(), "bot nao faz combo")
	var t: TruckSim = s.trucks[0]
	t.speed = 25.0
	t.skid = 0.8
	var drift: int = 0
	var clean: int = 0
	for i in 15 * 30 + 2:
		for ev in c.step(s, [], 1.0 / 30.0):
			drift += 1 if String(ev["why"]) == "drift" else 0
			clean += 1 if String(ev["why"]) == "clean" else 0
	check(drift >= 14 and drift <= 15, "pneu cantando na curva: +1 por segundo (%d)" % drift)
	check_eq(clean, 1, "15 s sem bater: +1")
	t.escaping = true
	var before: int = c.chains[0].value
	for i in 60:
		c.step(s, [], 1.0 / 30.0)
	check_eq(c.chains[0].value, before, "perdeu a faixa: a raspada nao conta")


func test_style_bonus_only_on_a_win_and_capped() -> void:
	check_eq(StyleCombo.bonus_for(10), 1200, "120 por ponto")
	check_eq(StyleCombo.bonus_for(400), StyleCombo.BONUS_MAX, "teto")
	var res: Dictionary = {"outcome": "win", "pay": 50000}
	StyleCombo.apply_to_result(res, 20)
	check_eq(int(res["pay"]), 52400, "bonus no pagamento")
	check_eq(int(res["style_bonus"]), 2400, "bonus guardado")
	StyleCombo.apply_to_result(res, 20)
	check_eq(int(res["pay"]), 52400, "nao soma duas vezes")
	var lose: Dictionary = {"outcome": "lose_rival", "pay": 0}
	StyleCombo.apply_to_result(lose, 30)
	check_eq(int(lose["pay"]), 0, "derrota nao paga bonus")
	check_eq(int(lose["style_best"]), 30, "mas mostra o combo")
	check_eq(StyleCombo.milestone(4, 5), 5, "x5")
	check_eq(StyleCombo.milestone(8, 11), 10, "pulou para x10")
	check_eq(StyleCombo.milestone(5, 7), 0, "sem marco")


func test_observer_never_changes_the_simulation() -> void:
	var a := RaceSim.new(Track.make_test_track(), TrafficSim.Density.NORMAL, 11)
	var b := RaceSim.new(Track.make_test_track(), TrafficSim.Density.NORMAL, 11)
	# T-312: the bot starts 40 m ahead in the next lane. Side by side at the same z (the old setup) the bot leans on
	# the player three times in the first 18 s and pushes it to the shoulder below MIN_SPEED: every touch breaks the
	# chain (correct), so nothing could be counted there.
	for s in [a, b]:
		s.add_truck(0.0, 0.0)
		s.add_truck(40.0, 0.5)
		s.trucks[1].is_bot = true
	var bots: Array[BotDriver] = [BotDriver.new(1, 5, 0.5), BotDriver.new(1, 5, 0.5)]
	var c: StyleCombo = _combo(a)
	var gains: int = 0
	var hits: int = 0
	for i in 900:
		var k: int = 0
		for s in [a, b]:
			s.set_command(0, Commands.make(0.0, 1.0, 0.0))
			s.set_command(1, bots[k].command_for(s, 1, RaceSim.FIXED_DT))
			s.step()
			var evs: Array[Dictionary] = s.drain_events()
			if s == a:
				gains += c.step(s, evs).size()
				for e in evs:
					hits += 1 if String(e["type"]) in ["truck", "traffic", "event_cone", "event_scrape", "event_obstacle"] else 0
			k += 1
	check_near(a.trucks[0].z, b.trucks[0].z, 1e-6, "mesma posicao com e sem combo")
	check_near(a.trucks[1].x, b.trucks[1].x, 1e-6, "bot igual")
	check_eq(a.traffic.cars.size(), b.traffic.cars.size(), "transito igual")
	check_eq(hits, 0, "corrida limpa (nada quebra a corrente)")
	check(gains > 0, "o combo contou algo em 30 s (%d)" % gains)


func test_dramatic_pause_is_presentation_only() -> void:
	check_eq(DramaticPause.scale_at(0.1), 0.0, "congela 0,2 s")
	check_eq(DramaticPause.scale_at(0.3), DramaticPause.SLOW_SCALE, "camera lenta")
	check_eq(DramaticPause.scale_at(2.0), 1.0, "volta ao normal")
	var p := DramaticPause.new()
	check(p.trigger(), "dispara")
	check(not p.trigger(), "nao dispara de novo durante a pausa")
	var sim_t: float = 0.0
	for i in 60:
		sim_t += (1.0 / 60.0) * p.advance(1.0 / 60.0)
	# T-312: expected = the integral of scale_at over 1 s: freeze 0 + slow SLOW_S * SLOW_SCALE + ease (smoothstep from
	# SLOW_SCALE to 1 averages the midpoint) + the rest at 1 = 0.485 s with today's numbers (the old 0.5..0.8 window
	# forgot that the ease is slow too). 60 Hz frames sample the start of each frame: a little less.
	var want: float = DramaticPause.SLOW_S * DramaticPause.SLOW_SCALE \
			+ DramaticPause.EASE_S * (DramaticPause.SLOW_SCALE + 1.0) * 0.5 \
			+ (1.0 - DramaticPause.FREEZE_S - DramaticPause.SLOW_S - DramaticPause.EASE_S)
	check(sim_t < 1.0 - DramaticPause.FREEZE_S, "1 s real = menos tempo de corrida (%.2f)" % sim_t)
	check_near(sim_t, want, 0.03, "tempo de corrida em 1 s real = linha do tempo da pausa")
	check(not p.trigger(), "recarga de %.0f s" % DramaticPause.COOLDOWN_S)
	for i in 6 * 60:
		p.advance(1.0 / 60.0)
	check(p.trigger(), "depois da recarga dispara")
	var on := DramaticPause.new()
	on.online = true
	on.trigger()
	check_eq(on.advance(0.05), 1.0, "online nunca muda o tempo (so a camera)")
	check(on.strength() > 0.0, "online ainda tem o soco da camera")


func test_meter_milestone_and_texts() -> void:
	var m := ComboMeter.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(m)
	check_eq(m.on_combo({"value": 3, "gain": 3, "why": "close"}), 0, "x3 sem marco")
	check_eq(m.on_combo({"value": 5, "gain": 2, "why": "pass"}), 5, "x5 = marco")
	check_eq(m.flare_value, 5, "brilho do marco x5")
	m.on_break({"value": 5})
	check_eq(m.value, 0, "quebrou")
	check(ComboMeter.reason_text("close", 3, false, true).contains("x2"), "texto do tunel")
	check(ComboMeter.reason_text("boss", 5, false, false).begins_with("+5"), "texto do chefe")
	m.get_parent().remove_child(m)
	m.free()


func test_rival_voice_retake_and_reactions() -> void:
	var s := RaceSim.new(Track.make_test_track(), -1, 3)
	s.add_truck(200.0, 0.0)
	s.add_truck(190.0, 0.5)
	s.trucks[1].is_bot = true
	var vt := VoiceTriggers.new()
	var out: Array[Dictionary] = []
	vt.from_events(s, [{"type": "overtake", "truck": 0, "over": 1}], out)
	check(out.any(func(r: Dictionary) -> bool: return String(r["trigger"]) == "overtaken"), "rival reage ao ser passado")
	out.clear()
	s.time = 10.0
	vt.from_events(s, [{"type": "overtake", "truck": 1, "over": 0}], out)
	check(out.any(func(r: Dictionary) -> bool: return String(r["trigger"]) == "retake"), "passou de volta = retake")
	out.clear()
	vt.from_events(s, [{"type": "combo", "truck": 0, "value": 4, "gain": 3, "why": "close", "very": false}], out)
	check(out.any(func(r: Dictionary) -> bool: return String(r["trigger"]) == "rival_close_pass"), "rival comenta a ultrapassagem rente")
	out.clear()
	vt.from_events(s, [{"type": "event_scrape", "truck": 0, "force": 1.0}], out)
	check(out.any(func(r: Dictionary) -> bool: return String(r["trigger"]) == "rival_scrape"), "rival ri da raspada")
	out.clear()
	vt.from_events(s, [{"type": "combo", "truck": 0, "value": 10, "gain": 1, "why": "pass", "very": false}], out)
	check(out.any(func(r: Dictionary) -> bool: return String(r["trigger"]) == "rival_combo"), "rival reage ao combo x10")
	for t in ["retake", "rival_close_pass", "rival_scrape", "rival_combo"]:
		check(t in VoiceRules.TRIGGERS, "gatilho %s registrado" % t)
		for vid in VoiceBank.voice_ids():
			check(not VoiceBank.candidates(vid, t, true).is_empty(), "%s tem fala em %s" % [t, vid])
