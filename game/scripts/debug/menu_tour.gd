class_name MenuTour
extends Node
## T-300 (debug only): drives the main menu for screenshots and the camera video. `-- --menu-tour=DIR` focuses each
## banner in turn (ids from `--tour-ids=a,b,c`, default = all) and saves a frame every `--tour-every=S` seconds to
## DIR/<id>_<n>.png, plus the still `DIR/<id>.png` when the camera has settled. With `--write-movie` (Godot Movie
## Maker) the same run becomes the video. Created by main_menu only when the argument is present.

const SETTLE_S: float = 3.2
const IDS: Array[String] = ["campaign", "freight", "garage", "multiplayer", "quick", "shop", "settings", "diary", "quit"]   # T-494: shop

var home: MenuHome
var dir: String = ""
var every: float = 0.25
var ids: Array[String] = []
var frames: bool = true
var _i: int = -1
var _t: float = 0.0
var _shot_t: float = 0.0
var _n: int = 0


static func wanted() -> bool:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--menu-tour="):
			return true
	return false


func _ready() -> void:
	ids = IDS.duplicate()
	if GameEdition.is_demo():                       # T-571: the demo menu has no multiplayer banner
		ids.erase("multiplayer")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--menu-tour="):
			dir = a.substr(12)
		elif a.begins_with("--tour-every="):
			every = float(a.substr(13))
		elif a.begins_with("--tour-ids="):
			ids.clear()
			for s in a.substr(11).split(","):
				ids.append(String(s))
		elif a == "--tour-no-frames":
			frames = false
	DirAccess.make_dir_recursive_absolute(dir)


func _process(delta: float) -> void:
	if home == null or not is_instance_valid(home):
		return
	_t += delta
	if _i < 0:
		if _t > 2.5:
			_save("%s/parado.png" % dir)               # the menu at rest (truck in the shop window)
			_next()
		return
	_shot_t += delta
	if frames and _shot_t >= every and _t < SETTLE_S:
		_shot_t = 0.0
		_save("%s/%s_%02d.png" % [dir, ids[_i], _n])
		_n += 1
	if _t >= SETTLE_S:
		_save("%s/%s.png" % [dir, ids[_i]])
		_next()


func _next() -> void:
	_i += 1
	_t = 0.0
	_n = 0
	_shot_t = every
	if _i >= ids.size():
		print("MENU_TOUR: fim ", dir)
		get_tree().quit()
		return
	var b: MenuBanner = home.banner(ids[_i])
	if b != null:
		if b.has_focus():
			b.spotlight.emit(b.id)                # already focused (the first banner): move the camera anyway
		else:
			b.grab_focus()


func _save(path: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
