class_name CockpitMirrors
extends Node
## T-325: the two side mirrors seen from the driver's seat, showing the road behind for real: one small SubViewport
## per mirror (sharing the race World3D), camera at the mirror glass looking back along the truck, light copy of the
## environment (like RearMirror, T-198) and the two images refreshed in turns (each at `fps` / 2). Follows the same
## on/off rule as the HUD mirror (R key, tap, Options > mirror; automatic = off on phones below High quality).
## When off, the glass shows a cheap sky-to-road gradient (CockpitLook.MIRROR_SHADER, live = 0).

const HEIGHT_PX: int = 192
const FOV: float = 26.0
const FAR_M: float = 220.0
const OUT_YAW_DEG: float = 9.0             # mirror turned a little outwards (the box side fills the inner edge)
const DOWN_DEG: float = 3.0

var glass: Dictionary = {}                 # "l"/"r" -> [centre (model space), size]
var enabled: bool = false
var fps: float = 24.0
var frames_rendered: int = 0
var _vps: Dictionary = {}
var _cams: Dictionary = {}
var _mats: Dictionary = {}
var _acc: float = 0.0
var _turn: int = 0
var _env: Environment
var _src_env: Environment
var _env_acc: float = 0.0


func setup(glass_: Dictionary, look: CockpitLook, env: Environment, q: int) -> void:
	glass = glass_
	fps = 30.0 if q >= UltraLook.ULTRA else 24.0
	_src_env = env
	if env != null:
		_env = env.duplicate() as Environment
		_env.ssao_enabled = false
		_env.ssil_enabled = false
		_env.ssr_enabled = false
		_env.sdfgi_enabled = false
		_env.volumetric_fog_enabled = false
		_env.glow_enabled = false
	for side in ["l", "r"]:
		if not glass.has(side):
			continue
		var sz: Vector2 = glass[side][1]
		var vp := SubViewport.new()
		vp.name = "MirrorVP_" + side
		vp.size = Vector2i(maxi(int(HEIGHT_PX * sz.x / maxf(sz.y, 0.01)), 32), HEIGHT_PX)
		vp.msaa_3d = Viewport.MSAA_DISABLED
		vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		vp.use_taa = false
		vp.positional_shadow_atlas_size = 0
		vp.mesh_lod_threshold = 6.0
		vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		vp.audio_listener_enable_3d = false
		add_child(vp)
		var cam := Camera3D.new()
		cam.fov = FOV
		cam.near = 0.3
		cam.far = FAR_M
		cam.set_cull_mask_value(RearMirror.MAIN_CAM_ONLY_LAYER, false)
		if _env != null:
			cam.environment = _env
		vp.add_child(cam)
		cam.current = true
		_vps[side] = vp
		_cams[side] = cam
		var m: ShaderMaterial = look.mat("mirror_" + side) as ShaderMaterial
		m.set_shader_parameter("view", vp.get_texture())
		_mats[side] = m
	set_enabled(enabled)


func set_enabled(on: bool) -> void:
	enabled = on
	for side in _mats:
		(_mats[side] as ShaderMaterial).set_shader_parameter("live", 1.0 if on else 0.0)
	if not on:
		for side in _vps:
			(_vps[side] as SubViewport).render_target_update_mode = SubViewport.UPDATE_DISABLED


## Model-space camera pose of a mirror (looking back = +Z in the truck model, a bit outwards and down).
static func cam_local(side: String, centre: Vector3) -> Transform3D:
	var s: float = -1.0 if side == "l" else 1.0
	var b := Basis(Vector3.UP, PI + deg_to_rad(OUT_YAW_DEG * s)) * Basis(Vector3.RIGHT, deg_to_rad(-DOWN_DEG))
	return Transform3D(b, centre + Vector3(0, 0, 0.03))


## `model_xf` = global transform of the truck model this frame. Renders one mirror per tick of `fps`.
func update(dt: float, model_xf: Transform3D, active: bool) -> void:
	if not enabled or not active or _vps.is_empty():
		return
	_env_acc += dt
	if _env_acc >= RearMirror.ENV_SYNC_S and _env != null and _src_env != null:
		_env_acc = 0.0
		for p in RearMirror.ENV_SYNC:
			_env.set(p, _src_env.get(p))
	_acc += dt
	if _acc < 1.0 / fps:
		return
	_acc = fmod(_acc, 1.0 / fps)
	var sides: Array = _vps.keys()
	var side: String = sides[_turn % sides.size()]
	_turn += 1
	(_cams[side] as Camera3D).global_transform = model_xf * cam_local(side, glass[side][0])
	(_vps[side] as SubViewport).render_target_update_mode = SubViewport.UPDATE_ONCE
	frames_rendered += 1


## Sky / road colours of the fake reflection (time of day).
func set_fake_colors(top: Color, bottom: Color) -> void:
	for side in _mats:
		(_mats[side] as ShaderMaterial).set_shader_parameter("sky_top", top)
		(_mats[side] as ShaderMaterial).set_shader_parameter("sky_bot", bottom)
