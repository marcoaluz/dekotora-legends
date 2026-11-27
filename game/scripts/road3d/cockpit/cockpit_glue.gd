class_name CockpitGlue
extends Node
## T-325: glue between the race scene and the first-person cab (presentation only, local; never online state).
## F key / D-pad up / the steering-wheel icon next to the camera icon / the touch wheel button above CAMERA (T-514) =
## inside the cab on/off (remembered in
## Settings.cockpit_view; `--cockpit` / `--no-cockpit` force it for screenshots without saving). C inside the cab
## goes back to the outside camera. The cab is only used while the race camera is in charge: the duel opening, the
## start / finish / result cuts, the demo cameras and the free camera keep their own shots (RaceScene3D calls
## `apply` only in the chase branch). Engine sound goes through the "EngineCab" bus while inside.

signal changed(inside: bool)
signal toggled(wanted: bool)               # T-514: the player switched (F / wheel icon / touch wheel / hold CAMERA)

var view: CockpitView
var wanted: bool = false                   # the player's choice
var used: bool = false                     # the cab camera placed the camera this frame
var button: RaceCamButton
var _save: bool = true
var _used_now: bool = false
var _args: Array = []
var pitch_add_deg: float = 0.0             # see CockpitView.pitch_add_deg (touch layout)


static func forced_from_args(args: PackedStringArray) -> int:
	if "--cockpit" in args:
		return 1
	if "--no-cockpit" in args:
		return 0
	return -1


## `fit` = T-391 interior parts installed in the player's cab (InteriorParts.fit_of). The inside camera stays an OPTION:
## it starts only if the player chose it (Settings.cockpit_view, false by default) or a debug flag forces it.
func setup(truck: TruckNode, interior: String, q: int, env: Environment, redline: float, cam_button: RaceCamButton,
		fit: Dictionary = {}) -> void:
	name = "CockpitGlue"
	wanted = Settings.cockpit_view
	var f: int = forced_from_args(OS.get_cmdline_user_args())
	if f >= 0:
		wanted = f == 1
		_save = false
	_args = [truck, interior, q, env, redline, fit]
	if wanted or DisplayServer.get_name() != "headless":
		ensure_view()                                # built while loading (no hitch on the first F); headless = on demand
	button = cam_button
	if button != null:
		button.cockpit_icon = true
		button.set_cockpit(wanted)
		button.cockpit_pressed.connect(toggle)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cockpit_view"):
		toggle()
		get_viewport().set_input_as_handled()


func toggle() -> void:
	wanted = not wanted
	if button != null:
		button.set_cockpit(wanted)
		button.show_name(Tr.t("cam.cockpit" if wanted else "cam.outside"))
	toggled.emit(wanted)
	if _save:
		Settings.cockpit_view = wanted
		Settings.save_settings()


## Builds the cab the first time it is needed (headless test runs and races that never go inside skip it).
func ensure_view() -> CockpitView:
	if view == null and not _args.is_empty():
		view = CockpitView.new()
		view.setup(_args[0], _args[1], _args[2], _args[3], _args[4], _args[5])
		view.pitch_add_deg = pitch_add_deg
	return view


func set_pitch_add(deg: float) -> void:
	for a in OS.get_cmdline_user_args():                 # T-348 prints: --cockpit-pitch=N adds N degrees (debug)
		if a.begins_with("--cockpit-pitch="):
			deg += float(a.substr(16))
	pitch_add_deg = deg
	if view != null:
		view.pitch_add_deg = deg


func begin_frame() -> void:
	_used_now = false


## Places `cam` in the driver's eye and updates the cab. `state` = RaceScene3D._cockpit_state().
func apply(dt: float, cam: Camera3D, state: Dictionary) -> void:
	_used_now = true
	if ensure_view() == null:
		return
	if not view.active:
		view.set_active(true)
		used = true
		changed.emit(true)
	view.update(dt, state)
	var rpm01: float = clampf(float(state.get("rpm", 700.0)) / maxf(view.redline, 1.0), 0.0, 1.0)
	cam.global_transform = view.camera_xf(float(state.get("speed", 0.0)), rpm01)
	var vs: Vector2 = cam.get_viewport().get_visible_rect().size if cam.is_inside_tree() else Vector2(16, 9)
	cam.fov = CockpitView.fov_for(vs.x / maxf(vs.y, 1.0)) + float(state.get("fov_extra", 0.0))
	cam.near = CockpitView.NEAR_M


## Hides the cab when another camera took over this frame (cuts, intro, look-back pose is fine: still inside).
func end_frame(cam: Camera3D, chase_near: float) -> void:
	if view != null and view.active and not _used_now:
		view.set_active(false)
		used = false
		cam.near = chase_near
		changed.emit(false)
