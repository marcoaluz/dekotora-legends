class_name GarageFleetPick
extends RefCounted
## T-493 + T-500: choosing the BOX of the truck for a FREE slot (MODELO > VAGAS > CHOOSE TRUCK). Left: the boxes as cards
## (free box = always goes in; paid box with a spare unit = goes in for free; paid box whose units are all on other
## trucks = buy one more, "EM USO NA VAGA N"; new = yen price and Fame, same rules as the model list). Right: the box with
## PUT ON THE SLOT / BUY AND PUT ON THE SLOT. Centre: the box at factory on the platform, with the cab it would get. The
## truck does NOT become the principal nor the one in editing (that is EDIT / SET AS MAIN, on its slot).


static func sel_body(id: String) -> String:
	return "body:" + id


static func body_of(sel: String) -> String:
	return sel.substr(5) if sel.begins_with("body:") else ""


## Card state of a box for a NEW truck: {state, status}.
static func box_state(gs: Node, id: String) -> Dictionary:
	var bd: BodyDef = BodyDef.find(id)
	var free_units: int = FleetOps.spare(gs, TruckUnits.BODY, id, -1)
	if free_units > 0:
		var paid: bool = free_units < TruckUnits.UNLIMITED
		return {"state": GarageCards.State.OWNED, "status": Tr.t("fleet.units_spare", [free_units]) if paid else Tr.t("garage.free")}
	var st: int = GarageCards.State.BUY
	if bd != null and gs.fame() < bd.fame_required:
		st = GarageCards.State.LOCKED
	elif gs.money() < TruckUnits.price(TruckUnits.BODY, id):
		st = GarageCards.State.NO_MONEY
	var who: String = FleetOps.users_text(gs, TruckUnits.BODY, id, true)
	return {"state": st, "status": Tr.t("fleet.used_in", [who]) if who != "" else ""}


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
		var bs: Dictionary = box_state(gs, id)
		var info: Dictionary = {"id": sel_body(id), "thumb": id, "name": Tr.t("body." + id), "kind": "bodies", "fallback": "bodies",
			"state": int(bs["state"]), "price": TruckUnits.price(TruckUnits.BODY, id), "fame": TruckUnits.fame_needed(TruckUnits.BODY, id),
			"selected": sel_body(id) == sel}
		if String(bs["status"]) != "":
			info["status"] = String(bs["status"])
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
	var p: Dictionary = gs.profile
	var cab: String = TruckUnits.pick_cab(p, id, TruckFleet.cab_for(id, CabCatalog.normalize(p.get("cab", ""))))
	var fac: Dictionary = TruckSwap.factory_cab_build(id)
	scr.stage.set_fleet_view({"body": id, "cab": cab, "installed": {}, "paint": fac["paint"], "cab_paint": fac["paint"], "decals": []})
	var have: bool = FleetOps.spare(gs, TruckUnits.BODY, id, -1) > 0
	var bs: Dictionary = box_state(gs, id)
	GarageSheet.header(box, "bodies", id, "bodies", Tr.t("body." + id), Tr.t("fleet.slot_n", [slot + 1]), null,
			int(bs["state"]) == GarageCards.State.LOCKED)
	box.add_child(GarageStyle.text(Tr.t("body.desc." + id), 12, GarageStyle.DIM))
	GarageSheet.section(box, "garage.sheet_data")
	GarageSheet.stat(box, "package", Tr.t("garage.capacity"), "%d t" % roundi(Contracts.capacity_t(id)))
	GarageSheet.stat(box, "truck", Tr.t("garage.carries"), Tr.t("garage.carries." + String(Contracts.body_kind(id))))
	GarageSheet.stat(box, "car_front", Tr.t("fleet.sheet.cab"), Tr.t("cab." + String(TruckNode.FIXED_CAB.get(id, cab))))
	var who: String = FleetOps.users_text(gs, TruckUnits.BODY, id, true)
	if who != "":
		GarageSheet.stat(box, "truck", Tr.t("fleet.other_trucks"), Tr.t("fleet.slots_list", [who]))
	if not have:
		GarageSheet.stat(box, "coins", Tr.t("garage.price"), Tr.yen(TruckUnits.price(TruckUnits.BODY, id)), GarageStyle.GOLD)
		GarageSheet.stat(box, "star", Tr.t("garage.fame_needed"), str(bd.fame_required),
				GarageStyle.BAD if gs.fame() < bd.fame_required else GarageStyle.TEXT)
	GarageSheet.section(box, "garage.sheet_actions")
	var b: Button = GarageSheet.primary(box, Tr.t("fleet.pick.put" if have else "fleet.pick.buy_put"), "check" if have else "coins")
	b.name = "Primary"
	var why: String = FleetOps.reason(gs, "fleet_add", "%d:%s" % [slot, id])
	b.disabled = why != ""
	GarageSheet.reason(box, why)
	if have and why == "":
		GarageSheet.note(box, Tr.t("fleet.pick.owned"), KitPalette.LED_GREEN)
	elif who != "" and gs.body_owned(id):
		GarageSheet.note(box, Tr.t("fleet.need_unit_body"), KitPalette.LED_AMBER)
	b.pressed.connect(func() -> void:
		var res: String = gs.fleet_do("fleet_add", "%d:%s" % [slot, id])
		if res == "":
			GarageFleet.picking = -1
			scr._sel = GarageFleet.sel_slot(slot)
			if not have:
				AudioBus.play_ui("ui_buy")
		GarageFleet._done(scr, res, Tr.t("fleet.added", [Tr.t("body." + id), slot + 1])))
