extends SceneTree
## T-593 (PROMPT 31, Parte 1): measures the PROPOSED workshop levels (prototype tools_dev/progression_proto_t593.gd) on
## test tracks, in the real simulation (TruckSim/EngineModel/CurveGrip/BotDriver), headless. Changes nothing in the game.
##   physics: per category and level (the others at N1) + every category at N1..N5:
##            0-100 km/h, 60-120 km/h, 0-100 with a full box, speed at the top of a 6% hill with a full box,
##            100-0 braking distance, lane change (empty / full box + heavy parts), curve 1.0 at 105 km/h (speed lost,
##            slide), curve 1.0 entered at 125 km/h without throttle (time escaping, drift), hits until a side skirt breaks.
##   Today's shop items (eng_i6_tuned, eng_v8, turbo_single, turbo_twin) as they work TODAY (TruckConfig), for comparison.
## Usage: godot --headless --path game -s res://tools_dev/measure_progression_t593.gd -- --out=ABS.csv [--top-b]

const P := preload("res://tools_dev/progression_proto_t593.gd")
const DT: float = RaceSim.FIXED_DT
const KMH: float = 3.6

var top_b: bool = false


func _initialize() -> void:
	var out_path: String = ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_path = a.substr(6)
		elif a == "--top-b":
			top_b = true
	var rows: Array[Dictionary] = []
	rows.append(_measure("base", 1, P.uniform(1)))
	for c in P.CATS:
		for n in range(2, 6):
			var lv: Dictionary = P.uniform(1)
			lv[c] = n
			rows.append(_measure(c, n, lv))
	for n in range(2, 6):
		rows.append(_measure("all", n, P.uniform(n)))
	for id in ["eng_i6_std", "eng_i6_tuned", "eng_v8", "turbo_single", "turbo_twin", "exh_straight", "jake_brake"]:
		rows.append(_measure_today(id))
	var keys: Array = ["cat", "level", "zero100", "r60_120", "zero100_full", "hill_full_kmh", "brake100_m", "lane_empty_s",
		"lane_full_s", "curve105_lost_kmh", "curve105_slide_m", "curve125_escape_s", "curve125_drift_m", "curve_max_kmh", "skirt_hits", "mass_kg",
		"top_kmh"]
	var lines: PackedStringArray = [",".join(PackedStringArray(keys))]
	for r in rows:
		var vals: PackedStringArray = []
		for k in keys:
			var v: Variant = r.get(k, "")
			vals.append(("%.2f" % float(v)) if typeof(v) == TYPE_FLOAT else str(v))
		lines.append(",".join(vals))
		print("PROG_T593 " + " ".join(vals))
	if out_path != "":
		var f: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
		f.store_string("\n".join(lines) + "\n")
		f.close()
		print("gravado ", out_path)
	quit(0)


func _straight(len_m: float, hill: float = 0.0, flat_first: float = 0.0) -> Track:
	var t := Track.new()
	if flat_first > 0.0:
		t.add_section(flat_first, 0.0)
	t.add_section(len_m, 0.0, hill, 20.0)
	return t


func _curve_track(c: float = 1.0) -> Track:
	var t := Track.new()
	t.add_section(900.0, 0.0)
	t.add_section(260.0, c, 0.0, 10.0)
	t.add_section(600.0, 0.0, 0.0, 10.0)
	return t


func _desc(full_box: bool) -> Dictionary:
	var d: Dictionary = P.player_descriptor(full_box)       # full box = the decorated parts too (heavy case)
	d["cargo_kg"] = 12000.0 if full_box else TruckSim.DEFAULT_CARGO
	return d


func _truck(lv: Dictionary, full_box: bool = false) -> TruckSim:
	return P.make_truck(lv, _desc(full_box), top_b)


func _measure(cat: String, n: int, lv: Dictionary) -> Dictionary:
	var r: Dictionary = {"cat": cat, "level": n}
	_fill(r, func(full: bool) -> TruckSim: return _truck(lv, full))
	r["skirt_hits"] = _skirt_hits(float(P.row("chassis", int(P.full(lv)["chassis"]))["damage"]))
	return r


## Today's item as the game uses it now (TruckConfig.apply with the item in the descriptor; tires_sport has no effect).
func _measure_today(id: String) -> Dictionary:
	var r: Dictionary = {"cat": "hoje:" + id, "level": 0}
	var make := func(full: bool) -> TruckSim:
		var d: Dictionary = _desc(full)
		if id.begins_with("eng_"):
			d["engine"] = id
		elif id.begins_with("turbo_"):
			d["turbo"] = id
		elif id.begins_with("exh_"):
			d["exhaust"] = id
		elif id == "eng_i6_std":
			pass
		elif id == "jake_brake":
			d["jake"] = true
		var t := TruckSim.new()
		TruckConfig.apply(t, d)
		return t
	_fill(r, make)
	r["skirt_hits"] = _skirt_hits(1.0)
	return r


func _fill(r: Dictionary, make: Callable) -> void:
	var acc: Dictionary = _accel(make.call(false))
	r["zero100"] = acc["t100"]
	r["r60_120"] = acc["t120"] - acc["t60"]
	r["top_kmh"] = acc["top"] * KMH
	r["mass_kg"] = (make.call(false) as TruckSim).mass
	r["zero100_full"] = _accel(make.call(true))["t100"]
	r["hill_full_kmh"] = _hill(make.call(true))
	r["brake100_m"] = _brake(make.call(false))
	r["lane_empty_s"] = _lane(make.call(false))
	r["lane_full_s"] = _lane(make.call(true))
	var c1: Dictionary = _curve(make.call(false), 105.0, true)
	r["curve105_lost_kmh"] = c1["lost"]
	r["curve105_slide_m"] = c1["slide"]
	var c2: Dictionary = _curve(make.call(false), 125.0, false)
	r["curve125_escape_s"] = c2["escape_s"]
	r["curve125_drift_m"] = c2["drift"]
	r["curve_max_kmh"] = _curve_max(make)


## Full throttle from 0 on the flat: times at 60, 100, 120 km/h and the top speed after 4 km.
func _accel(t: TruckSim) -> Dictionary:
	var track := _straight(5000.0)
	var out: Dictionary = {"t60": -1.0, "t100": -1.0, "t120": -1.0, "top": 0.0}
	var cmd := Commands.make(0.0, 1.0)
	var time: float = 0.0
	while t.z < 4000.0 and time < 300.0:
		t.step(DT, cmd, track)
		time += DT
		for k in [["t60", 60.0], ["t100", 100.0], ["t120", 120.0]]:
			if float(out[k[0]]) < 0.0 and t.speed * KMH >= float(k[1]):
				out[k[0]] = time
	out["top"] = t.speed
	return out


## Speed (km/h) after 1.2 km of a 6% hill with full throttle, starting at the top speed of a 600 m run-up.
func _hill(t: TruckSim) -> float:
	var track := _straight(1200.0, 0.06, 600.0)
	var cmd := Commands.make(0.0, 1.0)
	var time: float = 0.0
	while t.z < 1790.0 and time < 400.0:
		t.step(DT, cmd, track)
		time += DT
	return t.speed * KMH


## Accelerates to 100 km/h, then full brake: metres to stop.
func _brake(t: TruckSim) -> float:
	var track := _straight(5000.0)
	var time: float = 0.0
	while t.speed * KMH < 100.0 and time < 120.0:
		t.step(DT, Commands.make(0.0, 1.0), track)
		time += DT
	var z0: float = t.z
	while t.speed > 0.05 and time < 240.0:
		t.step(DT, Commands.make(0.0, 0.0, 1.0), track)
		time += DT
	return t.z - z0


func _hold(t: TruckSim, kmh: float) -> Commands:
	var err: float = kmh / KMH - t.speed
	return Commands.make(0.0, clampf(err * 0.8, 0.0, 1.0), clampf(-err * 0.5, 0.0, 1.0))


## At 80 km/h, one lane to the right (signal + change, like the player): seconds from the 2nd tap until the truck is
## within 0,1 m of the new lane centre.
func _lane(t: TruckSim) -> float:
	var track := _straight(5000.0)
	var time: float = 0.0
	while time < 40.0 and absf(t.speed * KMH - 80.0) > 0.5:
		t.step(DT, _hold(t, 80.0), track)
		time += DT
	for i in 20:
		t.step(DT, _hold(t, 80.0), track)
	var taps: Array[float] = [1.0, 0.0, 0.0, 1.0]
	for s in taps:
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


## Curve 1,0 (90 km/h safe speed for the 12 t reference truck). hold = keeps the throttle to hold `kmh`; otherwise lifts
## at the curve entry. Returns speed lost (km/h), max outward slide (m), time escaping (s), max drift from the lane (m).
func _curve(t: TruckSim, kmh: float, hold: bool, curv: float = 1.0) -> Dictionary:
	var track := _curve_track(curv)
	var time: float = 0.0
	while t.z < 880.0 and time < 120.0:
		t.step(DT, _hold(t, kmh), track)
		time += DT
	var v0: float = t.speed
	var vmin: float = v0
	var slide: float = 0.0
	var esc: float = 0.0
	var lane_x: float = Lanes.X[t.lane]
	while t.z < 1300.0 and time < 200.0:
		var c: Commands = _hold(t, kmh) if hold else Commands.make()
		t.step(DT, c, track)
		time += DT
		vmin = minf(vmin, t.speed)
		slide = maxf(slide, absf(t.x - lane_x) * Track.ROAD_HALF_WIDTH_M)
		if t.escaping:
			esc += DT
	return {"lost": (v0 - vmin) * KMH, "slide": slide, "escape_s": esc, "drift": slide}


## Highest entry speed (km/h, lifting at the curve entry) on a sharp curve (1,4: 76 km/h safe for the 12 t reference)
## that does not lose the lane (never escaping).
func _curve_max(make: Callable) -> float:
	var lo: float = 60.0
	var hi: float = 140.0
	for i in 12:
		var mid: float = (lo + hi) * 0.5
		if float(_curve(make.call(false), mid, false, 1.4)["escape_s"]) > 0.0:
			hi = mid
		else:
			lo = mid
	return lo


## Side hits from traffic cars (1.200 kg, 6 m/s) until the side skirt (skirt_neon_twin, 80 of durability) breaks.
func _skirt_hits(dmg_mult: float) -> float:
	var per_hit: float = DamageModel.impact_damage(6.0, 1200.0) * dmg_mult
	return 80.0 / maxf(per_hit, 0.001)
