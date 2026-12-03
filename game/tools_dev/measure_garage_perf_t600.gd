extends SceneTree
## T-600: how long the OFICINA sheet takes to compute its numbers (PerfStats.measure runs the real TruckSim; the runs are
## cached by what changes them). Cold = empty cache (first time the tab opens), then one tap on Pneus (no run), one tap on
## Motor (acceleration + braking of the next engine), and a purchase (next level of the bought category).
## Usage: godot --headless --path game -s res://tools_dev/measure_garage_perf_t600.gd [-- --reps=5]

func _initialize() -> void:
	var reps: int = 5
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--reps="):
			reps = int(a.substr(7))
	var desc: Dictionary = TruckConfig.bot_descriptor(3, "base", CabCatalog.DEFAULT)
	desc.erase("cargo_kg")
	var lv: Dictionary = PerfCatalog.uniform(1)
	var cold: Array[float] = []
	var tap_tires: Array[float] = []
	var tap_engine: Array[float] = []
	var one: Array[float] = []
	for r in reps:
		PerfStats.clear_cache()
		var t0: int = Time.get_ticks_usec()
		_sheet(desc, lv, "tires")
		cold.append((Time.get_ticks_usec() - t0) / 1000.0)
		t0 = Time.get_ticks_usec()
		_sheet(desc, lv, "suspension")
		tap_tires.append((Time.get_ticks_usec() - t0) / 1000.0)
		t0 = Time.get_ticks_usec()
		_sheet(desc, lv, "engine")
		tap_engine.append((Time.get_ticks_usec() - t0) / 1000.0)
		PerfStats.clear_cache()
		var d: Dictionary = desc.duplicate(true)
		d["perf"] = lv
		t0 = Time.get_ticks_usec()
		PerfStats.measure(d)
		one.append((Time.get_ticks_usec() - t0) / 1000.0)
	print("GARAGE_PERF_T600 measure_full=%.1f ms  sheet_cold=%.1f ms  tap_suspension=%.2f ms  tap_engine=%.1f ms  (median of %d)" % [
		_median(one), _median(cold), _median(tap_tires), _median(tap_engine), reps])
	quit(0)


## The same measures GaragePerf.sheet asks for (now, next level of `cat`, the decoration cost without the parts).
func _sheet(desc: Dictionary, lv: Dictionary, cat: String) -> void:
	var lv_n: Dictionary = lv.duplicate()
	lv_n[cat] = int(lv[cat]) + 1
	for l in [lv, lv_n]:
		var d: Dictionary = desc.duplicate(true)
		d["perf"] = PerfCatalog.full(l)
		PerfStats.measure(d, false)
	var bare: Dictionary = desc.duplicate(true)
	bare["perf"] = PerfCatalog.full(lv)
	bare["parts"] = []
	PerfStats.measure(bare, false, false)


func _median(xs: Array[float]) -> float:
	var s: Array[float] = xs.duplicate()
	s.sort()
	return s[s.size() / 2]
