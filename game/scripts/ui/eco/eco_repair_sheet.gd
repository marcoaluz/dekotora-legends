class_name EcoRepairSheet
extends RefCounted
## T-434: the REPARO sheet of the garage with the `reparo_tempo` switch on (docs/ECONOMIA.md 4.4): every damaged part can
## go to the FREE shop (waits; one job at a time, a queue) or be PAID now (price x damage x 0,3). The queue shows a
## countdown per part; Oyassan comments. Ad / gems "finish now" are hooks shown as "coming soon" (switches).
## `scr` = the garage screen (gs, flash, mechanic_say). With the switch off GarageSheetMore keeps the old sheet.


## No item chosen: the shop queue (timers), REPAIR ALL FREE, PAY ALL NOW and how it works.
static func summary(box: VBoxContainer, scr: Node) -> void:
	var gs: Node = scr.gs
	box.add_child(GarageKit.engraved(Tr.t("garage.repair"), "wrench", 13))
	var w: VBoxContainer = GarageKit.well_box(box)
	var jobs: Array = EcoGame.shop_jobs(gs)
	w.add_child(KitPalette.label(Tr.t("eco.shop_queue", [jobs.size()]) if not jobs.is_empty() else Tr.t("eco.shop_empty"),
		KitPalette.mono(), 14, KitPalette.LED_AMBER if not jobs.is_empty() else GarageStyle.DIM))
	for j in jobs:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		var nm: Label = KitPalette.label(Tr.t("part." + String(j["id"])), KitPalette.text(), 12, KitPalette.TEXT)
		nm.clip_text = true
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nm.custom_minimum_size = Vector2(40, 0)
		row.add_child(nm)
		var bt: String = VipRepairUi.bay_tag(j)            # T-496: peca com o 2o mecanico (VIP)
		if bt != "":
			row.add_child(KitPalette.label(bt, KitPalette.mono(), 10, KitPalette.GOLD))
		var cd: EcoCountdown = EcoCountdown.make(gs, int(j["ready_at"]), "eco.ready_in", 12, KitPalette.LED_AMBER)
		cd.done.connect(func() -> void: gs.profile_changed.emit())   # the part is back on the truck
		row.add_child(cd)
		w.add_child(row)
	VipRepairUi.add(box, scr, jobs)                      # T-496: vale diario e 2o mecanico (so com o interruptor vip)
	var damaged: Array[String] = EcoGame.damaged_parts(gs)
	var free_btn: Button = GarageSheet.primary(box, Tr.t("eco.repair_all_free", [damaged.size()]), "wrench")
	free_btn.name = "RepairAllFree"
	free_btn.disabled = damaged.is_empty()
	free_btn.pressed.connect(func() -> void:
		var n: int = gs.repair_all_free()
		AudioBus.play_ui("ui_repair" if n > 0 else "ui_error")
		if n > 0:
			scr.mechanic_say("shop_many" if n >= 3 else "shop_queue", true))
	var total: int = gs.total_repair_cost()
	var pay_btn: Button = GarageSheet.secondary(box, Tr.t("eco.repair_all_pay", [Tr.yen(total)]), "coins")
	pay_btn.name = "RepairAllPay"
	pay_btn.disabled = total <= 0 or gs.money() < 1
	pay_btn.pressed.connect(func() -> void:
		var spent: int = gs.repair_all()
		AudioBus.play_ui("ui_repair" if spent > 0 else "ui_error")
		scr.flash(Tr.t("garage.repairs_paid", [Tr.yen(spent)]))
		if spent > 0:
			scr.mechanic_say("shop_paid", true))
	if not jobs.is_empty():
		for src in ["ad", "gems"]:
			var b: Button = EcoUi.soon_button(src, "eco.rush_" + src)
			if b != null:
				box.add_child(b)
	box.add_child(GarageStyle.text(Tr.t("eco.repair_formula"), 11, GarageStyle.DIM))


## A damaged item: state, free time, pay-now cost and the two buttons (systems: pay only; road repair is free to 60%).
static func item(box: VBoxContainer, scr: Node, kind: String, id: String) -> void:
	var gs: Node = scr.gs
	var dt: Array = GarageLists.damage_text(gs, kind, id)
	if kind == "system":
		GarageSheet.header(box, "mech", "", "engine_sys" if id == "engine" else "steering", Tr.t("repair." + id), Tr.t("garage.repair"))
		var c2: int = gs.system_repair_cost(id)
		GarageSheet.stat(box, "shield", Tr.t("garage.state_label"), String(dt[0]), dt[1])
		GarageSheet.stat(box, "coins", Tr.t("eco.pay_now"), Tr.yen(c2), GarageStyle.GOLD)
		var sb: Button = GarageSheet.primary(GarageSheet.actions(box), Tr.t("eco.repair_pay", [Tr.yen(c2)]), "wrench")
		sb.disabled = gs.money() < c2
		sb.pressed.connect(func() -> void:
			if gs.repair_system(id):
				AudioBus.play_ui("ui_repair"))
		box.add_child(GarageStyle.text(Tr.t("eco.road_repair", [roundi(EcoGame.params().road_repair_free_to)]), 11, GarageStyle.DIM))
		return
	var d: PartDef = gs.part(id)
	GarageSheet.header(box, "parts", id, GarageCategories.sub_of_slot(String(d.slot)), Tr.t("part." + id), Tr.t("slot." + String(d.slot)), String(d.rarity))
	var cost: int = gs.part_repair_cost(id)
	var mins: float = EcoGame.repair_minutes(gs, id)
	GarageSheet.stat(box, "shield", Tr.t("garage.state_label"), String(dt[0]), dt[1])
	GarageSheet.stat(box, "clock", Tr.t("eco.free_wait"), EcoGame.wait_text(roundi(mins * 60.0)), KitPalette.CYAN)
	GarageSheet.stat(box, "coins", Tr.t("eco.pay_now"), Tr.yen(cost), GarageStyle.GOLD)
	var ab: VBoxContainer = GarageSheet.actions(box)   # T-592: barra fixa embaixo da ficha
	var fb: Button = GarageSheet.primary(ab, Tr.t("eco.repair_free", [EcoGame.wait_text(roundi(mins * 60.0))]), "wrench")
	fb.name = "RepairFree"
	fb.pressed.connect(func() -> void:
		if gs.repair_part_free(id):
			AudioBus.play_ui("ui_repair")
			scr.mechanic_say("shop_queue", true))
	var pb: Button = GarageSheet.secondary(ab, Tr.t("eco.repair_pay", [Tr.yen(cost)]), "coins")
	pb.name = "RepairPay"
	pb.disabled = gs.money() < cost or cost <= 0
	pb.pressed.connect(func() -> void:
		if gs.repair_part(id):
			AudioBus.play_ui("ui_repair")
			scr.mechanic_say("shop_paid", true))
	if bool(gs.profile["owned"][id]["broken"]):
		var price: int = EcoGame.part_price(d)
		var nb: Button = GarageSheet.secondary(ab, "%s  %s" % [Tr.t("garage.buy_new"), Tr.yen(price)], "package")
		nb.disabled = gs.money() < price
		nb.pressed.connect(func() -> void: gs.buy_new_replacement(id))
	box.add_child(GarageStyle.text(Tr.t("eco.repair_formula"), 11, GarageStyle.DIM))
