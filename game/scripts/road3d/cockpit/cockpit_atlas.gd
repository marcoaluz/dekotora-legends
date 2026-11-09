class_name CockpitAtlas
extends RefCounted
## T-348: cells of the interior label atlas (assets/textures/interior/interior_atlas_t348.json, shared with the
## Blender kit and the drawing tool tools_dev/make_interior_atlas_t348.gd).

const PATH := "res://assets/textures/interior/interior_atlas_t348.json"

static var _cells: Dictionary = {}
static var _size := Vector2(512, 512)


static func cells() -> Dictionary:
	if _cells.is_empty() and FileAccess.file_exists(PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if d is Dictionary:
			_cells = (d as Dictionary).get("cells", {})
			var sz: Array = (d as Dictionary).get("size", [512, 512])
			_size = Vector2(float(sz[0]), float(sz[1]))
	return _cells


## UVs of a cell for a quad bl, br, tr, tl (Godot UV: origin at the top-left).
static func uv(cell: String) -> Array:
	var a: Array = cells().get(cell, [496, 496, 16, 16])
	var x0: float = (float(a[0]) + 0.5) / _size.x
	var y0: float = (float(a[1]) + 0.5) / _size.y
	var x1: float = (float(a[0]) + float(a[2]) - 0.5) / _size.x
	var y1: float = (float(a[1]) + float(a[3]) - 0.5) / _size.y
	return [Vector2(x0, y1), Vector2(x1, y1), Vector2(x1, y0), Vector2(x0, y0)]
