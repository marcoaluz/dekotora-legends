class_name RaceReplayMoment
extends RefCounted
## T-611 (PROMPT 32 Parte 2, item 9; docs/CORRIDA_E_CHEFES.md 7 "Clipe do melhor momento"): how much an event of the
## race is worth as the replay of the result screen. Pure reading of the event and of the simulation (never writes).
## The best moment of the race is the event with the highest score (a tie goes to the later one, closer to the finish).
## Score 0 = not a moment (events of other trucks, sounds, voices). Numbers proposed, adjustable in stage 3:
##   photo-finish (you and a rival within 0.3 s at the line) ............................ 90
##   your overtake 40, +30 if tight (< 0.9 m side clearance), +15 if forced ............. 40..70
##   you were overtaken 20, +25 if tight ............................................... 20..45
##   truck contact with you 25 + 5 per m/s of impact (at most +25) ...................... 25..50
##   you hit a traffic car ............................................................. 15
##   your arrival (always there: the replay falls back to it) .......................... 10

const PHOTO: float = 90.0
const PHOTO_GAP_S: float = 0.3              # = RaceCinematic.PHOTO_GAP_S (the photo-finish of the result screen)
const PASS_MINE: float = 40.0
const PASS_THEIRS: float = 20.0
const TIGHT_MINE: float = 30.0
const TIGHT_THEIRS: float = 25.0
const FORCED: float = 15.0
const HIT: float = 25.0
const HIT_PER_MS: float = 5.0
const HIT_MAX_EXTRA: float = 25.0
const TRAFFIC: float = 15.0
const FINISH: float = 10.0


## {"score": float, "other": truck index or -1, "kind": String}; score 0 = not a moment.
static func score(e: Dictionary, sim: RaceSim, player: int) -> Dictionary:
	var none: Dictionary = {"score": 0.0, "other": -1, "kind": ""}
	if sim == null or player < 0 or player >= sim.trucks.size():
		return none
	match String(e.get("type", "")):
		"overtake":
			var a: int = int(e.get("truck", -1))
			var b: int = int(e.get("over", -1))
			if (a != player and b != player) or not _valid(sim, a) or not _valid(sim, b):
				return none
			var mine: bool = a == player
			var kind: String = String(e.get("kind", ""))
			var tight: bool = kind == "tight" or (kind == "" and RaceCinematic.clearance_m(sim.trucks[a], sim.trucks[b]) < RaceCinematic.TIGHT_M)
			var s: float = PASS_MINE if mine else PASS_THEIRS
			if tight:
				s += TIGHT_MINE if mine else TIGHT_THEIRS
			elif kind == "forced":
				s += FORCED
			return {"score": s, "other": b if mine else a, "kind": ("pass" if mine else "passed") + ("_tight" if tight else "")}
		"truck":
			var a: int = int(e.get("a", -1))
			var b: int = int(e.get("b", -1))
			if a != player and b != player:
				return none
			var other: int = b if a == player else a
			var s: float = HIT + clampf(float(e.get("force", 0.0)) * HIT_PER_MS, 0.0, HIT_MAX_EXTRA)
			return {"score": s, "other": other if _valid(sim, other) else -1, "kind": "hit"}
		"traffic":
			if int(e.get("truck", -1)) != player:
				return none
			return {"score": TRAFFIC, "other": -1, "kind": "traffic"}
		"finish":
			var who: int = int(e.get("truck", -1))
			var me: TruckSim = sim.trucks[player]
			if who != player and me.finish_time < 0.0:
				return none
			var near: int = photo_rival(sim, player)
			if near >= 0:
				return {"score": PHOTO, "other": near, "kind": "photo"}
			if who == player:
				return {"score": FINISH, "other": -1, "kind": "finish"}
	return none


## The rival within PHOTO_GAP_S of you at the line (-1 = none). You must have finished; a rival still racing counts by
## the time he needs to reach the line at his speed (the same rule as RaceCinematic._check_photo).
static func photo_rival(sim: RaceSim, player: int) -> int:
	var me: TruckSim = sim.trucks[player]
	if me.finish_time < 0.0:
		return -1
	var best: int = -1
	var best_gap: float = PHOTO_GAP_S
	for k in sim.trucks.size():
		if k == player:
			continue
		var o: TruckSim = sim.trucks[k]
		var gap: float = absf(o.finish_time - me.finish_time) if o.finish_time >= 0.0 \
				else (sim.finish_z - o.z) / maxf(o.speed, 1.0)
		if gap < best_gap:
			best_gap = gap
			best = k
	return best


static func _valid(sim: RaceSim, i: int) -> bool:
	return i >= 0 and i < sim.trucks.size()
