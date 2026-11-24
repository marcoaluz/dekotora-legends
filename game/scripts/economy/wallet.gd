class_name Wallet
extends RefCounted
## T-489: the player's wallet, yen and gems, as pure functions over the profile Dictionary (no node): the server runs
## exactly these (P64; the server is the authority, the client only asks: ShopActions / ShopClient).
##
## Yen stay where they always were (profile.money: nothing changes for the garage, races, saves). Gems live in
## profile.wallet, versioned by its own `schema` (SAVE_VERSION stays 2: an older server throws away a save with a higher
## version, the same reason as CareerStats):
##   wallet = {
##     schema: 1,
##     free: int,  paid: int                  gems earned playing / bought with money (paid < 0 = debt after a refund)
##     next: int                              id of the next transaction
##     ledger: [tx]                           every gem movement and every yen spent through the shop (never trimmed:
##                                            refunds and support need it)
##     items: {item_key: tx_id}               what is held because gems paid for it ("part:<id>", "kit:<id>")
##     receipts: {token: {product, state, tx, at, kind}}   real-money purchases already handled (no double delivery)
##     ent: {key: {state, until, token, at}}  entitlements (pass:s1:premium, vip): active | expired | revoked
##     notices: [{item, at}]                  "Compra estornada: X voltou para a loja" (shown once by the UI)
##   }
##   tx = {id, kind (credit|spend|refund|revoke|debt_cover|yen), cur (gem|yen), amount (signed), free, paid,
##         src (free|paid|mixed|yen), origin, item, at, refunded (bool), ref (receipt token / tx id), grants}
##
## Rules (T-488, docs/LOJA_PROPOSTA.md 1.5 and 8.3):
##   - free gems are spent BEFORE paid gems;
##   - gems never become yen (there is no function for it: nothing here writes profile.money) and never get a race
##     payment back (GemProvider.USES has no recover_pay);
##   - a refunded gem pack takes its gems back; if paid goes below zero, the most recent items bought with PAID gems are
##     revoked (their gems come back) until it is >= 0; what is still missing is covered by free gems; a debt that is
##     left blocks spending gems until it is paid (new gems pay it first). Time shortcuts already used are not undone.

const KEY := "wallet"
const SCHEMA: int = 1
const CUR_GEM := "gem"
const CUR_YEN := "yen"


## Makes sure profile.wallet exists with every field (old saves get an empty wallet: 0 gems). Returns the wallet.
static func ensure(profile: Dictionary) -> Dictionary:
	_fill(profile)
	return profile[KEY]


## Old save (before T-489) -> wallet with 0 gems; money, parts and progress untouched. Idempotent; true if it changed.
static func migrate(profile: Dictionary) -> bool:
	return _fill(profile)


static func _fill(profile: Dictionary) -> bool:
	var changed: bool = false
	if not (profile.get(KEY, null) is Dictionary):
		profile[KEY] = {}
		changed = true
	var w: Dictionary = profile[KEY]
	var defaults: Dictionary = {"schema": SCHEMA, "free": 0, "paid": 0, "next": 1, "ledger": [], "items": {},
		"receipts": {}, "ent": {}, "notices": []}
	for k in defaults:
		var dv: Variant = defaults[k]
		if not w.has(k) or typeof(w[k]) != typeof(dv) and not (dv is int and w[k] is float):
			w[k] = dv.duplicate() if (dv is Array or dv is Dictionary) else dv
			changed = true
	return changed


# ---------------------------------------------------------------- balances

static func yen(profile: Dictionary) -> int:
	return int(profile.get("money", 0))


static func gems(profile: Dictionary) -> int:
	return gems_free(profile) + gems_paid(profile)


static func gems_free(profile: Dictionary) -> int:
	return int((profile.get(KEY, {}) as Dictionary).get("free", 0))


static func gems_paid(profile: Dictionary) -> int:
	return int((profile.get(KEY, {}) as Dictionary).get("paid", 0))


static func in_debt(profile: Dictionary) -> bool:
	return gems_paid(profile) < 0


static func ledger(profile: Dictionary) -> Array:
	return ensure(profile)["ledger"]


static func find_tx(profile: Dictionary, tx_id: String) -> Dictionary:
	for t in ledger(profile):
		if String((t as Dictionary).get("id", "")) == tx_id:
			return t
	return {}


## The part is held because gems paid for it (it cannot be sold: gems never become yen). T-496: the VIP monthly visual
## ("vip_gift") is not sold either (the VIP never turns into yen).
static func part_from_gems(profile: Dictionary, part_id: String) -> bool:
	var own: Variant = (profile.get("owned", {}) as Dictionary).get(part_id, null)
	return own is Dictionary and ((own as Dictionary).has("gems_tx") or (own as Dictionary).has("vip_gift"))


# ---------------------------------------------------------------- gems in / out

## Gems in: earned playing (paid = false) or bought (paid = true, ref = receipt token). New gems pay a debt first.
static func credit_gems(profile: Dictionary, amount: int, paid: bool, origin: String, ref: String = "") -> Dictionary:
	var w: Dictionary = ensure(profile)
	if amount <= 0:
		return {}
	if paid:
		w["paid"] = int(w["paid"]) + amount
	else:
		w["free"] = int(w["free"]) + amount
	var tx: Dictionary = _log(w, "credit", CUR_GEM, amount, 0 if paid else amount, amount if paid else 0, origin, "", ref)
	_cover_debt(w)
	return tx


## "" = can spend `amount` gems now; otherwise the reason key (bad_amount, debt, no_gems).
static func spend_refusal(profile: Dictionary, amount: int) -> String:
	if amount <= 0:
		return "bad_amount"
	if in_debt(profile):
		return "debt"
	if gems(profile) < amount:
		return "no_gems"
	return ""


## Gems out (free first, then paid). `item` = what it bought ("" = a time shortcut). Returns {ok, reason, tx}.
static func spend_gems(profile: Dictionary, amount: int, origin: String, item: String = "") -> Dictionary:
	var why: String = spend_refusal(profile, amount)
	if why != "":
		return {"ok": false, "reason": why}
	var w: Dictionary = ensure(profile)
	var take_free: int = mini(int(w["free"]), amount)
	var take_paid: int = amount - take_free
	w["free"] = int(w["free"]) - take_free
	w["paid"] = int(w["paid"]) - take_paid
	var tx: Dictionary = _log(w, "spend", CUR_GEM, -amount, -take_free, -take_paid, origin, item, "")
	if item != "":
		(w["items"] as Dictionary)[item] = String(tx["id"])
	return {"ok": true, "reason": "", "tx": tx}


## Yen spent through the shop (the yen already left profile.money by the usual GameState rule): history only.
static func note_yen(profile: Dictionary, amount: int, origin: String, item: String = "") -> Dictionary:
	return _log(ensure(profile), "yen", CUR_YEN, -absi(amount), 0, 0, origin, item, "")


static func _log(w: Dictionary, kind: String, cur: String, amount: int, free: int, paid: int, origin: String,
		item: String, ref: String) -> Dictionary:
	var n: int = int(w.get("next", 1))
	w["next"] = n + 1
	var src: String = "yen"
	if cur == CUR_GEM:
		src = "free" if paid == 0 else ("paid" if free == 0 else "mixed")
	var tx: Dictionary = {"id": "t%d" % n, "kind": kind, "cur": cur, "amount": amount, "free": free, "paid": paid,
		"src": src, "origin": origin, "item": item, "at": TimeProvider.now(), "refunded": false, "ref": ref}
	(w["ledger"] as Array).append(tx)
	return tx


## Free gems pay what paid gems owe (after a refund). Logged as debt_cover.
static func _cover_debt(w: Dictionary) -> void:
	var owe: int = -int(w["paid"])
	var have: int = int(w["free"])
	if owe <= 0 or have <= 0:
		return
	var x: int = mini(owe, have)
	w["free"] = have - x
	w["paid"] = int(w["paid"]) + x
	_log(w, "debt_cover", CUR_GEM, 0, -x, x, "debt", "", "")


# ---------------------------------------------------------------- refunds

## A real-money gem credit (receipt `ref`) was refunded: takes those gems back and revokes, most recent first, the
## items bought with PAID gems until paid >= 0. Returns {ok, reason, revoked: [item keys], revoked_tx, tx}. The caller
## (ShopActions.apply_revocations) takes the revoked parts out of the truck; the truck itself is never touched.
static func refund_credit(profile: Dictionary, ref: String) -> Dictionary:
	var w: Dictionary = ensure(profile)
	var credit: Dictionary = {}
	for t in w["ledger"]:
		var td: Dictionary = t
		if String(td["kind"]) == "credit" and String(td.get("ref", "")) == ref and ref != "":
			credit = td
			break
	if credit.is_empty():
		return {"ok": false, "reason": "unknown", "revoked": []}
	if bool(credit["refunded"]):
		return {"ok": true, "reason": "already", "revoked": []}
	credit["refunded"] = true
	var back_free: int = int(credit["free"])
	var back_paid: int = int(credit["paid"])
	w["free"] = int(w["free"]) - back_free
	w["paid"] = int(w["paid"]) - back_paid
	var tx: Dictionary = _log(w, "refund", CUR_GEM, -(back_free + back_paid), -back_free, -back_paid, "refund", "", ref)
	var revoked: Array[String] = []
	var revoked_tx: Array[Dictionary] = []
	var i: int = (w["ledger"] as Array).size() - 1
	while int(w["paid"]) < 0 and i >= 0:
		var s: Dictionary = (w["ledger"] as Array)[i]
		i -= 1
		if String(s["kind"]) != "spend" or bool(s["refunded"]) or String(s["item"]) == "" or int(s["paid"]) >= 0:
			continue
		revoked.append(String(s["item"]))
		revoked_tx.append(s)
		_revert_spend(w, s)
	_cover_debt(w)
	if int(w["free"]) < 0:                          # a refunded FREE credit (support) cannot leave free below zero
		w["paid"] = int(w["paid"]) + int(w["free"])
		w["free"] = 0
	for it in revoked:
		(w["notices"] as Array).append({"item": it, "at": TimeProvider.now()})
	return {"ok": true, "reason": "", "revoked": revoked, "revoked_tx": revoked_tx, "tx": tx}


static func _revert_spend(w: Dictionary, s: Dictionary) -> void:
	s["refunded"] = true
	w["free"] = int(w["free"]) - int(s["free"])
	w["paid"] = int(w["paid"]) - int(s["paid"])
	(w["items"] as Dictionary).erase(String(s["item"]))
	_log(w, "revoke", CUR_GEM, -int(s["amount"]), -int(s["free"]), -int(s["paid"]), "revoke", String(s["item"]), String(s["id"]))


# ---------------------------------------------------------------- entitlements (Pass Premium, VIP)

static func set_entitlement(profile: Dictionary, key: String, state: String, until: int = 0, token: String = "") -> void:
	var ent: Dictionary = ensure(profile)["ent"]
	var e: Dictionary = ent.get(key, {}) as Dictionary
	e["state"] = state
	e["at"] = TimeProvider.now()
	if until > 0:
		e["until"] = until
	if token != "":
		e["token"] = token
	ent[key] = e


## Active now (state active and, for subscriptions, not past `until`).
static func has_entitlement(profile: Dictionary, key: String) -> bool:
	var e: Variant = (ensure(profile)["ent"] as Dictionary).get(key, null)
	if not (e is Dictionary) or String((e as Dictionary).get("state", "")) != "active":
		return false
	var until: int = int((e as Dictionary).get("until", 0))
	return until <= 0 or TimeProvider.now() < until


## Server sync (P64): the wallet is never taken from the client. `client_profile` gets the server's wallet (or none).
static func keep_server_copy(client_profile: Dictionary, server_profile: Dictionary) -> void:
	var sw: Variant = server_profile.get(KEY, null)
	if sw is Dictionary:
		client_profile[KEY] = (sw as Dictionary).duplicate(true)
	else:
		client_profile.erase(KEY)
