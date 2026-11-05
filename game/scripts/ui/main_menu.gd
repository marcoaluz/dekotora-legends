extends Node3D
## Tela inicial (T-300): cena viva 3D atras (MenuBackdrop; padrao = patio do posto de caminhoneiros, MenuBgTruckStop) e
## o menu em faixas pintadas (MenuHome): Campanha (proximo frete liberado), Fretes (mercado), Garagem, Multiplayer,
## Corrida rapida e as pequenas Configuracoes, Diario de direcao (recordes, nova carreira) e Sair. Focar uma faixa
## leva a camera ao lugar dela na cena; confirmar toca o taiko e espera 0,3 s. Tocar no caminhao (ou H / botao X do
## controle) buzina e acende os farois. Dinheiro, fama e codigo nas placas do canto; progresso no radio do caminhao.
## Depuracao: --screen=options|market|campaign|newcareer|diary, --menu-focus=ID (foco + camera numa faixa), --menu-horn,
## --menu-train, --menu-tour=PASTA (MenuTour), --shot=ARQUIVO.png [--shot-delay=S], --demo-body=graneleira (perfil de teste user://demo_profile.json).

## Seconds without input before the camera goes back to the truck (attract mode).
const IDLE_BACK_S: float = 9.0

var stage: MenuBackdrop
var home: MenuHome
var _ui: Control
var _panel: Control
var _idle: float = 0.0


func _ready() -> void:
	AudioBus.play_music("menu_citypop")
	if not "--no-prefetch" in OS.get_cmdline_user_args():   # T-208: le a corrida em segundo plano (Continuar abre mais rapido)
		get_tree().create_timer(1.0).timeout.connect(func() -> void: SceneFader.prefetch("res://scenes/race/race3d.tscn"))
	get_node("/root/GameState").pending_contract = {}   # corrida abandonada nao leva o contrato adiante
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--demo-body="):                # nunca no perfil real
			var gs: Node = get_node("/root/GameState")
			gs.save_path = "user://demo_profile.json"
			gs.new_profile()
			gs.profile["fame"] = 500
			gs.profile["body"] = a.substr(12)
		elif a.begins_with("--campaign-demo="):            # T-304 capturas: novo|meio|recusa|chefe|fama|tudo (perfil de teste)
			_campaign_demo(a.substr(16))
	DebugShot.force_window(self)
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
		"newcareer":
			_show_main()
			_confirm_new_career()
		_:
			_show_main(focus)
	if PerfProbe.enabled():                       # T-289 no menu: Opcoes > Avancado (build de teste) ou -- --perf
		var probe := PerfProbe.new()
		probe.route_id = "menu_principal"
		probe.time_id = "noite"
		probe.phase_fn = func() -> String: return "corrida"   # a fase "corrida" e a que entra no resumo
		add_child(probe)
	if MenuTour.wanted():                         # depuracao: prints e video da camera por faixa (T-300)
		var tour := MenuTour.new()
		add_child(tour)
		tour.home = home
	if "--menu-horn" in OS.get_cmdline_user_args():
		get_tree().create_timer(0.6).timeout.connect(stage.honk)
	DebugShot.arm(self)


## T-304 (depuracao): perfil de teste em user://demo_profile.json no ponto pedido da campanha (nunca o perfil real).
func _campaign_demo(kind: String) -> void:
	var gs: Node = get_node("/root/GameState")
	gs.save_path = "user://demo_profile.json"
	gs.new_profile()
	get_node("/root/Settings").dev_unlock = false
	var routes: Array[RouteDef] = FreightMarket.all_routes()
	var won: int = {"novo": 0, "meio": 1, "recusa": 1, "chefe": 2, "fama": 2, "tudo": routes.size()}.get(kind, 0)
	gs.profile["fame"] = {"novo": 0, "meio": 30, "recusa": 30, "chefe": 80, "fama": 35, "tudo": 120}.get(kind, 0)
	get_node("/root/Settings").dev_unlock = kind in ["meio", "chefe"]   # o rival aceita (perfil de teste sem pecas)
	for i in won:
		gs.profile["routes_done"][String(routes[i].id)] = {"won": true, "best_time": 130.0 + i * 11.5, "best_position": 1}


func _clear_panel() -> void:
	if _panel != null:
		_panel.queue_free()
	home = null
	_panel = Control.new()
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(_panel)


## Proximo frete: o primeiro liberado e ainda nao vencido; null se todos ja foram vencidos.
func _next_route() -> RouteDef:
	var gs: Node = get_node("/root/GameState")
	for r in FreightMarket.all_routes():
		if gs.route_unlocked(r) and not gs.route_won(String(r.id)):
			return r
	return null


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
	if focus != "" and home.banner(focus) != null:
		home.banner(focus).grab_focus.call_deferred()
	else:
		home.focus_first.call_deferred("campaign")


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
			SceneFader.go(get_tree(), "res://scenes/lobby/lobby.tscn")
		"quick":
			_quick_race()
		"settings":
			_show_options()
		"diary":
			_show_diary()
		"quit":
			get_tree().quit()


func _continue() -> void:
	var r: RouteDef = _next_route()
	if r == null:                                 # tudo vencido: abre o mercado para escolher
		_show_market()
		return
	var gs: Node = get_node("/root/GameState")
	if not bool(gs.rival_refusal(String(r.id)).get("ok", true)):   # o rival recusa: o mercado mostra a fala e o que falta
		_show_market()
		return
	gs.pending_route = r
	for c in gs.contract_board():                 # usa o melhor contrato do trecho que cabe no bau
		if String(c["route"]) == String(r.id) and gs.contract_block_reason(c) == "":
			if gs.pending_contract.is_empty() or int(c["reward"]) > int(gs.pending_contract["reward"]):
				gs.pending_contract = (c as Dictionary).duplicate()
	SceneFader.go(get_tree(), "res://scenes/race/race3d.tscn")


func _quick_race() -> void:
	var gs: Node = get_node("/root/GameState")
	gs.pending_route = null
	gs.pending_contract = {}
	SceneFader.go(get_tree(), "res://scenes/race/race3d.tscn")


func _show_market() -> void:
	_clear_panel()
	stage.focus_spot("freight")
	var fm := FreightMarket.new()
	fm.back_pressed.connect(_back_to("freight"))
	fm.contract_chosen.connect(func(c: Dictionary) -> void:
		get_node("/root/GameState").accept_contract(c)
		SceneFader.go(get_tree(), "res://scenes/race/race3d.tscn"))
	_panel.add_child(fm)


## T-304: trecho da Campanha = o primeiro ainda nao vencido, mesmo que falte Fama (a tela mostra o que falta);
## null = todos vencidos. CORRER so aparece se ele esta liberado (e o _continue usa o mesmo trecho).
func _campaign_route() -> RouteDef:
	var gs: Node = get_node("/root/GameState")
	for r in FreightMarket.all_routes():
		if not gs.route_won(String(r.id)):
			return r
	return null


## T-301: tela da Campanha: o proximo trecho e o rival dele com a foto (o chefe = Rival1), CORRER ou o mercado.
func _show_campaign() -> void:
	_clear_panel()
	stage.focus_spot("campaign")
	var b := CampaignBriefing.new()
	b.build(get_node("/root/GameState"), _campaign_route())
	b.back_pressed.connect(_back_to("campaign"))
	b.race_pressed.connect(_continue)
	b.market_pressed.connect(_show_market)
	_panel.add_child(b)
	b.main_button.grab_focus.call_deferred()


func _show_diary() -> void:
	_clear_panel()
	stage.focus_spot("diary")
	var d := DrivingDiary.new()
	d.build(get_node("/root/GameState"))
	d.back_pressed.connect(_back_to("diary"))
	d.new_career_pressed.connect(_confirm_new_career)
	_panel.add_child(d)
	d.first_button.grab_focus.call_deferred()


## Volta ao menu com o foco na faixa de onde veio.
func _back_to(id: String) -> Callable:
	return func() -> void:
		_show_main()
		if home != null and home.banner(id) != null:
			home.banner(id).quiet = true
			home.banner(id).grab_focus.call_deferred()


func _confirm_new_career() -> void:
	var shade := ColorRect.new()                  # modal: escurece o fundo e bloqueia cliques
	shade.color = Color(0, 0, 0, 0.6)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.add_child(center)
	var p: PanelContainer = UiKit.glass_panel(0.96)
	p.custom_minimum_size = Vector2(460, 0)
	center.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	p.add_child(v)
	v.add_child(UiKit.screen_title(Tr.t("menu.new_career_q"), "rotate-ccw"))
	var warn: Label = UiTheme.label(Tr.t("menu.new_career_warn"), 17, UiTheme.TEXT_DIM)
	warn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	warn.custom_minimum_size = Vector2(430, 0)
	v.add_child(warn)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	var cancel: Button = UiTheme.button(Tr.t("menu.cancel"), Vector2(150, 46))
	cancel.pressed.connect(shade.queue_free)
	row.add_child(cancel)
	var ok: Button = UiKit.primary_button(Tr.t("menu.confirm"), "", Vector2(200, 46))
	ok.pressed.connect(func() -> void:
		var gs: Node = get_node("/root/GameState")
		gs.new_profile()
		stage.set_body(String(gs.profile.get("body", "base")))
		_show_main())
	row.add_child(ok)
	v.add_child(row)
	cancel.grab_focus.call_deferred()             # o foco comeca no botao seguro


func _show_options() -> void:
	_clear_panel()
	stage.focus_spot("settings")
	var op := OptionsPanel.new()
	op.back_pressed.connect(_back_to("settings"))
	op.profile_changed.connect(func() -> void:
		stage.refresh_truck()
		_show_main())
	op.menu_bg_changed.connect(_swap_backdrop)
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
	_idle += delta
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
