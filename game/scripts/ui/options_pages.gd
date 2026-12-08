class_name OptionsPages
extends RefCounted
## T-336: the CONTENT of each tab of the options screen (OptionsPanel). The options, their order inside each subject,
## default values, Settings keys and what each one does are the ones of the screen before the T-336; only the look
## changed (OptionsKit rows in groups). Groups: Controles = Geral, Toque, Teclado e controle; Gráficos = Tela,
## Efeitos da corrida, Conforto (Reduzir clarões/tremor/efeitos da interface), Câmera, Cabine; Áudio = Volume, Motor,
## Vozes dos rivais; Conta = Código do jogador, Perfil; Avançado = Testes, Explorador, Modo Criador (T-314, só debug).


static func fill(p: OptionsPanel, id: String, box: VBoxContainer) -> void:
	match id:
		"controls":
			_controls(p, box)
		"graphics":
			_graphics(p, box)
		"audio":
			_audio(p, box)
		"account":
			_account(p, box)
		"advanced":
			_advanced(p, box)


static func _names(prefix: String, ids: Array) -> Array:
	return ids.map(func(k: String) -> String: return Tr.t(prefix + k))


static func _controls(p: OptionsPanel, box: VBoxContainer) -> void:
	var s: Node = p._s
	var g: VBoxContainer = OptionsKit.group(box, Tr.t("options.grp.general"))
	var langs: Array[String] = Settings.LANGUAGES                  # T-309: idioma da interface
	OptionsKit.choice(g, Tr.t("options.language"), langs.map(func(k: String) -> String: return Tr.t("options.language_" + k.get_slice("-", 0))),
			maxi(langs.find(String(s.language)), 0), func(i: int) -> void:
				if s.set_language(langs[i]):
					p.language_changed.emit())
	OptionsKit.hint(g, Tr.t("options.language_hint"))
	var diff_cols: Array[Color] = [KitPalette.LED_GREEN, KitPalette.LED_AMBER, KitPalette.LED_RED]
	if RivalDifficulty.enabled():                                     # T-606: "Dificuldade dos rivais" (all rivals, profile)
		var rside: HBoxContainer = OptionsKit.row(g, Tr.t("options.rival_difficulty"), "Level")
		rside.add_child(RivalDifficultyRow.selector(p.get_node_or_null("/root/GameState"), func(_i: int) -> void: OptionsKit.save()))
		OptionsKit.hint(g, Tr.t("options.rival_difficulty_hint"))
	else:
		var set_diff: Callable = func(i: int) -> void: s.boss_difficulty = i   # T-313
		OptionsKit.level(g, Tr.t("options.boss_difficulty"), [Tr.t("options.boss_diff.0"), Tr.t("options.boss_diff.1"), Tr.t("options.boss_diff.2")],
				clampi(int(s.boss_difficulty), 0, 2), set_diff, diff_cols)
		OptionsKit.hint(g, Tr.t("options.boss_difficulty_hint"))
	OptionsKit.toggle(g, Tr.t("options.auto_throttle"), s.auto_throttle, func(on: bool) -> void: s.auto_throttle = on)   # T-465
	var gsn: Node = p.get_node_or_null("/root/GameState")
	var prof: Dictionary = gsn.get("profile") if gsn != null and gsn.get("profile") is Dictionary else {}
	var ah_key: String = AutoThrottle.options_hint_key(prof)
	var ah: Label = OptionsKit.hint(g, Tr.t(ah_key))
	ah.name = "AutoThrottleHint"
	if ah_key == "options.auto_throttle_hint_locked":                  # online blocked without VIP: amber warning
		ah.add_theme_color_override("font_color", KitPalette.LED_AMBER)
		var vk: Button = GarageKeys.key(Tr.t("options.auto_throttle_vip_key"), "", false, OptionsKit.ROW_H, 15, false)
		vk.name = "AutoThrottleVip"
		vk.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		vk.custom_minimum_size.x = 260
		g.add_child(vk)
		vk.pressed.connect(func() -> void: ShopEntry.open("vip", p, AutoThrottle.BENEFIT))
	g = OptionsKit.group(box, Tr.t("options.grp.touch"))
	OptionsKit.choice(g, Tr.t("options.touch_overlay"), [Tr.t("options.touch_overlay_0"), Tr.t("options.touch_overlay_1"),
			Tr.t("options.touch_overlay_2")], clampi(int(s.touch_overlay), 0, 2), func(i: int) -> void: s.touch_overlay = i)   # T-362
	OptionsKit.hint(g, Tr.t("options.touch_overlay_hint"))
	OptionsKit.slider(g, Tr.t("options.touch_size"), s.touch_scale, 0.7, 1.3, 0.05, func(v: float) -> void: s.touch_scale = v, true)
	var tg: GridContainer = OptionsKit.grid(g)
	OptionsKit.toggle(tg, Tr.t("options.touch_lefty"), s.touch_lefty, func(on: bool) -> void: s.touch_lefty = on)
	OptionsKit.toggle(tg, Tr.t("options.touch_safe"), s.touch_safe, func(on: bool) -> void: s.touch_safe = on)
	OptionsKit.toggle(tg, Tr.t("options.throttle_progressive"), s.throttle_progressive, func(on: bool) -> void: s.throttle_progressive = on)
	OptionsKit.toggle(tg, Tr.t("options.tilt"), s.use_tilt, func(on: bool) -> void: s.use_tilt = on)
	OptionsKit.toggle(tg, Tr.t("options.tilt_invert"), s.tilt_invert, func(on: bool) -> void: s.tilt_invert = on)
	OptionsKit.toggle(tg, Tr.t("options.touch_click"), s.touch_click, func(on: bool) -> void: s.touch_click = on)
	OptionsKit.toggle(tg, Tr.t("options.touch_cockpit"), s.touch_cockpit, func(on: bool) -> void: s.touch_cockpit = on)   # T-514
	OptionsKit.hint(g, Tr.t("options.throttle_progressive_hint"))
	OptionsKit.toggle(g, Tr.t("options.haptics"), s.haptics, func(on: bool) -> void: s.haptics = on)   # T-219
	OptionsKit.hint(g, Tr.t("options.lane_hint"))
	g = OptionsKit.group(box, Tr.t("options.grp.keys"))
	OptionsKit.hint(g, Tr.t("options.keys_hint"))
	var rv: Button = GarageKeys.key(Tr.t("race.review_controls"), "", false, OptionsKit.ROW_H, 15, false)   # T-362
	rv.name = "ReviewControls"
	rv.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	rv.custom_minimum_size.x = 260
	g.add_child(rv)
	rv.pressed.connect(func() -> void: ControlsHint.open_review(p))
	TutorialOptions.add_review(p, g)                # T-630: Rever o tutorial


static func _graphics(p: OptionsPanel, box: VBoxContainer) -> void:
	var s: Node = p._s
	var g: VBoxContainer = OptionsKit.group(box, Tr.t("options.grp.screen"))
	var bgs: Array[String] = MenuBackdrop.KINDS
	OptionsKit.choice(g, Tr.t("options.menu_bg"), _names("options.menu_bg_", bgs), maxi(bgs.find(String(s.menu_bg)), 0),
			func(i: int) -> void:
				s.menu_bg = bgs[i]
				p.menu_bg_changed.emit())
	OptionsKit.hint(g, Tr.t("options.menu_bg_hint"))
	var sizes: Array = [Tr.t("options.ui_size_auto") % roundi(UiScale.auto_factor_here() * 100.0)]   # T-586
	for k in range(1, UiScale.SIZES.size()):
		sizes.append("%d%%" % roundi(UiScale.SIZES[k] * 100.0))
	OptionsKit.choice(g, Tr.t("options.ui_size"), sizes, clampi(int(s.ui_size), 0, sizes.size() - 1),
			func(i: int) -> void:
				s.ui_size = i
				UiScale.apply(p.get_tree()))
	OptionsKit.hint(g, Tr.t("options.ui_size_hint"))
	var qs: Array = [Tr.t("options.quality_low"), Tr.t("options.quality_mid"), Tr.t("options.quality_high")]
	if UltraLook.available():                 # T-189: Ultra so no PC (Forward+)
		qs.append(Tr.t("options.quality_ultra"))
	OptionsKit.level(g, Tr.t("options.quality"), qs, mini(s.quality, qs.size() - 1), func(i: int) -> void: s.quality = i)
	OptionsKit.hint(g, Tr.t("options.quality_hint"))
	if UltraLook.available():
		OptionsKit.hint(g, Tr.t("options.quality_ultra_hint"))
	g = OptionsKit.group(box, Tr.t("options.grp.effects"))
	var grid: GridContainer = OptionsKit.grid(g)
	var fx_sw: Dictionary = {}                   # T-606: chaves que o "Reduzir efeitos" atualiza na tela
	fx_sw["fx_speed"] = OptionsKit.toggle(grid, Tr.t("options.fx_speed"), s.fx_speed, func(on: bool) -> void: s.fx_speed = on)
	OptionsKit.toggle(grid, Tr.t("options.fx_reflections"), s.fx_reflections, func(on: bool) -> void: s.fx_reflections = on)
	OptionsKit.toggle(grid, Tr.t("options.fx_trails"), s.fx_trails, func(on: bool) -> void: s.fx_trails = on)
	fx_sw["fx_impact"] = OptionsKit.toggle(grid, Tr.t("options.fx_impact"), s.fx_impact, func(on: bool) -> void: s.fx_impact = on)
	OptionsKit.toggle(grid, Tr.t("options.fx_life"), s.fx_life, func(on: bool) -> void: s.fx_life = on)
	OptionsKit.toggle(grid, Tr.t("options.combo_hud"), s.combo_hud, func(on: bool) -> void: s.combo_hud = on)   # T-321
	fx_sw["fx_drama"] = OptionsKit.toggle(grid, Tr.t("options.fx_drama"), s.fx_drama, func(on: bool) -> void: s.fx_drama = on)      # T-321
	if UltraLook.available():
		OptionsKit.toggle(grid, Tr.t("options.fx_motion_blur"), s.fx_motion_blur, func(on: bool) -> void: s.fx_motion_blur = on)
	OptionsKit.hint(g, Tr.t("options.fx_hint"))
	g = OptionsKit.group(box, Tr.t("options.grp.comfort"))
	g.name = "ComfortGroup"                      # T-610: capturas (--options-scroll=comfort) acham o grupo
	var all_sw: MetalSwitch = null
	if ReduceEffects.enabled():                  # T-606: "Reduzir efeitos" (chave unica; so com corrida_cinematica)
		all_sw = OptionsKit.toggle(g, Tr.t("options.fx_reduce_all"), s.fx_reduce_all, func(on: bool) -> void:
			var vals: Dictionary = ReduceEffects.apply(s, on)   # antes do save() do OptionsKit; a tela mostra as chaves novas
			for k in fx_sw:
				if vals.has(k) and is_instance_valid(fx_sw[k]):
					(fx_sw[k] as MetalSwitch).set_pressed_no_signal(bool(vals[k]))
					(fx_sw[k] as MetalSwitch).queue_redraw())
		all_sw.name = "ReduceAll"
		OptionsKit.hint(g, Tr.t("options.fx_reduce_all_hint"))
	fx_sw["fx_reduce_flash"] = OptionsKit.toggle(g, Tr.t("options.fx_reduce_flash"), s.fx_reduce_flash, func(on: bool) -> void: s.fx_reduce_flash = on)   # T-204
	fx_sw["fx_reduce_shake"] = OptionsKit.toggle(g, Tr.t("options.fx_reduce_shake"), s.fx_reduce_shake, func(on: bool) -> void: s.fx_reduce_shake = on)   # T-219
	fx_sw["fx_ui_reduce"] = OptionsKit.toggle(g, Tr.t("options.fx_ui_reduce"), s.fx_ui_reduce, func(on: bool) -> void: s.fx_ui_reduce = on)   # T-328
	LegalOptions.lights_key(p, g)                # T-541: o aviso de luzes da 1a abertura
	g = OptionsKit.group(box, Tr.t("options.grp.camera"))
	var cams: Array[String] = RaceCamRig.IDS                 # T-198: camera da corrida e retrovisor
	OptionsKit.choice(g, Tr.t("options.race_cam"), _names("options.race_cam_", cams), maxi(cams.find(s.race_cam), 0),
			func(i: int) -> void:
				s.race_cam = cams[i]
				s.race_cam_routes = {})                       # a escolha aqui vale para todas as rotas
	OptionsKit.choice(g, Tr.t("options.mirror"), [Tr.t("options.mirror_auto"), Tr.t("options.mirror_on"), Tr.t("options.mirror_off")],
			s.mirror_mode, func(i: int) -> void: s.mirror_mode = i)
	OptionsKit.toggle(g, Tr.t("options.cam_letterbox"), s.cam_letterbox, func(on: bool) -> void: s.cam_letterbox = on)
	OptionsKit.hint(g, Tr.t("options.cam_hint"))
	g = OptionsKit.group(box, Tr.t("options.grp.cockpit"))
	OptionsKit.toggle(g, Tr.t("options.cockpit_view"), s.cockpit_view, func(on: bool) -> void: s.cockpit_view = on)   # T-325
	OptionsKit.choice(g, Tr.t("options.cockpit_sway"), [Tr.t("options.cockpit_sway_0"), Tr.t("options.cockpit_sway_1"),
			Tr.t("options.cockpit_sway_2")], clampi(int(s.cockpit_sway), 0, 2), func(i: int) -> void: s.cockpit_sway = i)
	OptionsKit.hint(g, Tr.t("options.cockpit_hint"))


static func _audio(p: OptionsPanel, box: VBoxContainer) -> void:
	var s: Node = p._s
	var g: VBoxContainer = OptionsKit.group(box, Tr.t("options.grp.volume"))
	# T-463: 4 separate sliders; moving one marks it (Settings.touch_audio), the others follow the factory value
	for pair in [["options.music", "music_volume"], ["options.engine_volume", "engine_volume"], ["options.sfx", "sfx_volume"],
			["options.voices", "voice_volume"]]:
		var key: String = String(pair[1])
		OptionsKit.slider(g, Tr.t(String(pair[0])), float(s.get(key)), 0.0, 1.0, 0.05, func(v: float) -> void:
			s.set(key, v)
			s.touch_audio(key), true)
	OptionsKit.hint(g, Tr.t("options.volume_hint"))
	g = OptionsKit.group(box, Tr.t("options.grp.voices"))
	OptionsKit.toggle(g, Tr.t("options.voice_strong"), s.voice_strong, func(on: bool) -> void: s.voice_strong = on)
	OptionsKit.choice(g, Tr.t("options.voice_subs"), [Tr.t("options.voice_subs_0"), Tr.t("options.voice_subs_1"), Tr.t("options.voice_subs_2")],
			clampi(int(s.voice_subs), 0, 2), func(i: int) -> void: s.voice_subs = i)
	OptionsKit.hint(g, Tr.t("options.voice_hint"))


static func _account(p: OptionsPanel, box: VBoxContainer) -> void:
	var gs: Node = p._gs
	AccountOptions.build(p, box)                 # T-456: conta (Google/convidado), nome e personagem
	LegalOptions.build(p, box)                   # T-541: idade, termos, responsavel
	var g: VBoxContainer = OptionsKit.group(box, Tr.t("options.grp.code"))
	OptionsKit.hint(g, Tr.t("options.code_hint"))
	var f: Array = OptionsKit.field(g, String(gs.profile["player_code"]), "", Tr.t("options.use_code"), 12)
	var edit: LineEdit = f[0]
	edit.name = "PlayerCode"
	(f[1] as Button).name = "UseCode"
	(f[1] as Button).pressed.connect(func() -> void:
		var code: String = edit.text.strip_edges().to_upper()
		if code.length() >= 6 and code != String(gs.profile["player_code"]):
			gs.adopt_player_code(code)
			p.profile_changed.emit())
	g = OptionsKit.group(box, Tr.t("options.grp.profile"))
	var reset: SafetyKey = SafetyKey.make(Tr.t("options.reset"), 44.0)   # tampa de seguranca + confirmacao (2 toques)
	reset.name = "Reset"
	reset.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	reset.custom_minimum_size.x = 280
	reset.opened.connect(func() -> void:                 # T-466: o 2o toque e o SIM, APAGAR do DialogoDekotora
		ask_reset(p).answered.connect(func(id: String) -> void:
			if id != "sim":
				if is_instance_valid(reset):
					reset.close_cover()
				return
			gs.new_profile()
			p.profile_changed.emit()))
	g.add_child(reset)


## T-466: "Apagar o perfil e recomeçar?" (DialogoDekotora, perigo): answers "sim" / "nao" (Esc / Back = "nao").
static func ask_reset(parent: Node) -> DialogoDekotora:
	return Dialogos.confirmar(Tr.t("options.reset_q"), "", Tr.t("options.reset_yes"), Tr.t("menu.cancel"), true,
			{"nome": "ResetConfirm", "alerta": Tr.t("menu.new_career_warn"), "icone": "rotate-ccw", "pai": parent})


static func _advanced(p: OptionsPanel, box: VBoxContainer) -> void:
	var s: Node = p._s
	if not DevAccess.allowed():                # T-538/T-555: players never see test tools
		return
	_tests(p, box)
	_race_tests(p, box)                        # T-555: rain, FPS and engine sound (they left Graficos and Audio)
	var g: VBoxContainer = OptionsKit.group(box, Tr.t("options.grp.explorer"))   # T-181: camera livre de exploracao
	OptionsKit.toggle(g, Tr.t("options.explorer_mode"), s.explorer_mode, func(on: bool) -> void: s.explorer_mode = on)
	OptionsKit.hint(g, Tr.t("options.explorer_hint"))
	OptionsKit.hint(g, Tr.t("options.explorer_keys"))
	if CreatorGate.menu_item_visible():         # T-314: Modo Criador (so build de debug com o editor dentro)
		_creator(p, box)


## T-555 (Marco): only to test. In the game the rain comes from each stage's weather.
static func _race_tests(p: OptionsPanel, box: VBoxContainer) -> void:
	var s: Node = p._s
	var g: VBoxContainer = OptionsKit.group(box, Tr.t("options.grp.race_test"))
	var rain: MetalSwitch = OptionsKit.toggle(g, Tr.t("options.fx_rain"), s.fx_rain, func(on: bool) -> void: s.fx_rain = on)
	rain.get_parent().name = "TestRain"
	var fps: MetalSwitch = OptionsKit.toggle(g, Tr.t("options.show_fps"), s.show_fps, func(on: bool) -> void: s.show_fps = on)
	fps.get_parent().name = "TestFps"
	var es: Array[String] = ["", "loops", "el", "rec", "synth", "mix", "old"]   # T-220/T-298/T-404: som do motor (comparar)
	OptionsKit.choice(g, Tr.t("options.engine_sound"), es.map(func(k: String) -> String: return Tr.t("options.engine_sound_" + (k if k != "" else "default"))),
			maxi(es.find(String(s.engine_sound)), 0), func(i: int) -> void: s.engine_sound = es[i])
	OptionsKit.hint(g, Tr.t("options.engine_sound_hint"))


static func _tests(p: OptionsPanel, box: VBoxContainer) -> void:
	var s: Node = p._s
	var g: VBoxContainer = OptionsKit.group(box, Tr.t("options.grp.test"))
	if OS.is_debug_build():                    # T-289: medidor de desempenho do APK de teste
		OptionsKit.toggle(g, Tr.t("options.perf_probe"), s.perf_probe, func(on: bool) -> void: s.perf_probe = on)
		OptionsKit.hint(g, Tr.t("options.perf_probe_hint"))
		var cp: Button = GarageKeys.key(Tr.t("options.perf_copy"), "", false, OptionsKit.ROW_H, 15, false)
		cp.name = "PerfCopy"
		cp.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		cp.custom_minimum_size.x = 300
		g.add_child(cp)
		var msg: Label = OptionsKit.message(g)
		cp.pressed.connect(func() -> void:
			var txt: String = PerfProbe.all_reports_text()
			if txt != "":
				DisplayServer.clipboard_set(txt)
			msg.text = Tr.t("options.perf_copied") if txt != "" else Tr.t("options.perf_none"))
	OptionsKit.toggle(g, Tr.t("options.dev_unlock"), s.dev_unlock, func(on: bool) -> void: GameState.set_dev_unlock(on))
	OptionsKit.hint(g, Tr.t("options.dev_unlock_hint"))
	_economy(box)


## T-434: interruptores da economia nova (so neste aparelho, user://economy_flags.json). `--eco=` na linha de comando
## manda mais que o menu (o aviso diz qual vale agora).
static func _economy(box: VBoxContainer) -> void:
	var g: VBoxContainer = OptionsKit.group(box, Tr.t("options.eco_title"))
	OptionsKit.hint(g, Tr.t("options.eco_hint"))
	for n in EconomyFlags.NAMES:
		var sw: MetalSwitch = OptionsKit.toggle(g, Tr.t("options.eco." + n), EconomyFlags.user_value(n),
			func(on: bool) -> void: EconomyFlags.set_user(n, on))
		sw.name = "Eco_" + n
	if EconomyFlags.cmdline_override() != "":
		OptionsKit.hint(g, Tr.t("options.eco_cmdline", [EconomyFlags.cmdline_override()]))


## T-314: Modo Criador. 1a vez: o Marco define o codigo (min. 4 caracteres; so o hash vai para o settings.cfg). Depois:
## digitar o codigo libera o editor nesta sessao e abre a tela RIVAIS.
static func _creator(p: OptionsPanel, box: VBoxContainer) -> void:
	var s: Node = p._s
	var g: VBoxContainer = OptionsKit.group(box, Tr.t("options.creator"))
	var has: bool = CreatorGate.has_code(String(s.creator_code_hash))
	OptionsKit.hint(g, Tr.t("options.creator_hint") if has else Tr.t("options.creator_define_hint"))
	var f: Array = OptionsKit.field(g, "", Tr.t("options.creator_code"), Tr.t("options.creator_open") if has else Tr.t("options.creator_define"), 32)
	var edit: LineEdit = f[0]
	edit.name = "CreatorCode"
	edit.secret = true
	var go: Button = f[1]
	go.name = "CreatorGo"
	go.custom_minimum_size.x = 220
	var msg: Label = OptionsKit.message(g)
	go.pressed.connect(func() -> void:
		var code: String = edit.text.strip_edges()
		if code.length() < CreatorGate.MIN_CODE:
			msg.text = Tr.t("options.creator_short", [CreatorGate.MIN_CODE])
			return
		if not CreatorGate.has_code(String(s.creator_code_hash)):
			s.creator_code_hash = CreatorGate.hash_code(code)
			s.save_settings()
		if CreatorGate.try_unlock(code, String(s.creator_code_hash)):
			SceneFader.go(p.get_tree(), CreatorGate.EDITOR_SCENE)
		else:
			msg.text = Tr.t("options.creator_wrong"))
