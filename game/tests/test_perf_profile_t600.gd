extends TestCase
## T-600 item 3: workshop levels in the profile. Old profiles start at N1 and the old items bought become the equivalent
## level (versioned by perf.schema, SAVE_VERSION unchanged); the switch off never touches the profile; the race
## descriptor carries the levels (clamped to the edition: demo N3); levels belong to each truck (truck slots).

const DIR := "user://test_profiles_t600p/"
const FIXTURE := "res://tests/fixtures/profile_v1_t273.json"


func _store() -> ProfileStore:
	DirAccess.make_dir_recursive_absolute(DIR)
	for f in DirAccess.get_files_at(DIR):
		DirAccess.remove_absolute(DIR + f)
	return ProfileStore.new(DIR)


func _flags(on: bool) -> void:
	var f := EconomyFlags.new()
	f.progressao_desempenho = on
	f.progressao_travas_campanha = on
	EconomyFlags.use_for_tests(f)


func _fixture() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(FIXTURE)) as Dictionary


func test_old_items_become_levels() -> void:
	var lv: Dictionary = PerfProfile.from_legacy({"eng_i6_tuned": true, "turbo_twin": true, "tires_sport": true, "jake_brake": true})
	check_eq(lv, {"tires": 3, "engine": 3, "turbo": 5, "brakes": 2, "suspension": 1, "chassis": 1}, "itens antigos -> niveis")
	check_eq(PerfProfile.from_legacy({"eng_i6_tuned": true, "eng_v8": true})["engine"], 5, "o melhor item conta (V8 = N5)")
	check_eq(PerfProfile.from_legacy({}), PerfCatalog.uniform(1), "sem itens = tudo N1")


func test_migration_of_a_real_old_save_is_versioned_and_idempotent() -> void:
	var p: Dictionary = _fixture()
	check(not p.has("perf"), "fixture antiga sem Oficina")
	check(PerfProfile.migrate(p), "migra uma vez")
	check_eq(int((p["perf"] as Dictionary)["schema"]), PerfProfile.SCHEMA, "versao propria (perf.schema)")
	check_eq(PerfProfile.levels(p), {"tires": 3, "engine": 1, "turbo": 3, "brakes": 2, "suspension": 1, "chassis": 1},
			"turbo simples/freio-motor/pneu esportivo comprados -> N3/N2/N3")
	var copy: Dictionary = p.duplicate(true)
	check(not PerfProfile.migrate(p), "segunda vez nao muda nada")
	check_eq(p, copy, "idempotente")


func test_game_state_migrates_only_with_the_switch() -> void:
	var store := _store()
	var path: String = DIR + "OLD600AA.json"
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(FileAccess.get_file_as_string(FIXTURE))
	f.close()
	_flags(false)
	var gs: Node = store.get_profile("OLD600AA")
	check(not gs.profile.has("perf"), "interruptor desligado: perfil intocado")
	check(not gs.truck_descriptor().has("perf"), "descritor sem niveis (jogo de antes)")
	store.release_all()
	_flags(true)
	var store2 := ProfileStore.new(DIR)
	var gs2: Node = store2.get_profile("OLD600AA")
	check(PerfProfile.on_profile(gs2.profile), "ligado: migra ao carregar")
	check_eq(PerfProfile.level(gs2.profile, "turbo"), 3, "turbo simples = N3")
	check_eq(int(gs2.profile.get("version", 0)), 2, "SAVE_VERSION continua 2")
	store2.release_all()
	EconomyFlags.use_for_tests(null)


func test_descriptor_carries_levels_clamped_to_the_edition() -> void:
	_flags(true)
	var store := _store()
	var gs: Node = store.get_profile("DSC600AA")
	PerfProfile.set_level(gs.profile, "engine", 5)
	PerfProfile.set_level(gs.profile, "tires", 4)
	var d: Dictionary = gs.truck_descriptor()
	check_eq(int((d["perf"] as Dictionary)["engine"]), 5, "jogo completo: N5")
	check_eq(String(d["engine"]), "eng_v8", "descritor leva o motor do nivel (som e ficha)")
	GameEdition.use_for_tests(GameEdition.demo_def())
	var dd: Dictionary = gs.truck_descriptor()
	check_eq(int((dd["perf"] as Dictionary)["engine"]), 3, "demo: corre com N3")
	check_eq(int((dd["perf"] as Dictionary)["tires"]), 3, "demo: pneu N4 vira N3")
	check_eq(PerfProfile.level(gs.profile, "engine"), 5, "a demo nao mexe no perfil")
	GameEdition.use_for_tests(null)
	var t := TruckSim.new()
	gs.configure_truck(t)
	check_near(t.engine.max_torque, 2200.0, 0.01, "corrida usa o nivel (V8)")
	store.release_all()
	EconomyFlags.use_for_tests(null)


func test_levels_belong_to_each_truck() -> void:
	var p: Dictionary = {"owned_mech": {}}
	PerfProfile.migrate(p)
	PerfProfile.set_level(p, "brakes", 4)
	var rec: Dictionary = TruckSwap.capture_mech(p)
	check_eq(int((rec["perf"] as Dictionary)["brakes"]), 4, "o registro do caminhao guarda os niveis")
	TruckSwap.put_mech(p, TruckSwap.factory_mech())
	check_eq(PerfProfile.level(p, "brakes"), 1, "outro caminhao (de fabrica) comeca em N1")
	TruckSwap.put_mech(p, rec)
	check_eq(PerfProfile.level(p, "brakes"), 4, "voltar ao caminhao traz os niveis dele")
