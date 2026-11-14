class_name PropFrame
extends RefCounted
## T-392: the code-built pieces of the garage workshop, in ONE mesh and ONE material (1 draw call): the free-standing
## steel tool wall (the props hang on it), the metal shelf (the Meshy shelf did not survive the decimation, T-390: 4 blue
## uprights + 4 galvanised decks, with a patch of the Meshy shelf texture, shelf_t392_albedo.jpg) and the cables of the
## hanging lamps up to the roof trusses. Vertex colour tints the texture (blue uprights, grey decks, painted wall).

const TEX := "res://assets/props/workshop/shelf_t392_albedo.jpg"
const TILE_M: float = 0.6                          # texture repeat (m)
const LAMP_TOP: float = 3.7                        # y of the top of the lamp chains (the cable goes up from here)
const ROOF_Y: float = 12.7                         # under the roof trusses of the hall
## Shelf: back on the tool wall, centred on SHELF_Z; width (z), height, depth (x); 4 decks (a jug fits between two).
const SHELF_Z: float = -8.85
const SHELF_SIZE := Vector3(0.45, 1.85, 1.2)
const SHELF_DECKS: int = 4
const POST: float = 0.045
const C_WALL := Color(0.40, 0.43, 0.45)
const C_RAIL := Color(0.16, 0.17, 0.19)
const C_BLUE := Color(0.153, 0.265, 0.406) * 1.5   # mean of the painted uprights of the Meshy shelf (build_t392_props_tex.py)
const C_DECK := Color(0.72, 0.72, 0.74)
const C_CABLE := Color(0.05, 0.05, 0.05)


## Boxes (world, garage) of every piece: [{"name", "box": AABB, "col": Color}]. Also used by the overlap tests.
static func pieces(lamp_z: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var wx: float = PropLayout.WALL_X
	var z0: float = PropLayout.WALL_Z.x
	var z1: float = PropLayout.WALL_Z.y
	var t: float = PropLayout.WALL_T
	var h: float = PropLayout.WALL_H
	out.append({"name": "wall", "box": AABB(Vector3(wx - t, 0.06, z0), Vector3(t, h - 0.12, z1 - z0)), "col": C_WALL})
	out.append({"name": "rail_low", "box": AABB(Vector3(wx - t - 0.01, 0.0, z0), Vector3(t + 0.02, 0.06, z1 - z0)), "col": C_RAIL})
	out.append({"name": "rail_top", "box": AABB(Vector3(wx - t - 0.01, h - 0.06, z0), Vector3(t + 0.02, 0.06, z1 - z0)), "col": C_RAIL})
	for z in [z0, z1 - 0.08]:                                # end posts and the feet behind the wall (it stands alone)
		out.append({"name": "post", "box": AABB(Vector3(wx - t - 0.02, 0.0, z), Vector3(t + 0.04, h, 0.08)), "col": C_RAIL})
		out.append({"name": "foot", "box": AABB(Vector3(wx - t - 0.7, 0.0, z), Vector3(0.7, 0.08, 0.08)), "col": C_RAIL})
	var sb: AABB = shelf_box()
	for sx in [0, 1]:
		for sz in [0, 1]:
			var p := Vector3(sb.position.x + sx * (sb.size.x - POST), 0.0, sb.position.z + sz * (sb.size.z - POST))
			out.append({"name": "shelf_post", "box": AABB(p, Vector3(POST, sb.size.y, POST)), "col": C_BLUE})
	for k in SHELF_DECKS:
		var y: float = deck_top(k)
		out.append({"name": "shelf_deck", "box": AABB(Vector3(sb.position.x, y - 0.03, sb.position.z), Vector3(sb.size.x, 0.03, sb.size.z)), "col": C_DECK})
	for z in lamp_z:
		out.append({"name": "cable", "box": AABB(Vector3(wx + 1.1 - 0.008, LAMP_TOP, float(z) - 0.008), Vector3(0.016, ROOF_Y - LAMP_TOP, 0.016)), "col": C_CABLE})
	return out


## Top of deck `k` (0 = bottom), world y.
static func deck_top(k: int) -> float:
	return 0.12 + k * (SHELF_SIZE.y - 0.16) / float(SHELF_DECKS - 1)


## Whole shelf (world).
static func shelf_box() -> AABB:
	var x0: float = PropLayout.WALL_X + PropLayout.GAP
	return AABB(Vector3(x0, 0.0, SHELF_Z - SHELF_SIZE.z * 0.5), SHELF_SIZE)


## Boxes used by the clearance tests and the camera guard (every welded piece: things stand ON the shelf decks).
static func solid_boxes(lamp_z: Array) -> Array[AABB]:
	var out: Array[AABB] = []
	for d in pieces(lamp_z):
		out.append(d["box"])
	return out


static func mesh(lamp_z: Array) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for d in pieces(lamp_z):
		_box(st, d["box"], d["col"])
	st.generate_normals()
	return st.commit()


static func material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(TEX) as Texture2D if ResourceLoader.exists(TEX) else null
	m.albedo_color = Color(1.5, 1.5, 1.5)            # the texture is ~0.45 grey: the vertex colour sets the real tone
	m.vertex_color_use_as_albedo = true
	m.metallic = 0.35
	m.roughness = 0.62
	return m


## 6 faces with flat normals and world-planar UVs (TILE_M per repeat).
static func _box(st: SurfaceTool, b: AABB, col: Color) -> void:
	var lo: Vector3 = b.position
	var hi: Vector3 = b.end
	var faces: Array = [
		[Vector3(hi.x, lo.y, lo.z), Vector3(hi.x, hi.y, lo.z), Vector3(hi.x, hi.y, hi.z), Vector3(hi.x, lo.y, hi.z)],   # +X
		[Vector3(lo.x, lo.y, hi.z), Vector3(lo.x, hi.y, hi.z), Vector3(lo.x, hi.y, lo.z), Vector3(lo.x, lo.y, lo.z)],   # -X
		[Vector3(lo.x, hi.y, lo.z), Vector3(lo.x, hi.y, hi.z), Vector3(hi.x, hi.y, hi.z), Vector3(hi.x, hi.y, lo.z)],   # +Y
		[Vector3(lo.x, lo.y, hi.z), Vector3(lo.x, lo.y, lo.z), Vector3(hi.x, lo.y, lo.z), Vector3(hi.x, lo.y, hi.z)],   # -Y
		[Vector3(hi.x, lo.y, hi.z), Vector3(hi.x, hi.y, hi.z), Vector3(lo.x, hi.y, hi.z), Vector3(lo.x, lo.y, hi.z)],   # +Z
		[Vector3(lo.x, lo.y, lo.z), Vector3(lo.x, hi.y, lo.z), Vector3(hi.x, hi.y, lo.z), Vector3(hi.x, lo.y, lo.z)],   # -Z
	]
	for fi in faces.size():
		var q: Array = faces[fi]
		var axis: int = fi / 2
		var uv: Array[Vector2] = []
		for v in q:
			var p: Vector3 = v
			var u: Vector2 = Vector2(p.z, p.y) if axis == 0 else (Vector2(p.x, p.z) if axis == 1 else Vector2(p.x, p.y))
			uv.append(u / TILE_M)
		for i in [0, 2, 1, 0, 3, 2]:                       # quads are counter-clockwise seen from outside; Godot's front = clockwise
			st.set_color(col)
			st.set_uv(uv[i])
			st.add_vertex(q[i])
