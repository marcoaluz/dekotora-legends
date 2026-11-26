class_name RivalCatalog
extends RefCounted
## T-314: where the rivals live. One folder per rival: data/rivals/<id>/rival.tres (RivalDef, the sheet) +
## nivel_1.tres, nivel_2.tres (RivalLevelDef, the 2 trucks: T-375, before it there were 3). A loose data/rivals/<id>.tres (layout before
## T-314) still loads. Pure (no scene tree): the game, the server and the tests read the rivals through here.
## Exported builds: the files are "<name>.tres.remap" (T-229) and the folders still exist.

const DIR := "res://data/rivals/"
const DEF_FILE := "rival.tres"
const LEVELS: int = 2                            # T-375: Level 1 (starter) and Level 2 (final, the "ultra")
const MAX_RIVALS: int = 30
const START_SPACES: int = 20

## Root folder (tests point it to user://; the game never changes it).
static var root: String = DIR


static func def_path(id: String) -> String:
	return root + id + "/" + DEF_FILE


static func level_path(id: String, n: int) -> String:
	return root + id + "/nivel_%d.tres" % n


static func legacy_path(id: String) -> String:
	return root + id + ".tres"


static func exists(id: String) -> bool:
	return id != "" and (ResourceLoader.exists(def_path(id)) or ResourceLoader.exists(legacy_path(id)))


## The rival sheet (folder first, then the loose legacy file); null = no such rival. T-511: an old renamed id
## (IdAliases.RIVALS, e.g. "boss_kanto") finds the current rival when no rival with the old id exists any more.
static func find(id: String) -> RivalDef:
	if id == "":
		return null
	for p in [def_path(id), legacy_path(id)]:
		if ResourceLoader.exists(p):
			return load(p) as RivalDef
	var cur: String = IdAliases.rival(id)
	return find(cur) if cur != id else null


## T-511: generic bot rivals that stand in for a missing one (id -> RivalDef) and the warnings already given.
static var _stubs: Dictionary = {}
static var _warned: Dictionary = {}


## The rival `id`, or (if it does not exist: deleted/renamed in the rival editor) a GENERIC BOT rival with a warning
## naming the id and `where` (stage / character / route...), once per session. "" = null (no rival). Use this where a
## rival is REQUIRED (campaign stage, character, route, menu yard): the game never crashes on a deleted rival.
static func find_or_stub(id: String, where: String = "") -> RivalDef:
	if id == "":
		return null
	var rv: RivalDef = find(id)
	if rv != null:
		return rv
	var key: String = id + "|" + where
	if not _warned.has(key):
		_warned[key] = true
		push_warning("RivalCatalog: o rival '%s' nao existe em %s (usado em: %s). A corrida usa um rival generico de bot (sem chefe, sem pecas). Corrija o rival_id ou recrie o rival no editor de rivais." \
				% [id, root, where if where != "" else "?"])
	return stub(id)


## The generic bot rival standing in for `id` (same object for the same id): no boss, normal AI, white truck with no
## parts and the model drawn per race (body ""), no levels (the race uses the legacy truck).
static func stub(id: String) -> RivalDef:
	if _stubs.has(id):
		return _stubs[id] as RivalDef
	var rv := RivalDef.new()
	rv.id = StringName(id)
	rv.display_name = id
	rv.difficulty = 1                                # BotDriver.Difficulty.NORMAL
	rv.boss = false
	rv.set_meta("missing_rival", true)
	_stubs[id] = rv
	return rv


## Is `rv` a stand-in for a missing rival (find_or_stub)?
static func is_stub(rv: RivalDef) -> bool:
	return rv != null and rv.has_meta("missing_rival")


## Truck of level `n` (1..LEVELS); null = the rival has no file for it (legacy rival).
static func level(id: String, n: int) -> RivalLevelDef:
	var p: String = level_path(id, clampi(n, 1, LEVELS))
	return load(p) as RivalLevelDef if id != "" and ResourceLoader.exists(p) else null


## Ids of every rival, in the editor order (RivalDef.slot, then id).
static func ids() -> Array[String]:
	var seen: Dictionary = {}
	var d: DirAccess = DirAccess.open(root)
	if d == null:
		return []
	for sub in DirAccess.get_directories_at(root):
		if ResourceLoader.exists(def_path(sub)):
			seen[sub] = true
	for f in DirAccess.get_files_at(root):
		var name: String = f.trim_suffix(".remap")
		if name.ends_with(".tres"):
			seen[name.get_basename()] = true
	var out: Array[String] = []
	for k in seen:
		out.append(String(k))
	var slot_of: Dictionary = {}
	for id in out:
		var rv: RivalDef = find(id)
		slot_of[id] = rv.slot if rv != null and rv.slot > 0 else 999
	out.sort_custom(func(a: String, b: String) -> bool:
		return a < b if int(slot_of[a]) == int(slot_of[b]) else int(slot_of[a]) < int(slot_of[b]))
	return out


static func all() -> Array[RivalDef]:
	var out: Array[RivalDef] = []
	for id in ids():
		var rv: RivalDef = find(id)
		if rv != null:
			out.append(rv)
	return out


## Every part the rival can bring: the parts of its built levels (or the legacy RivalDef.part_ids), no repeats.
static func all_part_ids(rv: RivalDef) -> PackedStringArray:
	var out := PackedStringArray()
	if rv == null:
		return out
	var any: bool = false
	for n in range(1, rv.level_count() + 1):
		var lv: RivalLevelDef = level(String(rv.id), n)
		if lv != null and not lv.is_empty():
			any = true
			for id in lv.part_ids():
				if not id in out:
					out.append(id)
	return out if any else rv.part_ids


## The rival uses the folder layout (has its level files)? A single-level rival (T-380) only needs nivel_1.tres.
static func has_levels(id: String) -> bool:
	var rv: RivalDef = find(id)
	var count: int = rv.level_count() if rv != null else LEVELS
	for n in range(1, count + 1):
		if not ResourceLoader.exists(level_path(id, n)):
			return false
	return true
