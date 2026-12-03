class_name PerfOps
extends RefCounted
## T-600 item 4: buying the next workshop level. ONE rule for the garage and the server (GameState.apply_action
## "perf_up" <category>, P64): the switch, the level exists and this edition sells it, the campaign lock (stage won in
## THIS profile), the price and the money. Paid in yen only: there is no gem/VIP/pass path (gems never buy a level nor
## skip a lock, docs/PROGRESSAO.md section 8). The level goes to the truck in editing (per truck, TruckSwap).

const ACTION := "perf_up"


## Why the next level of `cat` cannot be bought now ("" = it can). Reason keys (perf.reason.*):
## off, unknown, max (already N5), edition (N4/N5 outside the demo), lock (stage not won), no_money.
static func block(gs: Node, cat: String) -> String:
	if not PerfRules.on():
		return "off"
	if not PerfCatalog.is_category(cat):
		return "unknown"
	var nxt: int = PerfProfile.level(gs.profile, cat) + 1
	if nxt > PerfCatalog.data_max() or PerfCatalog.level_def(cat, nxt) == null:
		return "max"
	if nxt > PerfRules.max_level():
		return "edition"
	if lock_of(gs, cat, nxt) != "":
		return "lock"
	if gs.money() < PerfRules.price(cat, nxt):
		return "no_money"
	return ""


## Stage id that still locks level `n` of `cat` for this profile ("" = free). The Marco test mode (T-268) opens all.
static func lock_of(gs: Node, cat: String, n: int) -> String:
	var d: PerfLevelDef = PerfCatalog.level_def(cat, n)
	if d == null or d.lock_stage == "" or not PerfRules.locks_on() or bool(gs.call("dev_unlock")):
		return ""
	return "" if CampaignProgress.won(gs.profile, d.lock_stage) else d.lock_stage


## Translated reason for the server's s_error (GameState.refusal_reason "perf_up").
static func reason(gs: Node, cat: String) -> String:
	var why: String = block(gs, cat)
	match why:
		"":
			return ""
		"no_money":
			return Tr.t("reason.no_money")
		"lock", "edition", "max":
			return reason_text(gs, cat, why, true)
	return Tr.t("reason.unavailable")


## Short text of the row / long reason of the sheet for the next level of `cat`.
static func reason_text(gs: Node, cat: String, why: String, long: bool) -> String:
	var nxt: int = PerfProfile.level(gs.profile, cat) + 1
	match why:
		"max":
			return Tr.t("perf.max")
		"edition":
			return Tr.t("perf.reason.edition" if long else "perf.edition_short")
		"no_money":
			return Tr.t("reason.no_money")
		"lock":
			var sid: String = PerfOps.lock_of(gs, cat, nxt)
			var num: int = int(sid.substr(1)) if sid.length() > 1 else 0
			if not long:
				return Tr.t("perf.lock_short", [num])
			return Tr.t("perf.reason.lock", [num, boss_name(sid), nxt])
	return ""


static func boss_name(stage_id: String) -> String:
	var st: CampaignStageDef = CampaignDef.main().stage(stage_id)
	var rv: RivalDef = RivalCatalog.find(String(st.rival_id)) if st != null else null
	return RivalDef.shown_name(rv) if rv != null else stage_id


## Buys the next level of `cat` (client offline, or the server with its own profile). Returns true if bought.
static func upgrade(gs: Node, cat: String) -> bool:
	if block(gs, cat) != "":
		return false
	var nxt: int = PerfProfile.level(gs.profile, cat) + 1
	var price: int = PerfRules.price(cat, nxt)
	gs.profile["money"] = gs.money() - price
	CareerStats.note_spend(gs.profile, "parts", price)
	PerfProfile.set_level(gs.profile, cat, nxt)
	gs.save_profile()
	gs.call("_act", ACTION, cat)
	gs.profile_changed.emit()
	return true
