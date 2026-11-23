class_name VipDef
extends Resource
## T-489: the VIP subscription (docs/LOJA_PROPOSTA.md section 6). STRUCTURE ONLY: no benefit is built. Convenience only
## (never yen, Fame, tank or XP). Benefits decided by Marco (T-491): +1 truck slot (cancelled = the player picks which
## truck gets locked), auto-throttle in ONLINE races (offline modes already have it for everyone), daily repair voucher,
## name change without the 30-day wait (1 per week), photo mode. The price is still a proposal (US$ 2,99 / R$ 14,90,
## to confirm): `provisorio`. "Ad reward without the ad" stays out: the game has no ads.

const ENTITLEMENT := "vip"
## Every benefit id a VipDef may list (T-491). auto_throttle_online = only ONLINE races (offline is free for all).
const BENEFITS: Array[String] = ["extra_truck_slot", "auto_throttle_online", "daily_repair_voucher", "weekly_rename",
	"photo_mode", "second_mechanic", "extra_presets", "monthly_visual", "badge"]

@export var product_id: String = ""              # Play Console subscription
@export var usd_ref_cents_month: int = 0         # reference only (proposal US$ 2,99, to confirm)
@export var brl_ref_cents_month: int = 0         # reference only (proposal R$ 14,90, to confirm)
@export var benefits: PackedStringArray = []     # ids: BENEFITS
@export var extra_presets: int = 0
@export var extra_truck_slots: int = 0           # T-491: VIP = +1 truck slot (3 -> 4)
@export var rename_cooldown_days: int = 0        # T-491: VIP renames without the 30-day wait, 1 per week (7)
@export var provisorio: bool = true
