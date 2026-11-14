class_name GarageInterior
extends RefCounted
## T-391: garage view "ver por dentro" (CÂMERA > POR DENTRO, or tapping an interior slot): the camera goes INTO the cab
## of the garage truck, between the seats and a bit behind the driver, looking at the wheel, the instrument cluster, the
## console and the seat. It is the race's first-person cab (CockpitView: same layout, same interior parts, same light),
## built on the garage truck with the parts shown (installed or in preview) and without the driver's arms. Drag = turn
## the head; the day / night switch lights the dials. Leaving the view gives the truck back as it was (glass, inside).

const FOV: float = 72.0
const NEAR_M: float = 0.05
const YAW_MAX_DEG: float = 110.0
const PITCH_MIN_DEG: float = -55.0
const PITCH_MAX_DEG: float = 75.0           # up to the headliner (the CB radio hangs there)

var view: CockpitView
var active: bool = false
var yaw_deg: float = 0.0                  # 0 = looking at the driver's place (see aim())
var pitch_deg: float = 0.0
var _truck: TruckNode
var _key: String = ""
var _env: Environment
var _cam_saved: Array = []                # [fov, near]


## The cab of `truck` with the interior parts `fit` (InteriorParts.fit_of_defs of the shown loadout). Rebuilds only when
## the truck node or the parts changed.
func refresh(truck: TruckNode, fit: Dictionary, env: Environment, q: int) -> void:
	_env = env
	var key: String = "%d|%s|%d" % [truck.get_instance_id() if truck != null else 0, JSON.stringify(fit), q]
	if key == _key and view != null and is_instance_valid(view):
		return
	_drop_view()
	_key = key
	_truck = truck
	if truck == null or truck.model == null:
		return
	view = CockpitView.new()
	view.setup(truck, "", q, env, 2400.0, fit)
	view.set_driver_body(false)
	if active:
		view.set_active(true)


func _drop_view() -> void:
	if view != null and is_instance_valid(view):
		if view.active:
			view.set_active(false)
		view.queue_free()
	view = null
	_key = ""


func enter(cam: Camera3D) -> void:
	if not active and cam != null:
		_cam_saved = [cam.fov, cam.near]
	active = true
	yaw_deg = 0.0
	pitch_deg = 0.0
	if view != null:
		view.set_active(true)


func leave(cam: Camera3D) -> void:
	if active and cam != null and _cam_saved.size() == 2:
		cam.fov = float(_cam_saved[0])
		cam.near = float(_cam_saved[1])
	active = false
	if view != null and is_instance_valid(view) and view.active:
		view.set_active(false)


func free_all() -> void:
	_drop_view()


func turn(rel: Vector2) -> void:
	yaw_deg = clampf(yaw_deg - rel.x * 0.25, -YAW_MAX_DEG, YAW_MAX_DEG)
	pitch_deg = clampf(pitch_deg - rel.y * 0.2, PITCH_MIN_DEG, PITCH_MAX_DEG)


## Camera point and the point it looks at by default, in the truck MODEL space: between the seats, behind the driver's
## shoulder, looking at the wheel hub and the dials (they and the seat side fill the picture).
static func eye_and_aim(lay: Dictionary) -> Array:
	var eye: Vector3 = lay["eye"]
	var back: float = lay["back_z"]
	var cam := Vector3(eye.x * 0.18, eye.y + 0.04, minf(eye.z + 0.42, back - 0.10))
	var wc: Vector3 = lay["wheel_c"]
	var cc: Vector3 = lay["cluster_c"]
	var aim: Vector3 = wc.lerp(cc, 0.45) + Vector3(-0.05, -0.12, 0.0)
	return [cam, aim]


## Places the camera (call every frame while active). `night` = dash lights on.
func update(dt: float, cam: Camera3D, night: bool) -> void:
	if not active or view == null or not is_instance_valid(view) or cam == null:
		return
	view.update(dt, {"speed": 0.0, "rpm": 650.0, "gear": 0, "lights": night, "mirror": false, "sway": 0.0,
		"engine": 100.0, "progress": 0.0, "steer": 0.0})
	var ea: Array = eye_and_aim(view.lay)
	var model: Transform3D = _truck.model.global_transform
	var p: Vector3 = model * (ea[0] as Vector3)
	var a: Vector3 = model * (ea[1] as Vector3)
	var fwd: Vector3 = (a - p).normalized()
	var b := Basis.looking_at(fwd, model.basis.y.normalized())
	b = Basis(model.basis.y.normalized(), deg_to_rad(yaw_deg)) * b
	b = b * Basis(Vector3.RIGHT, deg_to_rad(pitch_deg))
	cam.global_transform = Transform3D(b.orthonormalized(), p)
	cam.fov = FOV
	cam.near = NEAR_M
