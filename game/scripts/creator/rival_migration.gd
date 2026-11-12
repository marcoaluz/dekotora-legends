class_name RivalMigration
extends RefCounted
## T-375 (editor/tools only): rivals go from 3 truck levels to 2 (Marco, ajuste ao prompt 21). Rule of the migration:
##   new Level 1 = old Level 1;
##   new Level 2 = old Level 3 when it is READY (validator), else old Level 2;
##   safety (no work lost): old Level 2 EMPTY and old Level 3 built but incomplete -> new Level 2 = old Level 3.
## Before touching a rival, the WHOLE rival with its 3 levels goes to user://backups/rivais_3para2_<date>/ (one JSON per
## rival in the T-314 format + a raw copy of every .tres). The level that was left out is listed in the report
## (docs/rivais_migracao_t375.json -> "Migração 3 → 2 níveis" in docs/REPORT_RIVAIS.md). A forced level 3 of a
## stage (RivalDef.stage_levels) becomes 2. Idempotent: a rival without nivel_3.tres is skipped.

const OLD_LEVELS: int = 3
const BACKUP_PREFIX := "rivais_3para2_"
const SUMMARY_DOC := "../docs/rivais_migracao_t375.json"     # relative to res:// (docs folder, not in the builds)


static func old_path(id: String, n: int) -> String:
	return RivalCatalog.root + id + "/nivel_%d.tres" % n


## The rival still has the 3rd level file (layout before T-375)?
static func needs(id: String) -> bool:
	return id != "" and FileAccess.file_exists(old_path(id, OLD_LEVELS))


static func _level_dict(id: String, n: int) -> Dictionary:
	var p: String = old_path(id, n)
	if not FileAccess.file_exists(p):
		var e := RivalLevelDef.new()
		e.level = n
		return e.to_dict()
	var lv: RivalLevelDef = ResourceLoader.load(p, "", ResourceLoader.CACHE_MODE_IGNORE) as RivalLevelDef
	if lv == null:
		lv = RivalLevelDef.new()
	var d: Dictionary = lv.to_dict()
	d["level"] = n
	return d


## Which old level becomes the new Level 2. l2/l3 = RivalLevelDef dictionaries.
## {"source": 2|3, "discarded": 0|2|3 (0 = nothing with content left out), "s2": status, "s3": status, "why": text}
static func choose(l2: Dictionary, l3: Dictionary) -> Dictionary:
	var s2: String = RivalValidator.status(RivalLevelDef.from_dict(l2))
	var s3: String = RivalValidator.status(RivalLevelDef.from_dict(l3))
	var source: int = 2
	var why: String = "o antigo Nível 3 não estava pronto: fica o antigo Nível 2"
	if s3 == RivalValidator.READY:
		source = 3
		why = "o antigo Nível 3 estava pronto"
	elif s3 != RivalValidator.EMPTY and s2 == RivalValidator.EMPTY:
		source = 3
		why = "o antigo Nível 3 estava incompleto, mas o Nível 2 estava vazio: fica o 3 para não perder trabalho"
	elif s3 == RivalValidator.EMPTY:
		why = "o antigo Nível 3 estava vazio: fica o antigo Nível 2"
	var other: int = 2 if source == 3 else 3
	var other_status: String = s2 if other == 2 else s3
	var discarded: int = other if other_status != RivalValidator.EMPTY else 0
	if discarded != 0 and _same_truck(l2, l3):
		discarded = 0                                # the two levels were the same truck: nothing really lost
	return {"source": source, "discarded": discarded, "s2": s2, "s3": s3, "why": why}


static func _same_truck(a: Dictionary, b: Dictionary) -> bool:
	var aa: Dictionary = a.duplicate(true)
	var bb: Dictionary = b.duplicate(true)
	aa.erase("level")
	bb.erase("level")
	return JSON.stringify(aa, "", true) == JSON.stringify(bb, "", true)


## Forced levels of the stages: 3 -> 2 (the final truck); 1 and 2 stay.
static func remap_stage_levels(d: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for k in d:
		out[k] = clampi(int(d[k]), 1, RivalCatalog.LEVELS)
	return out


static func backup_dir(date: String = Time.get_date_string_from_system()) -> String:
	return RivalStore.backup_root + BACKUP_PREFIX + date + "/"


## Migrates one rival. Returns {"id", "migrated": bool, "source", "discarded", "why", "backup", "stage_levels_before",
## "stage_levels_after", "error"}.
static func migrate(id: String, dir: String) -> Dictionary:
	var rep: Dictionary = {"id": id, "migrated": false, "error": ""}
	if not needs(id):
		rep["why"] = "já tinha 2 níveis"
		return rep
	var rv: RivalDef = RivalCatalog.find(id)
	if rv == null:
		rep["error"] = "rival.tres não encontrado"
		return rep
	var old: Dictionary = {}
	for n in range(1, OLD_LEVELS + 1):
		old[str(n)] = _level_dict(id, n)
	# 1. backup first (JSON of the whole rival + the raw files); nothing is written if the backup fails
	DirAccess.make_dir_recursive_absolute(dir + id + "/")
	var full: Dictionary = {"format": RivalJson.FORMAT, "version": RivalJson.VERSION, "rival": RivalJson.rival_to_dict(rv), "levels": old}
	var f := FileAccess.open(dir + id + ".json", FileAccess.WRITE)
	if f == null:
		rep["error"] = "não consegui gravar o backup em " + dir
		return rep
	f.store_string(JSON.stringify(full, "\t", false))
	f.close()
	for fname in DirAccess.get_files_at(RivalCatalog.root + id + "/"):    # raw copy: a ".remap" file is copied as it is
		DirAccess.copy_absolute(ProjectSettings.globalize_path(RivalCatalog.root + id + "/" + fname),
			ProjectSettings.globalize_path(dir + id + "/" + fname))
	if not FileAccess.file_exists(dir + id + "/nivel_3.tres"):
		rep["error"] = "backup do nivel_3.tres falhou"
		return rep
	# 2. new Level 2
	var c: Dictionary = choose(old["2"], old["3"])
	var nl2: RivalLevelDef = RivalLevelDef.from_dict(old[str(int(c["source"]))])
	nl2.level = 2
	if RivalStore.save_level(id, nl2) != OK:
		rep["error"] = "não consegui gravar o novo nivel_2.tres"
		return rep
	# 3. forced levels of the stages
	rep["stage_levels_before"] = rv.stage_levels.duplicate()
	var after: Dictionary = remap_stage_levels(rv.stage_levels)
	if JSON.stringify(after) != JSON.stringify(rv.stage_levels):
		rv.stage_levels = after
		RivalStore.save_rival(rv)
	rep["stage_levels_after"] = after
	# 4. the 3rd file leaves the project (the backup keeps it)
	RivalStore._forget(old_path(id, OLD_LEVELS))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(old_path(id, OLD_LEVELS)))
	rep.merge({"migrated": true, "source": int(c["source"]), "discarded": int(c["discarded"]), "why": String(c["why"]),
		"s2": String(c["s2"]), "s3": String(c["s3"]), "backup": ProjectSettings.globalize_path(dir + id + ".json")}, true)
	return rep


## Report rebuilt from a backup folder (the JSON of each rival with its 3 old levels): same fields as migrate().
static func report_from_backup(dir: String) -> Array:
	var out: Array = []
	for f in DirAccess.get_files_at(dir):          # plain .json files of user:// (never ".remap")
		if not f.ends_with(".json") or f == "migracao.json":
			continue
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(dir + f))
		if not (d is Dictionary) or not ((d as Dictionary).get("levels", null) is Dictionary):
			continue
		var lv: Dictionary = (d as Dictionary)["levels"]
		if not lv.has("3"):
			continue
		var c: Dictionary = choose(lv.get("2", {}) as Dictionary, lv["3"] as Dictionary)
		out.append({"id": f.get_basename(), "migrated": true, "error": "", "source": int(c["source"]), "discarded": int(c["discarded"]),
			"why": String(c["why"]), "s2": String(c["s2"]), "s3": String(c["s3"]), "backup": ProjectSettings.globalize_path(dir + f)})
	return out


## Every rival of the catalog. Returns the reports (one per rival).
static func migrate_all(dir: String = backup_dir()) -> Array:
	var out: Array = []
	for id in RivalCatalog.ids():
		out.append(migrate(id, dir))
	return out


## Summary for the report (docs/rivais_migracao_t375.json): only the rivals really migrated.
static func summary(reports: Array, date: String) -> Dictionary:
	var rows: Array = []
	for r in reports:
		if bool((r as Dictionary).get("migrated", false)):
			rows.append(r)
	return {"date": date, "rule": "novo N1 = antigo N1; novo N2 = antigo N3 se pronto, senão antigo N2", "rivals": rows}


static func write_summary(sm: Dictionary, path: String = ProjectSettings.globalize_path("res://").path_join(SUMMARY_DOC).simplify_path()) -> int:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(JSON.stringify(sm, "\t", false))
	f.close()
	return OK


## Markdown lines of the migration section of REPORT_RIVAIS.md ([] = no migration summary).
static func report_lines(path: String = ProjectSettings.globalize_path("res://").path_join(SUMMARY_DOC).simplify_path()) -> PackedStringArray:
	var md := PackedStringArray()
	if not FileAccess.file_exists(path):
		return md
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (d is Dictionary):
		return md
	md.append("## Migração 3 → 2 níveis (T-375, %s)" % String((d as Dictionary).get("date", "")))
	md.append("")
	md.append("Regra: %s. Backup completo (os 3 níveis de cada rival) em `user://backups/%s<data>/`." % [String(d.get("rule", "")), BACKUP_PREFIX])
	md.append("")
	md.append("| Rival | Novo Nível 2 veio do | Por quê | Descartado (está no backup) | Status antigo Nível 2 / Nível 3 |")
	md.append("| --- | --- | --- | --- | --- |")
	var words: Dictionary = {"ready": "pronto", "incomplete": "incompleto", "empty": "vazio"}
	for r in (d as Dictionary).get("rivals", []):
		var rr: Dictionary = r
		var disc: int = int(rr.get("discarded", 0))
		md.append("| `%s` | antigo Nível %d | %s | %s | %s / %s |" % [String(rr["id"]), int(rr.get("source", 2)), String(rr.get("why", "")),
			("antigo Nível %d" % disc) if disc != 0 else "nada (o outro nível estava vazio ou era igual)",
			words.get(String(rr.get("s2", "")), "?"), words.get(String(rr.get("s3", "")), "?")])
	md.append("")
	return md
