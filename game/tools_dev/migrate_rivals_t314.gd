extends SceneTree
## T-314: moves every loose data/rivals/<id>.tres into data/rivals/<id>/rival.tres and creates nivel_1/2/3.tres with
## the truck the rival already had (RivalLevelDef.from_legacy: same parts, colours, cab and lights as the T-313 race),
## so nothing changes in the game until Marco edits the levels. Idempotent (a rival with its folder is skipped).
## Usage (project root): godot --headless --path game -s res://tools_dev/migrate_rivals_t314.gd [-- --dry]

const ORDER: Array[String] = ["rival_coast", "rival_urban", "rival_mountain", "boss_kanto"]


func _initialize() -> void:
	var dry: bool = "--dry" in OS.get_cmdline_user_args()
	var root: String = RivalCatalog.DIR
	var moved: int = 0
	for f in DirAccess.get_files_at(root):
		if not f.ends_with(".tres"):
			continue
		var id: String = f.get_basename()
		if ResourceLoader.exists(RivalCatalog.def_path(id)):
			print("MIGRATE_T314 ja migrado: ", id)
			continue
		var rv: RivalDef = load(root + f) as RivalDef
		if rv == null:
			push_error("MIGRATE_T314 nao e RivalDef: " + f)
			continue
		var k: int = ORDER.find(id)
		rv.slot = k + 1 if k >= 0 else 0
		if rv.boss and rv.boss_rank == 0:
			rv.boss_rank = 1
		print("MIGRATE_T314 %s -> %s (slot %d, chefe %d, %d pecas)" % [f, RivalCatalog.def_path(id), rv.slot, rv.boss_rank, rv.part_ids.size()])
		if dry:
			continue
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(root + id))
		var err: int = ResourceSaver.save(rv, RivalCatalog.def_path(id))
		for n in range(1, RivalCatalog.LEVELS + 1):
			var lv: RivalLevelDef = RivalLevelDef.from_legacy(rv, n)
			err = err if err != OK else ResourceSaver.save(lv, RivalCatalog.level_path(id, n))
		if err != OK:
			push_error("MIGRATE_T314 erro %d ao gravar %s" % [err, id])
			continue
		DirAccess.remove_absolute(ProjectSettings.globalize_path(root + f))
		moved += 1
	print("MIGRATE_T314 OK movidos=%d" % moved)
	quit()
