class_name ProfileScreen
extends Control
## T-485: tela PERFIL (menu principal > foto do jogador no canto). Kit de UI (docs/DIRECAO_UI.md): marca CD + faixa
## PERFIL em ouro (sem kanji: regra T-309); à esquerda uma placa de aço com a foto grande (AvatarBadge), o nome em
## ouro (GoldText), o código e as abas em teclas FOTO / NOME / VOZ / CARREIRA; à direita a placa de aço com o nome da
## aba gravado e o conteúdo rolável por toque (ProfilePages / ProfileCareer). VOLTAR em tecla no rodapé. Um neon só
## (TROCAR NOME, na aba Nome). Margens respeitam a área segura do celular (entalhe) e a borda de 14 px.
## Depuração/capturas: --screen=profile --profile-tab=photo|name|voice|career [--profile-demo] [--lang=en].

signal back_pressed

const TABS: Array = [["photo", "profile.tab.photo", "camera"], ["name", "profile.tab.name", "user"],
		["voice", "profile.tab.voice", "volume-2"], ["career", "profile.tab.career", "trophy"]]
const RAIL_W: float = 232.0
const TAB_H: float = 46.0
const BADGE_PX: float = 104.0

var gs: Node
var settings: Node
var account: Node
var current: String = ""
## Pieces (tests, entrance): root, left_panel, right_panel, chips, back, scroll, content, tab_tag, badge, name, code.
var ui: Dictionary = {}
var _tabs: Dictionary = {}
var _content: VBoxContainer
var _margin: MarginContainer
var _tree_ready: bool = false


## `gs_`/`settings_`/`account_` = the autoloads (tests pass fakes). Builds at once (no _ready needed).
func setup(gs_: Node, settings_: Node = null, account_: Node = null) -> void:
	gs = gs_
	settings = settings_
	account = account_
	name = "ProfileScreen"
	theme = GarageKit.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_margin = MarginContainer.new()
	_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_margin)
	_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fit_margins()
	var root := VBoxContainer.new()
	root.name = "Column"
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_theme_constant_override("separation", 8)
	_margin.add_child(root)
	ui = {"root": self}
	var head := HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var title: HBoxContainer = GarageKitBars.title(Tr.t("profile.title"), "star")
	head.add_child(title)
	head.add_child(UiKit.spacer())
	head.add_child(_chips())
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
	var first: String = "photo"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--profile-tab=") and _tabs.has(a.substr(14)):
			first = a.substr(14)
	show_tab(first)
	if is_inside_tree():
		_ready_tree()


func _ready() -> void:
	if gs == null:                                   # opened straight from a scene: the real autoloads
		setup(get_node("/root/GameState"), get_node_or_null("/root/Settings"), get_node_or_null("/root/Account"))
	_ready_tree()


func _ready_tree() -> void:
	if _tree_ready:
		return
	_tree_ready = true
	get_viewport().size_changed.connect(_fit_margins)
	if gs.has_signal("profile_changed") and not gs.profile_changed.is_connected(refresh_identity):
		gs.profile_changed.connect(refresh_identity)   # T-496: nome aceito pelo servidor, selo VIP ligado/desligado
	(_tabs[current] as Button).grab_focus.call_deferred()
	GarageKitBars.intro.call_deferred(ui)
	if "--profile-scroll=end" in OS.get_cmdline_user_args():   # capturas: o fim da aba
		get_tree().create_timer(0.8).timeout.connect(func() -> void: (ui["scroll"] as ScrollContainer).scroll_vertical = 100000)


func _exit_tree() -> void:
	if gs != null and gs.has_signal("profile_changed") and gs.profile_changed.is_connected(refresh_identity):
		gs.profile_changed.disconnect(refresh_identity)


## 18 / 12 units + the phone's safe area (notch, rounded corners), never less than the kit's 14 px border.
func _fit_margins() -> void:
	if _margin == null:
		return
	var vp: Vector2 = get_viewport_rect().size if is_inside_tree() else Vector2(960, 540)
	var ins: Rect2 = SafeArea.insets(vp)
	_margin.add_theme_constant_override("margin_left", int(maxf(18.0, ins.position.x + 14.0)))
	_margin.add_theme_constant_override("margin_right", int(maxf(18.0, ins.size.x + 14.0)))
	_margin.add_theme_constant_override("margin_top", int(maxf(12.0, ins.position.y + 8.0)))
	_margin.add_theme_constant_override("margin_bottom", int(maxf(12.0, ins.size.y + 8.0)))


func _chips() -> HBoxContainer:
	var chips := HBoxContainer.new()
	chips.name = "Chips"
	chips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chips.add_theme_constant_override("separation", 6)
	chips.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	chips.add_child(GarageKitBars.plate("wins", "laurel", Tr.t("profile.career.wins"), str(CareerStats.get_int(gs.profile, "wins")), KitPalette.GOLD))
	chips.add_child(GarageKitBars.plate("fame", "star", Tr.t("garage.fame"), str(int(gs.fame())), KitPalette.CHROME))
	ui["chips"] = chips
	return chips


## Left steel plate: the big photo, the name in gold, the player code and one key per tab.
func _rail() -> PanelContainer:
	var rail: PanelContainer = GarageKit.plate(4)
	rail.name = "TabRail"
	rail.custom_minimum_size.x = RAIL_W
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	rail.add_child(v)
	var badge: AvatarBadge = AvatarBadge.make(AvatarDraw.local(gs), BADGE_PX)
	badge.name = "Badge"
	badge.chosen = true
	badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(badge)
	var nm: GoldText = GoldText.make(_player_name(), 22, GoldText.Metal.GOLD)
	nm.name = "PlayerName"
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.clip_text = true
	v.add_child(nm)
	var code: Label = KitPalette.label(Tr.t("profile.code", [String(gs.profile.get("player_code", ""))]), KitPalette.mono(), 12, KitPalette.TEXT_DIM)
	code.name = "Code"
	code.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(code)
	var vipbox := CenterContainer.new()                # T-496: selo VIP (so com o interruptor, VIP ativo e nao escondido)
	vipbox.name = "VipBadgeBox"
	v.add_child(vipbox)
	ui["vip_box"] = vipbox
	_fill_vip_badge()
	v.add_child(GarageKit.groove())
	for t in TABS:
		var id: String = String(t[0])
		var b: Button = GarageKeys.key(Tr.t(String(t[1])).to_upper(), String(t[2]), false, TAB_H, 17, true)
		b.name = "Tab_" + id
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_constant_override("icon_max_width", 18)
		b.add_theme_constant_override("h_separation", 8)
		GarageKeys.fit(b, 17, 11)
		b.pressed.connect(show_tab.bind(id))
		b.add_to_group("profile_tab")
		v.add_child(b)
		_tabs[id] = b
	if VipState.on():                                  # T-496: a tela do VIP (beneficios, preco, selo)
		var vk: Button = GarageKeys.key(Tr.t("vip.title"), "star", false, TAB_H, 17, false)
		vk.name = "VipKey"
		vk.alignment = HORIZONTAL_ALIGNMENT_LEFT
		vk.add_theme_constant_override("icon_max_width", 18)
		vk.pressed.connect(func() -> void: ShopEntry.open("vip", self, "badge"))
		v.add_child(vk)
		ui["vip_key"] = vk
	ui.merge({"left_panel": rail, "badge": badge, "name": nm, "code": code})
	return rail


func _fill_vip_badge() -> void:
	var box: Control = ui.get("vip_box") as Control
	if box == null:
		return
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()
	var b: Control = VipUi.badge(gs.profile)
	box.visible = b != null
	if b != null:
		box.add_child(b)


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
	var scroll := TouchScroll.new()
	scroll.name = "Scroll"
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	var pad := MarginContainer.new()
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
	back.add_to_group(BackNav.GROUP)                  # Esc / Voltar do Android = este botao
	foot.add_child(back)
	ui["back"] = back
	return foot


## Show tab `id`: its key stays pressed (gold, lamp lit), the content is built again from the top.
func show_tab(id: String) -> void:
	current = id
	for c in _content.get_children():
		_content.remove_child(c)
		c.queue_free()
	for k in _tabs:
		GarageKeys.style(_tabs[k] as Button, k == id)
	for t in TABS:
		if String(t[0]) == id:
			(ui["tab_tag"] as EngravedTag).set_text(Tr.t(String(t[1])))
	match id:
		"photo":
			ProfilePages.photo(self, _content)
		"name":
			ProfilePages.name_page(self, _content)
		"voice":
			ProfilePages.voice(self, _content)
		"career":
			ProfileCareer.build(self, _content)
	(ui["scroll"] as ScrollContainer).scroll_vertical = 0


## The photo / name changed: the left plate follows.
func refresh_identity() -> void:
	(ui["badge"] as AvatarBadge).set_avatar(AvatarDraw.local(gs))
	(ui["name"] as GoldText).text = _player_name()
	_fill_vip_badge()


func _player_name() -> String:
	var n: String = String(settings.get("player_name")).strip_edges() if settings != null else ""
	return n if n != "" else Tr.t("lobby.default_name")
