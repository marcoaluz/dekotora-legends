extends TestCase
## T-314: editor de rivais (dados, regras e guarda). Pasta por rival (migracao sem mudar o caminhao da T-313), regra dos
## 3 niveis por encontro (+ nivel forcado por etapa, nivel vazio cai no de baixo), validador (peca invalida, encaixe
## quebrado, encaixe obrigatorio vazio), JSON ida e volta, salvar/desfazer/refazer/backup, relatorio "Congelar rivais",
## Modo Criador (flag, codigo) e o build de lancamento sem o editor.

const TMP := "user://test_rivals_t314/"


## Copies the real rivals into a temp root and points the catalog there (always call _done() at the end).
func _sandbox_root() -> void:
	RivalCatalog.root = RivalCatalog.DIR
	var dicts: Array = []
	for id in RivalCatalog.ids():
		dicts.append(RivalJson.to_dict(id))
	_wipe(TMP)
	RivalCatalog.root = TMP
	for d in dicts:
		RivalJson.write(d)
	RivalStore.clear_history()


func _done() -> void:
	RivalCatalog.root = RivalCatalog.DIR
	RivalStore.clear_history()
	RivalStore.backup_root = "user://backups/"
	_wipe(TMP)


func _wipe(dir: String) -> void:
	if not DirAccess.dir_exists_absolute(dir):
		return
	for sub in DirAccess.get_directories_at(dir):
		_wipe(dir + sub + "/")
	for f in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir + f)
	DirAccess.remove_absolute(dir)


func _level(body: String, cab: String, parts: Array) -> RivalLevelDef:
	var lv := RivalLevelDef.new()
	lv.body = body
	lv.cab = cab
	for id in parts:
		var d: PartDef = TruckConfig.part_def(String(id))
		lv.installed[String(d.slot) if d != null else "front_bumper"] = String(id)
	return lv


func _codes(lv: RivalLevelDef) -> Array:
	return RivalValidator.issues(lv).map(func(i: Dictionary) -> String: return String(i["code"]))


func test_rivals_live_in_folders() -> void:
	RivalCatalog.root = RivalCatalog.DIR
	var ids: Array[String] = RivalCatalog.ids()
	for id in ["rival_coast", "rival_urban", "rival_mountain", "boss_kanto_02"]:
		check(id in ids, "rival %s no catalogo" % id)
		check(ResourceLoader.exists(RivalCatalog.def_path(id)), "%s/rival.tres" % id)
		check(RivalCatalog.has_levels(id), "%s com nivel_1..2.tres (T-375)" % id)
		check(not FileAccess.file_exists(RivalCatalog.DIR + id + ".tres"), "arquivo solto antigo de %s saiu" % id)
	var prev: int = -1                                       # T-511: the order follows RivalDef.slot (the Marco edits it)
	for id in ids:
		var rv_s: RivalDef = RivalCatalog.find(id)
		var sl: int = rv_s.slot if rv_s != null and rv_s.slot > 0 else 999
		check(sl >= prev, "ordem da lista pelo slot (%s = %d)" % [id, sl])
		prev = sl
	for st in CampaignDef.main().all_stages():
		check(st.rival() != null, "etapa %s acha o rival" % st.id)
	var boss: RivalDef = RivalCatalog.find("boss_kanto_02")
	check(boss.boss and boss.boss_rank == 1, "boss_kanto_02 = caminhao do chefe 1 (Daigo Tanaka)")


## The migrated levels bring the SAME truck the T-313 race built from RivalDef (parts that fit, colours, cab, lights).
func test_migrated_levels_keep_the_t313_truck() -> void:
	RivalCatalog.root = RivalCatalog.DIR
	for rv in RivalCatalog.all():
		if rv.boss:
			continue                                   # T-369: os chefes tem caminhao proprio, editado no Criador
		var cab: String = BodyDef.default_cab(rv.body, "jac")
		var old: Array[String] = PartRules.fitting_ids(Array(rv.part_ids), rv.body, cab)
		for n in range(1, RivalCatalog.LEVELS + 1):
			var lv: RivalLevelDef = RivalCatalog.level(String(rv.id), n)
			check(lv != null and lv.level == n, "%s nivel %d com o numero certo" % [rv.id, n])
			var b: Dictionary = RivalTruck.build(lv)
			var got: Array = (b["ids"] as Array).duplicate()
			got.sort()
			var want: Array = Array(old)
			want.sort()
			check_eq(got, want, "%s nivel %d: mesmas pecas da T-313" % [rv.id, n])
			check_eq(String(b["body"]), rv.body, "%s modelo" % rv.id)
			check_eq(String(b["cab"]), cab, "%s cabine" % rv.id)
			check_eq(Color(String(b["paint"])).to_html(false), rv.paint.to_html(false), "%s cor" % rv.id)
			check_eq(String(b["light_pattern"]), "sequential", "%s luzes como antes" % rv.id)
			check(not bool(b["custom_mech"]), "%s motor padrao dos rivais (fisica igual)" % rv.id)
			if not rv.part_style.is_empty():
				check_eq((b["styles"] as Dictionary).get("mural_ryu_naniwa", {}).get("color", ""), "preto_vermelho", "chefe preto e vermelho")


func test_encounter_rule_picks_the_level() -> void:
	check_eq([RivalAppearance.level_for_count(0), RivalAppearance.level_for_count(1), RivalAppearance.level_for_count(2),
		RivalAppearance.level_for_count(7)], [1, 2, 2, 2], "T-375: 1o encontro = 1, do 2o em diante = 2")
	RivalCatalog.root = RivalCatalog.DIR
	var rv: RivalDef = RivalCatalog.find("rival_coast")
	var p: Dictionary = {}
	var seen: Array = []
	for k in 4:
		var ch: Dictionary = RivalAppearance.choose(p, rv)
		seen.append(int(ch["wanted"]))
		check(ch["def"] != null and int(ch["level"]) == int(ch["wanted"]), "nivel %d existe" % int(ch["wanted"]))
		RivalAppearance.record(p, "rival_coast")
	check_eq(seen, [1, 2, 2, 2], "encontros no save escolhem o nivel")
	check_eq(RivalAppearance.encounters(p, "rival_coast"), 4, "contador por rival no save")
	check_eq(RivalAppearance.encounters(p, "boss_kanto_02"), 0, "outro rival nao conta")
	var p2: Dictionary = {RivalAppearance.KEY: {"rival_coast": 1}}
	check_eq(RivalAppearance.choose(p2, rv)["wanted"], 2, "mesmo save = mesmo nivel (deterministico)")
	check_eq(RivalAppearance.choose(p2, rv, "", 1)["wanted"], 1, "nivel forcado (teste rapido)")


func test_stage_forces_a_level_and_empty_falls_back() -> void:
	_sandbox_root()
	var rv: RivalDef = RivalCatalog.find("rival_coast")
	rv.stage_levels = {"f01": 2}
	check_eq(RivalAppearance.choose({}, rv, "f01")["wanted"], 2, "chefe 1 sempre nivel 2 no duelo final")
	check_eq(RivalAppearance.choose({}, rv, "outra_etapa")["wanted"], 1, "outra etapa: pelos encontros")
	var empty := RivalLevelDef.new()
	empty.level = 2
	RivalStore.save_level("rival_coast", empty)
	var ch: Dictionary = RivalAppearance.choose({}, rv, "f01")
	check_eq(int(ch["level"]), 1, "nivel 2 vazio cai no 1")
	for n in [1]:
		var e := RivalLevelDef.new()
		e.level = n
		RivalStore.save_level("rival_coast", e)
	check(RivalAppearance.choose({}, rv, "f01")["def"] == null, "nenhum nivel pronto = caminhao antigo do RivalDef")
	var legacy: RivalLevelDef = RivalLevelDef.from_legacy(rv)
	check_eq(legacy.installed.size(), rv.part_ids.size(), "caminhao antigo com todas as pecas")
	rv.stage_levels = {}
	_done()


func test_validator_refuses_and_says_why() -> void:
	var ok: RivalLevelDef = _level("base", "chata", ["fb_basic", "rb_basic"])
	check_eq(RivalValidator.status(ok), RivalValidator.READY, "basico pronto")
	check_eq(RivalValidator.status(RivalLevelDef.new()), RivalValidator.EMPTY, "sem modelo = vazio")
	var bad: RivalLevelDef = _level("base", "chata", ["fb_basic", "rb_basic"])
	bad.installed["visor"] = "peca_que_nao_existe"
	check("part_missing" in _codes(bad), "peca invalida")
	var wrong: RivalLevelDef = _level("base", "chata", ["fb_basic", "rb_basic"])
	wrong.installed["visor"] = "rb_chrome"
	check("slot_mismatch" in _codes(wrong), "peca no encaixe errado")
	var unfit: RivalLevelDef = _level("dump", "chata", ["fb_basic", "rb_basic", "rocket_led"])
	check("unfit" in _codes(unfit), "foguete so em bau fechado (encaixe medido)")
	var miss: RivalLevelDef = _level("base", "chata", ["fb_basic"])
	check("required" in _codes(miss), "para-choque traseiro obrigatorio")
	var both: RivalLevelDef = _level("base", "chata", ["fb_basic", "rb_basic", "grille_bars_led"])
	both.installed["front_trim"] = "front_trim_chrome" if TruckConfig.part_def("front_trim_chrome") != null else _any_of_slot("front_trim")
	check("conflict" in _codes(both), "grade e frisos nunca juntos")
	var stack: RivalLevelDef = _level("base", "chata", ["fb_basic", "rb_basic"])
	stack.installed[DeckStack.SLOT] = "deck_led_box"
	check("stack" in _codes(stack), "2o nivel do deque sem o deque de baixo")
	var mech: RivalLevelDef = _level("base", "chata", ["fb_basic", "rb_basic"])
	mech.engine = "motor_x"
	check("mech" in _codes(mech), "motor invalido")
	for i in RivalValidator.issues(unfit):
		check(RivalValidator.text(i) != "" and not RivalValidator.text(i).begins_with("creator."), "motivo em texto: %s" % RivalValidator.text(i))
	check_eq(RivalValidator.status(unfit), RivalValidator.INCOMPLETE, "com problema = incompleto")


func _any_of_slot(slot: String) -> String:
	for f in DirAccess.get_files_at("res://data/parts/"):
		var d: PartDef = TruckConfig.part_def(f.trim_suffix(".remap").get_basename())
		if d != null and String(d.slot) == slot and not RetiredParts.has(String(d.id)):
			return String(d.id)
	return ""


func test_profile_round_trip_and_copy_from_my_truck() -> void:
	RivalCatalog.root = RivalCatalog.DIR
	var lv: RivalLevelDef = RivalCatalog.level("rival_coast", 1)
	var back := RivalLevelDef.new()
	back.level = 1
	back.capture_from(lv.to_profile(), true)
	check(back.same_as(lv), "nivel -> perfil da garagem -> nivel sem perder nada")
	back.engine = ""
	var p: Dictionary = lv.to_profile()
	p["engine"] = "eng_v8"
	back.capture_from(p, true)
	check_eq(back.engine, "eng_v8", "trocar o motor na garagem grava o motor do nivel")
	var mine: Dictionary = {"body": "leve", "cab": "jac", "installed": {"front_bumper": "fb_basic", "rear_bumper": "rb_basic"},
		"part_style": {"fb_basic": {"color": "ouro"}, "outra_peca": {"color": "x"}}, "paint": "#112233", "cab_paint": "#445566",
		"decals": [], "light_pattern": "breathing", "engine": "eng_i6_tuned", "turbo": "turbo_single", "exhaust": "exh_std"}
	var c := RivalLevelDef.new()
	c.capture_from(mine, false)
	check_eq([c.body, c.cab, c.paint, c.cab_paint, c.light_pattern, c.engine, c.turbo], ["leve", "jac", "#112233", "#445566", "breathing",
		"eng_i6_tuned", "turbo_single"], "copiar do meu caminhao")
	check(not c.part_style.has("outra_peca"), "so os estilos das pecas instaladas")


func test_json_store_undo_redo_backup() -> void:
	_sandbox_root()
	var d: Variant = RivalJson.to_dict("boss_kanto_02")
	check(RivalJson.check(d) == "", "JSON do rival valido")
	var path: String = TMP + "export/boss.json"
	check_eq(RivalJson.export_file("boss_kanto_02", path), OK, "exporta")
	var r: Dictionary = RivalJson.read_file(path)
	check(bool(r["ok"]), "le o JSON")
	var nid: String = RivalJson.write(r["data"], "boss_copia")
	check_eq(nid, "boss_copia", "importa com outro id")
	var a: Dictionary = RivalJson.to_dict("boss_kanto_02")
	var b: Dictionary = RivalJson.to_dict("boss_copia")
	(b["rival"] as Dictionary)["id"] = "boss_kanto_02"
	check_eq(JSON.stringify(a, "", true), JSON.stringify(b, "", true), "JSON ida e volta igual")
	check_eq(RivalJson.check({"format": "outro"}), "creator.json.format", "JSON de outra coisa recusado")
	RivalStore.clear_history()
	var id: String = RivalStore.create("Teste")
	check(id != "" and RivalCatalog.exists(id) and RivalCatalog.has_levels(id), "novo rival com 2 niveis vazios")
	check_eq(RivalValidator.statuses(id), ["empty", "empty"] as Array[String], "semaforo vazio")
	var before: Variant = RivalStore.snapshot(id)
	var rv: RivalDef = RivalCatalog.find(id)
	rv.display_name = "Mudou"
	RivalStore.save_rival(rv)
	RivalStore.commit(id, before)
	check_eq(RivalStore.undo(), id, "desfaz")
	check_eq(RivalCatalog.find(id).display_name, "Teste", "nome antigo de volta")
	RivalStore.redo()
	check_eq(RivalCatalog.find(id).display_name, "Mudou", "refaz")
	var dup: String = RivalStore.duplicate_rival(id)
	check(dup != "" and dup != id and RivalCatalog.exists(dup), "duplica")
	check(RivalStore.delete_rival(dup) and not RivalCatalog.exists(dup), "exclui")
	RivalStore.undo()
	check(RivalCatalog.exists(dup), "desfazer traz o excluido de volta")
	RivalStore.backup_root = TMP + "backups/"
	var made: String = RivalStore.daily_backup("2026-11-06")
	check(made != "" and FileAccess.file_exists(made + "boss_kanto_02.json"), "backup do dia")
	check_eq(RivalStore.daily_backup("2026-11-06"), "", "um backup por dia")
	check(not RivalStore.valid_id("Com Espaco") and RivalStore.valid_id("rival_07"), "id so com minusculas, numeros e _")
	_done()


func test_freeze_writes_the_report() -> void:
	_sandbox_root()
	var out: Dictionary = RivalReport.freeze(TMP + "REPORT_RIVAIS.md")
	check(bool(out["ok"]), "grava o relatorio")
	var md: String = FileAccess.get_file_as_string(TMP + "REPORT_RIVAIS.md")
	for t in ["Sakura Tachibana", "Daigo Tanaka", "Poder de cada nível", "cap. 1 etapa 4 chefe", "Problemas"]:
		check(t in md, "relatorio cita %s" % t)
	check_eq(int(out["result"]["total"]), RivalCatalog.ids().size(), "todos os rivais")
	_done()


func test_creator_gate_and_release_build() -> void:
	check(CreatorGate.flag_on(PackedStringArray(["--creator"])), "flag --creator")
	check(not CreatorGate.flag_on(PackedStringArray(["--demo"])), "sem flag")
	CreatorGate.unlocked = false
	check(not CreatorGate.allowed(PackedStringArray([])), "sem flag e sem codigo: fechado")
	check(CreatorGate.allowed(PackedStringArray(["--creator"])) == CreatorGate.shipped(), "flag abre se o editor esta na build")
	var h: String = CreatorGate.hash_code("dragao")
	check(h != "dragao" and h.length() == 64, "so o hash e gravado")
	check(not CreatorGate.try_unlock("errado", h), "codigo errado")
	check(not CreatorGate.try_unlock("abc", CreatorGate.hash_code("abc")), "codigo curto demais")
	check(CreatorGate.try_unlock("dragao", h) and CreatorGate.unlocked, "codigo certo libera a sessao")
	CreatorGate.unlocked = false
	var cfg := ConfigFile.new()
	check_eq(cfg.load("res://export_presets.cfg"), OK, "export_presets.cfg")
	for sec in cfg.get_sections():
		if not sec.ends_with(".options"):
			var name: String = String(cfg.get_value(sec, "name", ""))
			var ex: String = String(cfg.get_value(sec, "exclude_filter", ""))
			if name in ["Android", "Windows", "Server"]:
				check("scenes/creator/*" in ex and "scripts/creator/*" in ex, "%s sem o editor" % name)
				check(not "data/rivals" in ex, "%s com os dados dos rivais" % name)
	check(ResourceLoader.exists(CreatorGate.EDITOR_SCENE) and ResourceLoader.exists(CreatorGate.GARAGE_SCENE), "cenas do editor")
	for f in ["res://scripts/main.gd", "res://scripts/ui/options_panel.gd", "res://scripts/ui/options_pages.gd", "res://scripts/ui/options_kit.gd", "res://scripts/road3d/race_scene_3d.gd", "res://scripts/autoload/game_state.gd"]:
		var src: String = FileAccess.get_file_as_string(f)
		for cls in ["RivalStore", "RivalSandbox", "RivalJson", "RivalReport", "RivalSession", "RivalListView", "RivalSheetView", "RivalLevelsView"]:
			check(not cls in src, "%s (vai no build) nao usa %s (so no editor)" % [f.get_file(), cls])
