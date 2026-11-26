extends SceneTree
## T-369: which parts of each new boss do NOT fit his body/cab (PartRules.fits); prints the kept list.
## godot --headless --path game -s res://tools_dev/check_rival_fit_t369.gd

func _initialize() -> void:
	var gs: Node = root.get_node_or_null("GameState")
	for id in ["boss_punk", "boss_veteran", "boss_drift", "boss_geisha", "boss_suit", "boss_oyabun", "boss_kanto_02"]:
		var rv: RivalDef = RivalCatalog.find(id)
		if rv == null:
			print("FIT ", id, " nao existe")
			continue
		var bd: BodyDef = BodyDef.find(rv.body)
		var cab: String = String(bd.factory_cab) if bd != null else ""
		var kept: Array[String] = PartRules.fitting_ids(Array(rv.part_ids), rv.body, cab)
		var dropped: Array[String] = []
		for p in rv.part_ids:
			if not kept.has(p):
				dropped.append(p)
		print("FIT %s body=%s cab=%s kept=%d dropped=%s" % [id, rv.body, cab, kept.size(), str(dropped)])
	quit(0)
