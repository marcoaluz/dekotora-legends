class_name PerfStats
extends RefCounted
## T-600: the numbers of the garage bars (Oficina) and of the tests, MEASURED on the real TruckSim (same code as the race):
## 0-100 km/h, 60-120 km/h, 100-0 km/h braking, one lane change at 80 km/h, grip, the speed that loses the lane in a tight
## curve and the damage taken. Pure (TruckSim + Track, no node).
## Cost (T-600 garage): the runs on the road are cached SEPARATELY, each one keyed only by what changes it: the
## acceleration only by the truck + engine/turbo levels, the braking by + brakes, the lane change by everything but the
## chassis (tires and suspension never touch a straight road: curve 0 -> no scrub, no slide). So choosing Pneus,
## Suspensao or Chassi in the Oficina costs no run at all. `split = false` (tests) = one key for everything.

const DT: float = 1.0 / 30.0
const KMH: float = 3.6
const ACCEL_CATS: Array[String] = ["engine", "turbo"]
const BRAKE_CATS: Array[String] = ["engine", "turbo", "brakes"]
const LANE_CATS: Array[String] = ["engine", "turbo", "brakes", "tires", "suspension"]

static var _cache: Dictionary = {}
static var split: bool = true


## All the stats of the truck that `desc` describes (TruckConfig.apply: parts, body, cargo, damage, "perf" levels).
## The garage asks without the lane change (`with_lane = false`) and the decoration cost without the braking.
static func measure(desc: Dictionary, with_lane: bool = true, with_brake: bool = true) -> Dictionary:
	var out: Dictionary = (_run("i", desc, PerfTuning.current().categories) as Dictionary).duplicate()
	var acc: Dictionary = _run("a", desc, ACCEL_CATS)
	out["zero100"] = float(acc["t100"])
	out["r60_120"] = float(acc["t120"]) - float(acc["t60"])
	if with_brake:
		out["brake_m"] = float(_run("b", desc, BRAKE_CATS)["m"])
	if with_lane:
		out["lane_s"] = float(_run("l", desc, LANE_CATS)["s"])
	return out


static func clear_cache() -> void:
	_cache.clear()


## One run on the road (a = acceleration, b = braking, l = lane change), cached by what changes it.
static func _run(kind: String, desc: Dictionary, cats: Array[String]) -> Dictionary:
	var key: String = kind + JSON.stringify(_key_of(desc, cats if split else PerfTuning.current().categories))
	if _cache.has(key):
		return _cache[key]
	var r: Dictionary = {}
	match kind:
		"i":                                        # no run: what the truck is standing still
			var t: TruckSim = _make(desc)
			r = {"grip": t.grip(), "mass": t.mass, "damage_pct": t.damage_mult * 100.0,
				"curve_kmh": CurveGrip.safe_speed(PerfTuning.current().stat_curve, t.grip()) * t.escape_ratio() * KMH}
		"a":
			r = _accel(_make(desc))
		"b":
			r = {"m": _brake(_make(desc))}
		"l":
			r = {"s": _lane(_make(desc))}
	if _cache.size() > 256:
		_cache.clear()
	_cache[key] = r
	return r


## Only what changes the physics (paint, voice, horn... do not): parts, body, cargo, systems, engine items and the
## levels of `cats`.
static func _key_of(desc: Dictionary, cats: Variant) -> Dictionary:
	var parts: Array = []
	for p in desc.get("parts", []):
		parts.append([String((p as Dictionary).get("id", "")), bool((p as Dictionary).get("broken", false))])
	var perf: Variant = desc.get("perf", null)
	if perf is Dictionary:
		var full: Dictionary = PerfCatalog.full(perf)
		var kept: Dictionary = {}
		for c in cats:
			kept[String(c)] = int(full.get(String(c), 1))
		perf = kept
	return {"p": parts, "b": desc.get("body", ""), "c": desc.get("cargo_kg", -1), "e": desc.get("engine", ""),
		"t": desc.get("turbo", ""), "x": desc.get("exhaust", ""), "j": desc.get("jake", false), "s": desc.get("systems", {}),
		"perf": perf, "tr": desc.get("cargo_trait", ""), "cab": desc.get("cab", "")}


static func _make(desc: Dictionary) -> TruckSim:
	var t := TruckSim.new()
	TruckConfig.apply(t, desc)
	return t


static func _straight(len_m: float) -> Track:
	var tr := Track.new()
	tr.add_section(len_m, 0.0)
	return tr


## Full throttle from 0 on the flat: seconds at 60, 100 and 120 km/h.
static func _accel(t: TruckSim) -> Dictionary:
	var track: Track = _straight(6000.0)
	var out: Dictionary = {"t60": -1.0, "t100": -1.0, "t120": -1.0}
	var cmd := Commands.make(0.0, 1.0)
	var time: float = 0.0
	while time < 150.0 and float(out["t120"]) < 0.0:
		t.step(DT, cmd, track)
		time += DT
		for k in [["t60", 60.0], ["t100", 100.0], ["t120", 120.0]]:
			if float(out[k[0]]) < 0.0 and t.speed * KMH >= float(k[1]):
				out[k[0]] = time
	for k in out:
		if float(out[k]) < 0.0:
			out[k] = time
	return out


## Up to 100 km/h, then full brake: metres to stop.
static func _brake(t: TruckSim) -> float:
	var track: Track = _straight(6000.0)
	var time: float = 0.0
	while t.speed * KMH < 100.0 and time < 120.0:
		t.step(DT, Commands.make(0.0, 1.0), track)
		time += DT
	var z0: float = t.z
	while t.speed > 0.05 and time < 240.0:
		t.step(DT, Commands.make(0.0, 0.0, 1.0), track)
		time += DT
	return t.z - z0


static func _hold(t: TruckSim, kmh: float) -> Commands:
	var err: float = kmh / KMH - t.speed
	return Commands.make(0.0, clampf(err * 0.8, 0.0, 1.0), clampf(-err * 0.5, 0.0, 1.0))


## At 80 km/h, one lane to the right (signal + change, like the player): seconds from the 2nd tap until the truck is
## within 0,1 m of the new lane centre.
static func _lane(t: TruckSim) -> float:
	var track: Track = _straight(5000.0)
	var time: float = 0.0
	while time < 60.0 and absf(t.speed * KMH - 80.0) > 0.5:
		t.step(DT, _hold(t, 80.0), track)
		time += DT
	for i in 20:
		t.step(DT, _hold(t, 80.0), track)
	for s in [1.0, 0.0, 0.0, 1.0]:
		var c: Commands = _hold(t, 80.0)
		c.steer = s
		t.step(DT, c, track)
	var goal: float = Lanes.X[t.lane]
	var tl: float = 0.0
	while tl < 10.0:
		t.step(DT, _hold(t, 80.0), track)
		tl += DT
		if absf(t.x - goal) * Track.ROAD_HALF_WIDTH_M < 0.1:
			return tl
	return tl
