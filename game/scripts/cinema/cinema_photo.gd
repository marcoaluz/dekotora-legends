class_name CinemaPhoto
extends RefCounted
## T-515: photos of the boss trucks in the garage (same stage, camera, lens and light for all) and the automatic
## PRE-CHECK of each truck before the photo. Used by garage_cinema.gd ("truck", "cam", "photo", "check" events).


## Puts the rival level `spec` ("boss_punk:1") as the truck of the garage (throwaway cinema profile).
static func show_truck(screen: Node, spec: String) -> bool:
	var p: PackedStringArray = spec.split(":")
	var lv: RivalLevelDef = RivalCatalog.level(p[0], int(p[1]) if p.size() > 1 else 1)
	if lv == null or lv.is_empty():
		push_warning("CINEMA: caminhao %s vazio ou inexistente" % spec)
		return false
	var gs: Node = screen.get("gs")
	gs.profile = lv.to_profile()
	gs.profile_changed.emit()
	(screen.get("stage") as Node).call("refresh_truck")
	return true


## Fixed camera of the photo: azimuth/elevation (degrees), distance (m) and target (x, y, z of the Godot world).
static func place_camera(stage: Node, e: Dictionary) -> void:
	var goal: Dictionary = (stage.get("_goal") as Dictionary).duplicate()
	if e.has("target"):
		var t: Array = e["target"]
		goal["target"] = Vector3(float(t[0]), float(t[1]), float(t[2]))
	goal["dist"] = float(e.get("dist", goal["dist"]))
	goal["az"] = float(e.get("az", goal["az"]))
	goal["el"] = float(e.get("el", goal["el"]))
	stage.set("_goal", goal)
	stage.set("_az", goal["az"])
	stage.set("_el", goal["el"])
	stage.set("_dist", goal["dist"])
	stage.set("_target", goal["target"])
	stage.set("_az_vel", 0.0)
	stage.set("_seek", false)


static func save(vp: Viewport, path: String) -> void:
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	vp.get_texture().get_image().save_png(path)
	print("FOTO: ", path)


## Pre-check of the truck now in the garage. Returns {"spec", "owner", "issues": [texts], "parts", "size": [x, y, z]}.
static func check(screen: Node, spec: String) -> Dictionary:
	var p: PackedStringArray = spec.split(":")
	var id: String = p[0]
	var n: int = int(p[1]) if p.size() > 1 else 1
	var out: Dictionary = {"spec": spec, "owner": "", "name": "", "issues": [], "parts": 0, "size": [0, 0, 0]}
	var rv: RivalDef = RivalCatalog.find(id)
	if rv == null:
		out["issues"].append("rival %s nao existe" % id)
		return out
	out["name"] = RivalDef.shown_name(rv)
	for ch in CharacterRegistry.all():
		if String(ch.rival_id) == id:
			out["owner"] = String(ch.display_name)
	var lv: RivalLevelDef = RivalCatalog.level(id, n)
	if lv == null or lv.is_empty():
		out["issues"].append("nivel %d vazio" % n)
		return out
	for iss in RivalValidator.issues(lv):
		out["issues"].append(RivalValidator.text(iss))
	var expected: PackedStringArray = lv.part_ids()
	var built: Dictionary = RivalTruck.build(lv)
	var ids: Array = built["ids"]
	out["parts"] = ids.size()
	for pid in expected:
		if TruckConfig.part_def(String(pid)) == null:
			out["issues"].append("peca %s nao existe no catalogo" % pid)
		elif not ids.has(String(pid)):
			out["issues"].append("peca %s nao montou (nao cabe nesta cabine/carga)" % pid)
	var truck: TruckNode = (screen.get("stage") as Node).get("truck") as TruckNode
	if truck == null:
		out["issues"].append("caminhao nao apareceu na garagem")
		return out
	var body: AABB = _aabb_without(truck.model, truck)
	out["size"] = [snappedf(body.size.x, 0.01), snappedf(body.size.y, 0.01), snappedf(body.size.z, 0.01)]
	if body.size.z < 5.0 or body.size.z > 16.0 or body.size.y < 2.0 or body.size.y > 5.5 or body.size.x > 3.4:
		out["issues"].append("tamanho estranho do caminhao %s m (escala?)" % str(out["size"]))
	var grown: AABB = body.grow(1.2)
	for pid in ids:
		for node in truck.part_nodes(String(pid)):
			var a: AABB = _aabb_of(node)
			if a.size == Vector3.ZERO:
				continue
			if not grown.intersects(a):
				out["issues"].append("peca %s solta/fora do caminhao (centro %s)" % [pid, str(a.get_center().snappedf(0.01))])
			elif a.size.length() > 18.0:
				out["issues"].append("peca %s grande demais (%s m: escala?)" % [pid, str(a.size.snappedf(0.01))])
	for d in built["defs"]:
		var pd: PartDef = d
		var path: String = String(pd.get("model")) if pd.get("model") != null else ""
		var low: String = path.to_lower()
		if low.contains("placeholder") or low.contains("provis") or low.contains("/tmp") or low.contains("_teste"):
			out["issues"].append("peca %s usa arquivo provisorio (%s)" % [pd.id, path])
	return out


static func _aabb_of(n: Node) -> AABB:
	var box := AABB()
	var first: bool = true
	var stack: Array[Node] = [n]
	while not stack.is_empty():
		var c: Node = stack.pop_back()
		if c is VisualInstance3D and (c as Node3D).is_visible_in_tree():
			var a: AABB = (c as VisualInstance3D).global_transform * (c as VisualInstance3D).get_aabb()
			box = a if first else box.merge(a)
			first = false
		for k in c.get_children():
			stack.append(k)
	return box


## The truck without its accessories (body, cab, wheels): the reference for "loose" parts.
static func _aabb_without(model: Node, truck: TruckNode) -> AABB:
	var skip: Dictionary = {}
	for pid in truck.get("_acc_nodes"):
		for node in truck.part_nodes(String(pid)):
			skip[node] = true
	var box := AABB()
	var first: bool = true
	var stack: Array[Node] = [model]
	while not stack.is_empty():
		var c: Node = stack.pop_back()
		if skip.has(c):
			continue
		if c is MeshInstance3D and (c as Node3D).is_visible_in_tree():
			var a: AABB = (c as MeshInstance3D).global_transform * (c as MeshInstance3D).get_aabb()
			box = a if first else box.merge(a)
			first = false
		for k in c.get_children():
			stack.append(k)
	return box


## Photo camera of its own (same lens for every truck): looks at the truck from azimuth/elevation `az`/`el` (degrees,
## like the garage camera: 0 = in front, 90 = right side) with `fov` and gets as close as possible keeping the whole truck
## inside `mx` x `my` of the frame (fraction of the half width/height). Hides the mechanic and the shop props.
static func frame_camera(stage: Node3D, e: Dictionary) -> void:
	var truck: TruckNode = stage.get("truck") as TruckNode
	if truck == null:
		return
	for k in ["mechanic", "decor"]:
		var n: Variant = stage.get(k)
		if n is Node3D:
			(n as Node3D).visible = false
			(n as Node3D).process_mode = Node.PROCESS_MODE_DISABLED   # o mecanico nao volta a aparecer andando
	var cam: Camera3D = stage.get_node_or_null("PhotoCam") as Camera3D
	if cam == null:
		cam = Camera3D.new()
		cam.name = "PhotoCam"
		stage.add_child(cam)
	cam.fov = float(e.get("fov", 28.0))
	cam.current = true
	var box: AABB = _aabb_of(truck.model)
	var c: Vector3 = box.get_center() + Vector3(0, float(e.get("dy", 0.0)), 0)
	var a: float = deg_to_rad(float(e.get("az", 36.0)))
	var el: float = deg_to_rad(float(e.get("el", 7.0)))
	var dir := Vector3(sin(a) * cos(el), sin(el), -cos(a) * cos(el))
	var corners: Array[Vector3] = []
	for i in 8:
		corners.append(box.position + box.size * Vector3(i & 1, (i >> 1) & 1, (i >> 2) & 1))
	var vs: Vector2 = stage.get_viewport().get_visible_rect().size
	var lo: float = 4.0
	var hi: float = 80.0
	for _it in 30:                                   # closest distance where every corner is inside the margins
		var d: float = (lo + hi) * 0.5
		cam.global_position = c + dir * d
		cam.look_at(c, Vector3.UP)
		var ok: bool = true
		for p in corners:
			if cam.is_position_behind(p):
				ok = false
				break
			var s: Vector2 = cam.unproject_position(p)
			if absf(s.x / vs.x * 2.0 - 1.0) > float(e.get("mx", 0.86)) or absf(s.y / vs.y * 2.0 - 1.0) > float(e.get("my", 0.8)):
				ok = false
				break
		if ok:
			hi = d
		else:
			lo = d
	cam.global_position = c + dir * hi
	cam.look_at(c, Vector3.UP)
