class_name StubPurchaseProvider
extends PurchaseProvider
## T-489: a FAKE store for tests and demos: no network, no money. It answers each purchase with `next_state`
## (purchased, pending, cancelled, failed) and can later simulate what the store would tell the server: pending
## confirmed, subscription renewed or ended, refund. `verify(token)` plays the server-side check (Google Play Developer
## API): it answers what this fake store knows about the token; an unknown / forged token is "invalid".
## `charges` lists the money the fake store "took" (only purchased and renewed charge).

const MONTH_S: int = 30 * 86400

var next_state: String = "purchased"
var issued: Dictionary = {}           # token -> {product, state, kind, expiry}
var charges: Array[String] = []       # tokens charged (one entry per charge)
var _n: int = 0


func kind() -> String:
	return "stub"


func available() -> bool:
	return true


func purchase(product_id: String, _account_hash: String = "") -> void:
	var st: String = next_state if next_state in STATES else "failed"
	if st in ["cancelled", "failed"]:
		purchase_updated.emit({"product": product_id, "token": "", "state": st, "kind": _kind_of(product_id),
			"expiry": 0, "error": "user_cancelled" if st == "cancelled" else "store_error"})
		return
	_n += 1
	var token: String = "stub-%d-%s" % [_n, product_id]
	var k: String = _kind_of(product_id)
	var until: int = TimeProvider.now() + MONTH_S if k == "subscription" else 0
	issued[token] = {"product": product_id, "state": st, "kind": k, "expiry": until}
	if st == "purchased":
		charges.append(token)
	purchase_updated.emit(_result(token))


## Pending payment confirmed by the store.
func confirm_pending(token: String) -> void:
	_mark(token, "purchased")
	if issued.has(token):
		charges.append(token)


func simulate_renewal(token: String) -> void:
	if issued.has(token) and String(issued[token]["kind"]) == "subscription":
		issued[token]["expiry"] = int(issued[token]["expiry"]) + MONTH_S
		_mark(token, "renewed")
		charges.append(token)


func simulate_expiry(token: String) -> void:
	_mark(token, "expired")


func simulate_refund(token: String) -> void:
	_mark(token, "refunded")


## What the store says about a token (the server's check). {} fields filled; state "invalid" when unknown.
func verify(token: String) -> Dictionary:
	if not issued.has(token):
		return {"token": token, "product": "", "state": "invalid", "kind": "", "expiry": 0}
	return _result(token)


func _mark(token: String, st: String) -> void:
	if not issued.has(token):
		return
	issued[token]["state"] = st
	purchase_updated.emit(_result(token))


func _result(token: String) -> Dictionary:
	var r: Dictionary = issued[token]
	return {"product": r["product"], "token": token, "state": r["state"], "kind": r["kind"], "expiry": r["expiry"],
		"error": ""}


func _kind_of(product_id: String) -> String:
	var p: Dictionary = ShopCatalog.main().product(product_id)
	match String(p.get("kind", "")):
		"pack":
			return "consumable"
		"vip":
			return "subscription"
	return "permanent"
