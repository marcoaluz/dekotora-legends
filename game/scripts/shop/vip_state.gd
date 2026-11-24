class_name VipState
extends RefCounted
## T-496: what the VIP gives THIS profile now (pure: only the profile Dictionary; client, server and tests run the same).
## VIP = the `vip` switch on (ShopFlags) AND the entitlement "vip" active in the wallet (the server's copy: the client
## never writes it, Wallet.keep_server_copy). Switch off = no benefit anywhere, exactly the game before T-496.
## Cancelled / not renewed (entitlement expired or revoked) = every benefit stops; what was received stays (6.2).
##
## Numbers come from data/shop/vip.tres (VipDef) and data/shop/catalog.tres; nothing here writes the profile, except
## the badge preference (a look of the player's own Profile, kept in profile.perfil like the avatar).

const BADGE_OFF_KEY := "vip_badge_off"           # profile.perfil: true = the player hid the badge


static func on() -> bool:
	return ShopFlags.is_on("vip")


static func def() -> VipDef:
	return ShopCatalog.main().vip


static func active(p: Dictionary) -> bool:
	return on() and Wallet.has_entitlement(p, VipDef.ENTITLEMENT)


## Has this benefit now (VIP active and the benefit listed in vip.tres).
static func has(p: Dictionary, benefit: String) -> bool:
	var d: VipDef = def()
	return active(p) and d != null and d.benefits.has(benefit)


## "off" (switch off) | "none" (never subscribed) | "active" | "expired" (ended / not renewed) | "revoked" (refund).
static func status(p: Dictionary) -> String:
	if not on():
		return "off"
	if active(p):
		return "active"
	var e: Variant = (Wallet.ensure(p)["ent"] as Dictionary).get(VipDef.ENTITLEMENT, null)
	if not (e is Dictionary):
		return "none"
	var st: String = String((e as Dictionary).get("state", ""))
	return "revoked" if st == "revoked" else "expired"


## Unix time the current period ends (0 = unknown / not active).
static func until(p: Dictionary) -> int:
	var e: Variant = (Wallet.ensure(p)["ent"] as Dictionary).get(VipDef.ENTITLEMENT, null)
	return int((e as Dictionary).get("until", 0)) if e is Dictionary else 0


# ---------------------------------------------------------------- numbers of each benefit

## Mechanics of the free repair shop (1 without VIP).
static func mechanics(p: Dictionary) -> int:
	return maxi(def().mechanics, 1) if has(p, "second_mechanic") else 1


## Extra saved builds of each kind (cab / body) on top of ProfileBuilds.MAX_PRESETS.
static func extra_presets(p: Dictionary) -> int:
	return maxi(def().extra_presets, 0) if has(p, "extra_presets") else 0


## Days between name changes: VIP 7 (weekly), everyone else the catalog's 30.
static func rename_cooldown_days(p: Dictionary) -> int:
	if has(p, "weekly_rename") and def().rename_cooldown_days > 0:
		return def().rename_cooldown_days
	return maxi(ShopCatalog.main().rename_cooldown_days, 0)


static func vouchers_per_day(p: Dictionary) -> int:
	return maxi(def().vouchers_per_day, 0) if has(p, "daily_repair_voucher") else 0


## The voucher works on this part's rarity (common / uncommon, vip.tres). A part without rarity gets the one the repair
## shop uses for it (Economy.rarity_of: by price), so the voucher and the wait agree.
static func voucher_part_ok(part: PartDef) -> bool:
	var d: VipDef = def()
	if d == null or part == null:
		return false
	var r: String = String(ShopCatalog.main().rarity_alias.get(String(part.rarity), String(part.rarity)))
	r = Economy.rarity_of(r, part.price, EcoGame.params())
	return d.voucher_rarities.has(r)


static func photo_mode(p: Dictionary) -> bool:
	return has(p, "photo_mode")


# ---------------------------------------------------------------- monthly visual

## "2026-12" for a unix time (the server's calendar day, same clock as the daily counters).
static func month_of(now_s: int) -> String:
	return TimeProvider.day_of(now_s).substr(0, 7)


## Part id of this month's visual ("" = none announced for the month).
static func monthly_item(now_s: int) -> String:
	var d: VipDef = def()
	return String(d.monthly_items.get(month_of(now_s), "")) if d != null else ""


# ---------------------------------------------------------------- badge

## The badge shows: VIP with the badge benefit and the player did not hide it.
static func badge_shown(p: Dictionary) -> bool:
	return has(p, "badge") and not badge_hidden(p)


static func badge_hidden(p: Dictionary) -> bool:
	return bool(ProfileInfo.data(p).get(BADGE_OFF_KEY, false))


static func set_badge_hidden(p: Dictionary, hidden: bool) -> void:
	ProfileInfo.data(p)[BADGE_OFF_KEY] = hidden
