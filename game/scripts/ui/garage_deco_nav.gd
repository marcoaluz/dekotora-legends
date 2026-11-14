class_name GarageDecoNav
extends RefCounted
## Navegacao da aba DECORACAO da garagem (T-177). Antes era uma lista unica de ~2.700 unidades: pintura, luzes e
## 4 cartoes de adesivo vinham antes das PECAS, e os 28 encaixes ficavam a 3 telas de rolagem no celular.
## T-177 (antes da T-271):
##  - uma barra fixa (fora da rolagem, logo abaixo das abas) com PECAS / PINTURA / LUZES / ADESIVOS;
##  - em PECAS os encaixes vem primeiro, agrupados por lugar do caminhao (frente, teto, laterais, traseira),
##    em 2 colunas de botoes; o resumo (destaque, massa, protecao) fica no fim.

## T-271: a tela usa GarageCategories (abas, subcategorias e cartoes); aqui ficam so os lugares dos encaixes.
## Lugar do caminhao -> encaixes (mesma ordem do GameState.SLOT_ORDER). Encaixe fora daqui cai em "other".
const AREAS: Array = [
	["front", ["front_bumper", "front_lip", "grille", "front_trim", "aux_lights", "plate_front", "mirror_stay", "interior",
			"int_seat", "int_wheel", "int_cluster", "int_console", "int_hang", "int_shift"]],   # T-416: interior da cabine (na loja)   # T-272 e6: placa da frente   # T-272 e3: front_ornament saiu   # T-234: interior
	["roof", ["visor", "andon", "roof_box", "rocket", "box_light_top", "roof_paint", "cargo_sign", "horn"]],   # T-339: placas do teto da carga   # T-234: buzina no topo da carga   # T-232: pintura do teto          # T-231: foguete e contorno do teto do bau                       # T-215: roof_lights/frame/ornament/wing sairam (RetiredParts)
	# T-272 etapa 3: body_ornament, side_trim, side_box, side_ornament, rear_lamps, mudflaps e rear_ornament sairam (RetiredParts)
	["side", ["exhaust_stacks", "ladder", "side_skirts", "underglow", "fenders", "steps", "mural", "gate_r", "gate_l", "box_light_r", "box_light_l",
			"hubcaps"]],
	["rear", ["rear_bumper", "plate", "box_light_rear", "rear_paint", "gate_rear", "dump_cover"]],   # T-283: tampa de tras, lona da cacamba   # T-232; T-272 e6: contorno da porta de tras
]


## Lugar do caminhao do encaixe (front | roof | side | rear | other).
static func area_of(slot: String) -> String:
	for a in AREAS:
		if slot in (a[1] as Array):
			return String(a[0])
	return "other"
