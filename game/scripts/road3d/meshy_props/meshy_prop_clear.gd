class_name MeshyPropClear
extends RefCounted
## T-427: what is already standing beside the road, so the Meshy props never touch it. Built AFTER the rest of the
## scenery: every small mesh copy of the scene (MultiMesh instances, MeshBatch pieces, small meshes, labels) goes
## into a grid of 4 m cells as a world box. Vegetation (trees, palms, bushes, rocks) is "soft": a prop spot may clear
## it (the copy is hidden). Everything else is "hard": the spot is refused. Big meshes (road, terrain, walls,
## carriageways, wires) are skipped here and checked by their layouts (MeshyPropLayout).

const CELL: float = 4.0
const BIG_M: float = 30.0                 # boxes wider than this are not "objects" (road, terrain, long walls)
const SOFT_WORDS: Array[String] = ["tree", "palm", "bush", "rock", "pine", "cedar", "foliage", "grass", "shrub",
	"fern", "grove", "bamboo", "leaf", "leaves"]

var _cells: Dictionary = {}               # Vector2i -> Array[int] (box indices; Array: appended in place)
var _boxes: Array[AABB] = []
var _soft: PackedByteArray = PackedByteArray()
var _refs: Array = []                     # [MultiMeshInstance3D, instance index] or [] (not removable)
var counts: Dictionary = {"hard": 0, "soft": 0, "cleared": 0}
var debug: bool = false                   # keep the source of each box (who blocked a spot: --meshy-log)
var _src: Array[String] = []
var last_hits: Array[String] = []
var allowed: Dictionary = {}              # Vector2i (ACELL grid) -> true: where props may go; {} = everywhere
const ACELL: float = 8.0


## Scans every node under `root` except `skip` (and its children).
func scan(root: Node, skip: Node = null) -> void:
	_walk(root, skip)


func _walk(n: Node, skip: Node) -> void:
	if n == skip:
		return
	if n is Node3D and not (n as Node3D).visible:
		return
	if n is MultiMeshInstance3D:
		_add_multi(n as MultiMeshInstance3D)
	elif n is MeshInstance3D:
		_add_mesh(n as MeshInstance3D)
	elif n is Label3D:
		_add(_world(n as Node3D) * (n as Label3D).get_aabb(), false, [], n)
	for c in n.get_children():
		_walk(c, skip)


static func _world(n: Node3D) -> Transform3D:
	if n.is_inside_tree():
		return n.global_transform
	var t: Transform3D = n.transform
	var p: Node = n.get_parent()
	while p != null:
		if p is Node3D:
			t = (p as Node3D).transform * t
		p = p.get_parent()
	return t


static func is_soft(mesh: Mesh) -> bool:
	if mesh == null:
		return false
	var nm: String = (String(mesh.resource_name) + " " + mesh.resource_path).to_lower()
	for w in SOFT_WORDS:
		if nm.contains(w):
			return true
	return false


func _add_multi(mi: MultiMeshInstance3D) -> void:
	var mm: MultiMesh = mi.multimesh
	if mm == null or mm.mesh == null or mm.transform_format != MultiMesh.TRANSFORM_3D:
		return
	var local: AABB = _aabb(mm.mesh)
	if local.size.y < 0.05:
		return                                        # flat (light pools, paint): never blocks
	var w: Transform3D = _world(mi)
	var soft: bool = is_soft(mm.mesh)
	var n: int = mm.instance_count if mm.visible_instance_count < 0 else mini(mm.visible_instance_count, mm.instance_count)
	var buf: PackedFloat32Array = mm.buffer          # 12 floats per copy (3 x 4 rows), then colour/custom data
	var stride: int = 12 + (4 if mm.use_colors else 0) + (4 if mm.use_custom_data else 0)
	var fast: bool = buf.size() >= n * stride          # the dummy renderer (headless tests) keeps no buffer
	var c: Vector3 = local.get_center()
	var e: Vector3 = local.size * 0.5
	var wb: Basis = w.basis
	var reach: float = (e.length() + c.length()) * maxf(wb.get_scale().x, 1.0) * 1.8   # copy size (trees: x1.8)
	var by_origin: bool = not allowed.is_empty() and reach < ACELL     # small copies: test the origin cell first
	for i in n:
		var o: int = i * stride
		var org: Vector3
		if fast:
			org = Vector3(buf[o + 3], buf[o + 7], buf[o + 11])
		else:
			org = mm.get_instance_transform(i).origin
		if by_origin:
			var wo: Vector3 = w * org
			if not allowed.has(Vector2i(floori(wo.x / ACELL), floori(wo.z / ACELL))):
				continue                              # far from every prop spot (allowed is grown by one cell)
		var b: Basis
		if fast:
			b = Basis(Vector3(buf[o], buf[o + 4], buf[o + 8]), Vector3(buf[o + 1], buf[o + 5], buf[o + 9]),
				Vector3(buf[o + 2], buf[o + 6], buf[o + 10]))
		else:
			b = mm.get_instance_transform(i).basis
		if b.x == Vector3.ZERO and b.y == Vector3.ZERO:
			continue                                  # already cleared
		var centre: Vector3 = w * (b * c + org)
		var m: Basis = wb * b
		var half := Vector3(absf(m.x.x) * e.x + absf(m.y.x) * e.y + absf(m.z.x) * e.z,
			absf(m.x.y) * e.x + absf(m.y.y) * e.y + absf(m.z.y) * e.z,
			absf(m.x.z) * e.x + absf(m.y.z) * e.y + absf(m.z.z) * e.z)
		_add(AABB(centre - half, half * 2.0), soft, [mi, i], mi, by_origin)


func _inside(b: AABB) -> bool:
	if not allowed.is_empty():
		for cx in range(floori(b.position.x / ACELL), floori(b.end.x / ACELL) + 1):
			for cz in range(floori(b.position.z / ACELL), floori(b.end.z / ACELL) + 1):
				if allowed.has(Vector2i(cx, cz)):
					return true
		return false
	return true


func _add_mesh(mi: MeshInstance3D) -> void:
	var w: Transform3D = _world(mi)
	if mi.has_meta("pieces"):                         # MeshBatch: the copies it merged (T-181)
		for it in mi.get_meta("pieces"):
			var m: Mesh = it[0]
			if m != null:
				_add(w * (it[1] as Transform3D) * _aabb(m), false, [], mi)
		return
	if mi.mesh != null and not (mi.mesh is PlaneMesh) and not String(mi.name).to_lower().contains("pool"):
		_add(w * _aabb(mi.mesh), false, [], mi)       # light pools / flat decals do not block


var _aabbs: Dictionary = {}


## Mesh box, cached per mesh (the same kit meshes repeat thousands of times in the MeshBatch pieces).
func _aabb(m: Mesh) -> AABB:
	var b: Variant = _aabbs.get(m)
	if b == null:
		b = m.get_aabb()
		_aabbs[m] = b
	return b


func _add(b: AABB, soft: bool, ref: Array, who: Node = null, checked: bool = false) -> void:
	if b.size.x > BIG_M or b.size.z > BIG_M or (not checked and not _inside(b)):
		return
	if b.size.x > BIG_M or b.size.z > BIG_M or (b.size.x <= 0.0 and b.size.z <= 0.0) or b.size.y < 0.05:
		return                                        # road, terrain, long walls, flat decals (light pools, paint)
	var idx: int = _boxes.size()
	_boxes.append(b)
	_soft.append(1 if soft else 0)
	_refs.append(ref)
	if debug:
		var scr: Script = who.get_parent().get_script() if who != null else null
		_src.append("%s/%s %s %s" % [who.get_parent().name, who.name, scr.resource_path.get_file() if scr != null else "",
			str(b.size.snapped(Vector3.ONE * 0.1))] if who != null else "meshy")
	counts["soft" if soft else "hard"] = int(counts["soft" if soft else "hard"]) + 1
	for cx in range(floori(b.position.x / CELL), floori(b.end.x / CELL) + 1):
		for cz in range(floori(b.position.z / CELL), floori(b.end.z / CELL) + 1):
			var key := Vector2i(cx, cz)
			var arr: Variant = _cells.get(key)
			if arr == null:
				_cells[key] = [idx]
			else:
				(arr as Array).append(idx)


func _keys(b: AABB) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for cx in range(floori(b.position.x / CELL), floori(b.end.x / CELL) + 1):
		for cz in range(floori(b.position.z / CELL), floori(b.end.z / CELL) + 1):
			out.append(Vector2i(cx, cz))
	return out


## Boxes touching `b` (world, grown by `margin` m around): {"hard": int, "soft": PackedInt32Array}.
func query(b: AABB, margin: float = 0.4) -> Dictionary:
	var g: AABB = b.grow(margin)
	var seen: Dictionary = {}
	last_hits.clear()
	var hard: int = 0
	var soft := PackedInt32Array()
	for key in _keys(g):
		if not _cells.has(key):
			continue
		for i in _cells[key]:
			if seen.has(i):
				continue
			seen[i] = true
			if not _boxes[i].intersects(g):
				continue
			if _soft[i] == 1:
				soft.append(i)
			elif _soft[i] == 0:
				hard += 1
				if debug and last_hits.size() < 6:
					last_hits.append(_src[i])
	return {"hard": hard, "soft": soft}


## Adds a box that is now taken (a placed prop), so the next props keep clear of it.
func take(b: AABB) -> void:
	_add(b, false, [])


## Hides the vegetation copies `ids` (zero scale: the MultiMesh keeps its size, nothing is drawn there).
func clear_soft(ids: PackedInt32Array) -> void:
	for i in ids:
		var r: Array = _refs[i]
		if r.is_empty() or _soft[i] == 0:
			continue
		var mi: MultiMeshInstance3D = r[0]
		var xf: Transform3D = mi.multimesh.get_instance_transform(int(r[1]))
		mi.multimesh.set_instance_transform(int(r[1]), Transform3D(Basis().scaled(Vector3.ZERO), xf.origin))
		_soft[i] = 2                                  # cleared: no longer blocks anything
		counts["cleared"] = int(counts["cleared"]) + 1
	# cleared boxes stay in the grid with flag 2: query() skips them (neither hard nor soft)


## Cells (MeshyPropClear.ACELL grid) beside the road stretches where a prop may go: the planned spots +- the
## search (and the work-yard signs before them), laterals 12 to 60 m (8 to 13 m at the toll plaza).
static func cells_for(lay: MeshyPropLayout) -> Dictionary:
	var out: Dictionary = {}
	var path: TrackPath = lay.path
	var L: float = path.track.length_m
	var c: float = ACELL
	for e in MeshyPropThemes.plan(lay.route_id):
		var z0: float = float(e[1]) * L
		var back: float = 360.0 if String(e[0]) == MeshyPropThemes.WORK else 0.0
		var far: float = MeshyPropLayout.SEARCH_M if e.size() > 4 and bool((e[4] as Dictionary).get("barrier", false)) else 0.0
		_mark(path, out, z0 - MeshyPropLayout.SEARCH_M - far - back - 12.0, z0 + MeshyPropLayout.SEARCH_M + far + 12.0, 12.0, 60.0, c)
	if path.track.toll != null:
		_mark(path, out, path.track.toll.z - 12.0, path.track.toll.z + 12.0, 7.0, 13.0, c)
	return out


## Marks the cells of the band (both sides), grown by one cell (MeshyPropClear tests only a copy's centre cell).
static func _mark(path: TrackPath, out: Dictionary, a: float, b: float, lat0: float, lat1: float, c: float) -> void:
	var z: float = maxf(a, 0.0)
	var step: float = c
	while z <= minf(b, path.track.length_m):
		var ctr: Vector3 = path.center_at(z)
		var r: Vector3 = path.right_at(z)
		for side in [-1.0, 1.0]:
			var lat: float = lat0
			while lat <= lat1 + step:
				var p: Vector3 = ctr + r * (side * minf(lat, lat1))
				var cx: int = floori(p.x / c)
				var cz: int = floori(p.z / c)
				for dx in [-1, 0, 1]:
					for dz in [-1, 0, 1]:
						out[Vector2i(cx + dx, cz + dz)] = true
				lat += step
		z += step
