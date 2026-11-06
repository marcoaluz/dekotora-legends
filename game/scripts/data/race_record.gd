class_name RaceRecord
extends RefCounted
## T-328 (audit): the best time of a stretch, read and written in ONE place (Diary, Fretes, Campaign briefing,
## NOVO RECORDE banner, GameState.apply_race_result, CampaignProgress).
## A time shorter than the stretch could ever be driven (length / MAX_PLAUSIBLE_SPEED) is not a record: it came from a
## debug run started near the finish (`-- --start=Z`), which used to write 0:07-0:12 "records" into the profile and
## then blocked every real record forever (nothing is faster than 11 s). Such a value is ignored when read and never
## written. Nothing else in the profile changes (money, Fame, won flags stay as they are).

## 1.5x the reference top speed (140 km/h): no truck covers a stretch faster than this, even with draft + Passing.
const MAX_PLAUSIBLE_SPEED: float = EngineModel.MAX_SPEED * 1.5


## Length of a stretch in metres (sum of its sections; 0 = unknown route).
static func route_length(route_id: String) -> float:
	var path: String = "res://data/routes/%s.tres" % route_id
	if route_id == "" or not ResourceLoader.exists(path):
		return 0.0
	var r: RouteDef = load(path) as RouteDef
	if r == null:
		return 0.0
	var m: float = 0.0
	for s in r.sections:
		m += float((s as Dictionary).get("length", 0.0))
	return m


## Shortest believable time on the stretch (s). 0 = unknown route (everything above 0 counts).
static func min_time(route_id: String) -> float:
	return route_length(route_id) / MAX_PLAUSIBLE_SPEED


static func plausible(route_id: String, t: float) -> bool:
	return t > 0.0 and t >= min_time(route_id)


## Best time stored in a record Dictionary ({best_time, ...}); -1 = none or not believable.
static func best_time(rec: Dictionary, route_id: String) -> float:
	if not rec.has("best_time"):
		return -1.0
	var t: float = float(rec["best_time"])
	return t if plausible(route_id, t) else -1.0


## Does `t` (a WIN on the stretch) replace the stored best time?
static func improves(rec: Dictionary, route_id: String, t: float) -> bool:
	if not plausible(route_id, t):
		return false
	var best: float = best_time(rec, route_id)
	return best < 0.0 or t < best


## Text of the best time for the screens (m:ss,cc like the result screen) or `none_text`.
static func shown(rec: Dictionary, route_id: String, none_text: String) -> String:
	var t: float = best_time(rec, route_id)
	return ResultText.race_clock(t) if t >= 0.0 else none_text
