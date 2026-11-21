class_name GemProvider
extends RefCounted
## T-434: HOOK of the gem time shortcuts (refuel, rush_repair). T-489: the balance now comes from the wallet (Wallet,
## profile.wallet) and the prices from the shop catalog (data/shop/catalog.tres, PROPOSAL), both only with the
## `loja_gemas` switch on (ShopFlags; off = 0 and "unavailable", exactly as before). The client never spends here:
## spend() keeps answering "unavailable"; when the shortcuts are built, the server spends them (Wallet.spend_gems,
## daily cap ShopCatalog.gem_shortcuts_per_day) like a purchase (P64).
## T-488 / T-489: NO "recover_pay" with gems (it would turn gems into yen). Getting a race payment back stays an ad
## use only (AdProvider.USES).

const USES: Array[String] = ["rush_repair", "refuel"]


## Gems of the profile (0 with the switch off or without a profile).
static func balance(profile: Dictionary = {}) -> int:
	if profile.is_empty() or not ShopFlags.is_on("loja_gemas"):
		return 0
	return Wallet.gems(profile)


## Gems a use would cost (0 = not priced / switch off). ctx.rarity for rush_repair.
static func cost(use: String, ctx: Dictionary = {}) -> int:
	if not use in USES or not ShopFlags.is_on("loja_gemas"):
		return 0
	return ShopCatalog.main().shortcut_gems(use, String(ctx.get("rarity", "")))


static func available(_use: String) -> bool:
	return false


static func spend(use: String, _ctx: Dictionary = {}) -> Dictionary:
	return {"ok": false, "reason": "unavailable", "use": use}
