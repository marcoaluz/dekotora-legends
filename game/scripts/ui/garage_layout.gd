class_name GarageLayout
extends RefCounted
## Esqueleto da tela da garagem (T-271), so containers (nada de posicao fixa): barra de cima (titulo + Saldo, Fama,
## Destaque), meio em 3 areas e barra de baixo agrupada.
##   ESQUERDA ~27%: abas, subcategorias (fixas) e a lista com rolagem (cartoes em 2 colunas).
##   CENTRO   ~49%: livre para o caminhao 3D (o arraste/toque passa para o palco); etiqueta PREVIA e avisos.
##   DIREITA  ~24%: ficha unica do item escolhido, com rolagem.
##   EMBAIXO: VOLTAR | CAMERA (Frente, Lado, Traseira, Teto, Rodas) | CONTROLE (Girar, Ver em movimento, Dia/Noite).
## Base 960x540 com "canvas_items/expand": 1920x1080, 1600x900 e 1366x768 tem o mesmo layout (so a escala muda);
## no celular 20:9 a tela fica mais larga e as 3 areas crescem na mesma proporcao.

const LEFT_RATIO: float = 27.0
const CENTER_RATIO: float = 49.0
const RIGHT_RATIO: float = 24.0
const CAM_VIEWS: Array = [["front", "view.front"], ["side", "view.side"], ["rear", "view.rear"], ["roof", "view.roof"], ["wheel", "view.wheel"]]


## Monta tudo dentro de `layer` e devolve as referencias (Dictionary).
static func build(layer: CanvasLayer) -> Dictionary:
	var ui: Dictionary = {}
	var root := Control.new()
	root.name = "GarageUi"
	root.theme = UiTheme.make()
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
	top.add_child(_title())
	top.add_child(UiKit.spacer())
	var chips := HBoxContainer.new()
	chips.name = "Chips"
	chips.add_theme_constant_override("separation", 6)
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
	return ui


static func _title() -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(UiKit._icon_rect("house", 20, GarageStyle.PINK))
	var l: Label = UiKit.heading(Tr.t("garage.title"), 22, GarageStyle.TEXT)
	l.add_theme_color_override("font_outline_color", Color(GarageStyle.BG, 0.9))
	l.add_theme_constant_override("outline_size", 5)
	h.add_child(l)
	return h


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
	var p: PanelContainer = GarageStyle.panel()
	p.name = "LeftPanel"
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.size_flags_stretch_ratio = LEFT_RATIO
	mid.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)
	var tabs := HBoxContainer.new()
	tabs.name = "Tabs"
	tabs.add_theme_constant_override("separation", 4)
	v.add_child(tabs)
	var subs := GridContainer.new()
	subs.name = "Subs"
	subs.add_theme_constant_override("h_separation", 4)
	subs.add_theme_constant_override("v_separation", 4)
	v.add_child(subs)
	v.add_child(UiKit.divider())
	var fixed := VBoxContainer.new()            # seletor do encaixe (DECORACAO): fixo, nao rola junto com os cartoes
	fixed.name = "LeftFixed"
	fixed.add_theme_constant_override("separation", 4)
	v.add_child(fixed)
	var s: Array = _scroll("LeftScroll")
	v.add_child(s[0])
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
	var tag: Label = UiKit.heading("", 14, GaragePreviewUi.PREVIEW_COLOR)   # "◉ PREVIA · peca" no alto, sem cobrir o caminhao
	tag.name = "PreviewTagTop"
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	tag.add_theme_stylebox_override("normal", GarageStyle.box(Color(GarageStyle.BG, 0.8), GaragePreviewUi.PREVIEW_COLOR, 1, 12, 10))
	tag.visible = false
	center.add_child(tag)
	center.add_child(UiKit.spacer(true))
	var msg: Label = UiKit.heading("", 15, GarageStyle.CYAN, false)
	msg.name = "Flash"
	msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	msg.custom_minimum_size = Vector2(300, 0)          # T-272 e3: aviso longo (reembolso) virava uma coluna estreita
	msg.add_theme_stylebox_override("normal", GarageStyle.box(Color(GarageStyle.BG, 0.85), Color(GarageStyle.CYAN, 0.6), 1, 12, 12))
	msg.visible = false
	center.add_child(msg)
	ui["center"] = center
	ui["tag"] = tag
	ui["msg"] = msg


static func _right(mid: HBoxContainer, ui: Dictionary) -> void:
	var p: PanelContainer = GarageStyle.panel()
	p.name = "RightPanel"
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.size_flags_stretch_ratio = RIGHT_RATIO
	mid.add_child(p)
	var s: Array = _scroll("RightScroll")
	p.add_child(s[0])
	ui["right_panel"] = p
	ui["right"] = s[1]


static func _bottom(vb: VBoxContainer, ui: Dictionary) -> void:
	var row := HBoxContainer.new()
	row.name = "Bottom"
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 8)
	vb.add_child(row)
	var back: Button = UiKit.back_button(Vector2(104, 36))
	back.add_theme_font_size_override("font_size", 16)
	back.add_theme_stylebox_override("normal", GarageStyle.box(Color(GarageStyle.PANEL, 0.9), GarageStyle.EDGE, 1, 8, 10))
	row.add_child(back)
	row.add_child(UiKit.spacer())
	var views: Dictionary = {}
	var cam: HBoxContainer = _group(row, "garage.group_camera", "camera")
	for vw in CAM_VIEWS:
		var b: Button = GarageStyle.chip_button(Tr.t(String(vw[1])), "", false, 28)
		b.name = "View_" + String(vw[0])
		b.clip_text = false
		cam.add_child(b)
		views[String(vw[0])] = b
	var ctrl: HBoxContainer = _group(row, "garage.group_control", "gamepad-2")
	var rot: Button = GarageStyle.chip_button(Tr.t("view.rotate"), "rotate-3d", false, 28)
	rot.name = "View_default"
	rot.clip_text = false
	ctrl.add_child(rot)
	views["default"] = rot
	var spin: Button = GarageStyle.chip_button("", "circle-play", false, 28)
	spin.name = "Spin"
	spin.clip_text = false
	ctrl.add_child(spin)
	var day: Button = GarageStyle.chip_button("", "moon", false, 28)
	day.name = "DayNight"
	day.clip_text = false
	ctrl.add_child(day)
	row.add_child(UiKit.spacer())
	ui["back"] = back
	ui["views"] = views
	ui["spin"] = spin
	ui["day"] = day


## Grupo da barra de baixo: painel com rotulo pequeno a esquerda e os botoes lado a lado (com espaco entre eles).
static func _group(row: HBoxContainer, key: String, icon_name: String) -> HBoxContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", GarageStyle.box(Color(GarageStyle.PANEL, 0.9), GarageStyle.EDGE, 1, 10, 6))
	row.add_child(p)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	p.add_child(h)
	var ic: TextureRect = UiKit._icon_rect(icon_name, 14, GarageStyle.DIM)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(ic)
	var cap: Label = GarageStyle.caption(Tr.t(key), GarageStyle.DIM, 10)
	cap.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(cap)
	return h


## Saldo, Fama e Destaque: icone na cor do valor, rotulo pequeno e numero (mesma altura, espaco igual).
static func fill_chips(chips: HBoxContainer, gs: Node) -> void:
	for n in chips.get_children():
		chips.remove_child(n)
		n.queue_free()
	var items: Array = [["coins", "garage.money", Tr.yen(gs.money()), GarageStyle.GOLD],
		["star", "garage.fame", str(gs.fame()), GarageStyle.CYAN], ["trophy", "garage.destaque", str(gs.destaque()), GarageStyle.PINK]]
	for it in items:
		var p := PanelContainer.new()
		p.name = "Chip_" + String(it[1]).get_slice(".", 1)
		p.add_theme_stylebox_override("panel", GarageStyle.box(Color(GarageStyle.PANEL, 0.88), GarageStyle.EDGE, 1, 14, 10))
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 6)
		p.add_child(h)
		var ic: TextureRect = UiKit._icon_rect(String(it[0]), 15, it[3])
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(ic)
		var cap: Label = GarageStyle.caption(Tr.t(String(it[1])), GarageStyle.DIM, 10)
		cap.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		h.add_child(cap)
		var val: Label = UiKit.heading(String(it[2]), 16, GarageStyle.TEXT, false)
		val.name = "Value"
		h.add_child(val)
		chips.add_child(p)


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
	(ui["day"] as Button).pressed.connect(func() -> void:
		stage.set_daytime(not stage.day)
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


## Botoes da barra de baixo: vista atual destacada, rodas girando, dia/noite.
static func update_controls(ui: Dictionary, stage: GarageStage) -> void:
	if ui.is_empty():
		return
	for v in ui["views"]:
		GarageStyle.style_chip(ui["views"][v] as Button, String(v) == stage.view)
	var spin: Button = ui["spin"]
	spin.text = Tr.t("garage.spin_stop") if stage.wheel_spin else Tr.t("garage.spin_start")
	spin.icon = UiKit.icon("pause" if stage.wheel_spin else "circle-play")
	GarageStyle.style_chip(spin, stage.wheel_spin)
	var day: Button = ui["day"]
	day.text = Tr.t("garage.btn_day") if stage.day else Tr.t("garage.btn_night")
	day.icon = UiKit.icon("sun" if stage.day else "moon")
	day.tooltip_text = Tr.t("garage.daynight_tip")
	GarageStyle.style_chip(day, true)
