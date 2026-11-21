class_name ShopPurchases
extends RefCounted
## T-489: what the SERVER does with a real-money purchase AFTER the store confirmed it (docs/CONTA_LOJA.md (d)). Input:
## the store's verified answer `{token, product, state, expiry}` (the client's word is never enough: ShopActions refuses
## shop_receipt while `compra_real` is locked off; the Google Play Developer API check is the missing piece, PRECISA
## MARCO). Today only the tests feed it, through StubPurchaseProvider.verify.
##
## States (PurchaseProvider.STATES):
##   purchased  deliver once per token (the same token again answers "already", nothing doubles)
##   pending    record, deliver NOTHING (slow payment: the item comes when the store confirms)
##   cancelled / failed   nothing is recorded, charged or delivered
##   renewed    subscription: the entitlement goes on until the new expiry
##   expired    subscription ended: the entitlement turns "expired" (nothing already received is taken)
##   refunded   gems taken back (items bought with them revoked: Wallet.refund_credit) or entitlement "revoked"

## Applies a verified store answer to the server's profile. Returns {ok, reason, delivered, revoked}.
static func apply(gs: Node, verified: Dictionary) -> Dictionary:
	var token: String = String(verified.get("token", ""))
	var state: String = String(verified.get("state", ""))
	var out: Dictionary = {"ok": false, "reason": "", "delivered": "", "revoked": []}
	if state in ["cancelled", "failed"]:
		out["reason"] = state
		return out
	if token == "" or not state in PurchaseProvider.STATES:
		out["reason"] = "invalid"
		return out
	var w: Dictionary = Wallet.ensure(gs.profile)
	var receipts: Dictionary = w["receipts"]
	var rec: Dictionary = receipts.get(token, {}) as Dictionary
	var product_id: String = String(verified.get("product", rec.get("product", "")))
	var prod: Dictionary = ShopCatalog.main().product(product_id)
	if prod.is_empty():
		out["reason"] = "unknown_product"
		return out
	var kind: String = String(prod["kind"])
	match state:
		"pending":
			if rec.is_empty():
				receipts[token] = {"product": product_id, "kind": kind, "state": "pending", "at": TimeProvider.now(), "tx": ""}
			out["ok"] = true
			out["reason"] = "pending"
		"purchased":
			if not rec.is_empty() and String(rec["state"]) != "pending":
				out["ok"] = true
				out["reason"] = "already"
				return out
			out["delivered"] = _deliver(gs.profile, token, product_id, prod, int(verified.get("expiry", 0)))
			out["ok"] = true
		"renewed":
			if kind != "vip" or rec.is_empty() or String(rec["state"]) == "refunded":
				out["reason"] = "invalid"
				return out
			Wallet.set_entitlement(gs.profile, VipDef.ENTITLEMENT, "active", int(verified.get("expiry", 0)), token)
			rec["state"] = "purchased"
			out["ok"] = true
		"expired":
			if rec.is_empty():
				out["reason"] = "invalid"
				return out
			Wallet.set_entitlement(gs.profile, _ent_key(prod), "expired")
			rec["state"] = "expired"
			out["ok"] = true
		"refunded":
			if rec.is_empty():
				out["reason"] = "invalid"
				return out
			out["ok"] = true
			if String(rec["state"]) == "refunded":
				out["reason"] = "already"
				return out
			var was_delivered: bool = String(rec["state"]) != "pending"
			rec["state"] = "refunded"
			if was_delivered and kind == "pack":
				var r: Dictionary = Wallet.refund_credit(gs.profile, token)
				out["revoked"] = r.get("revoked", [])
				ShopActions.apply_revocations(gs, r.get("revoked_tx", []) as Array)
			elif was_delivered:
				Wallet.set_entitlement(gs.profile, _ent_key(prod), "revoked")
	gs.save_profile()
	gs.profile_changed.emit()
	return out


static func _deliver(profile: Dictionary, token: String, product_id: String, prod: Dictionary, expiry: int) -> String:
	var receipts: Dictionary = Wallet.ensure(profile)["receipts"]
	var kind: String = String(prod["kind"])
	var tx_id: String = ""
	match kind:
		"pack":
			var p: GemPackDef = prod["def"]
			var tx: Dictionary = Wallet.credit_gems(profile, p.total_gems(), true, "pack:" + String(p.id), token)
			tx_id = String(tx.get("id", ""))
		"pass", "vip":
			Wallet.set_entitlement(profile, _ent_key(prod), "active", expiry if kind == "vip" else 0, token)
	receipts[token] = {"product": product_id, "kind": kind, "state": "purchased", "at": TimeProvider.now(), "tx": tx_id}
	return kind


static func _ent_key(prod: Dictionary) -> String:
	match String(prod["kind"]):
		"pass":
			return (prod["def"] as PassDef).entitlement_key()
		"vip":
			return VipDef.ENTITLEMENT
	return ""
