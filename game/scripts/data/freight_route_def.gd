class_name FreightRouteDef
extends StageDef
## T-513: a FREIGHT ROUTE (data/freight_routes/rNN.tres, read through FreightRouteCatalog). Every contract of the freight
## market points to one of them. Same rule as the stages (it IS a StageDef, so the duration, the reference time, the
## calibration and the editor warnings are the same code): the route lasts as long as ITS MUSIC plus a margin, but the
## freight margin is its own (FREIGHT_MARGIN_S = 2 s; the stages keep their 5 s). The track is the base stretch
## (`route_id`: coast, viaduct or mountain) made longer/shorter at the END by `extra_length_m` (RouteStretch), with its own
## time of day, climate and traffic. The cargo (heavy, fragile) never changes the length: the reference bot is always
## the same (ReferenceBot). Pure data.

const FREIGHT_MARGIN_S: float = 2.0         # freight reference = music + 2 s (only the freight routes)
const DEFAULT_DEADLINE_MULT: float = 1.2    # freight deadline = reference time x this (RouteDef.DEADLINE_SLACK)
const MUSIC_DIR := "res://assets/audio/music/frete/"

## Traffic of the race: -1 = the base stretch's own, else TrafficSim.Density (0 light, 1 normal, 2 heavy).
@export var traffic: int = -1
## Deadline of a contract on this route = ref_time() x this (perishable cargo: x Contracts.PERISHABLE_DEADLINE).
@export var deadline_mult: float = DEFAULT_DEADLINE_MULT


func _init() -> void:
	margin_s = FREIGHT_MARGIN_S


## The base stretch with this route's traffic (a copy: the shared RouteDef never changes). The calibration measures THIS.
func route() -> RouteDef:
	var base: RouteDef = super.route()
	if base == null or traffic < 0 or traffic == base.traffic:
		return base
	var r: RouteDef = base.duplicate() as RouteDef
	r.traffic = traffic
	return r


## The track of the race: base stretch + traffic + the calibrated extra length (null = no base stretch).
func race_route() -> RouteDef:
	var r: RouteDef = route()
	return RouteStretch.extended(r, extra_length_m) if r != null else null


## RaceClimate id of the race ("night_rain"...; the time of day when dry).
func climate_id() -> String:
	if climate != "":
		return climate
	if time_of_day != &"":
		return String(time_of_day)
	var r: RouteDef = super.route()
	return String(r.time_of_day) if r != null else "night"


## Traffic actually used (the base stretch's when -1).
func traffic_level() -> int:
	if traffic >= 0:
		return traffic
	var r: RouteDef = super.route()
	return r.traffic if r != null else 1


## Contract deadline (s) on this route (0 = no music: the caller falls back to the stretch's own deadline).
func deadline(perishable: bool = false) -> float:
	if not has_music():
		return 0.0
	return roundf(ref_time() * deadline_mult * (Contracts.PERISHABLE_DEADLINE if perishable else 1.0))


## The music is a freight one (never a boss stage track: those live in assets/audio/music/ itself).
func music_is_freight() -> bool:
	return music.begins_with(MUSIC_DIR)


## What the editor warns about (i18n keys `creator.stage.warn.*`): the StageDef ones plus the freight ones.
func warnings() -> PackedStringArray:
	var out: PackedStringArray = super.warnings()
	if music != "" and not music_is_freight():
		out.append("not_freight_music")
	if super.route() == null:
		out.append("no_route")
	return out
