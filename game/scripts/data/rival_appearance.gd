class_name RivalAppearance
extends RefCounted
## T-314/T-375: which of the 2 trucks the rival brings. Rule (Marco, T-375): by the number of ENCOUNTERS already in the
## save: 1st race against him = Level 1, 2nd onward = Level 2. A campaign stage can force a level (RivalDef.stage_levels
## or the stage editor, e.g. the boss always Level 2 in the final duel). A level that is still empty falls back to
## the one below (2 -> 1); none at all = the legacy truck of the RivalDef. An encounter counts when the race
## ends (the result screen; leaving in the middle does not count). Pure and deterministic (same save + same files =
## same truck): the server can call it with the profile of the player.

const KEY := "rival_encounters"                    # profile: {rival_id: races finished against him}


static func encounters(profile: Dictionary, id: String) -> int:
	var d: Variant = profile.get(KEY, null)
	return int((d as Dictionary).get(id, 0)) if d is Dictionary else 0


## Level for the encounter number `done` (races already finished against him): 0 -> 1, 1+ -> 2.
static func level_for_count(done: int) -> int:
	return clampi(done + 1, 1, RivalCatalog.LEVELS)


## Level forced by the stage (0 = none).
static func forced_level(rv: RivalDef, stage_id: String) -> int:
	if rv == null or stage_id == "":
		return 0
	var v: int = int(rv.stage_levels.get(stage_id, 0))
	return v if v >= 1 and v <= RivalCatalog.LEVELS else 0


## Level wanted for this race (before the fallback to a built level).
static func wanted_level(profile: Dictionary, rv: RivalDef, stage_id: String = "") -> int:
	var f: int = forced_level(rv, stage_id)
	if f > 0:
		return f
	return level_for_count(encounters(profile, String(rv.id) if rv != null else ""))


## The truck file used for level `n`: that level if built, else the closest one below. null = none built (legacy).
static func pick(rv: RivalDef, n: int) -> RivalLevelDef:
	if rv == null:
		return null
	for k in range(clampi(n, 1, RivalCatalog.LEVELS), 0, -1):
		var lv: RivalLevelDef = RivalCatalog.level(String(rv.id), k)
		if lv != null and not lv.is_empty():
			return lv
	return null


## Level + truck of this race: {"wanted": n, "level": n actually used (0 = legacy), "def": RivalLevelDef or null}.
static func choose(profile: Dictionary, rv: RivalDef, stage_id: String = "", force: int = 0) -> Dictionary:
	var n: int = force if force >= 1 and force <= RivalCatalog.LEVELS else wanted_level(profile, rv, stage_id)
	var lv: RivalLevelDef = pick(rv, n)
	return {"wanted": n, "level": lv.level if lv != null else 0, "def": lv}


## One more encounter with the rival (call once per finished race). Returns the new count. Does not save.
static func record(profile: Dictionary, id: String) -> int:
	if id == "":
		return 0
	if not (profile.get(KEY, null) is Dictionary):
		profile[KEY] = {}
	var n: int = int((profile[KEY] as Dictionary).get(id, 0)) + 1
	(profile[KEY] as Dictionary)[id] = n
	return n
