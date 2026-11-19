class_name RainStorm
extends Node
## T-380: the STORM of the rain stages (f03 day, f08 night, f10 dusk) on top of the T-189 rain (RainFx: spray, splashes; the
## falling streaks are LightStreaks). PRESENTATION ONLY: nothing here touches the simulation or the network; the random
## numbers come from a local RandomNumberGenerator (each client sees its own lightning), never from the race seed.
##   - LIGHTNING: a flash every 8-25 s (more often at night): a short sequence of pulses on a sky light (lights the scenery
##     silhouettes) and a faint cold veil on the screen, never full white; at most 3 flashes per second (pulses >= 0.34 s
##     apart). "Reduce flashes" (Settings.fx_reduce_flash) = one soft glow, no strobe.
##   - THUNDER after the flash, delayed by the distance (343 m/s), low and with reverb (own "Thunder" bus); the stage music
##     ducks a little (RaceAudio.duck_music).
##   - DROPS on the lens (chase camera) / on the windshield (cab camera, with the WIPER passing every few seconds and its
##     sound), a screen shader (rain_drops.gdshader); stronger at high speed; cheap version on the phone (no refraction).
##   - SOUND: rain on the roof/asphalt and tyres on water, under the music like the rest of the ambience.
## Quality: `q` 0..3 (Settings.quality); phone (q <= 1) = fewer drops, cheap shader.

const SHADER := preload("res://scripts/road3d/rain_drops.gdshader")
const INTERVAL := Vector2(8.0, 25.0)          # s between strikes
const NIGHT_INTERVAL_K: float = 0.7           # night: more frequent
const PULSE_GAP_S: float = 0.36               # >= 1/3 s: never more than 3 flashes per second
const PULSE_DECAY_S: float = 0.11
const SOFT_ATTACK_S: float = 0.25
const SOFT_DECAY_S: float = 0.9
const MAX_VEIL: float = 0.14                  # screen veil alpha at full flash (never white)
const SOUND_SPEED: float = 343.0
const WIPE_STROKE_S: float = 0.8              # one way
const WIPE_PAUSE_S: float = 2.6               # between up-and-back passes

var flash: float = 0.0                        # 0..1 now (tests read it)
var flashes_started: int = 0                  # strikes so far
var thunders: int = 0
var reduce: bool = false
var night: bool = true
var cockpit: Callable                         # -> bool: the cab camera is on (windshield + wiper)
var speed_of: Callable                        # -> float m/s of the player's truck
var audio: RaceAudio

var _rng := RandomNumberGenerator.new()
var _next_strike: float = 0.0
var _pulses: Array[float] = []                # start times (s, storm clock) of the pending/active pulses
var _pulse_peak: Array[float] = []
var _soft_t: float = -1.0
var _soft_peak: float = 0.0
var _clock: float = 0.0
var _pending_thunder: Array[Dictionary] = []  # {at, dist}
var _light: DirectionalLight3D
var _veil: ColorRect
var _drops: ColorRect
var _mat: ShaderMaterial
var _rain_snd: AudioStreamPlayer
var _tyre_snd: AudioStreamPlayer
var _thunder_snd: Array[AudioStreamPlayer] = []
var _wipe_t: float = 0.0
var _wipe_phase: int = 0                      # 0 = resting, 1 = going, 2 = coming back
var _regrow: float = 1.0
var _drop_level: float = 0.0
var _q: int = 2


func setup(world: Node3D, overlay: CanvasLayer, tod: TimeOfDay, q: int) -> void:
	name = "RainStorm"
	_q = q
	_rng.randomize()                          # presentation only: each client its own sky
	night = tod == null or tod.headlights
	reduce = bool(Settings.fx_reduce_flash) or bool(Settings.fx_ui_reduce)
	_next_strike = _rng.randf_range(4.0, 10.0)
	for arg in OS.get_cmdline_user_args():           # prints/measures: --strike-at=S (first lightning at S s), --storm-seed=N
		if arg.begins_with("--strike-at="):
			_next_strike = float(arg.substr(12))
		elif arg.begins_with("--storm-seed="):
			_rng.seed = int(arg.substr(13))
	_light = DirectionalLight3D.new()
	_light.name = "LightningLight"
	_light.light_color = Color(0.78, 0.84, 1.0)
	_light.shadow_enabled = false
	_light.light_energy = 0.0
	_light.visible = false
	_light.rotation_degrees = Vector3(-62.0, 30.0, 0.0)
	world.add_child(_light)
	if overlay != null:
		_veil = ColorRect.new()
		_veil.name = "LightningVeil"
		_veil.color = Color(0.72, 0.78, 1.0, 0.0)
		_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		overlay.add_child(_veil)
		_drops = ColorRect.new()
		_drops.name = "RainDrops"
		_drops.color = Color(1, 1, 1, 0)              # if the shader ever fails, the rect is invisible (not white)
		_drops.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_drops.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_mat = ShaderMaterial.new()
		_mat.shader = SHADER
		_mat.set_shader_parameter("cheap", q <= 1)
		_mat.set_shader_parameter("density", (0.55 if q <= 1 else 1.0) * (0.5 if reduce else 1.0))
		_drops.material = _mat
		overlay.add_child(_drops)
	_rain_snd = _loop("amb_rain_loop", -14.0)
	_tyre_snd = _loop("rain_tyre_water_loop", -80.0)
	_ensure_thunder_bus()


func _loop(sound: String, db: float) -> AudioStreamPlayer:
	if not RaceAudio.has_sound(sound):
		return null
	var bus: Node = (Engine.get_main_loop() as SceneTree).root.get_node_or_null("AudioBus")
	var p := AudioStreamPlayer.new()
	p.stream = bus.call("stream", sound) if bus != null else null
	p.bus = AudioMixDef.ambient_bus()        # T-463: Ambient bus (under the effects, EQ)
	p.volume_db = db
	add_child(p)
	if p.stream != null and p.is_inside_tree():
		p.play()
	return p


static func _ensure_thunder_bus() -> void:
	if AudioServer.get_bus_index("Thunder") >= 0:
		return
	AudioServer.add_bus()
	var idx: int = AudioServer.bus_count - 1
	AudioServer.set_bus_name(idx, "Thunder")
	AudioServer.set_bus_send(idx, "SFX" if AudioServer.get_bus_index("SFX") >= 0 else "Master")
	var rv := AudioEffectReverb.new()
	rv.room_size = 0.85
	rv.damping = 0.6
	rv.wet = 0.38
	rv.dry = 0.8
	AudioServer.add_bus_effect(idx, rv)
	var lp := AudioEffectLowPassFilter.new()
	lp.cutoff_hz = 2600.0
	AudioServer.add_bus_effect(idx, lp)


## Called every frame by the race scene. `ambient_db` = RaceAudio.ambient_db() (under the music, then alone); `tunnel` =
## how much the player is inside a tunnel (0..1, Tunnel3D.amount): no flash in there.
func update(dt: float, ambient_db: float = 0.0, tunnel: float = 0.0) -> void:
	_clock += dt
	if _clock >= _next_strike:
		strike()
		var k: float = NIGHT_INTERVAL_K if night else 1.0
		_next_strike = _clock + _rng.randf_range(INTERVAL.x, INTERVAL.y) * k
	flash = flash_at(_clock) * (1.0 - clampf(tunnel, 0.0, 1.0))   # inside a tunnel the sky is not seen
	if _light != null:
		_light.visible = flash > 0.005
		_light.light_energy = flash * (1.8 if night else 0.8)
	if _veil != null:
		_veil.color.a = flash * MAX_VEIL * (1.0 if night else 0.6)
	for i in range(_pending_thunder.size() - 1, -1, -1):
		if _clock >= float(_pending_thunder[i]["at"]):
			_thunder(float(_pending_thunder[i]["dist"]))
			_pending_thunder.remove_at(i)
	var v: float = float(speed_of.call()) if speed_of.is_valid() else 0.0
	_update_drops(dt, v)
	if _rain_snd != null:
		_rain_snd.volume_db = -14.0 + ambient_db + (2.0 if _inside() else 0.0)      # on the roof: a bit louder inside
	if _tyre_snd != null:
		var w: float = clampf(v / 25.0, 0.0, 1.0)
		_tyre_snd.volume_db = (linear_to_db(w) - 12.0 + ambient_db) if w > 0.02 else -80.0
		_tyre_snd.pitch_scale = 0.8 + 0.4 * w


## A lightning strike now: the flash pulses (or a soft glow) and the thunder that will follow.
func strike(dist_m: float = -1.0) -> void:
	flashes_started += 1
	if "--storm-log" in OS.get_cmdline_user_args():
		print("STORM raio t=%.2f s (quadro %d) suave=%s" % [_clock, Engine.get_process_frames(), str(reduce)])
	if reduce:
		_soft_t = _clock
		_soft_peak = _rng.randf_range(0.25, 0.4)
	else:
		var n: int = _rng.randi_range(1, 3)
		for i in n:
			_pulses.append(_clock + PULSE_GAP_S * i)
			_pulse_peak.append(_rng.randf_range(0.55, 0.85) * (1.0 if i == 0 else 0.7))
	var d: float = dist_m if dist_m > 0.0 else _rng.randf_range(400.0, 3500.0)
	_pending_thunder.append({"at": _clock + d / SOUND_SPEED, "dist": d})


## Flash intensity (0..1) at storm time `t`: pulses decay fast and are >= PULSE_GAP_S apart; the soft glow is slow.
func flash_at(t: float) -> float:
	var f: float = 0.0
	for i in range(_pulses.size() - 1, -1, -1):
		var age: float = t - _pulses[i]
		if age < 0.0:
			continue
		if age > PULSE_DECAY_S * 6.0:
			_pulses.remove_at(i)
			_pulse_peak.remove_at(i)
			continue
		f = maxf(f, _pulse_peak[i] * exp(-age / PULSE_DECAY_S))
	if _soft_t >= 0.0:
		var a: float = t - _soft_t
		if a > SOFT_ATTACK_S + SOFT_DECAY_S * 5.0:
			_soft_t = -1.0
		elif a >= 0.0:
			var up: float = clampf(a / SOFT_ATTACK_S, 0.0, 1.0)
			f = maxf(f, _soft_peak * up * (exp(-(a - SOFT_ATTACK_S) / SOFT_DECAY_S) if a > SOFT_ATTACK_S else 1.0))
	return clampf(f, 0.0, 0.9)


## Start times of the pulses in the queue (tests: the gap rule).
func pulse_times() -> Array[float]:
	return _pulses.duplicate()


func _thunder(dist: float) -> void:
	thunders += 1
	var near: bool = dist < 1200.0
	var snd: String = "duel_thunder" if near and RaceAudio.has_sound("duel_thunder") else "storm_thunder_far"
	if not RaceAudio.has_sound(snd):
		return
	var bus: Node = (Engine.get_main_loop() as SceneTree).root.get_node_or_null("AudioBus")
	var p := AudioStreamPlayer.new()
	p.stream = bus.call("stream", snd) if bus != null else null
	p.bus = "Thunder" if AudioServer.get_bus_index("Thunder") >= 0 else "SFX"
	p.volume_db = lerpf(-6.0, -20.0, clampf((dist - 400.0) / 3100.0, 0.0, 1.0))
	p.pitch_scale = _rng.randf_range(0.72, 0.86) if near else _rng.randf_range(0.85, 1.0)
	add_child(p)
	p.finished.connect(p.queue_free)
	if p.stream != null and p.is_inside_tree():
		p.play()
	if audio != null:
		audio.duck_music(-4.0 if near else -2.5)


func _inside() -> bool:
	return cockpit.is_valid() and bool(cockpit.call())


func _update_drops(dt: float, speed: float) -> void:
	if _mat == null:
		return
	var inside: bool = _inside()
	var target: float = clampf(0.45 + speed / 40.0, 0.0, 1.0)            # stronger at high speed
	_drop_level = move_toward(_drop_level, target, dt * 0.6)
	if inside:
		_wipe_t += dt
		match _wipe_phase:
			0:
				if _wipe_t > WIPE_PAUSE_S * (0.6 if speed > 20.0 else 1.0):
					_wipe_phase = 1
					_wipe_t = 0.0
					_wiper_sound()
			1:
				if _wipe_t > WIPE_STROKE_S:
					_wipe_phase = 2
					_wipe_t = 0.0
					_wiper_sound()
			2:
				if _wipe_t > WIPE_STROKE_S:
					_wipe_phase = 0
					_wipe_t = 0.0
					_regrow = 0.0
		_regrow = minf(_regrow + dt / 2.2, 1.0) if _wipe_phase == 0 else _regrow
	else:
		_wipe_phase = 0
		_regrow = 1.0
	var sweep: float = -1.0
	if inside and _wipe_phase > 0:
		var k: float = clampf(_wipe_t / WIPE_STROKE_S, 0.0, 1.0)
		k = k * k * (3.0 - 2.0 * k)
		sweep = k if _wipe_phase == 1 else 1.0 - k
	_mat.set_shader_parameter("intensity", _drop_level * (1.0 if inside else 0.75))
	_mat.set_shader_parameter("windshield", inside)
	_mat.set_shader_parameter("sweep", sweep)
	_mat.set_shader_parameter("wipe_phase", _wipe_phase)
	_mat.set_shader_parameter("regrow", _regrow)
	_mat.set_shader_parameter("slide_speed", 0.05 + speed / 300.0)
	_mat.set_shader_parameter("flash", flash)


func _wiper_sound() -> void:
	var bus: Node = (Engine.get_main_loop() as SceneTree).root.get_node_or_null("AudioBus")
	if bus != null and RaceAudio.has_sound("wiper_swish"):
		bus.call("play_sfx", "wiper_swish", -12.0, _rng.randf_range(0.95, 1.05))
