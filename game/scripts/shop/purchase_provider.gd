class_name PurchaseProvider
extends RefCounted
## T-489: the "interface" for real-money purchases, in the same model as AdProvider / GemProvider. This base class IS
## the "no billing" version (PC, editor, tests, and every build while `compra_real` is locked off): never available,
## every purchase answers "failed / unavailable", nothing is charged or delivered.
##
## Where Google Play Billing plugs in (NOT integrated, PRECISA MARCO: Play Console payments profile, products created,
## service account for the server check): a `PlayBillingProvider extends PurchaseProvider` that wraps the Godot plugin
## (godot-sdk-integrations/godot-google-play-billing, Billing Library 8+) and emits `purchase_updated` with the same
## dictionary; `current()` returns it only on Android with ShopFlags.is_on("compra_real"). The client then sends the
## token to the server (ShopActions shop_receipt), the server checks it with the Google Play Developer API and calls
## ShopPurchases.apply; only after that the client calls finish() (acknowledge / consume within 3 days).
##
## Result dictionary: {product, token, state, kind, expiry, error}
##   state in STATES; kind = "consumable" (gem pack) | "permanent" (Pass Premium) | "subscription" (VIP).

signal purchase_updated(result: Dictionary)

const STATES: Array[String] = ["purchased", "pending", "cancelled", "failed", "renewed", "expired", "refunded"]


func kind() -> String:
	return "none"


func available() -> bool:
	return false


## Opens the store's payment sheet for `product_id`. `account_hash` = obfuscated account id (Play anti-fraud).
func purchase(product_id: String, _account_hash: String = "") -> void:
	purchase_updated.emit({"product": product_id, "token": "", "state": "failed", "kind": "", "expiry": 0,
		"error": "unavailable"})


## Restore: asks the store for the purchases of this device's account (each one comes through purchase_updated).
func query_purchases() -> void:
	pass


## After the SERVER confirmed: acknowledge (permanent / subscription) or consume (gem pack) at the store.
func finish(_token: String, _consumable: bool) -> void:
	pass


## The provider of this build. Always the no-billing one in this phase (compra_real locked off).
static func current() -> PurchaseProvider:
	if ShopFlags.is_on("compra_real") and OS.get_name() == "Android":
		pass                                         # PlayBillingProvider.new() goes here (not integrated)
	return PurchaseProvider.new()
