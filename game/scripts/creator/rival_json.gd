class_name RivalJson
extends RefCounted
## T-314 (editor only): a whole rival (sheet + the 2 levels, T-375) as a plain Dictionary / JSON file. Used by "Exportar /
## Importar JSON", the undo history (RivalStore) and the daily backup. The .tres files stay the source of the game.
##   {"format": "chrome_dynasty_rival", "version": 1, "rival": {campos do RivalDef}, "levels": {"1": {...}, "2": {...}}}
## An older file with 3 levels is read with the T-375 rule (level 2 = old 3 when ready, else old 2: RivalMigration).

const FORMAT := "chrome_dynasty_rival"
const VERSION: int = 1


## Every exported field of a RivalDef as JSON-friendly values (StringName/PackedStringArray -> String/Array,
## Color -> "#rrggbbaa").
static func rival_to_dict(rv: RivalDef) -> Dictionary:
	var out: Dictionary = {}
	for p in rv.get_property_list():
		if int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE == 0 or int(p["usage"]) & PROPERTY_USAGE_STORAGE == 0:
			continue
		out[String(p["name"])] = _plain(rv.get(String(p["name"])))
	return out


## RivalDef from the dictionary (unknown keys are ignored; missing keys keep the default).
static func rival_from_dict(d: Dictionary) -> RivalDef:
	var rv := RivalDef.new()
	for p in rv.get_property_list():
		var name: String = String(p["name"])
		if int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE == 0 or not d.has(name):
			continue
		rv.set(name, _typed(rv.get(name), d[name]))
	for stage: Variant in rv.stage_levels.keys():        # T-558: JSON numbers are floats; the levels are whole
		rv.stage_levels[stage] = int(rv.stage_levels[stage])
	return rv


static func _plain(v: Variant) -> Variant:
	if v is StringName:
		return String(v)
	if v is Color:
		return "#" + (v as Color).to_html(true)
	if v is PackedStringArray:
		return Array(v)
	if v is Dictionary:
		return (v as Dictionary).duplicate(true)
	if v is Array:
		return (v as Array).duplicate(true)
	return v


static func _typed(current: Variant, v: Variant) -> Variant:
	if current is StringName:
		return StringName(String(v))
	if current is Color:
		return Color(String(v)) if v is String and String(v).begins_with("#") else current
	if current is PackedStringArray:
		return PackedStringArray(v as Array) if v is Array else current
	if current is int:
		return int(v)
	if current is float:
		return float(v)
	if current is bool:
		return bool(v)
	if current is String:
		return String(v)
	if current is Dictionary:
		return (v as Dictionary).duplicate(true) if v is Dictionary else current
	return v


## The rival `id` as written on disk now (null = no such rival).
static func to_dict(id: String) -> Variant:
	var rv: RivalDef = RivalCatalog.find(id)
	if rv == null:
		return null
	var levels: Dictionary = {}
	for n in range(1, RivalCatalog.LEVELS + 1):
		var lv: RivalLevelDef = RivalCatalog.level(id, n)
		var d: Dictionary = lv.to_dict() if lv != null else RivalLevelDef.new().to_dict()
		d["level"] = n
		levels[str(n)] = d
	return {"format": FORMAT, "version": VERSION, "rival": rival_to_dict(rv), "levels": levels}


## Problem of a dictionary read from a file ("" = ok; else an i18n key "creator.json.*").
static func check(d: Variant) -> String:
	if not (d is Dictionary):
		return "creator.json.not_json"
	var dd: Dictionary = d
	if String(dd.get("format", "")) != FORMAT:
		return "creator.json.format"
	if int(dd.get("version", 0)) > VERSION:
		return "creator.json.newer"
	if not (dd.get("rival", null) is Dictionary) or not (dd.get("levels", null) is Dictionary):
		return "creator.json.fields"
	var id: String = String((dd["rival"] as Dictionary).get("id", ""))
	if not RivalStore.valid_id(id):
		return "creator.json.id"
	return ""


## Writes the rival of the dictionary (sheet + levels) with id `id_override` (or its own). Returns the id ("" = error).
static func write(d: Dictionary, id_override: String = "") -> String:
	var rd: Dictionary = (d["rival"] as Dictionary).duplicate(true)
	if id_override != "":
		rd["id"] = id_override
	var rv: RivalDef = rival_from_dict(rd)
	var id: String = String(rv.id)
	var lvs: Dictionary = (d["levels"] as Dictionary).duplicate(true)
	if lvs.has("3") and RivalCatalog.LEVELS == 2:           # T-375: JSON exported when the rivals had 3 levels
		var l2: Dictionary = lvs.get("2", {}) as Dictionary if lvs.get("2", {}) is Dictionary else {}
		var l3: Dictionary = lvs.get("3", {}) as Dictionary if lvs.get("3", {}) is Dictionary else {}
		if int(RivalMigration.choose(l2, l3)["source"]) == 3:
			lvs["2"] = l3
		lvs.erase("3")
		rv.stage_levels = RivalMigration.remap_stage_levels(rv.stage_levels)
	if RivalStore.save_rival(rv) != OK:
		return ""
	for n in range(1, RivalCatalog.LEVELS + 1):
		var ld: Variant = lvs.get(str(n), {})
		var lv: RivalLevelDef = RivalLevelDef.from_dict(ld as Dictionary if ld is Dictionary else {})
		lv.level = n
		if RivalStore.save_level(id, lv) != OK:
			return ""
	return id


static func export_file(id: String, path: String) -> int:
	var d: Variant = to_dict(id)
	if d == null:
		return ERR_DOES_NOT_EXIST
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(JSON.stringify(d, "\t", false))
	f.close()
	return OK


## Reads a JSON file: {"ok": bool, "data": Dictionary, "error": i18n key}.
static func read_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": false, "error": "creator.json.missing"}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	var why: String = check(parsed)
	return {"ok": why == "", "data": parsed if why == "" else {}, "error": why}
