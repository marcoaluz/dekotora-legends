class_name AccessoryGlow
extends RefCounted
## Luz das pecas deluxe (T-172) que acompanha dia/noite, sem luz real (barato no celular):
## - materiais "glow_*" (quadrado no chao do neon de chao / luz de cortesia do estribo) viram um shader ADITIVO que
##   desenha a mancha de luz pela UV (sem textura); a cor vem da primeira lampada da peca (lamp_*), entao trocar o neon
##   para rosa na variante pinta o chao de rosa;
## - materiais "acrylic_*" (face do andon) mantem a textura e so mudam a forca da emissao.
## A forca segue TruckNode.set_lights_on (1 noite/tunel, 0,4 previa de dia, 0,12 apagadas). So muda uniformes: nada de
## recompilar shader no meio da corrida. Um por caminhao (TruckNode.glow).

## T-340: a mancha segue o MODO de pisca da peca (fixas, sequencial, alternado, respirando) pela mesma conta das
## lampadas (LightPatterns.PATTERN_FN, posicao no espaco da malha): no neon de chao a onda do sequencial corre no asfalto
## junto com a do tubo. Freando fica fixa (como as lampadas).
const FLOOR_HEAD := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
"""
const FLOOR_BODY := """
uniform vec4 color : source_color = vec4(0.13, 0.9, 1.0, 1.0);
uniform float level = 1.0;
uniform float energy = 1.3;
uniform int pattern = 0;
uniform float brake = 0.0;
varying vec3 lp;
void vertex() {
	lp = VERTEX;
}
void fragment() {
	float across = exp(-pow(UV.x - 0.5, 2.0) / (2.0 * 0.16 * 0.16));
	float along = clamp(min(UV.y, 1.0 - UV.y) * 6.0, 0.0, 1.0);
	// so a posicao ao longo do caminhao (x = 0): frente de onda reta e alternado em blocos, sem tabuleiro na largura
	float k = mix(max(pattern_k(pattern, vec3(0.0, lp.y, lp.z), TIME), 0.12), 1.0, brake);
	ALBEDO = color.rgb * energy * across * along * level * k;
}
"""
## Forca minima da face de acrilico com as luzes apagadas (de dia ainda parece um letreiro de acrilico).
const ACRYLIC_MIN: float = 0.25
## De dia o chao quase nao mostra o neon (0,12 x 0,35).
const FLOOR_DAY_CUT: float = 0.35

static var _shader: Shader

var level: float = 1.0
## T-340: padrao do caminhao (indice LightPatterns) para as pecas sem modo proprio.
var pattern: int = 0
var _floor_mats: Dictionary = {}        # "corhtml|grupo" -> ShaderMaterial (grupo "" = segue o caminhao; "p2" = modo da peca)
var _brake: float = 0.0
var _acrylic: Array[StandardMaterial3D] = []
var _acrylic_base: Array[float] = []


static func is_glow(name: String) -> bool:
	return name.begins_with("glow_")


static func is_acrylic(name: String) -> bool:
	return name.begins_with("acrylic_")


## Codigo do shader da mancha no chao.
static func floor_code() -> String:
	return FLOOR_HEAD + LightPatterns.PATTERN_FN + FLOOR_BODY


## Troca os materiais glow_*/acrylic_* abaixo de `root` (chame DEPOIS da variante e ANTES do LightPatterns, que tira
## o nome dos materiais das lampadas). `part_mode` (T-340) = indice do modo proprio da peca; -1 = segue o caminhao.
func apply(root: Node, part_mode: int = -1) -> void:
	var lamp: Color = _lamp_color(root)
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		if m.mesh == null:
			continue
		for s in m.mesh.get_surface_count():
			var cur: Material = m.get_active_material(s)
			if cur == null:
				continue
			var n: String = cur.resource_name
			if is_glow(n):
				var col: Color = lamp
				if col.a <= 0.0:
					col = (cur as BaseMaterial3D).emission if cur is BaseMaterial3D else Color(0.13, 0.9, 1.0)
				m.set_surface_override_material(s, _floor_material(col, part_mode))
				m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			elif is_acrylic(n) and cur is StandardMaterial3D:
				var dup: StandardMaterial3D = (cur as StandardMaterial3D).duplicate() as StandardMaterial3D
				dup.emission_enabled = true
				_acrylic.append(dup)
				_acrylic_base.append(maxf(dup.emission_energy_multiplier, 1.0))
				m.set_surface_override_material(s, dup)
	set_level(level)


func set_level(l: float) -> void:
	level = l
	var fl: float = l if l >= 0.39 else l * FLOOR_DAY_CUT
	for mat in _floor_mats.values():
		(mat as ShaderMaterial).set_shader_parameter("level", fl)
	for i in _acrylic.size():
		_acrylic[i].emission_energy_multiplier = _acrylic_base[i] * lerpf(ACRYLIC_MIN, 1.0, clampf(l, 0.0, 1.0))


## T-239: freio = a mancha de luz no chao fica vermelha (e fixa, T-340) junto com as lampadas (0..1).
func set_brake(b: float) -> void:
	_brake = b
	for key in _floor_mats:
		var base := Color.html(String(key).get_slice("|", 0))
		var sm: ShaderMaterial = _floor_mats[key]
		sm.set_shader_parameter("color", base.lerp(LightPatterns.BRAKE_COLOR, b))
		sm.set_shader_parameter("brake", b)


## T-340: padrao do caminhao (indice) nas manchas das pecas SEM modo proprio.
func set_pattern(idx: int) -> void:
	pattern = idx
	for key in _floor_mats:
		if String(key).get_slice("|", 1) == "":
			(_floor_mats[key] as ShaderMaterial).set_shader_parameter("pattern", idx)


## Modo (indice) da mancha de uma peca montada (testes): -1 = nenhuma mancha.
static func floor_mode(root: Node) -> int:
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		for s in (m.mesh.get_surface_count() if m.mesh != null else 0):
			var mat: Material = m.get_active_material(s)
			if mat is ShaderMaterial and mat.resource_name == "glow_floor":
				return int((mat as ShaderMaterial).get_shader_parameter("pattern"))
	return -1


func floor_level() -> float:
	if _floor_mats.is_empty():
		return -1.0
	return float((_floor_mats.values()[0] as ShaderMaterial).get_shader_parameter("level"))


func _floor_material(col: Color, part_mode: int = -1) -> ShaderMaterial:
	var key: String = col.to_html(false) + "|" + ("" if part_mode < 0 else "p%d" % part_mode)
	if _floor_mats.has(key):
		return _floor_mats[key]
	if _shader == null:
		_shader = Shader.new()
		_shader.code = floor_code()
	var sm := ShaderMaterial.new()
	sm.shader = _shader
	sm.resource_name = "glow_floor"
	sm.set_shader_parameter("color", col.lerp(LightPatterns.BRAKE_COLOR, _brake))
	sm.set_shader_parameter("brake", _brake)
	sm.set_shader_parameter("pattern", pattern if part_mode < 0 else part_mode)
	sm.set_shader_parameter("level", level if level >= 0.39 else level * FLOOR_DAY_CUT)
	_floor_mats[key] = sm
	return sm


## Cor da primeira lampada animada da peca (lamp_cyan, lamp_pink...); alfa 0 = nenhuma.
static func _lamp_color(root: Node) -> Color:
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		if m.mesh == null:
			continue
		for s in m.mesh.get_surface_count():
			var cur: Material = m.get_active_material(s)
			if cur is BaseMaterial3D and LightPatterns.is_animated(cur.resource_name):   # T-291: LED com lente (lamp_x@lens) tambem
				var b: BaseMaterial3D = cur as BaseMaterial3D
				return b.emission if b.emission_enabled else b.albedo_color
	return Color(0, 0, 0, 0)
