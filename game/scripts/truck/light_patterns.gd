class_name LightPatterns
extends RefCounted
## Padroes de pisca das luzinhas de marcacao (fileiras do bau, cabine, andon, pecas). Um unico ShaderMaterial por cor
## (sem luz real, sem script por lampada): o padrao e calculado no shader pela posicao da lampada no modelo, entao o
## custo e o mesmo de um material comum. T-340: o modo e de CADA PECA (ficha da peca na garagem, estilo `pattern`,
## PartLights); `profile["light_pattern"]` ficou so como padrao do caminhao (luzes do modelo e peca sem modo proprio;
## rivais/bots usam um por caminhao).

const IDS: Array[String] = ["steady", "sequential", "alternate", "breathing"]
## T-340: o calculo do padrao (0..1 de brilho), igual nas lampadas e na mancha do neon de chao (AccessoryGlow), para a
## onda do chao correr junto com a do tubo. `lp` = posicao no espaco da malha (m). Sequencial: onda correndo ao longo do
## comprimento (z) que tambem abre do centro para as pontas (|x|): numa peca larga (deque, viseira) a luz "corre" de lado.
## Alternado: blocos de 0,45 m ao longo de z, trocando tambem de um lado para o outro (x > 0,25 m: o meio de 50 cm fica
## com a esquerda, para um tubo fino nao ser cortado ao meio).
const PATTERN_FN := """
float pattern_k(int pattern, vec3 lp, float t) {
	if (pattern == 1) {
		float ph = fract((lp.z + abs(lp.x)) * 0.55 - t * 0.7);
		return 0.1 + 0.9 * smoothstep(0.0, 0.12, ph) * (1.0 - smoothstep(0.12, 0.42, ph));
	} else if (pattern == 2) {
		float grp = mod(floor(lp.z * 2.2) + (lp.x > 0.25 ? 1.0 : 0.0), 2.0);
		float phase = step(0.5, fract(t * 0.9));
		return mix(0.1, 1.0, 1.0 - abs(grp - phase));
	} else if (pattern == 3) {
		return 0.18 + 0.82 * (0.5 + 0.5 * sin(t * 2.2));
	}
	return 1.0;
}
"""
## T-382: animacoes PROPRIAS de uma peca (catalogo "light_anim"; tetos raros), alem dos 4 modos. Leem a FASE de cada
## elemento na UV.x (0..1, gravada no Blender: blender/scripts/accessories/roof_t382.py), nao a posicao: a mesma conta vale
## em qualquer cabine/escala. Indices 4+ no shader; a peca com assinatura nao tem escolha de modo (PartLights.has_lights).
##  wave     (torii): uma crista de luz corre pela fileira de lanternas, de um lado ao outro;
##  sequence (leque): tudo apagado um instante, os paineis acendem um depois do outro, ficam acesos e apagam juntos;
##  tiers    (pagode): cada andar "respira" na sua fase (de baixo para cima).
const SIGNATURES: Dictionary = {"wave": 4, "sequence": 5, "tiers": 6}
const SIGNATURE_FN := """
float signature_k(int pattern, float ph, float t) {
	if (pattern == 4) {
		float x = fract(ph * 0.85 - t * 0.45);
		return 0.12 + 0.88 * smoothstep(0.0, 0.10, x) * (1.0 - smoothstep(0.10, 0.45, x));
	} else if (pattern == 5) {
		float c = fract(t * 0.30) * 1.6 - 0.2;
		return mix(0.12, 1.0, step(ph, c));
	} else if (pattern == 6) {
		return 0.22 + 0.78 * (0.5 + 0.5 * sin(t * 1.9 - ph * 4.2));
	}
	return 1.0;
}
"""
## Materiais de luz que piscam; lamp_red (lanterna/freio) e lamp_white (farol) ficam fixos.
const ANIMATED: Array[String] = ["lamp_amber", "lamp_yellow", "lamp_pink", "lamp_cyan", "lamp_green", "lamp_blue", "lamp_violet",
	"lamp_orange", "lamp_ice", "lamp_lime", "lamp_ruby"]
## T-231: luzes que acendem a noite mas NAO piscam (lanterna das pecas da traseira); de dia ficam vermelho-escuro.
const STEADY_LIT: Array[String] = ["lamp_tail"]
const STEADY_FLOOR: float = 0.3
## T-214: sufixo do material de LED com lente (DecoStyle): o shader desenha a lente pela UV 0..1 de cada LED.
const LENS_SUFFIX := "@lens"
## T-239: freio = todas as luzes ficam vermelhas e fixas (sem padrao). BRAKE_LEVEL = brilho minimo com o freio (de dia as
## luzes estao apagadas em 0,12: freando elas acendem de verdade); a lanterna (STEADY_LIT) ainda ganha BRAKE_GAIN.
const BRAKE_COLOR := Color(1.0, 0.07, 0.04)
const BRAKE_LEVEL: float = 0.75
const BRAKE_GAIN_TAIL: float = 1.5

const SHADER_HEAD := """
shader_type spatial;
render_mode unshaded;
"""
const SHADER_BODY := """
uniform vec4 base_color : source_color = vec4(1.0, 0.7, 0.2, 1.0);
uniform float energy = 1.5;
uniform int pattern = 0;          // 0 fixas, 1 sequencial, 2 alternado, 3 respirando
uniform float level = 1.0;        // brilho geral: 1 noite/tunel, ~0.4 previa de dia, ~0.12 apagadas
uniform float speed = 1.0;
uniform float lens = 0.0;         // T-214: LED com lente (UV 0..1 por LED): centro forte, borda mais escura
uniform float floor_level = 0.0;  // T-231: brilho minimo (lanterna: lente vermelha de dia)
uniform float brake = 0.0;        // T-239: 0..1 freio (cor vai para brake_color, padrao para fixo, brilho sobe)
uniform vec4 brake_color : source_color = vec4(1.0, 0.07, 0.04, 1.0);
uniform float brake_level = 0.75;
uniform float brake_gain = 1.0;
varying vec3 lp;

void vertex() {
	lp = VERTEX;
}

void fragment() {
	// 0 fixas; 1 sequencial (onda correndo); 2 alternado (dois grupos trocando); 3 respirando (tudo junto, devagar)
	float k = pattern >= 4 ? signature_k(pattern, UV.x, TIME * speed) : pattern_k(pattern, lp, TIME * speed);
	if (lens > 0.5) {
		float d = length(UV - vec2(0.5));
		k *= mix(1.3, 0.42, smoothstep(0.10, 0.52, d));
	}
	float lv = max(level, floor_level);
	lv = mix(lv, max(lv, brake_level) * brake_gain, brake);
	k = mix(k, max(k, 1.0), brake);
	ALBEDO = mix(base_color.rgb, brake_color.rgb, brake) * energy * lv * k;
}
"""

static var _shader: Shader


## Codigo do shader das lampadas (cabecalho + funcao do padrao + corpo).
static func shader_code() -> String:
	return SHADER_HEAD + PATTERN_FN + SIGNATURE_FN + SHADER_BODY


## T-382: indice da animacao propria (SIGNATURES) ou -1.
static func signature_index(anim: String) -> int:
	return int(SIGNATURES.get(anim, -1))


## T-382: a MESMA conta do SIGNATURE_FN em GDScript (testes e sondas: o shader nao roda sem tela). Mude os dois juntos.
static func signature_k(pattern: int, ph: float, t: float) -> float:
	if pattern == 4:
		var x: float = _fract(ph * 0.85 - t * 0.45)
		return 0.12 + 0.88 * smoothstep(0.0, 0.10, x) * (1.0 - smoothstep(0.10, 0.45, x))
	elif pattern == 5:
		var c: float = _fract(t * 0.30) * 1.6 - 0.2
		return lerpf(0.12, 1.0, 0.0 if c < ph else 1.0)
	elif pattern == 6:
		return 0.22 + 0.78 * (0.5 + 0.5 * sin(t * 1.9 - ph * 4.2))
	return 1.0


static func _fract(x: float) -> float:
	return x - floorf(x)


## Indice do padrao no shader (0 fixas ... 3 respirando); id desconhecido = 0.
static func index_of(id: String) -> int:
	return maxi(IDS.find(id), 0)


static func make_material(src: Material) -> ShaderMaterial:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = shader_code()
	var col := Color(1.0, 0.7, 0.2)
	if src is BaseMaterial3D:
		var b: BaseMaterial3D = src as BaseMaterial3D
		col = b.emission if b.emission_enabled else b.albedo_color
	var m := ShaderMaterial.new()
	m.shader = _shader
	m.set_shader_parameter("base_color", col)
	m.set_shader_parameter("energy", 1.6)
	if src != null and src.resource_name.ends_with(LENS_SUFFIX):
		m.set_shader_parameter("lens", 1.0)
	if src != null and is_steady_lit(src.resource_name):
		m.set_shader_parameter("lens", 1.0)
		m.set_shader_parameter("floor_level", STEADY_FLOOR)
		m.set_shader_parameter("brake_gain", BRAKE_GAIN_TAIL)
	m.set_shader_parameter("brake_color", BRAKE_COLOR)
	m.set_shader_parameter("brake_level", BRAKE_LEVEL)
	return m


## Luz que acende a noite sem piscar (T-231)?
static func is_steady_lit(name: String) -> bool:
	return STEADY_LIT.has(base_name(name))


## Nome sem o sufixo da lente ("lamp_cyan@lens" -> "lamp_cyan").
static func base_name(name: String) -> String:
	return name.trim_suffix(LENS_SUFFIX)


## Material de luz que pisca (com ou sem lente)?
static func is_animated(name: String) -> bool:
	return ANIMATED.has(base_name(name))


static func label_key(id: String) -> String:
	return "lights." + id
