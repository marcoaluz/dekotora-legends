class_name VipDef
extends Resource
## T-489: the VIP subscription (docs/LOJA_PROPOSTA.md section 6). STRUCTURE ONLY: no benefit is built. Convenience only
## (never yen, Fame, tank or XP). The benefit list and the price wait for Marco (question 9.9): `provisorio`.
## Auto-throttle is NOT a VIP benefit (free for everyone, T-488).

const ENTITLEMENT := "vip"

@export var product_id: String = ""              # Play Console subscription
@export var usd_ref_cents_month: int = 0         # reference only (proposal US$ 2,99)
@export var benefits: PackedStringArray = []     # ids: second_mechanic, daily_repair_voucher, extra_presets, ...
@export var extra_presets: int = 0
@export var provisorio: bool = true
