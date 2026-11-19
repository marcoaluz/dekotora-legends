class_name ScenicStretch
extends Node3D
## T-188 (etapa 1): builds the new scenery of the pilot stretch of the route (ScenicZone): ground with relief
## (TerrainPatch), mid-distance mountains (MountainRidges), forest on the slopes (SlopeForest) and, in the city,
## blocks with sidewalks, streets, varied roofs and neon signs (CityBlocks). Only visual and deterministic (fixed
## seeds per route); nothing here touches scripts/sim/. `field` is shared with Roadside3D (trees/rocks on the ground).

var field: TerrainField
var zone: Vector2 = ScenicZone.NONE
var blocks: CityBlocks
var ridge_count: int = 0
var forest_count: int = 0
var terrain: TerrainPatch
var _route_id: String = ""
var _finished: bool = false


## T-462: `threaded` = the terrain grid is computed on a worker thread; call finish_build() before the scene is drawn
## (the race does it a few steps later). Without it, everything is ready when build() returns (as before).
func build(path: TrackPath, route_id: String, kind: StringName, tod: TimeOfDay, zone_: Vector2, keep_out: Array,
		threaded: bool = false) -> void:
	zone = zone_
	_route_id = route_id
	if zone.y <= zone.x:
		return
	var seed_: int = 188 + absi(route_id.hash()) % 1000
	field = TerrainField.new(path, kind, zone, keep_out, seed_)
	terrain = TerrainPatch.new()
	add_child(terrain)
	terrain.begin_build(field, tod, threaded)
	if kind != &"city":
		var ridges := MountainRidges.new()
		add_child(ridges)
		ridges.build(path, kind, tod, zone, seed_)
		ridge_count = ridges.piece_count
		var forest := SlopeForest.new()
		add_child(forest)
		forest.build(field, tod, seed_)
		forest_count = forest.count
	if kind != &"mountain":
		blocks = CityBlocks.new()
		add_child(blocks)
		blocks.build(field, tod, keep_out, seed_)
	if not threaded:
		finish_build()


## Waits for the terrain grid (if threaded) and prints the summary. Safe to call twice / with no zone.
func finish_build() -> void:
	if terrain == null or _finished:
		return
	_finished = true
	terrain.finish_build()
	print("SCENIC_T188 %s zona=%d-%d terreno=%d tri cordilheira=%d floresta=%d predios=%d modelos_t193=%d (%d tri)" % [
		_route_id, int(zone.x), int(zone.y), terrain.tri_count, ridge_count, forest_count,
		blocks.building_count if blocks != null else 0,
		blocks.models.placed if blocks != null and blocks.models != null else 0,
		blocks.models.tris if blocks != null and blocks.models != null else 0])
