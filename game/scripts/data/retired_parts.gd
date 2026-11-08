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


static func has(id: String) -> bool:
	return IDS.has(id)
