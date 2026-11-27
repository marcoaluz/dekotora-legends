extends Node
## T-515: CINEMA MODE of the main menu (truck stop 24 h). Created by CinemaHook from main_menu.gd (debug builds,
## `-- --cinema=ABS.json`). Events ("at" = seconds since the start mark):
##   {"at": s, "do": "focus", "id": "campaign|freight|garage|multiplayer|quick|shop|settings|diary"}   (the camera goes
##        to that place, like moving over the banner)
##   {"do": "horn"}   {"do": "train"}   {"do": "ui", "on": false}
## The menu shows the cinema profile (normal money/fame), never the test mode.

var shot: CinemaShot
var menu: Node
var home: Node                              # MenuHome, set by main_menu
var _t: float = -1.0
var _settle: float = 0.0
var _done: Dictionary = {}
var _ended: bool = false
var _quit_in: int = 0


func setup(owner: Node, path: String) -> bool:
	menu = owner
	shot = CinemaShot.load_file(path)
	if shot == null:
		return false
	name = "MenuCinema"
	CinemaProfile.apply(owner.get_node("/root/GameState"), shot)
	print("CINEMA shot=%s cena=menu duracao=%.1f s" % [shot.name, shot.duration_s])
	return true


func _process(delta: float) -> void:
	if _ended:
		_quit_in -= 1
		if _quit_in == 0:
			print("CINEMA_FRAMES process=%d" % Engine.get_process_frames())
			get_tree().quit()
		return
	if _t < 0.0:
		_settle += delta
		if _settle >= float(shot.get_value("settle_s", 2.0)):
			_t = 0.0
			print("CINEMA_MARK start=%d pre=0.000" % Engine.get_process_frames())
		return
	_t += delta
	for i in shot.events.size():
		var e: Dictionary = shot.events[i]
		if not _done.has(i) and _t >= float(e.get("at", 0.0)):
			_done[i] = true
			_do(e)
	if _t >= shot.duration_s:
		_ended = true
		_quit_in = 3
		print("CINEMA_MARK end=%d" % Engine.get_process_frames())


func _do(e: Dictionary) -> void:
	var kind: String = String(e.get("do", ""))
	var stage: Node = menu.get("stage")
	print("CINEMA t=%.2f %s %s" % [_t, kind, str(e.get("id", ""))])
	match kind:
		"focus":
			if home != null:
				var b: Control = home.call("banner", String(e.get("id", "campaign")))
				if b != null:
					if b.has_focus():
						b.emit_signal("spotlight", b.get("id"))
					else:
						b.grab_focus()
		"horn":
			stage.call("honk")
		"train":
			if stage.has_method("send_train"):
				stage.call("send_train")
		"ui":
			for c in menu.get_children():
				if c is CanvasLayer:
					(c as CanvasLayer).visible = bool(e.get("on", true))
