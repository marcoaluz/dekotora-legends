class_name WallClock
extends Node3D
## T-392: the hands of the workshop wall clock (Meshy `wall_clock`, front to -Z), showing the REAL time of the device.
## A clean dial (clock_dial_t392.png, numbers drawn again: the Meshy dial has hands painted in it and a "4" that came
## out as "A") covers the printed one; the hands turn around local Z. The time comes from `time_source` (a Callable that
## returns {"hour", "minute", "second"}, like Time.get_time_dict_from_system()) so the tests can inject a time.
## Updates only when the second changes. `seconds` = show the red second hand (PC).

const DIAL_TEX := "res://assets/props/workshop/clock_dial_t392.png"
const DIAL_Z: float = -0.1545        # just in front of the printed dial (z -0.153), behind the bezel lip (-0.168)
const DIAL_R: float = 0.142
const HAND_Z: Array[float] = [-0.1565, -0.1585, -0.1605]   # hour, minute, second (front to -Z)
const HAND_LEN: Array[float] = [0.068, 0.105, 0.118]
const HAND_W: Array[float] = [0.011, 0.007, 0.0028]
const HAND_TAIL: Array[float] = [0.016, 0.02, 0.03]

var time_source: Callable = func() -> Dictionary: return Time.get_time_dict_from_system()
var seconds: bool = true
var hands: Array[Node3D] = []        # hour, minute, second pivots
var _last: int = -1


## Clockwise angles (degrees from 12, as seen from the front) of the hour, minute and second hands. Pure.
static func angles(h: int, m: int, s: int) -> Vector3:
	var sec: float = float(s % 60)
	var mins: float = float(m % 60) + sec / 60.0
	var hrs: float = float(h % 12) + mins / 60.0
	return Vector3(hrs * 30.0, mins * 6.0, sec * 6.0)


## Rotation about local Z (radians) that points a hand at `deg` clockwise from 12 for someone in front (at -Z).
## Looking from -Z towards +Z the viewer's right is -X; R_z(a) sends +Y to (-sin a, cos a): clockwise for him.
static func z_rot(deg: float) -> float:
	return deg_to_rad(deg)


func _ready() -> void:
	name = "WallClockHands"
	var dial := MeshInstance3D.new()
	dial.name = "Dial"
	var qm := QuadMesh.new()
	qm.size = Vector2(DIAL_R * 2.0, DIAL_R * 2.0)
	dial.mesh = qm
	dial.material_override = dial_material()
	dial.position = Vector3(0, 0, DIAL_Z)
	dial.rotation.y = PI                                              # face -Z (the clock's front)
	dial.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(dial)
	var ink := StandardMaterial3D.new()
	ink.albedo_color = Color(0.05, 0.045, 0.04)
	ink.roughness = 0.5
	var red := StandardMaterial3D.new()
	red.albedo_color = Color(0.72, 0.08, 0.06)
	red.roughness = 0.5
	for i in 3:
		var pivot := Node3D.new()
		pivot.name = ["Hour", "Minute", "Second"][i]
		pivot.position = Vector3(0, 0, HAND_Z[i])
		add_child(pivot)
		if i == 2 and not seconds:                                     # phone: no second hand at all (one draw less)
			hands.append(pivot)
			continue
		var hand := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(HAND_W[i], HAND_LEN[i] + HAND_TAIL[i], 0.0015)
		hand.mesh = bm
		hand.material_override = red if i == 2 else ink
		hand.position = Vector3(0, (HAND_LEN[i] - HAND_TAIL[i]) * 0.5, 0)
		hand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pivot.add_child(hand)
		hands.append(pivot)
	update_now()


## The dial: the square PNG cut round in the shader (the quad faces +Z; turned by 180 degrees it shows its front to -Z,
## not mirrored).
static func dial_material() -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
uniform sampler2D dial : source_color, filter_linear_mipmap;
void fragment() {
	if (length(UV - 0.5) > 0.5) { discard; }
	ALBEDO = texture(dial, UV).rgb;
	ROUGHNESS = 0.55;
	SPECULAR = 0.35;
}
"""
	sm.shader = sh
	sm.set_shader_parameter("dial", load(DIAL_TEX) as Texture2D if ResourceLoader.exists(DIAL_TEX) else null)
	return sm


## Reads the time now and turns the hands (also called by the tests after changing `time_source`).
func update_now() -> void:
	var t: Dictionary = time_source.call()
	var h: int = int(t.get("hour", 0))
	var m: int = int(t.get("minute", 0))
	var s: int = int(t.get("second", 0))
	_last = s + m * 60 + h * 3600
	var a: Vector3 = angles(h, m, s)
	if hands.size() == 3:
		hands[0].rotation.z = z_rot(a.x)
		hands[1].rotation.z = z_rot(a.y)
		hands[2].rotation.z = z_rot(a.z)


func _process(_delta: float) -> void:
	var t: Dictionary = time_source.call()
	var k: int = int(t.get("second", 0)) + int(t.get("minute", 0)) * 60 + int(t.get("hour", 0)) * 3600
	if k != _last:
		update_now()


## World direction a hand points to (for tests): 0 = hour, 1 = minute, 2 = second.
func hand_dir(i: int) -> Vector3:
	return (hands[i].global_transform.basis * Vector3.UP).normalized()
