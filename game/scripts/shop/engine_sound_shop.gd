class_name EngineSoundShop
extends RefCounted
## T-506: ENGINE SOUNDS to buy (Marco 2026-11-25: "todos os caminhões vão usar o som que está padrão no jogo; estes
## novos entram como novos para ser comprados; apenas o som cab_curta não entra no jogo"). Pure rules over the profile
## Dictionary; the server runs exactly these (P64: the actions arrive through c_action -> GameState.apply_action).
##
##   - Every truck plays the STANDARD sound (the T-404 "el" engine of the engine bought; the Canter its light one). The
##     cab no longer picks the sound (the T-501/T-505 cab -> sound link is gone).
##   - The 5 sounds recreated in T-505 (americana, jac, flat_wide, flat_quad, canter) are items (EngineSoundItem,
##     data/engine_sounds/<id>.tres). Bought once, the player's; equipped PER TRUCK (TruckSwap.MECH_FIELDS
##     "engine_sound": the truck in editing in the profile, the others in their fleet record).
##   - Only a look for the ears: no Destaque, no weight, nothing in the simulation (the descriptor field is sound only).
##   - `curta` (el_cab_curta_*) and `chata` (= the standard engine) are NOT items: their files stay, unused.
##
## Profile:
##   engine_sounds = {id: {"paid": yen, "at": unix} | {"gems_tx": tx id, "at": unix}}   sounds owned
##   engine_sound  = "" | id      sound of the truck in editing ("" = standard; missing key = standard)
## A sound bought with gems counts only while the server's wallet holds "esnd:<id>" (a refund takes it back by itself).
##
## Actions (server-validated): buy_engine_sound <id> (yen, garage) · set_engine_sound <id|""> (equip on the truck in
## editing) · shop_buy {"offer": "esnd:<id>", "pay": "gem"|"yen"} (ShopActions; gems only with `loja_gemas`).

const DIR := "res://data/engine_sounds/"
## Garage order. NOT here on purpose: "curta" (Marco: "ficou muito estranho") and "chata" (= the standard sound).
const IDS: Array[String] = ["americana", "jac", "flat_wide", "flat_quad", "canter"]
const LEFT_OUT: Array[String] = ["curta", "chata"]
const STANDARD := ""
const OWN_KEY := "engine_sounds"
const FIELD := "engine_sound"
const OFFER_KIND := "esnd"
const ACTIONS: Array[String] = ["buy_engine_sound", "set_engine_sound"]

static var _cache: Dictionary = {}


static func item(id: String) -> EngineSoundItem:
	if not id in IDS:
		return null
	if not _cache.has(id):
		var p: String = DIR + id + ".tres"
		_cache[id] = load(p) as EngineSoundItem if ResourceLoader.exists(p) else null
	return _cache[id]


static func is_item(id: String) -> bool:
	return item(id) != null


## Items in garage order (missing files skipped).
static func items() -> Array[EngineSoundItem]:
	var out: Array[EngineSoundItem] = []
	for id in IDS:
		if item(id) != null:
			out.append(item(id))
	out.sort_custom(func(a: EngineSoundItem, b: EngineSoundItem) -> bool: return a.order < b.order)
	return out


static func name_key(id: String) -> String:
	return "esnd.%s.name" % ("standard" if id == STANDARD else id)


static func desc_key(id: String) -> String:
	return "esnd.%s.desc" % ("standard" if id == STANDARD else id)


# ---------------------------------------------------------------- prices

## Yen price (0 = not for yen). With `curva_preco` on it scales like a part of the same rarity.
static func yen_price(id: String) -> int:
	var it: EngineSoundItem = item(id)
	if it == null or not it.sale_type in ShopCatalog.YEN_TYPES or it.yen <= 0:
		return 0
	return Economy.part_price(it.yen, it.rarity, EcoGame.params()) if EcoGame.on("curva_preco") else it.yen


## Gem price from the shop catalog (same table as the parts): IENE_OU_GEMA by rarity, SO_GEMA by its own table.
static func gem_price(id: String, cat: ShopCatalog = null) -> int:
	var it: EngineSoundItem = item(id)
	if it == null:
		return 0
	if cat == null:
		cat = ShopCatalog.main()
	var r: String = String(cat.rarity_alias.get(it.rarity, it.rarity))
	if it.sale_type == ShopCatalog.IENE_OU_GEMA:
		return int(cat.gem_price_by_rarity.get(r, 0))
	if it.sale_type == ShopCatalog.SO_GEMA:
		return int(cat.gem_only_price_by_rarity.get(r, cat.gem_only_price_by_rarity.get("", 0)))
	return 0


# ---------------------------------------------------------------- ownership and choice

static func owned_map(p: Dictionary) -> Dictionary:
	var m: Variant = p.get(OWN_KEY, null)
	return m as Dictionary if m is Dictionary else {}


## Owned: bought with yen, or with gems while the wallet still holds the item (server copy; refunds revoke).
static func owns(p: Dictionary, id: String) -> bool:
	if not is_item(id):
		return false
	var e: Variant = owned_map(p).get(id, null)
	if not (e is Dictionary):
		return false
	if (e as Dictionary).has("gems_tx"):
		return (Wallet.ensure(p)["items"] as Dictionary).has(OFFER_KIND + ":" + id)
	return true


## May this truck play `id`? Standard always; an item if owned (`dev` = the test mode of the PC: everything open).
static func usable(p: Dictionary, id: String, dev: bool = false) -> bool:
	return id == STANDARD or (is_item(id) and (dev or owns(p, id)))


static func equipped(p: Dictionary) -> String:
	var v: Variant = p.get(FIELD, STANDARD)
	return String(v) if v is String else STANDARD


## What the truck in editing plays (the descriptor field): the equipped sound if usable, else the standard.
static func playing(p: Dictionary, dev: bool = false) -> String:
	var id: String = equipped(p)
	return id if usable(p, id, dev) else STANDARD


## The value a fleet record may keep (TruckSwap.put_mech): owned or standard (a sound no longer owned = standard).
static func keep_value(p: Dictionary, v: Variant) -> String:
	var id: String = String(v) if v is String else STANDARD
	return id if id == STANDARD or owns(p, id) else STANDARD


## Old / edited saves: a value that is not a sound of this version becomes the standard; a bad owned map is dropped.
## Purchases are never removed. Returns true if it changed.
static func sanitize(p: Dictionary) -> bool:
	var changed: bool = false
	if p.has(FIELD) and not (p[FIELD] is String and (String(p[FIELD]) == STANDARD or is_item(String(p[FIELD])))):
		p[FIELD] = STANDARD
		changed = true
	if p.has(OWN_KEY) and not (p[OWN_KEY] is Dictionary):
		p.erase(OWN_KEY)
		changed = true
	return changed


# ---------------------------------------------------------------- actions

static func handles(action: String) -> bool:
	return action in ACTIONS


## Why the action would be refused ("" = accepted). Translated text (s_error, garage).
static func reason(gs: Node, action: String, arg: String) -> String:
	if action == "buy_engine_sound":
		return buy_refusal(gs, arg)
	if action == "set_engine_sound":
		return "" if usable(gs.profile, arg, gs.dev_unlock()) else Tr.t("garage.sound_not_owned")
	return Tr.t("reason.unavailable")


static func run(gs: Node, action: String, arg: String) -> bool:
	if action == "buy_engine_sound":
		return buy_yen(gs, arg)
	if action == "set_engine_sound":
		return equip(gs, arg)
	return false


## Why it cannot be bought with yen now ("" = can).
static func buy_refusal(gs: Node, id: String) -> String:
	if not is_item(id):
		return Tr.t("reason.unavailable")
	if owns(gs.profile, id):
		return Tr.t("reason.owned")
	var price: int = yen_price(id)
	if price <= 0:
		return Tr.t("shop.reason.not_for_yen")
	if gs.money() < price:
		return Tr.t("reason.no_money")
	return ""


## Garage purchase with yen (also offline, like the parts). Does NOT equip.
static func buy_yen(gs: Node, id: String) -> bool:
	if buy_refusal(gs, id) != "":
		return false
	var price: int = yen_price(id)
	gs.profile["money"] = gs.money() - price
	CareerStats.note_spend(gs.profile, "parts", price)
	_own(gs.profile)[id] = {"paid": price, "at": TimeProvider.now()}
	gs.save_profile()
	gs._act("buy_engine_sound", id)
	gs.profile_changed.emit()
	return true


## Equips `id` ("" = standard) on the truck in editing.
static func equip(gs: Node, id: String) -> bool:
	if not usable(gs.profile, id, gs.dev_unlock()):
		return false
	gs.profile[FIELD] = id
	gs.save_profile()
	gs._act("set_engine_sound", id)
	gs.profile_changed.emit()
	return true


## Gem purchase accepted by the server (ShopActions): the item is the player's, tied to the wallet transaction.
static func grant_gems(p: Dictionary, id: String, tx_id: String) -> void:
	_own(p)[id] = {"gems_tx": tx_id, "at": TimeProvider.now()}


## Refund: a sound bought with gems leaves (and the truck in editing goes back to the standard). Yen ones stay.
static func take_back(p: Dictionary, id: String) -> bool:
	var e: Variant = owned_map(p).get(id, null)
	if not (e is Dictionary and (e as Dictionary).has("gems_tx")):
		return false
	_own(p).erase(id)
	if equipped(p) == id:
		p[FIELD] = STANDARD
	return true


static func _own(p: Dictionary) -> Dictionary:
	if not (p.get(OWN_KEY, null) is Dictionary):
		p[OWN_KEY] = {}
	return p[OWN_KEY]
