extends TestCase
## T-583: the road never goes under the flat sea / ground plane (CityBuilder._add_ground: y = -1.2 - deck). On the coast
## the sea is ONE flat plane while the road climbs and sinks with the hills: sections 13/15 and 18/19 of kanto_1_coast
## did not balance (up 7.5 m, down 9 m), so from 4.5 to 5.2 km the whole road sat 1.5 m under the water (Marco played it
## in the demo, stage f03). Checked on the track the race really builds: base stretch, every stage and every freight
## route (RouteStretch with its extra length) plus the visual runout after the arrival (ArrivalLayout).

const GROUND_Y: float = -1.2          # CityBuilder._add_ground (plane y before the deck)
const MARGIN_M: float = 0.5           # the road surface stays at least this much above the water
const STEP_M: float = 5.0


func _lowest(route: RouteDef) -> Vector2:
	var path := TrackPath.new(route.build_track(), ArrivalLayout.runout(String(route.id)))
	var low := Vector2(0.0, 1e9)
	var z: float = 0.0
	while z <= path.end_m():
		var y: float = path.center_at(z).y
		if y < low.y:
			low = Vector2(z, y)
		z += STEP_M
	return low


func _check_route(label: String, route: RouteDef) -> void:
	var water: float = GROUND_Y - RoadMesh.deck_height(route.scenery)
	var low: Vector2 = _lowest(route)
	check(low.y >= water + MARGIN_M, "%s (%s): pista em %.1f m no km %.2f, agua em %.1f m" % [label, route.id, low.y,
		low.x / 1000.0, water])


func test_base_stretches_stay_above_the_water() -> void:
	for id in ["kanto_1_coast", "kanto_2_viaduct", "kanto_3_mountain"]:
		_check_route("trecho", load("res://data/routes/%s.tres" % id) as RouteDef)


func test_every_stage_stays_above_the_water() -> void:
	StageDef.clear_cache()
	var n: int = 0
	for s in StageCatalog.all():
		if s.route() == null:
			continue
		_check_route("fase " + String(s.id), RouteStretch.extended(s.route(), s.extra_length_m))
		n += 1
	check(n >= 4, "as fases da demo (f01-f04) foram conferidas")


func test_every_freight_route_stays_above_the_water() -> void:
	var dir: DirAccess = DirAccess.open("res://data/freight_routes/")
	check(dir != null, "pasta das rotas de frete")
	if dir == null:
		return
	var n: int = 0
	for f in dir.get_files():
		if not f.ends_with(".tres"):
			continue
		var fr: FreightRouteDef = load("res://data/freight_routes/" + f) as FreightRouteDef
		if fr == null or fr.race_route() == null:
			continue
		_check_route("frete " + String(fr.id), fr.race_route())
		n += 1
	check(n > 0, "alguma rota de frete conferida")
