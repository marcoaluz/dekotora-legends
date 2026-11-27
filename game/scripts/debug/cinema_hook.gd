class_name CinemaHook
extends RefCounted
## T-515: door of the CINEMA MODE (video recording: trailer, site clips). The cinema code lives in `scripts/cinema/`, which
## is NOT exported (exclude_filter of every preset in export_presets.cfg), and it only opens in a DEBUG build (editor or
## `godot --path game`), with `-- --cinema=ABS_PATH.json` (a shot of tools/cinema/shots/). Release builds never see it:
## OS.is_debug_build() is false and the scripts are not in the package. Nothing here imports a cinema class by name.

const CINEMA_MODE: bool = true                 # master switch (debug builds only, see above)
const DIR: String = "res://scripts/cinema/"


## The shot file of this run ("" = no cinema).
static func shot_path() -> String:
	if not CINEMA_MODE or not OS.is_debug_build():
		return ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--cinema="):
			return a.substr(9)
	return ""


## Creates the cinema controller `<kind>_cinema.gd` for `owner` (race scene, garage, menu) or null.
static func create(owner: Node, kind: String) -> Object:
	var path: String = shot_path()
	if path == "":
		return null
	var scr: String = DIR + kind + "_cinema.gd"
	if not ResourceLoader.exists(scr):
		push_warning("CINEMA: %s nao existe (build sem o modo cinema)" % scr)
		return null
	var o: Object = (load(scr) as GDScript).new()
	if not bool(o.call("setup", owner, path)):
		return null
	return o
