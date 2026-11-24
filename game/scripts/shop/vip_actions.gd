class_name VipActions
extends RefCounted
## T-496: the VIP actions (and the name change of the server flow) that the SERVER validates (P64), through the same
## c_action -> GameState.apply_action as ShopActions (no new RPC, protocol unchanged). The client only asks
## (VipActions.request) and gets the result in s_profile. Everything is checked against the SERVER's profile: the
## entitlement and the counters live in the wallet (VipState / VipPerks), which the client never writes.
##
##   vip_voucher   "<part id>"      VIP daily repair voucher: that part in the free shop is ready now (common /
##                                  uncommon; 1 per day; counts in the daily cap of 2 time shortcuts)
##   vip_monthly   ""               receive this month's visual item (VIP; once per month; kept after cancelling)
##   name_change   {"name": "..."}  name change of the server flow (NameChange: wait 30 days / VIP 7, price in gems)
##
## Offline nothing is spent or granted (same rule as gems): request() answers "offline".

const NAMES: Array[String] = ["vip_voucher", "vip_monthly", "name_change"]
const MAX_ARG: int = 256


static func handles(action: String) -> bool:
	return action in NAMES


## The reason key the server would refuse with ("" = accept). Keys under "vip.reason." (name_change: NameChange keys).
static func refusal(gs: Node, action: String, arg: String) -> String:
	if arg.length() > MAX_ARG:
		return "bad"
	var now: int = EcoGame.now(gs)
	match action:
		"vip_voucher":
			return _voucher_refusal(gs, arg, now)
		"vip_monthly":
			return _monthly_refusal(gs, now)
		"name_change":
			return NameChange.server_refusal(gs.profile, _name_of(arg), TimeProvider.now())
	return "bad"


## Translated text of a refusal (s_error / screens).
static func text(why: String) -> String:
	if why == "":
		return ""
	var k: String = "vip.reason." + why
	var t: String = Tr.t(k)
	if t != k:
		return t
	var k2: String = "account.name_why." + why                       # NameRules codes of a name_change
	var t2: String = Tr.t(k2)
	return t2 if t2 != k2 else Tr.t("vip.reason.bad")


static func reason(gs: Node, action: String, arg: String) -> String:
	return text(refusal(gs, action, arg))


## Runs the action on the server's profile. true = done (changed and saved).
static func run(gs: Node, action: String, arg: String) -> bool:
	if refusal(gs, action, arg) != "":
		return false
	var now: int = EcoGame.now(gs)
	match action:
		"vip_voucher":
			RepairQueue.finish_now(gs.profile["owned"], arg, now)
			VipPerks.note_shortcut(gs.profile, TimeProvider.now(), true)
		"vip_monthly":
			var month: String = VipState.month_of(TimeProvider.now())
			var pid: String = VipState.monthly_item(TimeProvider.now())
			gs.add_owned(gs.part(pid))
			((gs.profile["owned"] as Dictionary)[pid] as Dictionary)["vip_gift"] = month   # never sold (no yen)
			VipPerks.note_monthly(gs.profile, month, pid)
		"name_change":
			if NameChange.server_apply(gs.profile, _name_of(arg), TimeProvider.now()) < 0:
				return false
	gs.save_profile()
	gs.profile_changed.emit()
	return true


## The name of a name_change request ("" when malformed).
static func _name_of(arg: String) -> String:
	var v: Variant = JSON.parse_string(arg) if arg.length() <= MAX_ARG else null
	return String((v as Dictionary).get("name", "")) if v is Dictionary else ""


## Accepted name of a name_change (cleaned), for the account database (ServerAccounts.force_rename).
static func accepted_name(arg: String) -> String:
	return NameRules.clean(_name_of(arg))


static func _voucher_refusal(gs: Node, id: String, now: int) -> String:
	if not VipState.on():
		return "soon"
	if not VipState.has(gs.profile, "daily_repair_voucher"):
		return "not_vip"
	var d: PartDef = gs.part(id) if id.is_valid_filename() else null
	if d == null or not gs.owns(id):
		return "bad"
	if not EcoGame.on("reparo_tempo") or not EcoGame.in_shop(gs, id):
		return "not_in_shop"
	if not VipState.voucher_part_ok(d):
		return "rarity"
	var t: int = TimeProvider.now()
	if VipPerks.shortcuts_left(gs.profile, t) <= 0:
		return "cap"
	if VipPerks.vouchers_left(gs.profile, t) <= 0:
		return "used"
	return ""


static func _monthly_refusal(gs: Node, _now: int) -> String:
	if not VipState.on():
		return "soon"
	if not VipState.has(gs.profile, "monthly_visual"):
		return "not_vip"
	var t: int = TimeProvider.now()
	var pid: String = VipState.monthly_item(t)
	var d: PartDef = gs.part(pid) if pid != "" else null
	if d == null:
		return "no_monthly"
	if VipPerks.monthly_got(gs.profile, VipState.month_of(t)) != "":
		return "monthly_got"
	if gs.owns(pid):
		return "owned"
	return ""


# ---------------------------------------------------------------- client side

## Asks the server. {ok, reason}: reason "sent" | "soon" (switch off) | "offline" | a refusal key seen on the local copy.
static func request(gs: Node, action: String, arg: String) -> Dictionary:
	if action != "name_change" and not VipState.on():
		return {"ok": false, "reason": "soon"}
	if not ShopClient.online():
		return {"ok": false, "reason": "offline"}
	var why: String = refusal(gs, action, arg)                      # the local copy of the server's data, to show why
	if why != "":
		return {"ok": false, "reason": why}
	gs._act(action, arg)
	return {"ok": true, "reason": "sent"}
