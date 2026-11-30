class_name ShopScreen
extends CanvasLayer
## T-494: the screen INSIDE the shop building of the menu yard (docs/LOJA_PROPOSTA.md 7.0). Opens over the menu through
## ShopEntry.open("loja"|"gemas"|"kits"|"passe", pai) when a shop switch is on; all off (beta) = the "Em breve" door as
## before. Tabs, one per switch: GEMAS (loja_gemas), VIP (vip), KITS DOS CHEFES (loja_kits_chefes), PASSE (passe) and
## EXTRAS (always: truck slots, gem-only items, the American cab, purchase history). Yen parts stay in the garage
## (VER PEÇAS NA GARAGEM). Kit of UI (docs/DIRECAO_UI.md): riveted steel plate, gold title, lacquered plates with the
## money and the gems on top, tabs as panel keys, papers / glass inside, one neon (the tab's main action), VOLTAR on a key
## (Esc / Android Back). Real money is LOCKED: ShopTestStore (fake store in debug builds, "desligado" in release).

signal closed

const LAYER: int = 65                     # over the menu UI, under the VIP screen (70) and the dialogs (80)
const TABS: Array = [["gems", "shop.screen.tab_gems", "star", ["loja_gemas"]],
	["vip", "shop.screen.tab_vip", "star", ["vip"]],
	["kits", "shop.screen.tab_kits", "trophy", ["loja_kits_chefes"]],
	["pass", "shop.screen.tab_pass", "flag", ["passe"]],
	["extras", "shop.screen.tab_extras", "list", []]]
const JUMP_META := "garage_jump"          # GameState meta read by the garage: open MODELO > VAGAS

var gs: Node
var tab: String = ""
var ui: Dictionary = {}                   # tests / prints: plate, tabs {id: Button}, body, back, main, msg, gems, money
var _body: VBoxContainer
var _tabs_row: HBoxContainer


## Tabs the switches allow, in order.
static func tabs_on() -> Array[String]:
	var out: Array[String] = []
	for t in TABS:
		var sw: Array = t[3]
		var on: bool = sw.is_empty()
		for f in sw:
			on = on or ShopFlags.is_on(String(f))
		if on:
			out.append(String(t[0]))
	return out


## Opens over `pai` (default: the current scene) on `want` (a tab id; "" or a tab that is off = the first one).
static func open(pai: Node = null, want: String = "") -> ShopScreen:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var s := ShopScreen.new()
	s.gs = tree.root.get_node_or_null("GameState")
	var on: Array[String] = tabs_on()
	s.tab = want if want in on else (on[0] if not on.is_empty() else "extras")
	var parent: Node = pai if pai != null else tree.current_scene
	if parent == null:
		parent = tree.root
	parent.add_child(s)
	return s


## The garage reads (and clears) where the shop asked it to open: {"tab": "model", "cat": "slots"} or {}.
static func take_garage_jump(g: Node) -> Dictionary:
	if g == null or not g.has_meta(JUMP_META):
		return {}
	var d: Dictionary = g.get_meta(JUMP_META) as Dictionary
	g.remove_meta(JUMP_META)
	return d


## Prints (debug build, demo profile only): `--t494-buy=gems_1100,pass_s1_premium` buys in the fake store first.
static func apply_debug_args(g: Node) -> void:
	if not OS.is_debug_build() or String(g.get("save_path")) == GameState.SAVE_PATH:
		return
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--t494-buy="):
			for pid in a.substr(11).split(",", false):
				ShopTestStore.buy(g, String(pid))


func _ready() -> void:
	layer = LAYER
	name = "ShopScreen"
	if gs == null:
		gs = get_node("/root/GameState")
	_build()
	if gs.has_signal("profile_changed"):
		gs.profile_changed.connect(_refresh)


func _exit_tree() -> void:
	if gs != null and gs.has_signal("profile_changed") and gs.profile_changed.is_connected(_refresh):
		gs.profile_changed.disconnect(_refresh)


func close() -> void:
	closed.emit()
	queue_free()


func _build() -> void:
	var shade := ColorRect.new()
	shade.name = "Shade"
	shade.color = Color(0, 0, 0, 0.6)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin := MarginContainer.new()
	margin.theme = GarageKit.theme()
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var ins: Rect2 = SafeArea.insets(get_viewport().get_visible_rect().size)
	margin.add_theme_constant_override("margin_left", int(maxf(22.0, ins.position.x + 14.0)))
	margin.add_theme_constant_override("margin_right", int(maxf(22.0, ins.size.x + 14.0)))
	margin.add_theme_constant_override("margin_top", int(maxf(12.0, ins.position.y + 8.0)))
	margin.add_theme_constant_override("margin_bottom", int(maxf(12.0, ins.size.y + 8.0)))
	var plate: PanelContainer = GarageKit.plate(8)
	plate.name = "ShopPlate"
	margin.add_child(plate)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	plate.add_child(col)
	var head := HBoxContainer.new()
	head.name = "Head"
	head.add_theme_constant_override("separation", 6)
	head.add_child(GarageKitBars.title(Tr.t("shop.screen.title"), "coin"))
	head.add_child(UiKit.spacer())
	col.add_child(head)
	ui["head"] = head
	_tabs_row = HBoxContainer.new()
	_tabs_row.name = "Tabs"
	_tabs_row.add_theme_constant_override("separation", 5)
	col.add_child(_tabs_row)
	col.add_child(GarageKit.groove())
	var scroll := TouchScroll.new()
	scroll.name = "Scroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	var pad := MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_right", 10)
	scroll.add_child(pad)
	_body = VBoxContainer.new()
	_body.name = "Body"
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 6)
	pad.add_child(_body)
	var foot := HBoxContainer.new()
	foot.name = "Foot"
	foot.add_theme_constant_override("separation", 8)
	col.add_child(foot)
	var back: Button = GarageKeys.key(Tr.t("menu.back"), "chevron-left", false, 40.0, 15, false)
	back.name = "Back"
	back.custom_minimum_size.x = 120
	back.add_to_group(BackNav.GROUP)
	back.pressed.connect(close)
	foot.add_child(back)
	var parts: Button = GarageKeys.key(Tr.t("shop.screen.see_parts"), "wrench", false, 40.0, 13, false)
	parts.name = "SeeParts"
	parts.pressed.connect(func() -> void: go_garage({}))
	foot.add_child(parts)
	var msg: Label = KitPalette.label("", KitPalette.text(), 12, KitPalette.LED_AMBER)
	msg.name = "Message"
	msg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg.custom_minimum_size = Vector2(60, 0)
	msg.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	foot.add_child(msg)
	var neon: NeonButton = NeonButton.make("", Vector2(250, 44))
	neon.name = "Main"
	neon.pressed.connect(func() -> void: ShopTabs.main_action(self))
	foot.add_child(neon)
	ui.merge({"plate": plate, "body": _body, "back": back, "parts": parts, "msg": msg, "main": neon}, true)
	_refresh()
	if is_inside_tree():
		_focus_back.call_deferred()


func _focus_back() -> void:
	var b: Button = ui.get("back") as Button
	if b != null and is_instance_valid(b) and b.is_inside_tree():
		b.grab_focus()


## Shows another tab (keeps the message line clean).
func show_tab(id: String) -> void:
	if not id in tabs_on():
		return
	tab = id
	say("")
	_refresh()


## Rebuilds the plates, the tab keys and the body of the open tab from the profile.
func _refresh() -> void:
	if _body == null or not is_instance_valid(_body):
		return
	_plates()
	for c in _tabs_row.get_children():
		_tabs_row.remove_child(c)
		c.queue_free()
	var keys: Dictionary = {}
	for t in TABS:
		var id: String = String(t[0])
		if not id in tabs_on():
			continue
		var k: Button = GarageKeys.key(Tr.t(String(t[1])), String(t[2]), id == tab, 36.0, 14)
		k.name = "Tab_" + id
		k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		k.pressed.connect(show_tab.bind(id))
		_tabs_row.add_child(k)
		keys[id] = k
	ui["tabs"] = keys
	for c in _body.get_children():
		_body.remove_child(c)
		c.queue_free()
	ShopTabs.fill(self, _body)


## Money (yen) and gems (the server's copy) on lacquered plates at the top right.
func _plates() -> void:
	var head: HBoxContainer = ui["head"]
	for k in ["money", "gems"]:
		var old: Node = ui.get(k) as Node
		if old != null and is_instance_valid(old):
			head.remove_child(old)
			old.queue_free()
	var p: Dictionary = gs.profile
	var money: PanelContainer = GarageKitBars.plate("money", "coin", Tr.t("garage.money"), Tr.yen(int(gs.money())), KitPalette.GOLD)
	head.add_child(money)
	var gems: PanelContainer = GarageKitBars.plate("gems", "star", Tr.t("shop.screen.gems"), str(Wallet.gems(p)), KitPalette.CYAN)
	head.add_child(gems)
	ui["money"] = money
	ui["gems"] = gems


func say(txt: String) -> void:
	var m: Label = ui.get("msg") as Label
	if m != null and is_instance_valid(m):
		m.text = txt


## The neon of the tab ("" = no main action: the neon hides).
func set_main(txt: String, action: String) -> void:
	var neon: NeonButton = ui.get("main") as NeonButton
	if neon == null:
		return
	neon.text = txt
	neon.visible = txt != ""
	neon.set_meta("action", action)


## Goes to the garage (yen parts; `jump` = {"tab", "cat"} to open, e.g. MODELO > VAGAS).
func go_garage(jump: Dictionary) -> void:
	if not jump.is_empty():
		gs.set_meta(JUMP_META, jump)
	SceneFader.go(get_tree(), "res://scenes/garage/garage.tscn")


## Real-money item: the confirmation (price, fixed content, focus on CANCELAR), then the test store / "desligado".
func ask_real(product_id: String, title: String, contents: Array, price_text: String) -> DialogoDekotora:
	var cat: ShopCatalog = ShopCatalog.main()                  # T-541: the age rules first (the shop says why)
	var why: String = LegalGate.real_money_refusal(LegalGate.price_cents(cat, product_id), cat.pack_by_product(product_id), gs.profile)
	if why != "":
		say(Tr.t("legal.shop." + why, [ShopTabs.brl(LegalGate.limit_cents())] if why == "monthly_limit" else []))
		if why in ["age", "needs_guardian"]:
			LegalFlow.open_over(self, "guardian" if why == "needs_guardian" else "", why == "needs_guardian")
		return null
	var dlg: DialogoDekotora = ShopConfirm.ask({"title": title, "contents": contents, "gems": 0, "price_text": price_text}, self)
	dlg.answered.connect(func(id: String) -> void:
		if id == "comprar":
			say(ShopTestStore.result_text(ShopTestStore.buy(gs, product_id), title)))
	return dlg


## Gem item (kit): the confirmation, then the server request (offline = "precisa estar conectado").
func ask_gems(offer: String, title: String, contents: Array, gems: int) -> DialogoDekotora:
	var dlg: DialogoDekotora = ShopConfirm.ask({"title": title, "contents": contents, "gems": gems,
		"balance": Wallet.gems(gs.profile)}, self)
	dlg.answered.connect(func(id: String) -> void:
		if id == "comprar":
			var r: Dictionary = ShopClient.request_buy(gs, offer, "gem")
			say(Tr.t("shop.screen.sent") if bool(r["ok"]) else Tr.t("shop.reason." + String(r["reason"]))))
	return dlg
