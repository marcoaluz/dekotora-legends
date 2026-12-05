class_name OptionsPanel
extends Control
## Tela de OPÇÕES (botão CONFIGURAÇÕES do menu e da pausa da corrida). T-336 (kit de UI da T-328, docs/DIRECAO_UI.md):
## o painel elétrico da cabine. Marca CD + faixa OPÇÕES em ouro com o brasão da engrenagem; à esquerda uma placa de aço
## com as abas em teclas (a escolhida afundada, dourada, lâmpada acesa); à direita a placa de aço com o nome da aba
## gravado e o conteúdo rolável por toque (TouchScroll) em grupos de vidro (OptionsPages + OptionsKit: interruptores de
## metal, barras de LED, blocos de nível, teclas); VOLTAR em tecla no rodapé, sempre visível. Sem neon: nenhuma ação
## aqui é "a" ação da tela. As opções, os valores padrão, as chaves do Settings e o que cada uma faz não mudaram.
## Na pausa (árvore pausada) a corrida fica escurecida atrás das placas. Textos via Tr.t (game/data/i18n/).
## Depuração/capturas: --options-tab=controls|graphics|audio|account|advanced, --options-scroll=end|comfort (comfort = grupo Conforto, T-610).

signal back_pressed
signal profile_changed
signal menu_bg_changed
signal language_changed          # T-309: the menu rebuilds itself in the new language

const CATEGORIES: Array = [["controls", "options.cat_controls", "gamepad-2"], ["graphics", "options.cat_graphics", "monitor"],
		["audio", "options.cat_audio", "volume-2"], ["account", "options.cat_account", "circle-user"],
		["advanced", "options.cat_advanced", "wrench"]]
const RAIL_W: float = 186.0
const TAB_H: float = 46.0

var _s: Node
var _gs: Node
var _content: VBoxContainer
var _tabs: Dictionary = {}
## Pieces of the screen (tests, entrance): root, left_panel (tabs), right_panel (content), chips (title), back,
## scroll, content, tab_tag.
var ui: Dictionary = {}
var current: String = ""


func _ready() -> void:
	_s = get_node("/root/Settings")
	_gs = get_node("/root/GameState")
	theme = GarageKit.theme()                       # fontes do kit (sem reserva japonesa, T-309), vidro, barras finas
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if get_tree().paused:                            # pausa da corrida: escurece a pista atras das placas
		var dim := ColorRect.new()
		dim.name = "Dim"
		dim.color = Color(KitPalette.NIGHT, 0.72)
		dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(dim)
		dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in [["margin_left", 18], ["margin_right", 18], ["margin_top", 12], ["margin_bottom", 12]]:
		margin.add_theme_constant_override(String(side[0]), int(side[1]))
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var root := VBoxContainer.new()
	root.name = "Column"
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)
	ui = {"root": self}
	var head := HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var title: HBoxContainer = GarageKitBars.title(Tr.t("options.title"), "gear")
	head.add_child(title)
	root.add_child(head)
	var body := HBoxContainer.new()
	body.name = "Body"
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 10)
	root.add_child(body)
	body.add_child(_rail())
	body.add_child(_content_plate())
	root.add_child(_footer())
	ui["chips"] = title
	var first: String = "controls"
	for a in OS.get_cmdline_user_args():             # depuracao/capturas: --options-tab=graphics|audio|account|advanced
		if a.begins_with("--options-tab=") and _tabs.has(a.substr(14)):
			first = a.substr(14)
	_show(first)
	(_tabs[first] as Button).grab_focus.call_deferred()
	if "--options-scroll=end" in OS.get_cmdline_user_args():   # T-314 capturas: o fim da aba (Modo Criador)
		get_tree().create_timer(0.5).timeout.connect(func() -> void: (ui["scroll"] as ScrollContainer).scroll_vertical = 100000)
	if "--options-scroll=comfort" in OS.get_cmdline_user_args():   # T-610 capturas: rola ate o grupo Conforto (Reduzir efeitos)
		get_tree().create_timer(0.5).timeout.connect(_scroll_to_comfort)
	GarageKitBars.intro.call_deferred(ui)


## T-610 (depuração/capturas): rola a aba até o grupo Conforto, com o título do grupo visível no topo.
func _scroll_to_comfort() -> void:
	var scroll: ScrollContainer = ui.get("scroll") as ScrollContainer
	var group: Node = find_child("ComfortGroup", true, false)
	if scroll == null or group == null or not (group.get_parent() is Control):
		return
	var panel: Control = group.get_parent() as Control     # o painel do grupo
	var head: Node = panel.get_parent().get_child(panel.get_index() - 1)   # o título gravado, logo acima
	var target: Control = head as Control if head is Control else panel
	var offset: float = target.get_global_rect().position.y - scroll.get_global_rect().position.y
	scroll.scroll_vertical = int(scroll.scroll_vertical + offset) - 4


## The steel plate on the left with one panel key per tab.
func _rail() -> PanelContainer:
	var rail: PanelContainer = GarageKit.plate(4)
	rail.name = "TabRail"
	rail.custom_minimum_size.x = RAIL_W
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 7)
	rail.add_child(v)
	for c in CATEGORIES:
		var id: String = String(c[0])
		if id == "advanced" and not DevAccess.allowed():     # T-555: only test tools in there; players get no tab
			continue
		var b: Button = GarageKeys.key(Tr.t(String(c[1])).to_upper(), String(c[2]), false, TAB_H, 17, true)
		b.name = "Tab_" + id
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_constant_override("icon_max_width", 18)
		b.add_theme_constant_override("h_separation", 8)
		GarageKeys.fit(b, 17, 11)
		b.pressed.connect(func() -> void: _show(id))
		v.add_child(b)
		_tabs[id] = b
	ui["left_panel"] = rail
	return rail


## The steel plate on the right: the name of the tab engraved, a groove and the content in a touch list.
func _content_plate() -> PanelContainer:
	var plate: PanelContainer = GarageKit.plate(8)
	plate.name = "ContentPlate"
	plate.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	plate.add_child(v)
	var top: HBoxContainer = GarageKit.engraved(" ", "", 13)
	top.name = "TabTitle"
	v.add_child(top)
	v.add_child(GarageKit.groove())
	var scroll := TouchScroll.new()                  # rola arrastando sobre as opcoes (T-165)
	scroll.name = "Scroll"
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	var pad := MarginContainer.new()                 # room for the scroll bar on the right
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_right", 10)
	scroll.add_child(pad)
	_content = VBoxContainer.new()
	_content.name = "Content"
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 6)
	pad.add_child(_content)
	ui.merge({"right_panel": plate, "scroll": scroll, "content": _content, "tab_tag": top.get_child(top.get_child_count() - 1)})
	return plate


func _footer() -> HBoxContainer:
	var foot := HBoxContainer.new()
	foot.name = "Footer"
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var back: Button = GarageKeys.key(Tr.t("menu.back"), "chevron-left", false, 46.0, 17, false)
	back.name = "Back"
	back.custom_minimum_size.x = 132
	back.pressed.connect(func() -> void: back_pressed.emit())
	back.add_to_group(BackNav.GROUP)                  # T-362: Esc / Voltar do Android = este botao
	foot.add_child(back)
	ui["back"] = back
	return foot


## Show tab `id`: the key of the tab stays pressed (gold, lamp lit), the content is built again from the top.
func _show(id: String) -> void:
	current = id
	for c in _content.get_children():
		_content.remove_child(c)
		c.queue_free()
	for k in _tabs:
		GarageKeys.style(_tabs[k] as Button, k == id)
	for c in CATEGORIES:
		if String(c[0]) == id:
			(ui["tab_tag"] as EngravedTag).set_text(Tr.t(String(c[1])))
	OptionsPages.fill(self, id, _content)
	(ui["scroll"] as ScrollContainer).scroll_vertical = 0
