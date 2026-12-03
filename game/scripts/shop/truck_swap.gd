class_name TruckSwap
extends RefCounted
## T-500: the truck IN EDITING lives in the profile's usual fields (body, cab, installed, paint, cab_paint, decals and the
## mechanics engine/turbo/exhaust/jake_brake/sport_tires/horn/engine_sound), so every garage action (buy, install, paint, decals,
## mechanics, cab/box switch...) works on it unchanged, on the client and on the server (same code, P64). Every other
## truck keeps those fields in its fleet record: cab_build, body_build (ProfileBuilds build) and mech.
## Swapping the truck in editing = the fields go into the old record, the new record goes into the fields.
## Pure over the profile Dictionary (no node, no network).

## Mechanics of each truck (Marco, T-500 answer 3: "motor, turbo, escape etc. pertencem a cada caminhão"). The items
## bought (owned_mech) stay the player's, like the decoration parts: an engine bought once may be installed on more than
## one truck. The engine/steering HEALTH (systems) stays the player's (repair and race result as before).
## T-506: + "engine_sound" (the engine sound bought, EngineSoundShop; "" = standard): one choice per truck too.
## T-600: + "perf" (levels of the Oficina, PerfProfile): each truck has its own (a truck that never had any = N1).
const MECH_FIELDS: Array[String] = ["engine", "turbo", "exhaust", "jake_brake", "sport_tires", "horn", "engine_sound", "perf"]
const UPGRADE_OF: Dictionary = {"jake_brake": "jake_brake", "sport_tires": "tires_sport"}   # field -> owned_mech id


## Factory mechanics (the ones every new profile starts with, always owned).
static func factory_mech() -> Dictionary:
	return {"engine": "eng_i6_std", "turbo": "turbo_none", "exhaust": "exh_std", "jake_brake": false, "sport_tires": false,
		"horn": HornCatalog.AUTO, "engine_sound": EngineSoundShop.STANDARD}


static func capture_mech(p: Dictionary) -> Dictionary:
	var fm: Dictionary = factory_mech()
	var out: Dictionary = {}
	for k in MECH_FIELDS:
		if k == PerfProfile.KEY:
			if p.has(k):
				out[k] = PerfProfile.record(PerfProfile.levels(p))
			continue
		out[k] = p.get(k, fm[k])
	return out


## Puts a truck's mechanics in the profile fields: only what the player still owns (anything else = factory).
static func put_mech(p: Dictionary, m: Dictionary) -> void:
	var fm: Dictionary = factory_mech()
	var own: Dictionary = p.get("owned_mech", {}) as Dictionary
	for k in MECH_FIELDS:
		if k == PerfProfile.KEY:                   # T-600: only when the workshop already wrote levels somewhere
			if p.has(k) or m.has(k):
				p[k] = PerfProfile.record(PerfCatalog.full(m.get(k, {})))
			continue
		var v: Variant = m.get(k, fm[k])
		match k:
			"engine", "turbo", "exhaust":
				p[k] = String(v) if own.has(String(v)) else String(fm[k])
			"jake_brake", "sport_tires":
				p[k] = bool(v) and own.has(String(UPGRADE_OF[k]))
			"horn":
				p[k] = String(v) if v is String and (String(v) == HornCatalog.AUTO or HornCatalog.is_valid(String(v))) else HornCatalog.AUTO
			"engine_sound":                        # T-506: only a sound the player still owns (else the standard)
				p[k] = EngineSoundShop.keep_value(p, v)


# ---------------------------------------------------------------- builds

## Factory cab build of a box (no parts, the model's factory colour; old boxes: white).
static func factory_cab_build(body: String) -> Dictionary:
	var bd: BodyDef = BodyDef.find(body)
	var hex: String = bd.default_paint.to_lower() if bd != null and ProfileBuilds.valid_hex(bd.default_paint) else ProfileBuilds.DEFAULT_PAINT
	return {"installed": {}, "paint": hex, "decals": []}


## Factory box build: the model's factory parts the player has (geisha mural of the pink box) and its factory colour.
static func factory_body_build(p: Dictionary, body: String) -> Dictionary:
	var b: Dictionary = factory_cab_build(body)
	var bd: BodyDef = BodyDef.find(body)
	var own: Dictionary = p.get("owned", {}) as Dictionary
	if bd != null:
		for pid in bd.factory_parts:
			var path: String = "res://data/parts/%s.tres" % String(pid)
			var d: PartDef = load(path) as PartDef if ResourceLoader.exists(path) else null
			if d != null and own.has(String(pid)):
				(b["installed"] as Dictionary)[String(d.slot)] = String(pid)
	return b


## Copy of a build with only the parts the player still has (sold / retired / refunded ones are skipped; the record
## keeps them written down, like the saved builds of T-273).
static func owned_only(p: Dictionary, b: Dictionary) -> Dictionary:
	var out: Dictionary = b.duplicate(true)
	var own: Dictionary = p.get("owned", {}) as Dictionary
	var inst: Dictionary = {}
	var src: Dictionary = b.get("installed", {}) as Dictionary
	for slot in src:
		var id: String = String(src[slot])
		if own.has(id) and not RetiredParts.has(id):
			inst[String(slot)] = id
	out["installed"] = inst
	return out


## The profile's truck as a record of a truck that is NOT in editing (everything copied).
static func capture(p: Dictionary) -> Dictionary:
	return {"body": String(p.get("body", "base")), "cab": CabCatalog.normalize(p.get("cab", "")),
		"cab_build": ProfileBuilds.capture(p, ProfileBuilds.CAB), "body_build": ProfileBuilds.capture(p, ProfileBuilds.BODY),
		"mech": capture_mech(p)}


## Puts record `t` in the profile's usual fields and strips the off-profile copies from it.
static func restore(p: Dictionary, t: Dictionary) -> void:
	var body: String = String(t.get("body", "base"))
	ProfileBuilds.migrate(p)
	p["body"] = body
	p["cab"] = CabCatalog.normalize(t.get("cab", ""))
	var bb: Variant = t.get("body_build", null)
	var cb: Variant = t.get("cab_build", null)
	ProfileBuilds.put(p, ProfileBuilds.BODY, owned_only(p, bb as Dictionary if bb is Dictionary else factory_body_build(p, body)))
	ProfileBuilds.put(p, ProfileBuilds.CAB, owned_only(p, cb as Dictionary if cb is Dictionary else factory_cab_build(body)))
	var m: Variant = t.get("mech", null)
	put_mech(p, m as Dictionary if m is Dictionary else factory_mech())
	for k in ["cab_build", "body_build", "mech"]:
		t.erase(k)


## The truck on `slot` becomes the truck in editing (its record goes into the profile fields; the one that was there
## keeps everything in its record). Returns false if there is no truck there or it already is the one.
static func swap_edit(p: Dictionary, slot: int) -> bool:
	if not TruckFleet.exists(p):
		return false
	var f: Dictionary = TruckFleet.data(p)
	var cur_slot: int = int(f.get("edit", f.get("main", 0)))
	var nw: Dictionary = TruckFleet.truck_at(p, slot)
	if nw.is_empty() or slot == cur_slot:
		return false
	var cur: Dictionary = TruckFleet.truck_at(p, cur_slot)
	if not cur.is_empty():
		cur.merge(capture(p), true)
	restore(p, nw)
	f["edit"] = slot
	return true


## The profile's fields as the PRINCIPAL truck would have them (a copy; the profile is not touched). Used by the race
## descriptor while another truck is in editing.
static func as_principal(p: Dictionary) -> Dictionary:
	var c: Dictionary = p.duplicate(true)
	if TruckFleet.exists(c):
		swap_edit(c, TruckFleet.main_slot(c))
	return c
