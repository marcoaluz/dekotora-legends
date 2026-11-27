extends Node
## T-515: CINEMA MODE of the garage (clip "montando um caminhão"). Created by CinemaHook from garage_screen.gd (debug
## builds, `-- --cinema=ABS.json`). The shot's "events" call the SAME functions the garage buttons call (no mouse):
##   {"at": s, "do": "tab", "tab": "model|parts|mech|repair", "sub": "..."}   {"do": "sub", "sub": "body|cab|paint|..."}
##   {"do": "cab", "id": "flat_wide"}  {"do": "body", "id": "base"}  {"do": "paint", "part": "body|cab", "hex": "#ff2e88"}
##   {"do": "slot", "slot": "visor"}  {"do": "preview", "id": "visor_chrome_v"}  {"do": "buy", "id": "visor_chrome_v"}
##   {"do": "view", "view": "front|side|rear|roof|default"}  {"do": "night", "on": true}  {"do": "ui", "on": false}
##   {"do": "spin", "speed": 14}   (camera turning around the truck, degrees per second; 0 = stop)
##   {"do": "zoom", "z": 0.9}  {"do": "wheels"} (wheels turning)
## Times = seconds since the start mark (the garage built and settled "settle_s", default 1 s).

var shot: CinemaShot
var screen: Node
var _t: float = -1.0
var _settle: float = 0.0
var _done: Dictionary = {}
var _spin: float = 0.0
var _ended: bool = false
var _quit_in: int = 0


func setup(owner: Node, path: String) -> bool:
	screen = owner
	shot = CinemaShot.load_file(path)
	if shot == null:
		return false
	name = "GarageCinema"
	CinemaProfile.apply(owner.get_node("/root/GameState"), shot)
	print("CINEMA shot=%s cena=garagem duracao=%.1f s" % [shot.name, shot.duration_s])
	return true


func _process(delta: float) -> void:
	if _ended:
		_quit_in -= 1
		if _quit_in == 0:
			print("CINEMA_FRAMES process=%d" % Engine.get_process_frames())
			get_tree().quit()
		return
	if _t < 0.0:
		if bool(screen.call("is_building")):
			return
		_settle += delta
		if _settle >= float(shot.get_value("settle_s", 1.0)):
			_t = 0.0
			print("CINEMA_MARK start=%d pre=0.000" % Engine.get_process_frames())
		return
	_t += delta
	for i in shot.events.size():
		var e: Dictionary = shot.events[i]
		if not _done.has(i) and _t >= float(e.get("at", 0.0)):
			_done[i] = true
			_do(e)
	var stage: Node = screen.get("stage")
	if _spin != 0.0 and stage != null:
		stage.set("_az_vel", _spin)
		stage.set("_seek", false)
	if bool(shot.get_value("quiet_mechanic", true)):
		var talk: Node = screen.get("_talk") as Node
		if talk != null and talk is CanvasItem:
			(talk as CanvasItem).visible = false
	if _t >= shot.duration_s:
		_ended = true
		_quit_in = 3
		print("CINEMA_MARK end=%d" % Engine.get_process_frames())


func _do(e: Dictionary) -> void:
	var kind: String = String(e.get("do", ""))
	var stage: Node = screen.get("stage")
	var gs: Node = screen.get("gs")
	print("CINEMA t=%.2f %s %s" % [_t, kind, str(e.get("id", e.get("sub", e.get("slot", e.get("view", "")))))])
	match kind:
		"tab":
			screen.call("set_tab", String(e.get("tab", "model")))
			if e.has("sub"):
				screen.call("_set_sub", String(e["sub"]))
		"sub":
			screen.call("_set_sub", String(e.get("sub", "")))
		"cab":
			screen.call("pick_cab", String(e.get("id", "chata")))
		"body":
			screen.call("pick_body", String(e.get("id", "base")))
		"paint":
			var shop: Object = screen.get("shop")
			var part: String = String(e.get("part", "body"))
			shop.set("paint_part", part)
			gs.call("set_paint", part, String(e.get("hex", "#ff2e88")))
		"slot":
			screen.call("_pick_slot", String(e.get("slot", "")), true)
		"preview":
			screen.call("_select", String(e.get("id", "")))
		"buy":
			screen.call("buy_install", String(e.get("id", "")))
		"view":
			stage.call("focus_view", String(e.get("view", "default")))
		"night":
			var ui: Dictionary = screen.get("_ui")
			(ui["day"] as BaseButton).button_pressed = bool(e.get("on", true))
		"ui":
			for c in screen.get_children():
				if c is CanvasLayer:
					(c as CanvasLayer).visible = bool(e.get("on", true))
		"spin":
			_spin = float(e.get("speed", 12.0))
			if _spin == 0.0 and stage != null:
				stage.set("_az_vel", 0.0)
		"zoom":
			stage.call("set_zoom", float(e.get("z", 1.0)))
		"wheels":
			stage.call("toggle_wheel_spin")
		"truck":                               # T-515 fotos: troca o caminhao da garagem por um nivel de rival
			CinemaPhoto.show_truck(screen, String(e.get("id", "")))
		"cam":
			CinemaPhoto.place_camera(stage, e)
		"frame":                               # camera propria da foto (mesma lente para todos)
			CinemaPhoto.frame_camera(stage, e)
		"photo":
			CinemaPhoto.save(get_viewport(), String(e.get("file", "")))
		"check":                               # pre-checagem do caminhao que esta na garagem (linha CHECK_T515 em JSON)
			print("CHECK_T515 ", JSON.stringify(CinemaPhoto.check(screen, String(e.get("id", "")))))

