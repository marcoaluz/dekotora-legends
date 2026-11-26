class_name CharacterRegistry
extends RefCounted
## T-370 (23A): where the characters live (data/characters/<id>.tres, CharacterDef). Pure (no scene tree): the game, the
## editor and the tests read characters through here. Exported builds: the files are "<name>.tres.remap".

const DIR := "res://data/characters/"

## Root folder (tests point it to user://; the game never changes it).
static var root: String = DIR


static func path_of(id: String) -> String:
	return root + IdAliases.character(id) + ".tres"            # T-380: an old id (ryu, gen...) finds the renamed character


static func exists(id: String) -> bool:
	return id != "" and ResourceLoader.exists(path_of(id))


static func find(id: String) -> CharacterDef:
	return load(path_of(id)) as CharacterDef if exists(id) else null


## Ids of every character, bosses first (by id), then the others.
static func ids() -> Array[String]:
	var out: Array[String] = []
	var d: DirAccess = DirAccess.open(root)
	if d == null:
		return out
	for f in DirAccess.get_files_at(root):
		var name: String = f.trim_suffix(".remap")
		if name.ends_with(".tres"):
			out.append(name.get_basename())
	var rank: Dictionary = {&"boss": 0, &"rival": 1, &"mentor": 2, &"protagonist": 3, &"npc": 4}
	out.sort_custom(func(a: String, b: String) -> bool:
		var ca: CharacterDef = find(a)
		var cb: CharacterDef = find(b)
		var ra: int = int(rank.get(ca.role if ca != null else &"npc", 9))
		var rb: int = int(rank.get(cb.role if cb != null else &"npc", 9))
		return a < b if ra == rb else ra < rb)
	return out


static func all() -> Array[CharacterDef]:
	var out: Array[CharacterDef] = []
	for id in ids():
		var c: CharacterDef = find(id)
		if c != null:
			out.append(c)
	return out


## Characters that can race (have a rival): the choices of a stage. `boss_only` = only the bosses.
static func racers(boss_only: bool = false) -> Array[CharacterDef]:
	var out: Array[CharacterDef] = []
	for c in all():
		if c.races() and (not boss_only or c.is_boss()):
			out.append(c)
	return out


## The character that races as `rival_id` (null if none).
static func of_rival(rival_id: String) -> CharacterDef:
	for c in all():
		if c.rival_id == rival_id:
			return c
	return null


static func rival_of(id: String, where: String = "") -> RivalDef:
	var c: CharacterDef = find(id)
	return c.rival(where) if c != null else null


## Portrait texture path of the character ("" = drawn driver / none), expression optional.
static func portrait_of(id: String, expr: String = "") -> String:
	var c: CharacterDef = find(id)
	if c == null or c.portrait == "":
		return ""
	if expr != "":
		var p: String = c.portrait.replace(".png", "_%s.png" % expr)
		if ResourceLoader.exists(p):
			return p
	return c.portrait if ResourceLoader.exists(c.portrait) else ""


static func save(c: CharacterDef) -> int:
	return ResourceSaver.save(c, path_of(String(c.id)))
