class_name FreightRace
extends RefCounted
## T-513: which freight route (FreightRouteDef) a race uses and its music. Same rule as the stage music (RaceAudio): it
## starts at the green light, follows the race clock, does not loop and does not punish; arriving first crossfades into
## the result. No music file = null = the race keeps the music it had before (the ambient/route music, never an error).
## Only offline, out of the Campaign, the quick race and the rival tester, and only if the contract's route runs on the
## stretch of this race (a `--route=` of another stretch turns it off). Pure (reads the GameState it is given).


static func route_for(gs: Node, route: RouteDef, quick: bool, online: bool = false) -> FreightRouteDef:
	if not StageDef.ACTIVE_IN_RACE or gs == null or route == null or quick or online:
		return null
	if gs.get("pending_stage") != null or not (gs.get("rival_test") as Dictionary).is_empty():
		return null
	var fr: FreightRouteDef = Contracts.freight_route_of(gs.get("pending_contract") as Dictionary)
	if fr == null or String(fr.route_id) != String(route.id) or fr.route() == null:
		return null
	return fr


## The music of the route (null = no file: the caller plays its usual music).
static func stream_of(fr: FreightRouteDef) -> AudioStream:
	return fr.stream() if fr != null and fr.has_music() else null


## The route of a contract on the board for the screens (null = old contract or no route): name, duration...
static func info(c: Dictionary) -> Dictionary:
	var fr: FreightRouteDef = Contracts.freight_route_of(c)
	if fr == null:
		return {}
	return {"id": String(fr.id), "name": Tr.t(fr.name_key), "music": fr.has_music(), "time": fr.stage_time_text() if fr.has_music() else "",
		"climate": Tr.t(RaceClimate.key(fr.climate_id())), "climate_id": fr.climate_id(), "traffic": Tr.t("froute.traffic.%d" % fr.traffic_level()),
		"km": ("%.1f" % ((fr.calibrated_length_m if fr.calibrated_length_m > 0.0 else fr.race_route().length_m()) / 1000.0)).replace(".", ",")}
