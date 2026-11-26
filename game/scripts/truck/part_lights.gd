class_name PartLights
extends RefCounted
## T-340 (pedido do Marco): o MODO das luzes (fixas, sequencial, alternado, respirando) e uma funcao de CADA PECA
## instalada que tem luz, escolhido na ficha da peca (junto da cor dos LEDs/neon), e nao mais uma secao LUZES geral da
## decoracao. Fica no estilo da peca (`part_style[id].pattern`; sem a chave = "steady"), vai no descritor da rede (o
## estilo inteiro ja vai) e e de graca. Contas puras: GameState (cliente e servidor), TruckNode e a garagem usam.
## Tambem: a cor da luz das pecas "classicas" de uma cor so que o Marco pediu (o neon de chao original), com a mesma
## grade e o mesmo preco das pecas da oficina (estilo `neon`).

const KEY := "pattern"
## Pecas classicas (sem `style: deco`) cuja luz troca de cor pela grade de luzes (DecoLightDef) -> papel da grade.
## T-340: o neon de chao original (as 4 novas da T-291 ja sao da oficina).
const RECOLOR: Dictionary = {"underglow_neon_dx": "neon"}


## A peca tem luz que pisca (LED/neon da oficina, lampada colorida classica ou o LED ligado do retrovisor)?
static func has_lights(entry: Dictionary, style: Dictionary = {}) -> bool:
	if signature_index(entry) >= 0:                 # T-382: animacao propria da peca (sem escolha de modo)
		return false
	for m in entry.get("materials_used", []):
		var n: String = String(m)
		if n == "deco_led" or n == "deco_neon":
			if PartColorRoles.has_role(entry, n):      # T-509: so o LED/neon montado de verdade (o catalogo lista a mais)
				return true
		elif LightPatterns.is_animated(n):
			return true
	return MirrorLed.has_option(entry) and MirrorLed.is_on(style)


## T-382: indice da animacao propria da peca (catalogo "light_anim": LightPatterns.SIGNATURES) ou -1.
static func signature_index(entry: Dictionary) -> int:
	return LightPatterns.signature_index(String(entry.get("light_anim", "")))


## Modo da peca (id de LightPatterns.IDS); sem escolha (ou invalido) = "steady".
static func mode_of(style: Dictionary) -> String:
	var p: String = String(style.get(KEY, ""))
	return p if p in LightPatterns.IDS else "steady"


## Indice do modo proprio da peca no shader, ou -1 se a peca segue o padrao do caminhao (sem a chave: rivais/bots,
## descritor antigo).
static func mode_index(style: Dictionary) -> int:
	var p: String = String(style.get(KEY, ""))
	return LightPatterns.IDS.find(p) if p in LightPatterns.IDS else -1


## Papel da grade de cor de luz de uma peca classica ("neon"), ou "" se ela nao troca de cor por aqui.
static func recolor_role(entry: Dictionary) -> String:
	return String(RECOLOR.get(String(entry.get("id", "")), ""))


## Lampada de fabrica de uma peca classica (1a lampada que pisca da lista de materiais).
static func factory_lamp(entry: Dictionary) -> String:
	for m in entry.get("materials_used", []):
		if LightPatterns.is_animated(String(m)):
			return String(m)
	return ""


## Luz de fabrica (id de DecoLightDef) de uma peca classica que troca de cor.
static func factory_light(entry: Dictionary) -> String:
	var ld: DecoLightDef = DecoLightDef.by_lamp(factory_lamp(entry))
	return String(ld.id) if ld != null else ""


## Pinta a luz de uma peca classica montada (antes do AccessoryGlow, que tira a cor do chao da 1a lampada).
static func recolor(node: Node3D, entry: Dictionary, style: Dictionary) -> void:
	var role: String = recolor_role(entry)
	if role == "" or String(style.get(role, "")) == "":
		return
	var ld: DecoLightDef = DecoLightDef.find(String(style[role]))
	var from: String = factory_lamp(entry)
	if ld == null or from == "" or ld.lamp == from:
		return
	AccessoryCatalog.get_instance().swap_material(node, from, ld.lamp)
