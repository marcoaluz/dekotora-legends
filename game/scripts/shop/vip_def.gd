class_name VipDef
extends Resource
## T-489: the VIP subscription (docs/LOJA_PROPOSTA.md section 6). Convenience only (never yen, Fame, tank or XP).
## Benefits decided by Marco (T-491): +1 truck slot (cancelled = the player picks which truck gets locked; T-493),
## auto-throttle in ONLINE races (offline modes have it for everyone; T-465), daily repair voucher, name change without
## the 30-day wait (1 per week), photo mode, 2nd mechanic, +5 saved builds, 1 visual per month, badge. Price (Marco,
## T-491): R$ 14,99 per month, US$ 2,99 as reference; the final one is set in the Play Console (`provisorio`).
## "Ad reward without the ad" stays out: the game has no ads.
## T-496: the benefits are built (VipState = rules, VipPerks = the server's counters, VipActions = server actions),
## all behind the `vip` switch (ShopFlags, off). Cancelled / not renewed = every benefit stops (6.2); what was already
## received stays.

const ENTITLEMENT := "vip"
## Every benefit id a VipDef may list (T-491). auto_throttle_online = only ONLINE races (offline is free for all).
const BENEFITS: Array[String] = ["extra_truck_slot", "auto_throttle_online", "daily_repair_voucher", "weekly_rename",
	"photo_mode", "second_mechanic", "extra_presets", "monthly_visual", "badge"]

@export var product_id: String = ""              # Play Console subscription
@export var usd_ref_cents_month: int = 0         # reference only (US$ 2,99, Marco T-491)
@export var brl_ref_cents_month: int = 0         # reference only (Marco, T-491: R$ 14,99)
@export var benefits: PackedStringArray = []     # ids: BENEFITS
@export var extra_presets: int = 0
@export var extra_truck_slots: int = 0           # T-491: VIP = +1 truck slot (3 -> 4)
@export var rename_cooldown_days: int = 0        # T-491: VIP renames without the 30-day wait, 1 per week (7)
## T-496: mechanics in the free repair shop with VIP (1 without; LOJA_PROPOSTA 6.1: 2 parts at the same time).
@export var mechanics: int = 2
## T-496: "finish repair now" vouchers per day (Marco: 1) for these rarities only (Marco: common / uncommon). Each one
## counts in the daily cap of gem shortcuts (ShopCatalog.gem_shortcuts_per_day = 2).
@export var vouchers_per_day: int = 1
@export var voucher_rarities: PackedStringArray = []
## T-496: the visual item of each month ("YYYY-MM" -> part id; fixed and announced at the start of the month). Only
## parts that are pure looks (no slot above the yen shop: ShopRules.neutral). PROPOSAL: Marco picks the real list.
@export var monthly_items: Dictionary = {}
@export var provisorio: bool = true
