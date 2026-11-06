class_name RivalStore
extends RefCounted
## T-314 (editor only): writes the rivals (data/rivals/<id>/rival.tres + nivel_N.tres) right after every change (salvar
## automatico), keeps the undo/redo history of the session (whole rival before/after, RivalJson) and the daily backup
## (user://backups/rivais_AAAA-MM-DD/<id>.json, one folder per day, never deleted). Running from the project, res:// is
## the project folder (the files go to Git); an exported "creator" build cannot write res:// (export the JSON instead).

const MAX_HISTORY: int = 200
const NEW_PREFIX := "rival_"

static var history: Array = []                 # [{"id", "before": Dictionary|null, "after": Dictionary|null}]
static var future: Array = []
static var backup_root: String = "user://backups/"


static func valid_id(id: String) -> bool:
	if id.length() < 3 or id.length() > 40:
		return false
	for ch in id:
		if not ((ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9") or ch == "_"):
			return false
	return true


## res:// can be written here (running from the project)?
static func writable() -> bool:
	return not RivalCatalog.root.begins_with("res://") or OS.has_feature("editor")


static func _dir_of(id: String) -> String:
	return RivalCatalog.root + id + "/"


static func _save(res: Resource, path: String) -> int:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	res.take_over_path(path)                   # the load() cache returns this object from now on
	return ResourceSaver.save(res, path)


static func save_rival(rv: RivalDef) -> int:
	if rv == null or not valid_id(String(rv.id)):
		return ERR_INVALID_PARAMETER
	var err: int = _save(rv, RivalCatalog.def_path(String(rv.id)))
	var legacy: String = RivalCatalog.legacy_path(String(rv.id))   # a loose file of before T-314 would be read first nowhere,
	if err == OK and FileAccess.file_exists(legacy):                   # but would show twice in tools: the folder wins
		DirAccess.remove_absolute(ProjectSettings.globalize_path(legacy))
	return err


static func save_level(id: String, lv: RivalLevelDef) -> int:
	if lv == null or lv.level < 1 or lv.level > RivalCatalog.LEVELS:
		return ERR_INVALID_PARAMETER
	return _save(lv, RivalCatalog.level_path(id, lv.level))


## Next free id like "rival_07" (or `base`, `base_2`...).
static func free_id(base: String = "") -> String:
	if base != "" and valid_id(base) and not RivalCatalog.exists(base):
		return base
	var stem: String = base if base != "" and valid_id(base) else NEW_PREFIX.trim_suffix("_")
	for k in range(2 if base != "" else 1, 1000):
		var id: String = "%s_%02d" % [stem, k]
		if not RivalCatalog.exists(id):
			return id
	return ""


## First free position of the list (1..MAX_RIVALS; 0 = full).
static func free_slot() -> int:
	var used: Dictionary = {}
	for rv in RivalCatalog.all():
		used[rv.slot] = true
	for k in range(1, RivalCatalog.MAX_RIVALS + 1):
		if not used.has(k):
			return k
	return 0


## New rival (sheet + 3 empty levels) at position `slot`. Returns the id ("" = list full / error).
static func create(display_name: String, slot: int = 0) -> String:
	if RivalCatalog.ids().size() >= RivalCatalog.MAX_RIVALS:
		return ""
	var id: String = free_id()
	var rv := RivalDef.new()
	rv.id = StringName(id)
	rv.display_name = display_name
	rv.slot = slot if slot > 0 else free_slot()
	rv.crest = display_name.substr(0, 1).to_upper() if display_name != "" else "R"
	var before: Variant = null
	if save_rival(rv) != OK:
		return ""
	for n in range(1, RivalCatalog.LEVELS + 1):
		var lv := RivalLevelDef.new()
		lv.level = n
		save_level(id, lv)
	commit(id, before)
	return id


## Copy of a rival with a new id (next free position). Returns the new id.
static func duplicate_rival(src: String) -> String:
	if RivalCatalog.ids().size() >= RivalCatalog.MAX_RIVALS:
		return ""
	var d: Variant = RivalJson.to_dict(src)
	if d == null:
		return ""
	var id: String = free_id(src)
	var dd: Dictionary = d
	(dd["rival"] as Dictionary)["slot"] = free_slot()
	(dd["rival"] as Dictionary)["display_name"] = String((dd["rival"] as Dictionary).get("display_name", "")) + " 2"
	if RivalJson.write(dd, id) == "":
		return ""
	commit(id, null)
	return id


## Removes the folder of the rival (the undo history keeps a copy; the daily backup too).
static func delete_rival(id: String) -> bool:
	var before: Variant = RivalJson.to_dict(id)
	if before == null:
		return false
	_remove_files(id)
	commit(id, before)
	return true


static func _remove_files(id: String) -> void:
	var dir: String = ProjectSettings.globalize_path(_dir_of(id))
	for f in DirAccess.get_files_at(_dir_of(id)):
		_forget(_dir_of(id) + f.trim_suffix(".remap"))   # (exported build: name.tres.remap; the cache uses name.tres)
		DirAccess.remove_absolute(dir + f)
	_forget(RivalCatalog.legacy_path(id))
	DirAccess.remove_absolute(dir)
	var legacy: String = ProjectSettings.globalize_path(RivalCatalog.legacy_path(id))
	if FileAccess.file_exists(RivalCatalog.legacy_path(id)):
		DirAccess.remove_absolute(legacy)


## Takes a deleted file out of the load() cache (ResourceLoader.exists() says true while it is cached).
static func _forget(path: String) -> void:
	if ResourceLoader.has_cached(path):
		var r: Resource = ResourceLoader.get_cached_ref(path)
		if r != null:
			r.resource_path = ""


## Puts the rival back to a snapshot (null = it did not exist).
static func restore(id: String, d: Variant) -> void:
	if d == null:
		_remove_files(id)
	else:
		RivalJson.write(d as Dictionary, id)


## Snapshot of the rival now (call BEFORE a change, then commit(id, before) after it).
static func snapshot(id: String) -> Variant:
	return RivalJson.to_dict(id)


## Records a change already written to disk. Nothing recorded when nothing changed.
static func commit(id: String, before: Variant) -> void:
	var after: Variant = RivalJson.to_dict(id)
	if JSON.stringify(before, "", true) == JSON.stringify(after, "", true):
		return
	history.append({"id": id, "before": before, "after": after})
	if history.size() > MAX_HISTORY:
		history.pop_front()
	future.clear()


## Undo the last change; returns the id it touched ("" = nothing to undo).
static func undo() -> String:
	if history.is_empty():
		return ""
	var e: Dictionary = history.pop_back()
	restore(String(e["id"]), e["before"])
	future.append(e)
	return String(e["id"])


static func redo() -> String:
	if future.is_empty():
		return ""
	var e: Dictionary = future.pop_back()
	restore(String(e["id"]), e["after"])
	history.append(e)
	return String(e["id"])


static func clear_history() -> void:
	history.clear()
	future.clear()


## Once a day: a JSON of every rival in user://backups/rivais_<date>/. Returns the folder made ("" = already today).
static func daily_backup(date: String = Time.get_date_string_from_system()) -> String:
	var dir: String = backup_root + "rivais_" + date + "/"
	if DirAccess.dir_exists_absolute(dir):
		return ""
	DirAccess.make_dir_recursive_absolute(dir)
	for id in RivalCatalog.ids():
		RivalJson.export_file(id, dir + id + ".json")
	return dir
