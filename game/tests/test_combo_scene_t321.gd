extends TestCase
## T-321 (T-308 etapa 2 ligada na corrida): the style combo counts in the REAL race scene (race3d.tscn) and resets on a
## hit, the HUD meter appears/disappears (and Opções hides it), the dramatic pause only delays the ticks (the
## simulation is the same), vibration follows Opções, the combo meter has its own place on the HUD (PC and phone),
## the server room counts the combo the same way every time and puts the best chain in the result, and the rival
## reacts at x5, x10, x20.

const IN_TREE := true


func _race(route_id: String = "") -> Node:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.new_profile()
	gs.pending_route = load("res://data/routes/%s.tres" % route_id) as RouteDef if route_id != "" else null
	gs.pending_contract = {}
	var scene: Node = (load("res://scenes/race/race3d.tscn") as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(scene)
	return scene


## Quick race ready to drive: no countdown, no traffic, the bots 2 km ahead (they would lean on the player at the
## start and break the chain, see T-312), autoplay = full throttle straight.
func _ready_to_drive(race: Node) -> TruckSim:
	var sim: RaceSim = race.sim
	race._countdown = 0.0
	race._autoplay = true
	if race._intro != null and race._intro.running():
		race._intro.skip()
		race._countdown = 0.0
	sim.traffic.cars.clear()
	var t: TruckSim = sim.trucks[race.player]
	for k in sim.trucks.size():
		if k != race.player:
			sim.trucks[k].z = t.z + 2000.0 + 40.0 * k
	t.speed = 25.0
	return t


func _car(sim: RaceSim, z: float, x: float, speed: float) -> TrafficSim.Car:
	var c := TrafficSim.Car.new()
	c.z = z
	c.x = x
	c.speed = speed
	c.cruise = speed
	c.timer = 999.0                                  # never changes lane on its own
	var best: int = 0
	for i in TrafficSim.LANES.size():
		if absf(TrafficSim.LANES[i] - x) < absf(TrafficSim.LANES[best] - x):
			best = i
	c.lane = best
	sim.traffic.cars.append(c)
	return c


func _frames(race: Node, n: int, dt: float = 1.0 / 60.0) -> void:
	for i in n:
		race._process(dt)


func test_combo_counts_in_the_race_and_resets_on_a_hit() -> void:
	var race: Node = _race()
	check(race._dopamine != null and race._dopamine.combo != null, "corrida offline tem o combo ligado")
	if race._dopamine == null:
		race.free()
		return
	var sim: RaceSim = race.sim
	var t: TruckSim = _ready_to_drive(race)
	var meter: ComboMeter = race._hud.combo
	check(meter != null and meter.visible, "o medidor esta no HUD (opcao ligada)")
	check(not meter.showing(), "sem corrente: o medidor nao aparece")
	var side_x: float = t.x + (0.5 if t.x <= 0.0 else -0.5)
	_car(sim, t.z + t.length + 12.0, side_x, 12.0)
	_frames(race, 240)
	var ch: StyleCombo.Chain = race._dopamine.combo.chains[race.player]
	check(ch.passes >= 1, "a cena contou a ultrapassagem do carro na faixa ao lado (%d)" % ch.passes)
	check(ch.value >= 1, "corrente subiu (x%d)" % ch.value)
	check_eq(meter.value, ch.value, "o HUD mostra o mesmo numero da corrente")
	check(meter.showing(), "o medidor apareceu")
	var before: int = ch.value
	_car(sim, t.z + t.length + 6.0, t.x, 2.0)       # parado na faixa do jogador: batida
	var hit: bool = false
	for i in 180:
		race._process(1.0 / 60.0)
		if ch.value == 0:
			hit = true
			break
	check(hit, "a batida zerou a corrente")
	check_eq(meter.value, 0, "o HUD zerou")
	check_eq(meter.showing(), before >= StyleCombo.BREAK_MIN, "COMBO PERDIDO so de x%d para cima (era x%d)" % [StyleCombo.BREAK_MIN, before])
	check_eq(race._dopamine.combo.best_of(race.player), maxi(before, ch.best), "o melhor combo fica guardado")
	meter._process(ComboMeter.BREAK_S + 0.1)
	check(not meter.showing(), "depois do aviso o medidor some")
	var res: Dictionary = sim.result_for(race.player)
	race._dopamine.apply_result(res)
	check_eq(int(res["style_best"]), race._dopamine.combo.best_of(race.player), "o resultado leva o melhor combo")
	check_eq(int(res["style_bonus"]), 0, "sem vitoria: sem bonus")
	race.free()


func test_dramatic_pause_holds_ticks_but_not_the_simulation() -> void:
	var race: Node = _race()
	if race._dopamine == null:
		race.free()
		return
	var sim: RaceSim = race.sim
	_ready_to_drive(race)
	_frames(race, 10)
	var d: RaceDopamine = race._dopamine
	check(d.pause.enabled, "pausa ligada nas opcoes")
	check(d.pause.trigger(), "pausa disparou")
	var tick0: int = sim.tick
	_frames(race, 9)                                 # 0,15 s: dentro do congelamento de 0,2 s
	check_eq(sim.tick, tick0, "congelado: nenhum tick no congelamento")
	check(race._fov_punch > 0.0, "a camera leva o soco (FOV menor)")
	_frames(race, 60)
	check(sim.tick > tick0 + 10, "depois volta a andar (%d ticks)" % (sim.tick - tick0))
	check(not d.pause.active(), "a pausa acabou em 1 s")
	race.free()
	# Same commands per tick, with and without a pause in the middle: the same race tick by tick.
	var a := RaceSim.new(Track.make_test_track(), TrafficSim.Density.NORMAL, 21)
	var b := RaceSim.new(Track.make_test_track(), TrafficSim.Density.NORMAL, 21)
	for s in [a, b]:
		s.add_truck(0.0, 0.0)
		s.add_truck(40.0, 0.5)
		s.trucks[1].is_bot = true
	var bots: Array[BotDriver] = [BotDriver.new(1, 5, 0.5), BotDriver.new(1, 5, 0.5)]
	var p := DramaticPause.new()
	var acc: float = 0.0
	var frame: int = 0
	while a.tick < 300:
		if frame == 40:
			p.trigger()
		acc += (1.0 / 60.0) * p.advance(1.0 / 60.0)
		while acc >= RaceSim.FIXED_DT and a.tick < 300:
			acc -= RaceSim.FIXED_DT
			_tick(a, bots[0])
		frame += 1
	while b.tick < 300:
		_tick(b, bots[1])
	check(frame > 600 + 20, "com a pausa levou mais quadros (%d)" % frame)
	for k in 2:
		check_near(a.trucks[k].z, b.trucks[k].z, 1e-6, "caminhao %d na mesma posicao" % k)
		check_near(a.trucks[k].speed, b.trucks[k].speed, 1e-6, "caminhao %d na mesma velocidade" % k)
	check_eq(a.traffic.cars.size(), b.traffic.cars.size(), "transito igual")


func _tick(s: RaceSim, bot: BotDriver) -> void:
	var steer: float = 0.4 if (s.tick / 60) % 3 == 1 else 0.0
	s.set_command(0, Commands.make(steer, 1.0, 0.0))
	s.set_command(1, bot.command_for(s, 1, RaceSim.FIXED_DT))
	s.step()
	s.drain_events()


func test_options_turn_off_the_pause_and_the_meter() -> void:
	var drama: bool = Settings.fx_drama
	var hud_on: bool = Settings.combo_hud
	Settings.fx_drama = false
	Settings.combo_hud = false
	var race: Node = _race()
	if race._dopamine != null:
		check(not race._dopamine.pause.enabled, "Pausa dramatica desligada")
		check(not race._dopamine.pause.trigger(), "nao dispara")
		check(not race._hud.combo.visible, "Combo na tela desligado: medidor escondido")
		check(race._dopamine.combo != null, "o combo continua contando (bonus)")
	race.free()
	Settings.fx_drama = drama
	Settings.combo_hud = hud_on


func test_vibration_follows_the_option() -> void:
	var was: bool = Settings.haptics
	var d := RaceDopamine.new()
	d.quiet = true
	d.player = 0
	var milestone := {"type": "combo", "truck": 0, "value": 5, "gain": 3, "why": "close", "very": false}
	Settings.haptics = false
	Haptics.last_ms = -1
	d.on_event(milestone)
	check_eq(Haptics.last_ms, 0, "vibracao desligada: 0 ms")
	Settings.haptics = true
	d.on_event({"type": "combo", "truck": 0, "value": 10, "gain": 5, "why": "close", "very": false})
	check(Haptics.last_ms > 0, "vibracao ligada: pulso no marco x10 (%d ms)" % Haptics.last_ms)
	Haptics.last_ms = -1
	d.on_event({"type": "combo", "truck": 1, "value": 15, "gain": 5, "why": "close", "very": false})
	check_eq(Haptics.last_ms, -1, "combo de outro caminhao nao vibra")
	d.free()
	Settings.haptics = was


func test_meter_has_its_own_place_on_pc_and_phone() -> void:
	var pc := HudLayout.new()
	pc.size = Vector2(480, 270)
	pc.compute()
	_check_combo_place(pc, Rect2(Vector2.ZERO, pc.size), "PC")
	check_near(pc.combo_s, HudLayout.TOP_K_PC, 0.001, "PC: escala base dos paineis de cima (T-362: 0,9)")
	for ts in [0.7, 1.0, 1.5]:
		var l := HudLayout.new()
		l.size = Vector2(600, 270)                     # 2400x1080
		l.touch = true
		l.want_scale = 1.25
		l.inset_l = 22.0
		l.buttons = TouchControls.button_layout(l.size, ts)
		l.compute()
		_check_combo_place(l, Rect2(22.0, 0.0, l.size.x - 22.0, l.size.y), "celular botoes %.1f" % ts)
		check(l._clear(l.combo_rect()), "celular %.1f: longe dos botoes de toque" % ts)
		if is_equal_approx(ts, 1.0):
			check(l.combo_s >= 1.1, "celular: quase o tamanho das outras pecas (%.2f; cede um pouco ao aviso de evento)" % l.combo_s)
	var l2 := HudLayout.new()
	l2.size = Vector2(480, 270)                        # celular 16:9
	l2.touch = true
	l2.want_scale = 1.25
	l2.buttons = TouchControls.button_layout(l2.size, 1.0)
	l2.compute()
	_check_combo_place(l2, Rect2(Vector2.ZERO, l2.size), "celular 16:9")
	check(l2._clear(l2.combo_rect()), "16:9: longe dos botoes")


func _check_combo_place(l: HudLayout, area: Rect2, tag: String) -> void:
	var r: Rect2 = l.combo_rect()
	check(area.grow(0.01).encloses(r), "%s: combo dentro da tela %s" % [tag, r])
	var others: Array[Rect2] = l.cluster_rects()
	others.append_array(l.warning_rects())
	others.append_array([l.clocks_rect(), l.mirror_rect(), l.radar, Rect2(l.pos_at, HudLayout.POS * l.s)])
	for o in others:
		check(not r.intersects(o), "%s: combo %s nao cobre %s" % [tag, r, o])
	check(r.position.x >= l.size.x * 0.5 + HudLayout.TRUCK_HALF_W, "%s: combo fora da coluna do caminhao" % tag)


func _server_room(seed_: int) -> Room:
	var r := Room.new("CMB321")
	r.add_member(100, "Ana", "ANA22222", {"parts": [], "engine": "eng_i6_std", "turbo": "turbo_none", "exhaust": "exh_std",
		"jake": false, "paint": "#d1303f", "systems": {"engine": 100.0, "steering": 100.0}})
	r.set_rules(100, {"bots": 0, "events": false})
	r.set_ready(100, true)
	r.try_start(100, seed_)
	r.state = Protocol.RoomState.RACING
	r.apply_command(100, 1, 0.0, 1.0, 0.0, false)
	return r


## Online: the server counts the combo (the client only shows it); same seed = same combo events.
func test_server_counts_the_combo_deterministically() -> void:
	var logs: Array[String] = []
	for run in 2:
		var r: Room = _server_room(9)
		var t: TruckSim = r.sim.trucks[0]
		r.sim.traffic.cars.clear()
		t.speed = 25.0
		_car(r.sim, t.z + t.length + 12.0, t.x + (0.5 if t.x <= 0.0 else -0.5), 12.0)
		var combos: Array[String] = []
		for i in 200:
			r.step_tick()
			for e in r.drain_events():
				if String(e["type"]) in ["combo", "combo_break"]:
					combos.append(JSON.stringify(e))
		check(not combos.is_empty(), "o servidor mandou eventos de combo (%d)" % combos.size())
		check(combos.any(func(s: String) -> bool: return s.contains("\"why\":\"pass\"")), "a ultrapassagem contou no servidor")
		r._finish()
		var res: Dictionary = r.results[100]
		check(int(res.get("style_best", 0)) >= 1, "o resultado do servidor leva o melhor combo (x%d)" % int(res.get("style_best", 0)))
		check(res.has("style_bonus"), "e o bonus (0 sem vitoria)")
		logs.append("|".join(PackedStringArray(combos)))
	check_eq(logs[0], logs[1], "mesma semente = mesmos eventos de combo")


func test_rival_reacts_at_x5_x10_x20() -> void:
	check_eq(VoiceTriggers.combo_level(4), 0, "x4: nada")
	check_eq(VoiceTriggers.combo_level(5), 1, "x5")
	check_eq(VoiceTriggers.combo_level(10), 2, "x10")
	check_eq(VoiceTriggers.combo_level(19), 2, "x19 ainda x10")
	check_eq(VoiceTriggers.combo_level(20), 3, "x20")
	var s := RaceSim.new(Track.make_test_track(), -1, 3)
	s.add_truck(200.0, 0.0)
	s.add_truck(190.0, 0.5)
	s.trucks[1].is_bot = true
	var vt := VoiceTriggers.new()
	for v in [[5, 2, true], [7, 2, false], [10, 3, true], [15, 5, false], [21, 3, true]]:
		var out: Array[Dictionary] = []
		vt.from_events(s, [{"type": "combo", "truck": 0, "value": v[0], "gain": v[1], "why": "pass", "very": false}], out)
		var said: bool = out.any(func(r: Dictionary) -> bool: return String(r["trigger"]) == "rival_combo")
		check_eq(said, bool(v[2]), "combo x%d: rival reage = %s" % [v[0], str(v[2])])
