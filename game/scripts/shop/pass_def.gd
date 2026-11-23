class_name PassDef
extends Resource
## T-489: a season pass (docs/LOJA_PROPOSTA.md section 5). STRUCTURE ONLY: the XP system, the tracks and the screen
## are not built. The Premium track is only visual + gems and is bought with REAL MONEY ONLY, never gems (Marco, T-491:
## US$ 9,99); after level 50 each bonus level pays fixed yen (Marco's rule, T-488). Season 1 = "Festival das Lanternas",
## 8 weeks, 50 levels (Marco, T-491); the parts of each new season are made in Meshy when the season renews.
## Final prices are set by Marco in the Play Console: the cents here are references (`provisorio`).

@export var id: StringName = &""                 # "s1"
@export var display_key: String = ""
@export var duration_days: int = 0
@export var levels: int = 0
@export var xp_per_level: int = 0
@export var daily_xp_cap: int = 0
@export var last_week_multiplier: int = 1
@export var xp_win: int = 0
@export var xp_loss: int = 0
@export var xp_quick: int = 0
@export var xp_first_win_of_day: int = 0
@export var bonus_level_yen: int = 0             # after the last level: fixed yen per level (no gems, no items)
@export var premium_product_id: String = ""      # Play Console (one-time product)
@export var premium_usd_ref_cents: int = 0       # reference only (Marco, T-491: US$ 9,99)
@export var premium_brl_ref_cents: int = 0       # reference only (round R$ price, T-491: R$ 49,90 to confirm)
@export var free_track: Array[Dictionary] = []   # [{level, kind, id, amount}] (empty until Marco decides, 5.3)
@export var premium_track: Array[Dictionary] = []
@export var provisorio: bool = true


func entitlement_key() -> String:
	return "pass:%s:premium" % String(id)
