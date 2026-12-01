extends TestCase
## T-519: DEMO edition (data/edition/demo.tres, feature tag "demo" of the preset "Android Demo"). Only the bosses 1 to 4 on
## level 1 (f01-f04); f05-f12 locked with "No jogo completo"; after the 4th boss the Campaign shows the end of the demo
## and the rematch with Ren (f04), never f12; a full-game save opened in the demo is not changed; the economy is frozen;
## the full game (no edition) is exactly as before; the two Android presets differ only in the feature tag and the name.

const IN_TREE := true
const DEMO_IDS: Array[String] = ["f01", "f02", "f03", "f04"]
const DEMO_BOSSES: Array[String] = ["boss_kanto_02", "boss_punk", "boss_veteran", "boss_drift"]


func _root() -> Node:
	return Engine.get_main_loop().root


func _demo() -> EditionDef:
	return GameEdition.demo_def()


func _win(p: Dictionary, s: CampaignStageDef) -> void:
	CampaignProgress.record(p, s, {"outcome": "win", "position": 1, "time": 230.0})


func test_demo_data_is_bosses_one_to_four_level_one() -> void:
	var d: EditionDef = _demo()
	check(d != null, "data/edition/demo.tres existe")
	if d == null:
		return
	check_eq(Array(d.stages), Array(DEMO_IDS), "demo = f01 a f04")
	check(d.freeze_economy, "economia congelada na demo")
	var camp: CampaignDef = CampaignDef.main()
	for i in DEMO_IDS.size():
		var s: CampaignStageDef = camp.stage(DEMO_IDS[i])
		check(s != null and s.boss and String(s.rival_id) == DEMO_BOSSES[i], "%s: chefe %s" % [DEMO_IDS[i], DEMO_BOSSES[i]])
	var seen: Dictionary = {}
	for id in DEMO_IDS:
		seen[String(camp.stage(id).rival_id)] = true
	check_eq(seen.size(), 4, "4 chefes diferentes, nenhuma revanche (nivel 2)")
	for k in [d.banner_key, d.end_title_key, d.end_text_key, d.all_done_key, d.locked_key]:
		check(Tr.t(k) != k, "texto pt-BR de %s" % k)
	var en: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/en.json"))
	for k in [d.banner_key, d.end_title_key, d.end_text_key, d.all_done_key, d.locked_key]:
		check(en is Dictionary and (en as Dictionary).has(k), "texto en de %s" % k)
	check_eq(Tr.t(d.banner_key), "Demo: chefes 1 a 4", "aviso da demo")


func test_full_game_is_unchanged() -> void:
	GameEdition.use_for_tests(null)
	check(not GameEdition.is_demo(), "sem a tag: jogo completo")
	var camp: CampaignDef = CampaignDef.main()
	var p: Dictionary = {"fame": 999}
	for id in DEMO_IDS:
		_win(p, camp.stage(id))
	check_eq(String(CampaignProgress.next_stage(p, camp).id), "f05", "completo: depois da 4 vem a 5")
	check_eq(CampaignProgress.status(p, 999, camp.stage("f05"), camp), "current", "f05 aberta no completo")
	check_eq(CampaignProgress.counts(p, camp), Vector2i(4, 12), "4/12 no completo")
	check(EconomyFlags.new() != null and not EditionDef.new().freeze_economy, "completo nao congela a economia")


func test_demo_locks_stages_five_to_twelve() -> void:
	GameEdition.use_for_tests(_demo())
	var camp: CampaignDef = CampaignDef.main()
	var p: Dictionary = {"fame": 999}
	check_eq(String(CampaignProgress.next_stage(p, camp).id), "f01", "perfil novo: fase 1")
	for id in DEMO_IDS:
		_win(p, camp.stage(id))
	check(CampaignProgress.next_stage(p, camp) == null, "venceu os 4: fim da demo (nada mais a correr)")
	check_eq(CampaignProgress.counts(p, camp), Vector2i(4, 4), "4/4 na demo")
	for s in camp.all_stages():
		if DEMO_IDS.has(String(s.id)):
			check_eq(CampaignProgress.status(p, 999, s, camp), "won", "%s vencida" % s.id)
		else:
			check_eq(CampaignProgress.status(p, 999, s, camp), "locked", "%s fechada na demo" % s.id)
			check_eq(String(CampaignProgress.lock_reason(p, 999, s, camp)["key"]), "demo.stage_locked", "%s: no jogo completo" % s.id)
	GameEdition.use_for_tests(null)


func test_full_save_opened_in_demo_is_not_changed() -> void:
	var camp: CampaignDef = CampaignDef.main()
	var p: Dictionary = {"fame": 999}
	for i in 7:                                           # save do completo: f01-f07 vencidas
		_win(p, camp.all_stages()[i])
	var before: String = JSON.stringify(p)
	GameEdition.use_for_tests(_demo())
	check_eq(CampaignProgress.status(p, 999, camp.stage("f06"), camp), "locked", "f06 vencida no completo: fechada na demo")
	check(CampaignProgress.next_stage(p, camp) == null, "demo: os 4 ja vencidos")
	CampaignProgress.counts(p, camp)
	for s in camp.all_stages():
		CampaignProgress.status(p, 999, s, camp)
		CampaignProgress.lock_reason(p, 999, s, camp)
	check_eq(JSON.stringify(p), before, "a demo nao muda nada no save")
	GameEdition.use_for_tests(null)
	check_eq(CampaignProgress.status(p, 999, camp.stage("f06"), camp), "won", "de volta ao completo: f06 vencida")
	check_eq(String(CampaignProgress.next_stage(p, camp).id), "f08", "completo segue na fase 8")


func test_campaign_screen_end_of_demo_and_rematch_is_ren() -> void:
	var gs: Node = _root().get_node("GameState")
	gs.new_profile()
	gs.profile["fame"] = 999
	GameEdition.use_for_tests(_demo())
	var camp: CampaignDef = gs.campaign()
	for id in DEMO_IDS:
		_win(gs.profile, camp.stage(id))
	var b := CampaignBriefing.new()
	b.quiet = true
	_root().add_child(b)
	b.build(gs)
	check(b.all_done, "demo vencida: tudo feito")
	check_eq(String(b.stage.id), "f04", "revanche com o chefe 4 (Ren), nunca a f12")
	check(b.find_child("DemoBadge", true, false) != null, "aviso da demo no cabecalho")
	var c05: StageCard = b.find_child("StageCard_f05", true, false) as StageCard
	check(c05 != null and c05.status == "locked" and c05.reason == "No jogo completo", "f05 com cadeado: no jogo completo")
	b.select_stage("f05")
	check_eq(String(b.stage.id), "f04", "fase fora da demo nao se escolhe")
	check(CampaignBriefing.demo_finished(gs), "demo_finished")
	var dlg: DialogoDekotora = b.show_demo_end()
	check(dlg != null and dlg.name == "DemoEnd", "caixa de fim da demo")
	if dlg != null:
		dlg.queue_free()
	b.queue_free()
	GameEdition.use_for_tests(null)
	check(not CampaignBriefing.demo_finished(gs), "completo: nunca mostra o fim da demo")
	check(DemoBadge.make() == null, "completo: sem aviso")
	gs.new_profile()


func test_android_presets_demo_and_full() -> void:
	var cfg := ConfigFile.new()
	check_eq(cfg.load("res://export_presets.cfg"), OK, "export_presets.cfg")
	var full: String = ""
	var demo: String = ""
	for sec in cfg.get_sections():
		if sec.count(".") != 1:
			continue
		match String(cfg.get_value(sec, "name", "")):
			"Android":
				full = sec
			"Android Demo":
				demo = sec
	check(full != "" and demo != "", "presets Android e Android Demo")
	if full == "" or demo == "":
		return
	check(not String(cfg.get_value(full, "custom_features", "")).contains("demo"), "completo sem a tag demo")
	check(String(cfg.get_value(demo, "custom_features", "")).split(",").has("demo"), "demo com a tag demo")
	check_eq(cfg.get_value(demo, "exclude_filter"), cfg.get_value(full, "exclude_filter"), "mesmos arquivos fora")
	check_eq(cfg.get_value(demo, "include_filter"), cfg.get_value(full, "include_filter"), "mesmos arquivos dentro")
	var fo: String = full + ".options"
	var dop: String = demo + ".options"
	check_eq(cfg.get_value(dop, "package/unique_name"), cfg.get_value(fo, "package/unique_name"),
			"mesmo pacote: mesmo login Google (Client ID Android) e mesmo save")
	for k in ["package/signed", "gradle_build/use_gradle_build", "gradle_build/min_sdk", "gradle_build/target_sdk",
			"architectures/arm64-v8a", "version/code"]:
		check_eq(cfg.get_value(dop, k), cfg.get_value(fo, k), "igual ao completo: %s" % k)
	check(String(cfg.get_value(dop, "version/name", "")).ends_with("-demo"), "versao com -demo")
	check(String(cfg.get_value(dop, "package/name", "")).contains("Demo"), "nome do app com Demo")


## T-558: every boss the demo offers has all the trucks it can bring really built.
func test_demo_bosses_are_ready() -> void:
	RivalCatalog.root = RivalCatalog.DIR
	var ids: PackedStringArray = _demo().stages
	check_eq(ids.size(), 4, "4 fases na demo")
	for sid in ids:
		var st: CampaignStageDef = load("res://data/campaign/%s.tres" % sid) as CampaignStageDef
		var rv: RivalDef = RivalCatalog.find(String(st.rival_id)) if st != null else null
		check(rv != null and rv.boss, "%s: chefe existe" % sid)
		if rv != null:
			check(RivalAppearance.level_ready(rv, 0), "%s (%s): caminhoes montados" % [sid, rv.display_name])


## T-559 (Marco): the packages players get carry only the game, never tests or internal tools.
func test_player_packages_leave_tests_and_tools_out() -> void:
	var cfg := ConfigFile.new()
	check_eq(cfg.load("res://export_presets.cfg"), OK, "export_presets.cfg")
	var seen: int = 0
	for sec in cfg.get_sections():
		if sec.count(".") != 1 or String(cfg.get_value(sec, "name", "")) == "Server":
			continue
		seen += 1
		var out: String = String(cfg.get_value(sec, "exclude_filter", ""))
		for need in ["tests/*", "tools_dev/*", "scripts/creator/*", "scripts/cinema/*"]:
			check(out.contains(need), "%s deixa %s de fora" % [cfg.get_value(sec, "name"), need])
		check_eq(int(cfg.get_value(sec, "script_export_mode", 0)), 2, "scripts compilados, nunca em texto")
	check_eq(seen, 5, "5 pacotes de jogador (T-561: + AAB da demo para a Play)")


## T-561: the Play Store bundle (AAB) of the demo = the "Android Demo" preset with only the format changed.
func test_android_demo_aab_preset() -> void:
	var cfg := ConfigFile.new()
	check_eq(cfg.load("res://export_presets.cfg"), OK, "export_presets.cfg")
	var found: Dictionary = {}
	for sec in cfg.get_sections():
		if sec.count(".") == 1:
			found[String(cfg.get_value(sec, "name", ""))] = sec
	check(found.has("Android Demo") and found.has("Android Demo AAB"), "presets Android Demo e Android Demo AAB")
	if not (found.has("Android Demo") and found.has("Android Demo AAB")):
		return
	var apk: String = found["Android Demo"]
	var aab: String = found["Android Demo AAB"]
	for k in ["platform", "custom_features", "export_filter", "include_filter", "exclude_filter", "script_export_mode",
			"encrypt_pck"]:
		check_eq(cfg.get_value(aab, k), cfg.get_value(apk, k), "AAB igual ao APK demo: %s" % k)
	check(String(cfg.get_value(aab, "export_path", "")).ends_with(".aab"), "saida .aab")
	var ao: String = apk + ".options"
	var bo: String = aab + ".options"
	check_eq(int(cfg.get_value(bo, "gradle_build/export_format", 0)), 1, "formato AAB")
	check_eq(int(cfg.get_value(ao, "gradle_build/export_format", 0)), 0, "o preset do APK demo continua APK")
	for k in cfg.get_section_keys(ao):
		if k != "gradle_build/export_format":
			check_eq(cfg.get_value(bo, k), cfg.get_value(ao, k), "AAB igual ao APK demo: %s" % k)
	check_eq(cfg.get_section_keys(bo).size(), cfg.get_section_keys(ao).size(), "mesmas opcoes")
	for k in cfg.get_section_keys(bo):
		check(not k.begins_with("keystore/"), "sem chave nem senha no preset (%s): vem do script, no processo" % k)


## T-565: with the binary conversion on, the export emptied lists in 462 of 650 data files (the demo's stage list too,
## so the "demo" opened the whole game). tools/check_export_data.sh checks the packages themselves.
func test_export_keeps_data_as_written() -> void:
	check_eq(ProjectSettings.get_setting("editor/export/convert_text_resources_to_binary", true), false,
			"a exportacao nao converte os .tres para binario")


## T-557: the PC download of the site is the demo too, never the full game.
func test_windows_demo_preset() -> void:
	var cfg := ConfigFile.new()
	check_eq(cfg.load("res://export_presets.cfg"), OK, "export_presets.cfg")
	var found: Dictionary = {}
	for sec in cfg.get_sections():
		if sec.count(".") == 1:
			found[String(cfg.get_value(sec, "name", ""))] = sec
	check(found.has("Windows") and found.has("Windows Demo"), "presets Windows e Windows Demo")
	if not (found.has("Windows") and found.has("Windows Demo")):
		return
	var full: String = found["Windows"]
	var demo: String = found["Windows Demo"]
	check(not String(cfg.get_value(full, "custom_features", "")).contains("demo"), "completo sem a tag demo")
	check(String(cfg.get_value(demo, "custom_features", "")).split(",").has("demo"), "demo com a tag demo")
	for k in ["exclude_filter", "include_filter"]:
		check_eq(cfg.get_value(demo, k), cfg.get_value(full, k), "mesmos arquivos: %s" % k)


func test_title_version_and_badges() -> void:
	GameEdition.use_for_tests(null)
	var v: String = TitleScreen.version()
	check(not v.ends_with("-demo"), "completo: versao sem -demo")
	var holder := Control.new()
	check(DemoBadge.attach_top(holder) == null and holder.get_child_count() == 0, "completo: nenhum aviso")
	GameEdition.use_for_tests(_demo())
	check_eq(TitleScreen.version(), (v + "-demo") if v != "" else "", "demo: versao com -demo no titulo")
	var top: DemoBadge = DemoBadge.attach_top(holder)
	var bottom: DemoBadge = DemoBadge.attach_bottom(holder)
	check(top != null and bottom != null and holder.get_child_count() == 2, "demo: aviso no topo (titulo) e embaixo (menu)")
	check(bottom != null and (bottom.get_parent() as Control).anchor_top == 1.0, "aviso do menu ancorado embaixo")
	check(top != null and (top.get_node("Text") as Label).text == "Demo: chefes 1 a 4", "texto do aviso")
	holder.free()
	GameEdition.use_for_tests(null)
