extends TestCase
## T-375: rivais com 2 niveis (regra 1o encontro = N1, do 2o em diante = N2; migracao de 3 para 2 sem perder dados, com
## backup e lista do que saiu) e o banco de vozes (vozes de JOGADOR intactas, vozes de rival PROVISORIAS aguardando o
## Marco, vozes de chefe escolhidas na T-394, toda voz referenciada existe, quem corre tem voz, o botao Ouvir nao quebra sem arquivo,
## Banco de vozes e aba Fases tocam a voz).

const IN_TREE := true
const TMP := "user://test_t375/"


func _wipe(dir: String) -> void:
	if not DirAccess.dir_exists_absolute(dir):
		return
	for sub in DirAccess.get_directories_at(dir):
		_wipe(dir + sub + "/")
	for f in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir + f)
	DirAccess.remove_absolute(dir)


func _level(n: int, body: String, parts: Array, paint: String = "#e9eef5") -> RivalLevelDef:
	var lv := RivalLevelDef.new()
	lv.level = n
	lv.body = body
	lv.cab = "chata"
	lv.paint = paint
	for id in parts:
		var d: PartDef = TruckConfig.part_def(String(id))
		lv.installed[String(d.slot) if d != null else "visor"] = String(id)
	return lv


## A rival in the OLD layout (3 level files), written straight to disk (RivalStore only writes levels 1..2 now).
func _old_rival(id: String, l1: RivalLevelDef, l2: RivalLevelDef, l3: RivalLevelDef, stage_levels: Dictionary = {}) -> void:
	var rv := RivalDef.new()
	rv.id = StringName(id)
	rv.display_name = id
	rv.crest = "T"
	rv.stage_levels = stage_levels
	DirAccess.make_dir_recursive_absolute(TMP + "rivals/" + id)
	ResourceSaver.save(rv, TMP + "rivals/" + id + "/rival.tres")
	for lv in [l1, l2, l3]:
		ResourceSaver.save(lv, TMP + "rivals/" + id + "/nivel_%d.tres" % lv.level)


func _done() -> void:
	RivalCatalog.root = RivalCatalog.DIR
	RivalStore.backup_root = "user://backups/"
	RivalStore.clear_history()
	_wipe(TMP)


# ---------------------------------------------------------------- parte 1: 2 niveis

func test_two_levels_and_the_encounter_rule() -> void:
	RivalCatalog.root = RivalCatalog.DIR
	check_eq(RivalCatalog.LEVELS, 2, "rival tem 2 caminhoes")
	check_eq([RivalAppearance.level_for_count(0), RivalAppearance.level_for_count(1), RivalAppearance.level_for_count(2),
		RivalAppearance.level_for_count(9)], [1, 2, 2, 2], "1o encontro = N1, do 2o em diante = N2")
	for id in RivalCatalog.ids():
		check(not FileAccess.file_exists(RivalCatalog.DIR + id + "/nivel_3.tres"), "%s sem nivel_3.tres (migrado)" % id)
		if RivalCatalog.has_levels(id):
			for n in range(1, RivalCatalog.find(id).level_count() + 1):   # T-380/T-558: os 2 ultimos chefes tem 1 nivel so
				check(RivalCatalog.level(id, n) != null, "%s com nivel_%d" % [id, n])
	var rv: RivalDef = RivalCatalog.find("rival_coast")
	var p: Dictionary = {}
	var seen: Array = []
	for k in 3:
		seen.append(int(RivalAppearance.choose(p, rv)["wanted"]))
		RivalAppearance.record(p, "rival_coast")
	check_eq(seen, [1, 2, 2], "contador de encontros no save escolhe o nivel")
	var boss := RivalDef.new()
	boss.id = &"x"
	boss.stage_levels = {"f01": 2}
	check_eq(RivalAppearance.choose({}, boss, "f01")["wanted"], 2, "o chefe pode ser forcado ao Nivel 2 no duelo final")
	check_eq(RivalAppearance.forced_level(boss, "f01"), 2, "nivel forcado 2 vale")
	boss.stage_levels = {"ch1_boss_ryu": 2}                   # T-380: dado antigo (id antigo) continua valendo pelo alias
	check_eq(RivalAppearance.forced_level(boss, "f01"), 2, "nivel forcado com o id antigo da etapa vale")


func test_migration_from_three_to_two_levels_keeps_every_truck() -> void:
	_wipe(TMP)
	RivalCatalog.root = TMP + "rivals/"
	RivalStore.backup_root = TMP + "backups/"
	var basic: Array = ["fb_basic", "rb_basic"]
	# A: old level 3 READY -> new 2 = old 3; old 2 (different) is discarded and kept in the backup
	_old_rival("caso_a", _level(1, "base", basic, "#111111"), _level(2, "base", basic, "#222222"), _level(3, "base", basic, "#333333"), {"etapa_x": 3, "etapa_y": 1})
	# B: old level 3 incomplete (no rear bumper), level 2 ready -> new 2 = old 2; old 3 discarded
	_old_rival("caso_b", _level(1, "base", basic), _level(2, "base", basic, "#444444"), _level(3, "base", ["fb_basic"], "#555555"))
	# C: old level 2 EMPTY and level 3 incomplete -> keep old 3 (no work lost)
	var empty2 := RivalLevelDef.new()
	empty2.level = 2
	_old_rival("caso_c", _level(1, "base", basic), empty2, _level(3, "base", ["fb_basic"], "#666666"))
	var before: Dictionary = {}
	for id in ["caso_a", "caso_b", "caso_c"]:
		before[id] = [RivalMigration._level_dict(id, 1), RivalMigration._level_dict(id, 2), RivalMigration._level_dict(id, 3)]
		check(RivalMigration.needs(id), "%s precisa migrar" % id)
	var dir: String = RivalMigration.backup_dir("2026-11-12")
	var reps: Dictionary = {}
	for r in RivalMigration.migrate_all(dir):
		reps[String(r["id"])] = r
	for id in ["caso_a", "caso_b", "caso_c"]:
		var r: Dictionary = reps[id]
		check(bool(r["migrated"]) and String(r["error"]) == "", "%s migrado sem erro" % id)
		check(not FileAccess.file_exists(TMP + "rivals/" + id + "/nivel_3.tres"), "%s: nivel_3.tres saiu do projeto" % id)
		check(FileAccess.file_exists(dir + id + ".json") and FileAccess.file_exists(dir + id + "/nivel_3.tres"), "%s: backup (JSON + .tres)" % id)
		var bk: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir + id + ".json"))
		for n in [1, 2, 3]:
			var got: RivalLevelDef = RivalLevelDef.from_dict((bk["levels"] as Dictionary)[str(n)])
			check(got.same_as(RivalLevelDef.from_dict((before[id] as Array)[n - 1])), "%s: backup guarda o nivel %d inteiro" % [id, n])
		check(RivalCatalog.level(id, 1).same_as(RivalLevelDef.from_dict((before[id] as Array)[0])), "%s: novo N1 = antigo N1" % id)
	check_eq([int(reps["caso_a"]["source"]), int(reps["caso_a"]["discarded"])], [3, 2], "A: N3 pronto vira o N2; o N2 antigo e descartado")
	check_eq(RivalCatalog.level("caso_a", 2).paint, "#333333", "A: caminhao do antigo N3")
	check_eq(RivalCatalog.level("caso_a", 2).level, 2, "A: numero do nivel atualizado")
	check_eq(RivalCatalog.find("caso_a").stage_levels, {"etapa_x": 2, "etapa_y": 1}, "A: nivel forcado 3 vira 2")
	check_eq([int(reps["caso_b"]["source"]), int(reps["caso_b"]["discarded"])], [2, 3], "B: N3 incompleto, fica o N2")
	check_eq(RivalCatalog.level("caso_b", 2).paint, "#444444", "B: caminhao do antigo N2")
	check_eq(int(reps["caso_c"]["source"]), 3, "C: N2 vazio, fica o N3 incompleto (nao perde trabalho)")
	check_eq(RivalCatalog.level("caso_c", 2).paint, "#666666", "C: caminhao do antigo N3")
	var sm: Dictionary = RivalMigration.summary(reps.values(), "2026-11-12")
	check_eq((sm["rivals"] as Array).size(), 3, "resumo lista os 3 migrados")
	RivalMigration.write_summary(sm, ProjectSettings.globalize_path(TMP + "mig.json"))
	var lines: String = "\n".join(RivalMigration.report_lines(ProjectSettings.globalize_path(TMP + "mig.json")))
	check(lines.contains("caso_a") and lines.contains("antigo Nível 2") and lines.contains("Migração 3 → 2"), "relatorio lista o descartado")
	var again: Array = RivalMigration.migrate_all(dir)
	check(again.all(func(r: Dictionary) -> bool: return not bool(r["migrated"])), "rodar de novo nao faz nada (idempotente)")
	_done()


func test_ladder_warns_when_level_2_is_weaker_and_report_has_two_columns() -> void:
	var strong: Dictionary = {"mass": 14000.0, "torque": 2000.0, "zero100": 20.0, "destaque": 300, "parts": 20}
	var weak: Dictionary = {"mass": 14000.0, "torque": 1400.0, "zero100": 26.0, "destaque": 100, "parts": 5}
	var w: Array = RivalTruck.ladder_warnings({1: strong, 2: weak})
	check_eq(w.map(func(x: Dictionary) -> String: return String(x["what"])), ["destaque", "torque", "zero100"], "aviso: o 2 mais fraco que o 1")
	check(RivalTruck.ladder_warnings({1: weak, 2: strong}).is_empty(), "2 mais forte: sem aviso")
	RivalCatalog.root = RivalCatalog.DIR
	var md: String = RivalReport.markdown(RivalReport.check_all(), "hoje")
	check(md.contains("| N1 | N2 |") and not md.contains("| N3 |"), "relatorio com as colunas N1 e N2")
	check(md.contains("do 2º em diante = Nível 2"), "relatorio com a regra nova")
	check_eq(RivalJson.to_dict("rival_coast")["levels"].size(), 2, "JSON do rival com 2 niveis")


func test_old_json_with_three_levels_imports_with_the_rule() -> void:
	_wipe(TMP)
	RivalCatalog.root = TMP + "rivals/"
	var l1: Dictionary = _level(1, "base", ["fb_basic", "rb_basic"], "#101010").to_dict()
	var l2: Dictionary = _level(2, "base", ["fb_basic", "rb_basic"], "#202020").to_dict()
	var l3: Dictionary = _level(3, "base", ["fb_basic", "rb_basic"], "#303030").to_dict()
	var d: Dictionary = {"format": RivalJson.FORMAT, "version": 1, "rival": {"id": "velho_json", "display_name": "Velho", "crest": "V"},
		"levels": {"1": l1, "2": l2, "3": l3}}
	check_eq(RivalJson.write(d), "velho_json", "importa JSON antigo de 3 niveis")
	check_eq(RivalCatalog.level("velho_json", 2).paint, "#303030", "N2 = antigo N3 pronto")
	check(not FileAccess.file_exists(TMP + "rivals/velho_json/nivel_3.tres"), "nao grava nivel 3")
	_done()


# ---------------------------------------------------------------- parte 2: vozes

func test_player_voices_stay_and_new_voices_are_provisional() -> void:
	check_eq(VoiceBank.voice_ids().size(), 17, "as 17 vozes de hoje continuam (vozes de jogador)")
	for vid in VoiceBank.voice_ids():
		var v: VoiceDef = VoiceBank.voice(vid)
		check_eq(v.uso, "jogador", "%s e voz de jogador" % vid)
		check(VoiceBank.is_player_voice(vid), "%s escolhivel na garagem" % vid)
		check_eq(v.lines.size(), 24, "%s mantem as 24 falas" % vid)
	check_eq(VoiceBank.ids_of("chefe").size(), 7, "7 vozes de chefe (uma por chefe)")
	check(VoiceBank.ids_of("rival").size() >= 10, "banco de pelo menos 10 vozes de rival")
	var seen: Dictionary = {}
	for u in ["chefe", "rival"]:
		for vid in VoiceBank.ids_of(u):
			var v2: VoiceDef = VoiceBank.voice(vid)
			check(ResourceLoader.exists("res://data/voices/%s/voz.tres" % vid), "%s em data/voices/<voz>/voz.tres" % vid)
			check(v2.waiting() if u == "rival" else v2.chosen(), "%s: rival aguardando o Marco; chefe escolhida (T-394)" % vid)
			check(not VoiceBank.is_player_voice(vid), "%s fora da garagem do jogador" % vid)
			check(absf(v2.speed() - 1.0) <= 0.1001 and absf(v2.pitch_scale() - 1.0) <= 0.1001, "%s pos-processamento no maximo 10%%" % vid)
			check(v2.design_prompt != "" and v2.design_pt != "", "%s com descricao para o gerador em ingles e portugues" % vid)
			check(v2.pitch in ["grave", "medio", "agudo"] and v2.rhythm in ["lento", "medio", "rapido"] and v2.dialect != "", "%s com tom, ritmo e dialeto" % vid)
			check(not seen.has(vid), "id unico %s" % vid)
			seen[vid] = true
			if u == "chefe":                         # T-394: as 3 vagas exclusivas viraram as falas proprias (falas.tres)
				check(VoiceBank.has_own(vid), "%s tem as falas proprias do chefe (T-394)" % vid)
	var big := VoiceDef.new()
	big.fx_pitch = 1.5
	big.fx_speed = 0.5
	check_eq([big.pitch_scale(), big.speed()], [1.1, 0.9], "pos-processamento travado em +-10%")
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var bots: Dictionary = {}
	for i in 40:
		bots[VoiceBank.bot_voice(i, i % 4)] = true
	for vid in bots:
		check(VoiceBank.is_player_voice(String(vid)), "bot sorteado so com voz pronta: %s" % vid)


func test_every_referenced_voice_exists_and_racers_have_a_voice() -> void:
	for c in CharacterRegistry.all():
		if c.voice_id != "":
			check(VoiceBank.voice(c.voice_id) != null, "voz de %s existe (%s)" % [c.id, c.voice_id])
		if c.races():
			check(c.voice_id != "" or VoiceCast.issues_of(String(c.id)).any(func(i: Dictionary) -> bool: return String(i["code"]) == "boss_no_voice"),
				"%s corre e tem voz (ou o editor avisa)" % c.id)
		if c.role == &"protagonist":
			check(c.voice_id == "" or VoiceBank.is_player_voice(c.voice_id), "%s usa a voz de jogador escolhida na garagem" % c.id)
	for rv in RivalCatalog.all():
		check(rv.voice == "" or VoiceBank.voice(rv.voice) != null, "voz do rival %s existe" % rv.id)
	for vid in VoiceBank.all_ids():
		for lid in VoiceBank.voice(vid).lines:
			check(VoiceBank.line(lid) != null, "%s: fala %s do perfil existe no banco" % [vid, lid])
	var iss: Array = VoiceCast.issues()
	check(not iss.any(func(i: Dictionary) -> bool: return String(i["code"]) == "voice_missing"), "nenhuma voz inexistente")
	var prov: int = iss.filter(func(i: Dictionary) -> bool: return String(i["code"]) == "boss_provisional").size()
	check_eq(prov, 0, "T-394: nenhum chefe em voz de jogador (cada um com a sua voz de chefe)")
	check(not VoiceCast.similar("kozo_f18").is_empty(), "parecidas: mesmo genero, arquetipo e tom aparecem")


func test_texts_and_audio_without_files() -> void:
	var t: Dictionary = VoiceBank.text("rival_01", "boss_intro")
	check_eq(String(t["ja"]), "", "voz de rival sem fala de chefe")
	check_eq(VoiceBank.audio_path("chefe_01", "01"), "", "voz nova ainda sem audio")
	check(String(VoiceBank.text("chefe_05", "04")["ja"]) != "", "voz educada usa o keigo que ja existia")
	check_eq(VoiceBank.file_name("chefe_01", "boss_intro"), "chefe_01/chefe_01_boss_intro.ogg", "nome do arquivo")
	var lines: Array[String] = EditorVoice.lines_of("chefe_01")
	check(lines == VoiceBank.own_ids("chefe_01") and lines.size() >= 16, "T-394: lista do editor = as falas proprias do chefe")
	check_eq(EditorVoice.lines_of("rival_01").size(), 24, "voz de rival: as 24 do perfil")


# ---------------------------------------------------------------- parte 3: ouvir no editor

func test_listen_button_never_breaks_without_audio() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var host := Control.new()
	tree.root.add_child(host)
	var ev: EditorVoice = EditorVoice.of(host)
	var r: Dictionary = ev.play("chefe_03", "15")
	check(not bool(r["ok"]) and String((r["text"] as Dictionary)["ja"]) != "", "sem arquivo: nao toca, mas tem a legenda")
	check(EditorVoice.caption(r["text"]).split("·").size() == 3, "legenda japones · romaji · portugues")
	var r2: Dictionary = ev.play("yankii_m35", "01")
	check(bool(r2["ok"]) == (VoiceBank.audio_path("yankii_m35", "01") != ""), "com arquivo: toca")
	var rv: RivalDef = RivalDef.new()
	rv.id = &"teste_voz"
	rv.voice = "chefe_02"
	var box := VBoxContainer.new()
	host.add_child(box)
	RivalVoiceView.build(box, host, rv)
	var listen: Button = box.find_child("VoiceListen", true, false) as Button
	check(listen != null and not listen.disabled, "botao Ouvir")
	listen.pressed.emit()
	var cap: Label = box.find_child("VoiceCaption", true, false) as Label
	check(cap.text != "", "Ouvir mostra a legenda")
	# T-461: the boss voices got their audio in T-394, so "no audio yet" is checked on a voice that still has none
	# (rival_01, a draft "aguardando"); before, this test used chefe_02 and failed since T-394.
	var rv0: RivalDef = RivalDef.new()
	rv0.id = &"teste_voz_sem_audio"
	rv0.voice = "rival_01"
	var box0 := VBoxContainer.new()
	host.add_child(box0)
	RivalVoiceView.build(box0, host, rv0)
	(box0.find_child("VoiceListen", true, false) as Button).pressed.emit()
	check((box0.find_child("VoiceCaption", true, false) as Label).text.contains(Tr.t("creator.voice.no_audio")),
		"Ouvir sem arquivo: 'sem audio ainda'")
	var rows: Array = box.find_child("VoiceLines", true, false).get_children()
	check_eq(rows.size(), VoiceBank.own_ids("chefe_02").size(), "lista das falas da voz (as proprias do chefe, T-394)")
	check(rows.all(func(n: Node) -> bool: return (n.find_child("NoAudio", true, false) != null) == (VoiceBank.audio_path("chefe_02", String(n.name).trim_prefix("Line_")) == "")),
		"falas sem arquivo em cinza")
	var intro: Node = box.find_child("Line_intro_1", true, false)
	check(intro != null and not (intro.find_child("PlayLine", true, false) as Button).disabled, "fala escrita: com play mesmo sem audio")
	(rows[5].find_child("PlayLine", true, false) as Button).pressed.emit()
	check(cap.text != "", "play de uma fala mostra a legenda")
	var vol: float = EditorVoice.volume()
	EditorVoice.set_volume(0.3)
	check_near(EditorVoice.volume(), 0.3, 0.001, "volume proprio do editor gravado")
	check(AudioServer.get_bus_index(EditorVoice.BUS) >= 0 and AudioServer.get_bus_send(AudioServer.get_bus_index(EditorVoice.BUS)) == "Master",
		"barramento proprio, fora das opcoes de volume do jogo")
	EditorVoice.set_volume(vol)
	host.queue_free()


func test_voice_bank_screen_and_stage_voice() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var bank: Control = (load("res://scenes/creator/voice_bank.tscn") as PackedScene).instantiate()
	bank.quiet = true
	tree.root.add_child(bank)
	var rows: Array = bank.find_children("Voice_*", "PanelContainer", true, false)
	check_eq(rows.size(), VoiceBank.all_ids().size(), "uma linha por voz")
	check(bank.find_children("Warn_*", "", true, false).size() > 0, "avisos do elenco no topo")
	check(rows.any(func(p: Node) -> bool: return p.has_meta("flag")), "destaque de vozes parecidas")
	var r: Dictionary = bank.listen("rival_01")              # T-461: chefe_04 has audio since T-394; rival_01 has none
	check(not r.is_empty() and not bool(r["ok"]), "Ouvir voz sem audio nao quebra")
	bank.queue_free()
	var ed: Control = (load("res://scenes/creator/stage_editor.tscn") as PackedScene).instantiate()
	ed.quiet = true
	tree.root.add_child(ed)
	var row: Node = ed.find_child("Row_f01", true, false)
	var vb: Button = row.find_child("Voice", true, false) as Button if row != null else null
	check(vb != null, "aba Fases: botao da voz do personagem")
	if vb != null:
		vb.pressed.emit()
		check(ed.find_child("Status", true, false).text != "", "aba Fases: legenda da voz do personagem")
	check(ed.find_child("EditorVolume", true, false) != null, "aba Fases: volume do editor")
	ed.queue_free()
