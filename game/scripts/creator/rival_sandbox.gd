class_name RivalSandbox
extends RefCounted
## T-314 (editor only): the garage edits a rival level as if it were the player's truck. The GameState autoload gets a
## SANDBOX profile (RivalLevelDef.to_profile with every part, engine and body owned, endless money/Fame): the garage
## code (encaixes, previa, cores, deque de 2 niveis, adesivos) works unchanged. While active:
##   - the profile is saved to user://creator/sandbox_profile.json, NEVER over the player's profile.json;
##   - `_mute_actions` is on: nothing goes to the network (the editor is offline only);
##   - every change is captured back into the level (RivalGarage) and written to data/rivals/<id>/nivel_<n>.tres.
## leave() puts the player's profile, path and flags back exactly as they were.

const SANDBOX_PATH := "user://creator/sandbox_profile.json"

static var _saved: Dictionary = {}
static var rival_id: String = ""
static var level_n: int = 0


static func active() -> bool:
	return not _saved.is_empty()


## The player's real profile (also while the sandbox is on).
static func real_profile(gs: Node) -> Dictionary:
	return _saved["profile"] as Dictionary if active() else gs.profile


static func enter(gs: Node, id: String, n: int) -> void:
	PartUnlocks.enter_editor()                         # T-382: os tetos raros so aparecem aqui
	if not active():
		_saved = {"profile": gs.profile, "path": gs.save_path, "mute": gs._mute_actions}
		DirAccess.make_dir_recursive_absolute(SANDBOX_PATH.get_base_dir())
		gs.save_path = SANDBOX_PATH
		gs._mute_actions = true
	load_level(gs, id, n)


## Puts level `n` of rival `id` in the sandbox (empty level = the factory truck with the 2 basic bumpers).
static func load_level(gs: Node, id: String, n: int) -> void:
	rival_id = id
	level_n = n
	gs.profile = sandbox_profile(gs, RivalCatalog.level(id, n), n)


static func sandbox_profile(gs: Node, lv: RivalLevelDef, n: int) -> Dictionary:
	var src: RivalLevelDef = lv
	if src == null or src.is_empty():
		src = RivalLevelDef.new()
		src.level = n
		src.body = "base"
		src.cab = CabCatalog.DEFAULT
		for id in gs.DEFAULT_PARTS:
			var d: PartDef = gs.part(id)
			if d != null:
				src.installed[String(d.slot)] = id
	var all: Array = []
	for d in gs.all_parts():
		all.append(String(d.id))
	for id in src.part_ids():                      # (a part of the level that left the shop still shows)
		if not id in all:
			all.append(id)
	return src.to_profile(all)


## The level as it is in the sandbox now (not saved).
static func capture(gs: Node) -> RivalLevelDef:
	var old: RivalLevelDef = RivalCatalog.level(rival_id, level_n)
	var lv := RivalLevelDef.new()
	lv.level = level_n
	lv.capture_from(gs.profile, old == null or old.is_empty() or not old.custom_mech())
	return lv


static func leave(gs: Node) -> void:
	if not active():
		return
	gs.profile = _saved["profile"]
	gs.save_path = String(_saved["path"])
	gs._mute_actions = bool(_saved["mute"])
	_saved = {}
	PartUnlocks.leave_editor()
	rival_id = ""
	level_n = 0
