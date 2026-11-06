class_name RaceHighlights
extends RefCounted
## T-308 (B4): what this race improved, for the "NOVO RECORDE" banner of the result screen. Pure: it reads and updates
## the profile Dictionary (called by GameState.apply_race_result BEFORE the route record is overwritten, on the PC
## offline and on the server online; the server sends the list inside the result).
## Kinds (in order of importance):
##   first_win    first victory on this stretch
##   record_time  best time on the stretch improved            {old, new} seconds
##   grade        best grade (RaceGrade) on the stretch improved {old, new} grade index
##   destaque     highest Destaque ever finished a race with    {old, new}
## New profile keys (optional, old saves work without them): routes_done[id].best_grade, best_destaque.
## A key that did not exist yet is only filled in (no banner), so an old save does not get a fake "record".

const KINDS: Array[String] = ["first_win", "record_time", "grade", "destaque"]


## Computes the highlights, writes best_grade / best_destaque into `profile` and returns the list.
## Does not touch best_time / won (apply_race_result does it right after).
static func apply(profile: Dictionary, res: Dictionary, route_id: String) -> Array:
	var out: Array = []
	var won: bool = String(res.get("outcome", "win")) == "win"
	var g: int = RaceGrade.of(res)
	if route_id != "" and won and not bool(res.get("debug_start", false)):
		var done: Dictionary = profile.get("routes_done", {}) as Dictionary
		var rec: Dictionary = done.get(route_id, {}) as Dictionary
		var t: float = float(res.get("time", 0.0))
		var best: float = RaceRecord.best_time(rec, route_id)       # T-328: -1 = none or an impossible debug time
		if not bool(rec.get("won", false)):
			out.append({"kind": "first_win", "new": t})
		elif best >= 0.0 and RaceRecord.plausible(route_id, t) and t < best - 0.005:
			out.append({"kind": "record_time", "old": best, "new": t})
		if rec.has("best_grade"):
			if g < int(rec["best_grade"]):
				out.append({"kind": "grade", "old": int(rec["best_grade"]), "new": g})
				rec["best_grade"] = g
		else:
			rec["best_grade"] = g
		if not done.has(route_id):
			done[route_id] = rec
		profile["routes_done"] = done
	var d: int = int(res.get("destaque", 0))
	if profile.has("best_destaque"):
		if d > int(profile["best_destaque"]):
			out.append({"kind": "destaque", "old": int(profile["best_destaque"]), "new": d})
			profile["best_destaque"] = d
	else:
		profile["best_destaque"] = d
	return out


## Best grade ever on a stretch (-1 = none yet).
static func best_grade(profile: Dictionary, route_id: String) -> int:
	var rec: Dictionary = (profile.get("routes_done", {}) as Dictionary).get(route_id, {}) as Dictionary
	return int(rec.get("best_grade", -1))
