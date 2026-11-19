class_name Fx3D
extends Node3D
## Efeitos de batida em 3D (P35): faiscas no contato, fumaca quando o motor esta ferido e pecas
## quebradas caindo e ficando para tras na pista. Tudo com CPUParticles3D / nos simples
## (funciona no renderizador Compatibility e no celular).

const ZONE_OFFSETS: Dictionary = {
	"front": Vector3(0, 0.9, -11.5), "rear": Vector3(0, 0.9, -0.1),
	"left": Vector3(-1.25, 0.9, -6.0), "right": Vector3(1.25, 0.9, -6.0), "roof": Vector3(0, 3.2, -10.0),
}

var _spark_mesh: BoxMesh
var _spark_mat: StandardMaterial3D
var _smoke_mat: StandardMaterial3D
var _debris: Array[Dictionary] = []     # {node, vel, spin, ttl}
var _smoke: Dictionary = {}             # indice do caminhao -> CPUParticles3D
var _debris_mat: StandardMaterial3D
var _flash_mat: StandardMaterial3D
var _flash_mesh: QuadMesh
var _flashes: Array[Dictionary] = []    # {node, t, size}
const FLASH_TIME: float = 0.26
## T-462: every effect node is made at the start and reused (NodePool): nothing is created in the middle of the race.
const SPARK_POOL: int = 16
const DEBRIS_POOL: int = 12
const FLASH_POOL: int = 8
const SMOKE_POOL: int = 4
const SPARK_LIFE_S: float = 1.0          # a burst goes back to the pool after this (it was freed by a 1 s timer)
var spark_pool: NodePool
var debris_pool: NodePool
var flash_pool: NodePool
var smoke_pool: NodePool
var _sparks_live: Array[Dictionary] = [] # {node, t}
var _spark_fade: Curve
var _unit_box: BoxMesh
var _smoke_quad: QuadMesh


func _ready() -> void:
	_spark_mesh = BoxMesh.new()                # risco fino alinhado a velocidade (T-141: faisca riscando, nao bolinha)
	_spark_mesh.size = Vector3(0.11, 0.8, 0.11)     # grosso o bastante para a escala 0,6 do celular e a camera alta
	_spark_mat = StandardMaterial3D.new()
	_spark_mat.albedo_color = Color("#fff35c")
	_spark_mat.emission_enabled = true
	_spark_mat.emission = Color("#ffb347")
	_spark_mat.emission_energy_multiplier = 6.0
	_spark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var g := Gradient.new()                     # clarao do impacto (T-141): disco aditivo que cresce e some
	g.set_color(0, Color(1.0, 0.95, 0.75, 1.0))
	g.set_color(1, Color(1.0, 0.55, 0.15, 0.0))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 64
	gt.height = 64
	_flash_mat = StandardMaterial3D.new()
	_flash_mat.albedo_texture = gt
	_flash_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_flash_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_flash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_flash_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	_flash_mat.billboard_keep_scale = true
	_flash_mat.no_depth_test = true
	_flash_mesh = QuadMesh.new()
	_flash_mesh.size = Vector2(1.0, 1.0)
	_smoke_mat = make_smoke_material()
	_spark_fade = Curve.new()                    # encolhe no fim
	_spark_fade.add_point(Vector2(0.0, 1.0))
	_spark_fade.add_point(Vector2(1.0, 0.15))
	_unit_box = BoxMesh.new()                    # debris: one 1 m box scaled to the piece (was one BoxMesh per piece)
	_unit_box.size = Vector3.ONE
	_debris_mat = StandardMaterial3D.new()       # um material so (o shader compila uma vez)
	_debris_mat.albedo_color = Color("#d8dee8")
	_debris_mat.metallic = 1.0
	_debris_mat.roughness = 0.12
	_smoke_quad = QuadMesh.new()
	_smoke_quad.size = Vector2(1.0, 1.0)
	spark_pool = NodePool.new(self, _new_spark)
	debris_pool = NodePool.new(self, _new_debris)
	flash_pool = NodePool.new(self, _new_flash)
	smoke_pool = NodePool.new(self, _new_smoke)
	spark_pool.prewarm(SPARK_POOL)
	debris_pool.prewarm(DEBRIS_POOL)
	flash_pool.prewarm(FLASH_POOL)
	smoke_pool.prewarm(SMOKE_POOL)


func _new_spark() -> Node:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 1.0
	p.lifetime = 0.55
	p.mesh = _spark_mesh
	p.material_override = _spark_mat
	p.particle_flag_align_y = true
	p.direction = Vector3.UP
	p.spread = 80.0
	p.initial_velocity_min = 4.0
	p.gravity = Vector3(0, -12, 0)
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.5
	p.scale_amount_curve = _spark_fade
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.emitting = false
	return p


func _new_debris() -> Node:
	var mi := MeshInstance3D.new()
	mi.mesh = _unit_box
	mi.material_override = _debris_mat
	return mi


func _new_flash() -> Node:
	var mi := MeshInstance3D.new()
	mi.mesh = _flash_mesh
	mi.material_override = _flash_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


func _new_smoke() -> Node:
	var p := CPUParticles3D.new()
	p.mesh = _smoke_quad
	p.material_override = _smoke_mat
	p.lifetime = 1.6
	p.direction = Vector3(0, 1, 0.6)
	p.spread = 20.0
	p.initial_velocity_min = 1.5
	p.initial_velocity_max = 3.0
	p.gravity = Vector3(0, 0.6, 0)
	p.scale_amount_min = 0.8
	p.scale_amount_max = 2.2
	p.local_coords = false
	var ramp := Gradient.new()                  # entra e some (sem borda dura no fim da vida)
	ramp.set_color(0, Color(1, 1, 1, 0.0))
	ramp.set_color(1, Color(1, 1, 1, 0.0))
	ramp.add_point(0.15, Color(1, 1, 1, 1.0))
	ramp.add_point(0.6, Color(1, 1, 1, 0.6))
	p.color_ramp = ramp
	var grow := Curve.new()                     # cresce ao subir
	grow.add_point(Vector2(0.0, 0.45))
	grow.add_point(Vector2(1.0, 1.0))
	p.scale_amount_curve = grow
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.emitting = false
	return p


## Moves a pooled node under `parent` (or keeps it under this node).
func _attach(n: Node3D, parent: Node3D) -> void:
	var want: Node = parent if parent != null else self
	if n.get_parent() != want:
		n.get_parent().remove_child(n)
		want.add_child(n)


## Fumaca do motor (T-246): baforada redonda e macia (gradiente radial que some na borda) que aparece e some aos
## poucos (cor por particula). Antes era um quadrado cinza chapado sem textura: varios juntos viravam um retangulo.
static func make_smoke_material() -> StandardMaterial3D:
	var g := Gradient.new()
	g.set_color(0, Color(1.0, 1.0, 1.0, 0.7))
	g.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	g.add_point(0.55, Color(1.0, 1.0, 1.0, 0.35))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 64
	gt.height = 64
	var m := StandardMaterial3D.new()
	m.albedo_texture = gt
	m.albedo_color = Color(0.3, 0.3, 0.33, 0.8)
	m.vertex_color_use_as_albedo = true             # color_ramp da particula: entra e some aos poucos
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	return m


func zone_point(truck: Node3D, zone: String) -> Vector3:
	return truck.global_transform * (ZONE_OFFSETS.get(zone, Vector3(0, 1, -6)) as Vector3)


## Rajada de faiscas; `force` 1..15 (m/s de impacto) define a quantidade; `scale` corta pela qualidade grafica.
## `follow`: presas a este no (andam junto com o caminhao em movimento).
func sparks(world_pos: Vector3, force: float, scale: float = 1.0, follow: Node3D = null) -> void:
	var p: CPUParticles3D = spark_pool.take() as CPUParticles3D
	p.amount = maxi(int(clampi(int(8.0 + force * 3.0), 8, 60) * scale), 4)
	p.initial_velocity_max = 10.0 + force * 0.5
	p.local_coords = follow != null
	_attach(p, follow)
	p.global_position = world_pos
	p.visible = true
	p.restart()
	p.emitting = true
	_sparks_live.append({"node": p, "t": 0.0})


## Peca quebrada: um bloco cromado que cai e fica na pista (o caminhao segue em frente).
func debris(world_pos: Vector3, vel: Vector3, size: Vector3 = Vector3(0.9, 0.4, 0.5), ttl: float = 8.0) -> void:
	var mi: MeshInstance3D = debris_pool.take() as MeshInstance3D
	mi.rotation = Vector3.ZERO
	mi.scale = size                         # the 1 m box scaled = the old BoxMesh of this size
	mi.global_position = world_pos
	mi.visible = true
	_debris.append({"node": mi, "vel": vel + Vector3(randf_range(-2, 2), randf_range(2, 5), 0), "spin": Vector3(randf_range(-6, 6), randf_range(-6, 6), randf_range(-6, 6)), "ttl": ttl, "ground": world_pos.y})


## Fumaca continua no capo; `level` 0 (nada) .. 1 (muita).
func set_smoke(index: int, truck: Node3D, level: float) -> void:
	var p: CPUParticles3D = _smoke.get(index)
	if level <= 0.05:
		if p != null:
			p.emitting = false
		return
	if p == null:
		p = smoke_pool.take() as CPUParticles3D    # T-462: made at the start (one per truck)
		p.visible = true
		_smoke[index] = p
	p.amount = int(6 + level * 26.0)
	p.emitting = true
	p.global_position = truck.global_transform * smoke_origin(truck)


## Ponto da fumaca do motor no caminhao (metros do caminhao; TruckNode sabe onde fica a grade dele).
static func smoke_origin(truck: Node3D) -> Vector3:
	if truck is TruckNode:
		return (truck as TruckNode).smoke_origin()
	return Vector3(0.0, 1.25, -11.2)


## Clarao rapido no ponto da batida (aparece por cima do bau: sem teste de profundidade). `size` em metros.
func flash(world_pos: Vector3, size: float, follow: Node3D = null) -> void:
	var mi: MeshInstance3D = flash_pool.take() as MeshInstance3D
	_attach(mi, follow)
	mi.global_position = world_pos
	mi.scale = Vector3.ONE * 0.01
	mi.visible = true
	_flashes.append({"node": mi, "t": 0.0, "size": size})


func _process(delta: float) -> void:
	for i in range(_sparks_live.size() - 1, -1, -1):
		var sp: Dictionary = _sparks_live[i]
		sp["t"] = float(sp["t"]) + delta
		if float(sp["t"]) >= SPARK_LIFE_S or not is_instance_valid(sp["node"]):
			spark_pool.give(sp["node"])
			_sparks_live.remove_at(i)
	for i in range(_flashes.size() - 1, -1, -1):
		var f: Dictionary = _flashes[i]
		var mi: MeshInstance3D = f["node"]
		f["t"] = float(f["t"]) + delta
		var k: float = float(f["t"]) / FLASH_TIME
		if k >= 1.0 or not is_instance_valid(mi):
			flash_pool.give(mi)
			_flashes.remove_at(i)
			continue
		mi.scale = Vector3.ONE * float(f["size"]) * (0.4 + 0.6 * sin(k * PI * 0.5)) * (1.0 - k * k)
	for i in range(_debris.size() - 1, -1, -1):
		var d: Dictionary = _debris[i]
		var n: Node3D = d["node"]
		var v: Vector3 = d["vel"]
		v.y -= 18.0 * delta
		n.global_position += v * delta
		if n.global_position.y < float(d["ground"]) - 0.3 + 0.2:
			n.global_position.y = float(d["ground"]) - 0.1
			v = Vector3(v.x * 0.5, absf(v.y) * 0.25 if absf(v.y) > 2.0 else 0.0, v.z * 0.7)
		d["vel"] = v
		n.rotation += (d["spin"] as Vector3) * delta * (1.0 if v.length() > 0.5 else 0.0)
		d["ttl"] = float(d["ttl"]) - delta
		if float(d["ttl"]) <= 0.0:
			debris_pool.give(n)
			_debris.remove_at(i)
