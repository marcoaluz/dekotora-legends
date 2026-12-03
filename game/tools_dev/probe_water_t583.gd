extends SceneTree
## T-583 probe: for every campaign stage, freight route and base stretch, builds the track the race builds and reports
## the road height against the flat ground/sea plane (CityBuilder._add_ground: y = -1.2 - deck). Prints the stretches
## where the road surface is below (or almost at) that plane.

func _init() -> void:
	var items: Array = []
	for r in ["kanto_1_coast", "kanto_2_viaduct", "kanto_3_mountain"]:
		items.append(["base:" + r, load("res://data/routes/%s.tres" % r)])
	for i in range(1, 13):
		var sid: String = "f%02d" % i
		var sd: Resource = load("res://data/stages/%s.tres" % sid)
		var base: Resource = load("res://data/routes/%s.tres" % sd.route_id)
		items.append(["stage:" + sid, RouteStretch.extended(base, sd.extra_length_m, 0.0)])
	for i in range(1, 11):
		var fid: String = "r%02d" % i
		var fr: Resource = load("res://data/freight_routes/%s.tres" % fid)
		items.append(["frete:" + fid, fr.race_route()])
	for it in items:
		var route: RouteDef = it[1]
		var track: Track = route.build_track()
		var path := TrackPath.new(track, ArrivalLayout.runout(String(route.id)))
		var water: float = -1.2 - RoadMesh.deck_height(route.scenery)
		var miny: float = 1e9
		var minz: float = 0.0
		var maxy: float = -1e9
		var bad: Array = []
		var run0: float = -1.0
		var z: float = 0.0
		while z <= path.end_m():
			var y: float = path.center_at(z).y
			if y < miny:
				miny = y
				minz = z
			maxy = maxf(maxy, y)
			var under: bool = y < water + 1.0
			if under and run0 < 0.0:
				run0 = z
			elif not under and run0 >= 0.0:
				bad.append("%d-%d" % [int(run0), int(z)])
				run0 = -1.0
			z += 5.0
		if run0 >= 0.0:
			bad.append("%d-%d(fim)" % [int(run0), int(path.end_m())])
		print("T583 %-18s rota=%-17s cen=%-8s len=%5d fim=%5d agua=%.1f  ymin=%7.1f @%5d  ymax=%6.1f  abaixo=%s" % [it[0], route.id,
			route.scenery, int(track.length_m), int(path.end_m()), water, miny, int(minz), maxy, ", ".join(bad) if not bad.is_empty() else "-"])
	quit()
