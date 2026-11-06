class_name CampaignProgress
extends RefCounted
## T-313: campaign progress inside the profile (pure: only the profile Dictionary, the Fame and CampaignDef; tests and
## the server can call it). Optional key, an old profile stays valid:
##   profile["campaign"] = {"stages": {stage_id: {won, best_time, tries}}, "rewarded": {stage_id: true}, "migrated": 1}
## A stage is played in order: the first one not won is the CURRENT one (or waits for Fame); the ones after it are
## locked; won ones stay won. The reward (money, Fame, exclusive part) is paid once, on the first win.

const KEY := "campaign"


static func data(profile: Dictionary) -> Dictionary:
	if not (profile.get(KEY, null) is Dictionary):
		profile[KEY] = {}
	var d: Dictionary = profile[KEY]
	for k in ["stages", "rewarded"]:
		if not (d.get(k, null) is Dictionary):
			d[k] = {}
	return d


static func won(profile: Dictionary, stage_id: String) -> bool:
	var st: Variant = (profile.get(KEY, {}) as Dictionary).get("stages", {})
	return st is Dictionary and bool(((st as Dictionary).get(stage_id, {}) as Dictionary).get("won", false))


## First stage not won (null = the whole campaign is won).
static func next_stage(profile: Dictionary, campaign: CampaignDef) -> CampaignStageDef:
	for s in campaign.all_stages():
		if not won(profile, String(s.id)):
			return s
	return null


## "won" | "current" (can race now) | "fame" (current, but needs more Fame) | "locked" (an earlier one is not won).
static func status(profile: Dictionary, fame: int, stage: CampaignStageDef, campaign: CampaignDef) -> String:
	if won(profile, String(stage.id)):
		return "won"
	var nxt: CampaignStageDef = next_stage(profile, campaign)
	if nxt != null and String(nxt.id) == String(stage.id):
		return "current" if fame >= stage.fame_required else "fame"
	return "locked"


static func stats(profile: Dictionary, stage_id: String) -> Dictionary:
	return ((data(profile)["stages"] as Dictionary).get(stage_id, {}) as Dictionary)


## Stores the result of a stage race. Returns the reward of THIS race: {first: bool, money, fame, part} (zeros when it
## is not the first win). `res` = RaceRules.build_result (outcome, time...).
static func record(profile: Dictionary, stage: CampaignStageDef, res: Dictionary) -> Dictionary:
	var d: Dictionary = data(profile)
	var sid: String = String(stage.id)
	var st: Dictionary = (d["stages"] as Dictionary).get(sid, {}) as Dictionary
	st["tries"] = int(st.get("tries", 0)) + 1
	var win: bool = String(res.get("outcome", "win")) == "win" and int(res.get("position", 1)) == 1
	var out: Dictionary = {"first": false, "money": 0, "fame": 0, "part": "", "won": win}
	if win:
		var t: float = float(res.get("time", 0.0))
		var rid: String = String(stage.route_id)
		if not bool(res.get("debug_start", false)) and (not bool(st.get("won", false)) or RaceRecord.improves(st, rid, t)) \
				and RaceRecord.plausible(rid, t):             # T-328: no impossible debug "records"
			st["best_time"] = t
		st["won"] = true
		if not bool((d["rewarded"] as Dictionary).get(sid, false)):
			(d["rewarded"] as Dictionary)[sid] = true
			out = {"first": true, "money": stage.reward_money, "fame": stage.reward_fame, "part": stage.reward_part, "won": true}
	(d["stages"] as Dictionary)[sid] = st
	return out


## Old profile (before T-313): stages whose `legacy_route` was won in the old Campaign start won and rewarded.
## Returns the exclusive parts the profile earned that way (the caller adds them). Runs once ("migrated").
static func migrate(profile: Dictionary, campaign: CampaignDef) -> Array[String]:
	var parts: Array[String] = []
	var had: bool = profile.get(KEY, null) is Dictionary and int((profile[KEY] as Dictionary).get("migrated", 0)) >= 1
	if had:
		return parts
	var d: Dictionary = data(profile)
	d["migrated"] = 1
	var done: Dictionary = profile.get("routes_done", {}) as Dictionary
	for s in campaign.all_stages():
		var lr: String = String(s.legacy_route)
		if lr == "" or not bool((done.get(lr, {}) as Dictionary).get("won", false)):
			continue
		var sid: String = String(s.id)
		var st: Dictionary = (d["stages"] as Dictionary).get(sid, {}) as Dictionary
		if bool(st.get("won", false)):
			continue
		st["won"] = true
		st["legacy"] = true
		var bt: Variant = (done[lr] as Dictionary).get("best_time", null)
		if bt != null and RaceRecord.plausible(String(s.route_id), float(bt)):   # T-328
			st["best_time"] = float(bt)
		(d["stages"] as Dictionary)[sid] = st
		(d["rewarded"] as Dictionary)[sid] = true
		for pid in s.reward_parts():
			parts.append(pid)
	return parts


## Counts for the menu radio / diary: [won, total].
static func counts(profile: Dictionary, campaign: CampaignDef) -> Vector2i:
	var all: Array[CampaignStageDef] = campaign.all_stages()
	var n: int = 0
	for s in all:
		if won(profile, String(s.id)):
			n += 1
	return Vector2i(n, all.size())
