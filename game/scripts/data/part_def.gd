class_name PartDef
extends Resource
## Peca decorativa/estrutural do caminhao (docs/BALANCEAMENTO.md). O modelo 3D vem da biblioteca de
## acessorios (`accessory_id` no catalog.json) com variantes de material opcionais.

@export var id: StringName
@export var display_key: String = ""            # chave de i18n (game/data/i18n)
@export var slot: StringName                    # front_bumper, visor, roof_lights, side_skirts, andon, ...
@export var zones: PackedStringArray = []       # zonas de dano: front, rear, left, right, roof, wheels
@export var weight_kg: float = 0.0
@export var durability: float = 0.0             # 0 = sem durabilidade (murais: riscam em vez de quebrar)
@export var fame: int = 0
@export var price: int = 0
@export var fame_required: int = 0              # Fama minima para liberar na loja
@export var accessory_id: String = ""           # id em assets/vehicles/dekotora/catalog.json
@export var variant: Dictionary = {}           # {"main": "paint_gold", "accent": "lamp_cyan"}
@export var horn: String = ""                  # som de buzina que a peca traz (audio/sfx/truck), se tiver
## T-211 (decisao 4 do Marco): so etiquetas nos dados, NAO travam a compra. "" = peca Classica (antes da T-211).
@export var rarity: StringName = &""            # comum | incomum | rara | lendaria
@export var fame_min: int = 0                   # Fama minima sugerida (informativa; quem trava e fame_required)
## T-272 (P5 do Marco): peca de fabrica de um modelo (id de BodyDef, ex.: "pinkbox"): vem de graca e instalada ao comprar
## o modelo (BodyDef.factory_parts), so cabe/aparece nele e so pode ser pega de novo (de graca) por quem tem o modelo.
@export var factory_of: String = ""
## T-313: peca EXCLUSIVA, premio da Campanha (id de RivalDef do chefe que a da, ex.: "boss_kanto_02"): nao se compra na
## loja; vem de graca na primeira vitoria contra ele (CampaignStageDef.reward_part). O chefe tambem a usa no caminhao dele.
@export var reward_of: String = ""
## T-272 etapa 3: cabines (CabCatalog, "canter" no Canter) e modelos (BodyDef) onde a peca cabe; vazio = todos. A regra
## completa (com os encaixes medidos) fica em PartRules. As etapas seguintes (grades por familia de cabine etc.) usam isto.
@export var fit_cabs: PackedStringArray = []
@export var fit_bodies: PackedStringArray = []
## T-382 (tetos raros): fora da loja por enquanto (nunca aparece na lista nem se compra; sem preco/forma de obter: economia
## congelada). So aparece onde a flag `unlock_flag` estiver ligada (PartUnlocks; hoje: o editor de rivais).
@export var shop_hidden: bool = false
@export var unlock_flag: StringName = &""
## T-382: peca EXCLUSIVA de um rival (id de RivalDef; "" = de ninguem). O editor de rivais mostra "Exclusiva de <rival>"
## e avisa quando outro rival a usa ou quando o mesmo rival tem duas exclusivas no mesmo encaixe (RivalExclusive).
@export var rival_exclusive: String = ""
## T-416: ALTERNATIVA de outra peca exclusiva do mesmo rival no mesmo encaixe (id da outra peca; "" = nenhuma). O editor
## de rivais nao avisa "duas exclusivas no mesmo encaixe" para esse par (o Marco escolhe uma das duas).
@export var alt_of: String = ""


## Dicionario usado pela simulacao (DamageModel.make_part): da mais externa para a interna = ordem da lista.
func to_sim_part() -> Dictionary:
	return DamageModel.make_part(String(id), Array(zones), weight_kg, durability, fame)
