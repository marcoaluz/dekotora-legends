extends TestCase
## T-295 (was T-294): the 10 candidates Marco approved are now the game voices. Each one is another person from the
## ElevenLabs Voice Library, says its 24 lines in its own way (dialect/slang) and has the real length recorded.
## Nothing is left waiting in res://assets/audio/voices_v2.

const SWAPPED: Array[String] = ["yankii_m35", "oyaji_m60", "reigi_m30", "aniki_m40", "boss_m50", "leader_m35",
	"rookie_m18", "anego_f30", "cool_f30", "gentle_f18"]


func test_the_ten_voices_have_all_lines_from_the_library_person() -> void:
	for vid in SWAPPED:
		var v: VoiceDef = VoiceBank.voice(vid)
		check(v != null, "%s e uma voz do jogo" % vid)
		if v == null:
			continue
		check(v.design_prompt.begins_with("Voice Library (T-295)"), "%s: origem biblioteca registrada" % vid)
		for lid in v.lines:
			var path: String = VoiceBank.audio_path(vid, lid)
			check(path.begins_with("res://assets/audio/voices/%s/" % vid), "%s_%s: arquivo no lugar do jogo" % [vid, lid])
			var s: AudioStream = load(path) as AudioStream if path != "" else null
			check(s is AudioStreamOggVorbis, "%s_%s: carrega como OGG" % [vid, lid])
			check(v.audio_durations.has(lid), "%s_%s: duracao real gravada" % [vid, lid])
			if s != null:
				check(s.get_length() > 0.4 and s.get_length() < 4.6, "%s_%s: duracao %.2f s" % [vid, lid, s.get_length()])


func test_no_candidate_left_waiting() -> void:
	check_eq(VoiceCandidates.voice_ids().size(), 0, "nenhuma candidata pendente (as 10 entraram no jogo)")
	for vid in SWAPPED:
		check_eq(VoiceCandidates.audio_path(vid, "01"), "", "%s: nada duplicado em voices_v2" % vid)


func test_each_one_has_its_own_way_of_speaking() -> void:
	check(String(VoiceBank.text("aniki_m40", "30")["ja"]).contains("おおきに"), "aniki fala kansai-ben")
	check(String(VoiceBank.text("aniki_m40", "13")["ja"]).contains("ねん"), "aniki: -nen")
	check(String(VoiceBank.text("rookie_m18", "17")["ja"]).contains("っす"), "novato fala de calouro (-ssu)")
	check(String(VoiceBank.text("oyaji_m60", "19")["ja"]).contains("わし"), "veterano diz washi")
	check(String(VoiceBank.text("yankii_m35", "01")["ja"]).contains("ゴラァ"), "yankii: gorā")
	check(String(VoiceBank.text("yankii_m35", "19")["ja"]).begins_with("俺"), "yankii diz ore")
	check(String(VoiceBank.text("anego_f30", "03")["ja"]).contains("あんた"), "durona chama de anta")
	check(String(VoiceBank.text("reigi_m30", "30")["ja"]).contains("ございます"), "educado em keigo")
	check_eq(String(VoiceBank.text("leader_m35", "01")["ja"]), "どけ。", "lider continua seco")
	# the two voices that stayed keep their text
	check_eq(String(VoiceBank.text("reigi_f32", "30")["ja"]), String(VoiceBank.text("reigi_m30", "30")["ja"]), "reigi_f32 continua em keigo")
	check(VoiceBank.audio_path("fierce_f20", "01") != "", "fierce_f20 continua com a voz dela")


func test_rivals_and_bots_still_draw_the_same_ids() -> void:
	# same ids as before: the bots' draw and the rivals do not change (no protocol bump)
	check_eq(VoiceBank.voice_ids().size(), 17, "17 vozes no banco")
	for vid in SWAPPED:
		check(VoiceBank.is_valid(vid), "%s valida" % vid)
	var seen: Dictionary = {}
	for s in 400:
		for i in 6:
			seen[VoiceBank.bot_voice(s, i)] = true
	for vid in SWAPPED:
		check(seen.has(vid), "%s entra no sorteio dos bots" % vid)
