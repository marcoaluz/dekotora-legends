extends SceneTree
## T-427: folha das placas da Meshy com a face desenhada pelo Godot (MeshyPropFaces), vistas de frente, e do outdoor.
## Precisa de janela: godot --path game --rendering-method gl_compatibility --resolution 1600x700 \
##   -s res://tools_dev/sheet_meshy_faces_t427.gd -- --out=ABS.png [--night]

const SPECS: Array = [
	["sign_round_t420", {"face": "atlas", "atlas": "spd_50"}],
	["sign_diamond_t420", {"face": "text", "lines": ["工事", "中"]}],
	["sign_stop_t420", {}],
	["sign_blue_guide_t420", {"face": "guide"}],
	["sign_green_arm_t420", {"face": "green"}],
	["sign_message_t420", {"face": "msg", "lines": ["この先 渋滞", "2km"]}],
	["billboard_t420", {}],
]
var _out: String = ""
var _frames: int = 0


func _initialize() -> void:
	var night: bool = false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			_out = a.substr(6)
		night = night or a == "--night"
	var world := Node3D.new()
	root.add_child(world)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.05, 0.06, 0.1) if night else Color(0.55, 0.7, 0.9)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.25, 0.27, 0.35) if night else Color(0.75, 0.78, 0.85)
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(deg_to_rad(-35.0), deg_to_rad(20.0), 0.0)
	sun.light_energy = 0.15 if night else 1.0
	world.add_child(sun)
	var items: Array = []
	var x: float = 0.0
	for s in SPECS:
		var id: String = String(s[0])
		var sc: float = MeshyPropThemes.GUIDE_SCALE if id == "sign_blue_guide_t420" else 1.0
		var w: float = MeshyPropCatalog.size(id).x * sc
		x += w * 0.5
		var xf := Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3.ONE * sc), Vector3(x, 0.0, 0.0))
		x += w * 0.5 + 0.8
		var mi := MeshInstance3D.new()
		mi.mesh = MeshyPropCatalog.mesh(id)
		mi.transform = xf
		world.add_child(mi)
		items.append({"id": id, "xf": xf, "z": 1000.0, "tier": 0, "face": s[1]})
	var faces := MeshyPropFaces.new()
	faces.root = world
	faces.tod = TimeOfDay.by_id(&"night" if night else &"day")
	faces.quality = 2
	faces.places = PackedStringArray(["Yokohama", "Fujisawa", "Chigasaki", "Odawara", "Atami"])
	faces.length_m = 6000.0
	faces.build(items)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = maxf(7.0, x * 0.45)
	cam.position = Vector3(x * 0.5, 3.0, 20.0)
	world.add_child(cam)
	cam.current = true


func _process(_dt: float) -> bool:
	_frames += 1
	if _frames == 8:
		var img: Image = root.get_viewport().get_texture().get_image()
		if _out != "":
			img.save_png(_out)
			print("FOLHA_T427 ", _out)
		return true
	return false
