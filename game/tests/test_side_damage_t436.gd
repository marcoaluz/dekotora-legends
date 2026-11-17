extends TestCase
## T-436 (Marco, opcao a): encosto lateral entre caminhoes quase nao estraga peca; batida forte de verdade e insistir
## ainda quebram. Batida de frente/traseira e no transito nao mudaram. E a linha "as batidas custaram" do resultado
## (economia nova, reparo_tempo): pura (Economy.crash_shop, ResultText.crash_line) e com o GameState (EcoGame).

const IN_TREE := true
const DT: float = 1.0 / 30.0
const T0: int = 1_800_000_000


func _skirt_truck() -> TruckSim:
	var t := TruckSim.new()
	t.set_loadout([DamageModel.make_part("skirt_neon_twin", ["left", "right"], 120.0, 80.0, 10)] as Array[Dictionary])
	return t


## Two 12 t trucks side by side touching: `a` enters `b`'s lane with lateral speed `lat` (x/s) and both go 25 m/s
## (+ `dspeed` for `a`).
func _side_pair(lat: float, dspeed: float = 0.0) -> RaceSim:
	var track := Track.new()
	track.add_section(4000.0, 0.0)
	var sim := RaceSim.new(track)
	sim.add_truck(200.0, Lanes.X[1])
	sim.add_truck(200.0, Lanes.X[2])
	var skirt: Array[Dictionary] = [DamageModel.make_part("skirt_neon_twin", ["left", "right"], 120.0, 80.0, 10)]
	var skirt2: Array[Dictionary] = [DamageModel.make_part("skirt_neon_twin", ["left", "right"], 120.0, 80.0, 10)]
	sim.trucks[0].set_loadout(skirt)
	sim.trucks[1].set_loadout(skirt2)
	for t in sim.trucks:
		t.mass = 12000.0
		t.speed = 25.0
	sim.trucks[0].speed += dspeed
	sim.trucks[0].lane = 2
	sim.trucks[0].x = Lanes.X[2] - TruckSim.WIDTH_X + 0.03
	sim.trucks[0].lateral_vel = lat
	return sim


func test_side_mult_curve() -> void:
	check_near(Collision.side_damage_mult(3.5), Collision.SIDE_SOFT_MULT, 0.0001, "encosto: fracao pequena")
	check_near(Collision.side_damage_mult(Collision.SIDE_SOFT_DV), Collision.SIDE_SOFT_MULT, 0.0001, "limite do encosto")
	check_near(Collision.side_damage_mult(Collision.SIDE_HARD_DV), 1.0, 0.0001, "batida forte: dano cheio")
	check_near(Collision.side_damage_mult(20.0), 1.0, 0.0001, "acima do forte continua cheio")
	var mid: float = Collision.side_damage_mult((Collision.SIDE_SOFT_DV + Collision.SIDE_HARD_DV) * 0.5)
	check(mid > Collision.SIDE_SOFT_MULT and mid < 1.0, "no meio fica entre os dois (%.2f)" % mid)


func test_light_lane_change_contact_does_not_break() -> void:
	var sim: RaceSim = _side_pair(0.75)                      # 0,75 x/s = 5,4 m/s: a "fechada" tipica do rival
	var evs: Array[Dictionary] = sim.collision.resolve_trucks(sim.trucks, DT, sim.track)
	check_eq(evs.size(), 1, "houve batida lateral")
	var f: float = float(evs[0]["force"])
	check(f > 4.0 and f <= Collision.SIDE_SOFT_DV, "forca de troca de faixa (%.1f m/s)" % f)
	check_eq((evs[0]["broken_a"] as Array).size() + (evs[0]["broken_b"] as Array).size(), 0, "nenhuma peca quebrou")
	var full: float = DamageModel.impact_damage(f, 12000.0)
	check_near(float(evs[0]["damage_b"]), full * Collision.SIDE_SOFT_MULT, 0.01, "dano = %.0f%% do cheio" % (Collision.SIDE_SOFT_MULT * 100.0))
	check(float(sim.trucks[1].loadout[0]["dur"]) > 50.0, "saia so arranhou (%.0f de 80)" % float(sim.trucks[1].loadout[0]["dur"]))
	check_eq(sim.trucks[1].side_hits, 1, "conta a batida lateral")
	check_near(sim.trucks[1].side_scuff, Collision.SIDE_SOFT_MULT, 0.0001, "risca pouco o mural")
	check(int(evs[0]["shoved"]) == 1, "o empurrao continua igual (o outro vai para a faixa vizinha)")


func test_strong_side_hit_still_breaks() -> void:
	var sim: RaceSim = _side_pair(0.9, 7.0)                  # 6,5 m/s de lado + 7 m/s (25 km/h) a mais = ~14 m/s
	var evs: Array[Dictionary] = sim.collision.resolve_trucks(sim.trucks, DT, sim.track)
	check_eq(evs.size(), 1, "batida lateral")
	check(float(evs[0]["force"]) >= Collision.SIDE_HARD_DV, "forte (%.1f m/s)" % float(evs[0]["force"]))
	check("skirt_neon_twin" in (evs[0]["broken_b"] as Array), "a saia quebra na batida forte")
	check_near(sim.trucks[1].side_scuff, 1.0, 0.0001, "risca o mural inteiro")


func test_insisting_still_breaks() -> void:
	var t: TruckSim = _skirt_truck()
	var other := TruckSim.new()
	other.mass = 12000.0
	var n: int = 0
	while not bool(t.loadout[0]["broken"]) and n < 50:
		var dmg: float = DamageModel.impact_damage(5.5, other.mass) * Collision.side_damage_mult(5.5)
		DamageModel.apply_impact(t, "left", dmg, Collision.side_damage_mult(5.5))
		n += 1
	check(bool(t.loadout[0]["broken"]), "encostando de novo e de novo a saia quebra")
	check(n >= 3 and n <= 6, "depois de %d encostos (nem 1, nem infinito)" % n)


func test_front_rear_hit_unchanged() -> void:
	var track := Track.new()
	track.add_section(3000.0, 0.0)
	var sim := RaceSim.new(track)
	sim.add_truck(0.0, 0.0)
	sim.add_truck(8.0, 0.0)
	sim.trucks[0].speed = 30.0
	sim.trucks[1].speed = 15.0
	var m_back: float = sim.trucks[0].mass
	var m_front: float = sim.trucks[1].mass
	var evs: Array[Dictionary] = sim.collision.resolve_trucks(sim.trucks, DT, sim.track)
	check_eq(evs.size(), 1, "batida de traseira")
	check_near(float(evs[0]["damage_a"]), DamageModel.impact_damage(15.0, m_front), 0.01, "de tras: dano cheio")
	check_near(float(evs[0]["damage_b"]), DamageModel.impact_damage(15.0, m_back), 0.01, "da frente: dano cheio")
	check_near(sim.trucks[1].side_scuff, 0.0, 0.0001, "traseira nao risca mural")


func test_traffic_side_hit_unchanged() -> void:
	var t := TruckSim.new()
	DamageModel.apply_impact(t, "right", 30.0)               # resolve_traffic chama sem fracao: inteiro
	check_eq(t.side_hits, 1, "conta")
	check_near(t.side_scuff, 1.0, 0.0001, "risco inteiro (como antes)")


func test_duel_damage_is_deterministic() -> void:
	var states: Array[String] = []
	for run in 2:
		var route: RouteDef = load("res://data/routes/kanto_1_coast.tres") as RouteDef
		var track: Track = route.build_track()
		track.events = route.build_events(track, 5097)
		var sim := RaceSim.new(track, route.traffic, 5097)
		var drivers: Array[BotDriver] = []
		for i in 2:
			var g: Vector2 = StartGrid.slot(i, 2)
			sim.add_truck(g.x, g.y)
			var parts: Array[Dictionary] = [DamageModel.make_part("skirt_neon_twin", ["left", "right"], 120.0, 80.0, 10),
				DamageModel.make_part("boxlight_dash_l", ["left"], 20.0, 15.0, 5)]
			sim.trucks[i].set_loadout(parts)
			drivers.append(BotDriver.new(BotDriver.Difficulty.HARD, 100 + i, g.y, i == 1, i == 0))
		for k in 30 * 60:
			for i in 2:
				sim.set_command(i, drivers[i].command_for(sim, i, DT))
			sim.step()
		check(sim.trucks[0].side_hits + sim.trucks[1].side_hits > 0, "o rival encostou de lado no minuto medido")
		var s: String = ""
		for t in sim.trucks:
			s += "%d|%.4f|%.4f|%.4f;" % [t.side_hits, t.side_scuff, float(t.loadout[0]["dur"]), t.x]
		states.append(s)
	check_eq(states[0], states[1], "mesma semente = mesmo dano (%s)" % states[0])


# ---------------------------------------------------------------- result line

func test_crash_shop_pure() -> void:
	var p: EconomyParams = EconomyParams.current()
	var r: Dictionary = Economy.crash_shop([["comum", 6000, 0.0, 1.0], ["incomum", 20000, 0.2, 0.7],
		["rara", 30000, 0.5, 0.5], ["lendaria", 54000, 0.0, 0.1]], p)
	check_eq(int(r["parts"]), 3, "so as pecas que pioraram")
	var want: float = Economy.repair_minutes("comum", 6000, 1.0, p) + Economy.repair_minutes("incomum", 20000, 0.7, p) \
			+ Economy.repair_minutes("lendaria", 54000, 0.1, p)
	check_near(float(r["minutes"]), want, 0.001, "tempo = soma (um mecanico so)")
	check_eq(int(Economy.crash_shop([], p)["parts"]), 0, "nada")


func test_crash_line_text() -> void:
	check_eq(ResultText.crash_line({}), "", "economia desligada: sem linha")
	var s: String = ResultText.crash_line({"eco_crash": {"cargo_yen": 1200, "parts": 2, "minutes": 95.0}})
	check(s.begins_with(Tr.t("result.crash_cost", [""]).strip_edges()), "comeca com 'As batidas custaram' (%s)" % s)
	check(Tr.yen(1200) in s, "mostra o ¥ da carga")
	check(Tr.t("result.crash_n.many", [2]) in s, "2 pecas")
	check(EcoGame.wait_text(95 * 60) in s, "tempo da oficina")
	check_eq(ResultText.crash_line({"eco_crash": {"cargo_yen": 0, "parts": 0, "minutes": 0.0}}), Tr.t("result.crash_none"),
		"direcao limpa")
	var one: String = ResultText.crash_line({"eco_crash": {"cargo_yen": 0, "parts": 1, "minutes": 30.0}})
	check(Tr.t("result.crash_n.one", [1]) in one and not (Tr.yen(0) in one), "1 peca, sem carga")


func test_note_crash_cost_with_game_state() -> void:
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var f := EconomyFlags.new()
	EconomyFlags.use_for_tests(f)                            # everything off: no line
	gs.new_profile()
	var t0 := TruckSim.new()
	var r0: Dictionary = {"cargo_loss_yen": 500}
	EcoGame.note_crash_cost(gs, r0, t0)
	check(not r0.has("eco_crash"), "economia desligada: nada")
	f.set("reparo_tempo", true)
	EconomyFlags.use_for_tests(f)
	TimeProvider.fake_now = T0
	TimeProvider.fake_ticks = 0
	ClockGuard.reset_session()
	for id in ["skirt_neon_twin", "hub_chrome", "mural_koi"]:
		gs.add_owned(gs.part(id))
		gs.install(id)
	(gs.profile["owned"]["hub_chrome"] as Dictionary)["dur"] = 30.0    # already dented before the race: not this race's
	var t := TruckSim.new()
	t.set_loadout(gs.build_sim_loadout())
	for lp in t.loadout:
		if String(lp["id"]) == "skirt_neon_twin":
			lp["dur"] = 0.0
			lp["broken"] = true
	t.side_scuff = 1.0                                       # one full side hit: mural +0.1 scratch
	var res: Dictionary = {"cargo_loss_yen": 2300}
	EcoGame.note_crash_cost(gs, res, t)
	var c: Dictionary = res.get("eco_crash", {})
	check_eq(int(c.get("cargo_yen", -1)), 2300, "carga = a linha do recibo")
	var installed_mural: bool = gs.installed_part_defs().any(func(d: PartDef) -> bool: return String(d.id) == "mural_koi")
	check(installed_mural, "mural instalado no teste")
	check_eq(int(c.get("parts", -1)), 2 if installed_mural else 1, "saia quebrada (+ mural riscado), calota ja vinha amassada")
	var skirt: PartDef = gs.part("skirt_neon_twin")
	check(float(c.get("minutes", 0.0)) >= Economy.repair_minutes(String(skirt.rarity), skirt.price, 1.0, EconomyParams.current()),
		"tempo inclui a saia inteira (%.0f min)" % float(c.get("minutes", 0.0)))
	EconomyFlags.reset_cache()
	TimeProvider.reset_fakes()
	ClockGuard.reset_session()
	gs.new_profile()
