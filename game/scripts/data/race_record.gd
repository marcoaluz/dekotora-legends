class_name RaceRecord
extends RefCounted
## T-328 (audit): the best time of a stretch, read and written in ONE place (Diary, Fretes, Campaign briefing,
## NOVO RECORDE banner, GameState.apply_race_result, CampaignProgress).
## A time shorter than the stretch could ever be driven (length / MAX_PLAUSIBLE_SPEED) is not a record: it came from a
## debug run started near the finish (`-- --start=Z`), which used to write 0:07-0:12 "records" into the profile and
## then blocked every real record forever (nothing is faster than 11 s). Such a value is ignored when read and never
## written. Nothing else in the profile changes (money, Fame, won flags stay as they are).
## T-354: also ignored = a record of the stretch before it got longer (see `same_stretch`).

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


## T-354: the stretches got longer. A record carries the length of the stretch it was driven on (`best_len`, metres);
## a record without it (older save) or of another length is from the OLD stretch: it is hidden (never compared, never
## shown) but stays in the profile. When a new record replaces it, the old one is kept once in `old_best`
## ({time, len}: len 0 = before T-354). Nothing is ever deleted.
const LEN_KEY := "best_len"
const OLD_KEY := "old_best"
const LEN_TOLERANCE_M: float = 1.0


## Was this record driven on the stretch as it is today?
static func same_stretch(rec: Dictionary, route_id: String) -> bool:
	var cur: float = route_length(route_id)
	if cur <= 0.0:
		return true                                   # unknown route: nothing to compare
	return rec.has(LEN_KEY) and absf(float(rec[LEN_KEY]) - cur) <= LEN_TOLERANCE_M


## Best time stored in a record Dictionary ({best_time, best_len, ...}); -1 = none, not believable or of the old stretch.
static func best_time(rec: Dictionary, route_id: String) -> float:
	if not rec.has("best_time") or not same_stretch(rec, route_id):
		return -1.0
	var t: float = float(rec["best_time"])
	return t if plausible(route_id, t) else -1.0


## Writes `t` as the record of the stretch today (time + length). An old-stretch record being replaced is kept in
## `old_best` (only the first time: the oldest one stays).
static func store(rec: Dictionary, route_id: String, t: float) -> void:
	if rec.has("best_time") and not same_stretch(rec, route_id) and not rec.has(OLD_KEY):
		rec[OLD_KEY] = {"time": float(rec["best_time"]), "len": float(rec.get(LEN_KEY, 0.0))}
	rec["best_time"] = t
	rec[LEN_KEY] = route_length(route_id)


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
