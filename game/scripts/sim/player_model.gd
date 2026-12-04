class_name PlayerModel
extends RefCounted
## T-604 (PROMPT 32 Parte 2, docs/CORRIDA_E_CHEFES.md secao 2.1): what the rivals know about ONE human's RECENT driving.
## Sliding window of 1 s buckets (AdaptationRules.window_s). Everything comes from the race state a driver could see
## (position, lane, signal, brake lamp, horn, Passing, crashes), read ONCE per tick before the bots decide, i.e. the
## state of the previous tick: no command is ever read before it happens and nothing about the future is known.
## Deterministic (no random numbers, no clock): server and offline compute the same from the same race.
## A pattern that holds stamps `seen[pattern] = time`; a reaction lasts `forget` s after the pattern stops (is_on()).

const SIDE: StringName = &"side"           # passes mostly on one side (favourite_side())
const LATE: StringName = &"late_brake"     # brakes late and hard before curves
const HORN: StringName = &"horn"           # horn / Passing spam near rivals
const ABRUPT: StringName = &"abrupt"       # double lane changes in a row
const ERRORS: StringName = &"errors"       # traffic/obstacle hits, curve escapes
const ATTACKER: StringName = &"attacker"   # spends the close time glued behind rivals
const DEFENDER: StringName = &"defender"   # spends the close time holding rivals behind
const PATTERNS: Array[StringName] = [SIDE, LATE, HORN, ABRUPT, ERRORS, ATTACKER, DEFENDER]

var rules: AdaptationRules
var truck: int = 0
var window: int = 30
var seen: Dictionary = {}                   # pattern -> last time (s) the pattern held
var side: int = 0                           # favourite side while SIDE holds: -1 left, +1 right
var error_t: float = -INF                   # time of the last mistake (edge)
var late_brake_t: float = -INF              # time of the last late hard brake (edge)
var passes_total: int = 0                   # telemetry
var _sec: int = -1
var _b: Dictionary = {}                     # counter -> PackedFloat32Array(window)
var _rel: Dictionary = {}                   # vehicle key -> -1 behind / +1 ahead of the player
var _prev_escape: bool = false
var _prev_jolts: int = 0
var _prev_changes: int = 0
var _last_change_t: float = -INF
var _prev_hb: bool = false
var _prev_passing: bool = false
var _prev_event: bool = false

const COUNTERS: Array[String] = ["left", "right", "late", "horn_s", "passing", "abrupt", "errors", "behind_s", "ahead_s"]


func _init(rules_: AdaptationRules = null, truck_: int = 0, window_: int = 0) -> void:
	rules = rules_ if rules_ != null else AdaptationRules.current()
	truck = truck_
	window = window_ if window_ > 0 else rules.window_s
	for c in COUNTERS:
		var a := PackedFloat32Array()
		a.resize(window)
		a.fill(0.0)
		_b[c] = a


func _add(counter: String, v: float, t: float) -> void:
	var a: PackedFloat32Array = _b[counter]
	a[int(t) % window] += v
	_b[counter] = a


## Sum of the last `secs` buckets (the current one included).
func total(counter: String, secs: int = 0) -> float:
	var a: PackedFloat32Array = _b[counter]
	var n: int = window if secs <= 0 else mini(secs, window)
	var s: float = 0.0
	for k in n:
		s += a[posmod(_sec - k, window)]
	return s


## Reaction on: the pattern held less than `forget_s` ago.
func is_on(pattern: StringName, forget_s: float, now: float) -> bool:
	return seen.has(pattern) and now - float(seen[pattern]) <= forget_s


## Once per tick, before the bots decide (DisputeContext.update).
func observe(sim: RaceSim) -> void:
	if truck < 0 or truck >= sim.trucks.size():
		return
	var p: TruckSim = sim.trucks[truck]
	var now: float = sim.time
	var sec: int = int(now)
	if sec != _sec:
		if _sec >= 0:
			_evaluate(now)
		for k in range(maxi(_sec + 1, sec - window + 1), sec + 1):   # clear the buckets of the new second(s)
			for c in COUNTERS:
				var a: PackedFloat32Array = _b[c]
				a[k % window] = 0.0
				_b[c] = a
		_sec = sec
	var dt: float = RaceSim.FIXED_DT
	_passes(sim, p, now)
	# late hard brake: brake lamp edge with the speed above the safe speed of the curve ahead (what the rival also sees)
	var hb: bool = p.hard_braking
	if hb and not _prev_hb:
		var look: float = 30.0 + p.speed * 1.6
		var safe: float = INF
		var probe: float = 10.0
		while probe <= look:
			safe = minf(safe, TruckSim.curve_safe_speed(sim.track.curve_at(p.z + p.length + probe), p.grip()))
			probe += 12.0
		if p.speed > safe * rules.late_brake_over:
			_add("late", 1.0, now)
			late_brake_t = now
	_prev_hb = hb
	# horn / Passing near a rival
	var near: bool = _near_bot(sim, p)
	if p.horn and near:
		_add("horn_s", dt, now)
	if p.passing_active and not _prev_passing and near:
		_add("passing", 1.0, now)
	_prev_passing = p.passing_active
	# abrupt: a lane change less than abrupt_gap_s after the previous one
	if p.lane_changes > _prev_changes:
		if now - _last_change_t < rules.abrupt_gap_s:
			_add("abrupt", 1.0, now)
		_last_change_t = now
	_prev_changes = p.lane_changes
	# mistakes: curve escape, traffic hit (jolt), event obstacle contact
	var ev_hit: bool = not p.event_contact.is_empty() and String(p.event_contact.get("kind", "")) == "obstacle"
	if (p.escaping and not _prev_escape) or p.jolts > _prev_jolts or (ev_hit and not _prev_event):
		_add("errors", 1.0, now)
		error_t = now
	_prev_escape = p.escaping
	_prev_jolts = p.jolts
	_prev_event = ev_hit
	# stance: glued behind a rival (< 30 m) or holding one behind
	for j in sim.trucks.size():
		var o: TruckSim = sim.trucks[j]
		if j == truck or not o.is_bot:
			continue
		var gap_ahead: float = o.z - (p.z + p.length)      # the rival's tail ahead of my nose
		var gap_behind: float = p.z - (o.z + o.length)     # my tail ahead of the rival's nose
		if gap_ahead > -2.0 and gap_ahead < 30.0:
			_add("behind_s", dt, now)
		elif gap_behind > -2.0 and gap_behind < 30.0:
			_add("ahead_s", dt, now)


func _near_bot(sim: RaceSim, p: TruckSim) -> bool:
	for j in sim.trucks.size():
		var o: TruckSim = sim.trucks[j]
		if j != truck and o.is_bot and absf(o.z - p.z) < rules.near_m:
			return true
	return false


## Overtakes of trucks and traffic cars close to the player: the side is where the player was when he got past.
func _passes(sim: RaceSim, p: TruckSim, now: float) -> void:
	var look: float = rules.pass_look_m
	var keep: Dictionary = {}
	for j in sim.trucks.size():
		if j != truck:
			_cross("t%d" % j, sim.trucks[j].z, sim.trucks[j].x, p, now, keep)
	if sim.traffic != null:
		for c in sim.traffic.cars:
			if not c.wrecked and absf(c.z - p.z) < look:
				_cross("c%d" % c.get_instance_id(), c.z, c.x, p, now, keep)
	_rel = keep


func _cross(key: String, oz: float, ox: float, p: TruckSim, now: float, keep: Dictionary) -> void:
	var dz: float = p.z - oz
	if absf(dz) > rules.pass_look_m:
		return
	var rel: int = 1 if dz > 1.0 else (-1 if dz < -1.0 else 0)
	var prev: int = int(_rel.get(key, rel))
	if rel == 0:
		keep[key] = prev
		return
	if prev == -1 and rel == 1 and absf(dz) < 15.0:      # got past it (a recycled car jumping ahead is not a pass)
		_add("left" if p.x < ox else "right", 1.0, now)
		passes_total += 1
	keep[key] = rel


## At each new second: which patterns hold in the window (stamps `seen`).
func _evaluate(now: float) -> void:
	var l: float = total("left")
	var r: float = total("right")
	var n: float = l + r
	if n >= float(rules.side_min_passes) and maxf(l, r) / n >= rules.side_min_share:
		seen[SIDE] = now
		side = -1 if l > r else 1
	if total("late") >= float(rules.late_brake_min):
		seen[LATE] = now
	if total("horn_s", rules.horn_window_s) >= rules.horn_min_s or total("passing", rules.horn_window_s) >= float(rules.passing_min):
		seen[HORN] = now
	if total("abrupt") >= float(rules.abrupt_min):
		seen[ABRUPT] = now
	if total("errors") >= float(rules.errors_min):
		seen[ERRORS] = now
	var bs: float = total("behind_s")
	var as_: float = total("ahead_s")
	if bs + as_ >= rules.stance_min_s:
		if bs / (bs + as_) >= rules.stance_share:
			seen[ATTACKER] = now
		elif as_ / (bs + as_) >= rules.stance_share:
			seen[DEFENDER] = now
