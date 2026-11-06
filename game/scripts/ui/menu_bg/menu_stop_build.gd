class_name MenuStopBuild
extends RefCounted
## T-300: the pieces of the truck-stop yard behind the main menu (MenuBgTruckStop), all simple boxes, text and two
## small shaders (no new models): the drive-in store with the terrace table and its route map (Campaign), the freight
## counter with pallets (Freight), the workshop with a roll-up door (Garage), the elevated expressway with traffic,
## the elevated railway, the skyline and the sodium lamps. Each builder returns the nodes the scene animates.
## Layout (m): player truck rear at z = 0, front towards -Z; store on the left (-X), workshop front-right, freight
## office back-left, the yard with the parked rivals back-right, expressway at z = 48 and railway at z = 62.

const SODIUM := Color("#ffb060")
const WARM := Color("#fff1d6")
const NEON_PINK := Color("#ff2e88")
const NEON_CYAN := Color("#21e6ff")
const NEON_GOLD := Color("#f5cc5a")
const NEON_RED := Color("#ff3b30")
const STORE_X: float = -13.0
const WORKSHOP_X: float = 16.0
const DOOR_Z: float = -34.0
const DOOR_W: float = 6.0
const DOOR_H: float = 5.0
const OFFICE_Z: float = 15.0
const HIGHWAY_Z: float = 48.0
const RAIL_Z: float = 62.0
const MAP_SHADER := """
shader_type spatial;
render_mode unshaded;
uniform float glow = 0.55;
varying vec2 uvp;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float seg(vec2 p, vec2 a, vec2 b) { vec2 pa = p - a, ba = b - a; float t = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0); return length(pa - ba * t); }
void fragment() {
	vec2 p = UV * vec2(1.75, 1.0);
	// paper, sea on the right and bottom, coast with noise, mountains in the middle
	vec3 paper = vec3(0.93, 0.86, 0.70) * (0.92 + 0.08 * vn(p * 40.0));
	float coast = p.x + 0.25 * p.y + 0.12 * vn(p * 6.0) - 1.25;
	vec3 col = mix(paper, vec3(0.55, 0.70, 0.78), smoothstep(0.0, 0.01, coast));
	col = mix(col, vec3(0.62, 0.56, 0.42), smoothstep(0.6, 0.7, vn(p * 5.0 + 3.0)) * step(coast, 0.0) * 0.6);
	// the three routes in red with stamped pins (coast, city, mountain)
	vec2 a = vec2(0.25, 0.75), b = vec2(0.72, 0.55), c = vec2(1.05, 0.30), d = vec2(0.55, 0.20);
	float r = min(min(seg(p, a, b), seg(p, b, c)), seg(p, b, d));
	col = mix(col, vec3(0.72, 0.06, 0.12), 1.0 - smoothstep(0.006, 0.011, r));
	float pins = min(min(length(p - a), length(p - b)), min(length(p - c), length(p - d)));
	col = mix(col, vec3(0.85, 0.1, 0.15), 1.0 - smoothstep(0.022, 0.028, pins));
	col = mix(col, vec3(1.0, 0.9, 0.6), 1.0 - smoothstep(0.008, 0.012, pins));
	// grid and border
	vec2 g = abs(fract(p * 6.0) - 0.5);
	col *= 1.0 - 0.06 * (1.0 - smoothstep(0.47, 0.5, max(g.x, g.y)));
	float edge = min(min(UV.x, 1.0 - UV.x), min(UV.y, 1.0 - UV.y));
	col *= mix(0.6, 1.0, smoothstep(0.0, 0.04, edge));
	ALBEDO = col * glow;
}
"""


static func box(parent: Node3D, size: Vector3, pos: Vector3, col: Color, emit: float = 0.0, rough: float = 0.6) -> MeshInstance3D:
	return MenuBackdrop.box(parent, size, pos, col, emit, rough)


## Text sign in the brush font (kanji) or Noto (latin/kana); `kanji` picks the brush font.
static func text_sign(parent: Node3D, text: String, pos: Vector3, col: Color, px: float, size: int, rot_y: float, kanji: bool) -> Label3D:
	var l: Label3D = MenuBackdrop.neon(parent, text, pos, col, px, size, rot_y)
	if kanji:
		l.font = MenuBanner.kanji_font()
	return l


## Drive-in store on the left: lit window, neon ドライブイン / 24H / 営業中, vending machines and the terrace with the
## route map table (Campaign spot). Returns {"open_sign": Label3D, "drivein": Label3D}.
## `t323` (T-323): the glass front, the shelves and the terrace table are the detailed MenuStopT323 pieces; the shop
## body here leaves the room for its inside (4,4 m behind the glass, z -10..6).
static func store(parent: Node3D, t323: bool = false) -> Dictionary:
	if t323:
		var dark := Color(0.09, 0.09, 0.1)
		box(parent, Vector3(3.55, 4.4, 26.0), Vector3(STORE_X - 6.225, 2.2, -7.0), dark)
		box(parent, Vector3(4.45, 4.4, 10.0), Vector3(STORE_X - 2.225, 2.2, -15.0), dark)
		box(parent, Vector3(4.45, 1.44, 16.0), Vector3(STORE_X - 2.225, 3.68, -2.0), dark)
	else:
		box(parent, Vector3(8.0, 4.4, 26.0), Vector3(STORE_X - 4.0, 2.2, -7.0), Color(0.09, 0.09, 0.1))
		box(parent, Vector3(0.12, 2.5, 16.0), Vector3(STORE_X + 0.05, 1.45, -2.0), Color(0.66, 0.58, 0.44), 0.12, 0.2)
		for z in range(-10, 7, 4):
			box(parent, Vector3(0.16, 2.6, 0.14), Vector3(STORE_X + 0.1, 1.45, float(z)), Color(0.15, 0.15, 0.16))
		for k in 3:                                      # shelves seen through the glass, with coloured goods
			box(parent, Vector3(0.04, 0.05, 15.6), Vector3(STORE_X + 0.13, 0.75 + k * 0.62, -2.0), Color(0.2, 0.18, 0.16))
		var goods: Array[Color] = [Color("#ff5a6a"), Color("#ffd45a"), Color("#5ac8ff"), Color("#7dff8a"), Color("#ffffff")]
		for i in 30:
			var gz: float = -9.6 + i * 0.52
			box(parent, Vector3(0.03, 0.2, 0.3), Vector3(STORE_X + 0.12, 0.88 + (i % 3) * 0.62, gz), goods[(i * 3) % goods.size()].darkened(0.25), 0.3, 0.4)
	box(parent, Vector3(0.4, 0.8, 26.2), Vector3(STORE_X + 0.2, 4.0, -7.0), Color(0.16, 0.16, 0.2))
	box(parent, Vector3(0.08, 0.08, 26.0), Vector3(STORE_X + 0.45, 3.55, -7.0), NEON_CYAN, 5.0)
	MenuBackdrop.omni(parent, Vector3(STORE_X + 3.0, 2.6, -2.0), WARM, 1.0, 11.0)
	var drivein: Label3D = text_sign(parent, "ドライブイン", Vector3(STORE_X + 0.45, 5.2, -1.0), NEON_PINK, 0.022, 96, 90.0, false)
	text_sign(parent, "24H", Vector3(STORE_X + 0.45, 5.2, -9.0), NEON_CYAN, 0.02, 72, 90.0, false)
	var open_sign: Label3D = text_sign(parent, "営業中", Vector3(STORE_X + 0.3, 2.95, 4.2), NEON_RED, 0.010, 72, 90.0, true)
	text_sign(parent, "食堂", Vector3(STORE_X + 0.3, 3.25, -15.5), NEON_GOLD, 0.014, 96, 90.0, true)
	# vending machines (jidohanbaiki) in a row at the corner
	var fronts: Array[Color] = [Color("#e8f2ff"), Color("#ff4060"), Color("#e8f2ff"), Color("#40a0ff"), Color("#ffe080")]
	for i in fronts.size():
		var z: float = 8.0 + i * 1.05
		box(parent, Vector3(0.9, 1.9, 1.0), Vector3(STORE_X + 0.6, 0.95, z), Color(0.75, 0.76, 0.8), 0.0, 0.4)
		box(parent, Vector3(0.05, 1.3, 0.8), Vector3(STORE_X + 1.07, 1.15, z), fronts[i], 2.2, 0.3)
	# terrace: awning, table with the route map, two stools, a lamp
	var tz: float = -6.5
	box(parent, Vector3(3.4, 0.12, 6.0), Vector3(STORE_X + 1.7, 3.0, tz), Color(0.35, 0.08, 0.12))
	box(parent, Vector3(0.05, 0.05, 6.0), Vector3(STORE_X + 3.38, 2.93, tz), NEON_GOLD, 1.4)
	if t323:
		return {"open_sign": open_sign, "drivein": drivein}
	var tx: float = STORE_X + 2.6
	box(parent, Vector3(1.0, 0.06, 1.7), Vector3(tx, 0.78, tz), Color(0.32, 0.2, 0.12), 0.0, 0.5)
	box(parent, Vector3(0.08, 0.76, 0.08), Vector3(tx, 0.38, tz), Color(0.2, 0.2, 0.22))
	for dz in [-1.1, 1.1]:
		box(parent, Vector3(0.38, 0.45, 0.38), Vector3(tx + 0.1, 0.23, tz + dz), Color(0.5, 0.12, 0.14))
	var mapm := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(1.45, 0.82)
	mapm.mesh = q
	var sm := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = MAP_SHADER
	sm.shader = sh
	mapm.material_override = sm
	mapm.rotation_degrees = Vector3(-90, 90, 0)
	mapm.position = Vector3(tx, 0.815, tz)
	mapm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mapm)
	box(parent, Vector3(0.07, 0.12, 0.07), Vector3(tx + 0.3, 0.87, tz + 0.55), Color(0.85, 0.2, 0.15), 0.4, 0.3)   # can of coffee
	box(parent, Vector3(0.2, 0.06, 0.2), Vector3(tx, 2.6, tz), WARM, 1.2)
	MenuBackdrop.omni(parent, Vector3(tx, 2.3, tz), WARM, 1.1, 5.0)
	return {"open_sign": open_sign, "drivein": drivein}


## Freight counter (運送受付) at the back left: a prefab office with a lit service window, a board of loads and pallets.
static func freight_office(parent: Node3D) -> void:
	var c := Vector3(-8.0, 0.0, OFFICE_Z + 2.5)
	box(parent, Vector3(7.0, 3.4, 5.0), c + Vector3(0, 1.7, 0), Color(0.62, 0.64, 0.66), 0.0, 0.7)
	box(parent, Vector3(4.0, 1.3, 0.06), Vector3(c.x - 0.5, 1.75, OFFICE_Z - 0.02), Color(0.95, 0.78, 0.55), 0.55, 0.2)
	box(parent, Vector3(4.4, 0.08, 0.5), Vector3(c.x - 0.5, 1.08, OFFICE_Z - 0.25), Color(0.4, 0.26, 0.14))
	box(parent, Vector3(0.3, 0.02, 0.22), Vector3(c.x - 1.5, 1.13, OFFICE_Z - 0.3), Color(0.95, 0.95, 0.9), 0.6)   # clipboard
	box(parent, Vector3(1.8, 1.1, 0.05), Vector3(c.x + 2.4, 1.9, OFFICE_Z - 0.03), Color(0.8, 0.82, 0.84), 0.15, 0.3)  # load board
	for i in 4:
		box(parent, Vector3(1.4, 0.035, 0.02), Vector3(c.x + 2.4, 2.25 - i * 0.22, OFFICE_Z - 0.07), Color(0.1, 0.2, 0.5))
	box(parent, Vector3(4.6, 0.7, 0.12), Vector3(c.x - 0.5, 3.0, OFFICE_Z - 0.08), Color(0.08, 0.06, 0.1))
	text_sign(parent, "運送受付", Vector3(c.x - 0.5, 3.0, OFFICE_Z - 0.16), NEON_GOLD, 0.0085, 96, 180.0, true)
	box(parent, Vector3(7.4, 0.12, 1.4), Vector3(c.x, 3.45, OFFICE_Z - 0.55), Color(0.2, 0.22, 0.3))
	MenuBackdrop.omni(parent, Vector3(c.x - 0.5, 2.6, OFFICE_Z - 1.6), WARM, 0.9, 7.0)
	# pallets with boxes and a hand pallet truck
	var rng := RandomNumberGenerator.new()
	rng.seed = 300
	for k in 3:
		var p := Vector3(-3.2 + k * 1.5, 0.0, OFFICE_Z + 1.0)
		box(parent, Vector3(1.2, 0.14, 1.0), p + Vector3(0, 0.07, 0), Color(0.55, 0.42, 0.26))
		var layers: int = 2 + k % 2
		for j in layers:
			var tint: float = rng.randf_range(0.85, 1.05)
			box(parent, Vector3(1.1, 0.5, 0.9), p + Vector3(0, 0.4 + j * 0.52, 0), Color(0.62, 0.45, 0.28) * tint, 0.0, 0.9)
	box(parent, Vector3(0.6, 0.12, 1.2), Vector3(1.4, 0.1, OFFICE_Z + 0.4), Color(0.85, 0.65, 0.1))
	box(parent, Vector3(0.06, 1.0, 0.06), Vector3(1.4, 0.6, OFFICE_Z - 0.2), Color(0.85, 0.65, 0.1))


## Workshop (整備工場) front-right: facade with the sign, roll-up door (returned, it rises when the Garage banner is
## focused), lit inside: back wall, lift, tool cabinet, tyre stack. Returns {"door": Node3D, "inside": OmniLight3D}.
static func workshop(parent: Node3D) -> Dictionary:
	var x: float = WORKSHOP_X
	var zs: float = DOOR_Z
	var half_w: float = DOOR_W * 0.5
	var side_len: float = (16.0 - DOOR_W) * 0.5
	box(parent, Vector3(0.4, 7.0, side_len), Vector3(x, 3.5, zs - half_w - side_len * 0.5), Color(0.42, 0.44, 0.47))
	box(parent, Vector3(0.4, 7.0, side_len), Vector3(x, 3.5, zs + half_w + side_len * 0.5), Color(0.42, 0.44, 0.47))
	box(parent, Vector3(0.4, 7.0 - DOOR_H, DOOR_W), Vector3(x, DOOR_H + (7.0 - DOOR_H) * 0.5, zs), Color(0.42, 0.44, 0.47))
	# hollow body behind the facade (the inside is seen through the door): side walls, roof, back wall
	for side in [-1.0, 1.0]:
		box(parent, Vector3(12.0, 7.0, 0.3), Vector3(x + 6.2, 3.5, zs + side * 8.0), Color(0.2, 0.21, 0.23))
	box(parent, Vector3(12.4, 0.4, 16.4), Vector3(x + 6.2, 7.2, zs), Color(0.2, 0.21, 0.23))
	box(parent, Vector3(0.3, 7.0, 16.0), Vector3(x + 12.2, 3.5, zs), Color(0.2, 0.21, 0.23))
	box(parent, Vector3(12.0, 0.04, 15.6), Vector3(x + 6.2, 0.02, zs), Color(0.32, 0.32, 0.3), 0.0, 0.35)   # concrete floor
	box(parent, Vector3(0.1, 4.8, DOOR_W + 3.0), Vector3(x + 9.0, 2.4, zs), Color(0.62, 0.6, 0.54), 0.12)   # back wall (lit)
	for k in 3:                                          # tool board and shelves on the back wall
		box(parent, Vector3(0.12, 0.08, 3.2), Vector3(x + 8.9, 1.6 + k * 0.8, zs - 2.6), Color(0.45, 0.3, 0.18))
	box(parent, Vector3(0.1, 1.6, 2.4), Vector3(x + 8.9, 2.6, zs + 2.4), Color(0.18, 0.35, 0.6), 0.2)
	for k in 3:                                          # ceiling light tubes
		box(parent, Vector3(0.18, 0.06, DOOR_W - 0.8), Vector3(x + 2.0 + k * 2.6, 6.6, zs), Color(1, 0.97, 0.9), 2.5)
	for dz in [-1.6, 1.6]:
		box(parent, Vector3(0.25, 2.2, 0.25), Vector3(x + 3.0, 1.1, zs + dz), Color(0.95, 0.75, 0.1))     # lift posts
	box(parent, Vector3(0.6, 1.2, 1.4), Vector3(x + 5.0, 0.6, zs - 2.2), Color(0.75, 0.1, 0.1), 0.0, 0.4)  # tool cabinet
	for i in 4:
		var tyre := box(parent, Vector3(0.9, 0.28, 0.9), Vector3(x + 4.8, 0.14 + i * 0.3, zs + 2.2), Color(0.06, 0.06, 0.07), 0.0, 0.8)
		tyre.rotation_degrees.y = i * 17.0
	var inside: OmniLight3D = MenuBackdrop.omni(parent, Vector3(x + 4.0, 5.0, zs), WARM, 0.15, 14.0)
	var door := Node3D.new()
	door.name = "WorkshopDoor"
	door.position = Vector3(x - 0.05, 0.0, zs)
	parent.add_child(door)
	box(door, Vector3(0.12, DOOR_H, DOOR_W), Vector3(0, DOOR_H * 0.5, 0), Color(0.55, 0.57, 0.6), 0.0, 0.5)
	for i in 10:                                          # shutter slats
		box(door, Vector3(0.14, 0.05, DOOR_W), Vector3(-0.01, 0.25 + i * 0.5, 0), Color(0.38, 0.4, 0.43))
	box(parent, Vector3(0.7, 0.6, DOOR_W + 0.3), Vector3(x - 0.3, DOOR_H + 0.3, zs), Color(0.3, 0.31, 0.33))  # roll housing
	box(parent, Vector3(0.08, 0.08, 15.0), Vector3(x - 0.25, 6.6, zs), NEON_CYAN, 4.5)
	text_sign(parent, "整備工場", Vector3(x - 0.25, 6.05, zs), NEON_GOLD, 0.012, 96, -90.0, true)
	return {"door": door, "inside": inside}


## Elevated expressway in the background: deck, sound walls, piers and sodium lamps (MultiMesh), plus the car lights
## that the scene moves (3 MultiMesh: dark body, white front, red rear). Returns {"cars": [MultiMesh x3], "lanes": [...]}.
static func expressway(parent: Node3D, cars: int) -> Dictionary:
	var z: float = HIGHWAY_Z
	box(parent, Vector3(340, 1.2, 14), Vector3(0, 7.4, z), Color(0.2, 0.2, 0.22))
	box(parent, Vector3(340, 1.6, 0.3), Vector3(0, 8.8, z - 6.9), Color(0.35, 0.36, 0.38))
	box(parent, Vector3(340, 1.6, 0.3), Vector3(0, 8.8, z + 6.9), Color(0.35, 0.36, 0.38))
	_rows(parent, Vector3(1.6, 6.8, 3.0), Color(0.24, 0.24, 0.26), 0.0, 18, 20.0, Vector3(-170, 3.4, z))
	_rows(parent, Vector3(0.9, 0.12, 0.35), SODIUM, 6.0, 12, 30.0, Vector3(-165, 11.4, z - 6.0))
	_rows(parent, Vector3(0.16, 3.0, 0.16), Color(0.3, 0.3, 0.32), 0.0, 12, 30.0, Vector3(-165, 9.9, z - 6.6))
	var out: Array = []
	for spec in [[Vector3(4.2, 1.3, 1.8), Color(0.05, 0.05, 0.07), 0.0], [Vector3(0.12, 0.18, 1.4), Color(1.0, 0.95, 0.85), 8.0],
			[Vector3(0.12, 0.18, 1.4), Color(1.0, 0.08, 0.1), 7.0]]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var bm := BoxMesh.new()
		bm.size = spec[0]
		bm.material = MenuBackdrop.mat(spec[1], float(spec[2]), 0.5)
		mm.mesh = bm
		mm.instance_count = cars
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(mmi)
		out.append(mm)
	return {"cars": out}


## Elevated railway behind the expressway: deck and piers; the train (6 silver cars with a lit window strip) is
## returned hidden, the scene sends it across now and then.
static func railway(parent: Node3D) -> Node3D:
	box(parent, Vector3(340, 0.9, 5.0), Vector3(0, 10.6, RAIL_Z), Color(0.3, 0.3, 0.32))
	_rows(parent, Vector3(1.4, 10.2, 2.2), Color(0.26, 0.26, 0.28), 0.0, 14, 25.0, Vector3(-170, 5.1, RAIL_Z))
	_rows(parent, Vector3(0.12, 4.0, 0.12), Color(0.3, 0.3, 0.32), 0.0, 14, 25.0, Vector3(-170, 13.0, RAIL_Z + 2.2))
	var train := Node3D.new()
	train.name = "Train"
	train.visible = false
	parent.add_child(train)
	for i in 6:
		var x: float = -float(i) * 20.0
		box(train, Vector3(19.4, 3.2, 2.9), Vector3(x, 12.7, RAIL_Z), Color(0.7, 0.72, 0.75), 0.0, 0.35)
		box(train, Vector3(18.0, 0.8, 2.96), Vector3(x, 13.1, RAIL_Z), Color(1.0, 0.93, 0.78), 1.6, 0.3)
		box(train, Vector3(19.4, 0.18, 2.97), Vector3(x, 12.2, RAIL_Z), Color(0.1, 0.45, 0.25), 0.8)
	box(train, Vector3(0.1, 0.3, 1.6), Vector3(9.75, 12.0, RAIL_Z), Color(1, 0.95, 0.85), 9.0)
	return train


## Skyline silhouettes far behind, each with a red aviation light (static).
static func skyline(parent: Node3D) -> Array[MeshInstance3D]:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7300
	var beacons: Array[MeshInstance3D] = []
	for i in 12:
		var h: float = rng.randf_range(18.0, 60.0)
		var pos := Vector3(-180.0 + i * 32.0 + rng.randf_range(-6, 6), h * 0.5, rng.randf_range(110.0, 150.0))
		box(parent, Vector3(rng.randf_range(14, 24), h, 16), pos, Color(0.04, 0.045, 0.07))
		for w in 3:                                         # a few lit windows
			box(parent, Vector3(rng.randf_range(4, 9), 0.5, 0.1), pos + Vector3(rng.randf_range(-4, 4), rng.randf_range(-h * 0.4, h * 0.4), -8.05),
					Color(1.0, 0.85, 0.6), 1.2)
		beacons.append(box(parent, Vector3(0.6, 0.6, 0.6), pos + Vector3(0, h * 0.5 + 0.4, 0), Color(1, 0.15, 0.1), 6.0))
	return beacons


## Sodium lamp posts; returns the lamp head positions (insects and puddle glints go there).
static func lamps(parent: Node3D, posts: Array[Vector3], lights: int) -> Array[Vector3]:
	var heads: Array[Vector3] = []
	var i: int = 0
	for p in posts:
		var s: float = signf(p.x) if p.x != 0.0 else 1.0
		box(parent, Vector3(0.22, 8.0, 0.22), p + Vector3(0, 4.0, 0), Color(0.3, 0.3, 0.32))
		box(parent, Vector3(1.4, 0.14, 0.14), p + Vector3(-0.6 * s, 7.9, 0), Color(0.3, 0.3, 0.32))
		var head: Vector3 = p + Vector3(-1.2 * s, 7.8, 0)
		box(parent, Vector3(0.7, 0.12, 0.35), head, SODIUM, 6.0)
		heads.append(head)
		if i < lights:
			MenuBackdrop.omni(parent, head + Vector3(0, -0.8, 0), SODIUM, 1.3, 17.0)
		i += 1
	return heads


## Sign tower with the gold 爆走 (the neon of the logo) at the store corner.
static func tower(parent: Node3D) -> Label3D:
	var t := Vector3(-14.5, 0, 12.5)
	box(parent, Vector3(0.5, 10.0, 0.5), t + Vector3(0, 5.0, 0), Color(0.25, 0.25, 0.28))
	box(parent, Vector3(0.6, 3.6, 2.2), t + Vector3(0, 9.6, 0), Color(0.08, 0.06, 0.1))
	box(parent, Vector3(0.62, 3.7, 0.08), t + Vector3(0, 9.6, -1.1), NEON_PINK, 4.0)
	box(parent, Vector3(0.62, 3.7, 0.08), t + Vector3(0, 9.6, 1.1), NEON_PINK, 4.0)
	MenuBackdrop.omni(parent, t + Vector3(2.0, 8.0, 0), NEON_PINK, 1.6, 14.0)
	return text_sign(parent, "爆\n走", t + Vector3(0.33, 9.6, 0), NEON_GOLD, 0.016, 96, 90.0, true)


## Painted parking bays and arrows on the yard.
static func markings(parent: Node3D) -> void:
	for x in [-2.6, 2.6, 8.5, 14.4]:
		box(parent, Vector3(0.14, 0.012, 13.0), Vector3(x, 0.006, -5.5 if x < 5.0 else 12.0), Color(0.82, 0.82, 0.78), 0.12, 0.5)
	box(parent, Vector3(5.4, 0.012, 0.22), Vector3(0, 0.006, 1.2), Color(0.82, 0.82, 0.78), 0.12, 0.5)
	for i in 4:
		box(parent, Vector3(0.3, 0.012, 1.6), Vector3(6.2, 0.006, -20.0 + i * 5.0), Color(0.8, 0.8, 0.72), 0.1, 0.5)


## Floodlight mast over the yard of parked trucks.
static func yard_mast(parent: Node3D, with_light: bool) -> Vector3:
	var p := Vector3(17.5, 0, 20.0)
	box(parent, Vector3(0.35, 12.0, 0.35), p + Vector3(0, 6.0, 0), Color(0.3, 0.3, 0.32))
	box(parent, Vector3(2.4, 0.5, 0.4), p + Vector3(0, 12.0, 0), Color(0.9, 0.95, 1.0), 4.0)
	if with_light:
		var s := SpotLight3D.new()
		s.position = p + Vector3(0, 11.8, 0)
		s.rotation_degrees = Vector3(-62, 145, 0)
		s.light_color = Color(0.85, 0.9, 1.0)
		s.light_energy = 3.0
		s.spot_range = 28.0
		s.spot_angle = 42.0
		parent.add_child(s)
	return p + Vector3(0, 12.0, 0)


static func _rows(parent: Node3D, size: Vector3, col: Color, emit: float, count: int, gap: float, start: Vector3) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var bm := BoxMesh.new()
	bm.size = size
	bm.material = MenuBackdrop.mat(col, emit, 0.6)
	mm.mesh = bm
	mm.instance_count = count
	for i in count:
		mm.set_instance_transform(i, Transform3D(Basis(), start + Vector3(i * gap, 0, 0)))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)
