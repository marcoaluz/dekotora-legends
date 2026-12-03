class_name PerfStats
extends RefCounted
## T-600: the numbers of the garage bars (Oficina) and of the tests, MEASURED on the real TruckSim (same code as the race):
## 0-100 km/h, 60-120 km/h, 100-0 km/h braking, one lane change at 80 km/h, grip, the speed that loses the lane in a tight
## curve and the damage taken. Pure (TruckSim + Track, no node). ~3.000 sim steps per call: cache the result.

const DT: float = 1.0 / 30.0
const KMH: float = 3.6

static var _cache: Dictionary = {}


## All the stats of the truck that `desc` describes (TruckConfig.apply: parts, body, cargo, damage, "perf" levels).
static func measure(desc: Dictionary) -> Dictionary:
	var key: String = JSON.stringify(_key_of(desc))
	if _cache.has(key):
		return (_cache[key] as Dictionary).duplicate()
	var acc: Dictionary = _accel(_make(desc))
	var t: TruckSim = _make(desc)
	var out: Dictionary = {
		"zero100": float(acc["t100"]), "r60_120": float(acc["t120"]) - float(acc["t60"]),
		"brake_m": _brake(_make(desc)), "lane_s": _lane(_make(desc)), "grip": t.grip(), "mass": t.mass,
		"curve_kmh": CurveGrip.safe_speed(PerfTuning.current().stat_curve, t.grip()) * t.escape_ratio() * KMH,
		"damage_pct": t.damage_mult * 100.0,
	}
	if _cache.size() > 64:
		_cache.clear()
	_cache[key] = out
	return out.duplicate()


static func clear_cache() -> void:
	_cache.clear()


## Only what changes the physics (paint, voice, horn... do not): parts, body, cargo, systems, engine items and levels.
static func _key_of(desc: Dictionary) -> Dictionary:
	var parts: Array = []
	for p in desc.get("parts", []):
		parts.append([String((p as Dictionary).get("id", "")), bool((p as Dictionary).get("broken", false))])
	return {"p": parts, "b": desc.get("body", ""), "c": desc.get("cargo_kg", -1), "e": desc.get("engine", ""),
		"t": desc.get("turbo", ""), "x": desc.get("exhaust", ""), "j": desc.get("jake", false), "s": desc.get("systems", {}),
		"perf": desc.get("perf", null), "tr": desc.get("cargo_trait", "")}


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
