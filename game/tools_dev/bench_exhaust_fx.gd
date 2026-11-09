extends SceneTree
## T-347: CPU cost of the exhaust bus effects (ExhaustFx, C++ in the audio thread). The audio thread is not visible to
## GDScript timers, so this runs N copies of the chain for a fixed time and the CPU time of the WHOLE process is read
## from outside (tools/bench_t347_fx.ps1): (cpu with fx - cpu without fx) / N = cost of one chain.
##   godot --path game -s res://tools_dev/bench_exhaust_fx.gd -- --chains=24 --fx=on|off [--light] [--tunnel] [--secs=30]
## Each chain = one engine loop playing -> its own bus (EQ + low-pass + rasp [+ tunnel room]) -> Master (almost muted).

var _secs: float = 30.0
var _t: float = 0.0


func _init() -> void:
	var chains: int = 24
	var fx_on: bool = true
	var light: bool = "--light" in OS.get_cmdline_user_args()
	var tunnel: bool = "--tunnel" in OS.get_cmdline_user_args()
	var only: String = ""                  # --only=eq|lp|dist: one effect alone
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--chains="):
			chains = int(a.substr(9))
		elif a.begins_with("--fx="):
			fx_on = a.substr(5) == "on"
		elif a.begins_with("--only="):
			only = a.substr(7)
		elif a.begins_with("--secs="):
			_secs = float(a.substr(7))
	AudioServer.set_bus_volume_db(0, -60.0)
	var p: Dictionary = ExhaustSound.for_ids("exh_straight", "stack_side_triple")     # has every effect (rasp too)
	var stream: AudioStream = load("res://assets/audio/engines/syn_i6_on_1400.wav")
	for i in chains:
		AudioServer.add_bus()
		var idx: int = AudioServer.bus_count - 1
		var name: String = "Bench%d" % i
		AudioServer.set_bus_name(idx, name)
		AudioServer.set_bus_send(idx, "Master")
		if fx_on:
			if only == "" or only == "eq":
				AudioServer.add_bus_effect(idx, ExhaustFx._eq(p, light))
			if only == "" or only == "lp":
				AudioServer.add_bus_effect(idx, ExhaustFx._lowpass(5000.0, float(p["lp_res"])))
			if only == "" or only == "dist":
				AudioServer.add_bus_effect(idx, ExhaustFx._distortion(float(p["drive"])))
			if tunnel:
				if light:
					var dl := AudioEffectDelay.new()
					AudioServer.add_bus_effect(idx, dl)
				else:
					var rv := AudioEffectReverb.new()
					rv.wet = 0.2
					AudioServer.add_bus_effect(idx, rv)
		var pl := AudioStreamPlayer.new()
		pl.stream = stream
		pl.bus = name
		pl.pitch_scale = 1.0 + 0.01 * float(i)
		root.add_child.call_deferred(pl)
		pl.autoplay = true
	print("BENCH_EXH chains=%d fx=%s light=%s tunnel=%s secs=%.0f" % [chains, str(fx_on), str(light), str(tunnel), _secs])


func _process(dt: float) -> bool:
	_t += dt
	return _t >= _secs
