extends TestCase
## T-600 item 2: one single point (PerfApply via TruckConfig.apply) applies the workshop levels to the TruckSim.
## Each category changes ITS attribute and only it; factory levels = the physics of before, bit for bit; the same
## descriptor (also after the JSON trip of the network) = the same truck on the client and on the server.

const CATS: Array[String] = ["tires", "engine", "turbo", "brakes", "suspension", "chassis"]


func _desc(levels: Variant = null, cargo: float = -1.0) -> Dictionary:
	var d: Dictionary = TruckConfig.bot_descriptor(3, "base", CabCatalog.DEFAULT)
	d["body"] = "base"
	if cargo >= 0.0:
		d["cargo_kg"] = cargo
	if levels != null:
		d["perf"] = levels
	return d


func _one(cat: String, n: int) -> Dictionary:
	var lv: Dictionary = PerfCatalog.uniform(1)
	lv[cat] = n
	return lv


## A curvy, hilly track that makes the truck scrub, escape, brake and change lanes.
func _track() -> Track:
	var tr := Track.new()
	tr.add_section(400.0, 0.0)
	tr.add_section(300.0, 1.4, 0.03, 20.0)
	tr.add_section(300.0, -1.8, -0.02, 20.0)
	tr.add_section(600.0, 0.6, 0.0, 20.0)
	return tr


func _run(desc: Dictionary, steps: int = 900) -> TruckSim:
	var t := TruckSim.new()
	TruckConfig.apply(t, desc)
	var tr: Track = _track()
	for i in steps:
		var steer: float = 1.0 if (i % 120) in [40, 44] else (-1.0 if (i % 120) in [90, 94] else 0.0)
		var brake: float = 1.0 if (i % 300) > 280 else 0.0
		t.step(1.0 / 30.0, Commands.make(steer, 1.0 - brake, brake), tr)
	return t


func _state(t: TruckSim) -> Array:
	return [t.z, t.x, t.speed, t.lateral_vel, t.rpm, t.gear, t.skid, t.escaping, t.lane, t.mass]


func test_factory_levels_are_the_old_physics_bit_for_bit() -> void:
	var old: TruckSim = _run(_desc())
	var n1: TruckSim = _run(_desc(PerfCatalog.uniform(1)))
	check_eq(_state(n1), _state(old), "tudo N1 = caminhao de antes (mesmo motor, sem escape bonus no exh_std)")
	check(old.skid > 0.0 or old.lane_changes > 0, "o percurso de teste raspa/troca de faixa de verdade")


func test_same_descriptor_same_truck_after_network_json() -> void:
	var d: Dictionary = _desc({"tires": 3, "engine": 2, "turbo": 3, "brakes": 2, "suspension": 3, "chassis": 2})
	var net: Dictionary = JSON.parse_string(JSON.stringify(d)) as Dictionary    # niveis viram float no JSON
	check_eq(_state(_run(net)), _state(_run(d)), "cliente (JSON) = servidor")
	check_eq(_state(_run(d)), _state(_run(d)), "deterministico")


func test_each_category_changes_only_its_attribute() -> void:
	PerfStats.split = false                               # every run with its own key: really measured, not shared
	PerfStats.clear_cache()
	var base: Dictionary = PerfStats.measure(_desc(PerfCatalog.uniform(1)))
	var heavy0: Dictionary = PerfStats.measure(_desc(PerfCatalog.uniform(1), 12000.0))
	for c in CATS:
		var s: Dictionary = PerfStats.measure(_desc(_one(c, 5)))
		var dz: float = float(s["zero100"]) / float(base["zero100"]) - 1.0
		var dr: float = float(s["r60_120"]) / float(base["r60_120"]) - 1.0
		var db: float = float(s["brake_m"]) / float(base["brake_m"]) - 1.0
		var dg: float = float(s["grip"]) / float(base["grip"]) - 1.0
		var dc: float = float(s["curve_kmh"]) / float(base["curve_kmh"]) - 1.0
		var dd: float = float(s["damage_pct"]) / float(base["damage_pct"]) - 1.0
		match c:
			"tires":
				check(dg > 0.2 and dc > 0.08, "pneu N5: aderencia e curva sobem (%.3f, %.3f)" % [dg, dc])
				check(float(s["lane_s"]) < float(base["lane_s"]) * 0.9, "pneu N5: troca de faixa mais rapida")
				check(absf(dz) < 0.001 and absf(db) < 0.001 and absf(dd) < 0.001, "pneu N5 nao mexe em aceleracao/freio/dano")
			"engine":
				check(dz < -0.15 and dr < -0.3, "motor N5: 0-100 e retomada (%.3f, %.3f)" % [dz, dr])
				check(absf(dd) < 0.001, "motor N5 nao mexe no dano")
				check(float(s["mass"]) > float(base["mass"]) + 250.0, "motor N5 pesa (V8 +300 kg)")
			"turbo":
				check(dr < -0.15 and dz < -0.05, "turbo N5: retomada e 0-100 (%.3f, %.3f)" % [dr, dz])
				check(absf(dg) < 0.001 and absf(db) < 0.02 and absf(float(s["mass"]) - float(base["mass"])) < 0.01, "turbo nao pesa nem mexe no freio (%.3f: so a velocidade de entrada no 100)" % db)
			"brakes":
				check(db < -0.15, "freio N5: frenagem (%.3f)" % db)
				check(absf(dz) < 0.001 and absf(dg) < 0.001 and absf(dc) < 0.001, "freio nao mexe em aceleracao/curva")
			"suspension":
				check(dc > 0.05, "suspensao N5: perde a faixa mais tarde (%.3f)" % dc)
				check(absf(dg) < 0.001 and absf(dz) < 0.001 and absf(db) < 0.001, "suspensao nao mexe em aderencia/aceleracao/freio")
				var heavy5: Dictionary = PerfStats.measure(_desc(_one(c, 5), 12000.0))
				check(float(heavy5["lane_s"]) < float(heavy0["lane_s"]), "suspensao: peso atrapalha menos a troca de faixa")
			"chassis":
				check(dd < -0.2, "chassi N5: dano recebido (%.3f)" % dd)
				check(absf(dz) < 0.001 and absf(dg) < 0.001 and absf(db) < 0.001, "chassi so mexe no dano")
	PerfStats.split = true
	PerfStats.clear_cache()


## The garage shares the road runs between levels that cannot change them (PerfStats keys): the shared numbers must be
## exactly the ones of a run of its own, for any mix of levels and with the decoration and the cargo.
func test_shared_runs_are_exactly_the_own_runs() -> void:
	var mixes: Array = [PerfCatalog.uniform(1), PerfCatalog.uniform(5),
		{"tires": 5, "engine": 1, "turbo": 1, "brakes": 1, "suspension": 4, "chassis": 5},
		{"tires": 1, "engine": 3, "turbo": 2, "brakes": 4, "suspension": 1, "chassis": 1},
		{"tires": 3, "engine": 3, "turbo": 2, "brakes": 4, "suspension": 2, "chassis": 3}]
	for cargo in [-1.0, 12000.0]:
		var own: Array = []
		PerfStats.split = false
		PerfStats.clear_cache()
		for m in mixes:
			own.append(PerfStats.measure(_desc(m, cargo)))
		PerfStats.split = true
		PerfStats.clear_cache()
		for i in mixes.size():
			var shared: Dictionary = PerfStats.measure(_desc(mixes[i], cargo))
			check_eq(shared, own[i], "carga %d, mistura %d: numero compartilhado = medido sozinho" % [int(cargo), i])
	PerfStats.clear_cache()


func test_gains_from_n1_to_n5_are_in_the_approved_range() -> void:
	var base: Dictionary = PerfStats.measure(_desc(PerfCatalog.uniform(1)))
	var top: Dictionary = PerfStats.measure(_desc(PerfCatalog.uniform(5)))
	var acc: float = 1.0 - float(top["zero100"]) / float(base["zero100"])
	check(acc > 0.20 and acc < 0.45, "tudo N5: 0-100 %.0f%% melhor (proposta: ~31%%)" % (acc * 100.0))
	var brk: float = 1.0 - float(top["brake_m"]) / float(base["brake_m"])
	check(brk > 0.10 and brk < 0.30, "tudo N5: frenagem %.0f%% melhor" % (brk * 100.0))
	check(float(top["zero100"]) < float(base["zero100"]), "N5 nunca pior que N1")


func test_chassis_takes_less_damage() -> void:
	var a := TruckSim.new()
	TruckConfig.apply(a, _desc(PerfCatalog.uniform(1)))
	var b := TruckSim.new()
	TruckConfig.apply(b, _desc(_one("chassis", 5)))
	var ia: float = _zone_dur(a, "front")
	var ib: float = _zone_dur(b, "front")
	DamageModel.apply_impact(a, "front", 40.0)
	DamageModel.apply_impact(b, "front", 40.0)
	check_near(ia - _zone_dur(a, "front"), 40.0, 0.01, "N1 absorve o dano inteiro")
	check_near(ib - _zone_dur(b, "front"), 30.0, 0.01, "N5 recebe 75%")


func _zone_dur(t: TruckSim, zone: String) -> float:
	var s: float = 0.0
	for p in t.loadout:
		if zone in p["zones"]:
			s += float(p["dur"])
	return s


func test_engine_level_replaces_the_engine_weight() -> void:
	var d: Dictionary = _desc(_one("engine", 3))
	d["engine"] = "eng_v8"                                # o descritor antigo com V8: o nivel manda
	var t := TruckSim.new()
	TruckConfig.apply(t, d)
	var ref := TruckSim.new()
	TruckConfig.apply(ref, _desc(_one("engine", 3)))
	check_near(t.mass, ref.mass, 0.01, "nivel 3 = peso do eng_i6_tuned, nao o do V8 do descritor")
	check_near(t.engine.max_torque, 1750.0, 0.01, "torque do nivel 3")
	check_near(t.engine.exhaust_bonus, 0.0, 0.0001, "escape so visual com niveis")
