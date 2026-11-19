extends TestCase
## T-462 (desempenho no celular): the race build in steps (StagedBuild), the same steps all at once in tests/headless,
## the road geometry computed on a worker thread equal to the one computed in place, the effect nodes reused (NodePool:
## nothing created in the middle of the race), no synchronous read of sounds/voices after the build, and no new load()
## in the race's per-frame code.

const IN_TREE := true

## Functions of the race runtime folders that may call load(): all run while the race is BUILT (setup, build,
## materials, catalogs with cache), never per frame. A load() in any other function fails the test: if it is really
## build-time, add the function here with the reason; if it runs during the race, read it in the build instead.
const LOAD_OK_FUNCS: Array[String] = ["<top>", "_apply_mural", "_atlas_base", "_attach_lods", "_concrete_mat", "_def",
	"_fill", "_find", "_grass_mat", "_guardian", "_init", "_inst", "_labels", "_leaves", "_load", "_load_index",
	"_make_materials", "_mat", "_materials", "_name_plaque", "_number", "_outer_mat", "_place", "_ready", "_stream",
	"_tex", "add", "add_lod", "apply", "art", "attach", "attach_part", "build", "cards", "cell_texture", "concrete",
	"config", "duration", "engine", "exhaust_profile", "facade", "faces_layer", "fake_contract", "fall_mat", "fetch",
	"guardrail", "honey_material", "instantiate", "instantiate_model", "load_kit", "load_model", "load_single",
	"make_checker", "make_detailed", "material", "merged", "mist_mat", "pool_mat", "redline_of", "setup",
	"stopped_car", "stream", "texture", "texture_for", "voice_def", "water_normal"]
## Called every frame (or on every race event): never a load() inside.
const PER_FRAME: Array[String] = ["_process", "_physics_process", "_input", "_unhandled_input", "update", "refresh",
	"on_event", "_handle_events", "after_step", "step", "sync_damage", "set_part_state", "show_wreck", "sparks",
	"debris", "flash", "set_smoke", "update_truck", "blink"]
const RUNTIME_DIRS: Array[String] = ["res://scripts/road3d", "res://scripts/truck", "res://scripts/audio",
	"res://scripts/ui/hud", "res://scripts/people", "res://scripts/input"]


func _root() -> Window:
	return Engine.get_main_loop().root


func test_staged_build_runs_the_steps_in_order_with_rising_progress() -> void:
	var log: Array[String] = []
	var sb := StagedBuild.new()
	sb.add("a", 0.2, func() -> void: log.append("a"))
	sb.add("b", 0.1, func() -> void: log.append("b"))        # smaller than before: keeps 0.2 (never goes back)
	sb.add("c", 0.9, func() -> void: log.append("c"))
	var seen: Array[float] = []
	sb.on_step = func(step: String, f: float) -> void: seen.append(f)
	check_eq(sb.size(), 3, "3 etapas")
	check(not sb.done() and sb.fraction() == 0.0, "nada rodou ainda")
	check(sb.run_step(), "1 etapa")
	check_eq(log, ["a"] as Array[String], "a primeira")
	sb.run_all()
	check_eq(log, ["a", "b", "c"] as Array[String], "na ordem")
	check_eq(seen.size(), 3, "3 avisos de progresso")
	if seen.size() == 3:
		check_near(seen[0], 0.2, 0.001, "1a etapa")
		check_near(seen[1], 0.2, 0.001, "progresso nunca volta")
		check_near(seen[2], 0.9, 0.001, "ultima")
	check(sb.done() and not sb.run_step(), "acabou")
	check_eq(sb.step_ms.size(), 3, "tempo medido de cada etapa")


func test_staged_build_frame_budget_runs_at_least_one_step() -> void:
	var n: Array[int] = [0]
	var sb := StagedBuild.new()
	for i in 5:
		sb.add("s%d" % i, 0.2 * float(i + 1), func() -> void: n[0] += 1)
	sb.budget_ms = 0.0                              # no budget: exactly one per frame
	check(not sb.run_frame(), "1 por quadro")
	check_eq(n[0], 1, "uma etapa")
	sb.budget_ms = 10000.0                          # big budget: the rest in one frame
	check(sb.run_frame(), "o resto")
	check_eq(n[0], 5, "todas, sem repetir")


func test_staged_only_with_the_loading_screen_offline_and_known_flags() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	check(not StagedBuild.wanted(tree, false, PackedStringArray()), "sem tela (headless / sem SceneFader): montagem de uma vez")
	check(not StagedBuild.wanted(tree, true, PackedStringArray(["--staged-build"])), "online: sempre de uma vez")
	check(StagedBuild.flags_ok(PackedStringArray(["--goto=res://x.tscn", "--route=kanto_1_coast", "--fps-log"])),
		"flags de medir continuam em etapas")
	check(not StagedBuild.flags_ok(PackedStringArray(["--shots=C:/x", "--route=a"])), "capturas = jeito antigo")
	check(not StagedBuild.flags_ok(PackedStringArray(["--start=600"])), "depuracao = jeito antigo")


func test_road_geometry_on_a_thread_equals_the_one_built_in_place() -> void:
	var track: Track = Track.make_test_track()
	var path := TrackPath.new(track)
	var tod: TimeOfDay = TimeOfDay.by_id(&"night")
	var a := RoadMesh.new()
	_root().add_child(a)
	a.begin_build(path, &"coast", tod, [] as Array[Vector2], false)
	a.finish_build()
	var b := RoadMesh.new()
	_root().add_child(b)
	b.begin_build(path, &"coast", tod, [] as Array[Vector2], true)
	b.finish_build()
	var ha: String = _hash(a)
	check(ha != "" and ha == _hash(b), "mesma estrada com e sem a thread")
	check(a.get_child_count() > 0 and a.get_child_count() == b.get_child_count(), "mesmos pedacos")
	a.free()
	b.free()


func test_node_pool_reuses_instead_of_creating() -> void:
	var holder := Node3D.new()
	_root().add_child(holder)
	var pool := NodePool.new(holder, func() -> Node: return MeshInstance3D.new())
	pool.prewarm(3)
	check_eq(pool.created, 3, "3 feitos na montagem")
	check_eq(holder.get_child_count(), 3, "escondidos no holder")
	var taken: Array[Node] = []
	for i in 3:
		taken.append(pool.take())
	check_eq(pool.created, 3, "pegar nao cria")
	check_eq(pool.extra, 0, "nada extra")
	for n in taken:
		pool.give(n)
	for i in 10:
		pool.give(pool.take())
	check_eq(pool.created, 3, "devolver e pegar de novo nao cria")
	var x: Array[Node] = []
	for i in 4:
		x.append(pool.take())
	check_eq(pool.extra, 1, "o 4o ao mesmo tempo e o unico extra")
	check(not (x[0] as Node3D).visible, "chega escondido (quem pega mostra)")
	holder.free()


func test_effects_never_create_nodes_during_the_race() -> void:
	var fx := Fx3D.new()
	_root().add_child(fx)
	var made: int = fx.spark_pool.created + fx.debris_pool.created + fx.flash_pool.created + fx.smoke_pool.created
	var kids: int = fx.get_child_count()
	for round_ in 6:                                # 6 crashes, each with sparks + flash + 2 pieces
		fx.sparks(Vector3(0, 1, -float(round_)), 8.0)
		fx.flash(Vector3(0, 1, 0), 2.0)
		fx.debris(Vector3(0, 1, 0), Vector3(1, 2, 0), Vector3(0.9, 0.4, 0.5), 0.5)
		fx.debris(Vector3(0, 1, 0), Vector3(-1, 2, 0), Vector3(0.3, 0.3, 0.3), 0.5)
		for f in 70:                                # ~1,2 s: everything goes back to the pools
			fx._process(1.0 / 60.0)
	var now_made: int = fx.spark_pool.created + fx.debris_pool.created + fx.flash_pool.created + fx.smoke_pool.created
	check_eq(now_made, made, "nenhum no novo nas batidas (tudo feito na montagem)")
	check_eq(fx.get_child_count(), kids, "nada sobrando na cena")
	check_eq(fx.spark_pool.idle_count(), Fx3D.SPARK_POOL, "faiscas voltaram")
	check_eq(fx.debris_pool.idle_count(), Fx3D.DEBRIS_POOL, "pedacos voltaram")
	fx.free()


func test_brake_and_wreck_effects_are_made_at_the_start() -> void:
	var brake := BrakeFx.new()
	_root().add_child(brake)
	check(not brake.enabled or brake.smoke_pool.idle_count() == BrakeFx.SMOKE_POOL, "fumaca da freada pronta")
	brake.free()
	var wreck := WreckFx.new()
	_root().add_child(wreck)
	wreck.setup(TrackPath.new(Track.make_test_track()))
	check_eq(wreck.tri_pool.idle_count(), WreckFx.POOL_KITS, "triangulos prontos")
	check_eq(wreck.lamp_pool.idle_count(), WreckFx.POOL_KITS * 2, "pisca-alertas prontos")
	wreck.free()


func test_race_builds_in_named_steps_and_reads_nothing_late() -> void:
	var gs: Node = _root().get_node("GameState")
	gs.new_profile()
	gs.pending_route = null                         # quick race: player + 3 bots (4 voices)
	gs.pending_contract = {}
	var bus: Node = _root().get_node("AudioBus")
	var race: Node = (load("res://scenes/race/race3d.tscn") as PackedScene).instantiate()
	_root().add_child(race)
	var sb: StagedBuild = race._staged
	check(sb != null and sb.done() and sb.size() >= 15, "corrida montada em etapas (todas rodaram)")
	check(not race.is_building(), "sem tela de carregamento: pronta no _ready (testes, servidor)")
	var names: Dictionary = {}
	for n in sb.names:
		names[n] = true
	check_eq(names.size(), sb.size(), "nomes de etapa unicos (marcas LOAD_T208)")
	check(sb.names.has("ceu_e_estrada") and sb.names.has("caminhoes_e_transito") and sb.names.has("abertura_montada"),
		"as marcas antigas continuam")
	var vc: VoiceCache = VoiceCache.of()
	var voice0: int = vc.sync_loads if vc != null else 0
	var snd0: int = int(bus.get("sync_loads"))
	race._countdown = 0.0
	race._autoplay = true
	if race._intro != null and race._intro.running():
		race._intro.skip()
		race._countdown = 0.0
	var sim: RaceSim = race.sim
	for f in 600:                                   # 10 s of race with the voice button, every bot talking and a crash
		if f == 60:
			race._voice.press("tap")
		if f == 120:
			for k in sim.trucks.size():
				var vid: String = race._voice.voices[k]
				var ids: Array = VoiceBank.spoken_ids(vid)
				if not ids.is_empty():
					race._voice.say(k, vid, String(ids[ids.size() - 1]))
		if f == 200 and sim.trucks.size() > 1:
			sim.trucks[1].z = sim.trucks[race.player].z + 6.0
			sim.trucks[1].x = sim.trucks[race.player].x
		race._process(1.0 / 60.0)
	check_eq(int(bus.get("sync_loads")) - snd0, 0, "nenhum som lido do disco na hora (%s)" % String(bus.get("last_sync")))
	if vc != null:
		check_eq(vc.sync_loads - voice0, 0, "nenhuma fala lida do disco na hora")
	race.free()
	gs.new_profile()


func test_no_load_in_the_race_per_frame_code() -> void:
	var bad: PackedStringArray = []
	var re := RegEx.new()
	re.compile("(?<![\\w.])(load|preload)\\(|ResourceLoader\\.load\\(")
	var fn_re := RegEx.new()
	fn_re.compile("^\\s*(static\\s+)?func\\s+(\\w+)")
	for dir in RUNTIME_DIRS:
		for path in _scripts(dir):
			var cur: String = "<top>"
			var ln: int = 0
			for line in FileAccess.get_file_as_string(path).split("\n"):
				ln += 1
				var m: RegExMatch = fn_re.search(line)
				if m != null:
					cur = m.get_string(2)
				if line.strip_edges().begins_with("#") or re.search(line) == null:
					continue
				if cur in PER_FRAME or not cur in LOAD_OK_FUNCS:
					bad.append("%s:%d (%s)" % [path, ln, cur])
	check(bad.is_empty(), "load() fora da montagem: " + ", ".join(bad))


func _scripts(dir: String) -> PackedStringArray:
	var out := PackedStringArray()
	var d := DirAccess.open(dir)
	if d == null:
		return out
	for f in d.get_files():
		if f.ends_with(".gd"):
			out.append(dir + "/" + f)
	for sub in d.get_directories():
		out.append_array(_scripts(dir + "/" + sub))
	return out


static func _hash(n: Node) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_MD5)
	for c in n.get_children():
		var mi: MeshInstance3D = c as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		for s in mi.mesh.get_surface_count():
			var arr: Array = mi.mesh.surface_get_arrays(s)
			ctx.update(var_to_bytes(arr[Mesh.ARRAY_VERTEX]))
			ctx.update(var_to_bytes(arr[Mesh.ARRAY_NORMAL]))
			ctx.update(var_to_bytes(arr[Mesh.ARRAY_COLOR]))
	return ctx.finish().hex_encode()
