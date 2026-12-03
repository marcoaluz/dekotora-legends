extends BotDriver
## T-601 (PROMPT 32, Parte 1): PROTOTYPE of the "disputa até o fim" AI (docs/CORRIDA_E_CHEFES.md 3a), measuring tool only:
## the game never uses this file. It answers one question before the Marco decides: does the dispute last WITHOUT any
## numeric assistance if the rival only DRIVES better (states, draft, defence), with the same truck and the same physics?
## On top of today's BotDriver (same commands, same truck, nothing added to the physics):
##   CHASE   the player is ahead (a racer knows his position; v2: no sight limit, `persistence` s at most per chase):
##           pedal up to 100% of ITS OWN truck (never above: the engine limiter is the same for everyone), curve speed
##           at least the safe speed (v2: max(own margin, 1.0)) + `risk`, overtakes traffic sooner (a person does)
##   DRAFT   the player 8..60 m ahead: lines up behind him (the normal draft of RaceSim does the rest)
##   ATTACK  in the draft and close: pulls out to pass (the normal "obstacle ahead" overtake, without the long wait)
##   DEFEND  the player right behind (mirror range): moves into his lane, at most every DEFEND_EVERY s
## Information: only what a driver sees (the player within VIS_AHEAD_M ahead / MIRROR_M behind), no future, no track
## beyond the usual look-ahead. Deterministic (no new random numbers).

const VIS_AHEAD_M: float = 250.0         # v1 sight limit (kept for --proto=v1 comparisons)
const CHASE_CURVE_FLOOR: float = 1.0     # v2: when chasing, at least the safe speed of the curve
const MIRROR_M: float = 60.0
const CHASE_PACE: float = 1.0
const DRAFT_GAP := Vector2(8.0, 60.0)
const ATTACK_GAP_M: float = 18.0
const DEFEND_GAP := Vector2(4.0, 30.0)
const DEFEND_EVERY: float = 3.0

var risk: float = 0.03                  # extra curve margin when chasing (tolerance to risk)
var version: int = 2                    # 1 = first prototype (250 m sight, own curve margin); 2 = race position, curve floor
var persistence: float = 600.0          # s chasing before giving up (profile; 600 = never in a race)
var chase_s: float = 0.0                # telemetry: seconds in CHASE (pedal at 100%)
var draft_moves: int = 0
var attacks: int = 0
var defends: int = 0
var _chasing: bool = false
var _def_t: float = 0.0


func _bp(key: String, normal: Variant) -> Variant:
	if key == "speed_fraction" and _chasing:
		return CHASE_PACE
	return super._bp(key, normal)


func _safe_speed(curve: float, grip: float) -> float:
	if not _chasing:
		return super._safe_speed(curve, grip)
	if version >= 2:
		return TruckSim.curve_safe_speed(curve, grip) * (maxf(CURVE_MARGIN[difficulty], CHASE_CURVE_FLOOR) + risk)
	return super._safe_speed(curve, grip) * (1.0 + risk)


func command_for(sim: RaceSim, index: int, dt: float) -> Commands:
	var me: TruckSim = sim.trucks[index]
	_def_t -= dt
	var pi: int = _human(sim, index)
	_chasing = false
	if pi >= 0 and sim.time > float(_bp("start_grace", DUEL_START_GRACE)):
		var p: TruckSim = sim.trucks[pi]
		var dz: float = p.z - me.z                    # > 0: the player is ahead
		if dz > 2.0 and (dz < VIS_AHEAD_M or version >= 2) and chase_s < persistence:
			_chasing = true
			chase_s += dt
			if dz > DRAFT_GAP.x and dz < DRAFT_GAP.y and p.lane != target_lane and Lanes.is_road_lane(p.lane) \
					and absi(p.lane - me.lane) == 1 and _lane_side_clear(sim, me, index, p.lane, pi) and _open(sim, me, p.lane):
				target_lane = p.lane                     # line up for the draft
				_lane_timer = 1.2
				draft_moves += 1
			elif dz < ATTACK_GAP_M and p.lane == me.lane:
				_blocked_time = maxf(_blocked_time, STUCK_DELAY[difficulty])   # pull out now (the usual overtake)
				attacks += 1
			elif _blocked_time > 0.0:
				_blocked_time = maxf(_blocked_time, STUCK_DELAY[difficulty] * 0.5)   # traffic: does not wait as long
		elif dz < -DEFEND_GAP.x and dz > -DEFEND_GAP.y and _def_t <= 0.0 and p.lane != me.lane and Lanes.is_road_lane(p.lane):
			var step_lane: int = me.lane + signi(p.lane - me.lane)
			if _lane_side_clear(sim, me, index, step_lane, pi) and _open(sim, me, step_lane):
				target_lane = step_lane
				_closing_lane = step_lane
				_lane_timer = 1.5
				_def_t = DEFEND_EVERY
				defends += 1
	return super.command_for(sim, index, dt)


func _human(sim: RaceSim, index: int) -> int:
	for j in sim.trucks.size():
		if j != index and not sim.trucks[j].is_bot and sim.trucks[j].finish_position == 0:
			return j
	return -1
