class_name MenuStopShop
extends RefCounted
## T-494: the SHOP building of the menu yard (Marco, T-491 item 16: "a Loja e um estabelecimento do lado de fora"). It
## stands on the left of the yard, south of the drive-in store, its front turned to the yard (+X) like the store: a
## lit glass shop front with automatic sliding doors (they open when the LOJA banner gets the focus), a lacquered upper
## facade with the neon LOJA sign, a row of red paper lanterns (season 1 = "Festival das Lanternas"), a cyan gem that
## turns slowly on the roof, and inside: gem displays, the gold VIP counter and boss kit posters. A standing board by the
## door says EM BREVE while every shop switch is off (beta) and ABERTO when the shop has a screen (ShopEntry).
##
## Cheap on the phone: the static boxes are ONE mesh with 4 surfaces (BoxBatch: solid / lit / glow / glass), each door
## one mesh, the lanterns one MultiMesh, the gem one mesh, 1 light from Media up (0 on Baixa), no texture or model file
## (APK: only scripts). Own world text only (no real brand). `-- --no-t494` = the yard without the building.
##
## Local coordinates of the building: front on local z = 0 facing local -Z, width along x (-W/2..W/2), depth to +Z.

const AT := Vector3(-13.0, 0.0, -28.0)    # middle of the front (on the drive-in store glass line, 2,5 m south of it)
const RY: float = -90.0                    # local -Z (front) -> world +X (the yard)
const W: float = 11.0
const D: float = 8.0
const H: float = 6.6
const GROUND_H: float = 3.3                # height of the glass shop front
const DOOR_W: float = 1.05                 # each sliding panel
const DOOR_H: float = 2.45
const DOOR_OPEN_S: float = 0.8
const LANTERNS: int = 9
const GEM_TURN: float = 0.6                # rad/s
const LABEL_PX: int = 64                   # one font size for every sign (one glyph cache: less video memory)
const WARM := Color("#fff1d6")
const LACQUER := Color("#2a0a10")
const WINE := Color("#5a0f22")
const WALL := Color("#2e2f35")
const STEEL := Color("#3a3f4a")
const GOLD := Color("#f5cc5a")
const CYAN := Color("#21e6ff")
const PINK := Color("#ff2e88")
const LANTERN := Color("#e8352c")
const POSTERS: Array[Color] = [Color("#c8202f"), Color("#1a1a22"), Color("#1d3f8a"), Color("#f5cc5a")]   # boss kit colours


static func enabled() -> bool:
	return not "--no-t494" in OS.get_cmdline_user_args()


## World position of a local point of the building.
static func point(local: Vector3) -> Vector3:
	return AT + local.rotated(Vector3.UP, deg_to_rad(RY))


## The camera frame of the LOJA banner: the whole front, sign and doors, to the right of the menu column.
static func spot_frame() -> Dictionary:
	return {"target": point(Vector3(0.0, 3.6, 1.0)), "dist": 21.0, "az": 100.0, "el": 7.0, "shift": 0.15, "len_k": 0.0}


## The shop is "open" (a real screen behind the door) when ShopEntry opens the "loja" kind.
static func open_now() -> bool:
	return ShopEntry.is_open("loja")


## Builds the shop. Returns {"node", "mesh": MeshInstance3D (merged), "doors": [MeshInstance3D x2], "door_x": [float],
## "open": 0..1, "goal": 0..1, "gem": Node3D, "sign" / "strip" / "board": Label3D, "lights": [OmniLight3D],
## "lanterns": Node3D}.
static func build(parent: Node3D, q: int) -> Dictionary:
	var n := Node3D.new()
	n.name = "ShopT494"
	n.position = AT
	n.rotation_degrees.y = RY
	parent.add_child(n)
	var b := BoxBatch.new()
	_shell(b)
	_front(b)
	_inside(b)
	var mi := MeshInstance3D.new()
	mi.name = "ShopMerged"
	mi.mesh = b.mesh()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mi)
	var doors: Array[MeshInstance3D] = []
	var door_x: Array[float] = []
	for s in [-1.0, 1.0]:
		var d: MeshInstance3D = _door(s)
		n.add_child(d)
		doors.append(d)
		door_x.append(d.position.x)
	var sign: Label3D = _label(n, Tr.t("shop.building.sign"), Vector3(0, GROUND_H + 1.55, -0.47), GOLD, 0.0197, LABEL_PX)
	sign.name = "ShopSign"
	sign.modulate = GOLD * 1.35
	sign.outline_size = 12
	sign.outline_modulate = Color(WINE.r, WINE.g, WINE.b, 1.0)
	var strip: Label3D = _label(n, Tr.t("shop.building.strip"), Vector3(0, DOOR_H + 0.36, -0.11), WARM, 0.0034, LABEL_PX)
	strip.name = "ShopStrip"
	var vip: Label3D = _label(n, "VIP", Vector3(3.6, 1.95, 4.93), Color("#1a1206"), 0.0051, LABEL_PX)
	vip.name = "ShopVipPlate"
	var board: Label3D = _label(n, "", Vector3(-3.0, 0.86, -1.64), KitPalette.STAMP, 0.0056, LABEL_PX)
	board.name = "ShopBoard"
	board.width = 142.0
	board.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var lights: Array[OmniLight3D] = []
	if q >= 1:                                                 # one warm light spilling out of the shop front
		lights.append(MenuBackdrop.omni(n, Vector3(0.0, 2.6, -1.6), WARM, 1.1 if q == 1 else 0.9, 10.0))
	var shop: Dictionary = {"node": n, "mesh": mi, "doors": doors, "door_x": door_x, "open": 0.0, "goal": 0.0,
		"gem": _gem(n), "sign": sign, "strip": strip, "board": board, "lights": lights, "lanterns": _lanterns(n)}
	refresh(shop)
	return shop


## The board by the door follows the switches: EM BREVE (beta, every switch off) or ABERTO.
static func refresh(shop: Dictionary) -> void:
	var b: Label3D = shop.get("board") as Label3D
	if b != null:
		b.text = Tr.t("shop.building.board_open" if open_now() else "shop.building.board_soon")


## Per frame: the doors slide towards the goal (0 closed .. 1 open), the gem turns, the lanterns sway a little.
static func animate(shop: Dictionary, delta: float, t: float) -> void:
	var k0: float = move_toward(float(shop["open"]), float(shop["goal"]), delta / DOOR_OPEN_S)
	shop["open"] = k0
	var k: float = k0 * k0 * (3.0 - 2.0 * k0)
	var doors: Array = shop["doors"]
	var xs: Array = shop["door_x"]
	for i in doors.size():
		(doors[i] as Node3D).position.x = float(xs[i]) + signf(float(xs[i])) * k * (DOOR_W - 0.08)
	var gem: Node3D = shop["gem"]
	gem.rotation.y = fmod(t * GEM_TURN, TAU)
	gem.position.y = H + 1.35 + sin(t * 1.3) * 0.06
	if not KitPalette.reduced_fx():
		(shop["lanterns"] as Node3D).rotation_degrees.z = sin(t * 0.8) * 0.6


## The point of the screen falls on the shop front (tap = open the shop).
static func hit(shop: Dictionary, cam: Camera3D, screen_pos: Vector2) -> bool:
	if shop.is_empty() or cam == null:
		return false
	var inv: Transform3D = (shop["node"] as Node3D).global_transform.affine_inverse()
	var from: Vector3 = inv * cam.project_ray_origin(screen_pos)
	var dir: Vector3 = inv.basis * cam.project_ray_normal(screen_pos)
	return AABB(Vector3(-W * 0.5, 0.0, -1.6), Vector3(W, H + 1.0, 2.2)).intersects_ray(from, dir) != null


# ---------------------------------------------------------------- pieces

## Walls, roof, upper facade with the gold trims, pilasters, the sign box and its neon tubes, the gem pole.
static func _shell(b: BoxBatch) -> void:
	var hw: float = W * 0.5
	for s in [-1.0, 1.0]:
		b.add(BoxBatch.SOLID, Vector3(0.3, H, D), Vector3(s * (hw - 0.15), H * 0.5, D * 0.5), WALL)
		b.add(BoxBatch.SOLID, Vector3(0.45, H, 0.45), Vector3(s * (hw - 0.05), H * 0.5, -0.05), LACQUER)   # pilasters
		b.add(BoxBatch.LIT, Vector3(0.06, H - 0.4, 0.06), Vector3(s * (hw + 0.2), H * 0.5, -0.3), GOLD)
		for k in 2:                                            # warm windows on the side walls (upper floor)
			b.add(BoxBatch.LIT, Vector3(0.04, 0.9, 1.4), Vector3(s * (hw + 0.01), GROUND_H + 1.6, 2.0 + k * 3.0), Color("#e8c48a"))
	b.add(BoxBatch.SOLID, Vector3(W, H, 0.3), Vector3(0, H * 0.5, D - 0.15), WALL)
	b.add(BoxBatch.SOLID, Vector3(W + 0.4, 0.35, D + 0.4), Vector3(0, H + 0.17, D * 0.5), WALL)          # roof slab
	b.add(BoxBatch.SOLID, Vector3(W + 0.2, H - GROUND_H, 0.3), Vector3(0, GROUND_H + (H - GROUND_H) * 0.5, -0.05), LACQUER)
	b.add(BoxBatch.GLOW, Vector3(W + 0.5, 0.08, 0.36), Vector3(0, GROUND_H + 0.04, -0.06), GOLD * 0.36)   # gold trims
	b.add(BoxBatch.GLOW, Vector3(W + 0.5, 0.08, 0.36), Vector3(0, H - 0.04, -0.06), GOLD * 0.36)
	b.add(BoxBatch.GLOW, Vector3(W + 0.5, 0.06, 0.06), Vector3(0, H + 0.36, -0.2), CYAN * 0.8)          # roof edge neon
	b.add(BoxBatch.SOLID, Vector3(7.2, 1.55, 0.25), Vector3(0, GROUND_H + 1.55, -0.3), Color(0.06, 0.05, 0.08))   # sign box
	b.add(BoxBatch.GLOW, Vector3(7.4, 0.07, 0.07), Vector3(0, GROUND_H + 0.68, -0.44), CYAN)            # neon tubes
	b.add(BoxBatch.GLOW, Vector3(7.4, 0.06, 0.06), Vector3(0, GROUND_H + 2.42, -0.44), PINK)
	for s in [-1.0, 1.0]:
		b.add(BoxBatch.GLOW, Vector3(0.06, 1.8, 0.06), Vector3(s * 3.7, GROUND_H + 1.55, -0.44), PINK)
	b.add(BoxBatch.SOLID, Vector3(0.12, 1.2, 0.12), Vector3(0, H + 0.75, 0.8), STEEL)                   # gem pole


## Glass shop front: frame, mullions, glass, the door header (strip), awning, step and mat, the standing board.
static func _front(b: BoxBatch) -> void:
	var hw: float = W * 0.5
	for x in [-(hw + DOOR_W + 0.1) * 0.5, (hw + DOOR_W + 0.1) * 0.5]:   # glass left and right of the doors
		b.add(BoxBatch.GLASS, Vector3(hw - DOOR_W - 0.5, GROUND_H - 0.3, 0.03), Vector3(x, GROUND_H * 0.5, 0.06), Color(0.75, 0.88, 1.0))
	b.add(BoxBatch.GLASS, Vector3(2.0 * DOOR_W, GROUND_H - DOOR_H - 0.65, 0.03), Vector3(0, GROUND_H - 0.25, 0.06), Color(0.75, 0.88, 1.0))
	for x in [-hw + 0.25, -3.4, -DOOR_W - 0.05, DOOR_W + 0.05, 3.4, hw - 0.25]:
		b.add(BoxBatch.SOLID, Vector3(0.14, GROUND_H, 0.16), Vector3(x, GROUND_H * 0.5, 0.0), STEEL)
	b.add(BoxBatch.SOLID, Vector3(W - 0.3, 0.14, 0.2), Vector3(0, 0.07, 0.0), STEEL)                   # sill
	b.add(BoxBatch.SOLID, Vector3(2.0 * DOOR_W + 0.24, 0.5, 0.16), Vector3(0, DOOR_H + 0.36, -0.02), Color(0.1, 0.1, 0.12))   # header
	b.add(BoxBatch.SOLID, Vector3(W - 1.0, 0.1, 1.3), Vector3(0, GROUND_H - 0.12, -0.65), WINE)         # awning
	b.add(BoxBatch.GLOW, Vector3(W - 1.0, 0.05, 0.05), Vector3(0, GROUND_H - 0.18, -1.3), GOLD * 0.36)
	b.add(BoxBatch.SOLID, Vector3(3.2, 0.12, 1.4), Vector3(0, 0.06, -0.75), Color(0.36, 0.35, 0.33))   # entrance step
	b.add(BoxBatch.SOLID, Vector3(1.8, 0.02, 0.9), Vector3(0, 0.13, -0.7), Color(0.1, 0.1, 0.12))       # door mat
	b.add(BoxBatch.LIT, Vector3(0.9, 1.1, 0.05), Vector3(-3.0, 0.82, -1.6), Color("#e9dfc6"))          # standing board
	for x in [-3.42, -2.58]:
		b.add(BoxBatch.SOLID, Vector3(0.06, 1.3, 0.06), Vector3(x, 0.65, -1.5), STEEL)


## Inside (seen through the glass): floor, lit back wall, gem displays, the gold VIP counter, boss kit posters, lamps.
static func _inside(b: BoxBatch) -> void:
	b.add(BoxBatch.SOLID, Vector3(W - 0.6, 0.04, D - 0.6), Vector3(0, 0.02, D * 0.5), Color(0.55, 0.53, 0.5))
	b.add(BoxBatch.LIT, Vector3(W - 0.6, GROUND_H - 0.1, 0.06), Vector3(0, GROUND_H * 0.5, D - 0.35), Color("#b79f7c"))
	b.add(BoxBatch.SOLID, Vector3(W, 0.2, D), Vector3(0, GROUND_H + 0.05, D * 0.5), WALL)                # ceiling
	for k in 4:                                                # ceiling light panels
		b.add(BoxBatch.GLOW, Vector3(1.6, 0.04, 0.5), Vector3(-3.6 + k * 2.4, GROUND_H - 0.06, 2.2), WARM * 0.8)
	for i in 3:                                                # gem displays: pedestals with a cyan stone
		var x: float = -3.8 + i * 1.5
		b.add(BoxBatch.SOLID, Vector3(0.7, 0.95, 0.7), Vector3(x, 0.48, 1.9), Color(0.16, 0.17, 0.22))
		b.add(BoxBatch.GLOW, Vector3(0.24, 0.3, 0.24), Vector3(x, 1.15, 1.9), CYAN * 0.8)
	b.add(BoxBatch.SOLID, Vector3(2.4, 1.0, 0.7), Vector3(3.4, 0.5, 4.8), Color("#8a5a12"))              # VIP counter
	b.add(BoxBatch.GLOW, Vector3(2.5, 0.06, 0.8), Vector3(3.4, 1.02, 4.8), GOLD * 0.36)
	b.add(BoxBatch.LIT, Vector3(1.0, 0.36, 0.04), Vector3(3.6, 1.95, 4.98), GOLD)                        # VIP plate behind
	for i in POSTERS.size():                                   # boss kit posters on the back wall
		var x: float = -4.0 + i * 1.25
		b.add(BoxBatch.LIT, Vector3(1.0, 1.4, 0.04), Vector3(x, 1.95, D - 0.42), POSTERS[i])
		b.add(BoxBatch.GLOW, Vector3(1.08, 0.05, 0.05), Vector3(x, 2.68, D - 0.42), GOLD * 0.36)
	for k in 3:                                                # shelves on the right wall
		b.add(BoxBatch.SOLID, Vector3(0.4, 0.05, 3.0), Vector3(W * 0.5 - 0.55, 0.7 + k * 0.6, 2.4), Color(0.3, 0.24, 0.18))


## One sliding glass panel (pane + top rail + meeting edge in one mesh). `s` = -1 left, 1 right.
static func _door(s: float) -> MeshInstance3D:
	var b := BoxBatch.new()
	b.add(BoxBatch.GLASS, Vector3(DOOR_W - 0.04, DOOR_H, 0.04), Vector3(0, DOOR_H * 0.5, 0), Color(0.75, 0.9, 1.0))
	b.add(BoxBatch.SOLID, Vector3(DOOR_W, 0.06, 0.06), Vector3(0, DOOR_H, 0), STEEL)
	b.add(BoxBatch.SOLID, Vector3(0.05, DOOR_H, 0.06), Vector3(-s * (DOOR_W * 0.5 - 0.025), DOOR_H * 0.5, 0), STEEL)
	var mi := MeshInstance3D.new()
	mi.name = "ShopDoor_" + ("L" if s < 0.0 else "R")
	mi.mesh = b.mesh()
	mi.position = Vector3(s * DOOR_W * 0.5, 0.0, -0.06)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## The cyan gem on the roof (an octahedron: low-poly sphere), turning slowly.
static func _gem(n: Node3D) -> Node3D:
	var mi := MeshInstance3D.new()
	mi.name = "ShopGem"
	mi.position = Vector3(0, H + 1.35, 0.8)
	var sm := SphereMesh.new()
	sm.radial_segments = 4
	sm.rings = 1
	sm.radius = 0.5
	sm.height = 1.25
	mi.mesh = sm
	var m: StandardMaterial3D = BoxBatch.material(BoxBatch.GLOW)
	m.vertex_color_use_as_albedo = false
	m.albedo_color = CYAN * 2.4
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mi)
	return mi


## Red paper lanterns hanging from the awning edge (one MultiMesh: one draw call).
static func _lanterns(n: Node3D) -> Node3D:
	var root := Node3D.new()
	root.name = "ShopLanterns"
	root.position = Vector3(0, GROUND_H - 0.42, -1.22)
	n.add_child(root)
	var cm := CylinderMesh.new()
	cm.top_radius = 0.13
	cm.bottom_radius = 0.13
	cm.height = 0.34
	cm.radial_segments = 8
	cm.rings = 1
	var m: StandardMaterial3D = BoxBatch.material(BoxBatch.LIT)
	m.vertex_color_use_as_albedo = false
	m.albedo_color = LANTERN * 1.25
	cm.material = m
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = cm
	mm.instance_count = LANTERNS
	var span: float = W - 1.6
	for i in LANTERNS:
		var u: float = 2.0 * float(i) / float(LANTERNS - 1) - 1.0
		mm.set_instance_transform(i, Transform3D(Basis(), Vector3(u * span * 0.5, -0.12 * (1.0 - u * u), 0)))
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "Lanterns"
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mmi)
	return root


## World text (own sign, no brand): faces the front (local -Z).
static func _label(n: Node3D, text: String, pos: Vector3, col: Color, px: float, size: int) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font = KitPalette.display(true)
	l.font_size = size
	l.pixel_size = px
	l.modulate = col
	l.outline_size = 4
	l.outline_modulate = Color(0, 0, 0, 0.5)
	l.shaded = false
	l.double_sided = false
	l.position = pos
	l.rotation_degrees.y = 180.0                               # Label3D faces +Z; the front faces local -Z
	n.add_child(l)
	return l
