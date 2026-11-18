extends TestCase
## T-445: carregamentos. (1) A leitura da corrida em segundo plano (menu) nao usa sub-threads: com elas, a tela da
## Campanha com o rival ficava 15 s parada. (2) A tela de carregamento da corrida avanca uma barra no meio da
## montagem (SceneFader.progress), so mexendo em posicoes. (3) Os sons da corrida sao os mesmos que o menu aquece.

const IN_TREE := true


func _root() -> Window:
	return Engine.get_main_loop().root


func test_prefetch_has_no_sub_threads() -> void:
	for p in ["res://scripts/ui/components/scene_fader.gd", "res://scripts/road3d/meshy_props/meshy_prop_catalog.gd"]:
		var src: String = FileAccess.get_file_as_string(p)
		check(src.contains("load_threaded_request("), "%s le em segundo plano" % p)
		check(not src.contains("\"PackedScene\", true)"), "%s sem sub-threads (a thread principal esperava tudo)" % p)


func test_prefetch_done_when_never_asked() -> void:
	check(SceneFader.prefetch_done("res://scenes/nada_t445.tscn"), "sem pedido = nada a esperar")


func test_progress_without_fader_is_harmless() -> void:
	check(not _root().has_node("SceneFader"), "nenhuma transicao aberta no teste")
	SceneFader.progress(Engine.get_main_loop() as SceneTree, 0.5)   # tests and --goto: no fader, nothing happens
	check(true, "sem tela de carregamento nao quebra")


## T-473: the bar is now the LED strip of the loading screen (LoadingScreen); same rules: never goes back, at most one
## drawn frame every PROGRESS_DRAW_MS, values above 1 are cut. The race build share is LoadPlan.overall(RACE, 1, f).
func test_progress_slides_the_bar() -> void:
	var f := SceneFader.new()
	f.name = "SceneFader"
	f._kind = LoadPlan.Kind.RACE
	_root().add_child(f)
	f._screen = (load(SceneFader.SCREEN_SCENE) as PackedScene).instantiate() as LoadingScreen
	f.add_child(f._screen)
	f._screen.setup({"kind": LoadPlan.Kind.RACE}, 3)
	f._screen.reveal(true)
	f._drawn_ms = -100000
	SceneFader.progress(Engine.get_main_loop() as SceneTree, 0.25)
	var at25: float = LoadPlan.overall(LoadPlan.Kind.RACE, 1.0, 0.25)
	check_near(f._screen.fraction, at25, 0.001, "25 % da montagem: a barra anda a parte da montagem")
	f._drawn_ms = -100000
	SceneFader.progress(Engine.get_main_loop() as SceneTree, 0.1)
	check_near(f._screen.fraction, at25, 0.001, "a barra nunca volta")
	SceneFader.progress(Engine.get_main_loop() as SceneTree, 0.9)
	check_near(f._screen.fraction, at25, 0.001, "no maximo um quadro a cada PROGRESS_DRAW_MS")
	check_near(f._progress, 0.9, 0.001, "o valor fica guardado para o proximo quadro")
	f._drawn_ms = -100000
	SceneFader.progress(Engine.get_main_loop() as SceneTree, 1.4)
	check_near(f._screen.fraction, 1.0, 0.001, "100 % (valores acima sao cortados)")
	_root().remove_child(f)
	f.free()


func test_race_sounds_warmed_in_the_menu_exist() -> void:
	check(AudioBus.RACE_WARM.size() >= 5, "as pastas de sons da corrida")
	for folder in AudioBus.RACE_WARM:
		check(DirAccess.dir_exists_absolute(AudioBus.ROOT + folder), "pasta %s existe" % folder)
	var menu: String = FileAccess.get_file_as_string("res://scripts/ui/main_menu.gd")
	check(menu.contains("AudioBus.warm(AudioBus.RACE_WARM)"), "o menu aquece os sons da corrida")
	var race: String = FileAccess.get_file_as_string("res://scripts/road3d/race_scene_3d.gd")
	check(race.contains("warm(AudioBus.RACE_WARM)"), "a corrida pede a mesma lista (ja pronta se veio do menu)")
