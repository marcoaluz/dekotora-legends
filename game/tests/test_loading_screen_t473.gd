extends TestCase
## T-473: tela de carregamento. Banco de dicas (>= 25, todas as chaves em todos os idiomas, sem repetir seguida),
## carregamento em segundo plano com progresso real 0 -> 1 (varios recursos), arquivo inexistente nao trava,
## limiar de 0,3 s e minimo de 0,6 s, e a tela mostrando % / LEDs / estado sem redesenhar (so modulate/posicao).

const IN_TREE := true
const I18N_DIR := "res://data/i18n/"


func _root() -> Window:
	return Engine.get_main_loop().root


func _languages() -> Dictionary:
	var out: Dictionary = {}
	for f in DirAccess.get_files_at(I18N_DIR):
		if f.ends_with(".json"):
			out[f.get_basename()] = JSON.parse_string(FileAccess.get_file_as_string(I18N_DIR + f))
	return out


func test_tip_bank_has_25_and_every_language() -> void:
	check(LoadingTips.COUNT >= 25, "pelo menos 25 dicas (tem %d)" % LoadingTips.COUNT)
	var langs: Dictionary = _languages()
	check(langs.has("pt-BR") and langs.has("en"), "pt-BR e en existem")
	var extra: PackedStringArray = ["loading.tip_label", "loading.rival_label"]
	for k in LoadPlan.Kind.values():
		extra.append_array(LoadPlan.states(k, true))
		extra.append_array(LoadPlan.states(k, false))
	for lang in langs:
		var d: Dictionary = langs[lang]
		var seen: Dictionary = {}
		for key in LoadingTips.keys():
			var txt: String = String(d.get(key, ""))
			check(txt != "", "%s: falta %s" % [lang, key])
			check(txt.length() <= LoadingTips.MAX_CHARS, "%s: %s cabe numa linha (%d letras)" % [lang, key, txt.length()])
			check(not seen.has(txt), "%s: %s repete o texto de outra dica" % [lang, key])
			seen[txt] = true
		for key in extra:
			check(String(d.get(key, "")) != "", "%s: falta %s" % [lang, key])


func test_tips_never_repeat_in_a_row() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 473
	var prev: int = -1
	for i in 300:
		var n: int = LoadingTips.next(prev, rng)
		check(n >= 0 and n < LoadingTips.COUNT, "indice valido")
		check(n != prev, "nunca a mesma dica seguida")
		prev = n
	for avoid in [0, 5, LoadingTips.COUNT - 1]:
		var seq: PackedInt32Array = LoadingTips.sequence(8, rng, avoid)
		check_eq(seq.size(), 8, "8 dicas por tela")
		check(seq[0] != avoid, "a tela nova nao comeca com a dica em que a anterior parou")
		var uniq: Dictionary = {}
		for s in seq:
			uniq[s] = true
		check_eq(uniq.size(), 8, "sem dica repetida na mesma tela (em loop, a ultima e a primeira tambem diferem)")
	var reel := LoadingTipReel.new()
	reel.order = PackedInt32Array([3, 7, 11])
	check_eq(reel.tip_at(0.5), 3, "1a dica")
	check_eq(reel.tip_at(LoadingTipReel.SHOW_S + 0.1), 7, "troca a cada ~4 s")
	check_eq(reel.tip_at(LoadingTipReel.SHOW_S * 3.0 + 0.1), 3, "volta ao comeco")
	check_near(LoadingTipReel.alpha_at(LoadingTipReel.SHOW_S * 0.5), 1.0, 0.001, "no meio: inteira")
	check(LoadingTipReel.alpha_at(0.05) < 0.5 and LoadingTipReel.alpha_at(LoadingTipReel.SHOW_S - 0.05) < 0.5, "entra e sai com fade")
	reel.free()


func _uncached(candidates: Array) -> String:
	for p in candidates:
		if ResourceLoader.exists(p) and not ResourceLoader.has_cached(p):
			return p
	return String(candidates[0])


func test_job_reports_progress_0_to_1() -> void:
	var a: String = _uncached(["res://data/routes/kanto_2_viaduct.tres", "res://data/routes/kanto_3_mountain.tres", "res://data/routes/kanto_1_coast.tres"])
	var b: String = _uncached(["res://data/time/night.tres", "res://data/time/dusk.tres", "res://data/time/day.tres"])
	var job := LoadJob.new()
	job.start(PackedStringArray([a, b]), PackedFloat32Array([1.0, 0.25]))
	var first: float = job.fraction()
	check(first >= 0.0 and first <= 1.0, "comeca entre 0 e 1")
	var last: float = first
	var t0: int = Time.get_ticks_msec()
	while not job.done() and Time.get_ticks_msec() - t0 < 15000:
		var f: float = job.poll()
		check(f >= last - 0.0001, "o progresso nunca volta")
		last = f
		OS.delay_msec(2)
	check(job.done(), "terminou (sem travar)")
	check_near(job.fraction(), 1.0, 0.0001, "termina em 100 %")
	check(job.failed.is_empty(), "nada falhou: %s" % ", ".join(job.failed))
	check(job.resource(a) is RouteDef, "a pista veio pronta")
	check(job.resource(b) != null, "o 2o recurso tambem")
	job.release()
	check(job.resource(a) == null, "release solta os recursos")


func test_missing_file_does_not_hang() -> void:
	var job := LoadJob.new()
	var ok_path: String = "res://scenes/ui/TelaCarregamento.tscn"
	job.start(PackedStringArray(["res://nada_t473/inexistente.tscn", ok_path]))
	var t0: int = Time.get_ticks_msec()
	while not job.done() and Time.get_ticks_msec() - t0 < 10000:
		job.poll()
		OS.delay_msec(2)
	check(job.done(), "terminou mesmo com arquivo inexistente")
	check(Time.get_ticks_msec() - t0 < 10000, "sem esperar ate o limite")
	check(job.failed.has("res://nada_t473/inexistente.tscn"), "o arquivo que falta vai para a lista de falhas")
	check(job.resource("res://nada_t473/inexistente.tscn") == null, "sem recurso para o que falta")
	check(job.ok(ok_path), "o outro carregou")
	check_near(job.fraction(), 1.0, 0.0001, "a barra chega ao fim (a falha conta como terminada)")
	var only_missing := LoadJob.new()
	only_missing.start(PackedStringArray(["res://nada_t473/x.tscn"]))
	check(only_missing.done(), "so arquivo inexistente: pronto na hora (nada a esperar)")


func test_threshold_and_minimum_time() -> void:
	check_near(LoadPlan.SHOW_AFTER_S, 0.3, 0.0001, "limiar de 0,3 s")
	check(not LoadPlan.should_show(0.0), "carga instantanea: sem tela")
	check(not LoadPlan.should_show(0.29), "0,29 s: ainda sem tela (nao pisca)")
	check(LoadPlan.should_show(0.3), "0,3 s: a tela aparece")
	check(LoadPlan.should_show(4.0), "carga longa: tela")
	check_near(LoadPlan.hold_left(0.0), LoadPlan.MIN_SHOWN_S, 0.0001, "acabou de aparecer: fica o minimo")
	check_near(LoadPlan.hold_left(0.25), LoadPlan.MIN_SHOWN_S - 0.25, 0.0001, "fica o que falta")
	check_near(LoadPlan.hold_left(3.0), 0.0, 0.0001, "ja ficou bastante: sai na hora")
	check(LoadPlan.MIN_SHOWN_S >= 0.5 and LoadPlan.MIN_SHOWN_S <= 0.7, "minimo de ~0,6 s")


func test_plan_split_and_states() -> void:
	var race := LoadPlan.Kind.RACE
	check_eq(LoadPlan.kind_of("res://scenes/race/race3d.tscn"), race, "corrida")
	check_eq(LoadPlan.kind_of("res://scenes/menu/main_menu.tscn"), LoadPlan.Kind.MENU, "menu")
	check_near(LoadPlan.overall(race, 0.0, 0.0), 0.0, 0.0001, "0 %")
	check_near(LoadPlan.overall(race, 1.0, 0.0), LoadPlan.read_share(race), 0.0001, "leitura pronta = parte da leitura")
	check_near(LoadPlan.overall(race, 1.0, 1.0), 1.0, 0.0001, "montagem pronta = 100 %")
	var keys: PackedStringArray = LoadPlan.states(race, true)
	check_eq(keys[LoadPlan.state_at(race, LoadPlan.Phase.READ, 0.0)], "loading.state.track", "lendo: carregando a pista")
	check_eq(keys[LoadPlan.state_at(race, LoadPlan.Phase.BUILD, 0.3)], "loading.state.scenery", "montando o cenario")
	check_eq(keys[LoadPlan.state_at(race, LoadPlan.Phase.BUILD, 0.8)], "loading.state.rival", "caminhoes: preparando o rival")
	check_eq(keys[LoadPlan.state_at(race, LoadPlan.Phase.DONE, 1.0)], LoadPlan.READY_KEY, "pronto")
	check_eq(keys[keys.size() - 1], LoadPlan.ERROR_KEY, "erro e o ultimo")
	var none: Dictionary = LoadPlan.info_for("res://scenes/race/race3d.tscn", null, false)
	check_eq(String(none["portrait"]), "", "sem GameState: sem retrato (fundo seigaiha)")
	check_eq(String(LoadPlan.info_for("res://scenes/menu/main_menu.tscn", _root().get_node_or_null("GameState"), false)["portrait"]), "", "menu: fundo padrao")


func _screen(info: Dictionary) -> LoadingScreen:
	var s: LoadingScreen = (load(SceneFader.SCREEN_SCENE) as PackedScene).instantiate() as LoadingScreen
	_root().add_child(s)
	s.setup(info, 11)
	return s


func test_screen_shows_progress_without_redraw() -> void:
	var s: LoadingScreen = _screen({"kind": LoadPlan.Kind.RACE, "rival": true, "rival_name": "Teste", "paint": Color.RED})
	check(not s.revealed and s._root.modulate.a == 0.0, "nasce escondida (ja desenhada, alpha 0)")
	s.show_state(1, 0.42)
	check_eq(s._counter.digit(1), 4, "dezena 4")
	check_eq(s._counter.digit(2), 2, "unidade 2")
	check(not s._counter.digit_visible(0) and s._counter.digit_visible(1), "sem zero a esquerda")
	check_eq(s._bar.lit_count(), LoadingLedStrip.lit_for(0.42, 32), "LEDs acesos ate 42 %")
	check(s._states[1].modulate.a > 0.5 and s._states[0].modulate.a < 0.5, "so a frase do momento aparece")
	var ready: int = s._states.size() - 2
	s.show_state(ready, 1.0)
	check(s._counter.digit_visible(0) and s._counter.digit(0) == 1 and s._counter.digit(2) == 0, "100 %")
	check_eq(s._bar.colour, KitPalette.LED_GREEN, "pronto = LED verde")
	check_eq(s._bar.lit_count(), 32, "todos os LEDs")
	s.set_portrait(null)
	check(not s._back.has_portrait(), "sem retrato: fica o seigaiha, sem travar")
	check(not s._rival_box.visible, "sem retrato: sem o nome do rival por cima")
	s.reveal(true)
	check(s.revealed and s._root.modulate.a == 1.0, "reveal instantaneo (dentro do _ready da corrida)")
	_root().remove_child(s)
	s.free()


func test_reduced_effects_stop_float_and_breath() -> void:
	var st: Node = _root().get_node_or_null("Settings")
	var before: bool = bool(st.get("fx_ui_reduce")) if st != null else false
	if st != null:
		st.set("fx_ui_reduce", true)
	var s: LoadingScreen = _screen({"kind": LoadPlan.Kind.MENU})
	check(s.reduced, "le Reduzir efeitos")
	s.reveal(true)
	s._tick(s._shown_ms + 1000)
	var y1: float = s._tips.shown_label().position.y
	var b1: float = s._back.breath_alpha()
	s._tick(s._shown_ms + 1700)
	check_near(s._tips.shown_label().position.y, y1, 0.001, "dica sem flutuar")
	check_near(s._back.breath_alpha(), b1, 0.001, "luz sem respirar")
	_root().remove_child(s)
	s.free()
	if st != null:
		st.set("fx_ui_reduce", before)
	var s2: LoadingScreen = _screen({"kind": LoadPlan.Kind.MENU})
	s2.reveal(true)
	s2._tick(s2._shown_ms + 1000)
	var b2: float = s2._back.breath_alpha()
	s2._tick(s2._shown_ms + 2200)
	check(absf(s2._back.breath_alpha() - b2) > 0.001 or before, "efeitos normais: a luz respira")
	_root().remove_child(s2)
	s2.free()


func test_background_read_without_sub_threads() -> void:
	var src: String = FileAccess.get_file_as_string("res://scripts/ui/loading/load_job.gd")
	check(src.contains("load_threaded_request(p, \"\", false)"), "le em segundo plano sem sub-threads (T-445)")
	var main: String = FileAccess.get_file_as_string("res://scripts/main.gd")
	check(main.contains("SceneFader.go("), "a abertura do jogo passa pela tela de carregamento")
	check(not main.contains("change_scene_to_file"), "sem troca de cena direta na abertura")
