class_name VipRepairUi
extends RefCounted
## T-496: the VIP part of the REPARO sheet of the garage (only with the `vip` switch and the free shop `reparo_tempo`):
##  - VIP: the daily voucher key "VALE VIP · TERMINAR AGORA" on the best job it can take (common / uncommon, the one with
##    the longest wait), the line "vale de hoje / atalhos de hoje" and the 2nd mechanic tag on the rows;
##  - no VIP: one key that opens the VIP screen on the voucher benefit.
## The voucher is a SERVER action (VipActions "vip_voucher"); offline in a debug build it runs locally (VipUi.ask).


## Tag of a job row: "MEC. 2" for the 2nd mechanic ("" = 1st mechanic / single queue).
static func bay_tag(job: Dictionary) -> String:
	return Tr.t("vip.mechanic_n", [2]) if int(job.get("bay", 0)) == 1 else ""


## The job the voucher would finish: eligible rarity, longest wait ("" = none).
static func voucher_target(gs: Node, jobs: Array) -> String:
	var best: String = ""
	var best_left: int = -1
	for j in jobs:
		var id: String = String(j["id"])
		if VipState.voucher_part_ok(gs.part(id)) and int(j["left_s"]) > best_left:
			best = id
			best_left = int(j["left_s"])
	return best


## Adds the VIP lines/keys to the sheet (nothing with the switch off).
static func add(box: VBoxContainer, scr: Node, jobs: Array) -> void:
	if not VipState.on():
		return
	var gs: Node = scr.gs
	var p: Dictionary = gs.profile
	if not VipState.active(p):
		var k: Button = GarageKeys.key(Tr.t("vip.repair_offer"), "star", false, 36.0, 13, false)
		k.name = "VipOffer"
		k.pressed.connect(func() -> void: ShopEntry.open("vip", scr, "daily_repair_voucher"))
		box.add_child(k)
		return
	var t: int = TimeProvider.now()
	var left: int = VipPerks.vouchers_left(p, t)
	GarageKit.lamp_text(box, Tr.t("vip.repair_status", [left, VipPerks.shortcuts_left(p, t),
		ShopCatalog.main().gem_shortcuts_per_day, VipState.mechanics(p)]),
		KitPalette.LED_GREEN if left > 0 else KitPalette.LED_AMBER, 12)
	if jobs.is_empty():
		return
	var target: String = voucher_target(gs, jobs)
	var b: Button = GarageSheet.primary(box, Tr.t("vip.voucher_key", [Tr.t("part." + target) if target != "" else "-"]), "star")
	b.name = "VipVoucher"
	var why: String = VipActions.refusal(gs, "vip_voucher", target) if target != "" else "rarity"
	b.disabled = why != ""
	if why != "":
		b.tooltip_text = VipActions.text(why)
		GarageSheet.note(box, VipActions.text(why), KitPalette.TEXT_DIM)
	b.pressed.connect(func() -> void:
		var r: Dictionary = VipUi.ask(gs, "vip_voucher", target)
		AudioBus.play_ui("ui_repair" if bool(r["ok"]) else "ui_error")
		scr.flash(VipUi.request_text(String(r["reason"])))
		if bool(r["ok"]):
			gs.profile_changed.emit())
