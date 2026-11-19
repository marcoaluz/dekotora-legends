class_name MenuStopLife
extends Node3D
## T-300: what moves in the truck-stop yard behind the menu (visual and sound only, nothing of the race simulation):
## fine rain around the camera, steam from a drain and the store vent, moths around the lamps, the idling exhaust of
## the player's truck, cars on the expressway, a train now and then, flickering neon and blinking aviation lights.
## The amount follows the graphics quality (q 0 Baixa .. 3 Ultra; the phone starts at Media = 1).

const CAR_SPEED: Array[float] = [24.0, -21.0]          # m/s per lane (+X and -X)
const LANE_Z: Array[float] = [45.5, 50.5]
const SPAN: float = 340.0
const TRAIN_SPEED: float = 24.0
const TRAIN_GAP: Vector2 = Vector2(22.0, 38.0)          # s between trains
const RAIN_SOUND := "amb_rain_loop"

var q: int = 1
var cam: Camera3D
var rain: CPUParticles3D
var exhaust: CPUParticles3D
var steams: Array[CPUParticles3D] = []
var insects: Array[CPUParticles3D] = []
var _car_mm: Array = []
var _car_x: PackedFloat32Array = PackedFloat32Array()
var _train: Node3D
var _train_x: float = -1e9
var _train_wait: float = 6.0
var _train_dir: float = 1.0
var _rng := RandomNumberGenerator.new()
var _flicker: Array[Dictionary] = []                    # {node, base: Color, prog: Array[Vector2], cycle}
var _beacons: Array[MeshInstance3D] = []
var _t: float = 0.0
var _sound: AudioStreamPlayer


## Particle counts per quality (tests read these).
static func rain_amount(quality: int) -> int:
	return [0, 140, 320, 650][clampi(quality, 0, 3)]


static func insects_per_lamp(quality: int) -> int:
	return [0, 10, 18, 30][clampi(quality, 0, 3)]


static func cars_count(quality: int) -> int:
	return [4, 8, 12, 16][clampi(quality, 0, 3)]


func setup(quality: int, camera: Camera3D, tod: TimeOfDay) -> void:
	name = "MenuStopLife"
	q = quality
	cam = camera
	_rng.seed = 300
	if rain_amount(q) > 0:
		rain = _rain(rain_amount(q))
		add_child(rain)
	var bus: Node = get_node_or_null("/root/AudioBus")
	if bus != null and RaceAudio.has_sound(RAIN_SOUND):
		_sound = AudioStreamPlayer.new()
		_sound.stream = bus.call("stream", RAIN_SOUND)
		_sound.bus = AudioMixDef.ambient_bus()        # T-463: Ambient bus (under the effects, EQ)
		_sound.volume_db = -20.0
		add_child(_sound)
		if _sound.stream != null:
			_sound.play()
	if q >= 1:
		for p in [Vector3(-3.8, 0.05, 2.5), Vector3(-16.0, 4.6, -3.0)]:   # drain grate, store vent
			var s: CPUParticles3D = LifeEmitters._make("steam", tod)
			s.position = p
			if q == 1:
				s.amount = 8
			add_child(s)
			steams.append(s)


## Moths around each lamp head (none on Baixa).
func add_insects(heads: Array[Vector3], tod: TimeOfDay) -> void:
	var n: int = insects_per_lamp(q)
	if n <= 0:
		return
	for hp in heads:
		var p: CPUParticles3D = LifeEmitters._make("insects", tod)
		p.amount = n
		p.emission_sphere_radius = 0.6
		p.position = hp + Vector3(0, -0.35, 0)
		add_child(p)
		insects.append(p)


## Idling exhaust of the player's truck: small grey-blue puffs at `local_pos` of the truck (follows it).
func add_exhaust(truck: Node3D, local_pos: Vector3, upward: bool) -> void:
	if q <= 0:
		return
	var p := CPUParticles3D.new()
	p.name = "IdleExhaust"
	p.local_coords = false
	var quad := QuadMesh.new()
	quad.size = Vector2(1, 1)
	quad.material = RainFx._soft_mat(Color(1, 1, 1, 1))
	p.mesh = quad
	p.amount = 18 if q >= 2 else 10
	p.lifetime = 2.2
	p.preprocess = 2.2
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.05
	p.direction = Vector3.UP if upward else Vector3(0.6, -0.2, 0.2)
	p.spread = 14.0
	p.initial_velocity_min = 0.9
	p.initial_velocity_max = 1.4
	p.gravity = Vector3(0.18, 0.35, 0.25)
	p.damping_min = 0.4
	p.damping_max = 0.7
	p.scale_amount_min = 0.22
	p.scale_amount_max = 0.32
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 0.4))
	curve.add_point(Vector2(1.0, 3.2))
	p.scale_amount_curve = curve
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.55, 0.58, 0.66, 0.42))
	ramp.set_color(1, Color(0.4, 0.43, 0.5, 0.0))
	p.color_ramp = ramp
	p.position = local_pos
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	truck.add_child(p)
	exhaust = p


func set_cars(mms: Array) -> void:
	_car_mm = mms
	var n: int = (mms[0] as MultiMesh).instance_count if not mms.is_empty() else 0
	_car_x.resize(n)
	for i in n:
		_car_x[i] = _rng.randf_range(-SPAN * 0.5, SPAN * 0.5)


func set_train(train: Node3D) -> void:
	_train = train


## Neon that flickers: `prog` = list of (start, end) seconds in the `cycle` where it dips.
func add_flicker(node: Node3D, prog: Array, cycle: float) -> void:
	var base: Color = (node as Label3D).modulate if node is Label3D else Color.WHITE
	_flicker.append({"node": node, "base": base, "prog": prog, "cycle": cycle})


func set_beacons(b: Array[MeshInstance3D]) -> void:
	_beacons = b


func _process(delta: float) -> void:
	_t += delta
	if rain != null and cam != null:                       # the rain box stays around the camera
		var f: Vector3 = -cam.global_transform.basis.z
		rain.global_position = cam.global_position + Vector3(f.x, 0.0, f.z).normalized() * 7.0 + Vector3(0, 9.0, 0)
	_move_cars(delta)
	_move_train(delta)
	for fl in _flicker:
		var c: float = fmod(_t, float(fl["cycle"]))
		var lit: float = 1.0
		for d in fl["prog"]:
			if c >= (d as Vector2).x and c < (d as Vector2).y:
				lit = 0.12
		var n: Node3D = fl["node"]
		if n is Label3D:
			(n as Label3D).modulate = (fl["base"] as Color) * lit if lit < 1.0 else fl["base"]
	var on: bool = fmod(_t, 1.6) < 0.8
	for b in _beacons:
		b.visible = on


func _move_cars(delta: float) -> void:
	if _car_mm.is_empty():
		return
	var n: int = _car_x.size()
	for i in n:
		var lane: int = i % 2
		var v: float = CAR_SPEED[lane] * (0.85 + 0.3 * fmod(float(i) * 0.37, 1.0))
		var x: float = _car_x[i] + v * delta
		if x > SPAN * 0.5:
			x -= SPAN
		elif x < -SPAN * 0.5:
			x += SPAN
		_car_x[i] = x
		var dirx: float = signf(v)
		var z: float = LANE_Z[lane]
		var basis := Basis(Vector3.UP, PI * 0.5)
		(_car_mm[0] as MultiMesh).set_instance_transform(i, Transform3D(basis, Vector3(x, 8.75, z)))
		(_car_mm[1] as MultiMesh).set_instance_transform(i, Transform3D(Basis(), Vector3(x + dirx * 2.15, 8.7, z)))
		(_car_mm[2] as MultiMesh).set_instance_transform(i, Transform3D(Basis(), Vector3(x - dirx * 2.15, 8.75, z)))


func _move_train(delta: float) -> void:
	if _train == null or q <= 0:
		return
	if not _train.visible:
		_train_wait -= delta
		if _train_wait <= 0.0:
			_train_dir = 1.0 if _rng.randf() < 0.5 else -1.0
			_train_x = -SPAN * 0.5 - 30.0 if _train_dir > 0.0 else SPAN * 0.5 + 130.0
			_train.scale.x = _train_dir
			_train.visible = true
		return
	_train_x += TRAIN_SPEED * _train_dir * delta
	_train.position.x = _train_x
	if (_train_dir > 0.0 and _train_x > SPAN * 0.5 + 130.0) or (_train_dir < 0.0 and _train_x < -SPAN * 0.5 - 30.0):
		_train.visible = false
		_train_wait = _rng.randf_range(TRAIN_GAP.x, TRAIN_GAP.y)


## Train on screen right now (tests / screenshots).
func train_running() -> bool:
	return _train != null and _train.visible


## Sends the train now (screenshots: `--menu-train`).
func send_train() -> void:
	_train_wait = 0.0


static func _rain(amount: int) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = "MenuRain"
	p.local_coords = false
	var quad := QuadMesh.new()
	quad.size = Vector2(0.014, 0.5)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	m.albedo_color = Color(0.75, 0.82, 0.95, 0.32)
	quad.material = m
	p.mesh = quad
	p.amount = amount
	p.lifetime = 0.9
	p.preprocess = 0.9
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(14.0, 0.5, 14.0)
	p.direction = Vector3(0.08, -1.0, 0.04)
	p.spread = 2.0
	p.initial_velocity_min = 11.0
	p.initial_velocity_max = 13.0
	p.gravity = Vector3(0, -4.0, 0)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_aabb = AABB(Vector3(-16, -14, -16), Vector3(32, 16, 32))
	return p
