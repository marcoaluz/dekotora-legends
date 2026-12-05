class_name RaceReplay
extends Node
## T-611 (PROMPT 32 Parte 2, item 9; docs/CORRIDA_E_CHEFES.md 7 "Clipe do melhor momento"): the replay of the best
## moment of the race behind the result screen, switch corrida_cinematica (off = not attached, the race exactly as
## before). During the race it only RECORDS what was drawn (RaceReplayRecorder, 30 Hz, ring of the last 8 s; the best
## moment by RaceReplayMoment); on the result screen it plays the clip with the race's own 3D scene: the trucks and the
## traffic cars where they were, real slow motion (0.35x) around the moment, in a loop while the result is on screen.
## It never writes to the simulation (test_corrida_replay_t611: the same race bit by bit with and without it) and
## never delays CONTINUAR (it plays behind the panel; no skip button needed). The camera is the result screen's
## (front 3/4, low, the trucks on the left third, the panel side free), following the two trucks of the moment.
## Sound: the race's (engines idle, the result music); the replay is silent. Debug: --replay-shot=ABS.png
## [--replay-shot-at=S seconds of the clip, default = the moment] [--replay-shot-quit].

const SLOW: float = 0.35                   # replay speed at the moment
const SLOW_BEFORE_S: float = 0.8           # slow from this much before the moment ...
const SLOW_AFTER_S: float = 0.6            # ... to this much after it
const RAMP_S: float = 0.4                  # smooth way in and out of the slow part
const LOOP_GAP_S: float = 1.0              # frozen on the last frame before starting again
const CAM_DIST: float = 20.0               # m ahead of the trucks (RaceCinema.RESULT_DIST is 21)
const CAM_SIDE: float = 7.0
const CAM_UP: float = 3.2
const CAM_SHIFT: float = 6.5              # m to the screen-right of the trucks = trucks on the left quarter (16:9)
const CAM_FOV: float = 40.0
const PAIR_MAX_M: float = 60.0             # the other truck farther than this: the camera keeps to yours
const PAIR_RATE: float = 2.0               # per second, the camera taking in / leaving the other truck
const FIT_X: float = 0.42                  # no truck right of this fraction of the screen (the result panel side)
const FIT_MAX: float = 0.35                # rad, the most the camera turns to keep them there
const FIT_RATE: float = 6.0

var sim: RaceSim
var player: int = 0
var trucks: Array = []                     # the scene's TruckNodes
var traffic3d: Traffic3D
var rec: RaceReplayRecorder
var clip: RaceReplayClip
var playing: bool = false
var play_t: float = 0.0                    # seconds into the clip
var loops: int = 0
var _gap: float = 0.0
var _side: float = 1.0
var _pair_w: float = 0.0
var _yaw_fix: float = 0.0
var _fit_snap: bool = true
var _tag: Label
var _tag_box: Control
var _shot_path: String = ""
var _shot_at: float = -1.0
var _shot_quit: bool = false
var _shot_done: bool = false


## Null when the switch is off (nothing attached, nothing changes).
static func attach(scene: Node, sim_: RaceSim, player_: int, trucks_: Array, traffic_: Traffic3D) -> RaceReplay:
	if not EconomyFlags.is_on("corrida_cinematica") or sim_ == null:
		return null
	var r := RaceReplay.new()
	r.name = "RaceReplay"
	r.sim = sim_
	r.player = player_
	r.trucks = trucks_
	r.traffic3d = traffic_
	var cars: int = traffic_.car_count() if traffic_ != null and traffic_.traffic != null else 0
	r.rec = RaceReplayRecorder.new(mini(trucks_.size(), sim_.trucks.size()), cars)
	if OS.is_debug_build():
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--replay-shot="):
				r._shot_path = a.substr(14)
			elif a.begins_with("--replay-shot-at="):
				r._shot_at = float(a.substr(17))
			elif a == "--replay-shot-quit":
				r._shot_quit = true
	scene.add_child(r)
	return r


## Every frame after the trucks were drawn. `racing` = the race is running (not the intro, not the result).
func record(dt: float, racing: bool) -> void:
	if playing or not racing or not rec.tick(dt):
		return
	var cars: Array = traffic3d.nodes() if rec.n_cars > 0 else []
	var car_sims: Array = traffic3d.traffic.cars if rec.n_cars > 0 else []
	rec.write(trucks, sim.trucks, cars, car_sims)


## Every event of the race (offline after each tick; online from the server).
func on_event(e: Dictionary) -> void:
	if playing:
		return
	var m: Dictionary = RaceReplayMoment.score(e, sim, player)
	if float(m["score"]) > 0.0:
		rec.note(m)


## The result screen opened: start the replay behind it (false = nothing recorded).
func play(layer: CanvasLayer) -> bool:
	clip = rec.finish()
	var kb_ring: int = rec.bytes() / 1024
	print("REPLAY_T611 gravacao: %d quadros, media %.1f us, pico %d us por quadro gravado; anel %d KB, clipe %d KB" % [
			rec.count, rec.avg_us(), rec.cost_max_us, kb_ring, clip.bytes() / 1024 if clip != null else 0])
	if clip == null or clip.frames < 2:
		return false
	print("REPLAY_T611 momento=%s nota=%.0f outro=%d duracao=%.2f s foco=%.2f s" % [clip.kind, clip.score, clip.other,
			clip.duration(), clip.focus_t])
	playing = true
	play_t = 0.0
	_fit_snap = true
	_side = _pick_side()
	_pair_w = 1.0 if _pair_dist(clip.index_at(clip.focus_t)) < PAIR_MAX_M else 0.0
	if layer != null:
		_build_tag(layer)
	_apply(0.0, 0.0)
	return true


## Replay speed at clip time `t` (1 = real time, SLOW at the moment), smooth in and out.
static func rate_at(t: float, focus: float) -> float:
	var a: float = focus - SLOW_BEFORE_S
	var b: float = focus + SLOW_AFTER_S
	var w: float = 1.0
	if t < a:
		w = 1.0 - clampf((a - t) / RAMP_S, 0.0, 1.0)
	elif t > b:
		w = 1.0 - clampf((t - b) / RAMP_S, 0.0, 1.0)
	return lerpf(1.0, SLOW, smoothstep(0.0, 1.0, w))


## While playing: moves the clock and places the trucks and the cars (the scene skips its own placing). True = playing.
func drive(dt: float) -> bool:
	if not playing:
		return false
	var wdt: float = 0.0
	if _gap > 0.0:
		_gap -= dt
		if _gap <= 0.0:
			play_t = 0.0
			loops += 1
			_fit_snap = true
	else:
		var r: float = rate_at(play_t, clip.focus_t)
		wdt = dt * r
		play_t += wdt
		if play_t >= clip.duration():
			play_t = clip.duration()
			_gap = LOOP_GAP_S
	_apply(play_t, wdt)
	_update_tag()
	_maybe_shot()
	return true


func _apply(t: float, wdt: float) -> void:
	var i: int = clip.index_at(t)
	var u: float = clip.blend_at(i, t)
	for k in clip.n_trucks:
		var off: int = clip.truck_offset(k)
		var node: TruckNode = trucks[k] as TruckNode
		if node == null:
			continue
		node.transform = clip.pose(off, i, u)
		node.animate(clip.value(off, 7, i, u), wdt, clip.value(off, 8, i, u))
		node.set_signal(int(clip.value(off, 9, i, u, true)))
		node.set_brake(clip.value(off, 10, i, u, true) > 0.5, 1.0)
	for c in clip.n_cars:
		var off: int = clip.car_offset(c)
		traffic3d.pose_car(c, clip.pose(off, i, u), clip.value(off, 7, i, u))


## Track z of your truck in the replay (tunnel light follows the replay, not where the truck stopped).
func player_z() -> float:
	var i: int = clip.index_at(play_t)
	return clip.value(clip.truck_offset(player), 11, i, clip.blend_at(i, play_t))


## The camera while playing (true = done; the scene skips its own camera).
func camera(dt: float, cam: Camera3D) -> bool:
	if not playing:
		return false
	if not cam.is_inside_tree() or player >= clip.n_trucks:
		return true
	var me: Transform3D = (trucks[player] as Node3D).global_transform
	var fwd: Vector3 = -me.basis.z
	var right: Vector3 = me.basis.x
	var center: Vector3 = me.origin + fwd * 5.0 + Vector3.UP * 1.6
	var d: float = _pair_dist(clip.index_at(play_t))
	_pair_w = move_toward(_pair_w, 1.0 if d < PAIR_MAX_M else 0.0, PAIR_RATE * dt)
	var spread: float = 0.0
	var pts: Array[Vector3] = _truck_points(me)
	if _pair_w > 0.0 and d < 1e8:
		var o: Transform3D = (trucks[clip.other] as Node3D).global_transform
		var oc: Vector3 = o.origin - o.basis.z * 5.0 + Vector3.UP * 1.6
		center = center.lerp(oc, 0.5 * _pair_w)
		spread = minf(d, PAIR_MAX_M) * _pair_w
		if _pair_w > 0.5:
			pts.append_array(_truck_points(o))
	var pos: Vector3 = center + fwd * (CAM_DIST + spread * 0.8) + right * (_side * CAM_SIDE) + Vector3.UP * (CAM_UP + spread * 0.05)
	var look_dir: Vector3 = (center - pos).normalized()
	var screen_right: Vector3 = look_dir.cross(Vector3.UP).normalized()
	cam.global_position = pos
	cam.fov = CAM_FOV
	cam.look_at(center + screen_right * CAM_SHIFT * (1.0 + spread / 25.0), Vector3.UP)
	var fix: float = _fit_yaw(cam, pts)
	_yaw_fix = fix if _fit_snap else lerpf(_yaw_fix, fix, 1.0 - exp(-FIT_RATE * dt))
	_fit_snap = false
	if _yaw_fix > 0.0:
		cam.global_rotate(Vector3.UP, -_yaw_fix)       # turn right: the trucks move left, off the panel
	return true


## Nose, middle and tail of a truck (its node sits on the rear axle, front = -Z), 1.5 m up.
static func _truck_points(xf: Transform3D) -> Array[Vector3]:
	var f: Vector3 = -xf.basis.z
	var up: Vector3 = Vector3.UP * 1.5
	return [xf.origin + f * 9.5 + up, xf.origin + f * 4.0 + up, xf.origin - f * 3.0 + up]


## Radians to turn the camera right so that no point is right of FIT_X of the screen (0 = already fine).
static func _fit_yaw(cam: Camera3D, pts: Array[Vector3]) -> float:
	var size: Vector2 = cam.get_viewport().get_visible_rect().size
	if size.x <= 0.0 or size.y <= 0.0:
		return 0.0
	var focal: float = size.y * 0.5 / tan(deg_to_rad(cam.fov) * 0.5)   # fov is vertical (keep height)
	var worst: float = -INF
	for p in pts:
		if not cam.is_position_behind(p):
			worst = maxf(worst, cam.unproject_position(p).x)
	if worst == -INF:
		return 0.0
	var a: float = atan((worst - size.x * 0.5) / focal) - atan((size.x * FIT_X - size.x * 0.5) / focal)
	return clampf(a, 0.0, FIT_MAX)


## Distance (m) between your truck and the other truck of the moment at frame i (1e9 = no other truck).
func _pair_dist(i: int) -> float:
	if clip.other < 0 or clip.other >= clip.n_trucks or clip.other == player:
		return 1e9
	var a: Transform3D = clip.pose(clip.truck_offset(player), i, 0.0)
	var b: Transform3D = clip.pose(clip.truck_offset(clip.other), i, 0.0)
	return a.origin.distance_to(b.origin)


## Camera on your side of the other truck at the moment (the two trucks side by side, yours closer); +1 = right.
func _pick_side() -> float:
	if clip.other < 0 or clip.other >= clip.n_trucks or clip.other == player:
		return 1.0
	var i: int = clip.index_at(clip.focus_t)
	var a: Transform3D = clip.pose(clip.truck_offset(player), i, 0.0)
	var b: Transform3D = clip.pose(clip.truck_offset(clip.other), i, 0.0)
	var lat: float = (a.origin - b.origin).dot(a.basis.x)
	return -1.0 if lat < -0.5 else 1.0


func _build_tag(layer: CanvasLayer) -> void:
	var box := PanelContainer.new()
	box.name = "ReplayTag"
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(box)
	_tag = UiTheme.label(Tr.t("race.replay"), 16, UiTheme.GOLD)
	box.add_child(_tag)
	box.anchor_left = 0.0
	box.anchor_right = 0.0
	box.anchor_top = 1.0
	box.anchor_bottom = 1.0
	box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	box.offset_left = 16.0
	box.offset_bottom = -16.0
	box.offset_top = -16.0
	_tag_box = box


func _update_tag() -> void:
	if _tag == null:
		return
	var slow: bool = _gap <= 0.0 and rate_at(play_t, clip.focus_t) < 0.9
	var key: String = "race.replay_slow" if slow else "race.replay"
	var txt: String = Tr.t(key)
	if _tag.text != txt:
		_tag.text = txt


## Debug (--replay-shot=): saves the screen at the moment (or --replay-shot-at=) of the first pass.
func _maybe_shot() -> void:
	if _shot_path == "" or _shot_done or loops > 0:
		return
	var at: float = _shot_at if _shot_at >= 0.0 else clip.focus_t
	if play_t < at:
		return
	_shot_done = true
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	if img != null and not img.is_empty():
		img.save_png(_shot_path)
		print("REPLAY_T611 print: ", _shot_path, " t=%.2f s" % play_t)
	if _shot_quit:
		get_tree().quit()
