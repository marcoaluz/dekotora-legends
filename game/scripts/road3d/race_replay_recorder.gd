class_name RaceReplayRecorder
extends RefCounted
## T-611 (docs/CORRIDA_E_CHEFES.md 7): records what was DRAWN in the race (the truck and traffic car nodes, plus speed,
## lean, signal and brake light read from the simulation) 30 times per second in a ring of the last 8 s, and cuts the
## clip of the best moment (RaceReplayMoment): from 6 s before the moment to 2 s after it. Only reads: it never writes
## to the simulation or to the nodes (test_corrida_replay_t611 runs the same race with and without it, bit by bit).

const HZ: float = 30.0
const CLIP_S: float = 8.0
const POST_S: float = 2.0                  # seconds kept after the moment (the rest of the 8 s comes before it)
const T_STRIDE: int = RaceReplayClip.T_STRIDE
const C_STRIDE: int = RaceReplayClip.C_STRIDE

var n_trucks: int = 0
var n_cars: int = 0
var stride: int = 1
var cap: int = 0                           # frames in the ring
var buf := PackedFloat32Array()
var count: int = 0                         # frames written since the start
var clock: float = 0.0                     # seconds of recorded race (real time, only while racing)
var clip: RaceReplayClip = null            # the best moment cut so far (null = none yet)
var best: float = 0.0                      # score of the best moment seen (clip or pending)
var pending: Dictionary = {}               # best moment waiting for its 2 s after: {t, score, other, kind}
var cost_us: int = 0                       # total microseconds spent writing (cost report)
var cost_max_us: int = 0
var _acc: float = 0.0


func _init(trucks: int, cars: int) -> void:
	n_trucks = trucks
	n_cars = cars
	stride = RaceReplayClip.stride_for(trucks, cars)
	cap = int(ceilf(CLIP_S * HZ)) + 2
	buf.resize(stride * cap)


## Advances the recording clock by a real frame; true when a frame is due (30 per second; every frame below 30 FPS).
func tick(dt: float) -> bool:
	clock += dt
	_acc += dt
	if count > 0 and _acc < 1.0 / HZ - 0.0005:
		return false
	_acc = 0.0 if _acc > 2.0 / HZ else maxf(_acc - 1.0 / HZ, 0.0)
	return true


## Writes one frame. `trucks`/`cars` = the nodes as drawn; `tsims` = TruckSim (read: speed, lean, signal, brake, z);
## `car_sims` = TrafficSim.Car of each car (read: distance travelled, for the wheels).
func write(trucks: Array, tsims: Array, cars: Array, car_sims: Array) -> void:
	var t0: int = Time.get_ticks_usec()
	var p: int = (count % cap) * stride
	buf[p] = clock
	p += 1
	for k in n_trucks:
		var xf: Transform3D = (trucks[k] as Node3D).transform
		var q: Quaternion = xf.basis.get_rotation_quaternion()
		var t: TruckSim = tsims[k]
		buf[p] = xf.origin.x
		buf[p + 1] = xf.origin.y
		buf[p + 2] = xf.origin.z
		buf[p + 3] = q.x
		buf[p + 4] = q.y
		buf[p + 5] = q.z
		buf[p + 6] = q.w
		buf[p + 7] = t.speed
		buf[p + 8] = t.lean()
		buf[p + 9] = float(t.shown_signal())
		buf[p + 10] = 1.0 if t.brake_lamp else 0.0
		buf[p + 11] = t.z
		p += T_STRIDE
	for c in n_cars:
		var xf: Transform3D = (cars[c] as Node3D).transform
		var q: Quaternion = xf.basis.get_rotation_quaternion()
		buf[p] = xf.origin.x
		buf[p + 1] = xf.origin.y
		buf[p + 2] = xf.origin.z
		buf[p + 3] = q.x
		buf[p + 4] = q.y
		buf[p + 5] = q.z
		buf[p + 6] = q.w
		buf[p + 7] = (car_sims[c] as TrafficSim.Car).z if c < car_sims.size() else 0.0
		p += C_STRIDE
	count += 1
	if not pending.is_empty() and clock >= float(pending["t"]) + POST_S:
		clip = cut(pending)
		pending = {}
	var us: int = Time.get_ticks_usec() - t0
	cost_us += us
	cost_max_us = maxi(cost_max_us, us)


## A moment happened now (RaceReplayMoment.score). The best one (ties: the later) waits 2 s and then becomes the clip.
func note(m: Dictionary) -> void:
	var s: float = float(m.get("score", 0.0))
	if s <= 0.0 or s < best:
		return
	best = s
	pending = {"t": clock, "score": s, "other": int(m.get("other", -1)), "kind": String(m.get("kind", ""))}


## The race is over: the clip to show (the pending moment is cut with what there is; no moment at all = the last 8 s).
func finish() -> RaceReplayClip:
	if not pending.is_empty():
		clip = cut(pending)
		pending = {}
	if clip == null and count > 0:
		clip = cut({"t": maxf(clock - POST_S, 0.0), "score": 0.0, "other": -1, "kind": "end"})
	return clip


## Copies the frames of [t - (CLIP_S - POST_S), t + POST_S] that are still in the ring, oldest first.
func cut(m: Dictionary) -> RaceReplayClip:
	var t: float = float(m["t"])
	var first: int = maxi(count - cap, 0)
	var from_t: float = t - (CLIP_S - POST_S) - 0.001
	var to_t: float = t + POST_S + 0.001
	var i0: int = -1
	var i1: int = -1
	for i in range(first, count):                  # times only grow: the frames wanted are one run
		var ft: float = buf[(i % cap) * stride]
		if ft >= from_t and ft <= to_t:
			if i0 < 0:
				i0 = i
			i1 = i
	if i0 < 0:
		return clip
	var c := RaceReplayClip.new()
	c.stride = stride
	c.n_trucks = n_trucks
	c.n_cars = n_cars
	c.frames = i1 - i0 + 1
	var s0: int = i0 % cap
	var s1: int = i1 % cap
	if s0 <= s1:                                   # native slices (no per-float loop: no hitch in the race)
		c.data = buf.slice(s0 * stride, (s1 + 1) * stride)
	else:
		c.data = buf.slice(s0 * stride)
		c.data.append_array(buf.slice(0, (s1 + 1) * stride))
	c.focus_t = clampf(t - c.data[0], 0.0, c.duration())
	c.other = int(m.get("other", -1))
	c.kind = String(m.get("kind", ""))
	c.score = float(m.get("score", 0.0))
	return c


## Average microseconds per written frame.
func avg_us() -> float:
	return float(cost_us) / maxf(float(count), 1.0)


func bytes() -> int:
	return buf.size() * 4
