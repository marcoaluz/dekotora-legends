class_name TruckUnits
extends RefCounted
## T-500: the PIECES of a truck (Marco, 2026-11-24: "caminhão = cabine + baú, cada um com seu tamanho") and the rule he
## picked, "peças únicas por vaga": every PAID cab and every PAID box (cargo model, BodyDef with price) is one unit that
## sits on ONE truck at a time; FREE ones (the old boxes base/leve/longo/canter/graneleira and, today, every cab) can be on
## any number of trucks. Two trucks with the same paid box = two units bought. Pure rules over the profile Dictionary
## (the server runs exactly this); only used with the `vagas_caminhao` switch on.
##
## Units owned: fleet.units {"body:<id>": n, "cab:<id>": n}. A paid model bought before the fleet existed (owned_bodies,
## the T-218 purchase) counts as 1. Units used: the trucks of the fleet (also the locked ones) that carry the piece.
##
## COMPATIBILITY (T-500, kept simple on purpose): every cab of CabCatalog.IDS fits every box except the Canter, whose cab is
## part of it (TruckNode.FIXED_CAB: box and cab come together, sold as one model). A truck with the Canter box uses no cab
## unit (its `cab` field is only the memory of the big-truck cab, like the profile's `cab` today).

const BODY := "body"
const CAB := "cab"
const UNLIMITED: int = 1 << 30


static func key(kind: String, id: String) -> String:
	return "%s:%s" % [kind, id]


## Base yen price of a piece (0 = free). Box: BodyDef.price; cab: ShopCatalog.truck_cab_yen (empty today).
static func base_price(kind: String, id: String) -> int:
	if kind == BODY:
		var bd: BodyDef = BodyDef.find(id)
		return bd.price if bd != null else 0
	return int(ShopCatalog.main().truck_cab_yen.get(id, 0))


static func price(kind: String, id: String) -> int:
	return EcoGame.body_price(base_price(kind, id))


static func fame_needed(kind: String, id: String) -> int:
	if kind == BODY:
		var bd: BodyDef = BodyDef.find(id)
		return bd.fame_required if bd != null else 0
	return 0


static func is_paid(kind: String, id: String) -> bool:
	return base_price(kind, id) > 0


static func valid(kind: String, id: String) -> bool:
	if kind == BODY:
		return id.is_valid_filename() and BodyDef.find(id) != null
	return kind == CAB and CabCatalog.is_valid(id)


## Does `cab` fit on `body`? (see COMPATIBILITY above: every big cab on every big box; on the Canter the value is only
## the stored memory, never shown, so any valid id is accepted and no unit is used.)
static func cab_fits(_body: String, cab: String) -> bool:
	return CabCatalog.is_valid(cab)


## The cab unit a truck uses ("" = none: Canter, whose cab comes with the box).
static func cab_unit_of(t: Dictionary) -> String:
	if TruckNode.FIXED_CAB.has(String(t.get("body", ""))):
		return ""
	return CabCatalog.normalize(t.get("cab", ""))


static func _units(p: Dictionary) -> Dictionary:
	var f: Variant = p.get(TruckFleet.KEY, null)
	if f is Dictionary and (f as Dictionary).get("units", null) is Dictionary:
		return (f as Dictionary)["units"] as Dictionary
	return {}


## Units the player has of a piece (UNLIMITED = free piece). `has_one` = the GameState says the player owns the model
## (owned_bodies or the test mode): at least 1.
static func owned(p: Dictionary, kind: String, id: String, has_one: bool = false) -> int:
	if not is_paid(kind, id):
		return UNLIMITED
	var n: int = int(_units(p).get(key(kind, id), 0))
	if kind == BODY and (has_one or bool((p.get("owned_bodies", {}) as Dictionary).get(id, false))):
		n = maxi(n, 1)
	return n


## Slots of the trucks carrying the piece (sorted), leaving `except_slot` out.
static func users(p: Dictionary, kind: String, id: String, except_slot: int = -1) -> Array[int]:
	var out: Array[int] = []
	for t in TruckFleet.trucks(p):
		var td: Dictionary = t
		var s: int = int(td.get("slot", -1))
		if s == except_slot:
			continue
		var on: String = String(td.get("body", "")) if kind == BODY else cab_unit_of(td)
		if on == id:
			out.append(s)
	out.sort()
	return out


## Units still free for the truck on `except_slot` (UNLIMITED = free piece; 0 = all on other trucks / none owned).
static func spare(p: Dictionary, kind: String, id: String, except_slot: int = -1, has_one: bool = false) -> int:
	var n: int = owned(p, kind, id, has_one)
	if n >= UNLIMITED:
		return UNLIMITED
	return maxi(0, n - users(p, kind, id, except_slot).size())


## One more unit bought (called right after paying). Keeps the old purchase (owned_bodies) counted.
static func add_unit(p: Dictionary, kind: String, id: String, had_one: bool) -> void:
	var f: Variant = p.get(TruckFleet.KEY, null)
	if not (f is Dictionary):
		return
	if not ((f as Dictionary).get("units", null) is Dictionary):
		(f as Dictionary)["units"] = {}
	var n: int = int(((f as Dictionary)["units"] as Dictionary).get(key(kind, id), 0))
	if kind == BODY and had_one:
		n = maxi(n, 1)
	((f as Dictionary)["units"] as Dictionary)[key(kind, id)] = n + 1


## First cab that may go on a new truck with `body`: `want` if it fits and has a spare unit, else the first free cab
## that fits (CabCatalog order). "" never happens while a free cab exists.
static func pick_cab(p: Dictionary, body: String, want: String) -> String:
	var w: String = CabCatalog.normalize(want)
	if TruckNode.FIXED_CAB.has(body) or (cab_fits(body, w) and spare(p, CAB, w) > 0):
		return w
	for c in CabCatalog.IDS:
		if cab_fits(body, String(c)) and spare(p, CAB, String(c)) > 0:
			return String(c)
	return w
