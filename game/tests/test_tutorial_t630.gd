extends TestCase
## T-630: guided tutorial. Logic only (what shows when, skip, review, old save not interrupted, demo, texts, data).

const IN_TREE := true
const PARTS: Array[String] = ["race", "result", "garage", "mech", "modes"]


func _root() -> Node:
	return Engine.get_main_loop().root


func _profile_new() -> Dictionary:
	var p: Dictionary = {"money": 1, "fame": 0, "owned": {}, "installed": {}}
	TutorialProgress.fresh(p)
	return p


func test_data_parts_in_order_with_2_to_4_lines() -> void:
	var all: Array[TutorialPartDef] = TutorialCatalog.all()
	check_eq(all.size(), 5, "5 partes")
	for i in all.size():
		check_eq(all[i].id, PARTS[i], "ordem das partes")
		check(all[i].steps.size() >= 2 and all[i].steps.size() <= 4, "%s: 2 a 4 falas" % all[i].id)


func test_every_line_has_text_in_both_languages_and_is_short() -> void:
	var pt: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/pt-BR.json"))
	var en: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/en.json"))
	var ids: Array[String] = TutorialCatalog.line_ids()
	check(ids.size() >= 18, "falas: %d" % ids.size())
	for id in ids:
		var k: String = TutorialCatalog.text_key(id)
		check(pt.has(k) and String(pt[k]) != "", "pt: " + k)
		check(en.has(k) and String(en[k]) != "", "en: " + k)
		check(String(pt.get(k, "")) != String(en.get(k, "")), "en traduzido: " + k)
		check(String(pt.get(k, "")).length() <= 150, "fala curta (<=150): " + k)
		for key in ["W", "RT", "LT", "Espaço", "ESPAÇO", "SPACE"]:     # the voice must serve every device
			check(not (" %s " % key) in (" " + String(pt.get(k, "")) + " "), "fala sem tecla (%s): %s" % [key, k])


func test_new_profile_sees_everything_old_save_with_progress_is_not_interrupted() -> void:
	var fresh: Dictionary = _profile_new()
	check_eq(TutorialProgress.pending(fresh), PARTS, "perfil novo: tudo pendente")
	var empty_old: Dictionary = {"money": 1, "fame": 0}
	check(TutorialProgress.migrate(empty_old), "save antigo sem a chave migra")
	check_eq(TutorialProgress.pending(empty_old).size(), 5, "save antigo SEM progresso ganha o tutorial")
	var veteran: Dictionary = {"money": 1, "fame": 40, "campaign": {"stages": {"f01": {"won": 1}}}}
	check(TutorialProgress.migrate(veteran), "veterano migra")
	check(TutorialProgress.pending(veteran).is_empty(), "veterano: nada pendente")
	check_eq(TutorialProgress.state(veteran, "garage"), "legacy", "marcado como legacy")
	check(not TutorialProgress.migrate(veteran), "migracao roda uma vez so")
	for k in [{"stats": {"races": 3}}, {"routes_done": {"r": {}}}, {"contracts": {"done": [{}]}},
			{"freight_routes": {"v": 1, "routes": {"r01": {"n": 1}}}}]:
		check(TutorialProgress.has_progress(k), "progresso: %s" % JSON.stringify(k))
	check(not TutorialProgress.has_progress({"stats": {"races": 0}, "routes_done": {}}), "sem progresso")


func test_game_state_new_and_migrate_profile() -> void:
	var gs: Node = load("res://scripts/autoload/game_state.gd").new()
	gs.save_path = "user://test_t630_profile.json"
	gs.new_profile()
	check_eq(TutorialProgress.pending(gs.profile).size(), 5, "GameState.new_profile: tutorial pendente")
	gs.profile.erase(TutorialProgress.KEY)
	gs.profile["routes_done"] = {"kanto_1": {"best_time": 100.0}}
	gs.migrate_profile()
	check(TutorialProgress.pending(gs.profile).is_empty(), "GameState.migrate_profile: save antigo com progresso fica quieto")
	gs.free()
	DirAccess.remove_absolute("user://test_t630_profile.json")


func test_mark_skip_reset_and_carry() -> void:
	var p: Dictionary = _profile_new()
	TutorialProgress.mark(p, "race")
	TutorialProgress.mark(p, "result", "skipped")
	check_eq(TutorialProgress.pending(p), ["garage", "mech", "modes"] as Array[String], "visto e pulado saem da fila")
	TutorialProgress.reset(p)
	check_eq(TutorialProgress.pending(p).size(), 5, "Rever o tutorial: tudo volta")
	TutorialProgress.mark(p, "garage")
	var server: Dictionary = {"money": 1, "fame": 0}
	TutorialProgress.carry(p, server)
	check(TutorialProgress.seen(server, "garage"), "perfil do servidor herda o que este aparelho viu")
	check(not TutorialProgress.seen(server, "race"), "o resto continua pendente")
	var old_server: Dictionary = {"money": 1, "stats": {"races": 9}}
	TutorialProgress.carry({}, old_server)
	check(TutorialProgress.pending(old_server).is_empty(), "perfil antigo do servidor com progresso nao interrompe")


func test_gate_never_in_tests_captures_or_forced_elsewhere() -> void:
	var feats: Dictionary = {"mech_tab": true}
	var p: Dictionary = _profile_new()
	var race: TutorialPartDef = TutorialCatalog.part("race")
	check(TutorialGate.wants(race, p, false, PackedStringArray(), feats), "jogo normal: aparece")
	check(not TutorialGate.wants(race, p, true, PackedStringArray(), feats), "sem tela (testes, servidor): nunca")
	for a in ["--shot=x.png", "--screen=options", "--demo=result", "--autoplay", "--cinema=a", "--mech-say=enter", "--start=300"]:
		check(not TutorialGate.wants(race, p, false, PackedStringArray([a]), feats), "captura/depuracao desliga: " + a)
	check(TutorialGate.wants(race, p, false, PackedStringArray(["--edition=demo", "--lang=en"]), feats), "demo e idioma: aparece")
	TutorialProgress.mark(p, "race")
	check(not TutorialGate.wants(race, p, false, PackedStringArray(), feats), "ja visto: nao aparece")
	check(TutorialGate.wants(race, p, false, PackedStringArray(["--tutorial=race", "--shot=a.png"]), feats), "forcado: aparece")
	check(not TutorialGate.wants(TutorialCatalog.part("garage"), _profile_new(), false, PackedStringArray(["--tutorial=race"]), feats),
			"forcado: so a parte pedida")


func test_workshop_on_hides_the_mechanics_part_and_line() -> void:
	var p: Dictionary = _profile_new()
	var off: Dictionary = {"mech_tab": false}
	check(not TutorialGate.wants(TutorialCatalog.part("mech"), p, false, PackedStringArray(), off), "Oficina ligada: sem parte da mecanica")
	var gar: Array[TutorialStepDef] = TutorialCatalog.part("garage").steps_for(off)
	check_eq(gar.size(), 3, "garagem sem a fala que aponta a aba MECANICA")
	check_eq(TutorialCatalog.part("garage").steps_for({"mech_tab": true}).size(), 4, "Oficina desligada: 4 falas")


func test_demo_edition_has_every_place_the_tutorial_names() -> void:
	var demo: EditionDef = GameEdition.demo_def()
	check(demo != null, "demo.tres")
	GameEdition.use_for_tests(demo)
	check(GameEdition.is_demo(), "demo ligada")
	check(GameEdition.stage_allowed("f01"), "a demo tem a 1a etapa (Campanha)")
	check(TutorialGate.features()["mech_tab"] == not PerfRules.on(), "aba MECANICA = Oficina desligada")
	var all_text: String = ""
	for id in TutorialCatalog.line_ids():
		all_text += " " + TutorialCatalog.text(id).to_lower()
	for word in ["online", "multiplayer", "loja", "gema", "vip", "oficina"]:
		check(not all_text.contains(word), "o tutorial nao ensina o que a demo nao tem: " + word)
	var st: CampaignStageDef = load("res://data/campaign/f01.tres") as CampaignStageDef
	check(st != null and st.boss, "Campanha: cada trecho com um chefe (f01)")
	GameEdition.use_for_tests(null)


func test_race_run_timing_events_skip() -> void:
	var steps: Array[TutorialStepDef] = TutorialCatalog.part("race").steps_for({"mech_tab": true})
	var run := RaceTutorialRun.new(steps)
	for s in steps:
		run.durations[s.line] = 3.0
	check_eq(run.tick(5.0, false, 0.0, 0), "", "contagem: nada")
	check_eq(run.tick(1.0, true, 0.0, 0), "", "logo depois do GO: espera")
	check_eq(run.tick(0.6, true, 0.0, 0), "show", "1a fala")
	check_eq(run.current_line(), "race_go", "acelerar e frear primeiro")
	check(run.current().keys.has("throttle") and run.current().keys.has("brake"), "chips de acelerar e frear")
	check_eq(run.tick(5.9, true, 0.0, 0), "", "fica pelo menos MIN_SHOW_S")
	check_eq(run.tick(0.2, true, 0.0, 0), "hide", "sai sozinha")
	run.tick(3.1, true, 0.0, 0)
	check_eq(run.current_line(), "race_lane", "trocar de faixa")
	check_eq(run.next_line(), "hide", "toque passa a fala")
	check_eq(run.tick(5.0, true, 0.0, 0), "", "vacuo espera o evento")
	check_eq(run.tick(0.1, true, 0.5, 0), "show", "pegou o vacuo: a fala vem")
	check_eq(run.current_line(), "race_draft", "vacuo e ultrapassar")
	run.next_line()
	check_eq(run.tick(0.5, true, 0.0, 2), "", "batida: espera assentar")
	run.tick(0.6, true, 0.0, 3)
	check_eq(run.current_line(), "race_damage", "bateu: fala do dano")
	check_eq(run.next_line(), "done", "fim da parte")
	check(run.finished and not run.skipped, "terminou")
	var r2 := RaceTutorialRun.new(steps)
	r2.tick(2.0, true, 0.0, 0)
	r2.skip_all()
	check(r2.finished and r2.skipped and r2.current() == null, "PULAR encerra")
	var r3 := RaceTutorialRun.new(steps, true)
	r3.tick(2.0, true, 0.0, 0)
	check_eq(r3.current_line(), "race_go_auto", "acelerar automatico: a fala certa")
	var r4 := RaceTutorialRun.new(steps)
	r4.tick(2.0, true, 0.0, 0)
	r4.next_line()
	r4.tick(3.1, true, 0.0, 0)
	r4.next_line()
	r4.tick(25.1, true, 0.0, 0)
	check_eq(r4.current_line(), "race_draft", "sem vacuo a fala vem depois de 25 s")


func test_controls_follow_the_device() -> void:
	check_eq(TutorialControls.legends("throttle", InputDevice.Kind.KEYBOARD), ["W"] as Array[String], "teclado: W")
	check_eq(TutorialControls.legends("steer", InputDevice.Kind.KEYBOARD), ["A", "D"] as Array[String], "teclado: A D")
	check_eq(TutorialControls.legends("passing", InputDevice.Kind.KEYBOARD), [Tr.t("tutorial.key_space")] as Array[String], "teclado: espaco")
	check_eq(TutorialControls.legends("throttle", InputDevice.Kind.GAMEPAD), ["RT"] as Array[String], "controle: RT")
	check_eq(TutorialControls.legends("brake", InputDevice.Kind.GAMEPAD), ["LT"] as Array[String], "controle: LT")
	check_eq(TutorialControls.legends("passing", InputDevice.Kind.GAMEPAD), ["A"] as Array[String], "controle: A")
	check(TutorialControls.legends("throttle", InputDevice.Kind.TOUCH).is_empty(), "toque: sem tecla (o botao ganha o anel)")
	check_eq(TutorialControls.touch_ids("steer"), ["left", "right"], "toque: as duas setas")


func _layout(sz: Vector2, touch: bool) -> HudLayout:
	var lay := HudLayout.new()
	lay.size = sz
	lay.touch = touch
	lay.buttons = TouchControls.live_layout(sz) if touch else {}
	return lay.compute()


func test_race_box_never_covers_truck_lanes_hud_or_buttons() -> void:
	InputDevice.force(InputDevice.Kind.KEYBOARD)
	for cfg in [[Vector2(480, 270), false, "PC 16:9"], [Vector2(600, 270), true, "celular 20:9"], [Vector2(480, 270), true, "toque 16:9"]]:
		var lay: HudLayout = _layout(cfg[0], cfg[1])
		var steps: Array[TutorialStepDef] = TutorialCatalog.part("race").steps_for({"mech_tab": true})
		for i in steps.size():
			for auto in [false, true]:
				var c := RaceCoach.new()
				c.run = RaceTutorialRun.new(steps, auto)
				c.run.index = i
				c.run.showing = true
				c.lay = lay
				c.kind = InputDevice.Kind.TOUCH if cfg[1] else InputDevice.Kind.KEYBOARD
				var r: Rect2 = RaceCoachPlace.place(lay, c._height_for)
				check(r.has_area(), "%s fala %d: a caixa cabe" % [cfg[2], i])
				check(RaceCoachPlace.fits(lay, r, RaceCoachPlace.obstacles(lay, false)), "%s fala %d: longe do caminhao, faixas, HUD e botoes" % [cfg[2], i])
				var truck := Rect2(lay.size.x * 0.5 - HudLayout.TRUCK_HALF_W, 0, HudLayout.TRUCK_HALF_W * 2.0, lay.size.y * HudLayout.TRUCK_BOTTOM)
				check(not r.intersects(truck), "%s: nunca em cima do caminhao" % cfg[2])
				c.free()
	InputDevice.force(InputDevice.Kind.KEYBOARD)


func test_menu_overlay_next_skip_and_back_write_the_profile() -> void:
	var gs: Node = _root().get_node("/root/GameState")
	var saved: Variant = gs.profile.get(TutorialProgress.KEY, null)
	TutorialProgress.reset(gs.profile)
	var host := Control.new()
	_root().add_child(host)
	var o: CoachOverlay = CoachOverlay.open(host, TutorialCatalog.part("result"), func(_t: String) -> Control: return null)
	o.quiet = true
	check_eq(o.index, 0, "abre na 1a fala")
	o.box.finish_typing()
	o.next()
	check_eq(o.index, 1, "PROXIMA: 2a fala")
	o.next()
	check_eq(o.index, 1, "PROXIMA com a fala digitando: mostra a fala inteira primeiro")
	o.next()
	o.box.finish_typing()
	o.next()
	check(o.done, "ENTENDI na ultima: acabou")
	check_eq(TutorialProgress.state(gs.profile, "result"), "done", "gravado como visto")
	var o2: CoachOverlay = CoachOverlay.open(host, TutorialCatalog.part("garage"), func(_t: String) -> Control: return null)
	var ev := InputEventAction.new()
	ev.action = "ui_cancel"
	ev.pressed = true
	o2._input(ev)
	check(o2.done, "Esc / Voltar do Android = PULAR")
	check_eq(TutorialProgress.state(gs.profile, "garage"), "skipped", "gravado como pulado")
	host.queue_free()
	if saved == null:
		gs.profile.erase(TutorialProgress.KEY)
	else:
		gs.profile[TutorialProgress.KEY] = saved
