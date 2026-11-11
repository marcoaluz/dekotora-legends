extends Node3D
## T-363: test scene for Meshy characters. Loads one or more rigged .glb files side by side and plays every clip
## of each in turn, showing the clip name. Flags (after `--`):
##   --chars=res://a.glb,res://b.glb   models (default: the mechanic)
##   --clip-secs=3.0                   seconds per clip
##   --shots=ABS_DIR                   saves one PNG per clip (1.2 s into it) then quits
##   --shot-every=1.0                  several PNGs per clip, every N seconds
##   --snack=0|1                       snack bag in the left hand (default 1, mechanic only)
##   --snack-pos=x,y,z --snack-rot=x,y,z   offset of the bag in the hand bone space
##   --yaw=90                          turns the characters (side view)
##   --cam=x,y,z                       camera position (default 0,1.05,3.6; closer = bigger character)
##   --only=comer,walk                 only these clips
## Only visual; nothing in the simulation or network.

const DEFAULT_CHARS: String = "res://assets/characters/oyassan/oyassan.glb"
const SPACING: float = 1.6

var _models: Array[Node3D] = []
var _players: Array[AnimationPlayer] = []
var _clips: Array[String] = []
var _clip_i: int = -1
var _t: float = 0.0
var _clip_secs: float = 3.0
var _shot_dir: String = ""
var _shot_done: bool = false
var _shot_every: float = 0.0
var _next_shot: float = 1.2
var _shot_n: int = 0
var _label: Label
var _only: Array[String] = []
var _mount: BoneAttachment3D
var _axes_done: bool = false


func _arg(key: String, default: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--" + key + "="):
			return a.substr(key.length() + 3)
	return default


func _vec(key: String, default: Vector3) -> Vector3:
	var t: String = _arg(key, "")
	if t == "":
		return default
	var p: PackedStringArray = t.split(",")
	return Vector3(float(p[0]), float(p[1]), float(p[2]))


func _ready() -> void:
	_clip_secs = float(_arg("clip-secs", "3.0"))
	_shot_dir = _arg("shots", "")
	_shot_every = float(_arg("shot-every", "0"))
	var only_s: String = _arg("only", "")
	if only_s != "":
		for s in only_s.split(","):
			_only.append(s)
	_build_stage()
	var paths: PackedStringArray = _arg("chars", DEFAULT_CHARS).split(",")
	var n: int = paths.size()
	for i in n:
		var ps: PackedScene = load(paths[i]) as PackedScene
		if ps == null:
			push_error("character_test: cannot load " + paths[i])
			continue
		var m: Node3D = ps.instantiate() as Node3D
		m.position = Vector3((float(i) - float(n - 1) * 0.5) * SPACING, 0.0, 0.0)
		m.rotation_degrees.y = float(_arg("yaw", "0"))
		add_child(m)
		_models.append(m)
		if _arg("snack", "1") == "1" and paths[i].contains("oyassan"):
			var spec: Dictionary = CharacterProp.SNACK.duplicate()
			spec["pos"] = _vec("snack-pos", spec["pos"] as Vector3)
			spec["rot_deg"] = _vec("snack-rot", spec["rot_deg"] as Vector3)
			var mount: BoneAttachment3D = CharacterProp.attach(m, spec)
			_mount = mount
			if mount != null:
				var pr: Node3D = mount.get_node("Prop") as Node3D
				print("SNACK_MOUNT scale=%s pos=%s" % [mount.global_transform.basis.get_scale(), pr.global_position])
		var found: Array[Node] = m.find_children("*", "AnimationPlayer", true, false)
		if not found.is_empty():
			_players.append(found[0] as AnimationPlayer)
	_collect_clips()
	_report()
	_next_clip()


func _collect_clips() -> void:
	var seen: Dictionary = {}
	for p in _players:
		for c in p.get_animation_list():
			if not seen.has(c) and (_only.is_empty() or _only.has(String(c))):
				seen[c] = true
				_clips.append(String(c))


func _report() -> void:
	for i in _models.size():
		var tris: int = 0
		for mi in _models[i].find_children("*", "MeshInstance3D", true, false):
			var mesh: Mesh = (mi as MeshInstance3D).mesh
			if mesh == null:
				continue
			for s in mesh.get_surface_count():
				var arr: Array = mesh.surface_get_arrays(s)
				var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
				tris += idx.size() / 3
		var sk: Array[Node] = _models[i].find_children("*", "Skeleton3D", true, false)
		var bones: int = (sk[0] as Skeleton3D).get_bone_count() if not sk.is_empty() else 0
		var clips: PackedStringArray = _players[i].get_animation_list() if i < _players.size() else PackedStringArray()
		print("CHAR_TEST model=%d tris=%d bones=%d clips=%s" % [i, tris, bones, ",".join(clips)])


func _build_stage() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.10, 0.11, 0.14)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.58, 0.65)
	env.ambient_light_energy = 0.8
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40.0, -30.0, 0.0)
	sun.light_energy = 1.3
	add_child(sun)
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(12.0, 6.0)
	floor_mesh.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.22, 0.23, 0.26)
	floor_mesh.material_override = mat
	add_child(floor_mesh)
	var cam := Camera3D.new()
	var cp: Vector3 = _vec("cam", Vector3(0.0, 1.05, 3.6))
	cam.position = cp
	cam.rotation_degrees = Vector3(-4.0 if cp.z > 3.0 else 0.0, 0.0, 0.0)
	cam.fov = 40.0
	add_child(cam)
	var layer := CanvasLayer.new()
	add_child(layer)
	_label = Label.new()
	_label.position = Vector2(16.0, 12.0)
	_label.add_theme_font_size_override("font_size", 28)
	layer.add_child(_label)


func _next_clip() -> void:
	_clip_i += 1
	if _clip_i >= _clips.size():
		if _shot_dir != "":
			get_tree().quit()
			return
		_clip_i = 0
	var clip: String = _clips[_clip_i]
	for p in _players:
		if p.has_animation(clip):
			p.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
			p.play(clip)
	_label.text = "%s  (%d/%d)" % [clip, _clip_i + 1, _clips.size()]
	_t = 0.0
	_shot_done = false
	_next_shot = 1.2
	_shot_n = 0


func _process(dt: float) -> void:
	_t += dt
	if _mount != null and not _axes_done and _t > 0.3:
		_axes_done = true
		var sk: Skeleton3D = _mount.get_parent() as Skeleton3D
		var gp: Transform3D = sk.global_transform * sk.get_bone_global_pose(sk.find_bone(_mount.bone_name))
		print("HAND_AXES clip=%s pos=%s x=%s y=%s z=%s" % [_clips[_clip_i], gp.origin, gp.basis.x.normalized(), gp.basis.y.normalized(), gp.basis.z.normalized()])
	if _shot_dir != "" and not _shot_done and _t >= _next_shot:
		_save_shot()
		_shot_n += 1
		if _shot_every > 0.0:
			_next_shot += _shot_every
		else:
			_shot_done = true
	if _t >= _clip_secs:
		_next_clip()


func _save_shot() -> void:
	var img: Image = get_viewport().get_texture().get_image()
	if img == null:
		return
	DirAccess.make_dir_recursive_absolute(_shot_dir)
	img.save_png("%s/%02d_%s_%02d.png" % [_shot_dir, _clip_i, _clips[_clip_i], _shot_n])
