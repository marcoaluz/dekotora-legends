class_name RaceClimate
extends RefCounted
## T-354: the "climate" of a race = time of day + rain. Four of them, the same on the three stretches (3 x 4 = 12 races):
## night, night with rain, day, dusk. Pure (no nodes): the race scene, the lobby, the server rules and the tests use it.
## "" = the route's own (RouteDef.time_of_day, no rain). The Campaign does not use this: each stage keeps its own time
## (CampaignStageDef.time_of_day), exactly as before.

const NIGHT := "night"
const NIGHT_RAIN := "night_rain"
const DAY := "day"
const DUSK := "dusk"
## T-380: rain by day and at dusk exist only in the CAMPAIGN (stages 3 and 10); they are not choices of the lobby/quick race.
const DAY_RAIN := "day_rain"
const DUSK_RAIN := "dusk_rain"
## Order shown on the screens (lobby, quick race, rival tester).
const IDS: Array[String] = [NIGHT, NIGHT_RAIN, DAY, DUSK]
const CAMPAIGN_IDS: Array[String] = [NIGHT, NIGHT_RAIN, DAY, DAY_RAIN, DUSK, DUSK_RAIN]
## T-518: dawn (data/time/dawn.tres, dry only) is used by some FREIGHT ROUTES (the Marco freed it for variety); the boss
## stages, the lobby and the quick race do not offer it.
const DAWN := "dawn"
const FREIGHT_IDS: Array[String] = [NIGHT, NIGHT_RAIN, DAY, DAY_RAIN, DUSK, DUSK_RAIN, DAWN]


static func valid(c: String) -> bool:
	return c in IDS


## TimeOfDay id (data/time/) of a climate. Unknown ids (e.g. an old "dawn" from --time=) pass through untouched.
static func time_id(c: String) -> StringName:
	if c.ends_with("_rain"):
		return StringName(c.trim_suffix("_rain"))
	return StringName(c)


static func rain(c: String) -> bool:
	return c in [NIGHT_RAIN, DAY_RAIN, DUSK_RAIN]


## Climate of a stretch when nobody chose one (its own time of day, dry).
static func of_route(r: RouteDef) -> String:
	return String(r.time_of_day) if r != null else NIGHT


## Server/lobby: keeps only a known climate ("" = the route's own).
static func sanitize(c: Variant) -> String:
	var s: String = String(c) if c != null else ""
	return s if valid(s) else ""


## i18n key of the climate name ("climate.night", ...).
static func key(c: String) -> String:
	return "climate." + (c if c in FREIGHT_IDS else "route")
