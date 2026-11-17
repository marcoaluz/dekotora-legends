class_name FinishGantry
extends Node3D
## T-446: the finish gantry at the line (only drawn; the simulation does not know it). Dekotora style: two chrome
## lattice towers on black-lacquer plinths with a vertical andon (ゴール) and a lacquer banner each, checkered flags
## on top, a lacquer beam with a checkered band and cyan neon underneath, the sign board with the stepped chrome frame
## and the race word of the language (Tr "race.arrival_gate"), the crest with the name of the game, chasing bulbs
## everywhere, the checkered line painted on the road and, at night, a light pool on the asphalt.
## Cost: 2 meshes (structure + lights) + 5 labels + the pool at night (medium quality and up) = 7-8 draw calls,
## ~9 k triangles, no texture, no real light. Built in local coordinates (GantryMesh: X right, Y up, +Z toward the
## driver) and placed with the yaw of the road at the line.

const HALF: float = RoadMesh.BARRIER_IN + 1.2   # tower centres (the old posts were here)
const TOWER_W: float = 1.1
const TOWER_TOP: float = 13.6
const CLEAR: float = 7.2                        # underside of the beam
const BEAM_TOP: float = 8.7
const BOARD_Y0: float = 9.0
const BOARD_Y1: float = 12.6
const BOARD_HALF: float = 12.9
const LIGHTS_VIEW_M: float = 900.0
const LABEL_VIEW_M: float = 700.0
const POOL_VIEW_M: float = 320.0

var structure := GantryMesh.new()
var lights := GantryMesh.new()
var labels: Array[Label3D] = []
var pool: MeshInstance3D = null
var _night: bool = false
var _phase: float = 0.0


func build(path: TrackPath, z: float, tod: TimeOfDay, quality: int) -> void:
	transform = Transform3D(Basis(Vector3.UP, path.yaw_at(z)), path.world_point(z, 0.0, 0.0))
	_night = FinishGantryLook.day_of(tod) < 0.5
	for side in [-1.0, 1.0]:
		_tower(side)
	_beam()
	_board()
	_crest()
	_road_line()
	_add_mesh(structure.commit(), FinishGantryLook.structure(tod), 0.0)
	_add_mesh(lights.commit(), FinishGantryLook.lights(tod), LIGHTS_VIEW_M)
	_labels()
	if _night and quality >= 1:
		_pool(tod)


func _add_mesh(mesh: ArrayMesh, mat: Material, view: float) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = view
	add_child(mi)


## Lattice tower: 4 chrome tubes, rings and zig-zag bracing, plinth, cap with a beacon and a checkered flag,
## andon on the face toward the driver and a lacquer banner on the outer face.
func _tower(side: float) -> void:
	var cx: float = side * HALF
	var h: float = TOWER_W * 0.5 - 0.05
	var L := FinishGantryLook
	structure.box(Vector3(cx, -0.55, 0.0), Vector3(1.7, 2.9, 1.7), L.LACQUER_BLACK, GantryMesh.LACQUER, 63 - 8)   # into the ground
	structure.box(Vector3(cx, 0.8, 0.0), Vector3(1.76, 0.12, 1.76), L.GOLD, GantryMesh.CHROME, 63 - 8)
	structure.box(Vector3(cx, 0.95, 0.0), Vector3(1.3, 0.1, 1.3), L.CHROME, GantryMesh.CHROME, 63 - 8)
	var corners: Array[Vector3] = [Vector3(cx - h, 0, -h), Vector3(cx + h, 0, -h), Vector3(cx + h, 0, h), Vector3(cx - h, 0, h)]
	for c in corners:
		structure.tube(c + Vector3.UP * 1.0, c + Vector3.UP * TOWER_TOP, 0.085, 6, L.CHROME, GantryMesh.CHROME)
	var levels: int = 11
	for k in levels + 1:
		var y: float = lerpf(1.1, TOWER_TOP - 0.1, float(k) / float(levels))
		for i in 4:
			var a: Vector3 = corners[i] + Vector3.UP * y
			var b: Vector3 = corners[(i + 1) % 4] + Vector3.UP * y
			structure.bar(a, b, 0.08, L.CHROME_DARK, GantryMesh.CHROME)
			if k < levels:
				var y2: float = lerpf(1.1, TOWER_TOP - 0.1, float(k + 1) / float(levels))
				if k % 2 == 0:
					structure.bar(a, corners[(i + 1) % 4] + Vector3.UP * y2, 0.06, L.CHROME_DARK, GantryMesh.CHROME)
				else:
					structure.bar(b, corners[i] + Vector3.UP * y2, 0.06, L.CHROME_DARK, GantryMesh.CHROME)
	var top := Vector3(cx, TOWER_TOP, 0.0)
	structure.box(top + Vector3.UP * 0.12, Vector3(1.4, 0.24, 1.4), L.CHROME, GantryMesh.CHROME)
	structure.box(top + Vector3.UP * 0.32, Vector3(0.9, 0.16, 0.9), L.GOLD, GantryMesh.CHROME)
	lights.bulb(top + Vector3.UP * 0.62, 0.24, L.BULB_AMBER if side < 0.0 else L.NEON_PINK, 0.0, GantryMesh.NEON)
	var pole: Vector3 = top + Vector3(side * 0.35, 0.4, -0.35)
	structure.tube(pole, pole + Vector3.UP * 2.7, 0.045, 5, L.CHROME, GantryMesh.CHROME)
	var fsize := Vector2(1.8, 1.15)
	var fo: Vector3 = pole + Vector3(0.0 if side > 0.0 else -fsize.x, 2.65, 0.0)
	structure.cloth(fo, fsize, 6, 4, _flag_paint, "left" if side > 0.0 else "right", side * 1.7)
	_andon(cx)
	_banner(side, cx)
	var zf: float = h + 0.13                            # bulbs on the two front edges of the tower
	var yb: float = 1.3
	var ph: float = 0.0
	while yb < TOWER_TOP - 0.2:
		lights.bulb(Vector3(cx + side * h, yb, zf), 0.065, L.BULB_WARM, ph)
		if yb < CLEAR - 0.3 or yb > BOARD_Y0 - 0.1:
			lights.bulb(Vector3(cx - side * h, yb, zf), 0.065, L.BULB_WARM, ph)
		yb += 0.55
		ph += 1.0


## Vertical andon on the front of the tower (red lacquer box, chrome rim, bulbs on the edge; text in _labels).
func _andon(cx: float) -> void:
	var L := FinishGantryLook
	var z: float = TOWER_W * 0.5 + 0.18
	structure.box(Vector3(cx, 4.2, z), Vector3(1.0, 4.5, 0.3), L.CHROME, GantryMesh.CHROME)
	structure.box(Vector3(cx, 4.2, z + 0.16), Vector3(0.84, 4.3, 0.04), L.LACQUER_RED, GantryMesh.LACQUER, 16)
	lights.bulb_frame(cx - 0.5, cx + 0.5, 1.95, 6.45, z + 0.17, 0.42, 0.055, L.BULB_WARM, 0.0)


## Lacquer banner hanging from an arm on the outer face of the tower, high (out of the side cut of the finish).
func _banner(side: float, cx: float) -> void:
	var L := FinishGantryLook
	var x0: float = cx + side * (TOWER_W * 0.5)
	var x1: float = x0 + side * 1.25
	structure.bar(Vector3(x0, 13.05, 0.0), Vector3(x1, 13.05, 0.0), 0.08, L.GOLD, GantryMesh.CHROME)
	var o := Vector3(minf(x0, x1) + 0.2, 13.0, 0.0)
	structure.cloth(o, Vector2(0.85, 3.4), 2, 8, _banner_paint, "top", side * 0.9)


static func _flag_paint(ix: int, iy: int) -> Color:
	return FinishGantryLook.WHITE if (ix + iy) % 2 == 0 else FinishGantryLook.INK


static func _banner_paint(ix: int, iy: int) -> Color:
	if iy == 0 or iy == 7:
		return FinishGantryLook.GOLD_DARK
	if iy >= 3 and iy <= 4:
		return FinishGantryLook.WHITE if (ix + iy) % 2 == 0 else FinishGantryLook.INK
	return FinishGantryLook.RED


## Beam between the towers: black lacquer, chrome edges, checkered band on both faces, cyan neon underneath,
## amber bulbs on the edges.
func _beam() -> void:
	var L := FinishGantryLook
	var w: float = (HALF - TOWER_W * 0.5) * 2.0
	var yc: float = (CLEAR + BEAM_TOP) * 0.5
	structure.box(Vector3(0.0, yc, 0.0), Vector3(w, BEAM_TOP - CLEAR, 1.1), L.LACQUER_BLACK, GantryMesh.LACQUER)
	for zs in [-1.0, 1.0]:
		for y in [CLEAR + 0.04, BEAM_TOP - 0.04]:
			structure.box(Vector3(0.0, y, zs * 0.58), Vector3(w, 0.12, 0.1), L.CHROME, GantryMesh.CHROME)
		var n: int = 45
		var sq: float = (w - 0.4) / float(n)
		for row in 2:
			for i in n:
				if (i + row) % 2 == 0:
					var x: float = -w * 0.5 + 0.2 + sq * (float(i) + 0.5)
					var y2: float = yc + (0.3 if row == 0 else -0.3)
					lights.strip(Vector3(x, y2, zs * 0.56), Vector3(sq, 0.6, 0.02), L.WHITE, 0.0, GantryMesh.FLAT,
						16 if zs > 0.0 else 32)
		lights.strip(Vector3(0.0, CLEAR - 0.04, zs * 0.33), Vector3(w - 0.6, 0.06, 0.07), L.NEON_CYAN, 0.0, GantryMesh.NEON)
		var xb: float = -w * 0.5 + 0.3
		var ph: float = 0.0
		while xb < w * 0.5 - 0.2:
			lights.bulb(Vector3(xb, CLEAR - 0.1, zs * 0.62), 0.06, L.BULB_AMBER, ph)
			if zs > 0.0:
				lights.bulb(Vector3(xb, BEAM_TOP + 0.1, zs * 0.62), 0.06, L.BULB_AMBER, ph + 3.0)
			xb += 0.6
			ph += 1.0
	for sx in [-11.5, -6.0, 6.0, 11.5]:                 # struts holding the board
		structure.tube(Vector3(sx, BEAM_TOP, 0.0), Vector3(sx, BOARD_Y0, 0.0), 0.09, 6, L.CHROME, GantryMesh.CHROME)


## Sign board: lacquer box, stepped chrome frame + gold inner frame, chasing bulbs and checkered flags, both faces.
func _board() -> void:
	var L := FinishGantryLook
	var yc: float = (BOARD_Y0 + BOARD_Y1) * 0.5
	var hh: float = (BOARD_Y1 - BOARD_Y0) * 0.5
	structure.box(Vector3(0.0, yc, 0.0), Vector3(BOARD_HALF * 2.0, hh * 2.0, 0.6), L.LACQUER_BLACK, GantryMesh.LACQUER)
	for zs in [-1.0, 1.0]:
		var z: float = zs * 0.32
		for y in [BOARD_Y0, BOARD_Y1]:
			structure.box(Vector3(0.0, y, z), Vector3(BOARD_HALF * 2.0 + 0.4, 0.3, 0.2), L.CHROME, GantryMesh.CHROME)
			structure.box(Vector3(0.0, y + (0.32 if y < yc else -0.32), z + zs * 0.02), Vector3(BOARD_HALF * 2.0 - 0.9, 0.08, 0.1),
				L.GOLD, GantryMesh.CHROME)
		for x in [-BOARD_HALF, BOARD_HALF]:
			structure.box(Vector3(x, yc, z), Vector3(0.3, hh * 2.0 + 0.3, 0.2), L.CHROME, GantryMesh.CHROME)
			structure.box(Vector3(x - signf(x) * 0.55, yc, z + zs * 0.02), Vector3(0.08, hh * 2.0 - 0.56, 0.1), L.GOLD, GantryMesh.CHROME)
		_phase = lights.bulb_frame(-BOARD_HALF + 0.3, BOARD_HALF - 0.3, BOARD_Y0 + 0.2, BOARD_Y1 - 0.2, zs * 0.43, 0.5, 0.07,
			L.BULB_WARM, _phase)
		for fx in [-9.7, 9.7]:                              # checkered flags beside the word
			for r in 4:
				for c in 5:
					if (r + c) % 2 == 0:
						lights.strip(Vector3(fx + (float(c) - 2.0) * 0.5, yc + (float(r) - 1.5) * 0.5, zs * 0.31),
							Vector3(0.5, 0.5, 0.02), L.WHITE, 0.0, GantryMesh.FLAT, 16 if zs > 0.0 else 32)


## Crest on top of the board with the name of the game: chrome step, red lacquer plate, chrome frame, pink neon.
func _crest() -> void:
	var L := FinishGantryLook
	structure.box(Vector3(0.0, BOARD_Y1 + 0.27, 0.0), Vector3(13.0, 0.24, 0.7), L.CHROME, GantryMesh.CHROME)
	structure.box(Vector3(0.0, 13.55, 0.0), Vector3(10.0, 1.3, 0.45), L.LACQUER_RED, GantryMesh.LACQUER)
	structure.box(Vector3(0.0, 14.27, 0.0), Vector3(10.5, 0.16, 0.55), L.CHROME, GantryMesh.CHROME)
	for x in [-5.1, 5.1]:
		structure.box(Vector3(x, 13.55, 0.0), Vector3(0.2, 1.46, 0.55), L.CHROME, GantryMesh.CHROME)
	structure.box(Vector3(0.0, 14.55, 0.0), Vector3(1.4, 0.4, 0.3), L.GOLD, GantryMesh.CHROME)
	for zs in [-1.0, 1.0]:
		var z: float = zs * 0.255
		for y in [13.0, 14.1]:
			lights.strip(Vector3(0.0, y, z), Vector3(9.7, 0.06, 0.06), L.NEON_PINK, 0.0, GantryMesh.NEON)
		for x in [-4.85, 4.85]:
			lights.strip(Vector3(x, 13.55, z), Vector3(0.06, 1.16, 0.06), L.NEON_PINK, 0.0, GantryMesh.NEON)


## Checkered finish line painted across the road (white squares only; the asphalt is the dark ones).
func _road_line() -> void:
	var sq: float = 0.8
	var n: int = 32
	for row in 3:
		for i in n:
			if (i + row) % 2 == 0:
				var x: float = (float(i) - float(n) * 0.5 + 0.5) * sq
				structure.box(Vector3(x, 0.025, (1.0 - float(row)) * sq), Vector3(sq, 0.01, sq),
					FinishGantryLook.WHITE * 0.92, GantryMesh.MATTE, 4)


func _labels() -> void:
	var L := FinishGantryLook
	var display: Font = load("res://assets/fonts/SairaExtraCondensed-Black.ttf") as Font
	var jp: Font = load("res://assets/fonts/NotoSansJP.ttf") as Font
	var glow: float = 1.7 if _night else 1.0
	var yc: float = (BOARD_Y0 + BOARD_Y1) * 0.5
	var gold: Color = L.SIGN_GOLD.lerp(L.BULB_AMBER, 0.45) if _night else L.SIGN_GOLD     # stays gold under the bloom
	_label(Tr.t("race.arrival_gate"), display, 168, 0.02, Vector3(0.0, yc - 0.1, 0.335), 0.0, gold * glow)
	_label(Tr.t("game.title"), display, 120, 0.0095, Vector3(0.0, 13.53, 0.235), 0.0, Color("#fff0a8") * glow)
	_label(Tr.t("game.title"), display, 168, 0.016, Vector3(0.0, yc - 0.1, -0.335), PI, L.NEON_PINK.lerp(Color.WHITE, 0.25) * glow)
	for side in [-1.0, 1.0]:
		_label("ゴ\n丨\nル", jp, 96, 0.0115, Vector3(side * HALF, 4.2, TOWER_W * 0.5 + 0.42), 0.0, Color("#fff0a8") * glow)


func _label(text: String, font: Font, size: int, px: float, pos: Vector3, rot_y: float, col: Color) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font = font
	l.font_size = size
	l.pixel_size = px
	l.modulate = col
	l.outline_size = 0
	l.shaded = false
	l.double_sided = false
	l.line_spacing = -18.0 if "\n" in text else 0.0
	l.position = pos
	l.rotation.y = rot_y
	l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	l.visibility_range_end = LABEL_VIEW_M
	add_child(l)
	labels.append(l)
	return l


## Night: light of the gantry on the asphalt (additive quad, no real light).
func _pool(tod: TimeOfDay) -> void:
	var pm := PlaneMesh.new()
	pm.size = Vector2(30.0, 18.0)
	pool = MeshInstance3D.new()
	pool.mesh = pm
	pool.material_override = FinishGantryLook.pool(tod)
	pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pool.position = Vector3(0.0, 0.06, 0.0)
	pool.visibility_range_end = POOL_VIEW_M
	add_child(pool)


## Triangles of the gantry (tests / log).
func triangles() -> int:
	return structure.tri_count() + lights.tri_count()
