extends TestCase
## T-606 (PROMPT 32 Parte 2; docs/CORRIDA_E_CHEFES.md 5): weighty overtakes (switch corrida_intensa). The simulation
## classifies each overtake between trucks by the smallest side clearance (clean > 1.5 m, tight < 0.9 m, forced = contact),
## the combo counts it by its kind, the forced one costs a little cargo, and the HUD pressure arc / slipstream sign.

const IN_TREE := true


func _sim2(x0: float, x1: float, dz: float) -> RaceSim:
	var sim := RaceSim.new()
	sim.add_truck(100.0, x0)
	sim.add_truck(100.0 + dz, x1)
	return sim


func test_kinds_by_side_clearance() -> void:
	for c in [[0.6, "clean"], [0.43, "tight"], [0.5, "normal"]]:    # next lane centre = 1.08 m: "normal" (no band)
		var sim := _sim2(0.0, float(c[0]), 0.0)
		var pk := PassKinds.new()
		pk.observe(sim, [])
		var e: Dictionary = {"type": "overtake", "truck": 1, "over": 0}
		pk.classify(sim, e)
		check_eq(String(e["kind"]), String(c[1]), "x a %.2f: folga %.2f m = %s" % [float(c[0]), float(e["clear_m"]), c[1]])
	var s2 := _sim2(0.0, 0.5, 0.0)
	var pk2 := PassKinds.new()
	pk2.observe(s2, [{"type": "truck", "a": 0, "b": 1}])
	var before: float = s2.trucks[1].cargo_penalty
	var ef: Dictionary = {"type": "overtake", "truck": 1, "over": 0}
	pk2.classify(s2, ef)
	check_eq(String(ef["kind"]), "forced", "encostou durante a passada: forçada (mesmo com folga depois)")
	check_near(s2.trucks[1].cargo_penalty - before, PassKinds.FORCED_CARGO_LOSS, 0.0001, "forçada custa 1% de carga a quem passou")
	check_near(s2.trucks[0].cargo_penalty, 0.0, 0.0001, "quem foi passado não paga")


func test_no_overtake_no_cost_and_far_pairs_forget() -> void:
	var sim := _sim2(0.0, 0.4, 0.0)
	var pk := PassKinds.new()
	pk.observe(sim, [{"type": "truck", "a": 0, "b": 1}])
	check_near(sim.trucks[1].cargo_penalty, 0.0, 0.0001, "tentou e não passou: nada cobrado")
	sim.trucks[1].z = 100.0 + 60.0
	pk.observe(sim, [])
	var e: Dictionary = {"type": "overtake", "truck": 1, "over": 0}
	pk.classify(sim, e)
	check(String(e["kind"]) == "clean" and float(e["clear_m"]) < 0.0, "longe demais: o par recomeça (sem medida nem contato)")


func test_real_sim_overtake_gets_a_kind_only_with_the_switch() -> void:
	for on in [false, true]:
		var sim := _sim2(-0.5, 0.5, -20.0)                 # truck 1 starts 20 m behind, two lanes away
		if on:
			sim.pass_kinds = PassKinds.new()
		sim.trucks[0].speed = 18.0
		sim.trucks[1].speed = 30.0
		var kind: String = "-"
		for i in 300:
			sim.set_command(0, Commands.make(0.0, 0.3, 0.0))
			sim.set_command(1, Commands.make(0.0, 1.0, 0.0))
			sim.step()
			for e in sim.drain_events():
				if String(e["type"]) == "overtake" and int(e["truck"]) == 1:
					kind = String(e.get("kind", "(nenhum)"))
		check_eq(kind, "clean" if on else "(nenhum)", "ultrapassagem real a duas faixas: %s" % ("limpa" if on else "sem tipo (desligado)"))


func test_combo_by_kind() -> void:
	var sim := _sim2(0.0, 0.5, 10.0)
	for c in [["", StyleCombo.RIVAL_POINTS], ["clean", StyleCombo.RIVAL_POINTS],
			["tight", StyleCombo.RIVAL_POINTS + StyleCombo.TIGHT_BONUS], ["forced", StyleCombo.RIVAL_POINTS - StyleCombo.FORCED_MINUS]]:
		var combo := StyleCombo.new()
		combo.setup(2)
		var e: Dictionary = {"type": "overtake", "truck": 1, "over": 0}
		if String(c[0]) != "":
			e["kind"] = c[0]
		var evs: Array[Dictionary] = [e]
		var gain: int = 0
		for o in combo.step(sim, evs):
			if String(o.get("why", "")) == "rival":
				gain = int(o["gain"])
		check_eq(gain, int(c[1]), "combo da ultrapassagem %s" % (c[0] if c[0] != "" else "sem tipo (desligado)"))


func test_pressure_arc_and_slipstream_sign() -> void:
	var sim := _sim2(0.0, 0.0, -14.0 - Collision.LEN)    # he is 14 m behind, same lane
	var w := IntenseHud.new()
	for i in 30:
		w.step(sim, 0, 1.0 / 30.0)
	check_near(w.red, 0.0, 0.0001, "1 s atrás: ainda não acende (precisa de 1,5 s)")
	for i in 60:
		w.step(sim, 0, 1.0 / 30.0)
	check(w.red > 0.5, "mais de 1,5 s colado atrás: arco vermelho enchendo (%.2f)" % w.red)
	check_near(w.orange, 0.0, 0.0001, "ninguém à sua frente: sem laranja")
	sim.trucks[1].z = 100.0 + Collision.LEN + 10.0       # now he is 10 m ahead: you are glued
	for i in 90:
		w.step(sim, 0, 1.0 / 30.0)
	check(w.orange > 0.5 and w.red < 0.01, "você colado nele: laranja; o vermelho some sozinho")
	sim.trucks[0].draft = 0.8
	w.step(sim, 0, 1.0 / 30.0)
	check(w.draft > 0.5, "vácuo da física ativo: ícone de vento aceso")
	sim.trucks[1].x = 0.9                                 # two lanes away: no pressure
	for i in 60:
		w.step(sim, 0, 1.0 / 30.0)
	check(w.orange < 0.01, "a duas faixas: não conta")
	w.free()


func test_attach_only_with_the_switch() -> void:
	var host := Node.new()
	Engine.get_main_loop().root.add_child(host)
	var sim := _sim2(0.0, 0.5, 0.0)
	EconomyFlags.use_for_tests(EconomyFlags.new())
	check(RaceIntense.attach(host, sim, 0, null, false) == null and sim.pass_kinds == null, "desligado: nada (corrida de antes)")
	var f := EconomyFlags.new()
	f.corrida_intensa = true
	EconomyFlags.use_for_tests(f)
	var r: RaceIntense = RaceIntense.attach(host, sim, 0, null, false)
	check(r != null and sim.pass_kinds != null, "ligado: a simulação classifica as ultrapassagens")
	r.on_event({"type": "overtake", "truck": 0, "over": 1, "kind": "tight"})
	r.on_event({"type": "overtake", "truck": 1, "over": 0, "kind": "forced"})
	check(r.bands == ["tight"], "faixa só da SUA ultrapassagem")
	sim.trucks[0].draft = 0.9
	r.set("_fx_speed", true)
	for i in 30:
		r.update(1.0 / 30.0)
	check_near(r.fov_offset(), RaceIntense.FOV_DRAFT, 0.01, "no vácuo: FOV +2°")
	var s3 := _sim2(0.0, 0.5, 0.0)
	check(RaceIntense.attach(host, s3, 0, null, true).sim.pass_kinds == null, "online: a sala não classifica (fica para o servidor)")
	EconomyFlags.use_for_tests(null)
	host.free()
