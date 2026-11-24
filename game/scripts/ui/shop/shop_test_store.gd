class_name ShopTestStore
extends RefCounted
## T-494: what the shop building does when the player confirms a REAL-MONEY item (gem pack, Passe Premium, VIP). Real
## money stays LOCKED (`compra_real`, ShopFlags.LOCKED_OFF): nothing is ever charged. In a DEBUG build, offline, the
## purchase goes through the FAKE store (StubPurchaseProvider) and the same server code (ShopPurchases.apply) on the local
## profile, so Marco can try the whole flow on the PC (the server copy always wins online). A release build answers
## "real_off". Gem purchases (kits, slots) never come here: they are server actions (ShopClient.request_buy).

const META_STORE := "shop_test_store"


## The fake store can run here (debug build, not connected).
static func allowed() -> bool:
	return OS.is_debug_build() and not ShopClient.online()


## Buys `product_id` (Play Console id of a pack / the Premium / the VIP). Returns {ok, reason, delivered, token}:
## reason "test" (delivered by the fake store), "real_off" (release build: real money is locked), "offline" (real money
## on but not connected: never today), "unknown_product", or the ShopPurchases reason.
static func buy(gs: Node, product_id: String) -> Dictionary:
	if ShopCatalog.main().product(product_id).is_empty():
		return {"ok": false, "reason": "unknown_product", "delivered": "", "token": ""}
	if not allowed():
		var why: String = ShopClient.on_store_result(gs, {"state": "purchased", "token": "-", "product": product_id})
		return {"ok": false, "reason": "real_off" if why == "real_off" else why, "delivered": "", "token": ""}
	var stub: StubPurchaseProvider = gs.get_meta(META_STORE) as StubPurchaseProvider if gs.has_meta(META_STORE) else null
	if stub == null:
		stub = StubPurchaseProvider.new()
		gs.set_meta(META_STORE, stub)
	var got: Array = []
	var cb: Callable = func(r: Dictionary) -> void: got.append(r)
	stub.purchase_updated.connect(cb)
	stub.purchase(product_id)
	stub.purchase_updated.disconnect(cb)
	if got.is_empty() or String((got[0] as Dictionary).get("token", "")) == "":
		return {"ok": false, "reason": "cancelled", "delivered": "", "token": ""}
	var tok: String = String((got[0] as Dictionary)["token"])
	var r: Dictionary = ShopPurchases.apply(gs, stub.verify(tok))
	if String(r.get("delivered", "")) == "vip":                 # the VIP screen's END TEST VIP finds the same token
		gs.set_meta("vip_test_store", stub)
		gs.set_meta("vip_test_token", tok)
	return {"ok": bool(r.get("ok", false)), "reason": "test" if bool(r.get("ok", false)) else String(r.get("reason", "")),
		"delivered": String(r.get("delivered", "")), "token": tok}


## Tests: forget the fake store kept in the GameState.
static func reset(gs: Node) -> void:
	if gs.has_meta(META_STORE):
		gs.remove_meta(META_STORE)


## Text of the answer for the message line of the shop.
static func result_text(r: Dictionary, title: String) -> String:
	match String(r.get("reason", "")):
		"test":
			return Tr.t("shop.screen.test_done", [title])
		"real_off":
			return Tr.t("shop.reason.real_off")
		"offline":
			return Tr.t("shop.reason.offline")
		"cancelled":
			return Tr.t("shop.screen.cancelled")
	return Tr.t("shop.reason.bad_offer")
