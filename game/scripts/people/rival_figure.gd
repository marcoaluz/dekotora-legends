class_name RivalFigure
extends Node3D
## T-301: a rival driver in 3D (the Marco's Meshy model "Japanese Trucker Rival", rigged/animated in Mixamo; licence
## confirmed by him) standing next to his truck when it is presented (duel opening). Plays the idle clip (arms crossed,
## breathing) in a loop; a soft cyan rim light and a warm key make him read in the black studio like the trucks.
## Only visual: nothing in the simulation or the network. Model: blender/scripts/build_t301_rival1.py.

const MODELS: Dictionary = {"rival1": "res://assets/people/rival1/rival1.glb"}
const PORTRAITS: Dictionary = {"rival1": "res://assets/ui/portraits/rival1.png"}
const IDLE: String = "idle"

@export var figure_id: String = "rival1"
var anim: AnimationPlayer
var model: Node3D
@export var with_lights: bool = true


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


## Portrait PNG of the figure (rendered from the same 3D model), "" if none.
static func portrait_path(id: String) -> String:
	if PORTRAITS.has(id) and ResourceLoader.exists(String(PORTRAITS[id])):
		return String(PORTRAITS[id])
	return ""


func _ready() -> void:
	name = "RivalFigure_" + figure_id
	var ps: PackedScene = load(String(MODELS[figure_id])) as PackedScene
	model = ps.instantiate() as Node3D
	add_child(model)
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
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
