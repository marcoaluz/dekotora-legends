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


func test_progress_slides_the_bar() -> void:
	var f := SceneFader.new()
	f.name = "SceneFader"
	f._bar = ColorRect.new()
	f._fog = Control.new()
	f.add_child(f._bar)
	f.add_child(f._fog)
	_root().add_child(f)
	f._bar.size = Vector2(480, 3)
	f._drawn_ms = -100000
	SceneFader.progress(Engine.get_main_loop() as SceneTree, 0.25)
	check_near(f._bar.position.x, -360.0, 0.01, "25 %: a linha entra um quarto da tela")
	f._drawn_ms = -100000
	SceneFader.progress(Engine.get_main_loop() as SceneTree, 0.1)
	check_near(f._bar.position.x, -360.0, 0.01, "a barra nunca volta")
	SceneFader.progress(Engine.get_main_loop() as SceneTree, 0.9)
	check_near(f._bar.position.x, -360.0, 0.01, "no maximo um quadro a cada PROGRESS_DRAW_MS")
	check_near(f._progress, 0.9, 0.001, "o valor fica guardado para o proximo quadro")
	f._drawn_ms = -100000
	SceneFader.progress(Engine.get_main_loop() as SceneTree, 1.4)
	check_near(f._bar.position.x, 0.0, 0.01, "100 % (valores acima sao cortados)")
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
