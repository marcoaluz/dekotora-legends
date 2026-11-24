class_name ShopCatalog
extends Resource
## T-489: the shop catalog in data (res://data/shop/catalog.tres): how each part is sold (the 5 types of
## docs/LOJA_PROPOSTA.md 1.1, classified by rules read from the data, never a price in code), gem packs, boss kits
## (structure), season pass and VIP. Every number is a PROPOSAL (`provisorio = true`) until Marco decides (section 9).
##
## Rules (same order as docs/economia/loja_catalogo.py, so the table of the proposal and the game agree):
##   retired part                       -> RETIRADA (not sold)
##   boss prize / boss exclusive        -> KIT_CHEFE (prize paints stay free; exclusives only on the kit screen)
##   factory part of a body             -> SO_IENE (comes with the body bought with yen)
##   unlock_flag listed in type_by_unlock_flag -> that type (interior = SO_GEMA, rare roofs / Meshy wheels = PASSE)
##   other part hidden from the shop    -> hidden_type
##   rarity listed in gem_price_by_rarity -> IENE_OU_GEMA (the SAME part of the yen shop; gem = time shortcut)
##   everything else                    -> SO_IENE
## Mechanics (engine, turbo, exhaust, tyres, engine brake) and bodies are ALWAYS SO_IENE: they are not PartDefs and
## nothing here can give them a gem price (mech_sale_type).

const PATH := "res://data/shop/catalog.tres"

const SO_IENE := "so_iene"
const IENE_OU_GEMA := "iene_ou_gema"
const SO_GEMA := "so_gema"
const KIT_CHEFE := "kit_chefe"
const PASSE := "passe"
const RETIRADA := "retirada"
const SALE_TYPES: Array[String] = [SO_IENE, IENE_OU_GEMA, SO_GEMA, KIT_CHEFE, PASSE, RETIRADA]
## Types a player may pay for with yen (the rest never takes yen).
const YEN_TYPES: Array[String] = [SO_IENE, IENE_OU_GEMA]

@export var provisorio: bool = true
@export var gem_price_by_rarity: Dictionary = {}        # IENE_OU_GEMA: rarity -> gems
@export var gem_only_price_by_rarity: Dictionary = {}   # SO_GEMA: rarity ("" = none) -> gems
@export var rarity_alias: Dictionary = {}               # data typos ("raro" -> "rara")
@export var type_by_unlock_flag: Dictionary = {}        # PartDef.unlock_flag -> sale type
@export var hidden_type: String = SO_GEMA
## Time shortcuts with gems (GemProvider). The free alternative always exists (wait / quick race).
@export var refuel_gems: int = 0
@export var rush_repair_gems_by_rarity: Dictionary = {}
@export var gem_shortcuts_per_day: int = 0               # Marco (T-456): 2 per day
## Name change (Marco, T-491): the 1st is free, the next ones cost `rename_gems`; without VIP 1 per `rename_cooldown_days`
## (the account server's 30-day rule, T-456); VIP: VipDef.rename_cooldown_days (1 per week).
@export var rename_gems: int = 0
@export var rename_cooldown_days: int = 0
## Truck slots (Marco, T-491): `truck_slots_free` slot(s) to start, then one gem slot per price in `truck_slot_gems`
## (cap = free + gem slots = 3; VIP adds VipDef.extra_truck_slots = 4). Players who already own more trucks keep all of
## them as a courtesy (the migration is the truck-slot task, not here).
@export var truck_slots_free: int = 0
@export var truck_slot_gems: PackedInt32Array = []
## T-500: yen price of each cab (cab id -> base price, scaled like the models by EcoGame.body_price). Empty = every cab is
## free (today): a free cab can be on any number of trucks; a PAID one is one unit per truck (TruckUnits). Only counts
## with `vagas_caminhao` on (switch off = cabs free, as always).
@export var truck_cab_yen: Dictionary = {}
## Minors (Marco, T-491; docs/TERMOS_LEGAIS.md section 2): under `min_age` the game is blocked; from `min_age` to
## `adult_age - 1` real-money purchases are OFF until the guardian turns them on, and then capped at
## `minor_monthly_limit_brl_cents` per month; packs with hidden_for_minors are never shown to them.
@export var min_age: int = 0
@export var adult_age: int = 0
@export var minor_monthly_limit_brl_cents: int = 0
@export var packs: Array[GemPackDef] = []
@export var kits: Array[KitDef] = []
@export var season_pass: PassDef = null
@export var vip: VipDef = null

static var _main: ShopCatalog = null


static func main() -> ShopCatalog:
	if _main == null:
		_main = load(PATH) as ShopCatalog if ResourceLoader.exists(PATH) else ShopCatalog.new()
	return _main


## Tests: use another catalog (null = back to the file).
static func use_for_tests(c: ShopCatalog) -> void:
	_main = c


func rarity_of(d: PartDef) -> String:
	var r: String = String(d.rarity)
	return String(rarity_alias.get(r, r))


func sale_type(d: PartDef) -> String:
	if d == null:
		return ""
	if RetiredParts.has(String(d.id)):
		return RETIRADA
	if d.reward_of != "" or d.rival_exclusive != "":
		return KIT_CHEFE
	if d.factory_of != "":
		return SO_IENE
	var flag: String = String(d.unlock_flag)
	if flag != "" and type_by_unlock_flag.has(flag):
		return String(type_by_unlock_flag[flag])
	if d.shop_hidden:
		return hidden_type
	if gem_price_by_rarity.has(rarity_of(d)):
		return IENE_OU_GEMA
	return SO_IENE


## Mechanics and bodies: always yen only (performance and capacity are never sold for gems or money).
static func mech_sale_type(_id: String) -> String:
	return SO_IENE


## Gems for the part bought alone (0 = not for gems). A part that would give more than the yen shop (weight,
## durability, Destaque over the slot's cap) never gets a gem price: ShopRules.neutral.
func gem_price(d: PartDef) -> int:
	var t: String = sale_type(d)
	var g: int = 0
	if t == IENE_OU_GEMA:
		g = int(gem_price_by_rarity.get(rarity_of(d), 0))
	elif t == SO_GEMA:
		g = int(gem_only_price_by_rarity.get(rarity_of(d), gem_only_price_by_rarity.get("", 0)))
	if g <= 0 or not ShopRules.neutral(d, self):
		return 0
	return g


func yen_allowed(d: PartDef) -> bool:
	return sale_type(d) in YEN_TYPES


func pack(id: String) -> GemPackDef:
	for p in packs:
		if p != null and String(p.id) == id:
			return p
	return null


func pack_by_product(product_id: String) -> GemPackDef:
	for p in packs:
		if p != null and p.store_product_id == product_id:
			return p
	return null


func kit(id: String) -> KitDef:
	for k in kits:
		if k != null and String(k.id) == id:
			return k
	return null


## What a real-money product id is: {kind: "pack"|"pass"|"vip", def} ({} = unknown product).
func product(product_id: String) -> Dictionary:
	if product_id == "":
		return {}
	var p: GemPackDef = pack_by_product(product_id)
	if p != null:
		return {"kind": "pack", "def": p}
	if season_pass != null and season_pass.premium_product_id == product_id:
		return {"kind": "pass", "def": season_pass}
	if vip != null and vip.product_id == product_id:
		return {"kind": "vip", "def": vip}
	return {}


## Packs a player of this age may see (13-17: no hidden_for_minors pack). age < 0 = unknown: treated as a minor.
func visible_packs(age: int) -> Array[GemPackDef]:
	var minor: bool = age < 0 or age < adult_age
	var out: Array[GemPackDef] = []
	for p in packs:
		if p != null and not (minor and p.hidden_for_minors):
			out.append(p)
	return out


## Truck slots this player may use: the free ones + the gem slots bought (never above the list) + VIP's.
func truck_slot_cap(gem_slots_bought: int, vip_active: bool) -> int:
	var n: int = truck_slots_free + clampi(gem_slots_bought, 0, truck_slot_gems.size())
	if vip_active and vip != null:
		n += vip.extra_truck_slots
	return n


## Gems of the NEXT truck slot (0 = none left to buy).
func next_truck_slot_gems(gem_slots_bought: int) -> int:
	if gem_slots_bought < 0 or gem_slots_bought >= truck_slot_gems.size():
		return 0
	return truck_slot_gems[gem_slots_bought]


## Gems of a time shortcut (GemProvider.cost). 0 = not priced.
func shortcut_gems(use: String, rarity: String = "") -> int:
	match use:
		"refuel":
			return refuel_gems
		"rush_repair":
			return int(rush_repair_gems_by_rarity.get(String(rarity_alias.get(rarity, rarity)), 0))
	return 0
