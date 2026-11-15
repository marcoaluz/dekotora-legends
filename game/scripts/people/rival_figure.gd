class_name RivalFigure
extends Node3D
## T-301: a rival driver in 3D (the Marco's Meshy model "Japanese Trucker Rival", rigged/animated in Mixamo; licence
## confirmed by him) standing next to his truck when it is presented (duel opening). Plays the idle clip (arms crossed,
## breathing) in a loop; a soft cyan rim light and a warm key make him read in the black studio like the trucks.
## Only visual: nothing in the simulation or the network. Model: blender/scripts/build_t301_rival1.py.

const MODELS: Dictionary = {"rival1": "res://assets/people/rival1/rival1.glb"}
## T-420: the faces of Daigo (rival1) are the new concept images (chefe1*.png, Meshy); the 3D model is only for the duel.
const PORTRAITS: Dictionary = {"rival1": "res://assets/ui/portraits/chefe1.png"}
const IDLE: String = "idle"
## T-313: 3 expressions of the portrait (dialogue box of the Campaign), rendered from the same 3D model with the head
## posed and lit for each mood (blender/scripts/build_t313_boss_portraits.py). Missing file = the normal portrait.
const EXPRESSIONS: Dictionary = {"rival1": {"taunt": "res://assets/ui/portraits/chefe1_win.png",
	"angry": "res://assets/ui/portraits/chefe1_angry.png", "confident": "res://assets/ui/portraits/chefe1.png",
	"talk": "res://assets/ui/portraits/chefe1_talk.png", "win": "res://assets/ui/portraits/chefe1_win.png",
	"lose": "res://assets/ui/portraits/chefe1_lose.png"}}
const EXPRESSION_IDS: Array[String] = ["taunt", "angry", "confident"]
## T-316: the lit cigarette between the lips (LitCigarette), held by a BoneAttachment3D on the head bone so it follows
## the idle. `pos` = filter end in head-bone space (x = his left, y = up, z = forward, metres of the model before the
## figure scale; lips at y 0.02, their front at z ~0.105, corners at x ~0.022); `dir` = where it points (out of the mouth,
## to his left and drooping). Same numbers in blender/scripts/lib/t316_cigarette.py (the portraits).
const CIGARETTE: Dictionary = {"rival1": {"bone": "mixamorig_Head", "pos": Vector3(0.012, 0.02, 0.097),
	"dir": Vector3(0.4, -0.22, 0.89)}}

@export var figure_id: String = "rival1"
var anim: AnimationPlayer
var model: Node3D
@export var with_lights: bool = true
## Graphics quality for the props (smoke of the cigarette); -1 = Settings.quality.
var quality: int = -1
var cigarette: LitCigarette
var cigarette_mount: BoneAttachment3D
var skeleton: Skeleton3D


## Figure for `id` ("" or unknown = null). `lights` = rim/key lights of its own (studio).
static func create(id: String, lights: bool = true) -> RivalFigure:
	if not has_model(id):
		return null
	var f := RivalFigure.new()
	f.figure_id = id
	f.with_lights = lights
	return f


static func has_model(id: String) -> bool:
	return MODELS.has(id) and ResourceLoader.exists(String(MODELS[id]))


## Portrait PNG of the figure (rendered from the same 3D model, or the concept image for the T-366 characters), "" if none.
static func portrait_path(id: String) -> String:
	if PORTRAITS.has(id) and ResourceLoader.exists(String(PORTRAITS[id])):
		return String(PORTRAITS[id])
	return CharacterPortrait.path(id)   # T-366: concept image of the character (Meshy) as the portrait


## T-313: portrait of `id` with expression `expr` (taunt | angry | confident; T-367: also talk | win | lose for the
## characters with concept images); the normal one when missing.
static func expression_path(id: String, expr: String) -> String:
	var e: Dictionary = EXPRESSIONS.get(id, {}) as Dictionary
	if e.has(expr) and ResourceLoader.exists(String(e[expr])):
		return String(e[expr])
	if PORTRAITS.has(id):
		return portrait_path(id)
	return CharacterPortrait.expression_path(id, expr)   # T-367: concept-image faces (talk / win / lose / angry)


func _ready() -> void:
	name = "RivalFigure_" + figure_id
	var ps: PackedScene = load(String(MODELS[figure_id])) as PackedScene
	model = ps.instantiate() as Node3D
	add_child(model)
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var sks: Array[Node] = model.find_children("*", "Skeleton3D", true, false)
	skeleton = sks[0] as Skeleton3D if not sks.is_empty() else null
	_attach_cigarette()
	var found: Array[Node] = model.find_children("*", "AnimationPlayer", true, false)
	if not found.is_empty():
		anim = found[0] as AnimationPlayer
		var clip: String = _idle_name()
		if clip != "":
			var a: Animation = anim.get_animation(clip)
			a.loop_mode = Animation.LOOP_LINEAR
			anim.play(clip)
	if with_lights:
		var rim := OmniLight3D.new()
		rim.name = "Rim"
		rim.light_color = Color(0.35, 0.9, 1.0)
		rim.light_energy = 3.0
		rim.omni_range = 3.4
		rim.position = Vector3(-0.7, 2.0, -0.9)
		add_child(rim)
		var key := OmniLight3D.new()
		key.name = "Key"
		key.light_color = Color(1.0, 0.86, 0.7)
		key.light_energy = 2.2
		key.omni_range = 4.2
		key.position = Vector3(0.8, 1.8, 1.5)
		add_child(key)


## T-316: the lit cigarette on the head bone (figures listed in CIGARETTE).
func _attach_cigarette() -> void:
	if skeleton == null or not CIGARETTE.has(figure_id):
		return
	var c: Dictionary = CIGARETTE[figure_id]
	if skeleton.find_bone(String(c["bone"])) < 0:
		return
	if quality < 0:
		var st: Node = Engine.get_main_loop().root.get_node_or_null("Settings") if Engine.get_main_loop() != null else null
		quality = int(st.get("quality")) if st != null else 1
	cigarette_mount = BoneAttachment3D.new()
	cigarette_mount.name = "CigaretteMount"
	skeleton.add_child(cigarette_mount)
	cigarette_mount.bone_name = String(c["bone"])
	cigarette = LitCigarette.create(quality)
	var y: Vector3 = (c["dir"] as Vector3).normalized()
	var x: Vector3 = Vector3.UP.cross(y).normalized()
	cigarette.transform = Transform3D(Basis(x, y, x.cross(y)), c["pos"])
	cigarette_mount.add_child(cigarette)


## Point between the eyes and the mouth in world space (close-up cameras); the figure's origin + 1.6 m without a skeleton.
func head_point() -> Vector3:
	if skeleton != null:
		var h: int = skeleton.find_bone("mixamorig_Head")
		if h >= 0:
			return skeleton.global_transform * (skeleton.get_bone_global_pose(h) * Vector3(0.0, 0.09, 0.05))
	return global_transform * Vector3(0.0, 1.6, 0.0)


## Name of the idle clip in the imported model ("idle" from the Blender script; any clip as a fallback).
func _idle_name() -> String:
	if anim == null:
		return ""
	if anim.has_animation(IDLE):
		return IDLE
	for n in anim.get_animation_list():
		if String(n) != "RESET":
			return String(n)
	return ""


func playing() -> bool:
	return anim != null and anim.is_playing()


## Triangles of the model (tests / weight budget).
func triangles() -> int:
	var n: int = 0
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var m: Mesh = (mi as MeshInstance3D).mesh
		for s in m.get_surface_count():
			var arr: Array = m.surface_get_arrays(s)
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			n += idx.size() / 3 if idx.size() > 0 else (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	return n
