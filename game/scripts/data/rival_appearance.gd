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
	if not d is Dictionary:
		return 0
	var n: int = int((d as Dictionary).get(id, 0))
	for old in IdAliases.RIVALS:                     # T-511: races against the rival under its old id still count
		if String(IdAliases.RIVALS[old]) == id and old != id:
			n += int((d as Dictionary).get(old, 0))
	return n


## Level for the encounter number `done` (races already finished against him): 0 -> 1, 1+ -> 2 (`max_level` = 1 for a
## single-level rival, T-380).
static func level_for_count(done: int, max_level: int = RivalCatalog.LEVELS) -> int:
	return clampi(done + 1, 1, clampi(max_level, 1, RivalCatalog.LEVELS))


## Level forced by the stage (0 = none).
static func forced_level(rv: RivalDef, stage_id: String) -> int:
	if rv == null or stage_id == "":
		return 0
	var v: int = int(rv.stage_levels.get(stage_id, rv.stage_levels.get(IdAliases.old_stage_of(stage_id), 0)))
	return mini(v, rv.level_count()) if v >= 1 and v <= RivalCatalog.LEVELS else 0


## Level wanted for this race (before the fallback to a built level).
static func wanted_level(profile: Dictionary, rv: RivalDef, stage_id: String = "") -> int:
	var f: int = forced_level(rv, stage_id)
	if f > 0:
		return f
	return level_for_count(encounters(profile, String(rv.id) if rv != null else ""), rv.level_count() if rv != null else RivalCatalog.LEVELS)


## The truck file used for level `n`: that level if built, else the closest one below. null = none built (legacy).
## A single-level rival (T-380) always uses its Level 1.
static func pick(rv: RivalDef, n: int) -> RivalLevelDef:
	if rv == null:
		return null
	for k in range(clampi(n, 1, rv.level_count()), 0, -1):
		var lv: RivalLevelDef = RivalCatalog.level(String(rv.id), k)
		if lv != null and not lv.is_empty():
			return lv
	return null


## Level + truck of this race: {"wanted": n, "level": n actually used (0 = legacy), "def": RivalLevelDef or null}.
static func choose(profile: Dictionary, rv: RivalDef, stage_id: String = "", force: int = 0) -> Dictionary:
	var n: int = force if force >= 1 and force <= RivalCatalog.LEVELS else wanted_level(profile, rv, stage_id)
	if rv != null:
		n = mini(n, rv.level_count())                  # T-380: single level = always the only truck
	var lv: RivalLevelDef = pick(rv, n)
	return {"wanted": n, "level": lv.level if lv != null else 0, "def": lv}


## T-380: is the truck of level `n` (0 = automatic: every level the rival has) really built? A missing level does not break
## the race (pick() falls back), the stage editor just warns "rival without the level ready".
static func level_ready(rv: RivalDef, n: int) -> bool:
	if rv == null:
		return false
	var want: Array[int] = []
	if n >= 1:
		want.append(mini(n, rv.level_count()))
	else:
		for k in range(1, rv.level_count() + 1):
			want.append(k)
	for k in want:
		var lv: RivalLevelDef = RivalCatalog.level(String(rv.id), k)
		if lv == null or lv.is_empty():
			return false
	return true


## T-394: what the boss says at the duel opening: "final" = a single-level boss (the last two, stages 11 and 12),
## "rematch" = a boss bringing his Level 2 (2nd encounter onward, stages 6-10 force it), "" = first encounter / not a boss.
static func duel_context(rv: RivalDef, level: int) -> String:
	if rv == null or not rv.boss:
		return ""
	if rv.single_level():
		return "final"
	return "rematch" if level >= 2 else ""


## One more encounter with the rival (call once per finished race). Returns the new count. Does not save.
static func record(profile: Dictionary, id: String) -> int:
	if id == "":
		return 0
	if not (profile.get(KEY, null) is Dictionary):
		profile[KEY] = {}
	var d: Dictionary = profile[KEY] as Dictionary
	var n: int = encounters(profile, id) + 1
	for old in IdAliases.RIVALS:                     # T-511: the old id's count moves to the current id
		if String(IdAliases.RIVALS[old]) == id and old != id:
			d.erase(old)
	d[id] = n
	return n
