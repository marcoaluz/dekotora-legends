extends TestCase
## T-336: OPCOES refeitas com o kit de UI (T-328 fase 2, tela 4). Confere: placas de aco (abas e conteudo), faixa em
## ouro, sem neon, abas em teclas (a escolhida afundada); TODAS as opcoes de antes em cada aba, ligadas a mesma chave
## do Settings (interruptor, LED de volume, blocos de nivel, teclas), sem mudar nada so de abrir; APAGAR PERFIL ainda
## pede 2 toques; Modo Criador (debug) e medidor de desempenho; tocar no texto vira o interruptor; rolagem por toque;
## cabe em 960x540 e 1200x540 nas 2 linguas so com fontes do kit; "Reduzir efeitos"; escurece a corrida na pausa.
## Nenhum teste grava o settings.cfg do PC (OptionsKit.save_path aponta para um arquivo de teste).

const IN_TREE := true
const TEST_CFG := "user://test_settings_t336.cfg"

## Liga/desliga de cada aba: texto (chave i18n) -> propriedade do Settings.
const TOGGLES: Dictionary = {
	"controls": {"options.haptics": "haptics", "options.touch_lefty": "touch_lefty", "options.touch_safe": "touch_safe",
		"options.throttle_progressive": "throttle_progressive", "options.tilt": "use_tilt", "options.tilt_invert": "tilt_invert",
		"options.touch_click": "touch_click", "options.auto_throttle": "auto_throttle",   # T-465
		"options.touch_cockpit": "touch_cockpit"},   # T-514
	"graphics": {"options.fx_speed": "fx_speed", "options.fx_reflections": "fx_reflections",
		"options.fx_trails": "fx_trails", "options.fx_impact": "fx_impact", "options.fx_life": "fx_life",
		"options.combo_hud": "combo_hud", "options.fx_drama": "fx_drama", "options.fx_reduce_flash": "fx_reduce_flash",
		"options.fx_reduce_shake": "fx_reduce_shake", "options.fx_ui_reduce": "fx_ui_reduce", "options.cam_letterbox": "cam_letterbox",
		"options.cockpit_view": "cockpit_view"},
	"audio": {"options.voice_strong": "voice_strong"},
	"advanced": {"options.explorer_mode": "explorer_mode",
		"options.show_fps": "show_fps", "options.fx_rain": "fx_rain"},   # T-555: so na versao do Marco
}
## Escolhas em teclas: texto -> [propriedade, valores na ordem das teclas].
const CHOICES: Dictionary = {
	"controls": {"options.touch_overlay": ["touch_overlay", [0, 1, 2]]},
	"graphics": {"options.menu_bg": ["menu_bg", ["a", "b"]], "options.race_cam": ["race_cam", ["near", "standard", "far", "cinema", "orbit"]],
		"options.mirror": ["mirror_mode", [0, 1, 2]], "options.cockpit_sway": ["cockpit_sway", [0, 1, 2]]},
	"audio": {"options.voice_subs": ["voice_subs", [0, 1, 2]]},
	"advanced": {"options.engine_sound": ["engine_sound", ["", "loops", "el", "rec", "synth", "mix", "old"]]},   # T-555
}
const SLIDERS: Dictionary = {
	"controls": {"options.touch_size": "touch_scale"},
	"audio": {"options.music": "music_volume", "options.engine_volume": "engine_volume", "options.sfx": "sfx_volume",
		"options.voices": "voice_volume"},   # T-463: + motor
}


func _root() -> Window:
	return Engine.get_main_loop().root


func _st() -> Node:
	return _root().get_node("Settings")


func _settle(n: Node) -> void:
	for pass_i in 5:
		_sort(n)


func _sort(n: Node) -> void:
	if n is Control:
		(n as Control).update_minimum_size()
		(n as Control).minimum_size_changed.emit()
	if n is Container:
		(n as Container).notification(Container.NOTIFICATION_SORT_CHILDREN)
	for c in n.get_children():
		_sort(c)


func _open(tab: String = "controls", screen: Vector2 = Vector2(960, 540)) -> OptionsPanel:
	OptionsKit.save_path = TEST_CFG
	var holder := Control.new()                          # a tela base do jogo (a janela sem tela dos testes e 960x960)
	holder.size = screen
	_root().add_child(holder)
	var op := OptionsPanel.new()
	holder.add_child(op)
	op._show(tab)
	_settle(op)
	return op


func _close(op: Control) -> void:
	var holder: Node = op.get_parent()
	_root().remove_child(holder)
	holder.free()
	OptionsKit.save_path = ""
	if FileAccess.file_exists(TEST_CFG):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_CFG))


## The row whose OptionName label shows `txt`.
func _row(op: OptionsPanel, txt: String) -> Control:
	for l in op.ui["content"].find_children("OptionName", "Label", true, false):
		if (l as Label).text == txt:
			return (l as Label).get_parent() as Control
	return null


## Calls the handler of a key without its click sound (sound in a test leaves "ObjectDB instances leaked").
func _press(b: Button) -> void:
	(b.pressed.get_connections().back()["callable"] as Callable).call()


func _snapshot() -> Dictionary:
	var out: Dictionary = {}
	for p in _st().get_property_list():
		if int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			out[String(p["name"])] = _st().get(String(p["name"]))
	return out


func test_plates_tabs_title_no_neon() -> void:
	var op: OptionsPanel = _open("graphics")
	for k in ["left_panel", "right_panel"]:
		var sb: StyleBox = (op.ui[k] as Control).get_theme_stylebox("panel")
		check(sb is KitStyle and (sb as KitStyle).kind == KitStyle.Kind.PLATE, "%s = placa de aco rebitada" % k)
	var title: GoldText = op.find_child("TitleText", true, false) as GoldText
	check(title != null and title.text == Tr.t("options.title"), "OPCOES em ouro na faixa")
	check_eq(op.find_children("*", "NeonButton", true, false).size(), 0, "sem neon (nenhuma acao aqui e a da tela)")
	check_eq(op._tabs.size(), 5, "5 abas: Controles, Graficos, Audio, Conta, Avancado")
	for id in op._tabs:
		check_eq(bool((op._tabs[id] as Button).get_meta("kit_on")), id == "graphics", "aba %s escolhida so se for a aberta" % id)
	check_eq((op.ui["tab_tag"] as EngravedTag).label.text, Tr.t("options.cat_graphics").to_upper(), "nome da aba gravado na placa")
	check(op.ui["scroll"] is TouchScroll, "conteudo numa lista TouchScroll (T-165)")
	check(op.ui["back"] is Button and op.ui["back"].is_visible_in_tree(), "VOLTAR sempre visivel")
	var back: Array = []
	op.back_pressed.connect(func() -> void: back.append(1))
	_press(op.ui["back"])
	check_eq(back.size(), 1, "VOLTAR manda back_pressed (o menu e a pausa fazem o resto, igual)")
	_close(op)


func test_opening_every_tab_changes_nothing() -> void:
	var before: Dictionary = _snapshot()
	var op: OptionsPanel = _open()
	for tab in ["controls", "graphics", "audio", "account", "advanced"]:
		op._show(tab)
		_settle(op)
	check(_snapshot() == before, "so abrir as abas nao muda nenhuma opcao")
	check(not FileAccess.file_exists(TEST_CFG), "e nao grava nada")
	_close(op)


func test_switches_wired_to_the_same_settings() -> void:
	var st: Node = _st()
	for tab in TOGGLES:
		var op: OptionsPanel = _open(tab)
		for key in TOGGLES[tab]:
			var prop: String = String(TOGGLES[tab][key])
			var row: Control = _row(op, Tr.t(key))
			check(row != null, "%s: interruptor de '%s'" % [tab, key])
			if row == null:
				continue
			var sw: MetalSwitch = row.get_node("Switch") as MetalSwitch
			var was: bool = bool(st.get(prop))
			check_eq(sw.button_pressed, was, "%s mostra o valor de agora" % prop)
			OptionsKit.flip(sw)
			check_eq(bool(st.get(prop)), not was, "%s: virar o interruptor muda a opcao" % prop)
			OptionsKit.flip(sw)
			check_eq(bool(st.get(prop)), was, "%s: e volta" % prop)
		check(FileAccess.file_exists(TEST_CFG), "%s: grava na hora (no arquivo de teste)" % tab)
		_close(op)
	var opg: OptionsPanel = _open("graphics")
	check_eq(_row(opg, Tr.t("options.fx_motion_blur")) != null, UltraLook.available(), "Borrao de velocidade so com o Ultra (PC)")
	var adv: OptionsPanel = opg
	adv._show("advanced")
	_settle(adv)
	check(_row(adv, Tr.t("options.dev_unlock")) != null, "Modo de teste continua no Avancado")
	check_eq(_row(adv, Tr.t("options.perf_probe")) != null, OS.is_debug_build(), "Medidor de desempenho so na build de debug")
	check_eq(adv.find_child("PerfCopy", true, false) != null, OS.is_debug_build(), "Copiar relatorios so na build de debug")
	_close(adv)


func test_choices_levels_and_sliders() -> void:
	var st: Node = _st()
	for tab in CHOICES:
		var op: OptionsPanel = _open(tab)
		for key in CHOICES[tab]:
			var prop: String = String(CHOICES[tab][key][0])
			var values: Array = CHOICES[tab][key][1]
			var row: Control = _row(op, Tr.t(key))
			check(row != null, "teclas de '%s'" % key)
			if row == null:
				continue
			var keys: Array = row.find_children("Key*", "Button", true, false)
			check_eq(keys.size(), values.size(), "%s: uma tecla por valor" % prop)
			var was: Variant = st.get(prop)
			var routes: Dictionary = st.race_cam_routes.duplicate()
			var cur: int = values.find(was)
			for b in keys:
				check_eq(bool((b as Button).get_meta("kit_on")), int((b as Button).get_meta("index")) == cur, "%s: so a tecla do valor de agora afundada" % prop)
			var other: int = (cur + 1) % values.size()
			((keys[other] as Button).get_meta("pick") as Callable).call()
			check_eq(st.get(prop), values[other], "%s: a tecla muda a opcao" % prop)
			check(bool((keys[other] as Button).get_meta("kit_on")) and not bool((keys[cur] as Button).get_meta("kit_on")), "%s: a tecla escolhida afunda" % prop)
			st.set(prop, was)
			st.race_cam_routes = routes
		_close(op)
	var opc: OptionsPanel = _open("controls")
	var langs: Array = []
	opc.language_changed.connect(func() -> void: langs.append(1))
	var lang_keys: Array = _row(opc, Tr.t("options.language")).find_children("Key*", "Button", true, false)
	var subs: int = int(st.voice_subs)
	((lang_keys[1] as Button).get_meta("pick") as Callable).call()
	check(String(st.language) == "en" and langs.size() == 1, "Idioma: English troca e pede para remontar o menu (T-309)")
	st.language = "pt-BR"
	st.voice_subs = subs
	var lv: LevelSelector = _row(opc, Tr.t("options.boss_difficulty")).find_child("LevelSelector", true, false) as LevelSelector
	var diff: int = int(st.boss_difficulty)
	check_eq(lv.selected, diff, "Dificuldade dos chefes em blocos de nivel")
	lv.choose((diff + 1) % 3)
	check_eq(int(st.boss_difficulty), (diff + 1) % 3, "o bloco muda a dificuldade")
	st.boss_difficulty = diff
	opc._show("graphics")
	_settle(opc)
	var q: LevelSelector = _row(opc, Tr.t("options.quality")).find_child("LevelSelector", true, false) as LevelSelector
	check_eq(q.cells.size(), 4 if UltraLook.available() else 3, "Qualidade: Baixa/Media/Alta (+ Ultra so no PC)")
	var qwas: int = int(st.quality)
	q.choose(0 if qwas != 0 else 1)
	check_eq(int(st.quality), 0 if qwas != 0 else 1, "o bloco muda a qualidade")
	st.quality = qwas
	_close(opc)
	for tab in SLIDERS:
		var op2: OptionsPanel = _open(tab)
		for key in SLIDERS[tab]:
			var prop: String = String(SLIDERS[tab][key])
			var row: Control = _row(op2, Tr.t(key))
			var ls: LedSlider = row.find_child("LedSlider", true, false) as LedSlider
			var was: float = float(st.get(prop))
			check_near(ls.value, was, 0.001, "%s: LED mostra o valor de agora" % prop)
			check_eq((row.find_child("Percent", true, false) as Label).text, "%d%%" % roundi(was * 100.0), "%s: %% no painel" % prop)
			_press(row.find_child("Minus", true, false) as Button)
			check_near(float(st.get(prop)), maxf(was - 0.05, ls.min_value), 0.001, "%s: tecla - desce um passo" % prop)
			_press(row.find_child("Plus", true, false) as Button)
			check_near(float(st.get(prop)), minf(maxf(was - 0.05, ls.min_value) + 0.05, ls.max_value), 0.001, "%s: tecla + sobe um passo" % prop)
			ls.value = was
			check_near(float(st.get(prop)), was, 0.001, "%s: arrastar o LED muda a opcao" % prop)
		_close(op2)


func test_account_reset_two_presses_and_code() -> void:
	var gs: Node = _root().get_node("GameState")
	gs.new_profile()
	var op: OptionsPanel = _open("account")
	var changed: Array = []
	op.profile_changed.connect(func() -> void: changed.append(1))
	var code: String = String(gs.profile["player_code"])
	check_eq((op.find_child("PlayerCode", true, false) as LineEdit).text, code, "codigo do jogador no visor")
	var reset: SafetyKey = op.find_child("Reset", true, false) as SafetyKey
	check(reset != null, "APAGAR PERFIL = tecla com tampa de seguranca")
	Dialogos.fechar_todos()
	reset.pressed.emit()
	var dlg: DialogoDekotora = Dialogos.atual()          # T-466: o 2o toque e o SIM, APAGAR do DialogoDekotora
	check(dlg != null and dlg.name == "ResetConfirm" and changed.is_empty() and String(gs.profile["player_code"]) == code,
			"1o toque: so pede confirmacao (o perfil nao muda)")
	if dlg != null:
		(dlg.buttons["nao"] as Button).pressed.emit()
	check(changed.is_empty() and reset.cover == 0.0, "CANCELAR: nada muda e a tampa fecha")
	reset.pressed.emit()
	dlg = Dialogos.atual()
	if dlg != null:
		(dlg.buttons["sim"] as Button).pressed.emit()
	check_eq(changed.size(), 1, "2o toque (SIM, APAGAR): novo perfil (como antes)")
	(op.find_child("PlayerCode", true, false) as LineEdit).text = "abc"
	_press(op.find_child("UseCode", true, false) as Button)
	check_eq(changed.size(), 1, "codigo curto nao e usado")
	_close(op)
	gs.new_profile()


func test_creator_mode_still_there() -> void:
	var op: OptionsPanel = _open("advanced")
	var visible: bool = CreatorGate.menu_item_visible()
	var edit: LineEdit = op.find_child("CreatorCode", true, false) as LineEdit
	check_eq(edit != null, visible, "Modo Criador so na build de debug com o editor (T-314)")
	if edit != null:
		check(edit.secret, "codigo escondido")
		edit.text = "ab"
		_press(op.find_child("CreatorGo", true, false) as Button)
		var msg: Label = edit.get_parent().get_parent().find_child("Message", true, false) as Label
		check(msg != null and msg.text == Tr.t("options.creator_short", [CreatorGate.MIN_CODE]), "codigo curto: avisa e nao abre")
	_close(op)


func test_tap_on_text_flips_and_touch_scroll() -> void:
	var op: OptionsPanel = _open("graphics")
	var row: Control = _row(op, Tr.t("options.fx_speed"))
	var sw: MetalSwitch = row.get_node("Switch") as MetalSwitch
	check(TouchScroll.of(row) == op.ui["scroll"], "linhas dentro da lista")
	check(row.mouse_filter != Control.MOUSE_FILTER_STOP, "a linha deixa o arraste chegar na lista (rola por toque)")
	var was: bool = sw.button_pressed
	var at: Vector2 = (row.get_node("OptionName") as Control).get_global_rect().get_center()
	for down in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = down
		ev.global_position = at
		row.gui_input.emit(ev)
	check_eq(sw.button_pressed, not was, "tocar no texto vira o interruptor")
	var on_sw: Vector2 = sw.get_global_rect().get_center()
	var now: bool = sw.button_pressed
	for down in [true, false]:
		var ev2 := InputEventMouseButton.new()
		ev2.button_index = MOUSE_BUTTON_LEFT
		ev2.pressed = down
		ev2.global_position = on_sw
		row.gui_input.emit(ev2)
	check_eq(sw.button_pressed, now, "o clique no proprio interruptor nao vira 2 vezes (a linha ignora)")
	OptionsKit.flip(sw)
	check_eq(sw.button_pressed, was, "volta")
	_close(op)


func _kit_fonts() -> Dictionary:
	var out: Dictionary = {}
	for f in [KitPalette.display(), KitPalette.display(true), KitPalette.text(), KitPalette.text(true), KitPalette.mono()]:
		out[f.resource_path] = true
		if f is FontVariation and (f as FontVariation).base_font != null:
			out[(f as FontVariation).base_font.resource_path] = true
	return out


func test_fits_both_languages_kit_fonts_every_glyph() -> void:
	var kit: Dictionary = _kit_fonts()
	var bad: PackedStringArray = []
	var seen: int = 0
	for lang in ["pt-BR", "en"]:
		_st().language = lang
		for screen in [Vector2(960, 540), Vector2(1200, 540)]:
			for tab in ["controls", "graphics", "audio", "account", "advanced"]:
				var op: OptionsPanel = _open(tab, screen)
				var where: String = "%s %dx%d %s" % [lang, screen.x, screen.y, tab]
				var col: Control = op.find_child("Column", true, false) as Control
				var need: Vector2 = col.get_combined_minimum_size() + Vector2(36, 24)
				check(need.x <= screen.x and need.y <= screen.y, "%s: cabe (%.0f x %.0f)" % [where, need.x, need.y])
				check(Rect2(Vector2.ZERO, screen).grow(1.0).encloses((op.ui["back"] as Control).get_global_rect()), "%s: VOLTAR dentro da tela" % where)
				var sc: Control = op.ui["scroll"]
				check(op.ui["content"].get_combined_minimum_size().x <= sc.size.x + 1.0, "%s: nada mais largo que a placa (%.0f de %.0f)" % [where, op.ui["content"].get_combined_minimum_size().x, sc.size.x])
				for n in op.find_children("*", "Label", true, false) + op.find_children("*", "Button", true, false):
					var txt: String = String(n.get("text"))
					if txt.strip_edges() == "":
						continue
					var f: Font = (n as Control).get_theme_font("font")
					var base: Font = (f as FontVariation).base_font if f is FontVariation and (f as FontVariation).base_font != null else f
					if f == null or not (kit.has(f.resource_path) or kit.has(base.resource_path)):
						bad.append("%s fonte fora do kit: %s" % [where, txt.left(24)])
						continue
					seen += 1
					for i in txt.length():
						var code: int = txt.unicode_at(i)
						if code >= 0x3000 and code <= 0x9fff:
							bad.append("%s japones: %s" % [where, txt.left(24)])
						elif code > 32 and not f.has_char(code):
							bad.append("%s '%s' sem desenho em \"%s\"" % [where, txt.substr(i, 1), txt.left(24)])
				_close(op)
	_st().language = "pt-BR"
	check(seen > 200, "textos conferidos (%d)" % seen)
	check(bad.is_empty(), "so fontes do kit, todos os caracteres com desenho, sem japones: %s" % ", ".join(bad.slice(0, 6)))


func test_reduced_effects_and_pause_dim() -> void:
	var was: bool = bool(_st().fx_ui_reduce)
	_st().fx_ui_reduce = true
	var op: OptionsPanel = _open("graphics")
	var row: Control = _row(op, Tr.t("options.fx_ui_reduce"))
	var sw: MetalSwitch = row.get_node("Switch") as MetalSwitch
	check(sw.button_pressed, "a opcao Reduzir efeitos da interface mostra que esta ligada")
	var fps: MetalSwitch = _row(op, Tr.t("options.fx_speed")).get_node("Switch") as MetalSwitch
	var fps_was: bool = fps.button_pressed
	OptionsKit.flip(fps)
	fps._process(0.016)
	check_near(fps.lever(), 1.0 if not fps_was else 0.0, 0.001, "Reduzir efeitos: a alavanca so pula (sem animacao)")
	OptionsKit.flip(fps)
	check(op.find_child("Dim", true, false) == null, "no menu nao escurece o cenario")
	_close(op)
	_st().fx_ui_reduce = was
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	tree.paused = true
	var op2: OptionsPanel = _open()
	check(op2.find_child("Dim", true, false) is ColorRect, "na pausa da corrida escurece a pista atras das placas")
	_close(op2)
	tree.paused = false
