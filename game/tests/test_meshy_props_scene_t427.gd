extends TestCase
## T-427: the T-420 Meshy signs and stage objects beside the road (MeshyProps3D / MeshyPropLayout / MeshyPropFaces):
## each route gets its themes, nothing stands on the road or floats, nothing touches what is already there, same
## layout every time (seed per route), fewer pieces in low quality, LOD1 from afar, faces of the signs drawn by
## Godot, and only the truck details stay out of the export.
## Headless note: the dummy renderer keeps no MultiMesh data, so here the obstacles are plain meshes; the real scene
## check (trees, poles, signs as MultiMesh) is tools_dev/probe_meshy_t427.gd (needs a window).

const ROUTES: Array[String] = ["kanto_1_coast", "kanto_2_viaduct", "kanto_3_mountain"]
const BARRIER_FACE: float = 13.0          # inner face of the barrier (RoadMesh.BARRIER_IN)


func _route(rid: String) -> RouteDef:
	return load("res://data/routes/%s.tres" % rid) as RouteDef


## Builds the props of a route on an empty scene (+ `obstacles`), like race_scene_3d does.
func _build(rid: String, quality: int, obstacles: Array[AABB] = []) -> Dictionary:
	var r: RouteDef = _route(rid)
	var path := TrackPath.new(r.build_track(), [])
	RouteAmbience.prepare(path, rid, r.scenery, r.tunnels, r.bridges)
	var root := Node3D.new()
	for b in obstacles:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = b.size
		mi.mesh = bm
		mi.position = b.get_center()
		root.add_child(mi)
	var field := TerrainField.new(path, r.scenery, ScenicZone.zone(rid, path.track.length_m))
	var props := MeshyProps3D.new()
	root.add_child(props)
	props.build(path, root, {"route_id": rid, "kind": r.scenery, "tod": TimeOfDay.by_id(&"day"), "quality": quality,
		"tunnels": r.tunnels, "bridges": r.bridges, "field": field, "places": r.places})
	return {"path": path, "props": props, "root": root, "field": field, "route": r}


func _free(d: Dictionary) -> void:
	(d["root"] as Node).free()
	RouteAmbience.release()


## Signed lateral (m) and road z of a world point, near the road point `z`.
func _lat(path: TrackPath, z: float, p: Vector3) -> float:
	return (p - path.center_at(z)).dot(path.right_at(z))


func test_catalog_models_and_faces() -> void:
	check_eq(MeshyPropCatalog.all_ids().size(), 21, "6 placas + 15 objetos de fase")
	for id in MeshyPropCatalog.all_ids():
		check(MeshyPropCatalog.available(id), "%s: .glb existe" % id)
		check(MeshyPropCatalog.mesh(id) != null and MeshyPropCatalog.mesh(id).get_surface_count() > 0, "%s: malha" % id)
		check(MeshyPropCatalog.mesh_far(id) != null, "%s: LOD1" % id)
		check(MeshyPropCatalog.view_m(id, 0) < MeshyPropCatalog.view_m(id, 1), "%s: baixa corta antes" % id)
		check(not id.begins_with("truck_"), "%s: detalhe de caminhao fica de fora" % id)
	for id in MeshyPropCatalog.FACES:
		var f: Dictionary = MeshyPropCatalog.FACES[id]
		var bx: AABB = MeshyPropCatalog.box(id)
		var c: Vector2 = f["c"]
		var s: Vector2 = f["s"]
		check(c.x - s.x * 0.5 >= bx.position.x - 0.05 and c.x + s.x * 0.5 <= bx.end.x + 0.05, "%s: face dentro da largura" % id)
		check(c.y - s.y * 0.5 >= 0.0 and c.y + s.y * 0.5 <= bx.end.y + 0.05, "%s: face dentro da altura" % id)
		check(float(f["z"]) > bx.position.z and float(f["z"]) < bx.end.z, "%s: plano da face dentro da profundidade" % id)


func test_each_route_gets_its_themes() -> void:
	var want: Dictionary = {
		"kanto_1_coast": ["port", "rest", "dunes", "work", "shrine", "toll"],
		"kanto_3_mountain": ["shrine", "work", "billboard", "toll"],
		"kanto_2_viaduct": ["sign", "toll"],
	}
	for rid in ROUTES:
		var d: Dictionary = _build(rid, 2)
		var lay: MeshyPropLayout = (d["props"] as MeshyProps3D).layout
		var names: Dictionary = {}
		for g in lay.groups:
			names[String(g["name"])] = int(names.get(String(g["name"]), 0)) + 1
		for n in want[rid]:
			check(names.has(n), "%s: tem %s (%s)" % [rid, n, str(names)])
		if rid != "kanto_1_coast":
			check(not names.has("dunes") and not names.has("port"), "%s: duna e porto so no litoral" % rid)
		if rid == "kanto_2_viaduct":
			check(not names.has("shrine") and not names.has("rest"), "viaduto: nada no chao (9 m abaixo, nao se ve)")
		var ids: Dictionary = {}
		for it in lay.items:
			ids[String(it["id"])] = true
		check(ids.size() >= (3 if rid == "kanto_2_viaduct" else 12), "%s: variedade de modelos (%d)" % [rid, ids.size()])
		check(lay.items.size() <= 70, "%s: sem exagero de pecas (%d)" % [rid, lay.items.size()])
		_free(d)


func test_nothing_on_the_road_nor_floating() -> void:
	for rid in ROUTES:
		var d: Dictionary = _build(rid, 2)
		var path: TrackPath = d["path"]
		var r: RouteDef = d["route"]
		var field: TerrainField = d["field"]
		var lay: MeshyPropLayout = (d["props"] as MeshyProps3D).layout
		var toll_z: float = path.track.toll.z if path.track.toll != null else -999.0
		for it in lay.items:
			var id: String = String(it["id"])
			var z: float = float(it["z"])
			var xf: Transform3D = it["xf"]
			check(z > 40.0 and z < path.track.length_m - 40.0, "%s %s: dentro da pista (z=%d)" % [rid, id, z])
			check(not RoadMesh.in_tunnel(z, r.tunnels, 20.0) and not RoadMesh.in_tunnel(z, r.bridges, 10.0),
				"%s %s: fora de tunel e ponte (z=%d)" % [rid, id, z])
			var at_toll: bool = absf(z - toll_z) < 5.0 and id == "toll_booth_t420"
			var bx: AABB = xf * MeshyPropCatalog.box(id)
			var low: float = INF                           # nearest lateral of the part below 2 m
			for cx in [bx.position.x, bx.end.x]:
				for cz in [bx.position.z, bx.end.z]:
					low = minf(low, absf(_lat(path, z, Vector3(cx, 0.0, cz))))
			if at_toll:
				check(low > TollPlaza.OUTER_FACE_M + TollParts.OUTER_W, "%s pedagio: alem da ilha de fora (%.1f m)" % [rid, low])
			elif id == "street_lamp_t420":                  # the arm reaches over the barrier at 9 m, like lamp_arc
				check(absf(_lat(path, z, xf.origin)) >= BARRIER_FACE + 1.5, "%s poste: base atras da mureta" % rid)
			elif bool((it["face"] as Dictionary).get("barrier", false)):
				check(absf(_lat(path, z, xf.origin)) > BARRIER_FACE, "%s %s: poste em cima da mureta" % [rid, id])
			else:
				check(low >= BARRIER_FACE + 0.6, "%s %s: atras da mureta (%.2f m, z=%d)" % [rid, id, low, z])
			var ground: float = field.height_at(Vector2(xf.origin.x, xf.origin.z))
			if RoadMesh.deck_height(r.scenery) > 0.0 or at_toll or is_nan(ground):
				ground = path.world_point(z, 0.0).y
			var lift: float = xf.origin.y - ground
			if id == "container_t420" and lift > 2.0:
				lift -= MeshyPropCatalog.size(id).y            # the stacked container stands on the one below
			var sink: float = -1.0 if id == "sand_dune_t420" else -0.4    # a dune is a mound half buried in the sand
			check(lift <= 0.06 and lift >= sink, "%s %s: no chao, sem flutuar (%.2f m, z=%d)" % [rid, id, lift, z])
		_free(d)


func test_same_layout_every_time_and_by_route() -> void:
	var a: Dictionary = _build("kanto_3_mountain", 1)
	var b: Dictionary = _build("kanto_3_mountain", 1)
	var la: Array = (a["props"] as MeshyProps3D).layout.items
	var lb: Array = (b["props"] as MeshyProps3D).layout.items
	check_eq(la.size(), lb.size(), "mesma quantidade")
	var same: bool = la.size() == lb.size()
	for i in mini(la.size(), lb.size()):
		same = same and String(la[i]["id"]) == String(lb[i]["id"]) and (la[i]["xf"] as Transform3D).is_equal_approx(lb[i]["xf"])
	check(same, "semente deterministica: mesma pista = mesmo lugar")
	_free(a)
	_free(b)


func test_quality_profiles_and_lod() -> void:
	var shown: Array[int] = []
	for q in [0, 1, 2]:
		var d: Dictionary = _build("kanto_1_coast", q)
		var p: MeshyProps3D = d["props"]
		shown.append(p.shown)
		var lod1: int = 0
		var far_end: float = 0.0
		for c in p.get_children():
			if c is MultiMeshInstance3D and String(c.name).begins_with("Meshy_"):
				var mi: MultiMeshInstance3D = c
				check(mi.visibility_range_end > 0.0, "corte por distancia em todo no")
				far_end = maxf(far_end, mi.visibility_range_end)
				if mi.visibility_range_begin > 0.0:
					lod1 += 1
					check(String(mi.multimesh.mesh.resource_name).contains("_lod1") or String(mi.multimesh.mesh.resource_path).contains("_lod1"),
						"de longe usa o LOD1")
		check(lod1 > 0, "q%d: tem LOD1" % q)
		check(far_end <= 700.0, "q%d: nada desenhado alem de 700 m" % q)
		_free(d)
	check(shown[0] < shown[1] and shown[1] < shown[2], "baixa < media < alta (%s)" % str(shown))


func test_keeps_clear_of_what_is_there() -> void:
	var first: Dictionary = _build("kanto_1_coast", 2)
	var blocks: Array[AABB] = []
	for it in (first["props"] as MeshyProps3D).layout.items:
		if String(it["id"]) in ["vending_t420", "shrine_t420", "container_t420"]:
			var o: Vector3 = (it["xf"] as Transform3D).origin
			blocks.append(AABB(o - Vector3(2.0, 0.0, 2.0), Vector3(4.0, 4.0, 4.0)))
	_free(first)
	check(blocks.size() >= 3, "achei grupos para bloquear")
	var d: Dictionary = _build("kanto_1_coast", 2, blocks)
	for it in (d["props"] as MeshyProps3D).layout.items:
		var bx: AABB = (it["xf"] as Transform3D) * MeshyPropCatalog.box(String(it["id"]))
		for b in blocks:
			check(not bx.intersects(b), "%s nao encosta no que ja existe" % String(it["id"]))
	_free(d)


func test_sign_faces_from_godot() -> void:
	var d: Dictionary = _build("kanto_1_coast", 2)
	var p: MeshyProps3D = d["props"]
	check(p.faces.quads.quad_count() > 0, "pictogramas e placas verdes no atlas (%d)" % p.faces.quads.quad_count())
	check(p.faces.labels > 0, "textos em japones (%d)" % p.faces.labels)
	var texts: Array[String] = []
	for c in p.get_children():
		if c is Label3D:
			texts.append((c as Label3D).text)
			check((c as Label3D).visibility_range_end > 0.0, "texto cortado pela distancia")
	check("止まれ" in texts, "placa de pare com 止まれ (%s)" % str(texts))
	_free(d)
	var c2: Dictionary = _build("kanto_2_viaduct", 2)
	check((c2["props"] as MeshyProps3D).faces.labels >= 2, "viaduto: 渋滞注意/合流注意 nos losangos")
	_free(c2)


func test_export_keeps_only_unused_models_out() -> void:
	var cfg := ConfigFile.new()
	check_eq(cfg.load("res://export_presets.cfg"), OK, "export_presets.cfg")
	var used: Dictionary = {}
	for rid in ROUTES:
		for id in MeshyPropThemes.models_of(rid):
			used[id] = true
	for sec in cfg.get_sections():
		if not sec.ends_with(".options") and cfg.has_section_key(sec, "name"):
			var name: String = String(cfg.get_value(sec, "name"))
			if name == "Android" or name == "Windows":
				var ex: String = String(cfg.get_value(sec, "exclude_filter", ""))
				check(not ex.contains("assets/props/meshy_t420/*"), "%s: placas e objetos de fase entram" % name)
				check(ex.contains("assets/props/meshy_t420/truck/*"), "%s: detalhes de caminhao (sem uso) ficam de fora" % name)
	for id in used:
		check(not String(id).begins_with("truck_"), "%s usado e exportado" % id)
