extends SceneTree
## T-347: main-thread cost of the per-frame exhaust logic (EngineEvents.step + muffler cutoff), GDScript.
##   godot --headless --path game -s res://tools_dev/bench_engine_events_t347.gd


func _init() -> void:
	var p: Dictionary = ExhaustSound.for_ids("exh_chrome_cut", "stack_side_triple")
	var ev := EngineEvents.new()
	ev.setup(p, 7)
	var n: int = 60000
	var t0: int = Time.get_ticks_usec()
	var acc: float = 0.0
	for i in n:
		var thr: float = 1.0 if (i / 120) % 2 == 0 else 0.0
		ev.step(1.0 / 60.0, thr, 1800.0, 0.6, 20.0)
		acc += ExhaustSound.lp_cutoff(p, 0.6, ev.load_target(thr), ev.tip) + ev.pitch_mul() + ev.tip_db() + ev.turbo_mul()
		ev.take_pops()
	var us: float = float(Time.get_ticks_usec() - t0)
	print("EVENTS_BENCH %.4f ms por quadro (%d quadros, soma %.1f)" % [us / 1000.0 / float(n), n, acc])
	quit()
