class_name GemPackDef
extends Resource
## T-489: a gem pack sold for real money (docs/LOJA_PROPOSTA.md section 4). Data only; numbers are a PROPOSAL
## (`provisorio = true`) until Marco decides. The price the player sees always comes from Google Play (in R$): here only
## a dollar reference for the docs. Fixed content, shown before buying: nothing random.

@export var id: StringName = &""
@export var display_key: String = ""            # i18n
@export var store_product_id: String = ""       # product id in the Play Console (consumable)
@export var gems: int = 0                       # base gems
@export var bonus: int = 0                      # bonus gems (always gems, never yen)
@export var usd_ref_cents: int = 0              # reference only (Marco's scale: 100 gems = US$ 0,99)
@export var brl_ref_cents: int = 0              # reference only: round R$ price (Marco, T-491); the final one is the Play's
@export var one_per_account: bool = false       # starter pack
@export var hidden_for_minors: bool = false     # never shown to 13-17 (Marco, T-491: the R$ 250 pack)
@export var extra_items: PackedStringArray = [] # fixed items that come with it (part ids; none exist yet)
@export var provisorio: bool = true


func total_gems() -> int:
	return gems + bonus
