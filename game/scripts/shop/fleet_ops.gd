class_name FleetOps
extends RefCounted
## T-493: truck-slot actions that need the GameState rules (owning a model, money, Fame, builds). `gs` = a GameState (the
## autoload or a player's profile on the server). Pure rules over the Dictionary are in TruckFleet. Everything here only
## runs with the `vagas_caminhao` switch on; with it off every action is refused and nothing is written.
##
## Actions (through the usual c_action -> GameState.apply_action; the server runs the same code on its copy, P64):
##   fleet_main    "<slot>"         this truck becomes the principal (the one used in races)
##   fleet_add     "<slot>:<model>" puts a truck on a free open slot: a model the player owns, or buys it now with yen
##                                  and Fame like the garage always did (buying the SPACE is shop_buy "slot:truck")
##   fleet_remove  "<slot>"         takes a non-principal truck off its slot (the model stays owned, the build is kept)
##   fleet_lock    "<model>"        after the VIP ended: the player picks which truck stays locked

const NAMES: Array[String] = ["fleet_main", "fleet_add", "fleet_remove", "fleet_lock"]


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
	var k: String = _check(gs, action, arg)
	return "" if k == "" else Tr.t("fleet.reason." + k) if not k.begins_with("!") else k.substr(1)


## Runs the action. Returns "" (done, not saved: GameState.fleet_do saves and tells the network) or the reason key.
static func run(gs: Node, action: String, arg: String) -> String:
	var k: String = _check(gs, action, arg)
	if k != "":
		return k
	var p: Dictionary = gs.profile
	match action:
		"fleet_main":
			_set_main(gs, int(arg))
		"fleet_add":
			var sp: PackedStringArray = arg.split(":")
			_add(gs, int(sp[0]), sp[1])
		"fleet_remove":
			var t: Dictionary = TruckFleet.truck_at(p, int(arg))
			(TruckFleet.data(p)["parked"] as Dictionary)[String(t["body"])] = {"cab": String(t["cab"]),
				"cab_build": (t.get("cab_build", TruckFleet.factory_cab_build(String(t["body"]))) as Dictionary).duplicate(true)}
			(TruckFleet.data(p)["trucks"] as Array).erase(t)
		"fleet_lock":
			var why: String = TruckFleet.lock_choice(p, arg, cat(), vip(gs))
			if why != "":
				return why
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
		"fleet_main", "fleet_remove":
			if not arg.is_valid_int():
				return "bad"
			var s: int = int(arg)
			var t: Dictionary = TruckFleet.truck_at(p, s)
			if t.is_empty():
				return "no_truck"
			if s == TruckFleet.main_slot(p):
				return "is_main"
			if action == "fleet_main" and not TruckFleet.is_open(p, s, c, v):
				return "locked"
			return ""
		"fleet_add":
			var sp: PackedStringArray = arg.split(":")
			if sp.size() != 2 or not sp[0].is_valid_int():
				return "bad"
			var s2: int = int(sp[0])
			var body: String = sp[1]
			if not TruckFleet.is_open(p, s2, c, v):
				return "slot_closed"
			if not TruckFleet.truck_at(p, s2).is_empty():
				return "slot_taken"
			if not body.is_valid_filename() or BodyDef.find(body) == null:
				return "bad"
			if TruckFleet.slot_of_body(p, body) >= 0:
				return "in_fleet"
			if not gs.body_owned(body):
				var why: String = String(gs.can_buy_body(body))
				if why != "":
					return "!" + why
			return ""
		"fleet_lock":
			return "" if TruckFleet.slot_of_body(p, arg) >= 0 else "no_truck"
	return "bad"


## The truck on `slot` becomes the principal: the old one keeps its cab build in the fleet, the cargo build goes to
## builds.body (BuildOps.switch_to, T-273) and the new one brings back its own cab build.
static func _set_main(gs: Node, slot: int) -> void:
	var p: Dictionary = gs.profile
	var f: Dictionary = TruckFleet.data(p)
	var now: int = TimeProvider.now()
	var old: Dictionary = TruckFleet.truck_at(p, int(f["main"]))
	var nw: Dictionary = TruckFleet.truck_at(p, slot)
	if not old.is_empty():
		old["cab_build"] = ProfileBuilds.capture(p, ProfileBuilds.CAB)
		old["used"] = now
	gs._grant_factory_parts()                       # T-283: graneleira caps before its first use (same as select_body)
	BuildOps.switch_to(gs, String(nw["body"]), String(nw["cab"]))
	var cb: Variant = nw.get("cab_build", null)
	ProfileBuilds.put(p, ProfileBuilds.CAB, BuildOps.owned_only(gs, cb as Dictionary if cb is Dictionary
		else TruckFleet.factory_cab_build(String(nw["body"]))))
	nw.erase("cab_build")
	nw["used"] = now
	f["main"] = slot


## A truck on a free open slot: a model already owned (comes back as it was if it was parked; a cargo used before keeps
## its T-273 build; the cab starts at factory) or bought now with yen/Fame (all at factory, like GameState.buy_body).
## It does NOT become the principal.
static func _add(gs: Node, slot: int, body: String) -> void:
	var p: Dictionary = gs.profile
	var f: Dictionary = TruckFleet.data(p)
	var fresh: bool = not gs.body_owned(body)
	if fresh:
		gs.pay_body(body)
	var parked: Dictionary = f["parked"] as Dictionary
	var rec: Dictionary = {"slot": slot, "body": body, "used": 0}
	if parked.has(body) and not fresh:
		var pk: Dictionary = parked[body]
		rec["cab"] = String(pk.get("cab", TruckFleet.cab_for(body, CabCatalog.DEFAULT)))
		rec["cab_build"] = (pk.get("cab_build", TruckFleet.factory_cab_build(body)) as Dictionary).duplicate(true)
	else:                                           # a new truck: cab at factory (the cargo keeps its T-273 build, if any)
		rec["cab"] = TruckFleet.cab_for(body, CabCatalog.normalize(p.get("cab", "")))
		rec["cab_build"] = TruckFleet.factory_cab_build(body)
	parked.erase(body)
	if fresh or ProfileBuilds.stored(p, ProfileBuilds.BODY, body) == null:
		ProfileBuilds.store(p, ProfileBuilds.BODY, body, BuildOps.default_build(gs, ProfileBuilds.BODY, body))
	(f["trucks"] as Array).append(rec)


## MODELO > Carroceria with the switch on: picking a model that is already a truck of the fleet makes THAT truck the
## principal (instead of changing the principal's model). Returns "" (handled: done), "pass" (not in the fleet: the
## usual select_body replaces the principal's model) or a reason key (locked truck).
static func select_body(gs: Node, id: String) -> String:
	ensure(gs)
	var s: int = TruckFleet.slot_of_body(gs.profile, id)
	if s < 0 or s == TruckFleet.main_slot(gs.profile):
		return "pass"
	if not TruckFleet.is_open(gs.profile, s, cat(), vip(gs)):
		return "locked"
	_set_main(gs, s)
	TruckFleet.normalize(gs.profile, cat(), vip(gs))
	return ""


## What the garage stage shows for a non-principal truck: {body, cab, installed, paint, cab_paint, decals} with only the
## parts the player still owns ({} = the principal / no truck: the stage shows the profile as always).
static func view(gs: Node, slot: int) -> Dictionary:
	var p: Dictionary = gs.profile
	var t: Dictionary = TruckFleet.truck_at(p, slot)
	if t.is_empty() or slot == TruckFleet.main_slot(p):
		return {}
	var body: String = String(t["body"])
	var bb: Variant = ProfileBuilds.stored(p, ProfileBuilds.BODY, body)
	var b: Dictionary = BuildOps.owned_only(gs, bb as Dictionary if bb is Dictionary else BuildOps.default_build(gs, ProfileBuilds.BODY, body))
	var cb: Variant = t.get("cab_build", null)
	var c: Dictionary = BuildOps.owned_only(gs, cb as Dictionary if cb is Dictionary else TruckFleet.factory_cab_build(body))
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


## Number of parts on a truck (principal: the profile; others: their builds).
static func parts_count(gs: Node, slot: int) -> int:
	if slot == TruckFleet.main_slot(gs.profile):
		return (gs.profile.get("installed", {}) as Dictionary).size()
	return (view(gs, slot).get("installed", {}) as Dictionary).size()
