class_name PerfProfile
extends RefCounted
## T-600 item 3: the workshop levels in the profile. Pure over the profile Dictionary (client and server, P64).
##   profile["perf"] = {"schema": 1, "tires": 1, "engine": 3, ...}   levels of the truck IN EDITING (missing = N1)
## Per truck: "perf" is one of the mechanics of each truck (TruckSwap.MECH_FIELDS), so with the truck slots on every truck
## keeps its own levels in its fleet record (mech.perf) and the garage edits the one in editing, unchanged.
## Versioned by its own `schema` (NOT GameState.SAVE_VERSION: an older server would throw away a save with a higher one).
## Migration (schema 0 -> 1, once): every truck starts at N1 and the old items bought (owned_mech: eng_i6_tuned, eng_v8,
## turbo_single, turbo_twin, jake_brake, tires_sport, PerfLevelDef.legacy_ids) become the equivalent level, even without
## the stage won (already paid). Runs only with the switch on (off = the profile is not touched, like the truck slots).

const KEY := "perf"
const SCHEMA: int = 1


static func on_profile(p: Dictionary) -> bool:
	return p.get(KEY, null) is Dictionary and int((p[KEY] as Dictionary).get("schema", 0)) >= SCHEMA


## Levels of the truck in editing, every category filled (1..data max). The race clamps to the edition (descriptor).
static func levels(p: Dictionary) -> Dictionary:
	return PerfCatalog.full(p.get(KEY, {}))


static func level(p: Dictionary, cat: String) -> int:
	return int(levels(p).get(cat, 1))


## Writes one level (the caller checked price, money and lock).
static func set_level(p: Dictionary, cat: String, n: int) -> void:
	var d: Dictionary = data(p)
	d[cat] = clampi(n, 1, PerfCatalog.data_max())


## The stored record (created at schema 1 with every category N1 when missing).
static func data(p: Dictionary) -> Dictionary:
	if not on_profile(p):
		var lv: Dictionary = PerfCatalog.uniform(1)
		lv["schema"] = SCHEMA
		p[KEY] = lv
	return p[KEY] as Dictionary


## Record to store (schema + every category) built from levels.
static func record(lv: Dictionary) -> Dictionary:
	var out: Dictionary = PerfCatalog.full(lv)
	out["schema"] = SCHEMA
	return out


## Levels the old items bought give (the best item of each category; N1 when none).
static func from_legacy(owned_mech: Dictionary) -> Dictionary:
	var out: Dictionary = PerfCatalog.uniform(1)
	for c in PerfCatalog.categories():
		for n in range(2, PerfCatalog.data_max() + 1):
			var d: PerfLevelDef = PerfCatalog.level_def(c, n)
			if d == null:
				continue
			for id in d.legacy_ids:
				if owned_mech.has(String(id)) and n > int(out[c]):
					out[c] = n
	return out


## Schema 0 -> 1 (once): the truck in editing and every fleet record get the levels of the old items. Returns true if
## something changed. Idempotent (schema already 1 = only fills a missing category).
static func migrate(p: Dictionary) -> bool:
	if on_profile(p):
		var cur: Dictionary = p[KEY] as Dictionary
		var fixed: Dictionary = record(cur)
		if fixed.hash() != cur.hash():
			p[KEY] = fixed
			return true
		return false
	var lv: Dictionary = from_legacy(p.get("owned_mech", {}) as Dictionary)
	p[KEY] = record(lv)
	for t in TruckFleet.trucks(p):
		if t is Dictionary and (t as Dictionary).get("mech", null) is Dictionary and not ((t as Dictionary)["mech"] as Dictionary).has(KEY):
			((t as Dictionary)["mech"] as Dictionary)[KEY] = record(lv)
	return true


## Online (P64): when the server adopts a client's profile (it played offline, `rev` higher), the levels stay the
## server's (a save edited to N5 does not pass). A level the client bought offline is paid back in yen at today's price
## (the yen still follow the old rule, CONTA_LOJA.md E2). Returns the yen paid back. Also for every fleet record.
static func keep_server_copy(client: Dictionary, server: Dictionary) -> int:
	if not on_profile(client) and not on_profile(server):
		return 0
	var s_lv: Dictionary = levels(server) if on_profile(server) else from_legacy(server.get("owned_mech", {}) as Dictionary)
	var refund: int = _refund(levels(client), s_lv)
	client[KEY] = record(s_lv)
	for t in TruckFleet.trucks(client):
		var cm: Variant = (t as Dictionary).get("mech", null) if t is Dictionary else null
		if not (cm is Dictionary) or not (cm as Dictionary).has(KEY):
			continue
		var sm: Variant = TruckFleet.truck_at(server, int((t as Dictionary).get("slot", -1))).get("mech", null)
		var srv: Dictionary = PerfCatalog.full((sm as Dictionary).get(KEY, {})) if sm is Dictionary else PerfCatalog.uniform(1)
		refund += _refund(PerfCatalog.full((cm as Dictionary)[KEY]), srv)
		(cm as Dictionary)[KEY] = record(srv)
	if refund > 0:
		client["money"] = int(client.get("money", 0)) + refund
	return refund


static func _refund(client_lv: Dictionary, server_lv: Dictionary) -> int:
	var out: int = 0
	for c in PerfCatalog.categories():
		for n in range(int(server_lv[c]) + 1, int(client_lv[c]) + 1):
			out += PerfRules.price(c, n)
	return out

