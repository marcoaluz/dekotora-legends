class_name GarageFleet
extends RefCounted
## T-493 + T-500: MODELO > VAGAS da garagem (only with the `vagas_caminhao` switch). Left: every slot as a platform card
## (FleetPlatform: blocked with tarp/chains/padlock and the gem price or the VIP seal -> free, empty platform -> the
## truck). Right: the chosen slot (how to unlock it, CHOOSE TRUCK, or the truck with EDIT THIS TRUCK and SET AS MAIN).
## Centre: the truck of the chosen slot on the shed platform (GarageStage.fleet_view; the truck in editing = the profile).
## T-500: EDIT works on ANY truck without making it the principal; SET AS MAIN only picks the race truck.
## Buying the SPACE (gems, server: shop_buy "slot:truck") and getting the TRUCK (a model owned, or bought with yen and
## Fame) are separate steps. Everything goes through GameState.fleet_do (saves, tells the network, redraws).

const PLATFORM_H: float = 64.0
## Slot whose truck is being chosen (-1 = the slot overview). Kept between redraws; reset when the sub changes.
static var picking: int = -1


static func sel_slot(i: int) -> String:
	return "slot:%d" % i


static func slot_of_sel(sel: String) -> int:
	return int(sel.substr(5)) if sel.begins_with("slot:") and sel.substr(5).is_valid_int() else -1


static func default_sel(scr: Node) -> String:
	return "" if picking >= 0 else sel_slot(TruckFleet.edit_slot(scr.gs.profile))


static func truck_name(t: Dictionary) -> String:
	return Tr.t("body." + String(t.get("body", "base")))


## Slots shown: the VIP slot only with the VIP switch on (or with a truck there); courtesy ones always.
static func shown_slots(gs: Node) -> Array[int]:
	var c: ShopCatalog = FleetOps.cat()
	var out: Array[int] = []
	for i in TruckFleet.slot_count(gs.profile, c):
		var st: Dictionary = TruckFleet.state(gs.profile, i, c, FleetOps.vip(gs))
		if String(st["kind"]) == TruckFleet.KIND_VIP and not ShopFlags.is_on("vip") and String(st["state"]) == TruckFleet.BLOCKED:
			continue
		out.append(i)
	return out


static func build(fixed: VBoxContainer, box: VBoxContainer, scr: Node, sel: String, out: Dictionary) -> void:
	out.clear()
	var gs: Node = scr.gs
	gs.fleet_refresh()                              # VIP that ended / refunded slot: the trucks follow (and are saved)
	var c: ShopCatalog = FleetOps.cat()
	if picking >= 0 and String(TruckFleet.state(gs.profile, picking, c, FleetOps.vip(gs))["state"]) != TruckFleet.FREE:
		picking = -1
	if picking >= 0:
		GarageFleetPick.build(fixed, box, scr, sel, out)
		return
	var used: int = TruckFleet.trucks(gs.profile).size() - TruckFleet.locked(gs.profile).size()
	fixed.add_child(GarageKit.engraved(Tr.t("fleet.title"), "cargo", 12))
	var cnt: Label = GarageStyle.text(Tr.t("fleet.count", [used, TruckFleet.cap(gs.profile, c, FleetOps.vip(gs))]), 11, GarageStyle.DIM)
	cnt.name = "FleetCount"
	fixed.add_child(cnt)
	var g: GridContainer = GarageCards.grid()
	g.name = "FleetSlots"
	box.add_child(g)
	for i in shown_slots(gs):
		var cd: PanelContainer = card(gs, TruckFleet.state(gs.profile, i, c, FleetOps.vip(gs)), sel_slot(i) == sel,
				Callable(scr, "_select"), Callable(scr, "_focus_primary"))
		g.add_child(cd)
		out[sel_slot(i)] = cd
	box.add_child(GarageStyle.text(Tr.t("fleet.hint"), 11, GarageStyle.DIM))
	if bool(TruckFleet.data(gs.profile).get("pending", false)) and not scr.has_meta("fleet_asked"):
		scr.set_meta("fleet_asked", true)           # after the VIP ended: ask once per visit which truck stays locked
		ask_lock(scr)


## One slot as a card: platform drawing, "VAGA N" + what is on it, and the state line (never by colour alone).
static func card(gs: Node, st: Dictionary, selected: bool, on_tap: Callable, on_accept: Callable) -> PanelContainer:
	var i: int = int(st["slot"])
	var t: Dictionary = st["truck"]
	var s: String = String(st["state"])
	var tex: Texture2D = PartThumbs.texture("bodies", String(t.get("body", ""))) if not t.is_empty() else null
	var title: String = truck_name(t) if not t.is_empty() else (Tr.t("fleet.card.free") if s == TruckFleet.FREE
			else Tr.t("fleet.card.vip" if String(st["kind"]) == TruckFleet.KIND_VIP else "fleet.card.blocked"))
	var cs: int = GarageCards.State.OWNED
	var txt: String = Tr.t("fleet.state.parked")
	var col: Color = Color(0, 0, 0, 0)
	match s:
		TruckFleet.OCCUPIED:
			if bool(st["main"]):
				cs = GarageCards.State.INSTALLED
				txt = Tr.t("fleet.state.main")
			elif bool(st["edit"]):                         # T-500: em edicao sem ser o principal
				txt = Tr.t("fleet.state.editing")
				col = KitPalette.LED_AMBER
		TruckFleet.LOCKED_TRUCK:
			cs = GarageCards.State.LOCKED
			txt = Tr.t("fleet.state.locked_truck")
			col = KitPalette.LED_RED
		TruckFleet.FREE:
			cs = GarageCards.State.BUY
			txt = Tr.t("fleet.card.free_cta")
			col = KitPalette.LED_AMBER
		_:
			cs = GarageCards.State.LOCKED
			if String(st["kind"]) == TruckFleet.KIND_VIP:
				txt = Tr.t("fleet.state.vip")
				col = KitPalette.GOLD
			else:
				txt = Tr.t("fleet.state.gems", [Tr.num(int(st["gems"]))])
				col = KitPalette.CYAN if bool(st["next"]) else KitPalette.TEXT_DIM
	var c := PanelContainer.new()
	c.name = "Slot_%d" % i
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.set_meta("item_id", sel_slot(i))
	c.set_meta("state", cs)
	c.set_meta("fleet_state", s)
	c.set_meta("fleet_edit", bool(st["edit"]))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(v)
	v.add_child(FleetPlatform.make(s, String(st["kind"]), tex, PLATFORM_H))
	var nm: Label = GarageStyle.text("%s\n%s" % [Tr.t("fleet.slot_n", [i + 1]), title], 12, GarageStyle.TEXT)
	nm.name = "Name"
	nm.max_lines_visible = 2
	nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	nm.add_theme_constant_override("line_spacing", -3)
	nm.custom_minimum_size = Vector2(40, 28)
	v.add_child(nm)
	var line: HBoxContainer = GarageCards.status_line(cs, 0, 0, txt, col)
	v.add_child(line)
	GarageCards.apply_style(c, selected)
	GaragePreviewUi.make_tappable(c, func() -> void: on_tap.call(sel_slot(i)), on_accept)
	return c


## Right panel for the chosen slot. Also puts that slot's truck on the shed platform.
static func sheet(box: VBoxContainer, scr: Node, sel: String) -> void:
	var gs: Node = scr.gs
	if picking >= 0:
		GarageFleetPick.sheet(box, scr, sel)
		return
	var i: int = slot_of_sel(sel)
	if i < 0:
		i = TruckFleet.main_slot(gs.profile)
	var c: ShopCatalog = FleetOps.cat()
	var st: Dictionary = TruckFleet.state(gs.profile, i, c, FleetOps.vip(gs))
	var t: Dictionary = st["truck"]
	scr.stage.set_fleet_view(FleetOps.view(gs, i))
	var s: String = String(st["state"])
	if t.is_empty():
		GarageSheet.header(box, "bodies", "", "bodies", Tr.t("fleet.slot_n", [i + 1]),
				Tr.t("fleet.state.free") if s == TruckFleet.FREE else Tr.t("fleet.card.blocked"), null, s != TruckFleet.FREE)
	else:
		GarageSheet.header(box, "bodies", String(t["body"]), "bodies", truck_name(t), Tr.t("fleet.slot_n", [i + 1]), null,
				s == TruckFleet.LOCKED_TRUCK)
	match s:
		TruckFleet.BLOCKED:
			_blocked(box, scr, st)
		TruckFleet.FREE:
			box.add_child(GarageStyle.text(Tr.t("fleet.sheet.free"), 12, GarageStyle.DIM))
			GarageSheet.section(box, "garage.sheet_actions")
			var pb: Button = GarageSheet.primary(box, Tr.t("fleet.sheet.pick"), "truck")
			pb.name = "Primary"
			pb.pressed.connect(func() -> void:
				AudioBus.play_ui("ui_select")
				picking = i
				scr._sel = ""
				scr._refresh())
		_:
			_truck(box, scr, st)


static func _blocked(box: VBoxContainer, scr: Node, st: Dictionary) -> void:
	var gs: Node = scr.gs
	GarageSheet.section(box, "garage.sheet_actions")
	if String(st["kind"]) == TruckFleet.KIND_VIP:
		box.add_child(GarageStyle.text(Tr.t("fleet.sheet.blocked_vip"), 12, GarageStyle.DIM))
		var vb: Button = GarageSheet.primary(box, Tr.t("fleet.sheet.see_vip"), "star")
		vb.name = "Primary"
		vb.pressed.connect(func() -> void: ShopEntry.open("vip", scr))
		return
	var gems: int = int(st["gems"])
	box.add_child(GarageStyle.text(Tr.t("fleet.sheet.blocked_gem", [Tr.num(gems)]), 12, GarageStyle.DIM))
	GarageSheet.stat(box, "star", Tr.t("fleet.sheet.balance"), str(Wallet.gems(gs.profile)))
	var ub: Button = GarageSheet.primary(box, Tr.t("fleet.sheet.unlock"), "lock")
	ub.name = "Primary"
	var why: String = ""
	if not bool(st["next"]):
		why = Tr.t("fleet.sheet.blocked_order", [int(st["slot"])])
	elif Wallet.gems(gs.profile) < gems:
		why = Tr.t("shop.reason.no_gems")
	ub.disabled = why != ""
	GarageSheet.reason(box, why)
	ub.pressed.connect(func() -> void:
		var d: DialogoDekotora = ShopConfirm.ask({"title": Tr.t("fleet.buy.title", [int(st["slot"]) + 1]),
			"contents": [Tr.t("fleet.buy.content")], "gems": gems, "balance": Wallet.gems(gs.profile)}, scr)
		d.answered.connect(func(id: String) -> void:
			if id != "comprar" or not is_instance_valid(scr):
				return
			var r: Dictionary = ShopClient.request_buy(gs, TruckFleet.OFFER, "gem")
			var rs: String = String(r.get("reason", ""))
			scr.flash(Tr.t("fleet.buy.sent") if rs == "sent" else (Tr.t("fleet.buy.offline") if rs == "offline" else Tr.t("shop.reason.soon")))))


static func _truck(box: VBoxContainer, scr: Node, st: Dictionary) -> void:
	var gs: Node = scr.gs
	var i: int = int(st["slot"])
	var t: Dictionary = st["truck"]
	var body: String = String(t["body"])
	_truck_actions(box, scr, st)                    # T-500: as acoes primeiro (EDITAR fica a vista em 960x540)
	GarageSheet.section(box, "garage.sheet_data")
	GarageSheet.stat(box, "truck", Tr.t("fleet.sheet.box"), truck_name(t))
	GarageSheet.stat(box, "car_front", Tr.t("fleet.sheet.cab"), Tr.t("cab." + String(TruckNode.FIXED_CAB.get(body, t.get("cab", "")))))
	GarageSheet.stat(box, "gauge", Tr.t("fleet.sheet.engine"), GarageLists.mech_name("engine", String(FleetOps.mech_of(gs, i).get("engine", ""))))
	GarageSheet.stat(box, "wrench", Tr.t("fleet.sheet.parts"), str(FleetOps.parts_count(gs, i)))
	GarageSheet.stat(box, "package", Tr.t("garage.capacity"), "%d t" % roundi(Contracts.capacity_t(body)))
	if i < TruckFleet.courtesy(gs.profile) and TruckFleet.slot_kind(i, FleetOps.cat()) != TruckFleet.KIND_FREE:
		GarageSheet.note(box, Tr.t("fleet.sheet.courtesy"), KitPalette.GOLD)


static func _truck_actions(box: VBoxContainer, scr: Node, st: Dictionary) -> void:
	var gs: Node = scr.gs
	var i: int = int(st["slot"])
	var t: Dictionary = st["truck"]
	GarageSheet.section(box, "garage.sheet_actions")
	if String(st["state"]) == TruckFleet.LOCKED_TRUCK:
		box.add_child(GarageStyle.text(Tr.t("fleet.sheet.locked"), 12, GarageStyle.DIM))
		var lb: Button = GarageSheet.primary(box, Tr.t("fleet.sheet.lock_other"), "lock")
		lb.name = "Primary"
		lb.pressed.connect(func() -> void: ask_lock(scr))
		return
	var main: bool = bool(st["main"])
	var edit: bool = bool(st["edit"])
	var say: String = Tr.t("fleet.sheet.main")
	if edit and not main:
		say = Tr.t("fleet.sheet.editing", [TruckFleet.main_slot(gs.profile) + 1])
	elif not main:
		say = Tr.t("fleet.sheet.parked")
	box.add_child(GarageStyle.text(say, 12, GarageStyle.DIM))
	var eb: Button = GarageSheet.primary(box, Tr.t("fleet.sheet.edit"), "paintbrush")
	eb.name = "Primary"
	eb.pressed.connect(func() -> void:          # T-500: editar qualquer caminhao, sem trocar o principal
		if not edit:
			var why: String = gs.fleet_do("fleet_edit", str(i))
			if why != "":
				_done(scr, why, "")
				return
			AudioBus.play_ui("ui_select")
			scr.flash(Tr.t("fleet.edit_done", [i + 1, truck_name(t)]))
		scr.set_tab("parts"))
	if main:
		return
	var mb: Button = GarageSheet.secondary(box, Tr.t("fleet.sheet.set_main"), "check")
	mb.name = "SetMain"
	mb.pressed.connect(func() -> void:
		var why: String = gs.fleet_do("fleet_main", str(i))
		_done(scr, why, Tr.t("fleet.main_done", [truck_name(t)])))
	GarageSheet.note(box, Tr.t("fleet.sheet.main_hint"), KitPalette.TEXT_DIM)
	var rb: Button = GarageSheet.secondary(box, Tr.t("fleet.sheet.remove"), "trash")
	rb.name = "RemoveTruck"
	rb.pressed.connect(func() -> void:
		Dialogos.confirmar(Tr.t("fleet.remove_q"), Tr.t("fleet.remove_text", [truck_name(t), i + 1]), Tr.t("fleet.sheet.remove"),
				Tr.t("menu.cancel"), true, {"nome": "FleetRemove", "icone": "trash", "pai": scr}).answered.connect(func(id: String) -> void:
			if id == "sim" and is_instance_valid(scr):
				_done(scr, gs.fleet_do("fleet_remove", str(i)), Tr.t("fleet.removed", [truck_name(t)]))))


static func _done(scr: Node, why: String, ok_text: String) -> void:
	if why != "":
		AudioBus.play_ui("ui_error")
		scr.flash(FleetOps.text(why))
		return
	AudioBus.play_ui("ui_buy")
	scr.flash(ok_text)
	scr._refresh()


## After the VIP ended: which truck stays locked (the default, the one used longest ago, is already locked).
static func ask_lock(scr: Node) -> DialogoDekotora:
	var gs: Node = scr.gs
	var p: Dictionary = gs.profile
	var locked: Array = TruckFleet.locked(p)
	if locked.is_empty():
		return null
	var btns: Array = []
	for t in TruckFleet.trucks(p):
		var s: int = int(t["slot"])
		if s != TruckFleet.main_slot(p) and not locked.has(s):
			btns.append({"id": str(s), "texto": slot_truck(t), "estilo": "secundario", "nome": "Lock_%d" % s})
	btns.append({"id": "keep", "texto": Tr.t("fleet.choose.keep"), "estilo": "primario", "nome": "Keep"})
	var names: PackedStringArray = []
	for s2 in locked:
		names.append(slot_truck(TruckFleet.truck_at(p, int(s2))))
	var c: ShopCatalog = FleetOps.cat()
	var d: DialogoDekotora = Dialogos.mostrar({"nome": "FleetLockChoice", "titulo": Tr.t("fleet.choose.title"), "icone": "lock",
		"texto": Tr.t("fleet.choose.text", [TruckFleet.trucks(p).size(), TruckFleet.cap(p, c, FleetOps.vip(gs)), ", ".join(names)]),
		"botoes": btns, "cancelar": "keep", "foco": "keep", "pai": scr})
	d.answered.connect(func(id: String) -> void:
		if not is_instance_valid(scr):
			return
		var who: int = int(locked[0]) if id == "keep" else int(id)
		var nm: String = slot_truck(TruckFleet.truck_at(gs.profile, who))
		_done(scr, gs.fleet_do("fleet_lock", str(who)), Tr.t("fleet.locked_done", [nm])))
	return d


## "VAGA 2 · Baú de alumínio" (the dialog buttons: two trucks may have the same box).
static func slot_truck(t: Dictionary) -> String:
	return "%s · %s" % [Tr.t("fleet.slot_n", [int(t.get("slot", 0)) + 1]), truck_name(t)]
