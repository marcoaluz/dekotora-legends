class_name PropDecor
extends Node3D
## T-392: the workshop/office decoration made of the T-390 props, laid out by PropLayout ("garage" = the hall of the
## garage around the turntable, "office" = the route-map terrace of the Campaign in the menu yard).
## Cheap on purpose: a prop used more than once is ONE MultiMeshInstance3D (1 draw call for all copies); the code-built
## tool wall + shelf + lamp cables is one mesh (PropFrame); small props never cast shadows and fade out far away; only the
## big floor pieces cast shadows, and only on the PC; the lamp light comes from the game (OmniLight, PC only; the Meshy
## emission was dropped). Phone (quality <= 1): fewer props, lower LOD, no extra light.
## Specials: the wall clock shows the real time (WallClock), the route map shows OUR Japan map (RouteMapFace) and can be
## clicked (`map_hit`); the wall fan does not turn (one fused mesh in the Meshy model: documented in the T-392 report).
## `-- --no-props` = no decoration (to measure before x after). Only visual: nothing in the simulation or the network.

const FAR_SMALL: float = 26.0          # m: small props fade out beyond this (PC)
const FAR_SMALL_PHONE: float = 18.0
const LAMP_COLOR := Color(1.0, 0.86, 0.62)

var place: String = ""
var quality: int = 1
## Every placed prop: {"id", "xf": Transform3D (local to this node's parent space), "box": AABB (pivot space)}.
var placed: Array[Dictionary] = []
var clock: WallClock
var map_node: MeshInstance3D
var lights: Array[OmniLight3D] = []
var bulbs: MultiMeshInstance3D
var _bulb_mat: StandardMaterial3D
var _floor_boxes: Array[AABB] = []


static func disabled() -> bool:
	return OS.get_cmdline_user_args().has("--no-props")


## Builds the decoration of `where` ("garage" | "office") for quality `q` under `parent` (positions are in the parent's
## space). Returns null with --no-props or without the models.
static func make(parent: Node3D, where: String, q: int) -> PropDecor:
	if disabled() or not PropCatalog.exists("worktable"):
		return null
	var d := PropDecor.new()
	d.name = "PropDecor_" + where
	d.place = where
	d.quality = q
	parent.add_child(d)
	d.build()
	return d


func build() -> void:
	var entries: Array[Dictionary] = PropLayout.for_quality(place, quality)
	var groups: Dictionary = {}                       # id -> [entries]
	var lamp_z: Array = []
	for e in entries:
		var id: String = String(e["id"])
		if id == "frame":
			continue
		if not groups.has(id):
			groups[id] = []
		(groups[id] as Array).append(e)
		if String(e["role"]) == "lamp":
			lamp_z.append((e["p"] as Vector3).z)
	for e in entries:
		if String(e["id"]) == "frame":
			_frame(lamp_z)
	for id in groups:
		var list: Array = groups[id]
		var special: bool = String(list[0]["role"]) in ["clock", "map"]
		if list.size() == 1 or special:
			for e in list:
				_single(e)
		else:
			_multi(String(id), list)
	if not lamp_z.is_empty():
		_lamp_glow(groups.get("factory_lamp", []) as Array)


func _frame(lamp_z: Array) -> void:
	var mi := MeshInstance3D.new()
	mi.name = "Frame"
	mi.mesh = PropFrame.mesh(lamp_z)
	mi.material_override = PropFrame.material()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if quality >= 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	for b in PropFrame.solid_boxes(lamp_z):
		placed.append({"id": "frame", "xf": Transform3D.IDENTITY, "box": b})


func _setup_geo(g: GeometryInstance3D, id: String, big: bool) -> void:
	var small: bool = PropCatalog.is_small(id)
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if big and quality >= 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if small:
		g.visibility_range_end = FAR_SMALL if quality >= 2 else FAR_SMALL_PHONE
		g.visibility_range_end_margin = 2.0
		g.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
	g.lod_bias = 1.0 if quality >= 2 else 0.5                     # phone: the automatic LODs of the import kick in sooner


func _single(e: Dictionary) -> void:
	var id: String = String(e["id"])
	var mesh: Mesh = PropCatalog.mesh(id)
	if mesh == null:
		return
	var mi := MeshInstance3D.new()
	mi.name = "Prop_" + id
	mi.mesh = mesh
	mi.transform = PropLayout.xform(e)
	_setup_geo(mi, id, bool(e["big"]))
	add_child(mi)
	placed.append({"id": id, "xf": mi.transform, "box": PropCatalog.box(id)})
	match String(e["role"]):
		"clock":
			clock = WallClock.new()
			clock.seconds = quality >= 2                  # phone: hours and minutes only
			mi.add_child(clock)
		"map":
			mi.material_override = RouteMapFace.material(PropCatalog.material(id))
			map_node = mi


func _multi(id: String, list: Array) -> void:
	var mesh: Mesh = PropCatalog.mesh(id)
	if mesh == null:
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = list.size()
	var big: bool = false
	for i in list.size():
		var e: Dictionary = list[i]
		var xf: Transform3D = PropLayout.xform(e)
		mm.set_instance_transform(i, xf)
		big = big or bool(e["big"])
		placed.append({"id": id, "xf": xf, "box": PropCatalog.box(id)})
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "Props_" + id
	mmi.multimesh = mm
	_setup_geo(mmi, id, big)
	add_child(mmi)


## The bulbs of the hanging lamps (one MultiMesh, unshaded warm glow) and, on the PC, ONE light for the bench under them.
func _lamp_glow(list: Array) -> void:
	var sm := SphereMesh.new()
	sm.radius = 0.055
	sm.height = 0.07
	sm.radial_segments = 10
	sm.rings = 4
	_bulb_mat = StandardMaterial3D.new()
	_bulb_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_bulb_mat.albedo_color = Color(1.6, 1.3, 0.85)
	sm.material = _bulb_mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = sm
	mm.instance_count = list.size()
	var bottom: float = PropCatalog.box("factory_lamp").position.y
	var mid := Vector3.ZERO
	for i in list.size():
		var p: Vector3 = list[i]["p"]
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, p + Vector3(0, bottom + 0.07, 0)))
		mid += p / float(list.size())
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "LampBulbs"
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)
	bulbs = mmi
	if quality >= 2:
		var l := OmniLight3D.new()
		l.name = "BenchLight"
		l.light_color = LAMP_COLOR
		l.light_energy = 1.3
		l.omni_range = 6.5
		l.shadow_enabled = false
		l.position = mid + Vector3(0, bottom - 0.3, 0)
		add_child(l)
		lights.append(l)


## Day: the bulbs glow less and the bench light is weaker (the hall is lit).
func set_daytime(day: bool) -> void:
	if _bulb_mat != null:
		_bulb_mat.albedo_color = Color(1.15, 1.05, 0.85) if day else Color(1.6, 1.3, 0.85)
	for l in lights:
		l.light_energy = 0.6 if day else 1.3


## World boxes (axis aligned) of every placed piece.
func world_boxes() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var base: Transform3D = global_transform if is_inside_tree() else transform
	for p in placed:
		out.append({"id": p["id"], "box": base * ((p["xf"] as Transform3D) * (p["box"] as AABB))})
	return out


## The camera must never end inside a piece: lowest height it may have at `p` (world). -INF when nothing is under it.
func clear_height(p: Vector3) -> float:
	if _floor_boxes.is_empty():
		for d in world_boxes():
			if (d["box"] as AABB).end.y < 3.0:            # lamp cables (thin, up to the roof) do not count
				_floor_boxes.append((d["box"] as AABB).grow(0.25))
	var best: float = -INF
	for b in _floor_boxes:
		if p.x >= b.position.x and p.x <= b.end.x and p.z >= b.position.z and p.z <= b.end.z and p.y <= b.end.y:
			best = maxf(best, b.end.y)
	return best


## True when the screen point falls on the route map (clickable: opens the Campaign map).
func map_hit(cam: Camera3D, screen_pos: Vector2) -> bool:
	if map_node == null or cam == null or not map_node.is_visible_in_tree():
		return false
	var box: AABB = map_node.global_transform * PropCatalog.box("route_map")
	return box.grow(0.03).intersects_ray(cam.project_ray_origin(screen_pos), cam.project_ray_normal(screen_pos)) != null


## Cost of the decoration: {"tris": triangles drawn (all copies), "draws": geometry instances, "lights": n}.
func cost() -> Dictionary:
	var tris: int = 0
	var draws: int = 0
	for c in find_children("*", "GeometryInstance3D", true, false):
		draws += 1
		if c is MultiMeshInstance3D:
			var mm: MultiMesh = (c as MultiMeshInstance3D).multimesh
			tris += _mesh_tris(mm.mesh) * mm.instance_count
		elif c is MeshInstance3D:
			tris += _mesh_tris((c as MeshInstance3D).mesh)
	return {"tris": tris, "draws": draws, "lights": lights.size()}


static func _mesh_tris(m: Mesh) -> int:
	if m == null:
		return 0
	var n: int = 0
	for s in m.get_surface_count():
		var a: Array = m.surface_get_arrays(s)
		var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		n += idx.size() / 3 if idx.size() > 0 else (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	return n
