extends TestCase
## T-394: cada chefe com a SUA voz (a do ElevenLabs, amostra na pasta do personagem) e as falas novas dele; o editor
## ouve sem quebrar quando falta arquivo; revanche e ultimo chefe na abertura do duelo; rivais de 1 nivel (Renji Kuroda e
## Daichi Shirogane) aceitos no relatorio; documentos (AUDIO_VOZES, CSV, REVISAO_JAPONES) com todas as falas.

const IN_TREE := true
## Chefe -> voz e nome no ElevenLabs (pedido do Marco, conferido nas pastas de docs/Personagens).
const MAP: Dictionary = {
	"daigo_tanaka": ["chefe_01", "Homem_Jovem_adulto_ch1"], "reika_nakamura": ["chefe_02", "Mulher_jovem_animada"],
	"takeshi_mori": ["chefe_03", "Homem_Adulto_gord"], "ren_kurogane": ["chefe_04", "Homem_voz_energica_jovem"],
	"miyuki_kanzaki": ["chefe_05", "MUlher_voz_normal"], "renji_kuroda": ["chefe_06", "Homem_Jovem_boa"],
	"daichi_shirogane": ["chefe_07", "Homem_voz_forte_centrada"],
}
const REMATCH_BOSSES: Array[String] = ["daigo_tanaka", "takeshi_mori", "reika_nakamura", "ren_kurogane", "miyuki_kanzaki"]
const FINAL_BOSSES: Array[String] = ["renji_kuroda", "daichi_shirogane"]
## Rival que a T-394 NAO pode tocar (alteracao do Marco em andamento): a voz dele troca quando o Marco liberar.
const PENDING_RIVALS: Array[String] = ["boss_kanto"]
## Triggers every boss must answer in the race (the player's retort needs "provoked").
const MUST_TRIGGERS: Array[String] = ["duel_start", "overtake", "overtaken", "crash_suffered", "win", "lose", "provoked"]
## Nothing offensive / extreme in the bank (docs/AUDIO_VOZES.md): a few words that must never appear.
const BANNED: Array[String] = ["死ね", "殺す", "ぶっ殺", "キチガイ", "ガイジ", "チョン", "クソ野郎"]


func test_every_boss_has_his_own_voice_from_the_folder() -> void:
	for cid in MAP:
		var c: CharacterDef = CharacterRegistry.find(cid)
		check(c != null and c.is_boss(), "%s e chefe" % cid)
		var vid: String = String(MAP[cid][0])
		check_eq(c.voice_id, vid, "%s aponta para a voz dele" % cid)
		var v: VoiceDef = VoiceBank.voice(vid)
		check(v != null and v.uso == "chefe" and v.chosen(), "%s: voz de chefe escolhida" % vid)
		check_eq(v.elevenlabs_name, String(MAP[cid][1]), "%s: nome igual ao do ElevenLabs" % vid)
		check(v.sample_path.ends_with("/" + v.elevenlabs_name + ".mp3"), "%s: amostra com o nome exato" % vid)
		check(FileAccess.file_exists(ProjectSettings.globalize_path("res://../" + v.sample_path)), "%s: amostra existe (%s)" % [vid, v.sample_path])
		check(EditorVoice.sample_file(vid) != "", "%s: editor acha a amostra" % vid)
		check(v.timbre_pt != "" and v.energy in ["baixa", "media", "alta"] and v.pitch in ["grave", "medio", "agudo"]
			and v.rhythm in ["lento", "medio", "rapido"] and v.age > 0, "%s: descricao curta (idade, tom, ritmo, energia)" % vid)
		check(not v.measured.is_empty() and float(v.measured["f0_hz"]) > 60.0, "%s: medida na amostra" % vid)
		check_eq(Array(v.used_by), [cid], "%s: quem usa = o personagem" % vid)
		check_eq(VoiceCast.users_text(vid).split(", ")[0], c.display_name, "%s: o elenco ve o chefe" % vid)
	var seen: Dictionary = {}
	for cid in MAP:
		check(not seen.has(CharacterRegistry.find(cid).voice_id), "voz exclusiva: %s" % cid)
		seen[CharacterRegistry.find(cid).voice_id] = true


func test_boss_rivals_race_with_the_boss_voice() -> void:
	for cid in MAP:
		var c: CharacterDef = CharacterRegistry.find(cid)
		var rv: RivalDef = c.rival()
		check(rv != null, "%s tem rival" % cid)
		if rv == null:
			continue
		if String(rv.id) in PENDING_RIVALS:
			check(VoiceCast.issues_of(cid).any(func(i: Dictionary) -> bool: return String(i["code"]) == "mismatch"),
				"%s: rival %s ainda na voz antiga, o editor avisa (pendente do Marco)" % [cid, rv.id])
		else:
			check_eq(rv.voice, c.voice_id, "%s: o rival corre com a voz do chefe" % cid)
	check(not VoiceCast.issues().any(func(i: Dictionary) -> bool: return String(i["code"]) in ["boss_shared", "voice_missing", "boss_no_voice", "boss_provisional"]),
		"elenco sem voz repetida, inexistente ou provisoria nos chefes")


func test_every_boss_has_at_least_16_new_lines() -> void:
	for cid in MAP:
		var vid: String = String(MAP[cid][0])
		var own: VoiceLinesDef = VoiceBank.own(vid)
		check(own != null and own.voice_id == vid, "%s: falas.tres carregado" % vid)
		if own == null:
			continue
		check(own.lines.size() >= 16, "%s: pelo menos 16 falas (%d)" % [vid, own.lines.size()])
		var need: Dictionary = {"intro": 2, "taunt": 3, "pass": 2, "passed": 2, "hit": 2, "win": 2, "lose": 2}
		for sit in need:
			check(own.of_situation(sit).size() >= int(need[sit]), "%s: %d de %s" % [vid, int(need[sit]), sit])
		check_eq(own.of_situation("rematch").size(), 3 if cid in REMATCH_BOSSES else 0, "%s: revanche so nos chefes das fases 6-10" % vid)
		check_eq(own.of_situation("final").size(), 2 if cid in FINAL_BOSSES else 0, "%s: 2 falas de ultimo chefe so no Renji e no Daichi" % vid)
		var ids: Dictionary = {}
		for l in own.lines:
			var ol: VoiceOwnLine = l as VoiceOwnLine
			check(ol != null, "%s: sub-recurso e VoiceOwnLine" % vid)
			if ol == null:
				continue
			check(not ids.has(ol.id), "%s: id unico %s" % [vid, ol.id])
			ids[ol.id] = true
			check(ol.situation in VoiceOwnLine.SITUATIONS and ol.id.begins_with(ol.situation + "_"), "%s %s: situacao valida" % [vid, ol.id])
			check(ol.ja != "" and ol.romaji != "" and ol.pt != "" and ol.en != "", "%s %s: japones, romaji, pt e en" % [vid, ol.id])
			check(ol.eleven_text.ends_with(ol.ja) and ol.eleven_text.begins_with("["), "%s %s: texto para colar = [marcacao] japones" % [vid, ol.id])
			check(ol.duration >= 0.6 and ol.duration <= 2.5, "%s %s: 0,6 a 2,5 s (%.2f)" % [vid, ol.id, ol.duration])
			check(ol.intensity >= 1 and ol.intensity <= 3, "%s %s: intensidade 1-3" % [vid, ol.id])
			for t in ol.triggers:
				check(t in VoiceRules.TRIGGERS, "%s %s: gatilho %s existe" % [vid, ol.id, t])
			check(ol.triggers.is_empty() == (ol.situation in VoiceOwnLine.OPENING_ONLY), "%s %s: revanche/ultimo chefe so na abertura" % [vid, ol.id])
			for w in BANNED:
				check(not ol.ja.contains(w), "%s %s: sem ofensa (%s)" % [vid, ol.id, w])
		for t in MUST_TRIGGERS:
			check(not VoiceBank.candidates(vid, t, true).is_empty(), "%s: responde ao gatilho %s" % [vid, t])


func test_expected_files_follow_the_importer_convention() -> void:
	for cid in MAP:
		var vid: String = String(MAP[cid][0])
		var v: VoiceDef = VoiceBank.voice(vid)
		var folder: String = v.sample_path.get_base_dir()
		check(DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("res://../" + folder)), "%s: pasta do personagem existe" % vid)
		for l in VoiceBank.own(vid).lines:
			var ol: VoiceOwnLine = l as VoiceOwnLine
			check_eq(ol.file, "%s/voz/%s.mp3" % [folder, ol.id], "%s %s: arquivo esperado na pasta voz/ do personagem" % [vid, ol.id])
			check_eq(VoiceBank.file_name(vid, ol.id), "%s/%s_%s.ogg" % [vid, vid, ol.id], "%s %s: nome no jogo" % [vid, ol.id])


func test_opening_line_by_encounter_and_stage() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 394
	for s in StageCatalog.all():
		var c: CharacterDef = s.character()
		if c == null or not c.is_boss():
			continue
		var rv: RivalDef = c.rival()
		var ctx: String = RivalAppearance.duel_context(rv, s.rival_level)
		var n: int = int(String(s.id).trim_prefix("f"))
		check_eq(ctx, "" if n <= 5 else ("rematch" if n <= 10 else "final"), "%s: contexto da abertura" % s.id)
		var lid: String = VoiceBank.opening_line(c.voice_id, ctx, true, rng)
		var ol: VoiceOwnLine = VoiceBank.line_of(c.voice_id, lid) as VoiceOwnLine
		check(ol != null and ol.situation == ("intro" if ctx == "" else ctx), "%s: %s abre com a fala de %s (%s)" % [s.id, c.display_name, ctx if ctx != "" else "entrada", lid])
	check_eq(VoiceBank.opening_line("yankii_m35", "rematch", true, rng) in VoiceBank.candidates("yankii_m35", "duel_start", true), true,
		"voz sem falas proprias: abertura = fala de inicio do banco")
	var lvl2: RivalDef = RivalDef.new()
	lvl2.boss = true
	check_eq([RivalAppearance.duel_context(lvl2, 1), RivalAppearance.duel_context(lvl2, 2), RivalAppearance.duel_context(null, 2)], ["", "rematch", ""],
		"2o encontro (nivel 2) = revanche")


func test_director_says_the_rematch_line_at_the_start() -> void:
	var d := VoiceDirector.new()
	d.setup(["yankii_m35", "chefe_03"], 7)
	d.duel_context = "rematch"
	var hits: int = 0
	for i in 20:
		var rng := RandomNumberGenerator.new()
		rng.seed = i
		var lid: String = VoiceBank.opening_line("chefe_03", d.duel_context, true, rng)
		if lid.begins_with("rematch_"):
			hits += 1
	check_eq(hits, 20, "revanche: sempre uma fala de revanche")
	check_eq(VoiceBank.intensity("chefe_03", "boost_1"), 3, "intensidade da fala propria")
	check_eq(VoiceBank.intensity("yankii_m35", "01"), VoiceBank.line("01").intensity, "intensidade do banco")


func test_listen_without_audio_never_breaks() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var host := Control.new()
	tree.root.add_child(host)
	var ev: EditorVoice = EditorVoice.of(host)
	ev.quiet = true
	for cid in MAP:
		var vid: String = String(MAP[cid][0])
		for lid in VoiceBank.own_ids(vid):
			var r: Dictionary = ev.play(vid, lid)
			check(bool(r["ok"]) == (VoiceBank.audio_path(vid, lid) != ""), "%s %s: toca so com arquivo" % [vid, lid])
			check(String((r["text"] as Dictionary)["pt"]) != "", "%s %s: legenda sempre" % [vid, lid])
		var s: Dictionary = ev.play_sample(vid)
		check(bool(s["ok"]), "%s: amostra da voz (ElevenLabs) pronta para tocar" % vid)
	var none: Dictionary = ev.play_sample("rival_01")
	check(not bool(none["ok"]), "voz sem amostra: nao toca e nao quebra")
	var rv: RivalDef = RivalDef.new()
	rv.id = &"teste_voz_t394"
	rv.voice = "chefe_07"
	var box := VBoxContainer.new()
	host.add_child(box)
	RivalVoiceView.build(box, host, rv)
	var sb: Button = box.find_child("VoiceSample", true, false) as Button
	check(sb != null and not sb.disabled, "ficha: botao Amostra da voz")
	var fin: Node = box.find_child("Line_final_2", true, false)
	check(fin != null, "ficha: lista mostra as falas de ultimo chefe")
	if fin != null:
		(fin.find_child("PlayLine", true, false) as Button).pressed.emit()
		var cap: Label = box.find_child("VoiceCaption", true, false) as Label
		check(cap.text.contains("王朝") and cap.text.contains("Dinastia"), "legenda japones · romaji · portugues: %s" % cap.text)
	host.queue_free()


func test_single_level_rivals_in_report_and_validator() -> void:
	RivalCatalog.root = RivalCatalog.DIR
	for rid in ["boss_suit", "boss_oyabun"]:
		var rv: RivalDef = RivalCatalog.find(rid)
		check(rv != null and rv.single_level() and rv.level_count() == 1, "%s: nivel unico" % rid)
		check_eq(RivalValidator.statuses(rid).size(), 1, "%s: semaforo de 1 nivel" % rid)
	var r: Dictionary = RivalReport.check_all()
	var expect: int = 0
	for rv2 in RivalCatalog.all():
		expect += rv2.level_count()
	check_eq(int(r["levels_total"]), expect, "relatorio conta 1 nivel para os de nivel unico")
	check(not (r["problems"] as Array).any(func(p: Variant) -> bool: return String(p).contains("Renji Kuroda") and String(p).contains(" 2 ")),
		"relatorio nao cobra o nivel 2 do Renji Kuroda")
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var tbl: GridContainer = RivalLevelsView.compare_table(gs, RivalCatalog.find("boss_suit"))
	check_eq(tbl.columns, 3, "comparar: 1 coluna de nivel para o Renji Kuroda (meu caminhao + N1)")
	tbl.free()
	var tbl2: GridContainer = RivalLevelsView.compare_table(gs, RivalCatalog.find("boss_veteran"))
	check_eq(tbl2.columns, 4, "comparar: 2 niveis para o Takeshi Mori")
	tbl2.free()
	var md: String = RivalReport.markdown(r, "teste")
	check(md.contains("11 e 12 = nível único"), "relatorio explica a regra das fases")


func test_docs_have_every_line() -> void:
	var root: String = ProjectSettings.globalize_path("res://../")
	var audio: String = FileAccess.get_file_as_string(root + "docs/AUDIO_VOZES.md")
	var review: String = FileAccess.get_file_as_string(root + "docs/REVISAO_JAPONES.md")
	var csv: String = FileAccess.get_file_as_string(root + "docs/audio_falas_chefes_t394.csv")
	var total: int = 0
	for cid in MAP:
		var vid: String = String(MAP[cid][0])
		check(audio.contains("`%s`" % VoiceBank.voice(vid).elevenlabs_name), "AUDIO_VOZES: nome da voz %s" % vid)
		for l in VoiceBank.own(vid).lines:
			var ol: VoiceOwnLine = l as VoiceOwnLine
			total += 1
			check(audio.contains(ol.eleven_text) and audio.contains("`%s.mp3`" % ol.id), "AUDIO_VOZES: texto exato e arquivo de %s %s" % [vid, ol.id])
			check(review.contains("| %s | %s |" % [ol.id, ol.ja]), "REVISAO_JAPONES: %s %s pendente de nativo" % [vid, ol.id])
			check(csv.contains("%s,%s," % [ol.id, vid]), "CSV: %s %s" % [vid, ol.id])
	check_eq(csv.strip_edges().split("\n").size() - 1, total, "CSV: uma linha por fala")
	check(audio.contains("Quem é diferente de quem (as 7 vozes de chefe)"), "AUDIO_VOZES: tabela quem e diferente de quem")
