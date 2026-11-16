class_name EcoProfile
extends RefCounted
## T-434: the economy's part of the save, profile.eco (save version 2), and the v1 -> v2 migration. Pure functions on
## the profile Dictionary (no node): GameState uses them offline and the server can run the same ones (P64).
##
## profile.eco = {
##   fuel:  {full_at}                          instant the tank is full again (FuelTank)
##   day:   {date, runs: {route: n}, wins}     today's runs per route (fatigue) and wins (daily bonus); reset at midnight
##   clock: {seen, skew, back, jump, ...}       ClockGuard (clock moved back / jumped: marked, never punished)
##   log:   [{kind, route, outcome, pay, at}]   offline diary (hook for the server to check offline earnings, P64)
## }
## Parts in the repair shop carry owned[id].ready_at (RepairQueue). Bought parts carry owned[id].paid (resale).

const KEY := "eco"
const VERSION: int = 2
const LOG_MAX: int = 50


static func ensure(profile: Dictionary) -> Dictionary:
	if not (profile.get(KEY, null) is Dictionary):
		profile[KEY] = {}
	var e: Dictionary = profile[KEY]
	if not (e.get("fuel", null) is Dictionary):
		e["fuel"] = {"full_at": 0}
	if not (e.get("day", null) is Dictionary):
		e["day"] = {"date": "", "runs": {}, "wins": 0}
	if not (e.get("clock", null) is Dictionary):
		e["clock"] = {}
	if not (e.get("log", null) is Array):
		e["log"] = []
	return e


## Save v1 (before T-434) -> v2: money, parts, damage and progress stay as they are; the tank starts full and nothing
## is waiting in the repair shop. Idempotent. Returns true if it changed the profile.
static func migrate(profile: Dictionary) -> bool:
	var changed: bool = false
	if int(profile.get("version", 1)) < VERSION:
		profile["version"] = VERSION
		changed = true
	if not (profile.get(KEY, null) is Dictionary):
		changed = true
	ensure(profile)
	if changed:
		(profile[KEY] as Dictionary)["fuel"] = {"full_at": 0}
		var owned: Variant = profile.get("owned", {})
		if owned is Dictionary:
			for id in owned:
				if owned[id] is Dictionary:
					(owned[id] as Dictionary).erase("ready_at")
	return changed


## Effective "now" (unix s) for the economy, through the clock guard.
static func now(profile: Dictionary, p: EconomyParams) -> int:
	var e: Dictionary = ensure(profile)
	return ClockGuard.observe(e["clock"], TimeProvider.now(), TimeProvider.ticks_ms(), p.clock_jump_tolerance_s)


## Today's counters (a new day starts empty).
static func day(profile: Dictionary, now_s: int) -> Dictionary:
	var e: Dictionary = ensure(profile)
	var d: Dictionary = e["day"]
	var today: String = TimeProvider.day_of(now_s)
	if String(d.get("date", "")) != today:
		d["date"] = today
		d["runs"] = {}
		d["wins"] = 0
	return d


static func runs_today(profile: Dictionary, route_id: String, now_s: int) -> int:
	return int((day(profile, now_s)["runs"] as Dictionary).get(route_id, 0))


static func wins_today(profile: Dictionary, now_s: int) -> int:
	return int(day(profile, now_s)["wins"])


## After a race: count the route (fatigue) and the win (daily bonus); quick races count for nothing. Also writes the
## offline diary.
static func note_race(profile: Dictionary, kind: String, route_id: String, outcome: String, pay: int, now_s: int) -> void:
	var e: Dictionary = ensure(profile)
	if kind != "quick":
		var d: Dictionary = day(profile, now_s)
		if route_id != "":
			(d["runs"] as Dictionary)[route_id] = int((d["runs"] as Dictionary).get(route_id, 0)) + 1
		if outcome == "win":
			d["wins"] = int(d["wins"]) + 1
	var lg: Array = e["log"]
	lg.push_front({"kind": kind, "route": route_id, "outcome": outcome, "pay": pay, "at": now_s})
	if lg.size() > LOG_MAX:
		lg.resize(LOG_MAX)


static func fuel(profile: Dictionary) -> Dictionary:
	return ensure(profile)["fuel"]


static func clock(profile: Dictionary) -> Dictionary:
	return ensure(profile)["clock"]
