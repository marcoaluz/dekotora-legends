class_name CockpitMotion
extends RefCounted
## T-325: everything that MOVES in the first-person cab, as plain numbers (pure, testable without a screen):
## steering wheel angle, gauge needles, the driver's head (inertia in curves / braking, road and engine vibration,
## impacts) and the left hand going to the gear lever. It only reads the race state; never touches the simulation.

const STEER_RATIO: float = 19.0          # wheel turns per road-wheel turn (big truck)
const WHEELBASE_M: float = 5.0
const LANE_WHEEL_RAD: float = 0.95       # wheel angle at full lane-change speed (lean = 1)
const INPUT_WHEEL_RAD: float = 0.32      # the player's stick shows at once, before the truck moves
const WHEEL_MAX_RAD: float = 2.2         # ~126 degrees: both hands stay on the rim
const WHEEL_RATE: float = 9.0            # 1/s smoothing of the wheel
const SPEEDO_MAX_KMH: float = 140.0
const SWEEP_RAD: float = deg_to_rad(240.0)   # needle travel of the big dials (from -120 to +120 degrees)
const SMALL_SWEEP_RAD: float = deg_to_rad(90.0)
## Head: spring towards the target offset (metres in the cab frame; +x right, +y up, +z back).
const HEAD_HZ: float = 2.6
const HEAD_DAMP: float = 0.75
const HEAD_LAT_K: float = 0.0065         # m per m/s2 of lateral acceleration (thrown to the outside of the curve)
const HEAD_LONG_K: float = 0.0055        # m per m/s2 (accelerating = pushed back, braking = forward)
const HEAD_ROLL_K: float = 0.0045        # rad per m/s2
const HEAD_MAX_M: float = 0.055
const ROAD_VIB_M: float = 0.0016         # vibration at 100 km/h (grows with speed)
const ENGINE_VIB_M: float = 0.0006       # diesel idle shake
const HIT_M: float = 0.035               # impact shake at strength 1
const LOOK_YAW_RAD: float = deg_to_rad(62.0)   # Q / E inside the cab: turn the head to the side window / mirror
const LOOK_S: float = 0.22
## Gear change: the left hand leaves the wheel, goes to the lever and comes back (right-hand drive).
const SHIFT_S: float = 0.62
const SHIFT_MAX_WHEEL: float = 0.55      # rad: hard steering keeps both hands on the wheel
## Sway setting -> scale (0 normal, 1 soft, 2 off). "Reduzir tremor" (fx_reduce_shake) caps it at soft.
const SWAY_SCALES: Array[float] = [1.0, 0.4, 0.0]

var wheel: float = 0.0                   # rad, > 0 = turning right (clockwise for the driver)
var head_pos: Vector3 = Vector3.ZERO
var head_roll: float = 0.0
var head_yaw: float = 0.0                # look left/right (rad, > 0 = left)
var shift_t: float = -1.0                # < 0 = no gear change running
var air: float = 0.85                    # brake air pressure 0..1 (drops on hard braking, the compressor refills)
var _vel: Vector3 = Vector3.ZERO
var _roll_v: float = 0.0
var _gear: int = -1
var _time: float = 0.0


static func sway_scale(setting: int, reduce_shake: bool) -> float:
	var s: float = SWAY_SCALES[clampi(setting, 0, SWAY_SCALES.size() - 1)]
	return minf(s, SWAY_SCALES[1]) if reduce_shake else s


## Wheel angle the driver holds: following the road curve (`curv` 1/m, > 0 = left), the lane change (`lean` -1..1,
## > 0 = moving right) and the player's stick (`steer` -1..1).
static func wheel_target(curv: float, lean: float, steer: float) -> float:
	var road: float = -atan(curv * WHEELBASE_M) * STEER_RATIO
	return clampf(road + lean * LANE_WHEEL_RAD + steer * INPUT_WHEEL_RAD, -WHEEL_MAX_RAD, WHEEL_MAX_RAD)


## Needle angle (rad from the dial's 12 o'clock, clockwise > 0) for `v` in [lo, hi] over `sweep`.
static func needle(v: float, lo: float, hi: float, sweep: float = SWEEP_RAD) -> float:
	var f: float = clampf((v - lo) / maxf(hi - lo, 0.0001), 0.0, 1.0)
	return -sweep * 0.5 + sweep * f


## Top of the tachometer: the redline rounded up to the next 500 rpm (+500 of margin).
static func tacho_max(redline: float) -> float:
	return ceilf(maxf(redline, 1000.0) / 500.0) * 500.0 + 500.0


## Fuel 0..1: honest approximation (the simulation has no fuel): full tank at the start, drops with the route.
static func fuel(progress: float) -> float:
	return clampf(0.88 - 0.3 * clampf(progress, 0.0, 1.0), 0.0, 1.0)


## Coolant temperature 0..1 from the engine health (100 = normal, mid dial; damaged engine runs hot).
static func temp(engine_health: float, rpm01: float) -> float:
	var h: float = clampf(engine_health / 100.0, 0.0, 1.0)
	return clampf(0.46 + 0.05 * rpm01 + (1.0 - h) * 0.45, 0.0, 1.0)


## All six needles in order: speed, rpm, turbo, fuel, temp, air. `kmh`, `rpm`, `redline`, `boost` 0..1.
static func needles(kmh: float, rpm: float, redline: float, boost: float, fuel01: float, temp01: float,
		air01: float) -> PackedFloat32Array:
	return PackedFloat32Array([needle(kmh, 0.0, SPEEDO_MAX_KMH), needle(rpm, 0.0, tacho_max(redline)),
			needle(boost, 0.0, 1.0, SMALL_SWEEP_RAD), needle(fuel01, 0.0, 1.0, SMALL_SWEEP_RAD),
			needle(temp01, 0.0, 1.0, SMALL_SWEEP_RAD), needle(air01, 0.0, 1.0, SMALL_SWEEP_RAD)])


func reset() -> void:
	head_pos = Vector3.ZERO
	head_roll = 0.0
	_vel = Vector3.ZERO
	_roll_v = 0.0
	shift_t = -1.0
	_gear = -1


## One frame. `lat_acc` m/s2 to the right, `long_acc` m/s2 (> 0 speeding up), `speed` m/s, `rpm01` 0..1,
## `hit` 0..1 impact shake, `scale` = sway_scale(), `look` = RaceLook.Dir (only LEFT/RIGHT turn the head here).
func step(dt: float, wheel_t: float, lat_acc: float, long_acc: float, speed: float, rpm01: float, hit: float,
		scale: float, look: int, gear: int, braking: bool) -> void:
	if dt <= 0.0:
		return
	_time += dt
	wheel = lerpf(wheel, wheel_t, 1.0 - exp(-WHEEL_RATE * dt))
	# head inertia (spring-damper towards the offset the accelerations push it to)
	var target := Vector3(-lat_acc * HEAD_LAT_K, 0.0, long_acc * HEAD_LONG_K) * scale
	target = target.limit_length(HEAD_MAX_M)
	var w: float = TAU * HEAD_HZ
	var acc: Vector3 = (target - head_pos) * w * w - _vel * 2.0 * HEAD_DAMP * w
	_vel += acc * dt
	head_pos += _vel * dt
	var roll_t: float = clampf(lat_acc * HEAD_ROLL_K * scale, -0.06, 0.06)
	_roll_v += ((roll_t - head_roll) * w * w - _roll_v * 2.0 * HEAD_DAMP * w) * dt
	head_roll += _roll_v * dt
	# look left / right: the head turns (the camera stays in the cab)
	var yaw_t: float = 0.0
	if look == 2:        # RaceLook.Dir.LEFT
		yaw_t = LOOK_YAW_RAD
	elif look == 3:      # RaceLook.Dir.RIGHT
		yaw_t = -LOOK_YAW_RAD
	head_yaw = move_toward(head_yaw, yaw_t, dt * LOOK_YAW_RAD / LOOK_S)
	# gear change -> left hand to the lever
	if _gear >= 0 and gear != _gear and speed > 1.5 and absf(wheel) < SHIFT_MAX_WHEEL and shift_t < 0.0:
		shift_t = 0.0
	_gear = gear
	if shift_t >= 0.0:
		shift_t += dt
		if shift_t >= SHIFT_S:
			shift_t = -1.0
	# brake air: hard braking uses air, the compressor refills
	air = clampf(air + dt * (-0.18 if braking else 0.05), 0.35, 0.9)
	_hit = hit


var _hit: float = 0.0


## Vibration offset this frame (metres, cab frame): road (speed) + engine (rpm) + impact. Deterministic in time.
func vibration(speed: float, rpm01: float, scale: float) -> Vector3:
	var t: float = _time
	var road: float = ROAD_VIB_M * clampf(speed / 27.8, 0.0, 1.6)
	var eng: float = ENGINE_VIB_M * (1.0 - 0.6 * rpm01)
	var v := Vector3(sin(t * 31.0) * 0.5 + sin(t * 17.3) * 0.5, sin(t * 23.7) * 0.6 + sin(t * 41.1) * 0.4,
			sin(t * 13.1) * 0.3) * road
	v += Vector3(sin(t * 88.0), sin(t * 96.0 + 1.3), 0.0) * eng
	if _hit > 0.0:
		v += Vector3(sin(t * 57.0), sin(t * 63.0 + 0.7), sin(t * 49.0)) * HIT_M * _hit
	return v * scale


## Left hand: 0 = on the wheel, 1 = on the gear knob (smooth reach, hold, return).
func shift_weight() -> float:
	if shift_t < 0.0:
		return 0.0
	var u: float = shift_t / SHIFT_S
	if u < 0.3:
		return smoothstep(0.0, 1.0, u / 0.3)
	if u < 0.65:
		return 1.0
	return 1.0 - smoothstep(0.0, 1.0, (u - 0.65) / 0.35)
