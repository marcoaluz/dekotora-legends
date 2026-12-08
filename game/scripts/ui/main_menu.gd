extends Node3D
## Tela inicial (T-300): cena viva 3D atras (MenuBackdrop; padrao = patio do posto de caminhoneiros, MenuBgTruckStop) e
## o menu em faixas pintadas (MenuHome): Campanha (proximo frete liberado), Fretes (mercado), Garagem, Multiplayer,
## Corrida rapida e as pequenas Configuracoes, Diario de direcao (recordes, nova carreira) e Sair. Focar uma faixa
## leva a camera ao lugar dela na cena; confirmar toca o taiko e espera 0,3 s. Tocar no caminhao (ou H / botao X do
## controle) buzina e acende os farois. Dinheiro, fama e codigo nas placas do canto; progresso no radio do caminhao.
## T-494: LOJA = predio no patio (porta "Em breve" no beta; com --shop=... a tela da Loja).
## Depuracao: --screen=options|market|campaign|newcareer|diary|quick|profile|shop [--shop-tab=gems|vip|kits|pass|extras], --menu-focus=ID (foco + camera numa faixa), --menu-horn,
## --menu-train, --no-signature (sem a abertura sonora, T-444), --title / --no-title (tela de titulo T-521), --menu-tour=PASTA (MenuTour), --shot=ARQUIVO.png [--shot-delay=S], --demo-body=graneleira (perfil de teste user://demo_profile.json).

## Seconds without input before the camera goes back to the truck (attract mode).
const IDLE_BACK_S: float = 9.0

var stage: MenuBackdrop
var home: MenuHome
var _ui: Control
var _panel: Control
var _idle: float = 0.0
var _warm_sounds: bool = false          # T-445: warm the race sounds once the race scene has been read
var _building: bool = false             # T-462: shaders still warming behind the loading screen (the fader waits)
var _shop_layer: Node = null            # T-494: the shop screen open over the menu (the camera stays on the building)

const RACE_SCENE := "res://scenes/race/race3d.tscn"


func _ready() -> void:
	if not ChromeSignature.play_opening("menu_citypop"):     # T-444: abertura do jogo = assinatura 08 B, depois o menu
		AudioBus.play_music("menu_citypop")
	if not "--no-prefetch" in OS.get_cmdline_user_args():   # T-208: le a corrida em segundo plano (Continuar abre mais rapido)
		get_tree().create_timer(1.0).timeout.connect(func() -> void:
			SceneFader.prefetch(RACE_SCENE)
			_warm_sounds = not "--no-warmup" in OS.get_cmdline_user_args())
	get_node("/root/GameState").pending_contract = {}   # corrida abandonada nao leva o contrato adiante
	get_node("/root/GameState").rival_test = {}         # T-314: teste rapido do editor abandonado (pausa > menu)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--demo-body="):                # nunca no perfil real
			var gs: Node = get_node("/root/GameState")
			gs.save_path = "user://demo_profile.json"
			gs.new_profile()
			gs.profile["fame"] = 500
			gs.profile["body"] = a.substr(12)
		elif a.begins_with("--campaign-demo="):            # T-304/T-313 capturas (perfil de teste): ver _campaign_demo
			_campaign_demo(a.substr(16))
		elif a == "--profile-demo":                       # T-485 capturas: carreira de exemplo (perfil de teste)
			ProfileDemo.apply(get_node("/root/GameState"), get_node_or_null("/root/Settings"))
	for a in OS.get_cmdline_user_args():               # T-485 capturas: avatar escolhido, so num perfil de teste
		if a.begins_with("--profile-avatar=") and get_node("/root/GameState").save_path != GameState.SAVE_PATH:
			ProfileInfo.set_avatar(get_node("/root/GameState").profile, a.substr(17))
			if String(get_node("/root/GameState").profile.get("protagonist", "")) == "":   # (sem a escolha do piloto na frente)
				get_node("/root/GameState").profile["protagonist"] = "male_protagonist"
	PlayClock.ensure(get_tree())                         # T-541: tempo de jogo de menores (Painel do responsavel)
	var cine: Object = CinemaHook.create(self, "menu")   # T-515: gravacao de video (null no jogo normal)
	DebugShot.force_window(self)
	SceneFader.progress(get_tree(), 0.2)          # T-473: the loading screen shows up here if the wait passed 0,3 s
	stage = MenuBackdrop.create()
	add_child(stage)
	var layer := CanvasLayer.new()
	add_child(layer)
	_ui = Control.new()
	_ui.theme = UiTheme.make()
	_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_ui)
	var screen: String = ""
	var focus: String = ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--screen="):
			screen = a.substr(9)
		elif a.begins_with("--menu-focus="):
			focus = a.substr(13)
	match screen:
		"options":
			_show_options()
		"market":
			_show_market()
		"campaign":
			_show_campaign()
		"diary":
			_show_diary()
		"quick":                                      # T-354: escolha de trecho e clima da corrida rapida
			_quick_race()
		"profile":                                    # T-485: tela do Perfil (capturas: --profile-tab=...)
			_show_profile()
		"shop":                                       # T-494: a Loja (porta "Em breve" ou a tela; --shop-tab=gems|vip|...)
			_show_main("shop")
			ShopScreen.apply_debug_args(get_node("/root/GameState"))   # --t494-buy=... (so perfil de demonstracao)
			_show_shop.call_deferred(_arg("--shop-tab="))
		"newcareer":
			_show_main()
			_confirm_new_career()
		_ when TitleScreen.wanted(OS.get_cmdline_user_args()):   # T-521: tela de titulo em toda abertura do jogo
			_clear_panel()
			_show_title(focus)
		_:
			_open_start(focus)
	if PerfProbe.enabled():                       # T-289 no menu: Opcoes > Avancado (build de teste) ou -- --perf
		var probe := PerfProbe.new()
		probe.route_id = "menu_principal"
		probe.time_id = "noite"
		probe.phase_fn = func() -> String: return "corrida"   # a fase "corrida" e a que entra no resumo
		add_child(probe)
	_ui.add_child(MenuMapTip.make(func(p: Vector2) -> bool: return home != null and stage.map_hit(p)))   # T-392
	if MenuTour.wanted():                         # depuracao: prints e video da camera por faixa (T-300)
		var tour := MenuTour.new()
		add_child(tour)
		tour.home = home
	if cine != null:
		cine.set("home", home)
		add_child(cine as Node)
	if "--menu-horn" in OS.get_cmdline_user_args():
		get_tree().create_timer(0.6).timeout.connect(stage.honk)
	SceneFader.progress(get_tree(), 0.6)          # T-473: menu built; the 1st frame (truck stop, shaders) comes next
	DebugShot.arm(self)
	if StagedBuild.wanted(get_tree(), false, OS.get_cmdline_user_args()) and ShaderWarmup.enabled():
		_building = true                          # T-462: the 1st frames (the long one) behind the loading screen
		_warm_behind_screen.call_deferred()


## T-521: the title screen over the menu (on its own layer, below the loading screen); ENTRAR opens the start.
func _show_title(focus: String) -> void:
	var layer := CanvasLayer.new()
	layer.name = "TitleLayer"
	layer.layer = 10
	add_child(layer)
	var t: TitleScreen = TitleScreen.make()
	layer.add_child(t)
	DemoBadge.attach_top(t)                       # T-519: o aviso da demo tambem na tela de titulo
	t.entered.connect(func() -> void: _open_start(focus))
	t.tree_exited.connect(layer.queue_free)


## What the menu opens first: the first opening (welcome + sign-up, T-456), the after-race dialogue or the menu.
func _open_start(focus: String) -> void:
	if LegalGate.wanted(OS.get_cmdline_user_args()):        # T-541: aviso de luzes, idade, regras, responsavel
		_open_legal(focus)
	elif AccountGate.wanted(OS.get_cmdline_user_args()):        # T-456: primeira abertura (nunca obrigatoria p/ jogar)
		_clear_panel()
		GoogleInvite.mark_asked()                              # T-553: the first opening asks by itself
		AccountGate.open(_panel, get_node("/root/GameState"), stage, OS.get_cmdline_user_args(), _show_campaign, _show_main)
	elif not get_node("/root/GameState").campaign_outro.is_empty():   # T-313: volta de uma etapa: dialogo de depois
		_show_campaign()
	else:
		_show_main(focus)
		GoogleInvite.maybe(self)                              # T-553: a guest is reminded once per opening


## T-541: the legal screens before the welcome (LegalFlow on its own layer). ok = go on (the welcome or the menu);
## under 13 the game stays on the block screen. Debug captures (-- --legal=...) end on the menu.
func _open_legal(focus: String) -> void:
	_clear_panel()
	stage.focus_hero()
	var forced: bool = LegalGate.forced_step(OS.get_cmdline_user_args()) != ""
	LegalFlow.open_over(self).finished.connect(func(ok: bool) -> void:
		if not ok:
			return
		if forced:
			_show_main(focus)
		else:
			_open_start(focus))


func _warm_behind_screen() -> void:
	await ShaderWarmup.warm_behind_screen(stage, 0.62, 0.99)
	_building = false


## T-462: the fader keeps the loading screen while this is true.
func is_building() -> bool:
	return _building


## T-304/T-313 (depuracao): perfil de teste em user://demo_profile.json no ponto pedido da campanha (nunca o perfil
## real): novo | meio | recusa | fama | chefe | tudo; volta de uma etapa: venceu (o caminhao anda no mapa + dialogo de
## depois), perdeu, chefe_vencido (premio com a peca exclusiva). `--campaign-dialog=intro` abre o dialogo de antes.
func _campaign_demo(kind: String) -> void:
	var gs: Node = get_node("/root/GameState")
	gs.save_path = "user://demo_profile.json"
	gs.new_profile()
	get_node("/root/Settings").dev_unlock = false
	var stages: Array[CampaignStageDef] = gs.campaign().all_stages()
	var won: int = {"novo": 0, "meio": 1, "recusa": 1, "fama": 2, "chefe": 3, "venceu": 3, "perdeu": 3, "chefe_vencido": 4, "tudo": stages.size()}.get(kind, 0)
	gs.profile["fame"] = {"novo": 0, "meio": 30, "recusa": 30, "fama": 35, "chefe": 80, "venceu": 80, "perdeu": 80, "chefe_vencido": 120, "tudo": 120}.get(kind, 0)
	get_node("/root/Settings").dev_unlock = kind in ["meio", "chefe", "venceu", "perdeu"]   # o rival aceita (perfil sem pecas)
	for i in won:
		CampaignProgress.record(gs.profile, stages[i], {"outcome": "win", "position": 1, "time": 130.0 + i * 11.5})
	if kind in ["venceu", "chefe_vencido"]:
		var last: CampaignStageDef = stages[won - 1]
		gs.campaign_outro = {"stage": String(last.id), "won": true, "reward": {"first": kind == "chefe_vencido",
			"money": last.reward_money, "fame": last.reward_fame, "part": last.reward_part, "won": true}}
	elif kind == "perdeu":
		gs.campaign_outro = {"stage": String(stages[won].id), "won": false, "reward": {"first": false}}


func _clear_panel() -> void:
	if _panel != null:
		_panel.queue_free()
	home = null
	_panel = Control.new()
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(_panel)


## Menu de faixas. `focus` = faixa que comeca com foco E com a camera no lugar dela (capturas); "" = Campanha sem
## mexer a camera (o caminhao fica na vitrine).
func _show_main(focus: String = "") -> void:
	_clear_panel()
	stage.focus_hero()
	home = MenuHome.new()
	home.build(get_node("/root/GameState"))
	home.spotlight.connect(func(id: String) -> void:
		_idle = 0.0
		stage.focus_spot(id))
	home.chosen.connect(_choose)
	_panel.add_child(home)
	DemoBadge.attach_bottom(_panel)               # T-519: "Demo: chefes 1 a 4" embaixo, no meio (nada no jogo completo)
	if focus != "" and home.banner(focus) != null:
		home.banner(focus).grab_focus.call_deferred()
	else:
		home.focus_first.call_deferred("campaign")
	ScreenTutorials.menu_shown(self, home)           # T-630: Campanha x Fretes, depois da 1a corrida


## O que cada faixa abre (depois da animacao de confirmacao).
func _choose(id: String) -> void:
	match id:
		"campaign":
			_show_campaign()
		"freight":
			_show_market()
		"garage":
			SceneFader.go(get_tree(), "res://scenes/garage/garage.tscn")
		"multiplayer":
			if not GameEdition.is_demo():             # T-571: no online room in the demo
				SceneFader.go(get_tree(), "res://scenes/lobby/lobby.tscn")
		"quick":
			_quick_race()
		"settings":
			_show_options()
		"diary":
			_show_diary()
		"profile":                                    # T-485: foto do jogador no canto do menu
			_show_profile()
		"shop":                                       # T-494: o predio da Loja no patio
			_show_shop()
		"quit":
			get_tree().quit()


## T-494: a Loja e o predio do patio: a camera fica nele (portas abertas) e abre a porta da loja por cima do menu. Com
## os interruptores desligados (beta) = "Em breve" (ShopEntry); ligados = a tela da Loja (ShopScreen). Ao fechar, o
## foco volta para a faixa LOJA. `tab` = aba pedida (capturas).
func _show_shop(tab: String = "") -> void:
	if home == null:
		_show_main("shop")
	stage.focus_spot("shop")
	_idle = 0.0
	var dlg: DialogoDekotora = ShopEntry.open("loja", self, tab)
	_shop_layer = null
	if dlg == null:
		for c in get_children():
			if c is ShopScreen:
				_shop_layer = c
		if _shop_layer != null:
			(_shop_layer as ShopScreen).closed.connect(_shop_closed)
	else:
		dlg.closed.connect(_shop_closed)


func _shop_closed() -> void:
	_shop_layer = null
	if home != null and home.banner("shop") != null:
		home.banner("shop").quiet = true
		home.banner("shop").grab_focus.call_deferred()


func _arg(prefix: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(prefix):
			return a.substr(prefix.length())
	return ""


## T-354: CORRIDA RAPIDA abre a escolha de trecho e clima (QuickRacePicker); CORRER prepara o GameState e vai.
func _quick_race() -> void:
	_clear_panel()
	stage.focus_spot("quick")
	var qp := QuickRacePicker.new()
	qp.back_pressed.connect(_back_to("quick"))
	qp.race_pressed.connect(func() -> void: SceneFader.go(get_tree(), "res://scenes/race/race3d.tscn"))
	_panel.add_child(qp)


func _show_market() -> void:
	_clear_panel()
	stage.focus_spot("freight")
	stage.on_screen("market")                     # T-323: o atendente da casinha se curva
	var fm := FreightMarket.new()
	fm.back_pressed.connect(_back_to("freight"))
	fm.quick_pressed.connect(_quick_race)              # T-434: tanque vazio
	fm.contract_chosen.connect(func(c: Dictionary) -> void:
		get_node("/root/GameState").accept_contract(c)
		SceneFader.go(get_tree(), "res://scenes/race/race3d.tscn"))
	_panel.add_child(fm)


## T-301: tela da Campanha: o proximo trecho e o rival dele com a foto (o chefe = Rival1), CORRER ou o mercado.
func _show_campaign() -> void:
	_clear_panel()
	stage.focus_spot("campaign")
	var b := CampaignBriefing.new()
	b.build(get_node("/root/GameState"))
	b.back_pressed.connect(_back_to("campaign"))
	b.race_pressed.connect(func() -> void: SceneFader.go(get_tree(), "res://scenes/race/race3d.tscn"))   # T-313: start_stage ja feito
	b.market_pressed.connect(_show_market)
	b.quick_pressed.connect(_quick_race)               # T-434: tanque vazio
	_panel.add_child(b)
	b.main_button.grab_focus.call_deferred()
	for a in OS.get_cmdline_user_args():
		if a == "--campaign-dialog=intro":            # T-313 capturas: o dialogo antes da etapa
			b.press_race.call_deferred()
		elif a == "--campaign-dialog=skip":           # T-313 capturas: fecha o dialogo de depois (mostra o premio)
			b.debug_skip.call_deferred()
		elif a.begins_with("--dialog-line="):           # T-313 capturas: vai para a fala N do dialogo aberto
			b.debug_line.call_deferred(int(a.substr(14)))
		elif a == "--campaign-map=japan":             # T-313 capturas: o mapa parado na vista do Japao
			b.road_map.want_chapter = false
		elif a == "--campaign-map=settle":
			b.road_map.settle.call_deferred()


func _show_diary() -> void:
	_clear_panel()
	stage.focus_spot("diary")
	var d := DrivingDiary.new()
	d.build(get_node("/root/GameState"))
	d.back_pressed.connect(_back_to("diary"))
	d.new_career_pressed.connect(func() -> void: _confirm_new_career(d.career_closed))
	_panel.add_child(d)
	d.first_button.grab_focus.call_deferred()


## T-485: Perfil (foto, nome, voz, Carreira). VOLTAR devolve o foco a foto do canto.
func _show_profile() -> void:
	_clear_panel()
	stage.focus_hero()
	var ps := ProfileScreen.new()
	ps.setup(get_node("/root/GameState"), get_node_or_null("/root/Settings"), get_node_or_null("/root/Account"))
	ps.back_pressed.connect(func() -> void:
		_show_main()
		if home != null and home.profile_chip != null:
			home.profile_chip.grab_focus.call_deferred())
	_panel.add_child(ps)


## Volta ao menu com o foco na faixa de onde veio.
func _back_to(id: String) -> Callable:
	return func() -> void:
		_show_main()
		if home != null and home.banner(id) != null:
			home.banner(id).quiet = true
			home.banner(id).grab_focus.call_deferred()


## NOVA CARREIRA: confirmacao (T-466: DialogoDekotora pelo CareerConfirm). `on_cancel` = o Diario fecha a tampa da tecla.
func _confirm_new_career(on_cancel: Callable = Callable()) -> void:
	var dlg: DialogoDekotora = CareerConfirm.ask(self)
	dlg.answered.connect(func(id: String) -> void:
		if id != CareerConfirm.YES:
			if on_cancel.is_valid():
				on_cancel.call()
			return
		var gs: Node = get_node("/root/GameState")
		gs.new_profile()
		stage.set_body(String(gs.profile.get("body", "base")))
		_show_main())


func _show_options() -> void:
	_clear_panel()
	stage.focus_spot("settings")
	var op := OptionsPanel.new()
	op.back_pressed.connect(_back_to("settings"))
	op.profile_changed.connect(func() -> void:
		stage.refresh_truck()
		_show_main())
	op.menu_bg_changed.connect(_swap_backdrop)
	op.language_changed.connect(func() -> void: _show_options.call_deferred())   # T-309: reabre no idioma novo
	_panel.add_child(op)


## Opcoes > Graficos > Fundo da tela inicial: troca o cenario 3D na hora (o painel de opcoes continua aberto).
func _swap_backdrop() -> void:
	var old: MenuBackdrop = stage
	stage = MenuBackdrop.create(String(get_node("/root/Settings").menu_bg))
	add_child(stage)
	move_child(stage, old.get_index())
	old.queue_free()
	stage.focus_default()


func _process(delta: float) -> void:
	if _warm_sounds and SceneFader.prefetch_done(RACE_SCENE):   # T-445: one load at a time on the worker threads
		_warm_sounds = false
		AudioBus.warm(AudioBus.RACE_WARM)
	_idle += delta
	if _shop_layer != null and is_instance_valid(_shop_layer):   # T-494: inside the shop the camera stays on it
		_idle = 0.0
	if _idle > IDLE_BACK_S and home != null and stage.spot != "":
		stage.focus_hero()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion or event is InputEventKey or event is InputEventJoypadButton or event is InputEventScreenTouch:
		_idle = 0.0


## Buzina: tecla/botao "horn" em qualquer momento do menu; toque/clique em cima do caminhao (fora das faixas).
func _unhandled_input(event: InputEvent) -> void:
	if home == null:
		return
	if event.is_action_pressed("horn"):
		stage.honk()
		get_viewport().set_input_as_handled()
		return
	var pos := Vector2.INF
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		pos = (event as InputEventMouseButton).position
	elif event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		pos = (event as InputEventScreenTouch).position
	if pos != Vector2.INF and stage.truck_hit(pos):
		stage.honk()
		get_viewport().set_input_as_handled()
	elif pos != Vector2.INF and stage.map_hit(pos):           # T-392: the route map on the shop glass opens the Campaign
		get_viewport().set_input_as_handled()
		_show_campaign()
	elif pos != Vector2.INF and stage.spot == "shop" and stage.shop_hit(pos):   # T-494: tocar no predio da Loja abre a porta
		get_viewport().set_input_as_handled()
		_show_shop()
