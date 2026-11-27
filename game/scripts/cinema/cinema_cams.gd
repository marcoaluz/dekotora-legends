extends RefCounted
## T-515: cameras of the cinema mode. Kinds ("cam" of each segment in the shot JSON):
##   chase      the game's own chase camera (the one the player sees)
##   cockpit    inside the cab (T-325), the game's own
##   side_low, front_low, tele_rear, crane, rival, overtake   the T-198 cinema shots (RaceCamDirector.pose), with the
##              segment's progress driving the slow move; "side": 1 (right) / -1 (left)
##   drone      high and behind, following (sees the road and the traffic)
##   orbit      one slow lap around the truck (T-198 orbit)
##   roadside   fixed on the side of the road: the truck passes by ("ahead" m in front of the truck when the segment
##              starts, "side", "h")
##   hero       low in front of the truck, close, slowly moving out (face of the dekotora)
## "blend": seconds of smooth move from the previous camera (0 = cut). "fov" overrides the field of view.
## Poses are built in track coordinates (z, lateral m, height) and clamped by RaceCamRig (barriers, tunnels, toll).

var owner_cine: RefCounted                 # race_cinema.gd
var _dir := RaceCamDirector.new()
var _seg: int = -1
var _seg_t: float = 0.0
var _fixed: Vector3 = Vector3(NAN, 0.0, 0.0)        # roadside anchor (track coords)
var _blend_from: Array = []                # [pos, look, fov] world, when a blend started
var _blend_t: float = 0.0
var _blend_len: float = 0.0
var _last: Array = []                      # last cinema pose [pos, look, fov] (world)


func _init(cine: RefCounted) -> void:
	owner_cine = cine


func apply(dt: float, cam: Camera3D) -> bool:
	var race: Node = owner_cine.get("race")
	var shot: CinemaShot = owner_cine.get("shot")
	var t: float = float(owner_cine.call("race_time"))
	var seg: Dictionary = shot.camera_at(t)
	var cockpit: Node = race.get("_cockpit") as Node
	var kind: String = String(seg.get("cam", "chase"))
	if cockpit != null:
		var want_in: bool = kind == "cockpit"
		if bool(cockpit.get("wanted")) != want_in:
			cockpit.set("wanted", want_in)
	if seg.is_empty() or kind in ["chase", "cockpit"]:
		var i: int = int(seg.get("index", -1))
		if i != _seg and not _last.is_empty() and float(seg.get("blend", 0.0)) <= 0.0:
			race.call("_snap_camera")              # a cut back to the chase camera (no slide from the last cinema pose)
		_seg = i
		_last = []
		return false
	var idx: int = int(seg["index"])
	if idx != _seg:
		_seg = idx
		_seg_t = 0.0
		_blend_len = float(seg.get("blend", 0.0))
		_blend_t = 0.0
		_blend_from = _last if not _last.is_empty() else [cam.global_position, cam.global_position - cam.global_basis.z * 10.0, cam.fov]
		_fixed = Vector3(NAN, 0.0, 0.0)
	else:
		_seg_t += dt
	var me: Vector3 = _me(race)
	var rival: Vector3 = race.call("_cam_rival")
	var rig: RaceCamRig = (race.get("_camv") as Object).get("rig") as RaceCamRig
	var p: Array = _pose(kind, seg, me, rival, rig)
	var pos: Vector3 = rig.to_world(rig.clamp_point(p[0], me))
	var look: Vector3 = rig.to_world(p[1])
	var fov: float = float(seg.get("fov", p[2]))
	if _blend_len > 0.0 and _blend_t < _blend_len and not _blend_from.is_empty():
		_blend_t += dt
		var k: float = smoothstep(0.0, 1.0, clampf(_blend_t / _blend_len, 0.0, 1.0))
		pos = (_blend_from[0] as Vector3).lerp(pos, k)
		look = (_blend_from[1] as Vector3).lerp(look, k)
		fov = lerpf(float(_blend_from[2]), fov, k)
	cam.global_position = pos
	cam.look_at(look, Vector3.UP)
	cam.fov = fov
	_last = [pos, look, fov]
	return true


## Player truck in track coordinates: Vector3(z of the rear, lateral m, length), the drawn (interpolated) position.
func _me(race: Node) -> Vector3:
	var sim: RaceSim = race.get("sim")
	var pl: int = int(race.get("player"))
	var tr: TruckSim = sim.trucks[pl]
	var drawn: Array = race.get("_drawn")
	var d: Vector2 = drawn[pl] if drawn.size() > pl else Vector2(tr.z, tr.x)
	return Vector3(d.x, d.y * Track.ROAD_HALF_WIDTH_M, tr.length)


func _pose(kind: String, seg: Dictionary, me: Vector3, rival: Vector3, rig: RaceCamRig) -> Array:
	var u: float = float(seg.get("u", 0.0))
	var side: float = float(seg.get("side", 1.0))
	var mid: float = me.x + me.z * 0.5
	var e: float = smoothstep(0.0, 1.0, u)
	match kind:
		"drone":
			var back: float = float(seg.get("back", 26.0))
			var h: float = float(seg.get("h", 16.0))
			return [Vector3(mid - lerpf(back, back * 0.8, e), me.y + side * lerpf(9.0, 5.0, e), h),
					Vector3(mid + 18.0, me.y * 0.6, 0.5), 50.0]
		"orbit":
			return rig.orbit_local(_seg_t * float(seg.get("speed", 1.0)), me)
		"roadside":
			if is_nan(_fixed.x):
				_fixed = Vector3(mid + float(seg.get("ahead", 70.0)), side * float(seg.get("off", 11.0)), float(seg.get("h", 1.3)))
			return [_fixed, Vector3(mid, me.y, 2.0), float(seg.get("fov", 34.0))]
		"hero":
			return [Vector3(me.x + me.z + lerpf(7.5, 13.0, e), me.y + side * lerpf(2.6, 4.2, e), lerpf(0.9, 1.6, e)),
					Vector3(mid + me.z * 0.25, me.y, 2.4), 48.0]
	_dir.side = side
	return _dir.pose(kind, u, me, rival, 0.0)
