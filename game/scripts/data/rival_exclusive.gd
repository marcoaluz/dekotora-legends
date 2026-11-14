class_name RivalExclusive
extends RefCounted
## T-382: pecas EXCLUSIVAS de um rival (PartDef.rival_exclusive = id do RivalDef). Codigo puro (sem cena): o editor de
## rivais mostra "Exclusiva de <rival>" e lista os AVISOS (nao bloqueiam o nivel; o validador continua igual):
##  - "other":     a peca e exclusiva de um rival e esta instalada num nivel de OUTRO rival (dois rivais com a mesma);
##  - "same_slot": o mesmo rival tem duas exclusivas no mesmo encaixe (so uma pode ficar instalada; T-416: menos quando
##                 uma e a ALTERNATIVA declarada da outra, PartDef.alt_of);
##  - "unknown":   a peca diz ser exclusiva de um rival que nao existe.
## Textos em i18n "creator.exclusive_of" e "creator.warn.exclusive_<codigo>" (pt-BR e en).

const PARTS_DIR := "res://data/parts/"


## Dono da peca ("" = nao e exclusiva).
static func owner_of(d: PartDef) -> String:
	return d.rival_exclusive if d != null else ""


## "Exclusiva de <nome do rival>" ("" se a peca nao e exclusiva).
static func label(d: PartDef) -> String:
	var o: String = owner_of(d)
	if o == "":
		return ""
	var rv: RivalDef = RivalCatalog.find(o)
	return Tr.t("creator.exclusive_of", [RivalDef.shown_name(rv) if rv != null else o])


## Todas as pecas exclusivas do disco (tambem as escondidas da loja: PartUnlocks).
static func exclusive_parts() -> Array[PartDef]:
	var out: Array[PartDef] = []
	var files: Array = Array(DirAccess.get_files_at(PARTS_DIR))
	files.sort()
	for f in files:
		var name: String = String(f).trim_suffix(".remap")
		if not name.ends_with(".tres"):
			continue
		var d: PartDef = TruckConfig.part_def(name.get_basename())
		if d != null and d.rival_exclusive != "":
			out.append(d)
	return out


## Avisos. `parts` = pecas exclusivas; `levels` = {id do rival: [RivalLevelDef...]}; `known` = ids de rivais que existem.
## Cada aviso: {code, part, owner, rival, level, other, slot}. Puro (os testes montam tudo na mao).
static func collisions(parts: Array, levels: Dictionary, known: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var by_id: Dictionary = {}
	var by_owner_slot: Dictionary = {}
	for p in parts:
		var d: PartDef = p as PartDef
		if d == null or d.rival_exclusive == "":
			continue
		by_id[String(d.id)] = d
		if not d.rival_exclusive in known:
			out.append({"code": "unknown", "part": String(d.id), "owner": d.rival_exclusive})
			continue
		var k: String = "%s|%s" % [d.rival_exclusive, d.slot]
		if by_owner_slot.has(k):
			var first: PartDef = by_owner_slot[k]
			if d.alt_of == String(first.id) or first.alt_of == String(d.id):   # T-416: alternativas declaradas
				continue
			out.append({"code": "same_slot", "part": String(first.id), "other": String(d.id), "owner": d.rival_exclusive,
				"slot": String(d.slot)})
		else:
			by_owner_slot[k] = d
	var rids: Array = levels.keys()
	rids.sort()
	for rid in rids:
		var lvs: Array = levels[rid]
		for i in lvs.size():
			var lv: RivalLevelDef = lvs[i] as RivalLevelDef
			if lv == null or lv.is_empty():
				continue
			for pid in lv.part_ids():
				var d: PartDef = by_id.get(String(pid), null)
				if d != null and d.rival_exclusive != String(rid) and d.rival_exclusive in known:
					out.append({"code": "other", "part": String(pid), "owner": d.rival_exclusive, "rival": String(rid),
						"level": lv.level if lv.level > 0 else i + 1})
	return out


## Os avisos de agora (pecas do disco x niveis de todos os rivais do RivalCatalog).
static func current() -> Array[Dictionary]:
	var parts: Array[PartDef] = exclusive_parts()
	if parts.is_empty():
		return []
	var levels: Dictionary = {}
	var known: Array = []
	for rv in RivalCatalog.all():
		var rid: String = String(rv.id)
		known.append(rid)
		var lvs: Array = []
		for n in range(1, rv.level_count() + 1):
			lvs.append(RivalCatalog.level(rid, n))
		levels[rid] = lvs
	return collisions(parts, levels, known)


## Os avisos que envolvem o rival `rid` (como dono ou como quem usa a peca).
static func for_rival(list: Array, rid: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for w in list:
		if String(w.get("owner", "")) == rid or String(w.get("rival", "")) == rid:
			out.append(w)
	return out


## Texto do aviso (pt-BR / en).
static func text(w: Dictionary) -> String:
	match String(w["code"]):
		"other":
			return Tr.t("creator.warn.exclusive_other", [_part(String(w["part"])), _rival(String(w["owner"])), int(w["level"]),
				_rival(String(w["rival"]))])
		"same_slot":
			return Tr.t("creator.warn.exclusive_same_slot", [_part(String(w["part"])), _part(String(w["other"])),
				_rival(String(w["owner"])), Tr.t("slot." + String(w["slot"]))])
		"unknown":
			return Tr.t("creator.warn.exclusive_unknown", [_part(String(w["part"])), String(w["owner"])])
	return ""


static func _part(id: String) -> String:
	var k: String = "part." + id
	var t: String = Tr.t(k)
	return t if t != k else id


static func _rival(id: String) -> String:
	var rv: RivalDef = RivalCatalog.find(id)
	return RivalDef.shown_name(rv) if rv != null else id
