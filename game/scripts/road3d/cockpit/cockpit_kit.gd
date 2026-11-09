class_name CockpitKit
extends RefCounted
## T-348: the interior kit made in Blender (blender/scripts/build_t348_interior.py): one .glb with one mesh per
## module (instrument cowl, centre stack, vents, door hardware, seat, sun visor, interior mirror, amulet, things on the
## dash...), with the ambient occlusion baked in the vertex colour and materials named by region / key. The cab is
## still sized by code for each cab (CockpitLayout); the modules are placed on it (CockpitProps) and merged into the
## shell mesh by material (one draw call per material, not per module).

const PATH := "res://assets/vehicles/dekotora/interior/interior_kit_t348.glb"
const INFO := "res://assets/vehicles/dekotora/interior/interior_kit_t348.json"

var modules: Dictionary = {}              # name -> Array of [key, arrays]
var info: Dictionary = {}


static func load_kit() -> CockpitKit:
	if not ResourceLoader.exists(PATH):
		return null
	var ps: PackedScene = load(PATH) as PackedScene
	if ps == null:
		return null
	var k := CockpitKit.new()
	var root: Node = ps.instantiate()
	k._collect(root)
	root.free()
	if FileAccess.file_exists(INFO):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(INFO))
		if d is Dictionary:
			k.info = (d as Dictionary).get("modules", {})
	return k


func _collect(n: Node) -> void:
	var mi: MeshInstance3D = n as MeshInstance3D
	if mi != null and mi.mesh != null and String(mi.name).begins_with("M_"):
		var surfs: Array = []
		for s in mi.mesh.get_surface_count():
			var m: Material = mi.mesh.surface_get_material(s)
			var key: String = m.resource_name.get_slice(".", 0) if m != null else "dash"
			surfs.append([key, mi.mesh.surface_get_arrays(s)])
		modules[String(mi.name).substr(2)] = surfs
	for c in n.get_children():
		_collect(c)


## T-348: a single-mesh .glb of the cab (hand_t348, wheel_t348): [[key, arrays], ...] ([] when missing) and its
## info file (same name, .json).
static func load_single(path: String) -> Array:
	if not ResourceLoader.exists(path):
		return []
	var ps: PackedScene = load(path) as PackedScene
	if ps == null:
		return []
	var k := CockpitKit.new()
	var root: Node = ps.instantiate()
	k._collect(root)
	root.free()
	return k.modules.values()[0] if not k.modules.is_empty() else []


static func info_of(path: String) -> Dictionary:
	var j: String = path.get_basename() + ".json"
	if not FileAccess.file_exists(j):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(j))
	return d if d is Dictionary else {}


static func place_single(mb: CockpitMesh, surfs: Array, at: Transform3D, remap: Dictionary = {}) -> void:
	for s in surfs:
		mb.add_arrays(String(remap.get(String(s[0]), String(s[0]))), s[1], at)


func has(module: String) -> bool:
	return modules.has(module)


## Merges `module` into the builder at `at` (cab space). `remap` changes keys (e.g. {"liner": "tufted"}).
func place(mb: CockpitMesh, module: String, at: Transform3D, remap: Dictionary = {}) -> int:
	var before: int = mb.tris
	for s in modules.get(module, []):
		var key: String = s[0]
		mb.add_arrays(String(remap.get(key, key)), s[1], at)
	return mb.tris - before


## Triangles of a module as exported (info file).
func tris_of(module: String) -> int:
	return int((info.get(module, {}) as Dictionary).get("tris", 0))
