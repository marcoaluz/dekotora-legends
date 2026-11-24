class_name FleetOps
extends RefCounted
## T-493 + T-500: truck-slot actions that need the GameState rules (owning a model, money, Fame, builds). `gs` = a
## GameState (the autoload or a player's profile on the server). Pure rules over the Dictionary are in TruckFleet,
## TruckUnits (cab/box units) and TruckSwap (the truck in editing). Everything here only runs with the `vagas_caminhao`
## switch on; with it off every action is refused and nothing is written.
##
## Actions (through the usual c_action -> GameState.apply_action; the server runs the same code on its copy, P64):
##   fleet_edit    "<slot>"          this truck becomes the truck IN EDITING (the whole garage edits it); NOT the principal
##   fleet_main    "<slot>"          this truck becomes the PRINCIPAL (the one used in races). Nothing else changes
##   fleet_add     "<slot>:<box>"    a truck on a free open slot with that box: a free box, a spare unit of a paid one, or
##                                   one more unit bought now with yen and Fame (buying the SPACE is shop_buy "slot:truck")
##   fleet_remove  "<slot>"          takes a non-principal truck off its slot (its pieces become spare, the builds are kept)
##   fleet_lock    "<slot>"          after the VIP ended: the player picks which truck stays locked
##   fleet_buy     "cab|body:<id>"   buys one more unit of a paid cab/box and puts it on the truck in editing
## Changing the cab or the box of the truck in editing is the usual select_cab / select_body / buy_body (GameState checks
## the units with piece_block / needs_unit).

const NAMES: Array[String] = ["fleet_edit", "fleet_main", "fleet_add", "fleet_remove", "fleet_lock", "fleet_buy"]


static func handles(action: String) -> bool:
	return action in NAMES


static func cat() -> ShopCatalog:
	return ShopCatalog.main()


## Creates the fleet on the first use and keeps it consistent. Returns true if the profile changed. Switch off = no-op.
static func ensure(gs: Node) -> bool:
	if not TruckFleet.on():
		return false
	var changed: bool = TruckFleet.migrate(gs.profile, cat(), TimeProvider.now())
	return TruckFleet.normalize(gs.profile, cat(), TruckFleet.vip_active(gs.profile)) or changed


static func vip(gs: Node) -> bool:
	return TruckFleet.vip_active(gs.profile)


## Translated reason the action would be refused ("" = it would run). No change to the profile except ensure().
static func reason(gs: Node, action: String, arg: String) -> String:
	return text(_check(gs, action, arg))


## Text of a reason key ("" stays ""; "!text" = already translated).
static func text(k: String) -> String:
	if k == "":
		return ""
	return k.substr(1) if k.begins_with("!") else Tr.t("fleet.reason." + k)


## Runs the action. Returns "" (done, not saved: GameState.fleet_do saves and tells the network) or the reason key.
static func run(gs: Node, action: String, arg: String) -> String:
	var k: String = _check(gs, action, arg)
	if k != "":
		return k
	var p: Dictionary = gs.profile
	var f: Dictionary = TruckFleet.data(p)
	match action:
		"fleet_edit":
			_edit(gs, int(arg))
		"fleet_main":
			var now: int = TimeProvider.now()
			var old: Dictionary = TruckFleet.truck_at(p, int(f["main"]))
			if not old.is_empty():
				old["used"] = now
			TruckFleet.truck_at(p, int(arg))["used"] = now
			f["main"] = int(arg)
		"fleet_add":
			var sp: PackedStringArray = arg.split(":")
			_add(gs, int(sp[0]), sp[1])
		"fleet_remove":
			_remove(gs, int(arg))
		"fleet_lock":
			var why: String = TruckFleet.lock_choice(p, int(arg), cat(), vip(gs))
			if why != "":
				return why
		"fleet_buy":
			var bp: PackedStringArray = ProfileBuilds.split_arg(arg)
			_buy(gs, bp[0], bp[1])
	TruckFleet.normalize(p, cat(), vip(gs))
	return ""


## "" = ok; otherwise a key of fleet.reason.* (or "!text" with an already translated text, e.g. the garage's own reason).
static func _check(gs: Node, action: String, arg: String) -> String:
	if not TruckFleet.on():
		return "off"
	ensure(gs)
	var p: Dictionary = gs.profile
	var c: ShopCatalog = cat()
	var v: bool = vip(gs)
	match action:
		"fleet_edit", "fleet_main", "fleet_remove", "fleet_lock":
			if not arg.is_valid_int():
				return "bad"
			var s: int = int(arg)
			if TruckFleet.truck_at(p, s).is_empty():
				return "no_truck"
			if action == "fleet_lock":
				return ""
			if action != "fleet_edit" and s == TruckFleet.main_slot(p):
				return "is_main"
			if action != "fleet_remove" and not TruckFleet.is_open(p, s, c, v):
				return "locked"
			return ""
		"fleet_add":
			var sp: PackedStringArray = arg.split(":")
			if sp.size() != 2 or not sp[0].is_valid_int():
				return "bad"
			var s2: int = int(sp[0])
			if not TruckFleet.is_open(p, s2, c, v):
				return "slot_closed"
			if not TruckFleet.truck_at(p, s2).is_empty():
				return "slot_taken"
			if not TruckUnits.valid(TruckUnits.BODY, sp[1]):
				return "bad"
			if spare(gs, TruckUnits.BODY, sp[1], -1) > 0:
				return ""
			return buy_block(gs, TruckUnits.BODY, sp[1])
		"fleet_buy":
			var bp: PackedStringArray = ProfileBuilds.split_arg(arg)
			if not TruckUnits.valid(bp[0], bp[1]):
				return "bad"
			if not TruckUnits.is_paid(bp[0], bp[1]):
				return "free"
			if not needs_unit(gs, bp[0], bp[1]):
				return "has_spare"
			return buy_block(gs, bp[0], bp[1])
	return "bad"


# ---------------------------------------------------------------- units of the truck in editing

## Spare units of a piece for the truck on `except_slot` (TruckUnits.UNLIMITED = free piece).
static func spare(gs: Node, kind: String, id: String, except_slot: int) -> int:
	return TruckUnits.spare(gs.profile, kind, id, except_slot, kind == TruckUnits.BODY and gs.body_owned(id))


static func _current(gs: Node, kind: String) -> String:
	return String(gs.profile.get("body", "base")) if kind == TruckUnits.BODY else CabCatalog.normalize(gs.profile.get("cab", ""))


## Switch on and the truck in editing would need ONE MORE unit of this paid piece (all on other trucks / none owned).
static func needs_unit(gs: Node, kind: String, id: String) -> bool:
	if not TruckFleet.on() or not TruckUnits.valid(kind, id) or not TruckUnits.is_paid(kind, id) or id == _current(gs, kind):
		return false
	ensure(gs)
	if kind == TruckUnits.CAB and TruckNode.FIXED_CAB.has(String(gs.profile.get("body", "base"))):
		return false                                  # the Canter uses no cab unit
	return spare(gs, kind, id, TruckFleet.edit_slot(gs.profile)) <= 0


## Can the truck in editing switch to this piece WITHOUT buying? "" or a reason key (in_use = on other trucks).
static func piece_block(gs: Node, kind: String, id: String) -> String:
	if not TruckFleet.on():
		return ""
	if not TruckUnits.valid(kind, id):
		return "bad"
	if kind == TruckUnits.CAB and not TruckUnits.cab_fits(String(gs.profile.get("body", "base")), id):
		return "no_fit"
	if not needs_unit(gs, kind, id):
		return ""
	return "in_use" if not TruckUnits.users(gs.profile, kind, id, TruckFleet.edit_slot(gs.profile)).is_empty() else "not_owned"


## Why one more unit cannot be bought ("" = it can): Fame and yen, with the garage's own texts ("!text").
static func buy_block(gs: Node, kind: String, id: String) -> String:
	var fame: int = TruckUnits.fame_needed(kind, id)
	if gs.fame() < fame:
		return "!" + Tr.t("garage.body_need_fame", [fame])
	if gs.money() < TruckUnits.price(kind, id):
		return "!" + Tr.t("garage.body_no_money")
	return ""


## Slots of the OTHER trucks carrying a piece (for "em uso na vaga N"), as "2, 3". `all` = also the truck in editing.
static func users_text(gs: Node, kind: String, id: String, all: bool = false) -> String:
	var out: PackedStringArray = []
	for s in TruckUnits.users(gs.profile, kind, id, -1 if all else TruckFleet.edit_slot(gs.profile)):
		out.append(str(s + 1))
	return ", ".join(out)


# ---------------------------------------------------------------- actions

## The truck on `slot` becomes the truck in editing (TruckSwap). Graneleira caps before its first use, like select_body.
static func _edit(gs: Node, slot: int) -> void:
	if slot == TruckFleet.edit_slot(gs.profile):
		return
	gs._grant_factory_parts()
	TruckSwap.swap_edit(gs.profile, slot)


## A truck on a free open slot with box `body`: a parked truck of that box comes back as it was (cab too, if still
## available); else a NEW truck at factory (cab: the box's factory cab or the profile's, if available; factory builds and
## factory mechanics). A paid box with no spare unit is bought now (one more unit). It does NOT become the principal.
static func _add(gs: Node, slot: int, body: String) -> void:
	var p: Dictionary = gs.profile
	var f: Dictionary = TruckFleet.data(p)
	if spare(gs, TruckUnits.BODY, body, -1) <= 0:
		gs.pay_body(body)
	gs._grant_factory_parts()
	var parked: Dictionary = f["parked"] as Dictionary
	var rec: Dictionary = {"slot": slot, "body": body, "used": 0}
	if parked.has(body) and parked[body] is Dictionary:
		var pk: Dictionary = parked[body]
		var want: String = CabCatalog.normalize(pk.get("cab", ""))
		rec["cab"] = TruckUnits.pick_cab(p, body, want)
		rec["cab_build"] = (pk["cab_build"] as Dictionary).duplicate(true) if rec["cab"] == want and pk.get("cab_build", null) is Dictionary \
			else TruckSwap.factory_cab_build(body)
		rec["body_build"] = (pk["body_build"] as Dictionary).duplicate(true) if pk.get("body_build", null) is Dictionary \
			else TruckSwap.factory_body_build(p, body)
		rec["mech"] = (pk["mech"] as Dictionary).duplicate(true) if pk.get("mech", null) is Dictionary else TruckSwap.factory_mech()
	else:
		rec["cab"] = TruckUnits.pick_cab(p, body, TruckFleet.cab_for(body, CabCatalog.normalize(p.get("cab", ""))))
		rec["cab_build"] = TruckSwap.factory_cab_build(body)
		rec["body_build"] = TruckSwap.factory_body_build(p, body)
		rec["mech"] = TruckSwap.factory_mech()
	parked.erase(body)
	(f["trucks"] as Array).append(rec)


## Takes a non-principal truck off its slot: if it is the one in editing, editing goes back to the principal first. Its
## pieces become spare (paid units stay the player's) and everything is parked by box (putting it back restores it).
static func _remove(gs: Node, slot: int) -> void:
	var p: Dictionary = gs.profile
	var f: Dictionary = TruckFleet.data(p)
	if slot == TruckFleet.edit_slot(p):
		_edit(gs, TruckFleet.main_slot(p))
	var t: Dictionary = TruckFleet.truck_at(p, slot)
	var body: String = String(t["body"])
	(f["parked"] as Dictionary)[body] = {"cab": String(t["cab"]),
		"cab_build": (t.get("cab_build", TruckSwap.factory_cab_build(body)) as Dictionary).duplicate(true),
		"body_build": (t.get("body_build", TruckSwap.factory_body_build(p, body)) as Dictionary).duplicate(true),
		"mech": (t.get("mech", TruckSwap.factory_mech()) as Dictionary).duplicate(true)}
	(f["trucks"] as Array).erase(t)


## One more unit of a paid cab/box on the truck in editing (the piece that leaves stays the player's, spare).
## Box: like GameState.buy_body (new box at factory, the cab stays). Cab: paid with yen, the box stays.
static func _buy(gs: Node, kind: String, id: String) -> void:
	var p: Dictionary = gs.profile
	if kind == TruckUnits.BODY:
		gs.pay_body(id)
		BuildOps.switch_to(gs, id, CabCatalog.normalize(p.get("cab", "")), true)
		return
	var price: int = TruckUnits.price(kind, id)
	p["money"] = gs.money() - price
	CareerStats.note_spend(p, "trucks", price)
	TruckUnits.add_unit(p, kind, id, false)
	BuildOps.switch_to(gs, String(p.get("body", "base")), id)


# ---------------------------------------------------------------- what the garage shows

## What the garage stage shows for a truck NOT in editing: {body, cab, installed, paint, cab_paint, decals} with only the
## parts the player still owns ({} = the truck in editing / no truck: the stage shows the profile as always).
static func view(gs: Node, slot: int) -> Dictionary:
	var p: Dictionary = gs.profile
	var t: Dictionary = TruckFleet.truck_at(p, slot)
	if t.is_empty() or slot == TruckFleet.edit_slot(p):
		return {}
	var body: String = String(t["body"])
	var bb: Variant = t.get("body_build", null)
	var b: Dictionary = TruckSwap.owned_only(p, bb as Dictionary if bb is Dictionary else TruckSwap.factory_body_build(p, body))
	var cb: Variant = t.get("cab_build", null)
	var c: Dictionary = TruckSwap.owned_only(p, cb as Dictionary if cb is Dictionary else TruckSwap.factory_cab_build(body))
	var inst: Dictionary = {}
	var srcs: Array = [[b, ProfileBuilds.BODY], [c, ProfileBuilds.CAB]]
	for pair in srcs:
		var kind: String = String(pair[1])
		var si: Dictionary = (pair[0] as Dictionary).get("installed", {}) as Dictionary
		for slot_name in si:
			if ProfileBuilds.kind_of_slot(String(slot_name)) == kind:
				inst[String(slot_name)] = String(si[slot_name])
	var decals: Array = []
	for d in (b.get("decals", []) as Array) + (c.get("decals", []) as Array):
		decals.append(d)
	return {"body": body, "cab": String(t["cab"]), "installed": inst, "paint": String(b.get("paint", ProfileBuilds.DEFAULT_PAINT)),
		"cab_paint": String(c.get("paint", ProfileBuilds.DEFAULT_PAINT)), "decals": decals}


## Number of parts on a truck (in editing: the profile; others: their builds).
static func parts_count(gs: Node, slot: int) -> int:
	if slot == TruckFleet.edit_slot(gs.profile):
		return (gs.profile.get("installed", {}) as Dictionary).size()
	return (view(gs, slot).get("installed", {}) as Dictionary).size()


## Mechanics of a truck (in editing: the profile's fields).
static func mech_of(gs: Node, slot: int) -> Dictionary:
	var p: Dictionary = gs.profile
	if slot == TruckFleet.edit_slot(p):
		return TruckSwap.capture_mech(p)
	var t: Dictionary = TruckFleet.truck_at(p, slot)
	var m: Variant = t.get("mech", null)
	return m as Dictionary if m is Dictionary else TruckSwap.factory_mech()
