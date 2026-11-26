class_name RivalLevelDef
extends Resource
## T-314: one of the 3 trucks of a rival (data/rivals/<id>/nivel_<n>.tres). SAME fields as the player's truck in the
## profile ("installed", "part_style", "paint", "cab_paint", "decals", "light_pattern", "cab", "body", engine...), with
## no costs, damage or ownership. The editor edits it inside the garage (the profile of a sandbox) and the race builds
## the rival truck from it (RivalTruck). Pure data: the server reads the same files.

const DEFAULT_PAINT := "#e9eef5"
## Mechanics of the bot trucks before T-314 (TruckSim defaults): "" in `engine` = keep them (no TruckConfig.apply).
const SANDBOX_MECH: Dictionary = {"engine": "eng_i6_std", "turbo": "turbo_none", "exhaust": "exh_std"}

@export var level: int = 1
@export var body: String = ""                  # BodyDef id; "" = level not built yet (status "empty")
@export var cab: String = ""                   # CabCatalog id ("" = factory cab of the body / chata)
@export var installed: Dictionary = {}         # slot -> PartDef id (andon_top = 2nd deck level), like profile.installed
@export var part_style: Dictionary = {}        # PartDef id -> style (colour L/R, sign, LED/neon, side, pos, img, art, ledopt)
@export var paint: String = DEFAULT_PAINT      # cargo colour
@export var cab_paint: String = DEFAULT_PAINT  # cab colour
@export var decals: Array = []                 # [{id, slot, x, y, size, color}]
@export var light_pattern: String = "steady"   # LightPatterns.IDS
@export var horn: String = ""                  # HornCatalog id; "" = the part's horn or the bot draw (as before)
@export var engine: String = ""                # EngineDef id; "" = bot default mechanics (as before T-314)
@export var turbo: String = ""
@export var exhaust: String = ""
@export var jake_brake: bool = false
@export var sport_tires: bool = false


func is_empty() -> bool:
	return body == ""


func custom_mech() -> bool:
	return engine != ""


## Part ids of the truck (every slot, the 2nd deck level included), in slot order of the dictionary.
func part_ids() -> PackedStringArray:
	var out := PackedStringArray()
	for s in installed:
		out.append(String(installed[s]))
	return out


## Plain dictionary (JSON export, undo history, comparisons).
func to_dict() -> Dictionary:
	return {"level": level, "body": body, "cab": cab, "installed": installed.duplicate(true), "part_style": part_style.duplicate(true),
		"paint": paint, "cab_paint": cab_paint, "decals": decals.duplicate(true), "light_pattern": light_pattern, "horn": horn,
		"engine": engine, "turbo": turbo, "exhaust": exhaust, "jake_brake": jake_brake, "sport_tires": sport_tires}


func apply_dict(d: Dictionary) -> void:
	level = int(d.get("level", level))
	body = String(d.get("body", ""))
	cab = String(d.get("cab", ""))
	installed = _str_dict(d.get("installed", {}))
	part_style = _ints((d.get("part_style", {}) as Dictionary).duplicate(true)) if d.get("part_style", {}) is Dictionary else {}
	paint = String(d.get("paint", DEFAULT_PAINT))
	cab_paint = String(d.get("cab_paint", paint))
	decals = (d.get("decals", []) as Array).duplicate(true) if d.get("decals", []) is Array else []
	light_pattern = String(d.get("light_pattern", "steady"))
	horn = String(d.get("horn", ""))
	engine = String(d.get("engine", ""))
	turbo = String(d.get("turbo", ""))
	exhaust = String(d.get("exhaust", ""))
	jake_brake = bool(d.get("jake_brake", false))
	sport_tires = bool(d.get("sport_tires", false))


static func from_dict(d: Dictionary) -> RivalLevelDef:
	var lv := RivalLevelDef.new()
	lv.apply_dict(d)
	return lv


## The truck a rival had before T-314 (RivalDef.part_ids / paint / part_style / body), as a level: the race and the
## migration use it. `body` = the rival's (the race draws one when the RivalDef has none: pass it here). Cab = the
## factory cab of the body, else "jac" (RaceScene3D.RIVAL_CABS[1]); light pattern = "sequential" (LightPatterns.IDS[1]).
static func from_legacy(rv: RivalDef, n: int = 1, body_: String = "") -> RivalLevelDef:
	var lv := RivalLevelDef.new()
	lv.level = n
	lv.body = body_ if body_ != "" else rv.body
	lv.cab = BodyDef.default_cab(lv.body, "jac")
	for id in rv.part_ids:
		var d: PartDef = TruckConfig.part_def(String(id))
		if d != null:
			lv.installed[String(d.slot)] = String(id)
	if not rv.part_style.is_empty():
		for id in rv.part_ids:
			lv.part_style[String(id)] = ChromePaint.strip(String(id), rv.part_style.duplicate(true))   # T-510
	lv.paint = "#" + rv.paint.to_html(false)
	lv.cab_paint = lv.paint
	lv.light_pattern = LightPatterns.IDS[1]
	return lv


## JSON gives every number as float: the style cells (sign, art, ledopt...) go back to int.
static func _ints(d: Dictionary) -> Dictionary:
	for k in d:
		var v: Variant = d[k]
		if v is Dictionary:
			_ints(v)
		elif v is float and float(v) == floorf(float(v)):
			d[k] = int(v)
	return d


static func _str_dict(v: Variant) -> Dictionary:
	var out: Dictionary = {}
	if v is Dictionary:
		for k in v:
			out[String(k)] = String(v[k])
	return out


## Same truck? (ignores the level number)
func same_as(other: RivalLevelDef) -> bool:
	if other == null:
		return false
	var a: Dictionary = to_dict()
	var b: Dictionary = other.to_dict()
	a.erase("level")
	b.erase("level")
	return JSON.stringify(a, "", true) == JSON.stringify(b, "", true)


## Profile of a player truck with this build and EVERYTHING owned (the editor's garage, stats, the race truck): all
## parts of `all_part_ids` (or only the installed ones), every engine/turbo/exhaust/upgrade and every body, endless
## money and Fame. Never saved as the player's profile (RivalSandbox redirects the save path).
func to_profile(all_part_ids: Array = []) -> Dictionary:
	var owned: Dictionary = {}
	var ids: Array = all_part_ids if not all_part_ids.is_empty() else Array(part_ids())
	for id in ids:
		var d: PartDef = TruckConfig.part_def(String(id))
		if d != null:
			owned[String(d.id)] = {"dur": d.durability, "broken": false, "scratch": 0.0}
	var mech: Dictionary = {}
	for k in ["eng_i6_std", "eng_i6_tuned", "eng_v8", "turbo_none", "turbo_single", "turbo_twin", "exh_std", "exh_straight", "exh_stack",
			"exh_chrome_cut", "jake_brake", "tires_sport"]:
		mech[k] = true
	var bodies: Dictionary = {}
	for b in BodyDef.BOT_POOL + ["canter"]:
		bodies[String(b)] = true
	var styles: Dictionary = {}
	for id in part_style:
		if owned.has(String(id)):
			styles[String(id)] = (part_style[id] as Dictionary).duplicate(true) if part_style[id] is Dictionary else {}
	return {
		"version": 1, "money": 999_999_999, "fame": 99_999, "owned": owned, "installed": installed.duplicate(true),
		"engine": engine if engine != "" else String(SANDBOX_MECH["engine"]),
		"turbo": turbo if turbo != "" else String(SANDBOX_MECH["turbo"]),
		"exhaust": exhaust if exhaust != "" else String(SANDBOX_MECH["exhaust"]),
		"jake_brake": jake_brake, "sport_tires": sport_tires, "owned_mech": mech,
		"systems": {"engine": 100.0, "steering": 100.0}, "paint": paint, "cab_paint": cab_paint,
		"builds": {"cab": {}, "body": {}}, "presets": {"cab": [], "body": []}, "decals": decals.duplicate(true),
		"light_pattern": light_pattern, "cab": cab if cab != "" else BodyDef.default_cab(body if body != "" else "base", CabCatalog.DEFAULT),
		"body": body if body != "" else "base", "owned_bodies": bodies, "factory_granted": bodies.duplicate(),
		"factory_granted_t283": bodies.duplicate(), "routes_done": {}, "campaign": {"stages": {}, "rewarded": {}, "migrated": 1},
		"part_style": styles, "horn": horn, "player_code": "RIVAL",
	}


## Takes the truck of a profile (the editor's garage, or "copy from my truck"): body, cab, parts, the styles of the
## installed parts, colours, decals, lights, horn and mechanics. `keep_default_mech` = the level had the bot default
## mechanics and the profile still has the sandbox defaults: it stays "" (no change in the race physics).
func capture_from(p: Dictionary, keep_default_mech: bool = false) -> void:
	body = String(p.get("body", "base"))
	cab = CabCatalog.normalize(p.get("cab", ""))
	installed = _str_dict(p.get("installed", {}))
	var st: Dictionary = {}
	var all_st: Dictionary = p.get("part_style", {}) as Dictionary if p.get("part_style", {}) is Dictionary else {}
	for s in installed:
		var id: String = String(installed[s])
		if all_st.has(id) and all_st[id] is Dictionary and not (all_st[id] as Dictionary).is_empty():
			st[id] = (all_st[id] as Dictionary).duplicate(true)
	part_style = st
	paint = String(p.get("paint", DEFAULT_PAINT)).to_lower()
	cab_paint = String(p.get("cab_paint", paint)).to_lower()
	decals = (p.get("decals", []) as Array).duplicate(true) if p.get("decals", []) is Array else []
	light_pattern = String(p.get("light_pattern", "steady"))
	horn = String(p.get("horn", HornCatalog.AUTO))
	var e: String = String(p.get("engine", ""))
	var t: String = String(p.get("turbo", ""))
	var x: String = String(p.get("exhaust", ""))
	var jake: bool = bool(p.get("jake_brake", false))
	var tires: bool = bool(p.get("sport_tires", false))
	var is_default: bool = e == String(SANDBOX_MECH["engine"]) and t == String(SANDBOX_MECH["turbo"]) and x == String(SANDBOX_MECH["exhaust"]) \
			and not jake and not tires
	if keep_default_mech and is_default:
		engine = ""
		turbo = ""
		exhaust = ""
	else:
		engine = e
		turbo = t
		exhaust = x
	jake_brake = jake
	sport_tires = tires
