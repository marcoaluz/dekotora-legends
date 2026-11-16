class_name RetiredParts
extends RefCounted
## Pecas que SAIRAM do jogo. Os .tres, os modelos e as miniaturas continuam no projeto (precos para o reembolso, saves
## antigos, rede), mas a loja, a garagem, os bots, os rivais e a montagem nao usam mais. Perfil antigo com uma delas:
## reembolso do preco CHEIO em ¥ e a peca sai do perfil, das montagens guardadas e do caminhao (GameState._retire_old_parts;
## decisoes em docs/DECISOES.md).
##  - T-215: pecas antigas de teto da cabine (ficavam na frente do deque novo).
##  - T-272 etapa 3 (pedido do Marco + P1-P4 da auditoria): para-choque cromado em degraus e asa dourada, ornamento
##    frontal, frisos laterais, caixa lateral (as 3), ornamento lateral, murais "raios" e "sol e ondas", ornamento do bau,
##    lanternas traseiras (as 2), para-barro e ornamento traseiro.
##  - T-339 (Marco: "Andon painel ta errado"): o "Andon painel grande" ficava na lista do Deque frontal mas montava no painel
##    de tras do bau; as placas do teto da carga (lugar `cargo_sign`) ficam no lugar dele.
##  - T-389: 11 pecas classicas com substituta da oficina (lista T389; essas sao TROCADAS, nao so tiradas).

const IDS: Array[String] = ["roof_lights_row", "roof_lights_crown", "roof_marker_small_lamps", "marker_crown_dx",
	"antenna_decor_mount", "roof_light_frame_halo", "fumi_wing", "andon_kanji", "andon_ichiban_dx",
	# T-272 etapa 3
	"fb_chrome_steps", "fb_gold_wing", "front_crest_ornament", "side_trim_set", "side_box_decor", "kw_fuel_tank",
	"jac_toolbox", "side_ornament_wave", "mural_lightning", "mural_waves", "roof_torii_ornament", "rear_lamp_cluster",
	"rear_tail_bar_dx", "mudflap_designed", "rear_ornament_metal",
	# T-339
	"andon_big_panel"]
## Encaixes que so essas pecas usavam (somem da garagem junto).
const SLOTS: Array[String] = ["roof_lights", "roof_frame", "roof_ornament", "roof_wing",
	# T-272 etapa 3
	"front_ornament", "side_trim", "side_box", "side_ornament", "body_ornament", "rear_lamps", "mudflaps", "rear_ornament"]
## Pecas retiradas na T-272 etapa 3 (o aviso da garagem fala de "pecas antigas" em geral; os testes usam esta lista).
const T272: Array[String] = ["fb_chrome_steps", "fb_gold_wing", "front_crest_ornament", "side_trim_set", "side_box_decor",
	"kw_fuel_tank", "jac_toolbox", "side_ornament_wave", "mural_lightning", "mural_waves", "roof_torii_ornament",
	"rear_lamp_cluster", "rear_tail_bar_dx", "mudflap_designed", "rear_ornament_metal"]
## T-389 (decisao 1 do Marco, opcao a, docs/AUDITORIA_PECAS.md secao 11): pecas CLASSICAS (ponto fixo, tamanho de uma
## cabine so) que ja tem substituta melhor da oficina (encaixe medido por caminhao). Saem da loja como as outras daqui,
## mas o perfil NAO perde o caminhao: LegacyParts troca a peca pela substituta em toda montagem (em uso, guardadas e
## modelos salvos), da a substituta de graca onde ela estava montada e devolve o preco cheio da classica (uma vez so,
## registrado no perfil). id -> substitutas em ordem de preferencia (vale a 1a que cabe no caminhao; nenhuma = a 1a).
## Todas no MESMO encaixe da classica. Ficaram de fora (sem substituta no mesmo encaixe ou aceitaveis): os 5 degraus
## (`steps`; T-429: viraram pecas da oficina com o MESMO id, so o modelo mudou, encaixe medido) e as 6 rodas/calotas.
const T389: Dictionary = {
	"kw_bumper": ["fb_smooth_chrome", "fb_wrap_chrome"],
	"kw_grille": ["grille_rad_chrome", "grille_panel_louver", "grille_bars_led"],
	"grille_frame_chrome": ["grille_bars_led", "grille_panel_louver", "grille_rad_chrome"],
	"kw_visor": ["visor_chrome_v", "visor_lamp_row"],
	"visor_basic": ["visor_single_line", "visor_chrome_v"],
	"visor_gold_lights": ["visor_lamp_row", "visor_neon_frame"],
	"skirt_chrome": ["skirt_chrome_rails", "skirt_neon_twin"],
	"skirt_light_bar": ["skirt_neon_twin", "skirt_chrome_rails"],
	"side_bumper_dx": ["skirt_chrome_rails", "skirt_neon_twin"],
	"underglow_neon_dx": ["underglow_tube", "underglow_dash", "underglow_twin", "underglow_led"],
	"kw_exhaust_stacks": ["stack_neon_twin", "stack_j_amber", "stack_side_triple"],
}


static func has(id: String) -> bool:
	return IDS.has(id) or T389.has(id)


## T-389: a peca saiu com substituta (LegacyParts troca em vez de so tirar).
static func has_substitute(id: String) -> bool:
	return T389.has(id)
