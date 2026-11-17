class_name MeshyPropCatalog
extends RefCounted
## T-427: the 21 T-420 Meshy models used beside the road (6 blank signs + 15 stage objects; the 8 truck details are
## not used here). Sizes come from the .json next to each .glb (Godot axes: +Y up, front -Z, metres, pivot on the
## ground). LOD1 (.glb in lod/) from LOD_M on; each model is culled at its own distance (VIEW_M, scaled by quality).

const ROOT: String = "res://assets/props/meshy_t420/"
const SIGNS: Array[String] = ["sign_round_t420", "sign_diamond_t420", "sign_stop_t420", "sign_blue_guide_t420",
	"sign_green_arm_t420", "sign_message_t420"]
const STAGE: Array[String] = ["cone_t420", "drum_t420", "barricade_t420", "toll_booth_t420", "vending_t420",
	"phone_booth_t420", "street_lamp_t420", "billboard_t420", "container_t420", "tire_stack_t420", "sand_dune_t420",
	"jersey_t420", "stone_lantern_t420", "shrine_t420", "crates_t420"]
## Cull distance (m, medium quality) by size: small objects vanish early, big ones are seen from far.
const VIEW_M: Dictionary = {
	"cone_t420": 140.0, "drum_t420": 160.0, "barricade_t420": 170.0, "stone_lantern_t420": 200.0,
	"tire_stack_t420": 200.0, "crates_t420": 230.0, "vending_t420": 220.0, "phone_booth_t420": 240.0,
	"jersey_t420": 220.0, "sand_dune_t420": 260.0, "shrine_t420": 280.0, "toll_booth_t420": 320.0,
	"container_t420": 380.0, "street_lamp_t420": 360.0, "billboard_t420": 520.0,
	"sign_round_t420": 260.0, "sign_diamond_t420": 280.0, "sign_stop_t420": 240.0, "sign_blue_guide_t420": 320.0,
	"sign_green_arm_t420": 420.0, "sign_message_t420": 340.0,
}
const LOD_M: float = 55.0                    # LOD0 up to here (medium/high); LOD1 from here to the cull distance
const LOD_M_LOW: float = 35.0
## Flat face of the blank signs and of the billboard, measured on the mesh (tools_dev/probe_meshy_faces_t427.gd):
## centre (x, y) and size (w, h) in model metres, `z` = the front plane (front = -Z). Text/pictograms go a hair
## in front of it.
const FACES: Dictionary = {
	"sign_round_t420": {"c": Vector2(0.0, 2.50), "s": Vector2(0.75, 0.75), "z": -0.065},
	"sign_diamond_t420": {"c": Vector2(0.0, 2.184), "s": Vector2(1.63, 1.63), "z": -0.025},
	"sign_stop_t420": {"c": Vector2(0.0, 2.27), "s": Vector2(0.70, 0.40), "z": -0.125},
	"sign_blue_guide_t420": {"c": Vector2(-0.01, 1.314), "s": Vector2(2.23, 0.73), "z": -0.09},
	"sign_green_arm_t420": {"c": Vector2(0.46, 4.153), "s": Vector2(5.16, 3.53), "z": -0.125},
	"sign_message_t420": {"c": Vector2(0.0, 2.094), "s": Vector2(3.09, 2.49), "z": 0.17},
	"billboard_t420": {"c": Vector2(-0.012, 3.670), "s": Vector2(7.39, 3.41), "z": -0.985},
}

static var _info: Dictionary = {}
static var _meshes: Dictionary = {}


static func dir_of(id: String) -> String:
	return ROOT + ("signs/" if id in SIGNS else ("truck/" if id.begins_with("truck_") else "stage/"))


static func all_ids() -> Array[String]:
	var out: Array[String] = []
	out.append_array(SIGNS)
	out.append_array(STAGE)
	return out


## The .json of the model (size_m, lod1, tris...); {} when missing.
static func info(id: String) -> Dictionary:
	if _info.has(id):
		return _info[id]
	var p: String = dir_of(id) + id + ".json"
	var d: Dictionary = {}
	if FileAccess.file_exists(p):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
		if parsed is Dictionary:
			d = parsed
	_info[id] = d
	return d


static func available(id: String) -> bool:
	return ResourceLoader.exists(dir_of(id) + id + ".glb")


## Size (x width, y height, z depth) in metres.
static func size(id: String) -> Vector3:
	var s: Array = info(id).get("size_m", [1.0, 1.0, 1.0])
	return Vector3(float(s[0]), float(s[1]), float(s[2]))


## Model-space box (from the .json: min/max; the street lamp pivot is the pole axis, not the box centre).
static func box(id: String) -> AABB:
	var d: Dictionary = info(id)
	if not d.has("aabb_min"):
		var s: Vector3 = size(id)
		return AABB(Vector3(-s.x * 0.5, 0.0, -s.z * 0.5), s)
	var a: Array = d["aabb_min"]
	var b: Array = d["aabb_max"]
	var lo := Vector3(float(a[0]), float(a[1]), float(a[2]))
	return AABB(lo, Vector3(float(b[0]), float(b[1]), float(b[2])) - lo)


static func mesh(id: String) -> Mesh:
	return _load(dir_of(id) + id + ".glb")


## LOD1 mesh (null when the .glb is missing).
static func mesh_far(id: String) -> Mesh:
	var p: String = dir_of(id) + "lod/" + id + "_lod1.glb"
	return _load(p) if ResourceLoader.exists(p) else null


## Starts loading the models of `ids` (and their LOD1) on a thread; mesh() picks them up later. T-445: no sub-threads
## (with them a load() on the main thread could wait for the whole batch).
static func prefetch(ids: Array[String]) -> void:
	for id in ids:
		for p in [dir_of(id) + id + ".glb", dir_of(id) + "lod/" + id + "_lod1.glb"]:
			if not _meshes.has(p) and ResourceLoader.exists(p) 					and ResourceLoader.load_threaded_get_status(p) == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
				ResourceLoader.load_threaded_request(p, "PackedScene", false)


## The mesh of a one-node .glb as imported (no copy: the T-420 models have one MeshInstance3D at the origin);
## GlbMesh.merged (copies and bakes the node transform) otherwise.
static func _load(p: String) -> Mesh:
	if _meshes.has(p):
		return _meshes[p]
	var out: Mesh = null
	var ps: PackedScene
	if ResourceLoader.load_threaded_get_status(p) != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		ps = ResourceLoader.load_threaded_get(p) as PackedScene      # prefetched (waits if still loading)
	else:
		ps = load(p) as PackedScene
	if ps != null:
		var root: Node = ps.instantiate()
		var found: Array = []
		_find(root, Transform3D.IDENTITY, found)
		if found.size() == 1 and (found[0][1] as Transform3D).is_equal_approx(Transform3D.IDENTITY):
			out = (found[0][0] as MeshInstance3D).mesh
			if out != null and out.resource_name == "":
				out.resource_name = p
		root.free()
	if out == null:
		out = GlbMesh.merged(p)
	_meshes[p] = out
	return out


static func _find(n: Node, xf: Transform3D, out: Array) -> void:
	var t: Transform3D = xf * (n as Node3D).transform if n is Node3D else xf
	if n is MeshInstance3D:
		out.append([n, t])
	for c in n.get_children():
		_find(c, t, out)


## Cull distance for a quality (0 low: 70 %, 1 medium, 2+ high: 125 %).
static func view_m(id: String, quality: int) -> float:
	var k: float = 0.7 if quality <= 0 else (1.0 if quality == 1 else 1.25)
	return float(VIEW_M.get(id, 250.0)) * k


static func lod_m(quality: int) -> float:
	return LOD_M_LOW if quality <= 0 else (LOD_M if quality <= 2 else LOD_M * 1.6)
