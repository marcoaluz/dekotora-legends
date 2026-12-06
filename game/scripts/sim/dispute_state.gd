class_name DisputeState
extends RefCounted
## T-604: the state, the outputs read by BotDriver and the telemetry of the rival's "disputa ate o fim" brain.
## Split in three for size: DisputeState (this: data) <- DisputeMoves (attack, draft, defend, weave, mistakes) <-
## DisputeBrain (who to fight, which state, adaptation). Use DisputeBrain; see its header for the rules.

enum State { CRUISE, CHASE, DRAFT, ATTACK, DEFEND, RECOVER, BLOCK }
const STATE_IDS: Array[String] = ["cruise", "chase", "draft", "attack", "defend", "recover", "block"]
const NO_DZ: float = 1e9

var behavior: RivalBehavior
var ctx: DisputeContext
var start_grace: float = 8.0
var difficulty: int = -1        # row of the DisputeRules tables (0 Facil .. 3 Chefao); -1 = the context's
# outputs, read by BotDriver right after think()
var active: bool = false        # false = BotDriver drives exactly as before this tick
var state: int = State.CRUISE
var prey: int = -1
var pace: float = -1.0          # fraction of his own top speed (-1 = BotDriver's own)
var curve_margin: float = -1.0  # factor over the safe curve speed (-1 = BotDriver's own)
var stuck_scale: float = 1.0    # x STUCK_DELAY
var lane_wish: int = -1
var wish_hold: float = 1.0
var wish_closing: bool = false
var tap_wait: float = -1.0      # s between the signal and the move (attack: the readable warning)
var passing: bool = false
var horn: bool = false
var duel_pace: bool = true      # false: the duel never slows him down to stay alongside (he wants to pass)
var no_press: bool = false      # keeps lateral room: no pressing (precise temper, abrupt player)
var react_mult: float = 1.0     # x reaction to the player's signal on `react_side` (0 = both sides)
var react_side: int = 0
var react_add: float = 0.0      # + s of reaction to a signal towards `react_add_side` (Daigo: the outside of the curve)
var react_add_side: int = 0
var mirror_range: float = -1.0  # BLOCK range (-1 = BotDriver's)
var follow_gap: float = -1.0    # behind the player in the fight: follows down to this gap instead of braking at the horizon
var cruise_cap: float = 1.0     # T-621: pedal in CRUISE (not fighting), fraction of HIS truck (DisputeRules.cruise_pace)
# telemetry (tests, measuring tool)
var counts: Dictionary = {"attack": 0, "defend": 0, "draft": 0, "recover": 0, "error": 0, "weave": 0, "closed": 0}
var adapt_hits: Dictionary = {}
var state_s: PackedFloat32Array = PackedFloat32Array([0, 0, 0, 0, 0, 0, 0])
var phase2_t: float = -1.0
var events: Array[Dictionary] = []

var _rng := RandomNumberGenerator.new()
var _prev_dz: float = NO_DZ
var _recover_t: float = 0.0
var _chase_out: float = 0.0
var _pushed: bool = false
var _def_t: float = 0.0
var _attack_cd: float = 0.0
var _attack_cool: float = 0.0
var _attack_lane: int = -1
var _closed: int = 0
var _draft_cd: float = 0.0
var _err_t: float = 0.0
var _err_wide: bool = false
var _err_cd: float = 0.0
var _in_curve: bool = false
var _weave_t: float = 0.0
var _horn_t: float = 0.0
var _punished_t: float = -INF
var _attack_pending: float = 0.0
var _adapt_last: Dictionary = {}      # pattern -> last time its reaction was on
var _def_moves: int = 0               # DEFEND moves in this approach (reset when the player drops back or gets past)
# T-606: voice marks (DisputeBrain._voice_marks; they never change a decision)
var _call_gap: float = 0.0            # last gap to the player ahead (-1 = he was not ahead)
var _chase_call_t: float = 0.0
var _lost_s: float = 0.0
var _lost: bool = false
const MAX_EVENTS: int = 64            # nobody drained the events (no voice director): keep only the last ones


func _init(behavior_: RivalBehavior = null, ctx_: DisputeContext = null, seed_: int = 1) -> void:
	behavior = behavior_ if behavior_ != null else RivalBehavior.new()
	ctx = ctx_ if ctx_ != null else DisputeContext.new()
	_rng.seed = hash("dispute:%d" % seed_)


func _diff() -> int:
	return clampi(difficulty if difficulty >= 0 else ctx.difficulty, 0, 3)


func take_events() -> Array[Dictionary]:
	var out: Array[Dictionary] = events.duplicate()
	events.clear()
	return out


func _emit(sim: RaceSim, index: int, what: String, extra: Dictionary = {}) -> void:
	var e: Dictionary = {"type": "ai", "truck": index, "what": what, "time": sim.time, "prey": prey}
	e.merge(extra)
	events.append(e)
	if events.size() > MAX_EVENTS:
		events.pop_front()


func _reset_outputs() -> void:
	active = false
	pace = -1.0
	curve_margin = -1.0
	stuck_scale = 1.0
	lane_wish = -1
	wish_hold = 1.0
	wish_closing = false
	tap_wait = -1.0
	passing = false
	horn = false
	duel_pace = true
	no_press = false
	react_mult = 1.0
	react_side = 0
	react_add = 0.0
	react_add_side = 0
	mirror_range = -1.0
	follow_gap = -1.0


## Daichi: the second phase at `phase2_at` of the route (rule in data, once per race).
func _behavior_now(sim: RaceSim, me: TruckSim, index: int) -> RivalBehavior:
	if phase2_t < 0.0 and behavior.phase2 != null and behavior.phase2_at > 0.0 and me.z >= sim.finish_z * behavior.phase2_at:
		phase2_t = sim.time
		_emit(sim, index, "phase_two")
	return behavior.phase2 if phase2_t >= 0.0 and behavior.phase2 != null else behavior


## Counts a reaction; the FIRST time a pattern switches a reaction on, the rival says so (voice: he "noticed").
func _hit(sim: RaceSim, index: int, pattern: StringName, what: String = "") -> void:
	var last: float = float(_adapt_last.get(pattern, -INF))
	if sim.time - last > 5.0:
		adapt_hits[pattern] = int(adapt_hits.get(pattern, 0)) + 1
		_emit(sim, index, what if what != "" else "adapt_noticed", {"pattern": String(pattern)})
	_adapt_last[pattern] = sim.time


## Strongest curvature (signed) in the next `look` m.
func _curve_ahead(sim: RaceSim, me: TruckSim, look: float) -> float:
	var best: float = 0.0
	var probe: float = 10.0
	while probe <= look:
		var c: float = sim.track.curve_at(me.z + me.length + probe)
		if absf(c) > absf(best):
			best = c
		probe += 15.0
	return best
