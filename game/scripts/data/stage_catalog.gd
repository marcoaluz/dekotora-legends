class_name StageCatalog
extends RefCounted
## T-370: where the stages live (data/stages/<id>.tres, StageDef). Pure (no scene tree). Exported builds: "<name>.tres.remap".

const DIR := "res://data/stages/"

## Root folder (tests point it to user://; the game never changes it).
static var root: String = DIR


static func path_of(id: String) -> String:
	return root + IdAliases.stage(id) + ".tres"                # T-380: an old id (ch1_boss_*) finds the new stage


static func exists(id: String) -> bool:
	return id != "" and ResourceLoader.exists(path_of(id))


static func find(id: String) -> StageDef:
	return load(path_of(id)) as StageDef if exists(id) else null


## Ids in play order (chapter, order, id).
static func ids() -> Array[String]:
	var out: Array[String] = []
	var d: DirAccess = DirAccess.open(root)
	if d == null:
		return out
	for f in DirAccess.get_files_at(root):
		var name: String = f.trim_suffix(".remap")
		if name.ends_with(".tres"):
			out.append(name.get_basename())
	out.sort_custom(func(a: String, b: String) -> bool:
		var sa: StageDef = find(a)
		var sb: StageDef = find(b)
		var ka: int = (sa.chapter * 1000 + sa.order) if sa != null else 999999
		var kb: int = (sb.chapter * 1000 + sb.order) if sb != null else 999999
		return a < b if ka == kb else ka < kb)
	return out


static func all() -> Array[StageDef]:
	var out: Array[StageDef] = []
	for id in ids():
		var s: StageDef = find(id)
		if s != null:
			out.append(s)
	return out


static func save(s: StageDef) -> int:
	var err: int = ResourceSaver.save(s, path_of(String(s.id)))
	if err == OK:
		s.take_over_path(path_of(String(s.id)))
	return err
