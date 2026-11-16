extends SceneTree
## T-427: measures the flat face of the T-420 blank signs and of the billboard (front = -Z in the model):
## the largest planar group of front-facing triangles above `min_h` of the height. Prints the rect (centre x/y,
## width, height) and the plane z, to fill MeshyPropCatalog.FACES.
## Usage: godot --headless --path game -s res://tools_dev/probe_meshy_faces_t427.gd

const IDS: Array[String] = ["signs/sign_round_t420", "signs/sign_diamond_t420", "signs/sign_stop_t420",
	"signs/sign_blue_guide_t420", "signs/sign_green_arm_t420", "signs/sign_message_t420", "stage/billboard_t420",
	"stage/vending_t420", "stage/toll_booth_t420"]


func _initialize() -> void:
	for id in IDS:
		var mesh: ArrayMesh = GlbMesh.merged("res://assets/props/meshy_t420/%s.glb" % id)
		var aabb: AABB = mesh.get_aabb()
		var bins: Dictionary = {}       # z (cm) -> [area, AABB]
		for s in mesh.get_surface_count():
			var arr: Array = mesh.surface_get_arrays(s)
			var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
			var n: int = idx.size() / 3 if idx.size() > 0 else v.size() / 3
			for t in n:
				var a: Vector3 = v[idx[t * 3]] if idx.size() > 0 else v[t * 3]
				var b: Vector3 = v[idx[t * 3 + 1]] if idx.size() > 0 else v[t * 3 + 1]
				var c: Vector3 = v[idx[t * 3 + 2]] if idx.size() > 0 else v[t * 3 + 2]
				var cr: Vector3 = (b - a).cross(c - a)
				var area: float = cr.length() * 0.5
				if area < 1e-7:
					continue
				var nn: Vector3 = cr.normalized()
				if absf(nn.z) < 0.93:
					continue
				var key: String = "%s z=%.2f" % ["+Z" if nn.z > 0.0 else "-Z", (a.z + b.z + c.z) / 3.0]
				var box := AABB(a, Vector3.ZERO).expand(b).expand(c)
				if not bins.has(key):
					bins[key] = [0.0, box]
				bins[key][0] = float(bins[key][0]) + area
				bins[key][1] = (bins[key][1] as AABB).merge(box)
		var keys: Array = bins.keys()
		keys.sort_custom(func(x: String, y: String) -> bool: return float(bins[x][0]) > float(bins[y][0]))
		print("== %s aabb=%s" % [id, aabb])
		for k in keys.slice(0, 5):
			var bx: AABB = bins[k][1]
			print("  %s area=%.3f  x %.3f..%.3f  y %.3f..%.3f  (centre %.3f,%.3f size %.3f x %.3f)" % [
				k, float(bins[k][0]),
				bx.position.x, bx.end.x, bx.position.y, bx.end.y, bx.get_center().x, bx.get_center().y, bx.size.x, bx.size.y])
	quit()
