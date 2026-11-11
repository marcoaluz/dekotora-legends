class_name MechanicActor
extends Node3D
## T-368: the mechanic (Oyassan, Meshy model rigged with the 24-bone meshyrig, ~15 k triangles) as a 3D actor in the
## menu yard (Campaign: leaning over the map table) and in the garage (walking around, eating, reacting).
## One model, one AnimationPlayer, a head-look modifier and the snack bag in his left hand (BoneAttachment3D, only
## visible while he eats; without it every clip is still right). Only visual: nothing in the simulation or network.
##
## `state` = game name of what he does; STATE_CLIP maps it to the clip of oyassan.glb (docs/MESHY_BIBLIOTECA_ANIMACOES.md).
## Looping states stay until changed; the others (gestures) play once, or for `max_s` seconds, and fall back to `then`.

const GLB: String = "res://assets/characters/oyassan/oyassan.glb"
const STATE_CLIP: Dictionary = {
	"idle": "Idle", "talk": "Talk_Passionately", "wave": "acenar", "wave_big": "Big_Wave_Hello", "angry": "Stand_Talking_Angry",
	"think": "Confused_Scratch", "win": "Victory_Cheer", "shrug": "Shrug", "agree": "Agree_Gesture",
	"mock": "Scheming_Hand_Rub", "lose": "Head_Hold_in_Pain", "eat": "comer", "map": "mapa", "walk": "walk", "run": "run",
}
const LOOPING: Array[String] = ["idle", "talk", "eat", "map", "walk", "run"]
const BLEND_S: float = 0.3
const LOOK_FADE_S: float = 0.5
const SNACK_STATES: Array[String] = ["eat"]

signal state_changed(state: String)

var model: Node3D
var anim: AnimationPlayer
var skeleton: Skeleton3D
var look: CharacterLook
var snack: BoneAttachment3D
## Node the head turns to (camera, truck); null = looks ahead.
var watch: Node3D
var look_goal: float = 0.0
var state: String = ""
var _then: String = "idle"
var _limit: float = -1.0
var _t: float = 0.0
var _snack_hide: float = -1.0
var _cycle: Array = []
var _cycle_i: int = 0
var _cycle_t: float = 0.0
var _resume: Array = []
var _resume_i: int = 0
var _resume_t: float = -1.0


static func available() -> bool:
	return ResourceLoader.exists(GLB)


func _ready() -> void:
	name = "MechanicActor"
	model = (load(GLB) as PackedScene).instantiate() as Node3D
	add_child(model)
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sks: Array[Node] = model.find_children("*", "Skeleton3D", true, false)
	skeleton = sks[0] as Skeleton3D if not sks.is_empty() else null
	if skeleton != null:
		look = CharacterLook.new()
		look.name = "CharacterLook"
		skeleton.add_child(look)
		snack = CharacterProp.attach(model, CharacterProp.SNACK)
		if snack != null:
			snack.visible = false
	var found: Array[Node] = model.find_children("*", "AnimationPlayer", true, false)
	if not found.is_empty():
		anim = found[0] as AnimationPlayer
		anim.playback_default_blend_time = BLEND_S
		anim.animation_finished.connect(_on_clip_finished)
		for s in STATE_CLIP:
			var c: String = String(STATE_CLIP[s])
			if anim.has_animation(c):
				anim.get_animation(c).loop_mode = Animation.LOOP_LINEAR if LOOPING.has(s) else Animation.LOOP_NONE
	play("idle")
	if anim != null:
		anim.seek(randf() * 1.5, true)                # not in step with a fresh scene


## Plays a state. Gestures (not looping) go back to `then` when they end or after `max_s` seconds.
func play(s: String, then: String = "idle", max_s: float = -1.0) -> void:
	if anim == null or not STATE_CLIP.has(s):
		return
	var clip: String = String(STATE_CLIP[s])
	if not anim.has_animation(clip):
		return
	var changed: bool = s != state
	state = s
	_then = then
	_limit = max_s
	_t = 0.0
	if changed or not anim.is_playing():
		anim.play(clip, BLEND_S)
	if snack != null:
		if SNACK_STATES.has(s):
			snack.visible = true
			_snack_hide = -1.0
		elif snack.visible:
			_snack_hide = BLEND_S
	if changed:
		state_changed.emit(s)


func is_gesture() -> bool:
	return not LOOPING.has(state)


func current_clip() -> String:
	return String(anim.current_animation) if anim != null else ""


## Script of states: [[state, seconds], ...]; repeats. Gestures inside it also end after their seconds.
func start_cycle(steps: Array, start_at: int = 0) -> void:
	_cycle = steps
	_cycle_i = clampi(start_at, 0, maxi(steps.size() - 1, 0))
	_cycle_t = 0.0
	_enter_step()


func stop_cycle() -> void:
	_cycle = []
	_resume_t = -1.0


## Breaks the cycle for `secs` seconds with a state (a wave, a reaction) and then goes on with the cycle.
func interrupt(s: String, secs: float, look_at_camera: bool = true) -> void:
	if _resume_t < 0.0:
		_resume = _cycle
		_resume_i = _cycle_i
	_cycle = []
	_resume_t = secs
	if look_at_camera:
		look_goal = 1.0
	play(s, "idle", secs)


func _enter_step() -> void:
	if _cycle.is_empty():
		return
	var st: Array = _cycle[_cycle_i]
	var s: String = String(st[0])
	_cycle_t = float(st[1])
	play(s, s if LOOPING.has(s) else "idle", float(st[1]))


## Turns the head to `watch` (or fades back to looking ahead).
func look_at_watch(on: bool) -> void:
	look_goal = 1.0 if on else 0.0


func _on_clip_finished(_clip: StringName) -> void:
	if is_gesture():
		play(_then)


func _process(delta: float) -> void:
	_t += delta
	if _limit > 0.0 and _t >= _limit and is_gesture():
		play(_then)
	if _snack_hide >= 0.0:
		_snack_hide -= delta
		if _snack_hide < 0.0 and snack != null and not SNACK_STATES.has(state):
			snack.visible = false
	if _resume_t >= 0.0:
		_resume_t -= delta
		if _resume_t < 0.0:
			look_goal = 0.0
			if not _resume.is_empty():
				start_cycle(_resume, _resume_i)
	if not _cycle.is_empty():
		_cycle_t -= delta
		if _cycle_t <= 0.0:
			_cycle_i = (_cycle_i + 1) % _cycle.size()
			_enter_step()
	if look != null:
		look.weight = move_toward(look.weight, look_goal, delta / LOOK_FADE_S)
		if watch != null and is_instance_valid(watch):
			look.target = watch.global_position
		else:
			look.weight = 0.0
