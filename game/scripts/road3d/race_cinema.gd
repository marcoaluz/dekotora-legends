class_name RaceCinema
extends RefCounted
## Clima da largada e da chegada (ATB-2): corte de camera lateral de 1-2 s e clarao na saida do tunel.
## A camera e posta direto (sem suavizar) enquanto o corte dura; quando acaba, a camera normal volta a seguir.

const START_CUT_S: float = 1.9           # comeca 1,6 s antes do "larga" e dura um pouco depois dele
const START_CUT_BEFORE: float = 1.6
const FINISH_CUT_S: float = 1.9
## Finish cut: the side camera slides from this far ahead of the truck centre to this far behind it (m along the truck).
const FINISH_AHEAD_FROM: float = 4.0
const FINISH_AHEAD_TO: float = -2.0
const FLASH_S: float = 0.75

var cut_t: float = 0.0
var _cut_len: float = 1.0
var _side: float = 1.0                   # +1 = lado direito do caminhao, -1 = esquerdo
var _kind: String = "start"
var _flash_rect: ColorRect
var _flash_t: float = 0.0
var _flash_peak: float = 0.6
var _flash_color: Color = Color(1.0, 0.93, 0.8)


## Cria a camada do clarao (acima do mundo, abaixo do HUD).
func build(parent: Node) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 4
	parent.add_child(layer)
	_flash_rect = ColorRect.new()
	_flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash_rect.color = Color(1, 1, 1, 0)
	layer.add_child(_flash_rect)


func start_cut(kind: String, length: float, side: float) -> void:
	_kind = kind
	cut_t = length
	_cut_len = length
	_side = side
	_result_t = 0.0


func active() -> bool:
	return cut_t > 0.0


## T-409: kind of the cut on screen ("" = none) and seconds since it started (the finish slam follows this clock).
func cut_kind() -> String:
	return _kind if cut_t > 0.0 else ""


func cut_elapsed() -> float:
	return _cut_len - cut_t


## T-409: seconds into the finish cut when the camera is abeam of the truck centre (the truck crosses the screen).
static func finish_abeam_s() -> float:
	return FINISH_CUT_S * FINISH_AHEAD_FROM / (FINISH_AHEAD_FROM - FINISH_AHEAD_TO)


## Clarao na saida do tunel: forte de dia (olho acostumado ao escuro), mais suave a noite.
func tunnel_flash(day_amount: float) -> void:
	_flash_t = FLASH_S
	_flash_peak = lerpf(0.4, 0.8, clampf(day_amount, 0.0, 1.0))
	var st: Node = Engine.get_main_loop().root.get_node_or_null("Settings")
	if st != null and bool(st.get("fx_reduce_flash")):        # T-204: "reduzir claroes" = so um toque de luz
		_flash_peak *= 0.25
	_flash_color = Color(1.0, 0.93, 0.8).lerp(Color(1.0, 0.98, 0.95), day_amount)


## Chame todo quadro: apaga o clarao.
func update_flash(dt: float) -> void:
	if _flash_rect == null:
		return
	if _flash_t > 0.0:
		_flash_t = maxf(_flash_t - dt, 0.0)
		var k: float = _flash_t / FLASH_S
		_flash_rect.color = Color(_flash_color.r, _flash_color.g, _flash_color.b, _flash_peak * k * k)
	elif _flash_rect.color.a > 0.0:
		_flash_rect.color.a = 0.0


## T-310: camera of the result screen: the player's truck seen from the front 3/4, low, with the panel side of the
## screen (right) left free: the camera looks a little to the right of the truck, so it sits on the left third. It
## glides there from wherever the race camera was (no cut) and then drifts slowly, following the truck as it stops.
const RESULT_DIST: float = 21.0
const RESULT_SIDE: float = 8.0
const RESULT_UP: float = 3.6
const RESULT_SHIFT: float = 4.6           # m to the screen-right of the truck = truck on the left of the frame
const RESULT_FOV: float = 38.0

var _result_t: float = 0.0
var _look: Vector3 = Vector3.ZERO


static func result_pose(truck_pos: Vector3, basis: Basis, side: float, t: float) -> Array[Vector3]:
	var fwd: Vector3 = -basis.z                           # truck front (same as apply_cut)
	var right: Vector3 = basis.x
	var center: Vector3 = truck_pos + fwd * 5.0 + Vector3.UP * 1.6
	var drift: float = sin(t * 0.25) * 1.2
	var pos: Vector3 = center + fwd * (RESULT_DIST + drift) + right * (side * RESULT_SIDE) + Vector3.UP * RESULT_UP
	var look_dir: Vector3 = (center - pos).normalized()
	var screen_right: Vector3 = look_dir.cross(Vector3.UP).normalized()
	return [pos, center + screen_right * RESULT_SHIFT]


func _result_shot(dt: float, cam: Camera3D, truck: Node3D) -> bool:
	_result_t += dt
	if not (cam.is_inside_tree() and truck.is_inside_tree()):
		return true
	var p: Array[Vector3] = result_pose(truck.global_position, truck.global_transform.basis, _side, _result_t)
	if _result_t <= dt:                                   # first frame: start from the race camera as it is
		_look = cam.global_position - cam.global_basis.z * 20.0
	var k: float = 1.0 - exp(-(2.2 if _result_t < 1.5 else 8.0) * dt)
	cam.global_position = cam.global_position.lerp(p[0], k)
	_look = _look.lerp(p[1], k)
	cam.look_at(_look, Vector3.UP)
	cam.fov = lerpf(cam.fov, RESULT_FOV, minf(3.0 * dt, 1.0))
	return true


## Posiciona a camera do corte (lateral, olhando o centro do caminhao, deslizando devagar junto com ele).
## Devolve true enquanto o corte esta ativo.
func apply_cut(dt: float, cam: Camera3D, truck: Node3D) -> bool:
	if cut_t <= 0.0:
		return false
	cut_t = maxf(cut_t - dt, 0.0)
	if _kind == "result":
		return _result_shot(dt, cam, truck)
	var prog: float = 1.0 - cut_t / _cut_len
	var in_tree: bool = cam.is_inside_tree() and truck.is_inside_tree()      # (os testes rodam fora da arvore)
	var basis: Basis = truck.global_transform.basis if in_tree else truck.basis
	var right: Vector3 = basis.x
	var fwd: Vector3 = -basis.z
	var center: Vector3 = (truck.global_position if in_tree else truck.position) + fwd * 6.0
	var ahead: float = lerpf(-3.0, 3.0, prog) if _kind == "start" else lerpf(FINISH_AHEAD_FROM, FINISH_AHEAD_TO, prog)
	var pos: Vector3 = center + right * (_side * 15.0) + fwd * ahead + Vector3.UP * (5.2 + 0.8 * prog)
	if in_tree:
		cam.global_position = pos
		cam.look_at(center + Vector3.UP * 1.5, Vector3.UP)
	else:
		cam.position = pos
	cam.fov = 36.0
	return true
