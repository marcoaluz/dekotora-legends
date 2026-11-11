class_name GarageMechanic
extends MechanicActor
## T-368: Oyassan inside the garage. He walks on an ellipse around the truck (about 4 m from its sides and 2 m from its ends,
## inside what the camera shows between the side panels), stops now and then to eat or think, looks at the truck, and reacts
## (gesture + talk) when the player changes a part. The camera is free (the player orbits the truck), so he never stays
## between the camera and the truck: if the camera comes round to his side of the path he walks away from that arc (or, with
## "Reduce interface effects" on / the lowest quality, where he does not walk, he disappears while the camera is there).
## `speak()` is called by the talk box while a line is shown: he stops, faces the camera (or the truck, for lines about
## the truck) and talks, with a gesture first when the line has one. Only visual: nothing in the simulation or network.

const RING_A: float = 4.5                  # m, half width of the walking ellipse (x); the truck is 2.5 m wide, the panels hide beyond ~6 m
const RING_B_BASE: float = 8.9             # m, half length (z) for the base truck (~11.8 m long, centre z -5.9); grows with the model
const TRUCK_MID_Z: float = -5.9            # z of the middle of the base truck
const WALK_SPEED: float = 1.15             # m/s
const FORBID_DEG: float = 40.0             # half width of the arc facing the camera where he does not stand
const SAFE_EXTRA_DEG: float = 14.0         # how far past the arc he walks when sent away
const TURN_RATE: float = 6.0
const MIN_JUMP_DEG: float = 50.0

var center: Vector3 = Vector3(0.0, 0.0, TRUCK_MID_Z)
var ring_b: float = RING_B_BASE
var _len_delta: float = 0.0
var camera: Camera3D
var truck: Node3D
## Reduced mode: "Reduce interface effects" on or the lowest quality: no walking.
var reduced: bool = false
var theta: float = deg_to_rad(-55.0)      # parameter on the ellipse: position = centre + (sin * A, 0, cos * B)
var _goal: float = NAN
var _dir: float = 1.0
var _speaking: bool = false
var _speak_t: float = 0.0
var _act_t: float = 3.0
var _rng := RandomNumberGenerator.new()
var _yaw: float = 0.0
var _dbg_t: float = 0.0
var _dbg: bool = false


func _ready() -> void:
	super._ready()
	name = "GarageMechanic"
	_rng.seed = 368
	var lamp := OmniLight3D.new()                   # the hall is dark away from the truck: a soft warm light follows him (no shadow)
	lamp.name = "MechanicLight"
	lamp.position = Vector3(0.0, 2.3, 0.7)
	lamp.omni_range = 4.8
	lamp.light_energy = 1.1
	lamp.light_color = Color(1.0, 0.92, 0.8)
	lamp.shadow_enabled = false
	add_child(lamp)
	var st: Node = get_node_or_null("/root/Settings")
	reduced = KitPalette.reduced_fx() or (st != null and int(st.get("quality")) <= 0)
	theta = deg_to_rad(-55.0)
	_place()
	rotation.y = _yaw
	look_goal = 1.0
	_dbg = OS.get_cmdline_user_args().has("--mech-debug")


## The model is `delta` m longer (+) or shorter (-) than the base truck: the path (its middle and length) follows.
func set_length_delta(delta: float) -> void:
	if is_equal_approx(delta, _len_delta):
		return
	_len_delta = delta
	center.z = TRUCK_MID_Z - delta * 0.5
	ring_b = RING_B_BASE + delta * 0.5


static func angle_diff(a: float, b: float) -> float:
	return wrapf(a - b, -PI, PI)


func ring_point(th: float) -> Vector3:
	return center + Vector3(sin(th) * RING_A, 0.0, cos(th) * ring_b)


## Metres walked per radian of the parameter at `th` (the ellipse is not a circle).
func ring_speed(th: float) -> float:
	return sqrt(pow(RING_A * cos(th), 2.0) + pow(ring_b * sin(th), 2.0))


func camera_theta() -> float:
	if camera == null:
		return PI
	var o: Vector3 = camera.global_position - center
	return atan2(o.x / RING_A, o.z / ring_b)


## True when the ring point at `th` is on the camera's side (between the camera and the truck).
func in_forbidden(th: float) -> bool:
	return absf(angle_diff(th, camera_theta())) < deg_to_rad(FORBID_DEG)


func is_walking() -> bool:
	return state == "walk"


func is_speaking() -> bool:
	return _speaking


## Angle left to walk from `from_th` to `to_th` going in direction `dir` (+1 / -1), 0 .. TAU.
static func remaining(from_th: float, to_th: float, dir: float) -> float:
	return fposmod((to_th - from_th) * dir, TAU)


## Walks to `th` (rad) along the ring, by the way that does not cross the camera's arc; false if he does not walk now.
func walk_to(th: float) -> bool:
	if reduced or _speaking:
		return false
	_goal = th
	_dir = 1.0 if angle_diff(th, theta) >= 0.0 else -1.0
	var cam: float = camera_theta()
	if not in_forbidden(theta) and remaining(theta, cam, _dir) < remaining(theta, th, _dir):
		_dir = -_dir                                    # the short way passes the camera's arc: go round
	play("walk")
	return true


## The line `duration` s long starts: he stops, turns and talks (after `gesture`, when there is one).
func speak(duration: float, gesture: String = "", about_truck: bool = false) -> void:
	_speaking = true
	_speak_t = duration
	_goal = NAN
	watch = truck if about_truck and truck != null else camera
	look_goal = 1.0
	if gesture != "":
		play(gesture, "talk", minf(2.4, duration))
	else:
		play("talk")


func stop_speaking() -> void:
	if _speaking:
		_speaking = false
		watch = truck
		play("idle")
		_act_t = 2.0


## He faces the truck, then the player's change is shown: a short gesture without a line (no talk box).
func react(gesture: String) -> void:
	if _speaking:
		return
	_goal = NAN
	watch = truck
	play(gesture, "idle", 2.4)
	_act_t = 3.5


func _next_activity() -> void:
	var r: float = _rng.randf()
	if reduced:
		if r < 0.5:
			play("eat", "eat", 8.0)
			_act_t = 8.5
		else:
			play("idle")
			_act_t = _rng.randf_range(3.0, 6.0)
		return
	if r < 0.40:
		var th: float = theta + deg_to_rad(_rng.randf_range(MIN_JUMP_DEG, 150.0)) * (1.0 if _rng.randf() < 0.5 else -1.0)
		if in_forbidden(th):
			th = camera_theta() + deg_to_rad(FORBID_DEG + SAFE_EXTRA_DEG) * (1.0 if angle_diff(th, camera_theta()) >= 0.0 else -1.0)
		walk_to(th)
	elif r < 0.65:
		play("eat", "eat", 8.0)
		_act_t = 8.5
	elif r < 0.85:
		play("idle")
		_act_t = _rng.randf_range(3.0, 6.0)
	else:
		play("think", "idle", 3.5)
		_act_t = 4.0


func _place() -> void:
	var p: Vector3 = ring_point(theta)
	position = p
	var to_c: Vector3 = center - p
	if _speaking and camera != null:
		var to_cam: Vector3 = camera.global_position - p
		_yaw = atan2(to_cam.x, to_cam.z)
	elif not is_nan(_goal):
		var t: Vector3 = Vector3(cos(theta) * RING_A, 0.0, -sin(theta) * ring_b).normalized() * _dir
		_yaw = atan2(t.x, t.z)
	else:
		_yaw = atan2(to_c.x, to_c.z)


func _process(delta: float) -> void:
	super._process(delta)
	# the camera came round to his side of the ring: walk away (or vanish while there, in reduced mode)
	var forbidden: bool = in_forbidden(theta)
	if reduced:
		visible = not forbidden
	else:
		visible = true
		if forbidden and not _speaking and (not is_walking() or is_nan(_goal) or in_forbidden(_goal)):
			var side: float = 1.0 if angle_diff(theta, camera_theta()) >= 0.0 else -1.0
			walk_to(camera_theta() + side * deg_to_rad(FORBID_DEG + SAFE_EXTRA_DEG))
	if _speaking:
		_speak_t -= delta
		if _speak_t <= 0.0:
			stop_speaking()
	elif not is_nan(_goal):
		var step: float = WALK_SPEED / ring_speed(theta) * delta
		if remaining(theta, _goal, _dir) <= step:
			theta = _goal
			_goal = NAN
			play("idle")
			_act_t = _rng.randf_range(2.0, 4.0)
		else:
			theta += _dir * step
	else:
		_act_t -= delta
		if _act_t <= 0.0:
			_next_activity()
	_place()
	rotation.y = lerp_angle(rotation.y, _yaw, 1.0 - exp(-TURN_RATE * delta))
	if _dbg:
		_dbg_t += delta
		if _dbg_t >= 1.0:
			_dbg_t = 0.0
			var on: bool = camera != null and not camera.is_position_behind(global_position + Vector3(0, 1, 0)) and camera.get_viewport().get_visible_rect().has_point(camera.unproject_position(global_position + Vector3(0, 1, 0)))
			print("MECH th=%.0f pos=%s state=%s clip=%s vis=%s forbidden=%s onscreen=%s" % [rad_to_deg(theta), position.snapped(Vector3(0.1, 0.1, 0.1)), state, current_clip(), visible, in_forbidden(theta), on])
