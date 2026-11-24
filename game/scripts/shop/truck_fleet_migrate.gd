class_name TruckFleetMigrate
extends RefCounted
## T-500: creating the fleet (first use with `vagas_caminhao` on) and upgrading a T-493 fleet (schema 1) to the cab + box
## model of T-500 (schema 2). Pure over the profile Dictionary. Courtesy (Marco, T-491 and T-500): whoever already has
## pieces keeps ALL of them, nothing is taken away.
##
## Mechanics on migration (T-500, docs/DECISOES.md): every truck created by the migration gets a COPY of the profile's
## mechanics. Until now the mechanics were one for the whole profile, so every truck raced with them: the copy keeps each
## truck exactly as it drove yesterday, and creates nothing (the items stay the player's, owned_mech). Trucks added LATER
## (a new slot, a box bought for it) start with the factory mechanics, like a truck leaving the factory.


## First use: the truck in use = truck 1 (principal AND in editing); each PAID model already bought (owned_bodies) becomes
## a truck of its own with its cab, its stored builds (T-273) and a copy of the mechanics; each paid model counts as 1
## unit; more trucks than free slots = courtesy slots for good. Returns true if it created the fleet.
static func create(p: Dictionary, cat: ShopCatalog, now: int) -> bool:
	if TruckFleet.exists(p):
		return false
	var body: String = String(p.get("body", "base"))
	var cab: String = CabCatalog.normalize(p.get("cab", ""))
	var mech: Dictionary = TruckSwap.capture_mech(p)
	var list: Array = [{"slot": 0, "body": body, "cab": cab, "used": now}]
	var units: Dictionary = {}
	var owned: Dictionary = p.get("owned_bodies", {}) as Dictionary
	var keys: Array = owned.keys()
	keys.sort()
	for k in keys:
		var id: String = String(k)
		if not bool(owned[k]) or not TruckUnits.is_paid(TruckUnits.BODY, id) or BodyDef.find(id) == null:
			continue
		units[TruckUnits.key(TruckUnits.BODY, id)] = 1
		if id == body:
			continue
		var c: String = TruckFleet.cab_for(id, cab)
		list.append({"slot": list.size(), "body": id, "cab": c, "used": 0, "cab_build": _stored(p, ProfileBuilds.CAB, c,
			TruckSwap.factory_cab_build(id)), "body_build": _stored(p, ProfileBuilds.BODY, id, TruckSwap.factory_body_build(p, id)),
			"mech": mech.duplicate(true)})
	_cab_courtesy(list, units)
	p[TruckFleet.KEY] = {"schema": TruckFleet.SCHEMA, "trucks": list, "main": 0, "edit": 0,
		"courtesy": list.size() if list.size() > cat.truck_slots_free else 0, "locked": [], "pending": false, "units": units,
		"parked": {}}
	return true


## A T-493 fleet (schema 1: one truck per model, editing = the principal, locked by model name, mechanics of the profile)
## -> schema 2. Nothing is lost: the other trucks get their box build (it was in builds.body) and a copy of the mechanics.
static func upgrade(p: Dictionary) -> void:
	var f: Dictionary = TruckFleet.data(p)
	if int(f.get("schema", 1)) >= TruckFleet.SCHEMA:
		return
	var main: int = int(f.get("main", 0))
	f["edit"] = main
	var mech: Dictionary = TruckSwap.capture_mech(p)
	var old_locked: Array = f.get("locked", []) as Array if f.get("locked", null) is Array else []
	var locked: Array = []
	var list: Array = f.get("trucks", []) as Array if f.get("trucks", null) is Array else []
	for t in list:
		if not (t is Dictionary):
			continue
		var td: Dictionary = t
		var b: String = String(td.get("body", ""))
		if old_locked.has(b):
			locked.append(int(td.get("slot", -1)))
		if int(td.get("slot", -1)) == main:
			continue
		if not (td.get("cab_build", null) is Dictionary):
			td["cab_build"] = TruckSwap.factory_cab_build(b)
		if not (td.get("body_build", null) is Dictionary):
			td["body_build"] = _stored(p, ProfileBuilds.BODY, b, TruckSwap.factory_body_build(p, b))
		if not (td.get("mech", null) is Dictionary):
			td["mech"] = mech.duplicate(true)
	f["locked"] = locked
	var units: Dictionary = f.get("units", {}) as Dictionary if f.get("units", null) is Dictionary else {}
	var owned: Dictionary = p.get("owned_bodies", {}) as Dictionary
	for k in owned:
		if bool(owned[k]) and TruckUnits.is_paid(TruckUnits.BODY, String(k)):
			units[TruckUnits.key(TruckUnits.BODY, String(k))] = maxi(1, int(units.get(TruckUnits.key(TruckUnits.BODY, String(k)), 0)))
	_cab_courtesy(list, units)
	f["units"] = units
	var parked: Dictionary = f.get("parked", {}) as Dictionary if f.get("parked", null) is Dictionary else {}
	for b2 in parked:
		var pk: Dictionary = parked[b2] if parked[b2] is Dictionary else {}
		if not (pk.get("body_build", null) is Dictionary):
			pk["body_build"] = _stored(p, ProfileBuilds.BODY, String(b2), TruckSwap.factory_body_build(p, String(b2)))
		if not (pk.get("mech", null) is Dictionary):
			pk["mech"] = mech.duplicate(true)
		parked[b2] = pk
	f["parked"] = parked
	f["schema"] = TruckFleet.SCHEMA


## A paid cab already used by N trucks at migration time = N units (courtesy; today every cab is free, so nothing).
static func _cab_courtesy(list: Array, units: Dictionary) -> void:
	var count: Dictionary = {}
	for t in list:
		if t is Dictionary:
			var c: String = TruckUnits.cab_unit_of(t)
			if c != "" and TruckUnits.is_paid(TruckUnits.CAB, c):
				count[c] = int(count.get(c, 0)) + 1
	for c2 in count:
		var k: String = TruckUnits.key(TruckUnits.CAB, String(c2))
		units[k] = maxi(int(units.get(k, 0)), int(count[c2]))


static func _stored(p: Dictionary, kind: String, id: String, fallback: Dictionary) -> Dictionary:
	var s: Variant = ProfileBuilds.stored(p, kind, id)
	return (s as Dictionary).duplicate(true) if s is Dictionary else fallback
