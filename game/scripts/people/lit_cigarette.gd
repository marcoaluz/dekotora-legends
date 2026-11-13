class_name LitCigarette
extends Node3D
## T-316: the lit cigarette between the lips of a 3D figure (the boss Daigo Tanaka, RivalFigure "rival1"). Built from primitive
## meshes (no texture files): filter, paper, a short ash ring and the ember at the tip. The ember is emissive orange
## (it blooms with the studio glow, no dynamic light) and breathes slowly, with a stronger "drag" every few seconds;
## a tiny soft halo billboard sits on it. Thin smoke rises from the tip: CPUParticles3D (Compatibility renderer), a few
## soft round puffs in world space (they rise straight up even when the head turns) that grow and fade.
## The smoke only runs while the cigarette is on screen (VisibleOnScreenNotifier3D) and is off on quality Baixa.
## Local frame: origin = the filter end, held between the lips; local +Y = along the cigarette, out of the mouth.
## Only visual: nothing in the simulation or the network.

const FILTER_LEN: float = 0.024
const PAPER_LEN: float = 0.044
const ASH_LEN: float = 0.005
const RADIUS: float = 0.0048            # ~1 cm thick: a bit fatter than a real one so it reads at the duel distance
const EMBER_LEN: float = 0.007
const PAPER_COLOR := Color(0.95, 0.94, 0.9)
const FILTER_COLOR := Color(0.83, 0.55, 0.28)
const ASH_COLOR := Color(0.42, 0.4, 0.38)
## HDR colour of the unshaded ember at glow 1.0: red well above the glow threshold (1.0) so it blooms, green kept
## under 1 even at the strongest drag so it stays orange (not clipped to yellow).
const EMBER_HDR := Color(2.4, 0.5, 0.07)
const PULSE_SPEED: float = 2.3           # rad/s of the slow breathing of the ember
const DRAG_EVERY: float = 4.6            # s between the stronger drags
## Smoke amount by quality (0 Baixa, 1 Media, 2 Alta, 3 Ultra); 0 = no smoke.
const SMOKE_BY_QUALITY: Array[int] = [0, 18, 22, 24]
const SMOKE_LIFE: float = 2.6

var quality: int = 1
var ember: MeshInstance3D
var halo: MeshInstance3D
var smoke: CPUParticles3D
var notifier: VisibleOnScreenNotifier3D
var t: float = 0.0
var on_screen: bool = false              # VisibleOnScreenNotifier3D.is_on_screen() of the last frame
var _frames: int = 0                      # the smoke starts on frame SMOKE_START (the head bone is in place by then)
const SMOKE_START: int = 2
var _ember_mat: StandardMaterial3D
var _halo_mat: StandardMaterial3D
var _tip: float = 0.0


static func create(quality_: int) -> LitCigarette:
	var c := LitCigarette.new()
	c.quality = quality_
	return c


func _ready() -> void:
	name = "LitCigarette"
	var y: float = 0.0
	_piece("Filter", FILTER_LEN, RADIUS, _flat(FILTER_COLOR, 0.7), y)
	y += FILTER_LEN
	_piece("Paper", PAPER_LEN, RADIUS, _flat(PAPER_COLOR, 0.55), y)
	y += PAPER_LEN
	_piece("Ash", ASH_LEN, RADIUS * 0.97, _flat(ASH_COLOR, 0.95), y)
	y += ASH_LEN
	_ember_mat = StandardMaterial3D.new()                          # unshaded with an HDR colour = glowing coal
	_ember_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ember = _piece("Ember", EMBER_LEN, RADIUS * 0.92, _ember_mat, y)
	var tip: float = y + EMBER_LEN
	_tip = tip
	halo = MeshInstance3D.new()
	halo.name = "Halo"
	var q := QuadMesh.new()
	q.size = Vector2(0.075, 0.075)         # reads as a warm dot even at the duel distance
	_halo_mat = StandardMaterial3D.new()
	_halo_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_halo_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_halo_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_halo_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	_halo_mat.albedo_texture = _soft_dot()
	_halo_mat.albedo_color = Color(1.0, 0.45, 0.12, 0.8)
	q.material = _halo_mat
	halo.mesh = q
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	halo.position = Vector3(0.0, tip - EMBER_LEN * 0.4, 0.0)
	add_child(halo)
	var amount: int = SMOKE_BY_QUALITY[clampi(quality, 0, SMOKE_BY_QUALITY.size() - 1)]
	if amount > 0:
		smoke = _make_smoke(amount)
		smoke.top_level = true              # emits straight up in world space, whatever the angle of the cigarette
		smoke.emitting = false
		add_child(smoke)
		notifier = VisibleOnScreenNotifier3D.new()
		notifier.name = "OnScreen"
		notifier.aabb = AABB(Vector3(-0.25, -0.1, -0.25), Vector3(0.5, 0.6, 0.5))
		add_child(notifier)
	_update_look()


func _process(dt: float) -> void:
	t += dt
	_frames += 1
	_update_look()
	if smoke == null:
		return
	smoke.global_transform = Transform3D(Basis.IDENTITY, tip_global())
	if _frames == SMOKE_START:                 # the column already formed (preprocess) at the real tip, not at 0,0,0
		smoke.restart()
	elif _frames > SMOKE_START:
		on_screen = notifier.is_on_screen()
		smoke.emitting = on_screen and is_visible_in_tree()


## Tip of the cigarette (the ember) in world space.
func tip_global() -> Vector3:
	return global_transform * Vector3(0.0, _tip, 0.0)


## Ember brightness now: slow breathing plus a stronger drag every DRAG_EVERY seconds (0.6 .. ~1.5).
func glow_level() -> float:
	var breathe: float = 0.82 + 0.18 * sin(t * PULSE_SPEED)
	var ph: float = fmod(t, DRAG_EVERY) / DRAG_EVERY
	var drag: float = 0.55 * exp(-pow((ph - 0.12) / 0.05, 2.0))      # quick rise, ~0.4 s
	return breathe + drag


func _update_look() -> void:
	var g: float = glow_level()
	if _ember_mat != null:
		_ember_mat.albedo_color = Color(EMBER_HDR.r * g, EMBER_HDR.g * g, EMBER_HDR.b * g)
	if _halo_mat != null:
		_halo_mat.albedo_color.a = clampf(0.5 + 0.4 * (g - 0.64), 0.25, 0.95)
		halo.scale = Vector3.ONE * (0.85 + 0.25 * (g - 0.64))


func smoking() -> bool:
	return smoke != null and smoke.emitting


func _piece(n: String, length: float, radius: float, mat: Material, y0: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = n
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = length
	cm.radial_segments = 8
	cm.rings = 1
	cm.material = mat
	mi.mesh = cm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(0.0, y0 + length * 0.5, 0.0)
	add_child(mi)
	return mi


static func _flat(c: Color, rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m


## Soft round dot (white centre to transparent edge), generated: no texture file in the APK.
static func _soft_dot() -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.25, Color(1, 1, 1, 0.6))
	g.add_point(0.55, Color(1, 1, 1, 0.18))
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 32
	tex.height = 32
	return tex


func _make_smoke(amount: int) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = "Smoke"
	p.amount = amount
	p.lifetime = SMOKE_LIFE
	p.local_coords = false                 # world space: the puffs stay where they were let go and rise straight up
	p.preprocess = SMOKE_LIFE              # already a thin column when he appears
	p.randomness = 0.4
	p.direction = Vector3(0.0, 1.0, 0.0)
	p.spread = 10.0
	p.gravity = Vector3(0.008, 0.03, 0.0)  # warm smoke: a slow lift and a faint drift
	p.initial_velocity_min = 0.05
	p.initial_velocity_max = 0.09
	p.damping_min = 0.01
	p.damping_max = 0.03
	p.angle_min = -180.0
	p.angle_max = 180.0
	p.angular_velocity_min = -25.0
	p.angular_velocity_max = 25.0
	p.scale_amount_min = 0.8
	p.scale_amount_max = 1.2
	var grow := Curve.new()
	grow.add_point(Vector2(0.0, 0.32))
	grow.add_point(Vector2(1.0, 1.0))
	p.scale_amount_curve = grow
	var fade := Gradient.new()
	fade.set_color(0, Color(0.88, 0.88, 0.92, 0.3))
	fade.set_color(1, Color(0.7, 0.72, 0.78, 0.0))
	fade.add_point(0.06, Color(0.86, 0.87, 0.92, 0.4))
	fade.add_point(0.5, Color(0.78, 0.8, 0.86, 0.18))
	p.color_ramp = fade
	var q := QuadMesh.new()
	q.size = Vector2(0.07, 0.07)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = _soft_dot()
	m.disable_receive_shadows = true
	q.material = m
	p.mesh = q
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p
