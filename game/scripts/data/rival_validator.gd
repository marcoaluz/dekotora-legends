class_name RivalValidator
extends RefCounted
## T-314: automatic check of a rival truck (RivalLevelDef) with the rules of the garage (PartRules, DeckStack, encaixes
## medidos: nenhuma peca sobrepoe outra, zonas de farol e lanterna protegidas pelo encaixe medido de cada peca). Refuses
## an invalid part, a broken fit or an empty required slot and says why (pt-BR / en, i18n "creator.issue.*").
## Status of a level: "empty" (not built), "incomplete" (has problems) or "ready". Pure (no scene tree).

## Slots every truck must have (the player's truck starts with both: GameState.DEFAULT_PARTS).
const REQUIRED_SLOTS: Array[String] = ["front_bumper", "rear_bumper"]
const EMPTY := "empty"
const INCOMPLETE := "incomplete"
const READY := "ready"


## Problems of the level: [{"code", "slot", "id", "key", "args"}]. Empty array = ready (or empty level).
static func issues(lv: RivalLevelDef) -> Array:
	var out: Array = []
	if lv == null or lv.is_empty():
		return out
	if BodyDef.find(lv.body) == null:
		out.append(_issue("body", "", lv.body, [lv.body]))
		return out
	if lv.cab != "" and not CabCatalog.is_valid(lv.cab):
		out.append(_issue("cab", "", lv.cab, [lv.cab]))
	var cab: String = lv.cab if lv.cab != "" else BodyDef.default_cab(lv.body, CabCatalog.DEFAULT)
	for slot in lv.installed:
		var s: String = String(slot)
		var id: String = String(lv.installed[slot])
		var d: PartDef = TruckConfig.part_def(id)
		if d == null:
			out.append(_issue("part_missing", s, id, [id]))
			continue
		if RetiredParts.has(id):
			out.append(_issue("part_retired", s, id, [_part_name(id)]))
			continue
		var want: String = DeckStack.LOWER_SLOT if s == DeckStack.SLOT else s
		if String(d.slot) != want:
			out.append(_issue("slot_mismatch", s, id, [_part_name(id), _slot_name(s)]))
			continue
		if s == DeckStack.SLOT:
			continue                                  # 2nd deck level: checked below
		var why: String = PartRules.reason_key(d, lv.body, cab, lv.installed)
		if why != "" and why != "reason.use_gates":
			var reason: String = Tr.t(why, [Tr.t("body." + d.factory_of)]) if why == "reason.factory_only" else Tr.t(why)
			out.append(_issue("unfit", s, id, [_part_name(id), reason]))
	var pairs: Dictionary = {}
	for a in PartRules.EXCLUSIVE:                     # grade x frisos, peca do teto x 2o nivel do deque
		if lv.installed.has(a):
			for b in PartRules.conflicts_of(String(a)):
				var pk: String = (String(a) + ":" + String(b)) if String(a) < String(b) else (String(b) + ":" + String(a))
				if lv.installed.has(b) and not pairs.has(pk):
					pairs[pk] = true
					out.append(_issue("conflict", String(a), String(lv.installed[a]), [_part_name(String(lv.installed[a])), _part_name(String(lv.installed[b]))]))
	if lv.installed.has(DeckStack.SLOT):
		var top: String = String(lv.installed[DeckStack.SLOT])
		var low: String = String(lv.installed.get(DeckStack.LOWER_SLOT, ""))
		var ok: bool = low != "" and low != top and TruckConfig.part_def(low) != null and TruckConfig.part_def(top) != null
		if ok:
			ok = DeckStack.fits(DeckStack.truck_data(lv.body, cab), TruckConfig.part_def(low).accessory_id, TruckConfig.part_def(top).accessory_id)
		if not ok:
			out.append(_issue("stack", DeckStack.SLOT, top, [_part_name(top)]))
	for s in REQUIRED_SLOTS:
		if String(lv.installed.get(s, "")) == "":
			out.append(_issue("required", s, "", [_slot_name(s)]))
	if lv.engine != "" and not ResourceLoader.exists("res://data/engines/%s.tres" % lv.engine):
		out.append(_issue("mech", "", lv.engine, [lv.engine]))
	for m in [lv.turbo, lv.exhaust]:
		if String(m) != "" and not ResourceLoader.exists("res://data/engines/%s.tres" % m):
			out.append(_issue("mech", "", String(m), [String(m)]))
	if not ProfileBuilds.valid_hex(lv.paint) or not ProfileBuilds.valid_hex(lv.cab_paint):
		out.append(_issue("paint", "", "", []))
	if not lv.decals.is_empty() and BuildOps.clean_decals(lv.decals) == null:
		out.append(_issue("decals", "", "", []))
	if not lv.light_pattern in LightPatterns.IDS:
		out.append(_issue("lights", "", lv.light_pattern, [lv.light_pattern]))
	if lv.horn != "" and not HornCatalog.is_valid(lv.horn):
		out.append(_issue("horn", "", lv.horn, [lv.horn]))
	return out


static func status(lv: RivalLevelDef) -> String:
	if lv == null or lv.is_empty():
		return EMPTY
	return READY if issues(lv).is_empty() else INCOMPLETE


## Statuses of the levels of a rival ([s1, s2]; T-380: [s1] for a single-level rival).
static func statuses(id: String) -> Array[String]:
	var out: Array[String] = []
	var rv: RivalDef = RivalCatalog.find(id)
	for n in range(1, (rv.level_count() if rv != null else RivalCatalog.LEVELS) + 1):
		out.append(status(RivalCatalog.level(id, n)))
	return out


## Text (pt-BR / en) of one problem.
static func text(issue: Dictionary) -> String:
	return Tr.t(String(issue["key"]), issue.get("args", []) as Array)


static func _issue(code: String, slot: String, id: String, args: Array) -> Dictionary:
	return {"code": code, "slot": slot, "id": id, "key": "creator.issue." + code, "args": args}


static func _part_name(id: String) -> String:
	var k: String = "part." + id
	var t: String = Tr.t(k)
	return t if t != k else id


static func _slot_name(slot: String) -> String:
	var k: String = "slot." + slot
	var t: String = Tr.t(k)
	return t if t != k else slot
