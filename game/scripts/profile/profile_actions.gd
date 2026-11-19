class_name ProfileActions
extends RefCounted
## T-485: what the Profile buttons do, outside the screen (tests call it with fakes).
##  - rename(gs, raw, settings, account): NameRules (length, letters, swear words of data/account/name_filter.json) +
##    NameChange (first free, cost only behind the switch) -> Settings.player_name, Net.player_name and, with the account
##    on, the account server (Account.rename keeps its 30-day rule). {ok, why, cost}; why = a NameRules code, "same"
##    or "no_coins".
##  - pick_photo(done): the system's own file picker (DisplayServer native dialog: Windows/Android/...), then
##    AvatarPhoto.import_file. done.call({ok, error}); error "no_picker" = the system has no native picker (stub).


static func rename(gs: Object, raw: String, settings: Object, account: Object = null) -> Dictionary:
	var why: String = NameRules.check(raw)
	if why != "":
		return {"ok": false, "why": why, "cost": 0}
	var clean: String = NameRules.clean(raw)
	var cur: String = String(settings.get("player_name")) if settings != null else ""
	if clean == cur:
		return {"ok": false, "why": "same", "cost": 0}
	var paid: Dictionary = NameChange.pay(gs.get("profile"))
	if not bool(paid["ok"]):
		return {"ok": false, "why": String(paid["reason"]), "cost": int(paid["cost"])}
	if settings != null:
		settings.set("player_name", clean)
		if settings.has_method("save_settings"):
			settings.call("save_settings")
	if account != null and account.has_method("rename"):
		account.call("rename", clean)                  # account server (pending rename); "" = ok
	var net: Node = _auto("Net")
	if net != null and account != null:              # (not in tests: they pass no account)
		net.set("player_name", clean)
	if gs.has_method("save_profile"):
		gs.call("save_profile")
	if gs.has_signal("profile_changed"):
		gs.emit_signal("profile_changed")
	return {"ok": true, "why": "", "cost": int(paid["cost"])}


## True when this system offers a native file picker the game can open.
static func has_picker() -> bool:
	return DisplayServer.get_name() != "headless" and DisplayServer.has_feature(DisplayServer.FEATURE_NATIVE_DIALOG_FILE)


## Opens the system picker (images); the chosen file becomes the 256 px photo. `done` gets {ok, error}.
static func pick_photo(title: String, done: Callable) -> void:
	if not has_picker():
		done.call({"ok": false, "error": "no_picker"})
		return
	var start: String = OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	var filters := PackedStringArray(["*.png, *.jpg, *.jpeg, *.webp ; " + Tr.t("profile.photo.filter")])
	var err: int = DisplayServer.file_dialog_show(title, start, "", false, DisplayServer.FILE_DIALOG_MODE_OPEN_FILE, filters,
		func(status: bool, paths: PackedStringArray, _filter: int) -> void:
			if not status or paths.is_empty():
				done.call({"ok": false, "error": "cancel"})
				return
			done.call(AvatarPhoto.import_file(paths[0])))
	if err != OK:
		done.call({"ok": false, "error": "no_picker"})


static func _auto(n: String) -> Node:
	var loop: SceneTree = Engine.get_main_loop() as SceneTree
	return loop.root.get_node_or_null(n) if loop != null else null
