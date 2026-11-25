class_name ShopActions
extends RefCounted
## T-489: the shop actions the SERVER validates (P64). They arrive through the existing c_action -> GameState.apply_action
## (same protocol, no new RPC) and run on the server's copy of the profile; the client only asks (ShopClient) and gets
## the result back in s_profile. Nothing the client sends is trusted except WHAT it wants: the price comes from the
## catalog and the balance from the server's wallet (a "price" or "balance" field in the request is ignored).
##
##   shop_buy      {"offer": "part:<id>" | "kit:<id>" | "slot:truck" (T-493) | "esnd:<id>" (T-506, engine sound),
##                  "pay": "gem" | "yen"}
##   shop_receipt  {"token", "product"}   real money (Google Play): refused while `compra_real` is off (always, now)
##
## Mechanics and bodies are not offers (they stay in the garage, yen only). Yen buys keep the garage rule
## (GameState.buy) and only add a line to the history.

const NAMES: Array[String] = ["shop_buy", "shop_receipt"]
const MAX_ARG: int = 512


static func handles(action: String) -> bool:
	return action in NAMES


## Runs the action on the server's profile. true = done (the profile changed and was saved).
static func run(gs: Node, action: String, arg: String) -> bool:
	var c: Dictionary = _check(gs, action, arg)
	if String(c["why"]) != "":
		return false
	if action == "shop_receipt":
		return false                                # unreachable while compra_real is locked off
	var req: Dictionary = c["req"]
	var cat: ShopCatalog = ShopCatalog.main()
	var kind: String = String(c["kind"])
	var id: String = String(c["id"])
	if kind == EngineSoundShop.OFFER_KIND and String(req["pay"]) == "yen":   # T-506: same rule as the garage purchase
		if not EngineSoundShop.buy_yen(gs, id):
			return false
		Wallet.note_yen(gs.profile, int(gs.profile[EngineSoundShop.OWN_KEY][id]["paid"]), "shop", item_key(kind, id))
		gs.save_profile()
		return true
	if kind == "part" and String(req["pay"]) == "yen":
		var d: PartDef = gs.part(id)
		var price: int = EcoGame.part_price(d)
		if not gs.buy(d):
			return false
		Wallet.note_yen(gs.profile, price, "shop", "part:" + id)
		gs.save_profile()
		return true
	var price_g: int = int(c["price"])
	var item: String = "%s:%s" % [kind, id]
	if kind == "slot":                              # T-493: one item per gem slot ("slot:truck:<n>", n unique)
		item = TruckFleet.ITEM_PREFIX + str(int(Wallet.ensure(gs.profile)["next"]))
	var r: Dictionary = Wallet.spend_gems(gs.profile, price_g, "shop", item)
	if not bool(r["ok"]):
		return false
	var tx: Dictionary = r["tx"]
	if kind == "slot":                              # the space opens empty; buying the truck is a separate step
		FleetOps.ensure(gs)
		gs.save_profile()
		gs.profile_changed.emit()
		return true
	if kind == EngineSoundShop.OFFER_KIND:          # T-506: the sound is the player's while the wallet holds the item
		EngineSoundShop.grant_gems(gs.profile, id, String(tx["id"]))
		tx["grants"] = [item]
		gs.save_profile()
		gs.profile_changed.emit()
		return true
	var ids: Array[String] = []
	if kind == "part":
		ids.append(id)
	else:
		for pid in cat.kit(id).parts:
			ids.append(String(pid))
	var granted: Array[String] = []
	for pid in ids:
		var d2: PartDef = gs.part(pid)
		if d2 != null and not gs.owns(pid):
			gs.add_owned(d2)
			((gs.profile["owned"] as Dictionary)[pid] as Dictionary)["gems_tx"] = String(tx["id"])
			granted.append(pid)
	tx["grants"] = granted
	gs.save_profile()
	gs.profile_changed.emit()
	return true


## Why the server refuses ("" = it would accept). Translated text for s_error.
static func reason(gs: Node, action: String, arg: String) -> String:
	return String(_check(gs, action, arg)["why"])


static func parse(arg: String) -> Dictionary:
	if arg.length() > MAX_ARG:
		return {}
	var v: Variant = JSON.parse_string(arg)
	return v as Dictionary if v is Dictionary else {}


## {why, req, kind, id, price}: every check of the request, against the SERVER's data.
static func _check(gs: Node, action: String, arg: String) -> Dictionary:
	var out: Dictionary = {"why": "", "req": {}, "kind": "", "id": "", "price": 0}
	var req: Dictionary = parse(arg)
	out["req"] = req
	if action == "shop_receipt":
		out["why"] = Tr.t("shop.reason.real_off") if not ShopFlags.is_on("compra_real") else Tr.t("shop.reason.bad_offer")
		return out
	var offer: String = String(req.get("offer", ""))
	var pay: String = String(req.get("pay", ""))
	var cut: int = offer.find(":")
	if cut <= 0 or not pay in ["gem", "yen"]:
		out["why"] = Tr.t("shop.reason.bad_offer")
		return out
	var kind: String = offer.substr(0, cut)
	var id: String = offer.substr(cut + 1)
	out["kind"] = kind
	out["id"] = id
	var cat: ShopCatalog = ShopCatalog.main()
	if kind == "part":
		var d: PartDef = gs.part(id) if id.is_valid_filename() else null
		if d == null:
			out["why"] = Tr.t("reason.unavailable")
		elif pay == "yen":
			out["why"] = String(gs.can_buy(d)) if cat.yen_allowed(d) else Tr.t("shop.reason.not_for_yen")
		elif not ShopFlags.is_on("loja_gemas"):
			out["why"] = Tr.t("shop.reason.soon")
		else:
			out["why"] = ShopRules.gem_part_refusal(gs, d, cat)
			out["price"] = cat.gem_price(d)
	elif kind == "kit":
		out["why"] = _kit_refusal(gs, cat, id, pay)
		var k: KitDef = cat.kit(id)
		out["price"] = k.gems_price if k != null else 0
	elif kind == "slot":                            # T-493: the next truck slot (gems only, in order)
		out["why"] = _slot_refusal(gs, cat, id, pay)
		out["price"] = cat.next_truck_slot_gems(TruckFleet.gem_slots(gs.profile))
	elif kind == EngineSoundShop.OFFER_KIND:        # T-506: engine sound (yen = the garage rule; gems = loja_gemas)
		out["why"] = _sound_refusal(gs, cat, id, pay)
		out["price"] = EngineSoundShop.gem_price(id, cat) if pay == "gem" else 0
	else:                                           # mech:..., body:..., yen:..., anything else: not sold here
		out["why"] = Tr.t("shop.reason.bad_offer")
	if String(out["why"]) == "" and pay == "gem":
		var w: String = Wallet.spend_refusal(gs.profile, int(out["price"]))
		if w != "":
			out["why"] = Tr.t("shop.reason." + w)
	return out


static func _kit_refusal(gs: Node, cat: ShopCatalog, id: String, pay: String) -> String:
	if not ShopFlags.is_on("loja_kits_chefes"):
		return Tr.t("shop.reason.soon")
	var k: KitDef = cat.kit(id)
	if k == null or pay != "gem":
		return Tr.t("shop.reason.bad_offer")
	if (Wallet.ensure(gs.profile)["items"] as Dictionary).has("kit:" + id):
		return Tr.t("reason.owned")
	if not ShopRules.kit_unlocked(gs.profile, k):
		return Tr.t("shop.reason.kit_locked")
	if ShopRules.kit_block(k, cat) != "":
		return Tr.t("shop.reason.bad_offer")          # no price, parts not made yet (T-491) or above the yen shop (1.3)
	return ""


## T-493: why the next truck slot cannot be bought with gems ("" = can). Switch `vagas_caminhao`, gems only, and there
## must be one left (1st 800, 2nd 1.500: catalog.tres). Courtesy slots do not make the gem ones free or cheaper.
static func _slot_refusal(gs: Node, cat: ShopCatalog, id: String, pay: String) -> String:
	if not TruckFleet.on():
		return Tr.t("shop.reason.soon")
	if id != "truck" or pay != "gem":
		return Tr.t("shop.reason.bad_offer")
	if cat.next_truck_slot_gems(TruckFleet.gem_slots(gs.profile)) <= 0:
		return Tr.t("fleet.reason.all_bought")
	return ""


## T-506: why an engine sound cannot be bought this way ("" = can).
static func _sound_refusal(gs: Node, cat: ShopCatalog, id: String, pay: String) -> String:
	if not EngineSoundShop.is_item(id):
		return Tr.t("reason.unavailable")
	if pay == "yen":
		return EngineSoundShop.buy_refusal(gs, id)
	if not ShopFlags.is_on("loja_gemas"):
		return Tr.t("shop.reason.soon")
	if EngineSoundShop.owns(gs.profile, id):
		return Tr.t("reason.owned")
	if EngineSoundShop.gem_price(id, cat) <= 0:
		return Tr.t("shop.reason.not_for_gems")
	return ""


## Wallet item key of an offer ("esnd:americana").
static func item_key(kind: String, id: String) -> String:
	return "%s:%s" % [kind, id]


## Takes revoked items out of the profile (after a refund): the part leaves `owned` and the slot where it was
## installed; the truck, the body, the cab, the other parts, the colours and the saved builds stay as they are (a
## build that used the part keeps it written down: buying it again puts it back).
static func apply_revocations(gs: Node, revoked_tx: Array) -> Array[String]:
	var taken: Array[String] = []
	for t in revoked_tx:
		var td: Dictionary = t
		var ids: Array = td.get("grants", []) as Array
		if ids.is_empty():
			var item: String = String(td.get("item", ""))
			if item.begins_with("part:"):
				ids = [item.substr(5)]
		for pid in ids:
			var ps: String = String(pid)
			if ps.begins_with(EngineSoundShop.OFFER_KIND + ":"):   # T-506: a sound bought with gems leaves
				if EngineSoundShop.take_back(gs.profile, ps.substr(EngineSoundShop.OFFER_KIND.length() + 1)):
					taken.append(ps)
			elif _take_part(gs, ps):
				taken.append(ps)
	var fleet_changed: bool = FleetOps.ensure(gs)   # T-493: a refunded gem slot closes (its truck is locked, never deleted)
	if not taken.is_empty() or fleet_changed:
		gs.save_profile()
		gs.profile_changed.emit()
	return taken


static func _take_part(gs: Node, id: String) -> bool:
	var owned: Dictionary = gs.profile["owned"]
	if not owned.has(id) or not (owned[id] as Dictionary).has("gems_tx"):
		return false                                # bought again with yen / never from gems: not touched
	var inst: Dictionary = gs.profile["installed"]
	for slot in inst.keys():
		if String(inst[slot]) == id:
			gs.uninstall(String(slot))
	owned.erase(id)
	return true
