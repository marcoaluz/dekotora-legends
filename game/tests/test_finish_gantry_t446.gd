extends TestCase
## T-446: the finish gantry (FinishGantry) is only drawing, cheap for the phone and speaks the language of the game.

const ROUTE := "kanto_3_mountain"


func _gantry(tod_id: StringName, quality: int) -> FinishGantry:
	var track: Track = (load("res://data/routes/%s.tres" % ROUTE) as RouteDef).build_track()
	var path := TrackPath.new(track, ArrivalLayout.RUNOUT[ROUTE])
	var g := FinishGantry.new()
	g.build(path, track.length_m, TimeOfDay.by_id(tod_id), quality)
	return g


func test_cost_budget() -> void:
	var g := _gantry(&"night", 2)
	var meshes: int = 0
	var lights: int = 0
	for c in g.get_children():
		if c is MeshInstance3D:
			meshes += 1
		if c is Light3D:
			lights += 1
	check_eq(meshes, 3, "night: structure + lights + pool")
	check_eq(g.labels.size(), 5, "5 labels (word, crest, back, 2 andons)")
	check_eq(lights, 0, "no real light (the glow is the shader + bloom)")
	check(g.triangles() < 12000, "under 12 k triangles (%d)" % g.triangles())
	g.free()
	var d := _gantry(&"day", 2)
	check(d.pool == null, "no light pool by day")
	d.free()
	var low := _gantry(&"night", 0)
	check(low.pool == null, "low quality: no light pool")
	low.free()


func test_texts_follow_the_language() -> void:
	var g := _gantry(&"day", 1)
	check_eq(g.labels[0].text, Tr.t("race.arrival_gate"), "main word from i18n")
	check_eq(g.labels[1].text, Tr.t("game.title"), "crest = name of the game")
	check(g.labels[3].text.begins_with("ゴ"), "andon in Japanese (world sign)")
	g.free()


func test_placed_at_the_line() -> void:
	var track: Track = (load("res://data/routes/%s.tres" % ROUTE) as RouteDef).build_track()
	var path := TrackPath.new(track, ArrivalLayout.RUNOUT[ROUTE])
	var g := _gantry(&"day", 1)
	check(g.position.distance_to(path.world_point(track.length_m, 0.0, 0.0)) < 0.01, "origin on the road centre at the line")
	check_near(FinishGantry.HALF, RoadMesh.BARRIER_IN + 1.2, 0.001, "towers outside the barriers, where the old posts were")
	check(FinishGantry.CLEAR >= 7.0, "clearance for the tallest trucks")
	g.free()
