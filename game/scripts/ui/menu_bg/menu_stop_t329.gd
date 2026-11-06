class_name MenuStopT329
extends RefCounted
## T-329 (stage 2 of T-323): the BIG BUILDING in the background of the menu yard (IBuilding49 = the distribution centre
## of the fictional carrier 丸八運輸, the same one as the freight booth: lit window bands, wall lamps, the light-box
## sign on the roof) and the NEW GARAGE (the "Warehouse" shed of docs/Referencias/Menu - Objetos with its two roll-up
## doors as separate meshes and a lit workshop inside: lift, cabinets, tool board, shelves, chrome parts for sale).
## Built by blender/scripts/build_t329_menu.py; the .glb files carry no images (materials by surface name, the
## workshop inside reuses the T-323 materials). `-- --no-t329` = the T-323 menu (old box workshop, no building);
## `-- --no-t323` also turns this off (the old boxes everywhere).

const DIR := "res://assets/scenery/menu_t329/"
const TEX := "res://assets/textures/menu_t329/"
const BUILDING_GLB := DIR + "building.glb"
const GARAGE_GLB := DIR + "garage.glb"
const LAYOUT := DIR + "layout.json"
const NOTO := "res://assets/fonts/NotoSansJP.ttf"
## The building behind the freight booth (its window front turned to the yard, the sign over the truck) and the garage where the old workshop was
## (doors facing the yard, -X; local -Z = world -X with a 90 degree turn).
const BUILDING_AT := Vector3(-12.0, 0.0, 31.0)
const BUILDING_RY: float = -24.0
const GARAGE_AT := Vector3(23.9, 0.0, -33.4)
const GARAGE_RY: float = 90.0
const WIN_GLOW: float = 1.35
const DOOR_TRAVEL: float = 0.92          # the door rolls up into the drum above the opening


static func enabled() -> bool:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	if "--no-t329" in a or not MenuStopT323.enabled():
		return false
	return ResourceLoader.exists(BUILDING_GLB) and ResourceLoader.exists(GARAGE_GLB)


static func layout() -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(LAYOUT)) if FileAccess.file_exists(LAYOUT) else null
	return d as Dictionary if d is Dictionary else {}


## Adds the T-329 materials to the T-323 ones (`mats` from MenuStopT323.materials, also used by the workshop inside).
static func materials(q: int, mats: Dictionary) -> Dictionary:
	var m: Dictionary = mats.duplicate()
	var wh := StandardMaterial3D.new()
	wh.albedo_texture = load(TEX + "garage.png") as Texture2D
	wh.vertex_color_use_as_albedo = true
	wh.roughness = 0.62
	m["t329_wh"] = wh
	var b := StandardMaterial3D.new()
	b.albedo_texture = load(TEX + "building.png") as Texture2D
	b.albedo_color = Color(0.7, 0.72, 0.8)          # far away at night: a bit darker and bluer (the truck stays the star)
	b.roughness = 0.82
	m["t329_b49"] = b
	var w := StandardMaterial3D.new()
	w.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	w.albedo_texture = load(TEX + "windows.png") as Texture2D
	var g: float = WIN_GLOW if q >= 1 else 1.1
	w.albedo_color = Color(g, g, g)
	m["t329_win"] = w
	return m


## The distribution centre. Returns {"node", "sign": Label3D, "lights": [OmniLight3D]}.
static func building(parent: Node3D, q: int, mats: Dictionary) -> Dictionary:
	var lay: Dictionary = layout().get("building", {})
	var n: Node3D = MenuStopT323.instance(BUILDING_GLB, mats)
	n.name = "BuildingT329"
	n.position = BUILDING_AT
	n.rotation_degrees.y = BUILDING_RY
	parent.add_child(n)
	var s: Dictionary = lay.get("sign", {"w": 9.0, "h": 1.7, "x": -3.0, "y": 9.55, "z": -7.2})
	var sign := Label3D.new()                                  # the carrier's name, navy on the white acrylic (world)
	sign.text = "丸八運輸"
	sign.font = load(NOTO) as Font
	sign.font_size = 96
	sign.pixel_size = 0.0175
	sign.modulate = Color("#0e1f5c")
	sign.outline_size = 14                                     # thicker strokes: reads against the bright acrylic
	sign.outline_modulate = Color("#0e1f5c")
	sign.shaded = false
	sign.double_sided = false
	sign.position = Vector3(float(s["x"]), float(s["y"]) + float(s["h"]) * 0.5 + 0.25, float(s["z"]) - 0.26)
	sign.rotation_degrees.y = 180.0
	n.add_child(sign)
	var lights: Array[OmniLight3D] = []
	if q >= 1:                                                 # the wall lamps light the window front a little
		lights.append(MenuBackdrop.omni(n, Vector3(-2.0, 3.2, -12.0), MenuStopBuild.SODIUM, 2.0, 24.0))
	return {"node": n, "sign": sign, "lights": lights}


## The new garage. Returns {"node", "gates": [MeshInstance3D], "base_y": [float], "door_h", "inside": OmniLight3D,
## "sign": Label3D, "lamps": [Vector3 world] (puddle glints of the door lamps)}.
static func garage(parent: Node3D, q: int, mats: Dictionary) -> Dictionary:
	var lay: Dictionary = layout().get("garage", {})
	var n: Node3D = MenuStopT323.instance(GARAGE_GLB, mats)
	n.name = "GarageT329"
	n.position = GARAGE_AT
	n.rotation_degrees.y = GARAGE_RY
	parent.add_child(n)
	var gates: Array[MeshInstance3D] = []
	var base_y: Array[float] = []
	for mi in n.find_children("Gate_*", "MeshInstance3D", true, false):
		gates.append(mi)
		base_y.append((mi as MeshInstance3D).position.y)
	var inside: Array = lay.get("inside", [-9.7, 8.7, -7.6, 6.6, 5.18])
	var ceil_y: float = float(inside[4])
	var light: OmniLight3D = MenuBackdrop.omni(n, Vector3(-2.6, ceil_y - 0.9, 0.6), MenuStopBuild.WARM, 0.15, 15.0)
	light.set_meta("gain", inside_gain(q))                      # the scene: energy = (0.15 + 1.6 * door) * gain
	var lamp: OmniLight3D = MenuBackdrop.omni(n, Vector3(-2.6, 4.6, -9.6), MenuStopBuild.WARM, 0.6 if q >= 2 else 0.8, 9.0)
	lamp.name = "GarageDoorLamps"                              # the 2 door lamps (one light; the scene stays cheap)
	# sign box on the eave over the two doors: the gold brush 整備工場 (world sign, T-309) and the cyan neon tube
	var box: MeshInstance3D = MenuBackdrop.box(n, Vector3(7.4, 1.3, 0.3), Vector3(-1.9, 6.0, -8.05), Color(0.07, 0.06, 0.09))
	box.name = "GarageSignBox"
	MenuBackdrop.box(n, Vector3(17.6, 0.08, 0.08), Vector3(-0.55, 5.16, -8.32), MenuStopBuild.NEON_CYAN, 4.0)
	var sign: Label3D = MenuStopBuild.text_sign(n, "整備工場", Vector3(-1.9, 6.0, -8.24), MenuStopBuild.NEON_GOLD, 0.0105, 96, 180.0, true)
	var board := Label3D.new()                                  # the lit board on the back wall (safety first)
	board.text = "安全第一"
	board.font = load(NOTO) as Font
	board.font_size = 96
	board.pixel_size = 0.0048
	board.modulate = Color("#0f6b2e")
	board.shaded = false
	board.double_sided = false
	board.position = Vector3(0.97, 4.25, float(inside[3]) - 0.19)
	board.rotation_degrees.y = 180.0
	n.add_child(board)
	var lamps: Array[Vector3] = []
	var doors: Dictionary = lay.get("doors", {})
	for k in doors:
		var x: Array = (doors[k] as Dictionary)["x"]
		lamps.append(garage_point(Vector3((float(x[0]) + float(x[1])) * 0.5, 4.65, -8.1)))
	return {"node": n, "gates": gates, "base_y": base_y, "door_h": float(lay.get("door_h", 4.27)), "inside": light,
			"sign": sign, "lamps": lamps}


## Inside light gain: without the Ultra bounce light (SDFGI) the workshop needs more direct light to read.
static func inside_gain(q: int) -> float:
	return 1.0 if q >= 3 else (1.6 if q == 2 else 2.6)


## Rolls the doors up: k = 0 closed .. 1 open (smoothed by the scene). The door slides up and shrinks into the drum.
static func roll(g: Dictionary, k: float) -> void:
	var gates: Array = g["gates"]
	var h: float = float(g["door_h"])
	for i in gates.size():
		var mi: MeshInstance3D = gates[i]
		mi.position.y = float((g["base_y"] as Array)[i]) + k * h * DOOR_TRAVEL
		mi.scale.y = maxf(1.0 - k * DOOR_TRAVEL, 0.04)
		mi.visible = k < 0.995


## World position of a point of the garage (local coordinates).
static func garage_point(local: Vector3) -> Vector3:
	return GARAGE_AT + local.rotated(Vector3.UP, deg_to_rad(GARAGE_RY))


## World position of a point of the building (local coordinates).
static func building_point(local: Vector3) -> Vector3:
	return BUILDING_AT + local.rotated(Vector3.UP, deg_to_rad(BUILDING_RY))
