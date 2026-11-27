extends TestCase
## T-461: every voice the game uses really has its files, and they load the way the APK/PCK loads them.
## - Campaign: every rival line of the 12 stages resolves (CampaignVoice) to a line of the boss's voice WITH a file,
##   and the id written in data/campaign/fNN.tres is that line (T-460: 0 of 55 played before).
## - Every rival and boss of the game has a voice that exists and is complete (every race line has a file).
## - The player's list / the bots' draw (VoiceReady) only have complete voices; each has every voice-button line.
## - Data == files: VoiceDef.audio_durations lists exactly the lines that have a file (the server has no audio files:
##   assets/audio/* is out of the Server preset, so the draws read the data, never the disk).
## - APK/PCK: the exported game has no .ogg, only the .import + .godot/imported/*.oggvorbisstr. Each voice file must have
##   its .import, the imported file must load as an AudioStream, the source is not a Git LFS pointer, and no export
##   filter of the Android/Windows presets drops the voices.


func _all_rivals() -> Array[RivalDef]:
	var out: Array[RivalDef] = []
	for st in CampaignDef.main().all_stages():
		var rv: RivalDef = st.rival()
		if rv != null and not out.has(rv):
			out.append(rv)
	for rv2 in RivalCatalog.all():
		var known: bool = out.any(func(o: RivalDef) -> bool: return o.id == rv2.id)
		if rv2 != null and not known and rv2.voice != "":
			out.append(rv2)
	return out


func test_campaign_lines_resolve_to_boss_files() -> void:
	var total: int = 0
	var voiced: int = 0
	for st in CampaignDef.main().all_stages():
		var rv: RivalDef = st.rival()
		check(rv != null and VoiceBank.voice(rv.voice) != null, "%s: rival com voz" % st.id)
		if rv == null:
			continue
		var ctx: String = CampaignVoice.context_of(st)
		for g in CampaignVoice.GROUPS:
			var lines: Array[Dictionary] = CampaignVoice.lines_of(st, g)
			var ids: Array[String] = CampaignVoice.dialogue(rv.voice, lines, g, ctx)
			for i in lines.size():
				if String(lines[i].get("who", "rival")) == "player":
					check_eq(ids[i], "", "%s %s: fala do jogador sem voz" % [st.id, g])
					continue
				total += 1
				var path: String = VoiceBank.audio_path(rv.voice, ids[i])
				if path != "":
					voiced += 1
				check(path != "", "%s %s #%d: fala do chefe com arquivo (%s)" % [st.id, g, i, ids[i]])
				check_eq(String(lines[i].get("voice", "")), ids[i], "%s %s #%d: id gravado no .tres e o que toca" % [st.id, g, i])
	check_eq(voiced, total, "todas as falas do rival nos dialogos tocam (antes: 0 de 55)")
	check(total >= 110, "12 fases, pelo menos 110 falas do rival")


func test_resolver_falls_back_by_mood_and_never_breaks() -> void:
	var ln: Dictionary = {"who": "rival", "expr": "angry", "key": "camp.teste.1", "voice": "07"}   # bank id: no boss file
	var lid: String = CampaignVoice.resolve("chefe_01", ln, "reaction_win")
	check(lid.begins_with("hit_") or lid.begins_with("lose_"), "chefe perdeu e esta bravo: hit/lose (%s)" % lid)
	check(CampaignVoice.resolve("chefe_01", {"who": "rival", "expr": "confident", "key": "k"}, "outro_lose").begins_with("win_"),
		"chefe ganhou: fala de vitoria")
	check(CampaignVoice.resolve("chefe_06", {"who": "rival", "expr": "confident", "key": "k"}, "intro", "final").begins_with("final_"),
		"ultimo chefe: abertura final")
	var bank: String = CampaignVoice.resolve("anego_f30", {"who": "rival", "expr": "taunt", "key": "k"}, "intro")
	check(bank != "" and VoiceBank.audio_path("anego_f30", bank) != "", "voz do banco (rival comum) tambem fala")
	check_eq(CampaignVoice.resolve("nao_existe", ln, "intro"), "", "voz inexistente: silencio, sem erro")
	check_eq(CampaignVoice.resolve("rival_01", ln, "intro"), "", "voz sem audio: silencio")
	var pair: Array[Dictionary] = [{"key": "a"}, {"key": "b"}]
	var two: Array[String] = CampaignVoice.dialogue("chefe_01", pair, "outro_win")
	check(two[0] != two[1], "nao repete a mesma fala seguida no dialogo")


func test_every_rival_and_boss_has_a_complete_voice() -> void:
	var rivals: Array[RivalDef] = _all_rivals()
	check(rivals.size() >= 10, "7 chefes + 3 rivais comuns (boss_kanto saiu no editor, cf6aefee)")
	for rv in rivals:
		check(VoiceBank.voice(rv.voice) != null, "%s: voz %s existe" % [rv.id, rv.voice])
		check(VoiceReady.complete(rv.voice), "%s: voz %s com todas as falas da corrida (faltam %s)" % [rv.id, rv.voice,
			",".join(VoiceReady.missing(rv.voice))])
		for lid in VoiceReady.race_lines(rv.voice):
			check(VoiceBank.audio_path(rv.voice, lid) != "", "%s %s: arquivo" % [rv.voice, lid])
		var rng := RandomNumberGenerator.new()
		rng.seed = 3
		for ctx in ["", "rematch", "final"]:
			var op: String = VoiceBank.opening_line(rv.voice, ctx, true, rng)
			check(op != "" and VoiceBank.audio_path(rv.voice, op) != "", "%s: fala da abertura (%s) com arquivo" % [rv.id, ctx])


func test_player_list_and_bots_only_complete_voices() -> void:
	var ids: Array[String] = VoiceReady.ids()
	check(ids.size() >= 10, "pelo menos 10 vozes para escolher (hoje 11)")
	for vid in ids:
		check(VoiceBank.voice(vid).uso == "jogador", "%s: voz do banco comum (nunca de chefe)" % vid)
		for slot in ["tap"] + VoiceBank.WHEEL:
			for strong in [true, false]:
				var rng := RandomNumberGenerator.new()
				rng.seed = 11
				var lid: String = VoiceBank.wheel_line(vid, slot, strong, rng)
				check(lid != "" and VoiceBank.audio_path(vid, lid) != "", "%s botao VOZ %s (fortes=%s): fala com arquivo" % [vid, slot, strong])
	for bad in ["kozo_f18", "kozo_m19", "oyaji_f60", "yankii_f22", "yankii_m20", "fierce_f20"]:
		check(not ids.has(bad), "%s (sem audio) fora da lista" % bad)
		check(not VoiceReady.selectable(bad), "%s nao pode ser escolhida" % bad)
	var seen: Dictionary = {}
	for s in 300:
		for i in 6:
			seen[VoiceBank.bot_voice(s, i)] = true
	for vid in seen:
		check(VoiceReady.complete(String(vid)), "bot com voz completa: %s" % vid)
	check_eq(seen.size(), ids.size(), "os bots sorteiam todas as vozes completas")
	check_eq(VoiceReady.default_for("m"), "yankii_m35", "padrao do Kaito")
	check_eq(VoiceReady.default_for("f"), "cool_f30", "padrao da Aiko")
	check(Protocol.VERSION >= 36, "protocolo 36: sorteio dos bots mudou")


func test_data_matches_files() -> void:
	for vid in VoiceBank.all_ids():
		var v: VoiceDef = VoiceBank.voice(vid)
		for lid in VoiceBank.spoken_ids(vid):
			var has_file: bool = VoiceBank.audio_path(vid, lid) != ""
			check_eq(v.audio_durations.has(lid), has_file, "%s %s: duracao gravada == arquivo existe" % [vid, lid])


func test_voice_files_load_like_in_the_apk() -> void:
	var n: int = 0
	for vid in VoiceBank.all_ids():
		for lid in VoiceBank.spoken_ids(vid):
			var src: String = VoiceBank.audio_path(vid, lid)
			if src == "":
				continue
			n += 1
			var cf := ConfigFile.new()
			check_eq(cf.load(src + ".import"), OK, "%s: .import (o APK so leva o .import)" % src)
			var imported: String = String(cf.get_value("remap", "path", ""))
			check(imported.begins_with("res://.godot/imported/") and FileAccess.file_exists(imported), "%s: arquivo importado" % src)
			var s: AudioStream = ResourceLoader.load(imported, "", ResourceLoader.CACHE_MODE_IGNORE) as AudioStream
			check(s != null and s.get_length() > 0.3, "%s: o importado carrega como audio (%.2f s)" % [src, s.get_length() if s != null else 0.0])
			if src.ends_with(".ogg"):
				var f: FileAccess = FileAccess.open(src, FileAccess.READ)
				check(f != null and f.get_buffer(4).get_string_from_ascii() == "OggS", "%s: OGG de verdade (nao ponteiro do LFS)" % src)
	check(n >= 390, "todas as vozes conferidas (%d arquivos)" % n)
	var presets := ConfigFile.new()
	check_eq(presets.load("res://export_presets.cfg"), OK, "export_presets.cfg")
	for sec in presets.get_sections():
		if not sec.begins_with("preset.") or sec.contains("options"):
			continue
		if String(presets.get_value(sec, "platform", "")) == "Linux":
			continue                                      # the server has no audio on purpose (VoiceReady reads data)
		for pat in String(presets.get_value(sec, "exclude_filter", "")).split(",", false):
			check(not "assets/audio/voices/chefe_01/chefe_01_intro_1.ogg".match(pat.strip_edges()),
				"%s: filtro '%s' nao tira as vozes" % [presets.get_value(sec, "name", sec), pat])


func test_no_dir_listing_of_voice_audio() -> void:
	for p in ["res://scripts/sim/voice_bank.gd", "res://scripts/sim/voice_ready.gd", "res://scripts/audio/voice_player.gd",
			"res://scripts/audio/voice_cache.gd", "res://scripts/audio/voice_one_shot.gd", "res://scripts/data/campaign_voice.gd"]:
		for line in FileAccess.get_file_as_string(p).split("\n"):
			if line.contains("DirAccess"):
				check(not line.contains("AUDIO_DIR") and not line.contains("assets/audio"), "%s: sem listar a pasta de audio (APK nao tem .ogg)" % p)
