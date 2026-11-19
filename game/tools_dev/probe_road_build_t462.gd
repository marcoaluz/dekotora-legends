extends SceneTree
## T-462: times the road generators alone (RoadMesh, OppositeRoad3D, TerrainPatch) on a route and prints a hash of
## every surface (vertices, normals, colors, uv). Same hash before/after an optimisation = the same geometry.
##   godot --headless --path game -s res://tools_dev/probe_road_build_t462.gd -- --route=kanto_1_coast [--reps=2]

var _route_id: String = "kanto_1_coast"
var _reps: int = 2


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--route="):
			_route_id = a.substr(8)
		elif a.begins_with("--reps="):
			_reps = int(a.substr(7))
	_run.call_deferred()


func _run() -> void:
	var route: RouteDef = load("res://data/routes/%s.tres" % _route_id) as RouteDef
	var track: Track = route.build_track()
	var path := TrackPath.new(track, ArrivalLayout.runout(_route_id))
	var tod: TimeOfDay = TimeOfDay.by_id(RaceClimate.time_id(RaceClimate.of_route(route)))
	var holder := Node3D.new()
	root.add_child(holder)
	RouteAmbience.prepare(path, _route_id, route.scenery, route.tunnels, route.bridges)
	for rep in _reps:
		var t0: int = Time.get_ticks_usec()
		var road := RoadMesh.new()
		holder.add_child(road)
		road.bridges = route.bridges
		var zone: Vector2 = ScenicZone.zone(_route_id, path.track.length_m)
		road.bare = zone
		if zone.y >= path.track.length_m - 1.0:
			road.bare = Vector2(zone.x, path.end_m() + 1.0)
		road.begin_build(path, route.scenery, tod, route.tunnels, rep % 2 == 1)   # odd reps: on a worker thread
		road.finish_build()
		var t1: int = Time.get_ticks_usec()
		var opp: OppositeRoad3D = null
		if OppositeLayout.of(path) != null:
			opp = OppositeRoad3D.new()
			holder.add_child(opp)
			opp.begin_build(OppositeLayout.of(path), tod, 1, true, rep % 2 == 1)
			opp.finish_build()
		var t2: int = Time.get_ticks_usec()
		var field := TerrainField.new(path, route.scenery, zone, [], 188 + absi(_route_id.hash()) % 1000)
		var terrain := TerrainPatch.new()
		holder.add_child(terrain)
		terrain.begin_build(field, tod, rep % 2 == 1)
		terrain.finish_build()
		var t3: int = Time.get_ticks_usec()
		print(("ROAD_T462 %s rep %d" + (" (thread)" if rep % 2 == 1 else "") + ": estrada %d ms (%s) | outra pista %d ms (%s) | terreno %d ms (%s)") % [_route_id, rep,
			(t1 - t0) / 1000, _hash(road), (t2 - t1) / 1000, _hash(opp) if opp != null else "-", (t3 - t2) / 1000, _hash(terrain)])
		for c in holder.get_children():
			c.free()
	RouteAmbience.release()
	quit()


static func _hash(n: Node) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_MD5)
	var verts: int = 0
	var stack: Array[Node] = [n]
	while not stack.is_empty():
		var c: Node = stack.pop_front()
		stack.append_array(c.get_children())
		var mi: MeshInstance3D = c as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		for s in mi.mesh.get_surface_count():
			var arr: Array = mi.mesh.surface_get_arrays(s)
			for k in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_INDEX]:
				if arr[k] != null:
					ctx.update(var_to_bytes(arr[k]))
			verts += (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	return "%s %dk vert" % [ctx.finish().hex_encode().substr(0, 10), verts / 1000]
