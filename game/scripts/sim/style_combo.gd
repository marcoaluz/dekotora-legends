class_name StyleCombo
extends RefCounted
## T-308 etapa 2 (A1): style combo. Pure OBSERVER of the race (server and offline, like VoiceDirector): it reads the
## RaceSim state and the events of each tick, never changes the physics. Every human truck builds a chain of points:
##   pass     overtaking a traffic car in the next lane (+1); inside a tunnel x2
##   close    "rente": lateral gap under CLOSE_GAP_M (+3, x2 in a tunnel); under VERY_CLOSE_M = "very" (dramatic pause)
##   rival    overtaking another truck (+3); the route rival / boss (+5, dramatic pause)
##   drift    tyres singing in a curve (TruckSim.skid) without losing the lane, each DRIFT_EVERY s (+1)
##   clean    each CLEAN_EVERY s at speed without touching anything (+1)
## Any contact (truck, traffic, cone, scrape, obstacle) breaks the chain. The best chain of the race pays a small
## style bonus in the result (only on a win; numbers in docs/BALANCEAMENTO.md, "Combo de estilo").
## Output events: {"type": "combo", "truck", "value", "gain", "why", "very", "tunnel"} and
## {"type": "combo_break", "truck", "value"}; online the server (Room) sends them in s_events like the other events
## (T-321: new event types only, the protocol stays 30; an old client ignores them).

const X_TO_M: float = 7.2                 # x units -> metres (Lanes: 0,5 = 3,6 m)
const PASS_GAP_M: float = 3.0             # passes farther than this (2 lanes away) do not count
const CLOSE_GAP_M: float = 0.9
const VERY_CLOSE_M: float = 0.45
const PASS_MIN_REL: float = 0.5           # m/s faster than the car when passing it
const PASS_POINTS: int = 1
const CLOSE_POINTS: int = 3
const RIVAL_POINTS: int = 3
const BOSS_POINTS: int = 5
const TIGHT_BONUS: int = 2                # T-606 (corrida_intensa): tight overtake (< 0.9 m, no contact) +2
const FORCED_MINUS: int = 2               # T-606: forced overtake (with contact) -2 (never below 1)
const TUNNEL_MUL: int = 2
const DRIFT_SKID: float = 0.55
const DRIFT_EVERY: float = 1.0
const CLEAN_EVERY: float = 15.0
const MIN_SPEED: float = 15.0             # m/s: drift/clean only count at speed
const MILESTONE: int = 5                  # the HUD flares at x5, x10, x15...
const BREAK_MIN: int = 3                  # the HUD only says "COMBO PERDIDO" if the chain had this much (else it hides)
const BONUS_PER_POINT: int = 120          # ¥ per point of the best chain (proposal)
const BONUS_MAX: int = 6000
const ALONG_PAD: float = 1.0              # m: "alongside" window around the truck body

class Chain:
	extends RefCounted
	var value: int = 0
	var best: int = 0
	var passes: int = 0
	var close: int = 0
	var drift_t: float = 0.0
	var clean_t: float = 0.0
	var along: Dictionary = {}            # TrafficSim.Car -> smallest |dx| while side by side


var chains: Array[Chain] = []
var tunnels: Array[Vector2] = []          # (start m, length m), RouteDef.tunnels
var boss: int = -1                        # truck index of the route rival (campaign 1x1); -1 = none
var humans_only: bool = true


func setup(n: int, tunnels_: Array[Vector2] = [], boss_: int = -1) -> void:
	chains.clear()
	for i in n:
		chains.append(Chain.new())
	tunnels = tunnels_
	boss = boss_


func in_tunnel(z: float) -> bool:
	for t in tunnels:
		if z >= t.x and z <= t.x + t.y:
			return true
	return false


## Lateral gap (m) between a truck and a car at |dx| (x units), body to body.
static func gap_m(dx: float, car_width_x: float) -> float:
	return (absf(dx) - (TruckSim.WIDTH_X + car_width_x) * 0.5) * X_TO_M


## Points of a traffic pass with this gap (0 = does not count).
static func pass_points(gap: float) -> int:
	if gap > PASS_GAP_M:
		return 0
	return CLOSE_POINTS if gap < CLOSE_GAP_M else PASS_POINTS


## Style bonus (¥) of the best chain.
static func bonus_for(best: int) -> int:
	return mini(maxi(best, 0) * BONUS_PER_POINT, BONUS_MAX)


## One tick (after RaceSim.step, with its events). Returns the combo events of the tick.
func step(sim: RaceSim, evs: Array[Dictionary], dt: float = RaceSim.FIXED_DT) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if chains.size() != sim.trucks.size():
		setup(sim.trucks.size(), tunnels, boss)
	for e in evs:
		match String(e.get("type", "")):
			"truck":
				_break(int(e["a"]), out)
				_break(int(e["b"]), out)
			"traffic", "event_obstacle", "event_cone", "event_scrape":
				_break(int(e["truck"]), out)
			"overtake":
				var i: int = int(e["truck"])
				if _counts(sim, i):
					var b: bool = int(e["over"]) == boss
					var pts: int = BOSS_POINTS if b else RIVAL_POINTS
					match String(e.get("kind", "")):       # T-606: only with corrida_intensa (PassKinds)
						"tight":
							pts += TIGHT_BONUS
						"forced":
							pts = maxi(pts - FORCED_MINUS, 1)
					_gain(sim, i, pts, "boss" if b else "rival", b, out)
	for i in sim.trucks.size():
		if not _counts(sim, i):
			continue
		var t: TruckSim = sim.trucks[i]
		var ch: Chain = chains[i]
		if sim.traffic != null:
			_traffic_passes(sim, i, t, ch, out)
		if t.skid >= DRIFT_SKID and not t.escaping and t.speed >= MIN_SPEED:
			ch.drift_t += dt
			if ch.drift_t >= DRIFT_EVERY:
				ch.drift_t -= DRIFT_EVERY
				_gain(sim, i, 1, "drift", false, out)
		else:
			ch.drift_t = 0.0
		if t.speed >= MIN_SPEED:
			ch.clean_t += dt
			if ch.clean_t >= CLEAN_EVERY:
				ch.clean_t -= CLEAN_EVERY
				_gain(sim, i, 1, "clean", false, out)
	return out


func _counts(sim: RaceSim, i: int) -> bool:
	if i < 0 or i >= sim.trucks.size():
		return false
	var t: TruckSim = sim.trucks[i]
	return not (humans_only and t.is_bot) and t.finish_position == 0 and not t.timed_out


func _traffic_passes(sim: RaceSim, i: int, t: TruckSim, ch: Chain, out: Array[Dictionary]) -> void:
	var rear: float = t.z - ALONG_PAD
	var front: float = t.z + t.length + ALONG_PAD
	var seen: Dictionary = {}
	for c in sim.traffic.cars:
		if c.wrecked:
			continue
		var side: bool = c.z < front and c.z + c.length > rear
		if side:
			seen[c] = true
			var dx: float = absf(c.x - t.x)
			ch.along[c] = minf(float(ch.along.get(c, dx)), dx)
	for c in ch.along.keys():
		if seen.has(c):
			continue
		var car: TrafficSim.Car = c as TrafficSim.Car
		var min_dx: float = float(ch.along[c])
		ch.along.erase(c)
		if car == null or car.wrecked or car.z + car.length > rear or t.speed < car.speed + PASS_MIN_REL:
			continue                                 # it went ahead (or vanished): not a pass
		var gap: float = gap_m(min_dx, car.width_x)
		var pts: int = pass_points(gap)
		if pts <= 0:
			continue
		var close: bool = pts == CLOSE_POINTS
		ch.passes += 1
		if close:
			ch.close += 1
		_gain(sim, i, pts, "close" if close else "pass", close and gap < VERY_CLOSE_M, out)


func _gain(sim: RaceSim, i: int, pts: int, why: String, very: bool, out: Array[Dictionary]) -> void:
	var ch: Chain = chains[i]
	var tun: bool = why in ["pass", "close"] and in_tunnel(sim.trucks[i].z)
	var g: int = pts * (TUNNEL_MUL if tun else 1)
	ch.value += g
	ch.best = maxi(ch.best, ch.value)
	out.append({"type": "combo", "truck": i, "value": ch.value, "gain": g, "why": why, "very": very, "tunnel": tun})


func _break(i: int, out: Array[Dictionary]) -> void:
	if i < 0 or i >= chains.size():
		return
	var ch: Chain = chains[i]
	ch.clean_t = 0.0
	ch.drift_t = 0.0
	if ch.value <= 0:
		return
	out.append({"type": "combo_break", "truck": i, "value": ch.value})   # T-321: always (the HUD must zero)
	ch.value = 0


func best_of(i: int) -> int:
	return chains[i].best if i >= 0 and i < chains.size() else 0


## Writes the combo into a result of RaceRules.build_result: style_best, style_bonus (only on a win) and the pay.
static func apply_to_result(res: Dictionary, best: int) -> void:
	if res.has("style_best"):
		return                                   # already applied (the offline scene may call it twice)
	res["style_best"] = best
	var won: bool = String(res.get("outcome", "win")) == "win"
	var bonus: int = bonus_for(best) if won else 0
	res["style_bonus"] = bonus
	res["pay"] = int(res.get("pay", 0)) + bonus


## Milestone reached by going from `before` to `after` (0 = none): 5, 10, 15...
static func milestone(before: int, after: int) -> int:
	if after <= 0 or after / MILESTONE <= before / MILESTONE:
		return 0
	return (after / MILESTONE) * MILESTONE
