class_name FreightPlays
extends RefCounted
## T-518: which FREIGHT ROUTES (FreightRouteDef, r01..r10) the player already drove, kept in the profile. The freight
## market lets the player choose the route freely and marks the ones already done (FEITA x N) with the best time.
## Saved in `profile["freight_routes"]` = {"v": 1, "routes": {"r03": {"n": 2, "won": 1, "best": 245.8, "len": 6516.0}}}:
##  - n    = freight races finished on the route (delivered or not; a `--start=` debug run does not count);
##  - won  = deliveries (won races);
##  - best = best time of a DELIVERY (s) and `len` = the length of the track it was driven on (calibrated metres): a new
##    music/calibration makes the old time stale, so it is hidden (kept, never compared), like RaceRecord does for stretches.
## An older save has no such key: it reads as "nothing played" and `migrate` fills it once from the delivery history
## (contracts.done entries carry "froute" since the T-513). No SAVE_VERSION change: the key only adds data. Pure.

const KEY := "freight_routes"
const VERSION: int = 1
const LEN_TOLERANCE_M: float = 1.0


## The routes dictionary of the profile ({} when the save has none; creates the key so it can be written).
static func routes(profile: Dictionary) -> Dictionary:
	if not (profile.get(KEY, null) is Dictionary):
		profile[KEY] = {"v": VERSION, "routes": {}}
	var st: Dictionary = profile[KEY]
	if not (st.get("routes", null) is Dictionary):
		st["routes"] = {}
	return st["routes"]


static func entry(profile: Dictionary, id: String) -> Dictionary:
	var st: Variant = profile.get(KEY, null)
	if not (st is Dictionary) or not ((st as Dictionary).get("routes", null) is Dictionary):
		return {}
	var e: Variant = ((st as Dictionary)["routes"] as Dictionary).get(id, null)
	return e if e is Dictionary else {}


## Times the player finished a freight race on route `id` (0 = never).
static func count(profile: Dictionary, id: String) -> int:
	return int(entry(profile, id).get("n", 0))


static func played(profile: Dictionary, id: String) -> bool:
	return count(profile, id) > 0


## How many of `ids` were already played.
static func played_count(profile: Dictionary, ids: Array) -> int:
	var n: int = 0
	for id in ids:
		if played(profile, String(id)):
			n += 1
	return n


## Best delivery time on route `fr` today (-1 = none, of another track length, or not believable).
static func best(profile: Dictionary, fr: FreightRouteDef) -> float:
	if fr == null:
		return -1.0
	var e: Dictionary = entry(profile, String(fr.id))
	if not e.has("best"):
		return -1.0
	var cur: float = _length(fr)
	if cur > 0.0 and absf(float(e.get("len", 0.0)) - cur) > LEN_TOLERANCE_M:
		return -1.0
	var t: float = float(e["best"])
	return t if t > 0.0 and t >= cur / RaceRecord.MAX_PLAUSIBLE_SPEED else -1.0


## After a freight race on the contract's route: one more play, and on a delivery the best time. Returns true if it wrote.
static func note(profile: Dictionary, contract: Dictionary, res: Dictionary) -> bool:
	var id: String = String(contract.get("froute", ""))
	if id == "" or bool(res.get("debug_start", false)):
		return false
	var all: Dictionary = routes(profile)
	var e: Dictionary = all.get(id, {}) if all.get(id, null) is Dictionary else {}
	e["n"] = int(e.get("n", 0)) + 1
	if String(res.get("outcome", "win")) == "win":
		e["won"] = int(e.get("won", 0)) + 1
		var fr: FreightRouteDef = FreightRouteCatalog.find(id)
		var t: float = float(res.get("time", 0.0))
		var cur: float = _length(fr)
		var old: float = best(profile, fr) if fr != null else -1.0
		if t > 0.0 and t >= cur / RaceRecord.MAX_PLAUSIBLE_SPEED and (old < 0.0 or t < old):
			e["best"] = t
			e["len"] = cur
	all[id] = e
	return true


## Once per profile: a save from before the T-518 gets its deliveries back from the history (`contracts.done`, the last
## 10, each with "froute" since the T-513). Returns true if the profile changed.
static func migrate(profile: Dictionary) -> bool:
	if profile.get(KEY, null) is Dictionary and int((profile[KEY] as Dictionary).get("v", 0)) >= VERSION:
		return false
	var all: Dictionary = routes(profile)
	var st: Variant = profile.get("contracts", null)
	if st is Dictionary and (st as Dictionary).get("done", null) is Array:
		for c in (st as Dictionary)["done"]:
			var id: String = String((c as Dictionary).get("froute", "")) if c is Dictionary else ""
			if id == "":
				continue
			var e: Dictionary = all.get(id, {})
			e["n"] = int(e.get("n", 0)) + 1
			e["won"] = int(e.get("won", 0)) + 1
			all[id] = e
	(profile[KEY] as Dictionary)["v"] = VERSION
	return true


static func _length(fr: FreightRouteDef) -> float:
	if fr == null:
		return 0.0
	if fr.calibrated_length_m > 0.0:
		return fr.calibrated_length_m
	var r: RouteDef = fr.race_route()
	return r.length_m() if r != null else 0.0
