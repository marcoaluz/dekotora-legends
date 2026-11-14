class_name PropCatalog
extends RefCounted
## T-392: the 16 workshop/office props of the T-390 (Meshy, game/assets/props/workshop/<id>.glb + <id>.json): mesh,
## material, box (pivot space, metres, front -Z) and size class. Only visual.

const DIR := "res://assets/props/workshop/"
const IDS: Array[String] = ["air_compressor", "ashtray", "desk_lamp", "enamel_mug", "factory_lamp", "fire_ext", "floor_jack",
		"fuel_jug", "oil_drum", "pegboard", "route_map", "soda_can", "tool_cabinet", "wall_clock", "wall_fan", "worktable"]
## Longest side under this (m) = small prop: never casts a shadow and fades out far away.
const SMALL_M: float = 0.6

static var _meta: Dictionary = {}         # plain JSON data only (a static cache of Resources would leak at exit)


static func exists(id: String) -> bool:
	return IDS.has(id) and ResourceLoader.exists(DIR + id + ".glb")


## Metadata of the T-390 converter (size_m, aabb_min/max, pivot, tris...). {} if missing.
static func meta(id: String) -> Dictionary:
	if not _meta.has(id):
		var path: String = DIR + id + ".json"
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
		_meta[id] = d if d is Dictionary else {}
	return _meta[id]


## Box of the prop in its own (pivot) space.
static func box(id: String) -> AABB:
	var m: Dictionary = meta(id)
	if not m.has("aabb_min"):
		return AABB(Vector3(-0.1, 0.0, -0.1), Vector3(0.2, 0.2, 0.2))
	var lo: Array = m["aabb_min"]
	var hi: Array = m["aabb_max"]
	var a := Vector3(float(lo[0]), float(lo[1]), float(lo[2]))
	return AABB(a, Vector3(float(hi[0]), float(hi[1]), float(hi[2])) - a)


static func is_small(id: String) -> bool:
	var s: Vector3 = box(id).size
	return maxf(s.x, maxf(s.y, s.z)) < SMALL_M


static func tris(id: String) -> int:
	return int(meta(id).get("tris", 0))


## The single mesh of the .glb (its node transform is identity: the converter baked pivot and scale). The scene is
## cached by the ResourceLoader, so every call returns the same Mesh resource (shared by all the copies).
static func mesh(id: String) -> Mesh:
	if not exists(id):
		return null
	var m: Mesh = null
	var n: Node = (load(DIR + id + ".glb") as PackedScene).instantiate()
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		m = (mi as MeshInstance3D).mesh
		break
	n.free()
	return m


## Material of the mesh (one surface per prop).
static func material(id: String) -> Material:
	var m: Mesh = mesh(id)
	return m.surface_get_material(0) if m != null and m.get_surface_count() > 0 else null
