extends SceneTree
## T-375: rivals from 3 truck levels to 2 (RivalMigration). Backup FIRST in user://backups/rivais_3para2_<date>/ (JSON
## with the 3 levels + raw .tres of every rival), then new nivel_2 = old 3 if ready (else old 2), nivel_3.tres leaves
## the project, and docs/rivais_migracao_t375.json lists what was left out (REPORT_RIVAIS.md shows it).
## Idempotent (a rival without nivel_3.tres is skipped). Usage (project root):
##   godot --headless --path game -s res://tools_dev/migrate_rivals_t375.gd [-- --dry | --resummarize=AAAA-MM-DD]


func _initialize() -> void:
	var dry: bool = "--dry" in OS.get_cmdline_user_args()
	var date: String = Time.get_date_string_from_system()
	var dir: String = RivalMigration.backup_dir(date)
	for a in OS.get_cmdline_user_args():                    # --resummarize=AAAA-MM-DD: rewrite the summary from that backup
		if a.begins_with("--resummarize="):
			var bdir: String = RivalMigration.backup_dir(a.substr(14))
			var sm0: Dictionary = RivalMigration.summary(RivalMigration.report_from_backup(bdir), a.substr(14))
			RivalMigration.write_summary(sm0)
			print("MIGRATE_T375 resumo refeito de %s: %d rivais" % [ProjectSettings.globalize_path(bdir), (sm0["rivals"] as Array).size()])
			quit()
			return
	var reports: Array = []
	for id in RivalCatalog.ids():
		if not RivalMigration.needs(id):
			print("MIGRATE_T375 nada a migrar (sem nivel_3): ", id)
			continue
		if dry:
			var c: Dictionary = RivalMigration.choose(RivalMigration._level_dict(id, 2), RivalMigration._level_dict(id, 3))
			print("MIGRATE_T375 DRY %s novo N2 <- antigo N%d (%s), descarta=%d, N2=%s N3=%s" % [id, int(c["source"]), String(c["why"]),
				int(c["discarded"]), String(c["s2"]), String(c["s3"])])
			continue
		var r: Dictionary = RivalMigration.migrate(id, dir)
		reports.append(r)
		if String(r["error"]) != "":
			push_error("MIGRATE_T375 %s ERRO: %s" % [id, String(r["error"])])
		else:
			print("MIGRATE_T375 %s novo N2 <- antigo N%d (%s), descarta=%d, backup=%s" % [id, int(r["source"]), String(r["why"]),
				int(r["discarded"]), String(r["backup"])])
	if not dry and not reports.is_empty():
		var sm: Dictionary = RivalMigration.summary(reports, date)
		RivalMigration.write_summary(sm)
		var f := FileAccess.open(dir + "migracao.json", FileAccess.WRITE)
		if f != null:
			f.store_string(JSON.stringify(sm, "\t", false))
			f.close()
	print("MIGRATE_T375 OK migrados=%d backup=%s" % [reports.filter(func(r: Dictionary) -> bool: return bool(r["migrated"])).size(),
		ProjectSettings.globalize_path(dir)])
	quit()
