class_name GarageLayout
extends RefCounted
## Esqueleto da tela da garagem (T-271), so containers (nada de posicao fixa): barra de cima (titulo + Saldo, Fama,
## Destaque), meio em 3 areas e barra de baixo agrupada.
##   ESQUERDA ~27%: abas, subcategorias (fixas) e a lista com rolagem (cartoes em 2 colunas).
##   CENTRO   ~49%: livre para o caminhao 3D (o arraste/toque passa para o palco); etiqueta PREVIA e avisos.
##   DIREITA  ~24%: ficha unica do item escolhido, com rolagem; T-592: botoes de acao numa barra fixa embaixo dela.
##   EMBAIXO: VOLTAR | CAMERA (Frente, Lado, Traseira, Teto, Rodas) | CONTROLE (Girar, Ver em movimento, Noite).
## Base 960x540 com "canvas_items/expand": 1920x1080, 1600x900 e 1366x768 tem o mesmo layout (so a escala muda);
## no celular 20:9 a tela fica mais larga e as 3 areas crescem na mesma proporcao.
## T-333 (kit da T-328, docs/DIRECAO_UI.md): titulo = marca CD + faixa laqueada com GARAGEM em ouro; Saldo/Fama/
## Destaque = placas de madeira laqueada com numeros de painel; os 2 paineis = placas de aco rebitadas; a barra de baixo
## = teclas de painel em faixas de vidro, com a lampada acesa na vista atual; Noite = interruptor de metal.

const LEFT_RATIO: float = 27.0
const CENTER_RATIO: float = 49.0
const RIGHT_RATIO: float = 24.0
const CAM_VIEWS: Array = [["front", "view.front"], ["side", "view.side"], ["rear", "view.rear"], ["roof", "view.roof"], ["wheel", "view.wheel"],
	["inside", "view.inside"]]   # T-391: ver por dentro (GarageInterior)


## Monta tudo dentro de `layer` e devolve as referencias (Dictionary).
static func build(layer: CanvasLayer) -> Dictionary:
	var ui: Dictionary = {}
	var root := Control.new()
	root.name = "GarageUi"
	root.theme = GarageKit.theme()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	var margin: MarginContainer = UiKit.screen_margin(12, 8)
	root.add_child(margin)
	var vb := VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_theme_constant_override("separation", 6)
	margin.add_child(vb)
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var title: HBoxContainer = GarageKitBars.title(Tr.t("garage.title"))
	top.add_child(title)
	top.add_child(UiKit.spacer())
	var chips := HBoxContainer.new()
	chips.name = "Chips"
	chips.add_theme_constant_override("separation", 6)
	chips.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(chips)
	vb.add_child(top)
	var mid := HBoxContainer.new()
	mid.name = "Mid"
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid.add_theme_constant_override("separation", 8)
	vb.add_child(mid)
	_left(mid, ui)
	_center(mid, ui)
	_right(mid, ui)
	_bottom(vb, ui)
	ui["root"] = root
	ui["chips"] = chips
	ui["mid"] = mid
	ui["title"] = title.get_meta("title")
	(func() -> void: GarageKitBars.intro(ui)).call_deferred()   # T-333: entrada (depois do 1o layout)
	return ui


static func _scroll(name: String) -> Array:
	var sc := TouchScroll.new()               # rola arrastando sobre os cartoes (T-165)
	sc.name = name
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 6)
	sc.add_child(box)
	return [sc, box]


static func _left(mid: HBoxContainer, ui: Dictionary) -> void:
	var p: PanelContainer = GarageKit.plate()
	p.name = "LeftPanel"
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.size_flags_stretch_ratio = LEFT_RATIO
	mid.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	p.add_child(v)
	var tabs := HBoxContainer.new()
	tabs.name = "Tabs"
	tabs.add_theme_constant_override("separation", 3)
	v.add_child(tabs)
	var subs := GridContainer.new()
	subs.name = "Subs"
	subs.add_theme_constant_override("h_separation", 3)
	subs.add_theme_constant_override("v_separation", 3)
	v.add_child(subs)
	v.add_child(GarageKit.groove())
	var fixed := VBoxContainer.new()            # seletor do encaixe (DECORACAO): fixo, nao rola junto com os cartoes
	fixed.name = "LeftFixed"
	fixed.add_theme_constant_override("separation", 4)
	v.add_child(fixed)
	var s: Array = _scroll("LeftScroll")
	v.add_child(s[0])
	ScrollMoreHint.attach(s[0])                        # T-592: cartao cortado na borda = "tem mais, arraste"
	ui["left_fixed"] = fixed
	ui["left_panel"] = p
	ui["tabs"] = tabs
	ui["subs"] = subs
	ui["left"] = s[1]


static func _center(mid: HBoxContainer, ui: Dictionary) -> void:
	var center := VBoxContainer.new()
	center.name = "Center"
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_stretch_ratio = CENTER_RATIO
	mid.add_child(center)
	var tag: Label = KitPalette.label("", KitPalette.display(), 15, GaragePreviewUi.PREVIEW_COLOR)   # "PREVIA · peca" no alto
	tag.name = "PreviewTagTop"
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var ts: GarageKitStyle = GarageKit.glass_box(KitPalette.NIGHT).pad(12, 4, 22, 4)
	ts.led = GaragePreviewUi.PREVIEW_COLOR                  # lampada ciana acesa no canto: "so para ver"
	ts.led_on = true
	tag.add_theme_stylebox_override("normal", ts)
	tag.visible = false
	center.add_child(tag)
	var ed: Label = KitPalette.label("", KitPalette.display(), 13, KitPalette.LED_AMBER)   # T-500: "EDITANDO · VAGA 2"
	ed.name = "FleetEditTag"
	ed.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ed.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var es: GarageKitStyle = GarageKit.glass_box(KitPalette.NIGHT).pad(12, 3, 22, 3)
	es.led = KitPalette.LED_AMBER
	es.led_on = true
	ed.add_theme_stylebox_override("normal", es)
	ed.visible = false
	center.add_child(ed)
	ui["fleet_tag"] = ed
	center.add_child(UiKit.spacer(true))
	var msg: Label = KitPalette.label("", KitPalette.text(true), 15, KitPalette.LED_AMBER)
	msg.name = "Flash"
	msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	msg.custom_minimum_size = Vector2(300, 0)          # T-272 e3: aviso longo (reembolso) virava uma coluna estreita
	msg.add_theme_stylebox_override("normal", GarageKit.glass_box(KitPalette.NIGHT).pad(14, 7, 14, 7))
	msg.visible = false
	center.add_child(msg)
	ui["center"] = center
	ui["tag"] = tag
	ui["msg"] = msg


static func _right(mid: HBoxContainer, ui: Dictionary) -> void:
	var p: PanelContainer = GarageKit.plate()
	p.name = "RightPanel"
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.size_flags_stretch_ratio = RIGHT_RATIO
	mid.add_child(p)
	var outer := VBoxContainer.new()                   # T-592: ficha que rola + barra de acoes fixa embaixo
	outer.name = "RightSheet"
	outer.add_theme_constant_override("separation", 4)
	p.add_child(outer)
	var s: Array = _scroll("RightScroll")
	outer.add_child(s[0])
	ScrollMoreHint.attach(s[0])
	var foot := VBoxContainer.new()                    # USAR / COMPRAR / INSTALAR...: sempre a vista (como o ACEITAR
	foot.name = "SheetFoot"                            # do mercado de fretes), onde o polegar alcanca
	foot.add_theme_constant_override("separation", 4)
	foot.visible = false
	outer.add_child(foot)
	(s[1] as Control).set_meta("sheet_foot", foot)
	ui["right_panel"] = p
	ui["right"] = outer                                # a ficha inteira (rolagem + barra): find_child acha tudo
	ui["sheet"] = s[1]                                 # o que rola (as fichas escrevem aqui)
	ui["sheet_foot"] = foot


static func _bottom(vb: VBoxContainer, ui: Dictionary) -> void:
	var row := HBoxContainer.new()
	row.name = "Bottom"
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 8)
	vb.add_child(row)
	var back: Button = GarageKeys.key(Tr.t("menu.back"), "chevron-left", false, 34, 15, false)
	back.name = "Back"
	back.add_to_group(BackNav.GROUP)                  # T-362: Esc / Voltar do Android = este botao
	back.custom_minimum_size.x = 96
	row.add_child(back)
	row.add_child(UiKit.spacer())
	var views: Dictionary = {}
	var cam: HBoxContainer = GarageKitBars.strip(row, Tr.t("garage.group_camera"))
	for vw in CAM_VIEWS:
		var b: Button = GarageKeys.key(Tr.t(String(vw[1])), "", false, 30, 13)
		b.name = "View_" + String(vw[0])
		cam.add_child(b)
		views[String(vw[0])] = b
	var ctrl: HBoxContainer = GarageKitBars.strip(row, Tr.t("garage.group_control"))
	var rot: Button = GarageKeys.key(Tr.t("view.rotate"), "rotate-3d", false, 30, 13)
	rot.name = "View_default"
	ctrl.add_child(rot)
	views["default"] = rot
	var spin: Button = GarageKeys.key(Tr.t("garage.spin_start"), "circle-play", false, 30, 13)
	spin.name = "Spin"
	ctrl.add_child(spin)
	var day: MetalSwitch = MetalSwitch.make(Tr.t("garage.btn_night"), false)   # NOITE: alavanca em cima = noite
	day.name = "DayNight"
	day.custom_minimum_size = Vector2(0, 30)
	day.add_theme_font_override("font", KitPalette.display())
	day.add_theme_font_size_override("font_size", 13)
	day.tooltip_text = Tr.t("garage.daynight_tip")
	ctrl.add_child(day)
	if VipState.on():                                 # T-496: modo foto (VIP; sem VIP abre a tela do VIP)
		var photo: Button = GarageKeys.key(Tr.t("photo.key"), "camera", false, 30, 13)
		photo.name = "Photo"
		ctrl.add_child(photo)
		ui["photo"] = photo
	row.add_child(UiKit.spacer())
	ui["back"] = back
	ui["views"] = views
	ui["spin"] = spin
	ui["day"] = day


## Saldo, Fama e Destaque: placas de madeira laqueada com o brasao e o numero de painel.
static func fill_chips(chips: HBoxContainer, gs: Node) -> void:
	for n in chips.get_children():
		chips.remove_child(n)
		n.queue_free()
	chips.add_child(GarageKitBars.plate("money", "coin", Tr.t("garage.money"), Tr.yen(gs.money()), KitPalette.GOLD))
	chips.add_child(GarageKitBars.plate("fame", "star", Tr.t("garage.fame"), str(gs.fame()), KitPalette.CHROME))
	chips.add_child(GarageKitBars.plate("destaque", "laurel", Tr.t("garage.destaque"), str(gs.destaque()), KitPalette.CHROME))
	for extra in [EcoUi.level_plate(gs), EcoUi.fuel_plate(gs)]:   # T-434: nivel e combustivel (so com os interruptores)
		if extra != null:
			chips.add_child(extra)


## T-500 (so com vagas_caminhao): placa no alto do centro dizendo qual caminhao a garagem esta editando ("EDITANDO ·
## VAGA 2", ambar) ou "EDITANDO · VAGA 1 · PRINCIPAL" (cromo). Fora da barra de cima: ela ja esta cheia em 960x540.
static func fill_fleet_tag(ui: Dictionary, gs: Node) -> void:
	var ed: Label = ui.get("fleet_tag") as Label
	if ed == null:
		return
	ed.visible = TruckFleet.on() and TruckFleet.exists(gs.profile)
	if not ed.visible:
		return
	var es: int = TruckFleet.edit_slot(gs.profile)
	var main: bool = es == TruckFleet.main_slot(gs.profile)
	ed.text = "%s · %s" % [Tr.t("fleet.chip.editing"), Tr.t("fleet.chip.main" if main else "fleet.chip.slot", [es + 1])]
	ed.add_theme_color_override("font_color", KitPalette.CHROME if main else KitPalette.LED_AMBER)


## Liga os botoes da barra de baixo a tela `scr` (garage_screen.gd): VOLTAR, vistas, rodas e dia/noite.
static func wire_bottom(scr: Node) -> void:
	var ui: Dictionary = scr._ui
	var stage: GarageStage = scr.stage
	(ui["back"] as Button).pressed.connect(func() -> void:
		scr.preview.clear()                    # a previa nunca entrou no perfil: sair nao leva nada junto
		SceneFader.go(scr.get_tree(), "res://scenes/menu/main_menu.tscn"))
	for v in ui["views"]:
		var id: String = String(v)
		(ui["views"][v] as Button).pressed.connect(func() -> void: stage.focus_view(id))
	(ui["spin"] as Button).pressed.connect(func() -> void: stage.toggle_wheel_spin())
	if ui.has("photo"):                              # T-496
		(ui["photo"] as Button).pressed.connect(func() -> void: PhotoMode.open_from_garage(scr))
	(ui["day"] as Button).toggled.connect(func(on: bool) -> void:
		if on == stage.day:                    # interruptor ligado = NOITE
			AudioBus.play_ui("ui_select")
			stage.set_daytime(not on)
			scr._refresh())
	update_controls(ui, stage)


## Centro livre entre os paineis: o caminhao fica centrado nele e cabe na largura dele.
static func frame_truck(ui: Dictionary, stage: GarageStage) -> void:
	var c: Control = ui.get("center")
	if c == null or not c.is_inside_tree():
		return
	var vw: float = c.get_viewport_rect().size.x
	var r: Rect2 = c.get_global_rect()
	if vw <= 1.0 or r.size.x <= 1.0:
		return
	stage.frame_area((r.get_center().x - vw * 0.5) / (vw * 0.5), r.size.x / vw)


## Botoes da barra de baixo: vista atual com a lampada acesa, rodas girando, interruptor da noite.
static func update_controls(ui: Dictionary, stage: GarageStage) -> void:
	if ui.is_empty():
		return
	for v in ui["views"]:
		var b: Button = ui["views"][v] as Button
		if bool(b.get_meta("kit_on", false)) != (String(v) == stage.view):
			GarageKeys.style(b, String(v) == stage.view)
	var spin: Button = ui["spin"]
	spin.text = Tr.t("garage.spin_stop") if stage.wheel_spin else Tr.t("garage.spin_start")
	spin.icon = UiKit.icon("pause" if stage.wheel_spin else "circle-play")
	GarageKeys.style(spin, stage.wheel_spin)
	var day: MetalSwitch = ui["day"] as MetalSwitch
	if day.button_pressed == stage.day:          # ligado = noite
		day.set_pressed_no_signal(not stage.day)
		day.set_process(true)                    # a alavanca anda ate a posicao nova
