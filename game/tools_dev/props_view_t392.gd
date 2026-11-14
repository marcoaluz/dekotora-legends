extends Node3D
## T-392: prints and cost of the workshop props, without the garage/menu interface.
## Scene: res://scenes/tools/props_view_t392.tscn (needs a window). Test profile only (never writes the player's profile).
##   -- --place=garage|office  --views=a,b,c  --out=DIR  [--day] [--quality=N] [--no-props] [--measure]
## Views (garage): geral, bancada, relogio, leste, padrao. Views (office): mesa (the real Campaign framing), relogio, mapa.
## --measure prints one line per view: PROPS_T392 place= view= q= props= draws= prims= objs= decor_tris= decor_nodes=

const GARAGE_VIEWS: Dictionary = {
	"geral": [Vector3(4.0, 7.5, 7.0), Vector3(-7.5, 0.8, -7.0)],
	"bancada": [Vector3(-6.2, 2.3, -1.6), Vector3(-12.3, 1.15, -6.4)],
	"relogio": [Vector3(-10.9, 2.0, -3.3), Vector3(-12.45, 1.95, -3.95)],
	"leste": [Vector3(6.5, 2.4, -9.5), Vector3(11.6, 0.5, -14.2)],
}
const OFFICE_VIEWS: Dictionary = {   # store-front local space (camera, target)
	"relogio": [Vector3(1.6, 1.9, -3.4), Vector3(0.3, 2.07, -4.0)],
	"mapa": [Vector3(2.4, 1.6, -5.0), Vector3(0.1, 1.55, -5.85)],
}

var place: String = "garage"
var views: Array[String] = []
var out_dir: String = ""
var measure: bool = false
var day: bool = false
var stage: Node3D
var cam: Camera3D


func _ready() -> void:
	var gs: Node = get_node("/root/GameState")
	gs.save_path = "user://demo_profile_t392.json"
	gs.new_profile()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--place="):
			place = a.substr(8)
		elif a.begins_with("--views="):
			views.assign(a.substr(8).split(","))
		elif a.begins_with("--out="):
			out_dir = a.substr(6)
		elif a == "--measure":
			measure = true
		elif a == "--day":
			day = true
	if views.is_empty():
		views.assign(GARAGE_VIEWS.keys() if place == "garage" else ["mesa", "relogio", "mapa"])
	if place == "garage":
		var g := GarageStage.new()
		stage = g
		add_child(g)
		if day:
			g.set_daytime(true)
		cam = g.cam
	else:
		var s: MenuBackdrop = MenuBackdrop.create("a")
		stage = s
		add_child(s)
		cam = s.cam
	_run.call_deferred()


func _wait(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _decor() -> PropDecor:
	if stage is GarageStage:
		return (stage as GarageStage).decor
	if stage is MenuBgTruckStop:
		return (stage as MenuBgTruckStop).office
	return null


func _run() -> void:
	await _wait(30)
	for v in views:
		_aim(v)
		await _wait(12)
		var tag: String = "%s_%s_%s" % [place, v, "dia" if day else "noite"]
		if measure:
			var d: PropDecor = _decor()
			var c: Dictionary = d.cost() if d != null else {"tris": 0, "draws": 0}
			print("PROPS_T392 place=%s view=%s q=%d props=%s draws=%d prims=%d objs=%d decor_tris=%d decor_nodes=%d" % [place, v,
					int(get_node("/root/Settings").quality), "off" if d == null else "on",
					int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
					int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
					int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)), int(c["tris"]), int(c["draws"])])
		if out_dir != "":
			var img: Image = get_viewport().get_texture().get_image()
			var path: String = out_dir.path_join(tag + ".png")
			img.save_png(path)
			print("CAPTURA: ", path)
	get_tree().quit()


func _aim(v: String) -> void:
	if place == "garage":
		var g: GarageStage = stage
		if v == "padrao":
			g.set_process(true)
			g.focus_default()
			return
		g.set_process(false)
		var p: Array = GARAGE_VIEWS.get(v, GARAGE_VIEWS["geral"])
		cam.global_position = p[0]
		cam.look_at(p[1], Vector3.UP)
		return
	var s: MenuBgTruckStop = stage
	if v == "mesa":
		s.set_process(true)
		s.focus_spot("campaign")
		for i in 3:
			s._place_camera(1.0)
		s.set_process(false)
		return
	s.set_process(false)
	var shop: Node3D = s.shop["node"]
	var o: Array = OFFICE_VIEWS.get(v, OFFICE_VIEWS["relogio"])
	cam.global_position = shop.to_global(o[0])
	cam.look_at(shop.to_global(o[1]), Vector3.UP)
