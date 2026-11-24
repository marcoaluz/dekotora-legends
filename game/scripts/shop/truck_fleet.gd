class_name TruckFleet
extends RefCounted
## T-493 + T-500: truck slots ("vagas de caminhão", docs/LOJA_PROPOSTA.md 1.6) as pure rules over the profile Dictionary
## (no node, no network): the server runs exactly this. Everything only works with the `vagas_caminhao` switch ON
## (ShopFlags); with it OFF nothing here is called and the profile never gets a "fleet" field (the game stays as it was).
##
## WHAT IS ONE TRUCK (T-500, Marco 2026-11-24, replaces the T-493 definition): a CAB + a BOX (cargo model, each with its
## size) on a slot, with its own builds and its own MECHANICS. Paid cabs/boxes are one unit per truck (TruckUnits);
## free ones are unlimited. Two pointers (T-500 answer 2):
##   PRINCIPAL ("main") = the truck used in races (online and offline). Only that.
##   IN EDITING ("edit") = the truck in the profile's usual fields (body, cab, installed, paint, cab_paint, decals,
##     engine, turbo, exhaust, jake_brake, sport_tires, horn), so the whole garage edits it unchanged (TruckSwap).
## Outside the garage the truck in editing is always the principal (GameState.fleet_end_edit when leaving the garage and
## on load); the race descriptor reads the principal anyway (TruckSwap.as_principal).
##
##   fleet = {
##     schema: 2,
##     trucks:  [{slot, body, cab, used, cab_build, body_build, mech}]   (the 3 last only on trucks NOT in editing)
##     main: slot of the principal       edit: slot of the truck in editing
##     courtesy: N   first N slots open for good (migration: whoever already had N trucks keeps all of them)
##     locked:  [slot]   trucks on a closed slot (the VIP ended or a gem slot was refunded); never deleted
##     pending: bool     a truck got locked by default (the one used longest ago) and the player has not confirmed yet
##     units:   {"body:<id>": n, "cab:<id>": n}   paid pieces owned (TruckUnits)
##     parked:  {box id: {cab, cab_build, body_build, mech}}   trucks taken off a slot (putting the box back restores it)
##   }
## Slot positions: 0..free-1 = free slots; then one per price in ShopCatalog.truck_slot_gems (gem slots, bought in order);
## then VipDef.extra_truck_slots (VIP slots); higher positions exist only through courtesy. Gem slots bought are the
## wallet items "slot:truck:<n>" (server copy, refunds revoke them like any gem item: Wallet.refund_credit).

const KEY := "fleet"
const SCHEMA: int = 2
const OFFER := "slot:truck"                 # shop_buy offer of the next gem slot
const ITEM_PREFIX := "slot:truck:"          # wallet item key of a gem slot bought
const KIND_FREE := "free"
const KIND_GEM := "gem"
const KIND_VIP := "vip"
const KIND_COURTESY := "courtesy"
## Slot states for the screen (docs/LOJA_PROPOSTA.md, "Estados da vaga").
const BLOCKED := "blocked"                  # no space: tarp, chains and padlock over the platform (gem price or VIP seal)
const FREE := "free"                        # space bought: empty platform, waiting for a truck
const OCCUPIED := "occupied"                # a truck on it
const LOCKED_TRUCK := "locked_truck"        # a truck on a slot that closed (VIP ended): kept, cannot be used


static func on() -> bool:
	return ShopFlags.is_on("vagas_caminhao")


## VIP counts only with the VIP switch on and an active entitlement (server copy of the wallet).
static func vip_active(p: Dictionary) -> bool:
	return ShopFlags.is_on("vip") and Wallet.has_entitlement(p, VipDef.ENTITLEMENT)


static func exists(p: Dictionary) -> bool:
	return p.get(KEY, null) is Dictionary


static func data(p: Dictionary) -> Dictionary:
	return p[KEY] as Dictionary


static func trucks(p: Dictionary) -> Array:
	if not exists(p) or not (data(p).get("trucks", null) is Array):
		return []
	return data(p)["trucks"] as Array


## Gem slots the player holds (wallet items, so a refund takes them back).
static func gem_slots(p: Dictionary) -> int:
	var n: int = 0
	for k in (Wallet.ensure(p)["items"] as Dictionary).keys():
		if String(k).begins_with(ITEM_PREFIX):
			n += 1
	return n


static func truck_at(p: Dictionary, slot: int) -> Dictionary:
	for t in trucks(p):
		if int((t as Dictionary).get("slot", -1)) == slot:
			return t
	return {}


static func main_slot(p: Dictionary) -> int:
	return int(data(p).get("main", 0)) if exists(p) else 0


static func edit_slot(p: Dictionary) -> int:
	return int(data(p).get("edit", data(p).get("main", 0))) if exists(p) else 0


## Is another truck than the principal in editing?
static func editing_other(p: Dictionary) -> bool:
	return exists(p) and edit_slot(p) != main_slot(p)


static func courtesy(p: Dictionary) -> int:
	return int(data(p).get("courtesy", 0)) if exists(p) else 0


static func locked(p: Dictionary) -> Array:
	return data(p).get("locked", []) as Array if exists(p) and data(p).get("locked", null) is Array else []


## Cab a box comes with on a NEW truck: fixed cab (Canter), factory cab (homage trucks) or `fallback`.
static func cab_for(body: String, fallback: String) -> String:
	if TruckNode.FIXED_CAB.has(body):
		return CabCatalog.normalize(fallback)    # the Canter's cab comes with the box; the field keeps the big-truck cab
	return CabCatalog.normalize(BodyDef.default_cab(body, fallback))


# ---------------------------------------------------------------- slots

static func slot_kind(i: int, cat: ShopCatalog) -> String:
	var f: int = cat.truck_slots_free
	var g: int = cat.truck_slot_gems.size()
	var v: int = cat.vip.extra_truck_slots if cat.vip != null else 0
	if i < f:
		return KIND_FREE
	if i < f + g:
		return KIND_GEM
	if i < f + g + v:
		return KIND_VIP
	return KIND_COURTESY


## Position of a gem slot in truck_slot_gems (-1 = not a gem slot).
static func gem_index(i: int, cat: ShopCatalog) -> int:
	return i - cat.truck_slots_free if slot_kind(i, cat) == KIND_GEM else -1


static func is_open(p: Dictionary, i: int, cat: ShopCatalog, vip: bool) -> bool:
	if i < 0:
		return false
	if i < courtesy(p):
		return true
	match slot_kind(i, cat):
		KIND_FREE:
			return true
		KIND_GEM:
			return gem_index(i, cat) < gem_slots(p)
		KIND_VIP:
			return vip
	return false


## Slot positions that exist for this player: free + gem + VIP (always), more only through courtesy or a truck there.
static func slot_count(p: Dictionary, cat: ShopCatalog) -> int:
	var v: int = cat.vip.extra_truck_slots if cat.vip != null else 0
	var n: int = maxi(cat.truck_slots_free + cat.truck_slot_gems.size() + v, courtesy(p))
	for t in trucks(p):
		n = maxi(n, int((t as Dictionary)["slot"]) + 1)
	return n


## How many trucks fit now (open slots).
static func cap(p: Dictionary, cat: ShopCatalog, vip: bool) -> int:
	var n: int = 0
	for i in slot_count(p, cat):
		if is_open(p, i, cat, vip):
			n += 1
	return n


## Gem price of slot `i` (0 = not a gem slot or already open) and whether it is the NEXT one to buy (they go in order).
static func slot_price(p: Dictionary, i: int, cat: ShopCatalog) -> Dictionary:
	var j: int = gem_index(i, cat)
	if j < 0 or is_open(p, i, cat, false):
		return {"gems": 0, "next": false}
	return {"gems": int(cat.truck_slot_gems[j]), "next": j == gem_slots(p)}


## Everything the screen needs about slot `i`: {slot, kind, open, state, truck, main, edit, gems, next}.
static func state(p: Dictionary, i: int, cat: ShopCatalog, vip: bool) -> Dictionary:
	var open: bool = is_open(p, i, cat, vip)
	var t: Dictionary = truck_at(p, i)
	var st: String = BLOCKED
	if not t.is_empty():
		st = OCCUPIED if open else LOCKED_TRUCK
	elif open:
		st = FREE
	var pr: Dictionary = slot_price(p, i, cat)
	return {"slot": i, "kind": slot_kind(i, cat), "open": open, "state": st, "truck": t,
		"main": not t.is_empty() and i == main_slot(p), "edit": not t.is_empty() and i == edit_slot(p),
		"gems": int(pr["gems"]), "next": bool(pr["next"])}


## Lowest open slot without a truck (-1 = none).
static func first_free(p: Dictionary, cat: ShopCatalog, vip: bool) -> int:
	for i in slot_count(p, cat):
		if is_open(p, i, cat, vip) and truck_at(p, i).is_empty():
			return i
	return -1


# ---------------------------------------------------------------- migration and invariants

## First use with the switch on (TruckFleetMigrate.create). Returns true if it created the fleet.
static func migrate(p: Dictionary, cat: ShopCatalog, now: int) -> bool:
	return TruckFleetMigrate.create(p, cat, now)


## Keeps the fleet consistent with the profile: T-493 fleets upgraded, invalid trucks out, the truck in editing = the
## profile's body/cab, trucks on closed slots moved to free open slots, the principal never locked; when trucks get
## locked for the first time, the ones used longest ago are the locked ones (the player may pick another: lock_choice);
## a truck in editing that got locked goes back to the principal. Returns true if changed.
static func normalize(p: Dictionary, cat: ShopCatalog, vip: bool) -> bool:
	if not exists(p):
		return false
	var f: Dictionary = data(p)
	var before: String = JSON.stringify(f)
	TruckFleetMigrate.upgrade(p)
	for k in ["trucks", "locked"]:
		if not (f.get(k, null) is Array):
			f[k] = []
	for k2 in ["parked", "units"]:
		if not (f.get(k2, null) is Dictionary):
			f[k2] = {}
	f["schema"] = SCHEMA
	var clean: Array = []
	var seen_s: Dictionary = {}
	for t in f["trucks"]:
		if not (t is Dictionary):
			continue
		var td: Dictionary = t
		var b: String = String(td.get("body", ""))
		var s: int = int(td.get("slot", -1))
		if b == "" or BodyDef.find(b) == null or s < 0 or seen_s.has(s):
			continue
		td["slot"] = s
		td["cab"] = CabCatalog.normalize(td.get("cab", ""))
		seen_s[s] = true
		clean.append(td)
	f["trucks"] = clean
	_fix_edit(p, f, cat, vip)
	if truck_at(p, int(f.get("main", -1))).is_empty():
		f["main"] = int(f["edit"])
	_compact(p, f, cat, vip)
	var closed: Array = []
	for t2 in f["trucks"]:
		if not is_open(p, int(t2["slot"]), cat, vip):
			closed.append(t2)
	if not closed.is_empty() and (f["locked"] as Array).is_empty():
		_lock_oldest(p, f, closed.size(), cat, vip)
		f["pending"] = true
	var slots: Array = []
	for t3 in f["trucks"]:
		if not is_open(p, int(t3["slot"]), cat, vip):
			slots.append(int(t3["slot"]))
	slots.sort()
	f["locked"] = slots
	if slots.has(int(f["edit"])):                  # a locked truck is not edited: back to the principal
		TruckSwap.swap_edit(p, int(f["main"]))
	if slots.is_empty():
		f["pending"] = false
	return JSON.stringify(f) != before


## The truck in editing is the profile's body/cab (select_body/select_cab/buy_body change the profile, this follows).
static func _fix_edit(p: Dictionary, f: Dictionary, cat: ShopCatalog, vip: bool) -> void:
	var es: int = int(f.get("edit", f.get("main", 0)))
	var at: Dictionary = truck_at(p, es)
	if at.is_empty():
		var s: int = es if es >= 0 and is_open(p, es, cat, vip) else first_free(p, cat, vip)
		if s < 0:
			s = maxi(es, 0)
		at = {"slot": s, "body": "", "cab": "", "used": TimeProvider.now()}
		(f["trucks"] as Array).append(at)
		es = s
	f["edit"] = es
	at["body"] = String(p.get("body", "base"))
	at["cab"] = CabCatalog.normalize(p.get("cab", ""))
	for k in ["cab_build", "body_build", "mech"]:
		at.erase(k)


## Trucks on closed slots go to free open slots; the principal never stays on a closed slot (swaps with an open one).
static func _compact(p: Dictionary, f: Dictionary, cat: ShopCatalog, vip: bool) -> void:
	var list: Array = (f["trucks"] as Array).duplicate()
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["slot"]) < int(b["slot"]))
	for t in list:
		if is_open(p, int(t["slot"]), cat, vip):
			continue
		var s: int = first_free(p, cat, vip)
		if s >= 0:
			_swap(p, f, int(t["slot"]), s)
	var m: Dictionary = truck_at(p, int(f["main"]))
	if not m.is_empty() and not is_open(p, int(m["slot"]), cat, vip):
		for i in slot_count(p, cat):
			if is_open(p, i, cat, vip):
				_swap(p, f, int(m["slot"]), i)
				break


## Locks the `n` non-principal trucks used longest ago (Marco left the default to T-493: "o usado há mais tempo").
static func _lock_oldest(p: Dictionary, f: Dictionary, n: int, cat: ShopCatalog, vip: bool) -> void:
	var cands: Array = []
	for t in f["trucks"]:
		if int(t["slot"]) != int(f["main"]):
			cands.append(t)
	cands.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("used", 0)) < int(b.get("used", 0)) or (int(a.get("used", 0)) == int(b.get("used", 0))
			and int(a["slot"]) > int(b["slot"])))
	var want: Array = cands.slice(0, n)
	for t in f["trucks"]:
		if is_open(p, int(t["slot"]), cat, vip) or want.has(t):
			continue
		for w in want:                             # a truck that should not be locked trades places with one that should
			if is_open(p, int(w["slot"]), cat, vip):
				_swap(p, f, int(t["slot"]), int(w["slot"]))
				break


## Swaps what is on slots a and b (trucks and the main/edit pointers follow their truck).
static func _swap(p: Dictionary, f: Dictionary, a: int, b: int) -> void:
	var ta: Dictionary = truck_at(p, a)
	var tb: Dictionary = truck_at(p, b)
	if not ta.is_empty():
		ta["slot"] = b
	if not tb.is_empty():
		tb["slot"] = a
	for k in ["main", "edit"]:
		if int(f.get(k, -1)) == a:
			f[k] = b
		elif int(f.get(k, -1)) == b:
			f[k] = a


## The player picks which truck stays locked (after the VIP ended): the truck on `slot` trades places with a locked one.
## Returns "" or the reason key (fleet.reason.*).
static func lock_choice(p: Dictionary, slot: int, cat: ShopCatalog, vip: bool) -> String:
	if not exists(p):
		return "off"
	var f: Dictionary = data(p)
	if truck_at(p, slot).is_empty():
		return "no_truck"
	if slot == int(f["main"]):
		return "is_main"
	if (f["locked"] as Array).is_empty():
		return "nothing_locked"
	if not is_open(p, slot, cat, vip):
		f["pending"] = false                       # it is already the locked one: just confirms
		return ""
	for t in f["trucks"]:
		if not is_open(p, int(t["slot"]), cat, vip):
			_swap(p, f, slot, int(t["slot"]))
			break
	f["pending"] = false
	normalize(p, cat, vip)
	return ""


## Server sync (P64): the client never sets its own courtesy (the server's copy wins; with no server copy, never more
## than the trucks the migration would give). Units of paid pieces follow the old sync rule of models and money
## (CONTA_LOJA.md E2: bought with yen, also offline).
static func keep_server_copy(client_profile: Dictionary, server_profile: Dictionary) -> void:
	if not exists(client_profile):
		return
	var cf: Dictionary = data(client_profile)
	if exists(server_profile):
		cf["courtesy"] = courtesy(server_profile)
		return
	var n: int = 1
	var owned: Dictionary = client_profile.get("owned_bodies", {}) as Dictionary
	for k in owned:
		var bd: BodyDef = BodyDef.find(String(k))
		if bool(owned[k]) and bd != null and bd.price > 0:
			n += 1
	cf["courtesy"] = mini(int(cf.get("courtesy", 0)), n)
