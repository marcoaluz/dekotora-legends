extends TestCase
## T-466: DialogoDekotora + Dialogos (docs/DIALOGOS.md): each button answers its id, Esc / Android Back answer the cancel
## button, dialogs wait in a queue (never two on screen), "Reduzir efeitos" = no scale, only kit pieces and fonts, every
## real dialog fits 960x540 and 1200x540 in both languages, and no native Godot dialog/popup is left in the game.

const IN_TREE := true
const EXPORT_PRESETS := "res://export_presets.cfg"
## Native dialog / popup classes that must not be in the game (outside the files the APK does not carry).
const NATIVE := ["AcceptDialog", "ConfirmationDialog", "PopupPanel", "FileDialog", "Popup.new(", "Window.new(", "OS.alert(",
		"DisplayServer.dialog_show", "type=\"Popup\"", "type=\"Window\""]
## Drop-down lists (OptionButton -> PopupMenu) allowed, with the reason (docs/DIALOGOS.md section 4).
const DROPDOWN_OK := {
	"res://scripts/ui/lobby_screen.gd": "sala online: lista de regras com o tema escuro do UiTheme (PopupMenu estilizado)",
	"res://scripts/ui/voice_test.gd": "cena de teste de vozes (scenes/tools, so por --goto, nunca no menu)",
}


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func _gs() -> Node:
	return _root().get_node("GameState")


func _cancel_event() -> InputEventAction:
	var ev := InputEventAction.new()
	ev.action = "ui_cancel"
	ev.pressed = true
	return ev


func _settle(n: Node) -> void:
	for i in 5:
		_sort(n)


func _sort(n: Node) -> void:
	if n is Control:
		(n as Control).update_minimum_size()
		(n as Control).minimum_size_changed.emit()
	if n is Container:
		(n as Container).notification(Container.NOTIFICATION_SORT_CHILDREN)
	for c in n.get_children():
		_sort(c)


func test_each_button_answers_its_id() -> void:
	Dialogos.fechar_todos()
	var got: Array[String] = []
	for want in ["nao", "sim"]:
		var d: DialogoDekotora = Dialogos.confirmar("Pergunta?", "Texto", "SIM", "NAO")
		d.answered.connect(func(id: String) -> void: got.append(id))
		check(d.is_inside_tree() and Dialogos.atual() == d, "aberto na tela")
		(d.buttons[want] as Button).pressed.emit()
		check(d.finished and not Dialogos.aberto(), "fechou depois de responder (%s)" % want)
	check_eq(got, ["nao", "sim"] as Array[String], "cada botao devolve o seu id")
	var a: DialogoDekotora = Dialogos.aviso("Aviso", "Algo aconteceu.")
	var got_a: Array[String] = []
	a.answered.connect(func(id: String) -> void: got_a.append(id))
	check_eq((a.buttons["ok"] as Button).text, Tr.t("dlg.ok").to_upper(), "OK padrao")
	(a.buttons["ok"] as Button).pressed.emit()
	(a.buttons["ok"] as Button).pressed.emit()
	check_eq(got_a, ["ok"] as Array[String], "responde uma vez so")
	var three: DialogoDekotora = Dialogos.mostrar({"titulo": "T", "texto": "x", "botoes": [{"id": "a", "texto": "A"},
		{"id": "b", "texto": "B", "estilo": "primario"}, {"id": "c", "texto": "C", "desligado": true}]})
	check((three.buttons["c"] as Button).disabled, "botao desligado")
	check_eq(three.focus_id, "b", "foco padrao = o neon")
	check(three.buttons["b"] is NeonButton and three.buttons["a"] is Keycap, "primario = neon, outros = tecla")
	var got3: Array[String] = []
	three.answered.connect(func(id: String) -> void: got3.append(id))
	(three.buttons["a"] as Button).pressed.emit()
	check_eq(got3, ["a"] as Array[String], "botao a")


func test_esc_and_back_answer_cancel() -> void:
	Dialogos.fechar_todos()
	var d: DialogoDekotora = Dialogos.confirmar("Apagar?", "", "APAGAR", "CANCELAR", true)
	var got: Array[String] = []
	d.answered.connect(func(id: String) -> void: got.append(id))
	check_eq(d.cancel_id, "nao", "cancelar = o botao CANCELAR")
	check_eq(d.focus_id, "nao", "perigo: foco na tecla segura")
	d._input(_cancel_event())                            # Esc, botao B do controle e o Voltar do Android (Settings -> ui_cancel)
	check_eq(got, ["nao"] as Array[String], "Esc / Voltar = CANCELAR")
	var w: DialogoDekotora = Dialogos.aviso("Aviso", "x")
	var got_w: Array[String] = []
	w.answered.connect(func(id: String) -> void: got_w.append(id))
	w._input(_cancel_event())
	check_eq(got_w, ["ok"] as Array[String], "aviso: Esc = OK")
	var locked: DialogoDekotora = Dialogos.mostrar({"titulo": "Escolha", "botoes": [{"id": "x", "texto": "X"}], "cancelar": ""})
	locked._input(_cancel_event())
	check(locked.result == "" and Dialogos.atual() == locked, "sem cancelar: Esc nao fecha (escolha obrigatoria)")
	Dialogos.fechar_todos()


func test_queue_never_overlaps() -> void:
	Dialogos.fechar_todos()
	var a: DialogoDekotora = Dialogos.aviso("A", "primeiro")
	var b: DialogoDekotora = Dialogos.aviso("B", "segundo")
	var c: DialogoDekotora = Dialogos.confirmar("C", "terceiro", "SIM", "NAO")
	check(a.is_inside_tree() and not b.is_inside_tree() and not c.is_inside_tree(), "so o primeiro na tela")
	check_eq(Dialogos.na_fila(), 2, "dois esperando")
	var order: Array[String] = []
	for d in [a, b, c]:
		(d as DialogoDekotora).answered.connect(func(id: String) -> void: order.append(String((d as DialogoDekotora).spec["titulo"]) + id))
	(a.buttons["ok"] as Button).pressed.emit()
	check(b.is_inside_tree() and Dialogos.atual() == b and not c.is_inside_tree(), "fechou A: abre B")
	var on_screen: int = 0
	for n in _root().find_children("*", "DialogoDekotora", true, false):
		if (n as DialogoDekotora).visible and not (n as DialogoDekotora).finished:
			on_screen += 1
	check_eq(on_screen, 1, "nunca dois ao mesmo tempo")
	b._input(_cancel_event())
	check(c.is_inside_tree() and Dialogos.atual() == c, "fechou B: abre C")
	(c.buttons["sim"] as Button).pressed.emit()
	check_eq(order, ["Aok", "Bok", "Csim"] as Array[String], "ordem da fila")
	check(not Dialogos.aberto() and Dialogos.na_fila() == 0, "fila vazia")
	# a screen that goes away takes its waiting dialogs with it
	var screen := Control.new()
	_root().add_child(screen)
	var first: DialogoDekotora = Dialogos.aviso("1", "x")
	var orphan: DialogoDekotora = Dialogos.aviso("2", "x", "", {"pai": screen})
	_root().remove_child(screen)
	screen.free()
	(first.buttons["ok"] as Button).pressed.emit()
	check(not is_instance_valid(orphan) and not Dialogos.aberto(), "tela que saiu: o dialogo dela nao aparece em outra")


func test_reduced_effects_no_scale() -> void:
	Dialogos.fechar_todos()
	check_eq(DialogoPartes.entry_plan(true)["scale_from"], 1.0, "reduzido: sem escala")
	check(float(DialogoPartes.entry_plan(false)["scale_from"]) < 1.0, "normal: a placa cresce ao entrar")
	check(float(DialogoPartes.entry_plan(true)["fade_s"]) > 0.0, "reduzido: so um fade curto")
	var n: DialogoDekotora = Dialogos.aviso("A", "x", "", {"animar": true, "reduzir": false, "som": false})
	check(n.plate.scale.x < 1.0, "entrada normal comeca menor (escala)")
	n.dismiss()
	var r: DialogoDekotora = Dialogos.aviso("A", "x", "", {"animar": true, "reduzir": true, "som": false})
	check_eq(r.plate.scale, Vector2.ONE, "Reduzir efeitos: placa ja no tamanho certo")
	r.dismiss()


func test_kit_pieces_fonts_and_rules() -> void:
	Dialogos.fechar_todos()
	var kit: Dictionary = {}
	for f in [KitPalette.display(), KitPalette.display(true), KitPalette.text(), KitPalette.text(true), KitPalette.mono()]:
		kit[f.resource_path] = true
		if f is FontVariation and (f as FontVariation).base_font != null:
			kit[(f as FontVariation).base_font.resource_path] = true
	var d: DialogoDekotora = Dialogos.confirmar("Titulo", "Texto do aviso.", "SIM", "NAO", false, {"alerta": "Cuidado.", "icone": "gauge"})
	check(d.plate is MetalPlate and d.plate.style.rivets >= 4, "placa de aco com rebites")
	check(d.band is TitleBand and d.title_label is GoldText, "titulo na faixa, em ouro")
	check_eq(d.layer, DialogoDekotora.LAYER, "camada acima do HUD e da pausa")
	check_eq(d.find_children("*", "NeonButton", true, false).size(), 1, "um neon so")
	var bad: PackedStringArray = []
	for c in d.find_children("*", "Label", true, false) + d.find_children("*", "Button", true, false):
		if String(c.get("text")).strip_edges() == "":
			continue
		var f: Font = (c as Control).get_theme_font("font")
		var base: Font = (f as FontVariation).base_font if f is FontVariation and (f as FontVariation).base_font != null else f
		if not (kit.has(f.resource_path) or kit.has(base.resource_path)):
			bad.append(String(c.get("text")).left(20))
	check(bad.is_empty(), "so fontes do kit: %s" % ", ".join(bad))
	d.dismiss()
	var p: DialogoDekotora = Dialogos.confirmar("Apagar", "x", "APAGAR", "CANCELAR", true)
	check_eq(p.find_children("*", "NeonButton", true, false).size(), 0, "perigo: nunca neon")
	check_eq((p.buttons["sim"] as Keycap).tint, KitPalette.WINE, "perigo: tecla vinho")
	check_eq(p.band.style.tint, KitPalette.WINE, "perigo: faixa vinho")
	p.dismiss()


func test_portrait_and_kanji_option() -> void:
	Dialogos.fechar_todos()
	var d: DialogoDekotora = Dialogos.aviso("Daigo", "Fala.", "", {"retrato": "daigo_tanaka", "fase": 6, "falante": "Daigo", "kanji": "X"})
	check(d.portrait is BossPortrait, "retrato do personagem = BossPortrait (T-479)")
	check(d.speaker_label != null and d.speaker_label.text == "DAIGO", "nome de quem fala")
	check(d.kanji_seal == null, "kanji desligado por padrao (regra T-309, o Marco decide)")
	d.dismiss()
	Dialogos.kanji_on = true
	var k: DialogoDekotora = Dialogos.aviso("Daigo", "Fala.", "", {"kanji": "X"})
	check(k.kanji_seal != null, "kanji ligado: selo na faixa")
	k.dismiss()
	Dialogos.kanji_on = false
	var tex: Texture2D = load(CharacterPortrait.expression_path("male_protagonist", "talk")) as Texture2D
	if tex != null:
		var t: DialogoDekotora = Dialogos.aviso("A", "x", "", {"retrato": tex})
		check(t.portrait is PortraitBack, "retrato por imagem = luz de estudio (PortraitBack)")
		t.dismiss()


func test_focus_starts_inside_and_vip_soon() -> void:
	Dialogos.fechar_todos()
	var d: DialogoDekotora = Dialogos.confirmar("Q", "x", "SIM", "NAO")
	check(_root().gui_get_focus_owner() == d.buttons["sim"], "foco no botao principal")
	check((d.buttons["sim"] as Button).focus_neighbor_left != NodePath(""), "setas ficam dentro do dialogo")
	d.dismiss()
	var v: DialogoDekotora = Dialogos.vip_em_breve()
	check_eq(v.name, "VipSoon", "aviso VIP pronto para a T-465")
	check_eq(v.title_label.text, Tr.t("dlg.vip_title").to_upper(), "titulo VIP")
	check(v.text_label.text == Tr.t("dlg.vip_soon"), "texto: em breve")
	var named: String = Tr.t("dlg.vip_soon_named", ["Teste"])
	v.dismiss()
	var v2: DialogoDekotora = Dialogos.vip_em_breve("Teste")
	check_eq(v2.text_label.text, named, "com o nome do recurso")
	v2.dismiss()


## Every dialog of the game (docs/DIALOGOS.md) fits the 960x540 base and the 1200x540 phone width, both languages.
func test_real_dialogs_fit_both_languages() -> void:
	Dialogos.fechar_todos()
	var gs: Node = _gs()
	gs.new_profile()
	var parts: PackedStringArray = []                   # the longest prize: two exclusive parts of the stages
	for s in gs.campaign().all_stages():
		for pid in Array((s as CampaignStageDef).reward_parts()) + BossRewards.unlocked_by(s, gs.campaign()):
			if parts.size() < 2 and gs.part(String(pid)) != null and not parts.has(String(pid)):
				parts.append(String(pid))
	var part_id: String = ",".join(parts)
	check(parts.size() == 2, "premio com 2 pecas para medir")
	var flags := EconomyFlags.new()                      # the tallest empty-tank dialog: ad and gems keys too
	for fl in ["combustivel", "ganchos_anuncio", "ganchos_gemas"]:
		flags.set(fl, true)
	EconomyFlags.use_for_tests(flags)
	var bad: PackedStringArray = []
	var seen: int = 0
	for lang in ["pt-BR", "en"]:
		Settings.language = lang
		for screen in [Vector2(960, 540), Vector2(1200, 540)]:
			var holder := Control.new()
			holder.size = screen
			_root().add_child(holder)
			var openers: Array[Callable] = [
				func() -> void: CareerConfirm.ask(holder),
				func() -> void: OptionsPages.ask_reset(holder),
				func() -> void: GaragePresets.ask_delete(holder, "Exposição de Atami"),
				func() -> void: EcoUi.fuel_notice(holder, gs, func() -> void: pass),
				func() -> void: CampaignBriefing.reward_dialog(gs, {"money": 80000, "fame": 120, "part": part_id}, holder, true),
				func() -> void: ProtagonistPicker.ask(holder),
				func() -> void: Dialogos.vip_em_breve("", {"pai": holder}),
			]
			for open in openers:
				open.call()
				var d: DialogoDekotora = Dialogos.atual()
				if d == null:
					bad.append("%s: nao abriu" % lang)
					continue
				var want_w: float = DialogoPartes.fit_width(screen, d._wanted())
				d.plate.custom_minimum_size.x = want_w
				_settle(d.shade)
				var need: Vector2 = d.plate.get_combined_minimum_size()
				var room: Vector2 = screen - Vector2.ONE * DialogoPartes.EDGE * 2.0
				var where: String = "%s %dx%d %s" % [lang, screen.x, screen.y, d.name]
				seen += 1
				if need.x > room.x + 0.5 or need.y > room.y + 0.5:
					bad.append("%s precisa %.0fx%.0f" % [where, need.x, need.y])
				d.dismiss()
			Dialogos.fechar_todos()
			_root().remove_child(holder)
			holder.free()
	Settings.language = "pt-BR"
	EconomyFlags.reset_cache()
	check(seen >= 28, "dialogos conferidos (%d)" % seen)
	check(bad.is_empty(), "cabem na tela: %s" % ", ".join(bad))
	gs.new_profile()


func test_fit_width_and_safe_area() -> void:
	check_eq(DialogoPartes.fit_width(Vector2(960, 540), 500.0), 500.0, "960x540: largura pedida")
	check_eq(DialogoPartes.fit_width(Vector2(1200, 540), 600.0), 600.0, "1200x540: largura pedida")
	check_eq(DialogoPartes.fit_width(Vector2(480, 540), 500.0), 452.0, "tela estreita: cabe com a borda")
	check_eq(DialogoPartes.fit_width(Vector2(960, 540), 960.0, Rect2(80, 0, 40, 0)), 960.0 - 28.0 - 120.0, "entalhe: fora da area segura")


## No native Godot dialog / popup in the game: only in files the export leaves out (Modo Criador, docs/DIALOGOS.md).
func test_no_native_dialogs_in_the_game() -> void:
	var excluded: PackedStringArray = _excluded_patterns()
	check(excluded.size() > 0 and "scripts/creator/*" in excluded, "o Modo Criador fica fora do APK (export_presets.cfg)")
	var found: PackedStringArray = []
	var dropdowns: PackedStringArray = []
	for path in _files("res://"):
		var rel: String = path.trim_prefix("res://")
		var skip: bool = false
		for pat in excluded:
			if rel.match(pat):
				skip = true
		if skip:
			continue
		var txt: String = FileAccess.get_file_as_string(path)
		for word in NATIVE:
			if txt.contains(word):
				found.append("%s: %s" % [rel, word])
		if txt.contains("OptionButton.new()") and not DROPDOWN_OK.has(path):
			dropdowns.append(rel)
	check(found.is_empty(), "dialogo/popup nativo no jogo: %s" % ", ".join(found))
	check(dropdowns.is_empty(), "lista suspensa nova sem justificativa (docs/DIALOGOS.md): %s" % ", ".join(dropdowns))


func _excluded_patterns() -> PackedStringArray:
	var cfg := ConfigFile.new()
	var out: PackedStringArray = []
	if cfg.load(EXPORT_PRESETS) != OK:
		return out
	for sec in cfg.get_sections():
		if sec.contains(".options") or String(cfg.get_value(sec, "name", "")) != "Android":
			continue
		for p in String(cfg.get_value(sec, "exclude_filter", "")).split(",", false):
			out.append(p.strip_edges())
	return out


func _files(dir: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for sub in ["scripts", "scenes", "tools_dev", "data"]:
		_walk(dir + sub, out)
	return out


func _walk(dir: String, out: PackedStringArray) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd") or f.ends_with(".tscn"):
			out.append(dir + "/" + f)
	for d in DirAccess.get_directories_at(dir):
		_walk(dir + "/" + d, out)
