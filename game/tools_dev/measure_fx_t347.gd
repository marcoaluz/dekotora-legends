extends SceneTree
## T-347: measures the real gain of the exhaust bus effects (Godot's EQ is a sum of band filters: not exactly flat at
## 0 dB). Plays sine tones through bus "MeasA" (effects + capture) and "MeasB" (capture only) and prints A/B per tone.
##   godot --path game -s res://tools_dev/measure_fx_t347.gd -- [--chain=eq10|eq6|lp|dist|full:<exhaust>[+<outlet>]]

const TONES: Array[float] = [63.0, 125.0, 250.0, 500.0, 1000.0, 2000.0, 4000.0, 8000.0]
const RATE: int = 44100
var _i: int = -1
var _t: float = 0.0
var _chain: String = "eq10"
var _players: Array[AudioStreamPlayer] = []
var _caps: Array[AudioEffectCapture] = []
var _out: PackedStringArray = []


func _tone(hz: float) -> AudioStreamWAV:
	var n: int = RATE
	var data := PackedByteArray()
	data.resize(n * 2)
	for k in n:
		var v: int = int(round(sin(TAU * hz * float(k) / float(RATE)) * 0.25 * 32767.0))
		data.encode_s16(k * 2, v)
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = data
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = n
	return w


func _bus(name: String, fx: Array) -> AudioEffectCapture:
	AudioServer.add_bus()
	var idx: int = AudioServer.bus_count - 1
	AudioServer.set_bus_name(idx, name)
	AudioServer.set_bus_send(idx, "Master")
	for e in fx:
		AudioServer.add_bus_effect(idx, e)
	var cap := AudioEffectCapture.new()
	cap.buffer_length = 1.0
	AudioServer.add_bus_effect(idx, cap)
	return cap


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--chain="):
			_chain = a.substr(8)
	AudioServer.set_bus_volume_db(0, -40.0)
	var fx: Array = []
	if _chain == "eq10" or _chain == "eq6":
		var eq: AudioEffectEQ = AudioEffectEQ10.new() if _chain == "eq10" else AudioEffectEQ6.new()
		fx.append(eq)
	elif _chain == "lp":
		fx.append(ExhaustFx._lowpass(20000.0, 0.5))
	elif _chain.begins_with("full:"):
		var ids: PackedStringArray = _chain.substr(5).split("+")
		var p: Dictionary = ExhaustSound.for_ids(ids[0], ids[1] if ids.size() > 1 else "")
		fx.append(ExhaustFx._eq(p, false))
		fx.append(ExhaustFx._lowpass(ExhaustSound.lp_cutoff(p, 1.0, 1.0), float(p["lp_res"])))
		if float(p["drive"]) > 0.02:
			fx.append(ExhaustFx._distortion(float(p["drive"])))
	elif _chain == "dist":
		fx.append(ExhaustFx._distortion(0.28))
	_caps.append(_bus("MeasA", fx))
	_caps.append(_bus("MeasB", []))
	for b in ["MeasA", "MeasB"]:
		var pl := AudioStreamPlayer.new()
		pl.bus = b
		root.add_child.call_deferred(pl)
		_players.append(pl)
	print("MEAS chain=%s" % _chain)


func _rms(cap: AudioEffectCapture) -> float:
	var n: int = cap.get_frames_available()
	var buf: PackedVector2Array = cap.get_buffer(n)
	var s: float = 0.0
	for v in buf:
		s += v.x * v.x
	return sqrt(s / maxf(float(buf.size()), 1.0))


func _process(dt: float) -> bool:
	_t += dt
	if _i < 0 or _t > 0.6:
		if _i >= 0:
			var a: float = _rms(_caps[0])
			var b: float = _rms(_caps[1])
			_out.append("%d Hz: %+.2f dB" % [int(TONES[_i]), linear_to_db(a / maxf(b, 1e-9))])
		_i += 1
		if _i >= TONES.size():
			print("MEAS_RESULT %s | %s" % [_chain, " | ".join(_out)])
			return true
		var w: AudioStreamWAV = _tone(TONES[_i])
		for pl in _players:
			pl.stream = w
			pl.play()
		_t = 0.0
		return false
	if _t > 0.25 and _t - dt <= 0.25:
		for c in _caps:
			c.clear_buffer()
	return false
