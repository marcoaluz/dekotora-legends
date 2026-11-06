class_name FreightClerk
extends Node3D
## T-323: the clerk inside the freight booth of the menu yard (Fretes). The "Homem" of docs/Modelos/Homem (Adobe Fuse
## character from Mixamo), dressed by script in a transport-company work jacket, trousers and cap
## (blender/scripts/lib/t323_clerk.py). Clips: idle (5 s loop, hands on the counter, breathes and looks around),
## greet (raises the hand and waves) and bow (o-jigi). When the camera comes to the booth he turns his head to it and
## waves; when the freight market opens he bows. Only visual (menu): nothing in the simulation or the network.

const GLB := "res://assets/people/clerk/clerk.glb"
const TEX := "res://assets/people/clerk/clerk_body.jpg"
const CLIPS: Array[String] = ["idle", "greet", "bow"]
const BLEND_S: float = 0.3
const LOOK_FADE_S: float = 0.6

var model: Node3D
var anim: AnimationPlayer
var skeleton: Skeleton3D
var look: ClerkLook
## Node the head turns to (the menu camera); null = looks ahead.
var watch: Node3D
var _look_goal: float = 0.0
var _greet_wait: float = -1.0


static func available() -> bool:
	return ResourceLoader.exists(GLB)


func _ready() -> void:
	name = "FreightClerk"
	model = (load(GLB) as PackedScene).instantiate() as Node3D
	add_child(model)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = load(TEX) as Texture2D
	mat.roughness = 0.82
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi
		m.material_override = mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sks: Array[Node] = model.find_children("*", "Skeleton3D", true, false)
	skeleton = sks[0] as Skeleton3D if not sks.is_empty() else null
	if skeleton != null:
		look = ClerkLook.new()
		look.name = "ClerkLook"
		skeleton.add_child(look)
	var found: Array[Node] = model.find_children("*", "AnimationPlayer", true, false)
	if not found.is_empty():
		anim = found[0] as AnimationPlayer
		anim.playback_default_blend_time = BLEND_S
		if anim.has_animation("idle"):
			anim.get_animation("idle").loop_mode = Animation.LOOP_LINEAR
			anim.play("idle")
			anim.seek(1.3, true)                   # not in step with a fresh scene


## The camera arrived at the booth: look at it and wave (after `delay` s, when the camera has settled).
func greet(delay: float = 0.9) -> void:
	_look_goal = 1.0
	_greet_wait = delay


## The freight market opened: a bow, still facing the camera.
func bow() -> void:
	_look_goal = 1.0
	_greet_wait = -1.0
	_play("bow")


## The camera left: back to his papers.
func dismiss() -> void:
	_look_goal = 0.0
	_greet_wait = -1.0


func _play(clip: String) -> void:
	if anim == null or not anim.has_animation(clip):
		return
	anim.play(clip, BLEND_S)
	anim.queue("idle")


func current_clip() -> String:
	return String(anim.current_animation) if anim != null else ""


func playing() -> bool:
	return anim != null and anim.is_playing()


func _process(delta: float) -> void:
	if _greet_wait >= 0.0:
		_greet_wait -= delta
		if _greet_wait < 0.0:
			_play("greet")
	if look != null:
		look.weight = move_toward(look.weight, _look_goal, delta / LOOK_FADE_S)
		if watch != null and is_instance_valid(watch):
			look.target = watch.global_position
		else:
			look.weight = 0.0


## Triangles of the model (tests / budget).
func triangles() -> int:
	var n: int = 0
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var m: Mesh = (mi as MeshInstance3D).mesh
		for s in m.get_surface_count():
			var arr: Array = m.surface_get_arrays(s)
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			n += idx.size() / 3 if idx.size() > 0 else (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	return n
