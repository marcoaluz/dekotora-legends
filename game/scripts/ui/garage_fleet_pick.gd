class_name GarageFleetPick
extends RefCounted
## T-493: choosing the truck for a FREE slot (MODELO > VAGAS > CHOOSE TRUCK). Left: the models as cards (owned = goes in
## for free; new = yen price and Fame, same rules as the model list; already on a slot = shows which). Right: the model
## with PUT ON THE SLOT / BUY AND PUT ON THE SLOT. Centre: the model at factory on the platform. The truck does NOT
## become the principal (that is SET AS MAIN, on its slot).


static func sel_body(id: String) -> String:
	return "body:" + id


static func body_of(sel: String) -> String:
	return sel.substr(5) if sel.begins_with("body:") else ""


static func build(fixed: VBoxContainer, box: VBoxContainer, scr: Node, sel: String, out: Dictionary) -> void:
	var gs: Node = scr.gs
	var slot: int = GarageFleet.picking
	fixed.add_child(GarageKit.engraved(Tr.t("fleet.pick.title", [slot + 1]), "cargo", 12))
	var back: Button = GarageKeys.key(Tr.t("fleet.pick.back"), "chevron-left", false, 30, 12, false)
	back.name = "FleetBack"
	back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	GarageKeys.fit(back, 12, 9)
	back.pressed.connect(func() -> void:
		AudioBus.play_ui("ui_select")
		GarageFleet.picking = -1
		scr._sel = GarageFleet.sel_slot(slot)
		scr._refresh())
	fixed.add_child(back)
	var g: GridContainer = GarageCards.grid()
	g.name = "FleetModels"
	box.add_child(g)
	for k in GarageLists.BODIES:
		var id: String = String(k)
		var bd: BodyDef = BodyDef.find(id)
		var in_slot: int = TruckFleet.slot_of_body(gs.profile, id)
		var st: int = GarageLists.body_state(gs, id)
		if st == GarageCards.State.INSTALLED:
			st = GarageCards.State.OWNED
		var info: Dictionary = {"id": sel_body(id), "thumb": id, "name": Tr.t("body." + id), "kind": "bodies", "fallback": "bodies",
			"state": GarageCards.State.UNFIT if in_slot >= 0 else st, "price": EcoGame.body_price(bd.price) if bd != null else 0,
			"fame": bd.fame_required if bd != null else 0, "selected": sel_body(id) == sel}
		if in_slot >= 0:
			info["status"] = Tr.t("fleet.pick.in_fleet", [in_slot + 1])
		elif gs.body_owned(id):
			info["status"] = Tr.t("garage.free")
		var c: PanelContainer = GarageCards.card(info, Callable(scr, "_select"), Callable(scr, "_focus_primary"))
		g.add_child(c)
		out[sel_body(id)] = c
	box.add_child(GarageStyle.text(Tr.t("fleet.pick.hint"), 11, GarageStyle.DIM))


static func sheet(box: VBoxContainer, scr: Node, sel: String) -> void:
	var gs: Node = scr.gs
	var slot: int = GarageFleet.picking
	var id: String = body_of(sel)
	var bd: BodyDef = BodyDef.find(id) if id != "" and id.is_valid_filename() else null
	if bd == null:
		scr.stage.set_fleet_view({})
		box.add_child(GarageKit.engraved(Tr.t("fleet.pick.title", [slot + 1]), "cargo", 12))
		box.add_child(GarageStyle.text(Tr.t("fleet.sheet.free"), 12, GarageStyle.DIM))
		box.add_child(GarageStyle.text(Tr.t("fleet.pick.hint"), 12, GarageStyle.DIM))
		return
	var cab: String = TruckFleet.cab_for(id, CabCatalog.normalize(gs.profile.get("cab", "")))
	var fac: Dictionary = TruckFleet.factory_cab_build(id)
	scr.stage.set_fleet_view({"body": id, "cab": cab, "installed": {}, "paint": fac["paint"], "cab_paint": fac["paint"], "decals": []})
	var owned: bool = gs.body_owned(id)
	var in_slot: int = TruckFleet.slot_of_body(gs.profile, id)
	GarageSheet.header(box, "bodies", id, "bodies", Tr.t("body." + id), Tr.t("fleet.slot_n", [slot + 1]), null,
			GarageLists.body_state(gs, id) == GarageCards.State.LOCKED)
	box.add_child(GarageStyle.text(Tr.t("body.desc." + id), 12, GarageStyle.DIM))
	GarageSheet.section(box, "garage.sheet_data")
	GarageSheet.stat(box, "package", Tr.t("garage.capacity"), "%d t" % roundi(Contracts.capacity_t(id)))
	GarageSheet.stat(box, "truck", Tr.t("garage.carries"), Tr.t("garage.carries." + String(Contracts.body_kind(id))))
	GarageSheet.stat(box, "car_front", Tr.t("fleet.sheet.cab"), Tr.t("cab." + cab))
	if not owned:
		GarageSheet.stat(box, "coins", Tr.t("garage.price"), Tr.yen(EcoGame.body_price(bd.price)), GarageStyle.GOLD)
		GarageSheet.stat(box, "star", Tr.t("garage.fame_needed"), str(bd.fame_required),
				GarageStyle.BAD if gs.fame() < bd.fame_required else GarageStyle.TEXT)
	GarageSheet.section(box, "garage.sheet_actions")
	var b: Button = GarageSheet.primary(box, Tr.t("fleet.pick.put" if owned else "fleet.pick.buy_put"), "check" if owned else "coins")
	b.name = "Primary"
	var why: String = Tr.t("fleet.pick.in_fleet", [in_slot + 1]) if in_slot >= 0 else (FleetOps.reason(gs, "fleet_add", "%d:%s" % [slot, id]))
	b.disabled = why != ""
	GarageSheet.reason(box, why)
	if owned and why == "":
		GarageSheet.note(box, Tr.t("fleet.pick.owned"), KitPalette.LED_GREEN)
	b.pressed.connect(func() -> void:
		var res: String = gs.fleet_do("fleet_add", "%d:%s" % [slot, id])
		if res == "":
			GarageFleet.picking = -1
			scr._sel = GarageFleet.sel_slot(slot)
			if not owned:
				AudioBus.play_ui("ui_buy")
		GarageFleet._done(scr, res, Tr.t("fleet.added", [Tr.t("body." + id), slot + 1])))
