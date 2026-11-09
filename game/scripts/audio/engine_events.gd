class_name EngineEvents
extends RefCounted
## T-347: the moments that make the engine sound real, decided here (pure, seeded: tests and renders repeat) and played
## by EngineAudio. Reads only what the simulation already exposes (throttle, rpm, boost, speed, gear changes).
##   tip-in   : stamping the throttle = a short swell (the muffler low-pass opens more, the load loops get louder)
##   overrun  : lifting at speed = pops / cracks / low "bwap" for a moment (rate, length, family per exhaust profile)
##   upshift  : torque cut (load to zero, the ON/OFF loops swap), chance of a crack, turbo whine dips and comes back,
##              blow-off "pssh" when the turbo was full (player only; rivals far away would not be heard)
##   downshift: rev-match blip (a short load bump) and, on exhausts that pop, one burble
##   idle     : slow governor wobble of the pitch (the idle is never a frozen tone)
##   arrival  : when the rpm drops to idle after driving (clutch in at the stop) the idle dips and settles

const TIP_DECAY_S: float = 0.45
const SHIFT_GUARD_S: float = 0.6         # one gear change = one event (explicit call + rpm-drop detection)
const BLOWOFF_COOLDOWN_S: float = 1.2
const TURBO_DIP_S: float = 0.6
const BLIP_S: float = 0.18
const BLIP_LOAD: float = 0.55
const IDLE_WOBBLE: float = 0.006         # +-0.6% pitch at idle
const SETTLE_S: float = 0.9
const LIFT_MIN_RPM: float = 1300.0

var fx: Dictionary = {}
var rng := RandomNumberGenerator.new()
var tip: float = 0.0                     # 0..1 swell of a stamped throttle
var shift_cut: float = 0.0               # s left of the torque cut
var turbo_dip: float = 0.0               # 0..1
var blip: float = 0.0                    # s left of the downshift blip
var t: float = 0.0
var rpm01: float = 0.0
var _pop_t: float = 0.0
var _next_pop: float = -1.0              # s until the next overrun pop (-1 = none scheduled)
var _since_shift: float = 9.0
var _since_blowoff: float = 9.0
var _prev_throttle: float = 0.0
var _settle_t: float = -1.0
var _was_high: bool = false
var _pops: Array[Vector2] = []           # (dB offset, pitch) to fire
var _blowoff: bool = false


func setup(fx_: Dictionary, seed_: int) -> void:
	fx = fx_
	rng.seed = seed_


## A gear change (dir +1 up / -1 down). `allow_blowoff` = the player's truck. False = ignored (same change twice).
func on_shift(dir: int, boost: float, has_turbo: bool, allow_blowoff: bool) -> bool:
	if _since_shift < SHIFT_GUARD_S:
		return false
	_since_shift = 0.0
	var pitch: float = float(fx.get("pop_pitch", 1.0))
	if dir > 0:
		shift_cut = DieselMix.SHIFT_CUT_S
		if has_turbo and boost > 0.4:
			turbo_dip = 1.0
		if has_turbo and allow_blowoff and boost > 0.7 and _since_blowoff >= BLOWOFF_COOLDOWN_S:
			_blowoff = true
			_since_blowoff = 0.0
		if rng.randf() < float(fx.get("shift_pop", 0.0)):
			_pops.append(Vector2(-1.0 - rng.randf() * 3.0, pitch * rng.randf_range(0.95, 1.1)))
	else:
		blip = BLIP_S
		if float(fx.get("pop_rate", 0.0)) > 0.0 and rng.randf() < 0.5:
			_pops.append(Vector2(-4.0 - rng.randf() * 3.0, pitch * rng.randf_range(0.85, 0.95)))
	return true


## One audio frame. throttle 0..1 (0 during the sim's shift), rpm absolute, rpm01_ 0..1 (smoothed), speed m/s.
func step(dt: float, throttle: float, rpm: float, rpm01_: float, speed: float) -> void:
	t += dt
	rpm01 = rpm01_
	_since_shift += dt
	_since_blowoff += dt
	tip = maxf(tip - dt / TIP_DECAY_S, 0.0)
	shift_cut = maxf(shift_cut - dt, 0.0)
	turbo_dip = maxf(turbo_dip - dt / TURBO_DIP_S, 0.0)
	blip = maxf(blip - dt, 0.0)
	if throttle > 0.6 and _prev_throttle < 0.25:
		tip = 0.6 if _since_shift < 1.0 else 1.0       # after a shift the clutch takes up: a smaller bark
	# overrun: lifting at speed (not the torque cut of a shift)
	var rate: float = float(fx.get("pop_rate", 0.0))
	var length: float = maxf(float(fx.get("pop_time", 0.9)), 0.05)
	if rate > 0.0 and throttle < 0.05 and _prev_throttle > 0.5 and rpm > LIFT_MIN_RPM and speed > 3.0 and _since_shift > 0.35:
		_pop_t = length
		_next_pop = rng.randf_range(0.05, 0.14)       # the first one right after lifting (always heard)
	_pop_t = maxf(_pop_t - dt, 0.0) if throttle < 0.05 else 0.0
	if _pop_t <= 0.0:
		_next_pop = -1.0
	elif _next_pop >= 0.0:
		_next_pop -= dt
		if _next_pop <= 0.0:
			var p: float = float(fx.get("pop_pitch", 1.0))
			var fresh: float = _pop_t / length                # louder at first, fading with the overrun
			_pops.append(Vector2(-rng.randf() * 3.0 - 4.0 * (1.0 - fresh), p * rng.randf_range(0.85, 1.15)))
			# next one: random gap around 1 / rate (Poisson-like), longer as the pipe cools
			_next_pop = -log(maxf(rng.randf(), 0.02)) / (rate * (0.5 + 0.5 * fresh))
	# arrival: back to idle after driving
	if rpm01_ > 0.2:
		_was_high = true
	if _was_high and rpm01_ < 0.03 and throttle < 0.05:
		_was_high = false
		_settle_t = 0.0
	if _settle_t >= 0.0:
		_settle_t += dt
		if _settle_t > SETTLE_S:
			_settle_t = -1.0
	_prev_throttle = throttle


## Load the ON/OFF loops should go to (torque cut = 0; downshift blip = a short bump).
func load_target(throttle: float) -> float:
	if shift_cut > 0.0:
		return 0.0
	if blip > 0.0:
		return maxf(throttle, BLIP_LOAD)
	return clampf(throttle, 0.0, 1.0)


## dB added to the load (ON) and open-pipe loops by the tip-in swell.
func tip_db() -> float:
	return float(fx.get("tip_in_db", 0.0)) * tip


## Turbo whine multiplier (dips on the upshift, comes back).
func turbo_mul() -> float:
	return 1.0 - 0.55 * turbo_dip


## Pitch multiplier of the engine loops: idle wobble and the settle at the stop.
func pitch_mul() -> float:
	var idle_w: float = clampf(1.0 - rpm01 / 0.12, 0.0, 1.0)
	var w: float = 1.0 + IDLE_WOBBLE * idle_w * (0.7 * sin(TAU * 1.3 * t) + 0.5 * sin(TAU * 0.41 * t + 1.1))
	if _settle_t >= 0.0:
		w *= 1.0 + settle_curve(_settle_t)
	return w


## Arrival settle: dips 3% at 0.18 s, overshoots 1% at 0.5 s, back at 0.9 s. Pure.
static func settle_curve(s: float) -> float:
	if s < 0.0 or s >= SETTLE_S:
		return 0.0
	if s < 0.18:
		return -0.03 * s / 0.18
	if s < 0.5:
		return lerpf(-0.03, 0.01, (s - 0.18) / 0.32)
	return lerpf(0.01, 0.0, (s - 0.5) / (SETTLE_S - 0.5))


func settling() -> bool:
	return _settle_t >= 0.0


## Pops decided since the last call (and clears them).
func take_pops() -> Array[Vector2]:
	var out: Array[Vector2] = _pops.duplicate()
	_pops.clear()
	return out


func take_blowoff() -> bool:
	var b: bool = _blowoff
	_blowoff = false
	return b
