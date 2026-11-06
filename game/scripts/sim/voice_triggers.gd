class_name VoiceTriggers
extends RefCounted
## T-276: turns the race (RaceSim events + state) into voice requests {truck, trigger, target}. Pure and
## deterministic (server and offline). Only bots ask to talk: humans speak with the voice button.
## Triggers: VoiceRules.TRIGGERS; the "Quando toca" column of docs/Documentos/PROMPT_18_VOZES_RIVAIS.md.

const SAME_LANE_X: float = 0.25          # |dx| below this = same lane (lanes are 0,5 apart)
const BEHIND_GAP := Vector2(4.0, 20.0)   # m from my nose to the truck in front: "right behind, wants to pass"
const CUT_GAP: float = 15.0              # m: someone moved into my lane this close in front = a cut
const GIVE_WAY_GAP: float = 30.0
const TRAFFIC_GAP: float = 15.0
const BRAKE_GAP: float = 25.0
const LEAD_PRESS_M: float = 15.0
const LEAD_FAR_M: float = 120.0
const SIDE_DZ: float = 10.0
const SLOW_RANGE_M: float = 40.0
const CRASH_MIN_DV: float = 1.5          # m/s: lighter touches say nothing
const TRAFFIC_MIN_DV: float = 4.0
const RIVAL_CRASH_M: float = 60.0
const START_GRACE_S: float = 4.0         # side by side at the start: no state lines (leading, behind...) before this
## T-308 etapa 2 (A2): the rival reacts to the player.
const RETAKE_S: float = 30.0             # passing back someone who passed me within this = "retake" (not "overtake")
const REACT_M: float = 60.0              # a rival this close (z) comments the player's close pass / scrape / combo
const COMBO_REACT_FIRST: int = 5         # T-321: the rival reacts when the player's combo reaches x5, then x10, x20...
const COMBO_REACT_EVERY: int = 10

var _prev_lane: Array[int] = []
var _prev_passing: Array[bool] = []
var _acc: float = 0.0
var _passed_by: Dictionary = {}          # "bot:other" -> sim time `other` overtook `bot` (for "retake")


## Requests from this tick's events (call once per tick with RaceSim.drain_events(); online/offline the combo
## events of StyleCombo may come in the same list: they only add the rival's reactions).
func from_events(sim: RaceSim, evs: Array[Dictionary], out: Array[Dictionary]) -> void:
	for e in evs:
		match String(e.get("type", "")):
			"overtake":
				var who: int = int(e["truck"])
				var over: int = int(e["over"])
				var key: String = "%d:%d" % [who, over]
				var back: bool = _passed_by.has(key) and sim.time - float(_passed_by[key]) <= RETAKE_S
				_passed_by.erase(key)
				_add(sim, out, who, "retake" if back else "overtake", over)
				_add(sim, out, over, "overtaken", who)
				_passed_by["%d:%d" % [over, who]] = sim.time
			"combo":
				var p: int = int(e["truck"])
				if String(e.get("why", "")) == "close":
					_near_rivals(sim, out, p, "rival_close_pass")
				var v: int = int(e["value"])
				if combo_level(v) > combo_level(v - int(e.get("gain", 0))):
					_near_rivals(sim, out, p, "rival_combo")
			"event_scrape":
				_near_rivals(sim, out, int(e["truck"]), "rival_scrape")
			"truck":
				if float(e["force"]) >= CRASH_MIN_DV:
					_crash(sim, out, int(e["a"]), String(e["zone_a"]), e["broken_a"] as Array, int(e["b"]))
					_crash(sim, out, int(e["b"]), String(e["zone_b"]), e["broken_b"] as Array, int(e["a"]))
			"traffic", "event_obstacle":
				var i: int = int(e["truck"])
				var broken: bool = not (e.get("broken", []) as Array).is_empty()
				if broken:
					_add(sim, out, i, "heavy_damage", -1)
				elif float(e["force"]) >= TRAFFIC_MIN_DV:
					_add(sim, out, i, "traffic_hit", -1)
				if broken or float(e["force"]) >= TRAFFIC_MIN_DV:
					for k in sim.trucks.size():
						if k != i and absf(sim.trucks[k].z - sim.trucks[i].z) < RIVAL_CRASH_M:
							_add(sim, out, k, "rival_crash", i)
			"hard_brake":
				var j: int = int(e["truck"])
				for k in sim.trucks.size():
					var gap: float = sim.trucks[j].z - (sim.trucks[k].z + sim.trucks[k].length)
					if k != j and gap > 0.0 and gap < BRAKE_GAP and absf(sim.trucks[j].x - sim.trucks[k].x) < SAME_LANE_X:
						_add(sim, out, k, "front_braking", j)
			"finish":
				if int(e["position"]) == 1:
					var w: int = int(e["truck"])
					_add(sim, out, w, "win", -1)
					for k in sim.trucks.size():
						if k != w and sim.trucks[k].finish_position == 0:
							_add(sim, out, k, "lose", w)


## Requests from the state (every tick for the edges; the rest every `check_every` s).
func from_state(sim: RaceSim, dt: float, check_every: float, out: Array[Dictionary]) -> void:
	var n: int = sim.trucks.size()
	if _prev_lane.size() != n:
		_prev_lane.clear()
		_prev_passing.clear()
		for t in sim.trucks:
			_prev_lane.append(t.lane)
			_prev_passing.append(t.passing_active)
	for j in n:
		var tj: TruckSim = sim.trucks[j]
		if tj.lane != _prev_lane[j]:
			_lane_changed(sim, out, j, _prev_lane[j])
			_prev_lane[j] = tj.lane
		if tj.passing_active and not _prev_passing[j]:
			_add(sim, out, j, "boost", -1)
		_prev_passing[j] = tj.passing_active
	_acc += dt
	if _acc + 1e-6 < check_every or sim.time < START_GRACE_S:
		return
	_acc = 0.0
	for k in n:
		var me: TruckSim = sim.trucks[k]
		if not me.is_bot or me.finish_position > 0:
			continue
		_ahead(sim, out, k)
		_leading(sim, out, k)
		for h in n:
			var o: TruckSim = sim.trucks[h]
			if h == k or o.is_bot:
				continue
			var dz: float = o.z - me.z
			if absf(dz) < SIDE_DZ and absf(o.x - me.x) >= SAME_LANE_X and absf(o.x - me.x) < 0.75:
				_add(sim, out, k, "pressing", h)
			if absf(dz) < SLOW_RANGE_M and o.speed < 15.0 and o.speed < me.speed * 0.6:
				_add(sim, out, k, "target_slow", h)


func _crash(sim: RaceSim, out: Array[Dictionary], me: int, zone: String, broken: Array, other: int) -> void:
	if not broken.is_empty():
		_add(sim, out, me, "heavy_damage", other)
	elif zone == "left" or zone == "right":
		_add(sim, out, me, "crash_side", other)
	elif zone == "front":
		_add(sim, out, me, "crash_given", other)
	else:
		_add(sim, out, me, "crash_suffered", other)


## Truck `j` changed lane: a cut for whoever is right behind in the new lane; giving way to whoever was behind in
## the old one (only when a human opens the way, line 30 "Valeu").
func _lane_changed(sim: RaceSim, out: Array[Dictionary], j: int, old_lane: int) -> void:
	var tj: TruckSim = sim.trucks[j]
	for k in sim.trucks.size():
		if k == j:
			continue
		var tk: TruckSim = sim.trucks[k]
		var gap: float = tj.z - (tk.z + tk.length)
		if gap <= 0.0:
			continue
		if tk.lane == tj.lane and gap < CUT_GAP:
			_add(sim, out, k, "cut_suffered", j)
		elif tk.lane == old_lane and gap < GIVE_WAY_GAP and not tj.is_bot and tk.speed >= tj.speed - 1.0:
			_add(sim, out, k, "given_way", j)


func _ahead(sim: RaceSim, out: Array[Dictionary], k: int) -> void:
	var me: TruckSim = sim.trucks[k]
	var nose: float = me.z + me.length
	for j in sim.trucks.size():
		var o: TruckSim = sim.trucks[j]
		var gap: float = o.z - nose
		if j != k and gap > BEHIND_GAP.x and gap < BEHIND_GAP.y and absf(o.x - me.x) < SAME_LANE_X and me.speed >= o.speed - 0.5:
			_add(sim, out, k, "behind_close", j)
			return
	if sim.traffic == null:
		return
	for c in sim.traffic.cars:
		var g2: float = c.z - nose
		if g2 > 0.0 and g2 < TRAFFIC_GAP and absf(c.x - me.x) < SAME_LANE_X and c.speed < me.speed + 0.5:
			_add(sim, out, k, "blocked_traffic", -1)
			return


func _leading(sim: RaceSim, out: Array[Dictionary], k: int) -> void:
	var me: TruckSim = sim.trucks[k]
	var nearest: float = INF
	var who: int = -1
	for h in sim.trucks.size():
		var o: TruckSim = sim.trucks[h]
		if h == k:
			continue
		if o.z > me.z:
			return                                   # not the leader
		if not o.is_bot and me.z - o.z < nearest:
			nearest = me.z - o.z
			who = h
	if who < 0:
		return
	if nearest < LEAD_PRESS_M:
		_add(sim, out, k, "lead_pressured", who)
	elif nearest > LEAD_FAR_M:
		_add(sim, out, k, "lead_comfortable", who)


## T-321: combo "reaction level": 0 below x5, 1 from x5, 2 from x10, 3 from x20, 4 from x30... The rival comments
## (rival_combo) each time the player's chain climbs a level.
static func combo_level(v: int) -> int:
	if v < COMBO_REACT_FIRST:
		return 0
	return 1 + v / COMBO_REACT_EVERY


## Every bot within REACT_M of human truck `p` reacts to what `p` just did (A2).
func _near_rivals(sim: RaceSim, out: Array[Dictionary], p: int, trigger: String) -> void:
	if p < 0 or p >= sim.trucks.size() or sim.trucks[p].is_bot:
		return
	for k in sim.trucks.size():
		if k != p and absf(sim.trucks[k].z - sim.trucks[p].z) < REACT_M:
			_add(sim, out, k, trigger, p)


## Only bots ask to talk; humans use the voice button.
static func _add(sim: RaceSim, out: Array[Dictionary], truck: int, trigger: String, target: int) -> void:
	if truck >= 0 and truck < sim.trucks.size() and sim.trucks[truck].is_bot:
		out.append({"truck": truck, "trigger": trigger, "target": target})
