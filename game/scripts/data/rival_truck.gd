class_name RivalTruck
extends RefCounted
## T-314: the rival truck of a level (RivalLevelDef) with the SAME rules as the player's garage: a GameState outside the
## scene tree (like the server's profiles, ProfileStore) holding the level as its profile. Gives the parts that really
## mount (fit, grille x trim, 2nd deck level), their styles, the descriptor for TruckConfig and the numbers of the
## editor bar (mass, torque, 0-100, destaque). No scene tree, no rendering: the server can use it too.

const GAME_STATE := "res://scripts/autoload/game_state.gd"


## A GameState with the level as profile. The caller frees it (`gs.free()`).
static func state_of(lv: RivalLevelDef) -> Node:
	var gs: Node = load(GAME_STATE).new()
	gs.save_path = "user://rival_truck_unused.json"   # never saved (nothing here calls save_profile)
	gs.profile = lv.to_profile()
	return gs


## What the race needs: {"defs": Array[PartDef], "styles", "ids", "paint", "cab_paint", "decals", "light_pattern",
## "body", "cab", "horn", "custom_mech", "descriptor"}.
static func build(lv: RivalLevelDef) -> Dictionary:
	var gs: Node = state_of(lv)
	var defs: Array[PartDef] = gs.installed_part_defs()
	var ids: Array[String] = []
	for d in defs:
		ids.append(String(d.id))
	var out: Dictionary = {"defs": defs, "ids": ids, "styles": gs.part_styles(), "paint": lv.paint, "cab_paint": lv.cab_paint,
		"decals": lv.decals.duplicate(true), "light_pattern": lv.light_pattern if lv.light_pattern in LightPatterns.IDS else "steady",
		"body": String(gs.profile["body"]), "cab": String(gs.profile["cab"]), "horn": lv.horn, "custom_mech": lv.custom_mech(),
		"descriptor": gs.truck_descriptor()}
	gs.free()
	return out


## Numbers of the truck: {"mass": kg, "torque": peak N.m (exhaust, full turbo, body), "zero100": s, "destaque": points,
## "parts": count}.
static func stats(lv: RivalLevelDef) -> Dictionary:
	if lv == null or lv.is_empty():
		return {"mass": 0.0, "torque": 0.0, "zero100": 0.0, "destaque": 0, "parts": 0}
	var gs: Node = state_of(lv)
	var out: Dictionary = stats_of_state(gs)
	gs.free()
	return out


## Same numbers for any GameState (the player's truck in the comparison).
static func stats_of_state(gs: Node) -> Dictionary:
	var t := TruckSim.new()
	gs.configure_truck(t)
	var e: EngineModel = t.engine
	var torque: float = e.max_torque * (1.0 + e.exhaust_bonus) * (1.0 + e.turbo_gain) * e.body_torque
	return {"mass": t.mass, "torque": torque, "zero100": gs.estimate_zero_to_100(), "destaque": gs.destaque(),
		"parts": gs.installed_part_defs().size()}


## Warnings of the level ladder: level n weaker than level n-1. Returns [{"level": n, "what": "destaque"|"torque"|"zero100"}].
static func ladder_warnings(stats_by_level: Dictionary) -> Array:
	var out: Array = []
	for n in range(2, RivalCatalog.LEVELS + 1):
		var a: Dictionary = stats_by_level.get(n - 1, {}) as Dictionary
		var b: Dictionary = stats_by_level.get(n, {}) as Dictionary
		if a.is_empty() or b.is_empty() or int(a.get("parts", 0)) == 0 and float(a.get("mass", 0.0)) <= 0.0 or float(b.get("mass", 0.0)) <= 0.0:
			continue
		if int(b["destaque"]) < int(a["destaque"]):
			out.append({"level": n, "what": "destaque"})
		if float(b["torque"]) < float(a["torque"]) - 0.5:
			out.append({"level": n, "what": "torque"})
		if float(b["zero100"]) > float(a["zero100"]) + 0.05:
			out.append({"level": n, "what": "zero100"})
	return out
