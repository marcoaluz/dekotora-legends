class_name VipScreen
extends CanvasLayer
## T-496: the VIP screen (LOJA_PROPOSTA 6 / 7.1: "a receipt with the benefits and the price per month"). Opens OVER the
## current screen (garage, Profile, later the shop building of T-494) through ShopEntry.open("vip", pai) when the `vip`
## switch is on; off = the "Em breve" door as before. Kit of UI (docs/DIRECAO_UI.md): riveted steel plate, gold title,
## the benefits as lamp rows over glass (green = you have it now), the price on a paper slip, one neon (ASSINAR, or
## RECEBER VISUAL when subscribed), VOLTAR on a key (Esc / Android Back). Real money stays locked (`compra_real`):
## ASSINAR only explains that. Debug builds, offline: keys to start / end a TEST subscription through the fake store.

signal closed

const LAYER: int = 70                     # over the garage / Profile UI, under the dialogs (80)
const RIGHT_W: float = 300.0

var gs: Node
var focus_benefit: String = ""            # the benefit that brought the player here (row lit in cyan)
var ui: Dictionary = {}                   # tests / prints: plate, list, subscribe, monthly, badge, back, test_on, test_off
var _list: VBoxContainer
var _side: VBoxContainer


## Opens over `pai` (default: the current scene). `benefit` = the row to point at (e.g. "photo_mode").
static func open(pai: Node = null, benefit: String = "") -> VipScreen:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var s := VipScreen.new()
	s.gs = tree.root.get_node_or_null("GameState")
	s.focus_benefit = benefit
	var parent: Node = pai if pai != null else tree.current_scene
	if parent == null:
		parent = tree.root
	parent.add_child(s)
	return s


func _ready() -> void:
	layer = LAYER
	name = "VipScreen"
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
	shade.color = Color(0, 0, 0, 0.72)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin := MarginContainer.new()
	margin.theme = GarageKit.theme()
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var ins: Rect2 = SafeArea.insets(vp)
	margin.add_theme_constant_override("margin_left", int(maxf(24.0, ins.position.x + 14.0)))
	margin.add_theme_constant_override("margin_right", int(maxf(24.0, ins.size.x + 14.0)))
	margin.add_theme_constant_override("margin_top", int(maxf(14.0, ins.position.y + 8.0)))
	margin.add_theme_constant_override("margin_bottom", int(maxf(14.0, ins.size.y + 8.0)))
	var plate: PanelContainer = GarageKit.plate(8)
	plate.name = "VipPlate"
	margin.add_child(plate)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	plate.add_child(col)
	var head := HBoxContainer.new()
	head.add_child(GarageKitBars.title(Tr.t("vip.title"), "star"))
	head.add_child(UiKit.spacer())
	var st: PanelContainer = GarageKitBars.plate("vip_state", "star", Tr.t("vip.status.caption"), VipUi.status_text(gs.profile),
			VipUi.status_colour(gs.profile))
	st.name = "Chip_state"
	head.add_child(st)
	col.add_child(head)
	col.add_child(GarageKit.groove())
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 10)
	col.add_child(body)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(left)
	left.add_child(GarageKit.engraved(Tr.t("vip.benefits_title"), "star", 13))
	var scroll := TouchScroll.new()
	scroll.name = "Scroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(scroll)
	var pad := MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_right", 10)
	scroll.add_child(pad)
	_list = VBoxContainer.new()
	_list.name = "Benefits"
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 4)
	pad.add_child(_list)
	_side = VBoxContainer.new()
	_side.name = "Side"
	_side.custom_minimum_size.x = RIGHT_W
	_side.add_theme_constant_override("separation", 6)
	body.add_child(_side)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 8)
	col.add_child(foot)
	var back: Button = GarageKeys.key(Tr.t("menu.back"), "chevron-left", false, 40.0, 15, false)
	back.name = "Back"
	back.custom_minimum_size.x = 120
	back.add_to_group(BackNav.GROUP)
	back.pressed.connect(close)
	foot.add_child(back)
	foot.add_child(UiKit.spacer())
	var neon: NeonButton = NeonButton.make("", Vector2(260, 44))
	neon.name = "Main"
	neon.pressed.connect(_on_main)
	foot.add_child(neon)
	ui = {"plate": plate, "list": _list, "side": _side, "back": back, "main": neon, "state": st}
	_refresh()
	if is_inside_tree():
		_focus_back.call_deferred()


func _focus_back() -> void:
	var b: Button = ui.get("back") as Button
	if b != null and is_instance_valid(b) and b.is_inside_tree():
		b.grab_focus()


## Rebuilds the rows, the side and the neon from the profile (after a test subscription, a claim...).
func _refresh() -> void:
	if _list == null or not is_instance_valid(_list):
		return
	for c in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	for c in _side.get_children():
		_side.remove_child(c)
		c.queue_free()
	var p: Dictionary = gs.profile
	var have: bool = VipState.active(p)
	for b in VipState.def().benefits:
		_list.add_child(_row(String(b), have))
	_side_build(p, have)
	var neon: NeonButton = ui["main"]
	var can_claim: bool = have and VipActions.refusal(gs, "vip_monthly", "") == ""
	neon.text = Tr.t("vip.claim_monthly") if can_claim else (Tr.t("vip.manage") if have else Tr.t("vip.subscribe", [VipUi.price_text()]))
	neon.set_meta("action", "claim" if can_claim else ("manage" if have else "subscribe"))
	var chip: PanelContainer = ui.get("state") as PanelContainer
	if chip != null and is_instance_valid(chip):
		var head: Node = chip.get_parent()
		var idx: int = chip.get_index()
		chip.queue_free()
		var st: PanelContainer = GarageKitBars.plate("vip_state", "star", Tr.t("vip.status.caption"), VipUi.status_text(p),
				VipUi.status_colour(p))
		st.name = "Chip_state"
		head.add_child(st)
		head.move_child(st, idx)
		ui["state"] = st


func _row(b: String, have: bool) -> Control:
	var w: PanelContainer = GarageKit.well(KitPalette.NAVY)
	w.name = "Benefit_" + b
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	w.add_child(h)
	var lit: Color = KitPalette.CYAN if b == focus_benefit else (KitPalette.LED_GREEN if have else KitPalette.STEEL)
	if b in VipUi.PENDING and b != focus_benefit:
		lit = KitPalette.LED_AMBER                          # built in another task (T-465): coming
	var lamp: StatusLed = GarageKit.lamp(lit, 4.5)
	lamp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(lamp)
	var ic := TextureRect.new()
	ic.texture = UiKit.icon(String(VipUi.ICONS.get(b, "star")))
	ic.custom_minimum_size = Vector2(18, 18)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ic.modulate = KitPalette.GOLD if have else KitPalette.TEXT_DIM
	h.add_child(ic)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 0)
	h.add_child(v)
	var t: Label = KitPalette.label(VipUi.title(b).to_upper(), KitPalette.display(), 15,
			KitPalette.CYAN if b == focus_benefit else KitPalette.TEXT)
	t.name = "Title"
	v.add_child(t)
	var d: Label = KitPalette.label(VipUi.detail(b, gs.profile), KitPalette.text(), 12, KitPalette.TEXT_DIM)
	d.name = "Detail"
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.custom_minimum_size = Vector2(60, 0)
	v.add_child(d)
	return w


func _side_build(p: Dictionary, have: bool) -> void:
	var slip: PaperSlip = GarageKitBars.tag(Tr.t("vip.price_title"), Tr.t("vip.price_line", [VipUi.price_text()]))
	slip.name = "PriceSlip"
	slip.add_rule()
	for k in ["vip.price_renew", "vip.price_cancel", "vip.price_only_comfort"]:
		var l: Label = KitPalette.label(Tr.t(k), KitPalette.mono(), 11, GarageKitBars.TAG_INK_DIM)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(60, 0)
		slip.box.add_child(l)
	_side.add_child(slip)
	if have and VipState.def().benefits.has("badge"):
		var sw: MetalSwitch = OptionsKit.toggle(_side, Tr.t("vip.badge_show"), not VipState.badge_hidden(p),
			func(on: bool) -> void:
				VipState.set_badge_hidden(gs.profile, not on)
				gs.save_profile()
				gs.profile_changed.emit())
		sw.name = "BadgeSwitch"
		ui["badge"] = sw
	var msg: Label = KitPalette.label("", KitPalette.text(), 12, KitPalette.LED_AMBER)
	msg.name = "Message"
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg.custom_minimum_size = Vector2(60, 0)
	_side.add_child(msg)
	ui["msg"] = msg
	if VipUi.debug_keys_allowed():
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		_side.add_child(row)
		var on_k: Button = GarageKeys.key(Tr.t("vip.test_on"), "star", false, 34.0, 12, false)
		on_k.name = "TestOn"
		on_k.disabled = have
		on_k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		on_k.pressed.connect(func() -> void: VipUi.debug_subscribe(gs))
		row.add_child(on_k)
		var off_k: Button = GarageKeys.key(Tr.t("vip.test_off"), "", false, 34.0, 12, false)
		off_k.name = "TestOff"
		off_k.disabled = not have
		off_k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		off_k.pressed.connect(func() -> void: VipUi.debug_cancel(gs))
		row.add_child(off_k)
		var hint: Label = KitPalette.label(Tr.t("vip.test_hint"), KitPalette.text(), 11, KitPalette.TEXT_DIM)
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hint.custom_minimum_size = Vector2(60, 0)
		_side.add_child(hint)
		ui["test_on"] = on_k
		ui["test_off"] = off_k


func _say(txt: String) -> void:
	var m: Label = ui.get("msg") as Label
	if m != null and is_instance_valid(m):
		m.text = txt


## The neon: ASSINAR (real money locked: explains), GERENCIAR (how to cancel), RECEBER VISUAL (server action).
func _on_main() -> void:
	match String((ui["main"] as Node).get_meta("action", "subscribe")):
		"claim":
			var r: Dictionary = VipUi.ask(gs, "vip_monthly", "")
			_say(VipUi.request_text(String(r["reason"])))
		"manage":
			Dialogos.aviso(Tr.t("vip.manage_title"), Tr.t("vip.manage_text"), "", {"pai": self, "icone": "star", "nome": "VipManage"})
		_:
			var cat: ShopCatalog = ShopCatalog.main()            # T-541: the age rules come first
			var why: String = LegalGate.real_money_refusal(LegalGate.price_cents(cat, cat.vip.product_id if cat.vip != null else ""), null, gs.profile)
			var txt: String = Tr.t("vip.subscribe_soon") if why == "" else Tr.t("legal.shop." + why,
					[ShopTabs.brl(LegalGate.limit_cents())] if why == "monthly_limit" else [])
			Dialogos.aviso(Tr.t("vip.title"), txt, "", {"pai": self, "icone": "star", "nome": "VipSubscribe"})
