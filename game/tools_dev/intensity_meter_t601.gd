extends RefCounted
## T-601 (PROMPT 32, Parte 1): measures the "intensity" of ONE race between the player (truck 0) and the rival (truck 1).
## Pure observer: it reads RaceSim, the events of each tick (RaceSim + StyleCombo + VoiceDirector) and the rival's
## BotDriver counters; it never changes anything. Used by tools_dev/race_intensity_t601.gd.
## gap = player.z - rival.z (> 0: the player is ahead), in metres.
## A MOMENT ("evento marcante") = overtake between the two, contact between the two, a near miss with the rival, a close
## pass in traffic (StyleCombo "close"), a hard hit in traffic or an obstacle, the rival closing/mirroring/cutting in
## near the player, the start of a side-by-side, the rival's Passing scare, the rival leaving the road near the player.
## Moments closer than MERGE_S are one moment.
## T-604: with the dispute AI (DisputeBrain) two more VISIBLE rival moves count as moments: a DEFEND move (he changes into
## the player's lane right in front of him, "fecha a porta") and an ATTACK start (signal and pull out to pass, < 28 m
## behind). `momentos_v1` / `max_sem_evento_v1` keep the T-601 definition (without them) for an honest comparison.

const CONTACT_M: float = 30.0          # |gap| up to this = "in contact" (disputa)
const DEAD_M: float = 100.0            # |gap| above this for DEAD_S or more = "dead race"
const DEAD_S: float = 10.0
const SEPARATED_M: float = 50.0        # after the player passes the rival: the rival is "dropped" past this
const RECAPTURE_M: float = 20.0        # ... and "back in contact" again under this
const SIDE_M: float = 12.0             # |gap| under this in another lane = side by side
const NEAR_MISS_M: float = 0.9         # lateral clearance (m) between the two bodies without touching
const MERGE_S: float = 3.0
const X_TO_M: float = 7.2
const TRUCK_W_M: float = 2.5

var dt: float = RaceSim.FIXED_DT
var bot: BotDriver
var r: Dictionary = {}                 # the results (see `reset`)
var trace: Array[String] = []          # "t,gap,player_kmh,rival_kmh,player_lane,rival_lane" every TRACE_S
var trace_every: float = 1.0
var voice_by_trigger: Dictionary = {}

var _moments: PackedFloat32Array = PackedFloat32Array()
var _moments_v1: PackedFloat32Array = PackedFloat32Array()
var _prev_brain: Vector2i = Vector2i.ZERO   # T-604: defend, attack counters of the DisputeBrain
var _dead_run: float = 0.0
var _far_run: float = 0.0
var _after_pass: int = 0               # 0 none, 1 passed (waiting separation), 2 separated (waiting recapture)
var _sep_side: int = 0                 # whoever leads, no overtake needed: 0 in contact, +1 rival dropped (> SEPARATED_M
                                       # behind the player), -1 player dropped (> SEPARATED_M behind the rival)
var _side: bool = false
var _side_cd: float = 0.0
var _near: bool = false
var _prev_bot: Vector3i = Vector3i.ZERO   # press, mirror, cut-in counters
var _prev_off: int = 0
var _trace_t: float = 0.0
var _gap_sum: float = 0.0
var _ticks: int = 0


func reset(bot_: BotDriver) -> void:
	bot = bot_
	r = {"overtakes_given": 0, "overtakes_suffered": 0, "lead_changes": 0, "near_miss_rival": 0, "close_traffic": 0,
		"hits_rival": 0, "hits_traffic": 0, "hits_obstacle": 0, "draft_player_s": 0.0, "draft_rival_s": 0.0,
		"gap_mean_m": 0.0, "gap_max_m": 0.0, "gap_final_m": 0.0, "ahead_pct": 0.0, "contact_s": 0.0, "dead_s": 0.0,
		"max_no_contact_s": 0.0, "passes_on_rival": 0, "separated": 0, "recaptured": 0, "moments": 0,
		"mean_between_s": 0.0, "max_no_moment_s": 0.0, "rival_press": 0, "rival_mirror": 0, "rival_cut_in": 0,
		"side_by_side": 0, "rival_off_road": 0, "passing_scare": 0, "voice_lines": 0, "assist_s": 0.0, "dur_s": 0.0,
		"rival_dropped": 0, "rival_back": 0, "player_dropped": 0, "player_back": 0, "rival_defend": 0, "rival_attack": 0,
		"moments_v1": 0, "mean_between_v1_s": 0.0, "max_no_moment_v1_s": 0.0}
	_sep_side = 0
	_moments = PackedFloat32Array([0.0])
	_moments_v1 = PackedFloat32Array([0.0])
	_prev_brain = _brain_counts()
	_prev_bot = Vector3i(bot.press_count, bot.mirror_count, bot.cut_in_count) if bot != null else Vector3i.ZERO
	_prev_off = bot.out_of_road_count if bot != null else 0


func _moment(t: float, v1: bool = true) -> void:
	if t - _moments[_moments.size() - 1] >= MERGE_S:
		_moments.append(t)
	if v1 and t - _moments_v1[_moments_v1.size() - 1] >= MERGE_S:
		_moments_v1.append(t)


func _brain_counts() -> Vector2i:
	if bot == null or bot.brain == null:
		return Vector2i.ZERO
	return Vector2i(int(bot.brain.counts["defend"]), int(bot.brain.counts["attack"]))


## One tick, after sim.step(). `evs` = RaceSim + StyleCombo events of this tick; `voice` = VoiceDirector events.
func tick(sim: RaceSim, evs: Array[Dictionary], voice: Array[Dictionary]) -> void:
	var p: TruckSim = sim.trucks[0]
	var q: TruckSim = sim.trucks[1]
	var t: float = sim.time
	var gap: float = p.z - q.z
	var ag: float = absf(gap)
	for e in evs:
		var ty: String = String(e.get("type", ""))
		if ty == "overtake":
			var a: int = int(e["truck"])
			var b: int = int(e["over"])
			if a == 0 and b == 1:
				r["overtakes_given"] += 1
				r["lead_changes"] += 1
				r["passes_on_rival"] += 1
				_after_pass = 1
				_moment(t)
			elif a == 1 and b == 0:
				r["overtakes_suffered"] += 1
				r["lead_changes"] += 1
				if _after_pass == 2:
					r["recaptured"] += 1
				_after_pass = 0
				_moment(t)
		elif ty == "truck":
			if (int(e["a"]) == 0 and int(e["b"]) == 1) or (int(e["a"]) == 1 and int(e["b"]) == 0):
				r["hits_rival"] += 1
				_moment(t)
		elif ty == "traffic" and int(e["truck"]) == 0:
			r["hits_traffic"] += 1
			if float(e.get("force", 0.0)) >= 4.0:
				_moment(t)
		elif ty == "event_obstacle" and int(e["truck"]) == 0:
			r["hits_obstacle"] += 1
			_moment(t)
		elif ty == "combo" and int(e["truck"]) == 0 and String(e.get("why", "")) == "close":
			r["close_traffic"] += 1
			_moment(t)
		elif ty == "passing_scare" and int(e["from"]) == 1 and int(e["to"]) == 0:
			r["passing_scare"] += 1
			_moment(t)
	for v in voice:
		r["voice_lines"] += 1
		var trig: String = String(v.get("trigger", "?"))
		voice_by_trigger[trig] = int(voice_by_trigger.get(trig, 0)) + 1
	# the rival's moves near the player (BotDriver counters)
	if bot != null:
		var now_b := Vector3i(bot.press_count, bot.mirror_count, bot.cut_in_count)
		if now_b != _prev_bot and ag < CONTACT_M:
			_moment(t)
		r["rival_press"] += now_b.x - _prev_bot.x
		r["rival_mirror"] += now_b.y - _prev_bot.y
		r["rival_cut_in"] += now_b.z - _prev_bot.z
		_prev_bot = now_b
		var nb: Vector2i = _brain_counts()               # T-604: defend / attack moves of the dispute AI (visible)
		if nb != _prev_brain:
			r["rival_defend"] += nb.x - _prev_brain.x
			r["rival_attack"] += nb.y - _prev_brain.y
			if ag < CONTACT_M:
				_moment(t, false)
			_prev_brain = nb
		if bot.out_of_road_count > _prev_off:
			r["rival_off_road"] += bot.out_of_road_count - _prev_off
			if ag < 60.0:
				_moment(t)
			_prev_off = bot.out_of_road_count
	# side by side / near miss between the two bodies
	var dx_m: float = absf(p.x - q.x) * X_TO_M
	_side_cd = maxf(_side_cd - dt, 0.0)
	var side_now: bool = ag < SIDE_M and dx_m > 1.8
	if side_now and not _side and _side_cd <= 0.0 and t > 4.0:
		r["side_by_side"] += 1
		_side_cd = 5.0
		_moment(t)
	_side = side_now
	var overlap_z: bool = p.z < q.z + q.length and q.z < p.z + p.length
	var clearance: float = dx_m - TRUCK_W_M
	var near_now: bool = overlap_z and clearance > 0.05 and clearance < NEAR_MISS_M and t > 4.0
	if near_now and not _near:
		r["near_miss_rival"] += 1
		_moment(t)
	_near = near_now
	# draft
	if p.draft > 0.05:
		r["draft_player_s"] += dt
	if q.draft > 0.05:
		r["draft_rival_s"] += dt
	# distance
	_ticks += 1
	_gap_sum += ag
	r["gap_max_m"] = maxf(float(r["gap_max_m"]), ag)
	if gap > 0.0:
		r["ahead_pct"] += 1.0
	if ag <= CONTACT_M:
		r["contact_s"] += dt
		_far_run = 0.0
	else:
		_far_run += dt
		r["max_no_contact_s"] = maxf(float(r["max_no_contact_s"]), _far_run)
	if ag > DEAD_M:
		_dead_run += dt
		if _dead_run >= DEAD_S:
			r["dead_s"] += _dead_run if _dead_run - dt < DEAD_S else dt     # crossing DEAD_S: the whole run counts
	else:
		_dead_run = 0.0
	# recapture after the player passes the rival
	if _after_pass == 1 and gap > SEPARATED_M:
		_after_pass = 2
		r["separated"] += 1
	elif _after_pass == 2 and gap < RECAPTURE_M:
		r["recaptured"] += 1
		_after_pass = 1
	# contact lost/recovered, whoever leads (the start counts: leading from the grid is not an "overtake" event)
	if _sep_side == 0 and ag > SEPARATED_M:
		_sep_side = 1 if gap > 0.0 else -1
		r["rival_dropped" if _sep_side > 0 else "player_dropped"] += 1
	elif _sep_side != 0 and (ag < RECAPTURE_M or signf(gap) != float(_sep_side)):
		r["rival_back" if _sep_side > 0 else "player_back"] += 1
		_sep_side = 0
	_trace_t += dt
	if _trace_t >= trace_every - 1e-6:
		_trace_t = 0.0
		trace.append("%.1f,%.1f,%.0f,%.0f,%d,%d" % [t, gap, p.speed * 3.6, q.speed * 3.6, p.lane, q.lane])


## Closes the race: means, the moment intervals (the race end counts as the last boundary).
func finish(sim: RaceSim, end_t: float) -> void:
	var p: TruckSim = sim.trucks[0]
	var q: TruckSim = sim.trucks[1]
	r["dur_s"] = end_t
	r["gap_mean_m"] = _gap_sum / maxf(float(_ticks), 1.0)
	r["gap_final_m"] = p.z - q.z
	r["ahead_pct"] = 100.0 * float(r["ahead_pct"]) / maxf(float(_ticks), 1.0)
	var pts: PackedFloat32Array = _moments.duplicate()
	pts.append(end_t)
	var worst: float = 0.0
	for i in range(1, pts.size()):
		worst = maxf(worst, pts[i] - pts[i - 1])
	r["moments"] = _moments.size() - 1
	r["mean_between_s"] = end_t / float(maxi(_moments.size() - 1, 1))
	r["max_no_moment_s"] = worst
	var p1: PackedFloat32Array = _moments_v1.duplicate()
	p1.append(end_t)
	var w1: float = 0.0
	for i in range(1, p1.size()):
		w1 = maxf(w1, p1[i] - p1[i - 1])
	r["moments_v1"] = _moments_v1.size() - 1
	r["mean_between_v1_s"] = end_t / float(maxi(_moments_v1.size() - 1, 1))
	r["max_no_moment_v1_s"] = w1
