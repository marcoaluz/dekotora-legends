class_name ExhaustFx
extends RefCounted
## T-347: the exhaust's own colour as bus effects (C++, no GDScript per sample). Client only.
##   Player's truck: bus "EngineExh" (rebuilt at each setup) = EQ (10 bands PC / 6 light) -> muffler low-pass that
##   EngineAudio opens with throttle and rpm every frame -> rasp (distortion, only when the profile has it) -> tunnel
##   room (reverb on PC / two short echoes in the light version; DISABLED outside tunnels = no cost) -> Engine or EngineCab.
##   Other trucks: one shared bus per exhaust combination ("EngineExhR_<key>"), static (EQ6 + half-open low-pass +
##   rasp), only when it colours anything at that distance. Silent buses cost nothing (the AudioServer skips them).

const PLAYER_BUS: String = "EngineExh"
const RIVAL_PREFIX: String = "EngineExhR_"
## Distortion: the input is lifted by this much so the rasp really bites at drive 0.1-0.5, then the small-signal loss
## of the atan curve is given back (ExhaustFx.drive_makeup_db).
const DRIVE_PRE_DB: float = 9.0
## Godot's EQ is a sum of band filters: with every band at 0 dB it is NOT flat. Measured with
## tools_dev/measure_fx_t347.gd (sine tones 63 Hz-8 kHz): EQ10 = +3.26 dB everywhere, EQ6 = +0.9..+2.6 dB (ripple).
## These offsets go on every band so "0 dB" in a profile really is 0 dB (EQ6: +-0.8 dB left).
const EQ10_OFFSET_DB: float = -3.26
const EQ6_OFFSET_DB: float = -1.8
const ROOM_FADE_S: float = 0.6
const TUNNEL_WET: float = 0.24           # PC reverb wet at full tunnel
const TUNNEL_ECHO_DB: float = -11.0      # light version: first echo level

var bus_name: String = ""
var light: bool = false
var room_mix: float = 0.0                # 0 = open road, 1 = inside a tunnel (faded)
var _room_target: float = 0.0
var _lp: int = -1
var _room: int = -1
var _room_on: bool = false


static func _ensure_bus(name: String) -> int:
	var idx: int = AudioServer.get_bus_index(name)
	if idx < 0:
		AudioServer.add_bus()
		idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, name)
	return idx


static func _send_ok(send: String) -> String:
	return send if AudioServer.get_bus_index(send) >= 0 else "Master"


## Small-signal gain the atan distortion loses at this drive (dB, positive = give it back). Mirrors Godot's
## AudioEffectDistortion MODE_ATAN (atan_mult / atan_div). Pure.
static func drive_makeup_db(drive: float) -> float:
	var d: float = clampf(drive, 0.0, 0.99)
	var mult: float = pow(10.0, d * d * 3.0) - 1.0 + 0.001
	var div: float = 1.0 / (atan(mult) * (1.0 + d * 8.0))
	return -linear_to_db(mult * div)


static func _eq(p: Dictionary, light_: bool) -> AudioEffectEQ:
	var bands: Array[float] = ExhaustSound.EQ6_HZ if light_ else ExhaustSound.EQ10_HZ
	var eq: AudioEffectEQ = AudioEffectEQ6.new() if light_ else AudioEffectEQ10.new()
	var g: Array[float] = ExhaustSound.eq_gains(p, bands)
	var off: float = (EQ6_OFFSET_DB if light_ else EQ10_OFFSET_DB) - ExhaustSound.eq_loudness_db(p)   # nivel so pelo gain_db
	for b in bands.size():
		eq.set_band_gain_db(b, g[b] + off)
	return eq


## Any tone at all? (Without it the EQ is left out: zero cost and no colouring.)
static func has_tone(p: Dictionary) -> bool:
	for k in ["boom_db", "body_db", "bark_db", "air_db"]:
		if absf(float(p.get(k, 0.0))) > 0.05:
			return true
	return false


static func _lowpass(hz: float, res: float) -> AudioEffectLowPassFilter:
	var lp := AudioEffectLowPassFilter.new()
	lp.cutoff_hz = hz
	lp.resonance = res
	lp.db = AudioEffectFilter.FILTER_12DB
	return lp


static func _distortion(drive: float) -> AudioEffectDistortion:
	var dist := AudioEffectDistortion.new()
	dist.mode = AudioEffectDistortion.MODE_ATAN
	dist.drive = drive
	dist.pre_gain = DRIVE_PRE_DB
	dist.post_gain = drive_makeup_db(drive) - DRIVE_PRE_DB - 1.0
	return dist


## Builds the player's bus for these numbers. Returns its name.
func setup_player(p: Dictionary, light_: bool, send: String) -> String:
	light = light_
	if light_:
		p = ExhaustSound.without_drive(p)                 # celular: sem distorcao (o mais caro), rouco pelo EQ
	bus_name = PLAYER_BUS
	var idx: int = _ensure_bus(bus_name)
	while AudioServer.get_bus_effect_count(idx) > 0:
		AudioServer.remove_bus_effect(idx, 0)
	AudioServer.set_bus_send(idx, _send_ok(send))
	if has_tone(p):
		AudioServer.add_bus_effect(idx, _eq(p, light_))
	AudioServer.add_bus_effect(idx, _lowpass(float(p.get("lp_closed_hz", ExhaustSound.LP_MAX_HZ)), float(p.get("lp_res", 0.5))))
	_lp = AudioServer.get_bus_effect_count(idx) - 1
	if float(p.get("drive", 0.0)) > 0.02:
		AudioServer.add_bus_effect(idx, _distortion(float(p["drive"])))
	if light_:
		var dl := AudioEffectDelay.new()
		dl.dry = 1.0
		dl.tap1_active = true
		dl.tap1_delay_ms = 47.0
		dl.tap1_level_db = TUNNEL_ECHO_DB
		dl.tap1_pan = -0.3
		dl.tap2_active = true
		dl.tap2_delay_ms = 96.0
		dl.tap2_level_db = TUNNEL_ECHO_DB - 4.0
		dl.tap2_pan = 0.3
		dl.feedback_active = true
		dl.feedback_delay_ms = 71.0
		dl.feedback_level_db = TUNNEL_ECHO_DB - 6.0
		AudioServer.add_bus_effect(idx, dl)
	else:
		var rv := AudioEffectReverb.new()
		rv.room_size = 0.62
		rv.damping = 0.45
		rv.spread = 0.8
		rv.hipass = 0.12
		rv.predelay_msec = 28.0
		rv.predelay_feedback = 0.35
		rv.dry = 1.0
		rv.wet = 0.0
		AudioServer.add_bus_effect(idx, rv)
	_room = AudioServer.get_bus_effect_count(idx) - 1
	AudioServer.set_bus_effect_enabled(idx, _room, false)
	_room_on = false
	room_mix = 0.0
	_room_target = 0.0
	return bus_name


## Shared static bus of the other trucks with this exhaust ("" = nothing to colour: they stay on `send`).
static func shared_bus(p: Dictionary, send: String) -> String:
	p = ExhaustSound.without_drive(p)                     # outros caminhoes: sem distorcao (custo), rouco pelo EQ
	var far_hz: float = ExhaustSound.lp_cutoff(p, 0.6, 0.7)
	if not has_tone(p) and far_hz > 8000.0:
		return ""
	var name: String = RIVAL_PREFIX + ExhaustSound.key_of(p).replace("+", "_")
	if AudioServer.get_bus_index(name) >= 0:
		return name
	var idx: int = _ensure_bus(name)
	AudioServer.set_bus_send(idx, _send_ok(send))
	if has_tone(p):
		AudioServer.add_bus_effect(idx, _eq(p, true))
	AudioServer.add_bus_effect(idx, _lowpass(far_hz, float(p.get("lp_res", 0.5))))
	return name


func set_send(send: String) -> void:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx >= 0:
		AudioServer.set_bus_send(idx, _send_ok(send))


func set_cutoff(hz: float) -> void:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx < 0 or _lp < 0 or _lp >= AudioServer.get_bus_effect_count(idx):
		return
	var lp: AudioEffectLowPassFilter = AudioServer.get_bus_effect(idx, _lp) as AudioEffectLowPassFilter
	if lp != null:
		lp.cutoff_hz = hz


func cutoff() -> float:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx < 0 or _lp < 0 or _lp >= AudioServer.get_bus_effect_count(idx):
		return -1.0
	var lp: AudioEffectLowPassFilter = AudioServer.get_bus_effect(idx, _lp) as AudioEffectLowPassFilter
	return lp.cutoff_hz if lp != null else -1.0


## Inside a tunnel (1) or on the open road (0); faded in update().
func set_room(target: float) -> void:
	_room_target = clampf(target, 0.0, 1.0)


func room_enabled() -> bool:
	return _room_on


func update(dt: float) -> void:
	if is_equal_approx(room_mix, _room_target) and not (_room_on and room_mix <= 0.0):
		return
	room_mix = move_toward(room_mix, _room_target, dt / ROOM_FADE_S)
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx < 0 or _room < 0 or _room >= AudioServer.get_bus_effect_count(idx):
		return
	var on: bool = room_mix > 0.001
	if on != _room_on:
		_room_on = on
		AudioServer.set_bus_effect_enabled(idx, _room, on)
	var fx: AudioEffect = AudioServer.get_bus_effect(idx, _room)
	if fx is AudioEffectReverb:
		(fx as AudioEffectReverb).wet = TUNNEL_WET * room_mix
	elif fx is AudioEffectDelay:
		var d: AudioEffectDelay = fx as AudioEffectDelay
		var off: float = linear_to_db(maxf(room_mix, 0.0001))
		d.tap1_level_db = TUNNEL_ECHO_DB + off
		d.tap2_level_db = TUNNEL_ECHO_DB - 4.0 + off
		d.feedback_level_db = TUNNEL_ECHO_DB - 6.0 + off
