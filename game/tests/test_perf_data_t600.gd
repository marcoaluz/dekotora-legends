extends TestCase
## T-600 item 1: the workshop data (data/performance/, docs/PROGRESSAO.md approved 2026-12-03). 6 categories x 5 levels,
## N1 free, prices N2..N5 = 26.000 / 66.000 / 158.000 / 330.000 with the new economy curve, locks f03/f06/f10, the reused
## engines/turbos (eng_i6_std/tuned/v8, turbo_none/single/twin) and the old items mapped to their level.

const CATS: Array[String] = ["tires", "engine", "turbo", "brakes", "suspension", "chassis"]


func test_every_category_has_five_levels() -> void:
	check_eq(Array(PerfCatalog.categories()), Array(CATS), "6 categorias na ordem da tela")
	check_eq(PerfCatalog.data_max(), 5, "niveis 1 a 5")
	for c in CATS:
		for n in range(1, 6):
			var d: PerfLevelDef = PerfCatalog.level_def(c, n)
			check(d != null, "%s_n%d.tres existe" % [c, n])
			if d == null:
				continue
			check_eq(String(d.category), c, "%s_n%d categoria" % [c, n])
			check_eq(d.level, n, "%s_n%d nivel" % [c, n])
			check(Tr.t(d.name_key) != d.name_key, "%s_n%d tem nome em pt-BR" % [c, n])
		check(Tr.t("perf.cat." + c) != "perf.cat." + c, "categoria %s tem nome" % c)


func test_prices_and_locks() -> void:
	var base: Array[int] = [0, 6500, 16500, 39500, 82500]
	var locks: Array[String] = ["", "", "f03", "f06", "f10"]
	for c in CATS:
		for n in range(1, 6):
			var d: PerfLevelDef = PerfCatalog.level_def(c, n)
			check_eq(d.price, base[n - 1], "%s N%d preco base" % [c, n])
			check_eq(d.lock_stage, locks[n - 1], "%s N%d trava" % [c, n])
	EconomyFlags.use_for_tests(EconomyFlags.all_on())
	var want: Array[int] = [0, 26000, 66000, 158000, 330000]
	for n in range(1, 6):
		check_eq(PerfCatalog.price("engine", n), want[n - 1], "preco N%d com a curva nova" % n)
	EconomyFlags.use_for_tests(EconomyFlags.new())
	check_eq(PerfCatalog.price("tires", 2), 6500, "economia de hoje: preco base")
	EconomyFlags.use_for_tests(null)


func test_reuse_of_engines_and_turbos() -> void:
	var eng: Array[String] = ["eng_i6_std", "eng_i6_plus", "eng_i6_tuned", "eng_i6_race", "eng_v8"]
	var tur: Array[String] = ["turbo_none", "turbo_small", "turbo_single", "turbo_big", "turbo_twin"]
	var last_tq: float = 0.0
	var last_gain: float = -1.0
	for n in range(1, 6):
		var e: PerfLevelDef = PerfCatalog.level_def("engine", n)
		check_eq(e.engine_id, eng[n - 1], "Motor N%d" % n)
		var ed: EngineDef = load("res://data/engines/%s.tres" % e.engine_id) as EngineDef
		check(ed != null and ed.max_torque_nm > last_tq, "Motor N%d com mais torque" % n)
		last_tq = ed.max_torque_nm if ed != null else last_tq
		var t: PerfLevelDef = PerfCatalog.level_def("turbo", n)
		check_eq(t.turbo_id, tur[n - 1], "Turbo N%d" % n)
		var td: TurboDef = load("res://data/engines/%s.tres" % t.turbo_id) as TurboDef
		check(td != null and td.torque_gain > last_gain, "Turbo N%d com mais ganho" % n)
		last_gain = td.torque_gain if td != null else last_gain
	check_near(load("res://data/engines/eng_i6_plus.tres").max_torque_nm, 1550.0, 0.1, "N2 = 1.550 N.m")
	check_near(load("res://data/engines/eng_i6_race.tres").weight_kg, 160.0, 0.1, "N4 pesa +160 kg")


func test_legacy_items_map_to_levels() -> void:
	var want: Dictionary = {"tires_sport": ["tires", 3], "eng_i6_tuned": ["engine", 3], "eng_v8": ["engine", 5],
		"turbo_single": ["turbo", 3], "turbo_twin": ["turbo", 5], "jake_brake": ["brakes", 2]}
	var seen: Dictionary = {}
	for c in CATS:
		for n in range(1, 6):
			for id in PerfCatalog.level_def(c, n).legacy_ids:
				seen[String(id)] = [c, n]
	check_eq(seen, want, "itens antigos -> nivel equivalente")


func test_effects_grow_with_the_level() -> void:
	for n in range(2, 6):
		var a: PerfLevelDef = PerfCatalog.level_def("tires", n - 1)
		var b: PerfLevelDef = PerfCatalog.level_def("tires", n)
		check(b.grip_mult > a.grip_mult, "pneu N%d segura mais" % n)
		check(PerfCatalog.level_def("brakes", n).brake_mult > PerfCatalog.level_def("brakes", n - 1).brake_mult, "freio N%d" % n)
		check(PerfCatalog.level_def("chassis", n).damage_mult < PerfCatalog.level_def("chassis", n - 1).damage_mult, "chassi N%d" % n)
		check(PerfCatalog.level_def("suspension", n).escape_add > PerfCatalog.level_def("suspension", n - 1).escape_add, "susp N%d" % n)
	check_near(PerfCatalog.level_def("tires", 5).grip_mult, 1.25, 0.001, "pneu N5 +25%")
	check(not PerfCatalog.level_def("brakes", 1).jake and PerfCatalog.level_def("brakes", 2).jake, "freio-motor a partir do N2")


func test_tuning_and_demo_cap() -> void:
	var tu: PerfTuning = PerfTuning.current()
	check_eq(tu.equal_room_level, 3, "sala igual = N3")
	check_eq(tu.band_of("f01"), Vector2i(1, 2), "faixa do chefe f01")
	check_eq(tu.band_of("f12"), Vector2i(3, 5), "faixa do chefe f12")
	check_eq(PerfCatalog.max_level(), 5, "jogo completo: ate N5")
	GameEdition.use_for_tests(GameEdition.demo_def())
	check_eq(PerfCatalog.max_level(), 3, "demo: ate N3")
	GameEdition.use_for_tests(null)
	check_eq(PerfCatalog.full({"engine": 9, "tires": "x"}), {"tires": 1, "engine": 5, "turbo": 1, "brakes": 1, "suspension": 1,
			"chassis": 1}, "full() completa e prende os niveis")
