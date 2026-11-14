extends TestCase
## T-370 / T-380: a fase dura a musica + 5 s. Duracao lida do arquivo, pista calibrada (+-2 s, test_campaign_t380), a placa na tela de
## selecao, o personagem escolhido no editor vale na corrida e, quando a musica acaba, a corrida segue so com o ambiente.

const IN_TREE := true
const TMP := "user://t370_stages/"


func _root() -> Node:
	return Engine.get_main_loop().root


func test_duration_is_read_from_the_audio_file() -> void:
	StageDef.clear_cache()
	for pair in [["f01", 229.56], ["f03", 219.6], ["f07", 252.04], ["f12", 309.6]]:          # T-380: as musicas reais (inventario)
		var s: StageDef = StageCatalog.find(String(pair[0]))
		check(s != null, "fase %s existe" % pair[0])
		if s == null:
			continue
		var st: AudioStream = load(s.music) as AudioStream
		check(st != null, "arquivo de musica de %s carrega" % pair[0])
		check_near(s.duration(), st.get_length(), 0.001, "duracao = tamanho do arquivo (%s)" % pair[0])
		check_near(s.duration(), float(pair[1]), 0.05, "musica de %.2f s (a mesma do MP3 original)" % float(pair[1]))
		check_near(s.ref_time(), s.duration() + s.margin_s, 0.001, "referencia = duracao + margem (T-380)")
		check_near(s.margin_s, 5.0, 0.001, "margem padrao 5 s")
		check_near(s.time_limit(), roundf(s.ref_time() * 1.25), 0.5, "limite = referencia x 1,25")
	check_eq(StageDef.mmss(240.0), "4:00", "placa 4:00")
	check_eq(StageDef.mmss(185.4), "3:05", "placa m:ss")


func test_all_campaign_stages_have_a_stage_and_a_character() -> void:
	for cs in CampaignDef.main().all_stages():
		var sd: StageDef = cs.stage_def()
		check(sd != null, "fase de dados para %s" % cs.id)
		if sd == null:
			continue
		check(sd.has_music(), "%s tem musica" % cs.id)
		check(CharacterRegistry.exists(sd.character_id), "%s aponta um personagem do registro" % cs.id)
		for w in sd.warnings():                         # T-380: so os avisos esperados (musica provisoria da f03, nivel nao montado)
			check(w in ["music_provisional", "level_not_ready"], "%s: aviso inesperado %s" % [cs.id, w])


func test_route_stretch_keeps_features_in_place() -> void:
	var rt: RouteDef = load("res://data/routes/kanto_1_coast.tres") as RouteDef
	var longer: RouteDef = RouteStretch.extended(rt, 900.0)
	check_near(longer.length_m(), rt.length_m() + 900.0, 1.0, "rota mais longa")
	check_eq(longer.tunnels.size(), rt.tunnels.size(), "tuneis iguais")
	check_eq(longer.lane_sections.size(), rt.lane_sections.size(), "trechos de 2 faixas iguais")
	for i in rt.sections.size():
		check_eq(float(longer.sections[i]["length"]), float(rt.sections[i]["length"]), "trecho %d no mesmo lugar" % i)
	var shorter: RouteDef = RouteStretch.extended(rt, -100000.0)
	check(shorter.length_m() >= RouteStretch.min_length(rt) - 1.0, "nao corta alem do ultimo tunel/evento")
	check_eq(rt.length_m(), (load("res://data/routes/kanto_1_coast.tres") as RouteDef).length_m(), "o original nao muda")


func test_stage_plate_shows_the_duration() -> void:
	var s: StageDef = StageCatalog.find("ch1_boss_veteran")    # T-380: o id antigo acha a fase nova (alias -> f03)
	check(s != null and String(s.id) == "f03", "alias do id antigo")
	var plate: StagePlate = StagePlate.make(s, true)
	_root().add_child(plate)
	check_eq(plate.duration_label.text, "3:45", "a placa mostra musica + 5 s (3:40 + 0:05)")
	plate.queue_free()
	var gs: Node = _root().get_node("GameState")
	gs.new_profile()
	StageDef.ACTIVE_IN_RACE = true
	var b := CampaignBriefing.new()
	b.quiet = true
	_root().add_child(b)
	b.build(gs)
	var found: Array[Node] = b.find_children("StagePlate", "PanelContainer", true, false)
	check(found.size() >= 12, "uma placa por fase na lista + a grande (%d)" % found.size())
	var texts: PackedStringArray = []
	for n in found:
		texts.append((n as StagePlate).duration_label.text)
	check("3:55" in texts and "4:05" in texts and "5:15" in texts, "as duracoes (musica + 5 s) aparecem: %s" % str(texts))
	b.queue_free()
	StageDef.ACTIVE_IN_RACE = false
	var b2 := CampaignBriefing.new()
	b2.quiet = true
	_root().add_child(b2)
	b2.build(gs)
	check(b2.find_children("StagePlate", "PanelContainer", true, false).is_empty(), "pausado (T-371): sem placas de duracao")
	b2.queue_free()
	StageDef.ACTIVE_IN_RACE = true                       # T-380: as musicas reais entraram, a fase vale na corrida


func test_character_chosen_in_the_editor_is_used_in_the_race() -> void:
	DirAccess.make_dir_recursive_absolute(TMP)
	var old_root: String = StageCatalog.root
	var sid := "f02"
	var s: StageDef = StageCatalog.find(sid)
	check_eq(s.character_id, "reika_nakamura", "comeca com a Reika Nakamura")
	var copy: StageDef = s.duplicate() as StageDef
	StageCatalog.root = TMP
	check_eq(StageCatalog.save(copy), OK, "grava a fase na pasta de teste")
	var cs: CampaignStageDef = null
	for c in CampaignDef.main().all_stages():
		if String(c.id) == sid:
			cs = c
	check_eq(String(cs.rival().id), "boss_punk", "corrida usa o rival da Reika Nakamura")
	var ed: Control = load("res://scenes/creator/stage_editor.tscn").instantiate()
	ed.quiet = true
	_root().add_child(ed)
	check(ed.set_character(sid, "takeshi_mori"), "editor troca para o Takeshi Mori")
	check_eq(String(cs.rival().id), "boss_veteran", "a corrida passa a usar o rival do Takeshi")
	check(ed.set_level(sid, 2), "editor muda o nivel")
	check_eq(StageCatalog.find(sid).rival_level, 2, "nivel gravado")
	check(not ed.find_children("Row_" + sid, "PanelContainer", true, false).is_empty(), "linha da fase na tela")
	var md: String = ed.map_markdown()
	check(md.contains("Takeshi Mori") and md.contains("nível 2"), "mapa exportado mostra personagem e nivel")
	ed.queue_free()
	StageCatalog.root = old_root
	DirAccess.remove_absolute(TMP + sid + ".tres")
	check_eq(String(cs.rival().id), "boss_punk", "de volta aos dados do jogo")


func test_music_ends_and_only_ambient_remains() -> void:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = 2000
	var pcm := PackedByteArray()
	pcm.resize(2000 * 2)            # 2 s de silencio
	wav.data = pcm
	var sim := RaceSim.new(Track.make_test_track(), 0, 1)
	var idx: int = sim.add_truck(0.0, 0.0)
	var ra := RaceAudio.new()
	_root().add_child(ra)
	ra.setup(sim.trucks[idx], EngineSounds.from_descriptor({}, EngineSounds.player_legacy()), "x", wav)
	ra.update(0.1, sim.trucks[idx], 1.5)
	check(not ra.stage_music_on(), "durante a contagem a musica nao toca")
	check_near(ra.ambient_db(), RaceAudio.AMBIENT_UNDER_DB, 0.01, "ambiente ja baixo por baixo da musica")
	ra.update(0.1, sim.trucks[idx], 0.0)
	check(ra.stage_music_on(), "no verde a musica comeca")
	for i in 10:
		ra.update(0.1, sim.trucks[idx], 0.0)
	check(ra.stage_music_on(), "1 s depois ainda toca")
	check_near(ra.music_clock(), 1.0, 0.11, "a musica segue o relogio da corrida")
	for i in 12:
		ra.update(0.1, sim.trucks[idx], 0.0)
	check(ra.music_over(), "passou do fim: a musica acabou")
	check(not ra.stage_music_on(), "sem musica")
	var at_end: float = ra.ambient_db()
	for i in 80:
		ra.update(0.1, sim.trucks[idx], 0.0)
	check(ra.ambient_db() > at_end + 3.0, "o ambiente sobe depois do fim (%.1f -> %.1f dB)" % [at_end, ra.ambient_db()])
	check_near(ra.ambient_db(), 0.0, 0.01, "e assume sozinho")
	check(ra.music_clock() < 2.5, "a musica nao reinicia (sem repeticao)")
	ra.queue_free()
