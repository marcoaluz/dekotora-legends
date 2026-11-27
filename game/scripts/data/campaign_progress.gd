class_name CampaignProgress
extends RefCounted
## T-313: campaign progress inside the profile (pure: only the profile Dictionary, the Fame and CampaignDef; tests and
## the server can call it). Optional key, an old profile stays valid:
##   profile["campaign"] = {"stages": {stage_id: {won, best_time, tries}}, "rewarded": {stage_id: true}, "migrated": 1,
##                          "given": {part_id: true} (T-337: exclusive parts already given)}
## A stage is played in order: the first one not won is the CURRENT one (or waits for Fame); the ones after it are
## locked; won ones stay won. The reward (money, Fame, exclusive part) is paid once, on the first win.

const KEY := "campaign"
const IDS_VERSION: int = 2                         # T-380: stage ids renamed (IdAliases.STAGES); 0/1 = old ids


static func data(profile: Dictionary) -> Dictionary:
	if not (profile.get(KEY, null) is Dictionary):
		profile[KEY] = {}
	var d: Dictionary = profile[KEY]
	for k in ["stages", "rewarded"]:
		if not (d.get(k, null) is Dictionary):
			d[k] = {}
	upgrade_ids(profile)
	return d


## T-380: a save made before the 12 stages has the old stage ids (ch1_boss_*): they become the new ones (f01...). Runs once
## (campaign.ids = 2); the profile file is rewritten the next time the game saves. Returns how many entries moved.
static func upgrade_ids(profile: Dictionary) -> int:
	var d: Variant = profile.get(KEY, null)
	if not (d is Dictionary) or int((d as Dictionary).get("ids", 0)) >= IDS_VERSION:
		return 0
	var moved: int = 0
	for k in ["stages", "rewarded"]:
		if (d as Dictionary).get(k, null) is Dictionary:
			moved += IdAliases.remap_keys((d as Dictionary)[k], IdAliases.STAGES)
	(d as Dictionary)["ids"] = IDS_VERSION
	return moved


static func won(profile: Dictionary, stage_id: String) -> bool:
	upgrade_ids(profile)
	var st: Variant = (profile.get(KEY, {}) as Dictionary).get("stages", {})
	return st is Dictionary and bool(((st as Dictionary).get(IdAliases.stage(stage_id), {}) as Dictionary).get("won", false))


## First stage not won (null = the whole campaign is won). T-519: only the stages of the edition (demo: f01-f04; null =
## every demo stage won).
static func next_stage(profile: Dictionary, campaign: CampaignDef) -> CampaignStageDef:
	for s in campaign.all_stages():
		if GameEdition.stage_allowed(String(s.id)) and not won(profile, String(s.id)):
			return s
	return null


## T-380: the stages in `stage.requires` that are not won yet ([] = none missing).
static func missing_required(profile: Dictionary, stage: CampaignStageDef) -> Array[String]:
	var out: Array[String] = []
	for sid in stage.requires:
		if not won(profile, sid):
			out.append(String(sid))
	return out


## "won" | "current" (can race now) | "fame" (current, but needs more Fame) | "locked" (an earlier one is not won, or
## T-380: one of `requires` is not won: stages 11 and 12 need ALL of 1 to 10).
## T-519: a stage outside the edition (demo) is "locked" even if a full-game save won it (the save is not touched).
static func status(profile: Dictionary, fame: int, stage: CampaignStageDef, campaign: CampaignDef) -> String:
	if not GameEdition.stage_allowed(String(stage.id)):
		return "locked"
	if won(profile, String(stage.id)):
		return "won"
	var nxt: CampaignStageDef = next_stage(profile, campaign)
	if nxt != null and String(nxt.id) == String(stage.id) and missing_required(profile, stage).is_empty():
		return "current" if fame >= stage.fame_required else "fame"
	return "locked"


## T-380: why a stage is locked, as {key, args} for the stage select ("" key = not locked).
static func lock_reason(profile: Dictionary, fame: int, stage: CampaignStageDef, campaign: CampaignDef) -> Dictionary:
	var st: String = status(profile, fame, stage, campaign)
	if st == "fame":
		return {"key": "briefing.locked", "args": [stage.fame_required, fame]}
	if st != "locked":
		return {"key": "", "args": []}
	if not GameEdition.stage_allowed(String(stage.id)):   # T-519: "no jogo completo"
		return {"key": GameEdition.current().locked_key, "args": []}
	if not stage.requires.is_empty():
		return {"key": "campaign.stage_locked_all", "args": []}
	return {"key": "campaign.stage_locked_prev", "args": [maxi(stage.number - 1, 1)]}


static func stats(profile: Dictionary, stage_id: String) -> Dictionary:
	return ((data(profile)["stages"] as Dictionary).get(IdAliases.stage(stage_id), {}) as Dictionary)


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
			RaceRecord.store(st, rid, t)                  # T-354: + comprimento do trecho
		st["won"] = true
		if not bool((d["rewarded"] as Dictionary).get(sid, false)):
			(d["rewarded"] as Dictionary)[sid] = true
			out = {"first": true, "money": stage.reward_money, "fame": stage.reward_fame, "part": stage.reward_part, "won": true}
			for pid in stage.reward_parts():              # T-337: given now (the late grant must not give it again)
				_given(d)[pid] = true
	(d["stages"] as Dictionary)[sid] = st
	return out


## T-337: exclusive parts ADDED to a stage reward after the game shipped (stage id -> part ids). A profile that had
## already been rewarded for the stage gets them once (late_rewards); `given` remembers them, so a part the player
## sold never comes back. Stages/parts that ship together with the reward do NOT need to be listed here.
## T-397: the f01 entry (Daigo's T-337 paints) left: boss paints now follow BossRewards (2nd win against the boss).
const ADDED_REWARDS: Dictionary = {}


static func _given(d: Dictionary) -> Dictionary:
	if not (d.get("given", null) is Dictionary):
		d["given"] = {}
	return d["given"]


## T-337: parts of ADDED_REWARDS whose stage was already rewarded and that were never given. Marks them as given
## (the caller adds them to the garage). Idempotent: a second call returns nothing.
static func late_rewards(profile: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if not (profile.get(KEY, null) is Dictionary):
		return out
	var d: Dictionary = data(profile)
	var given: Dictionary = _given(d)
	for sid in ADDED_REWARDS:
		if not bool((d["rewarded"] as Dictionary).get(sid, false)):
			continue
		for pid in ADDED_REWARDS[sid]:
			if not given.has(pid):
				given[pid] = true
				out.append(String(pid))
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
			if (done[lr] as Dictionary).has(RaceRecord.LEN_KEY):   # T-354: o comprimento vai junto (sem ele = trecho antigo)
				st[RaceRecord.LEN_KEY] = float((done[lr] as Dictionary)[RaceRecord.LEN_KEY])
		(d["stages"] as Dictionary)[sid] = st
		(d["rewarded"] as Dictionary)[sid] = true
		for pid in s.reward_parts():
			parts.append(pid)
			_given(d)[pid] = true                      # T-337: given here
	return parts


## Counts for the menu radio / diary: [won, total]. T-519: only the stages of the edition (demo: x/4).
static func counts(profile: Dictionary, campaign: CampaignDef) -> Vector2i:
	var n: int = 0
	var total: int = 0
	for s in campaign.all_stages():
		if not GameEdition.stage_allowed(String(s.id)):
			continue
		total += 1
		if won(profile, String(s.id)):
			n += 1
	return Vector2i(n, total)
