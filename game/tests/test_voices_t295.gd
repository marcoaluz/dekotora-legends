extends TestCase
## T-294: candidate voices (another SPEAKER from the ElevenLabs Voice Library) for Marco to hear before any swap.
## The samples live apart (res://assets/audio/voices_v2) and only the voice test scene plays them: the voices and
## lines the game uses do not change until he approves.

const CAND: Array[String] = ["yankii_m35", "oyaji_m60", "reigi_m30", "aniki_m40", "boss_m50", "leader_m35",
	"rookie_m18", "anego_f30", "cool_f30", "gentle_f18"]
const SAMPLE_LINES: Array[String] = ["01", "17", "30"]


func test_every_candidate_has_three_samples_that_load() -> void:
	check_eq(",".join(VoiceCandidates.voice_ids()), _sorted(CAND), "10 candidatas no candidates.json")
	for vid in CAND:
		var v: VoiceDef = VoiceBank.voice(vid)
		check(v != null, "%s e uma voz do jogo" % vid)
		check(String(VoiceCandidates.of(vid).get("label", "")) != "", "%s: nome da candidata" % vid)
		check(String(VoiceCandidates.of(vid).get("library_voice_id", "")) != "", "%s: voz da biblioteca registrada" % vid)
		for lid in SAMPLE_LINES:
			check(lid in v.lines, "%s_%s: fala do perfil" % [vid, lid])
			var path: String = VoiceCandidates.audio_path(vid, lid)
			check(path.begins_with("res://assets/audio/voices_v2/%s/" % vid), "%s_%s: amostra na pasta separada" % [vid, lid])
			var s: AudioStream = load(path) as AudioStream if path != "" else null
			check(s is AudioStreamOggVorbis, "%s_%s: amostra carrega como OGG" % [vid, lid])
			if s != null:
				check(s.get_length() > 0.4 and s.get_length() < 4.5, "%s_%s: duracao %.2f s" % [vid, lid, s.get_length()])
			var tx: Dictionary = VoiceCandidates.line_text(vid, lid)
			check(String(tx.get("ja", "")) != "" and String(tx.get("pt", "")) != "", "%s_%s: texto ja/pt da candidata" % [vid, lid])


func test_game_voices_and_lines_are_untouched() -> void:
	# the game still plays the voices it had (the swap waits for Marco)
	check_eq(VoiceBank.audio_path("yankii_m35", "01"), "res://assets/audio/voices/yankii_m35/yankii_m35_01.ogg", "jogo toca a voz de hoje")
	check_eq(String(VoiceBank.text("yankii_m35", "01")["ja"]), "どけっ！", "texto do jogo nao mudou")
	check_eq(String(VoiceBank.text("aniki_m40", "30")["ja"]), "ありがとよ、助かったぜ。", "aniki do jogo nao mudou")
	check_eq(VoiceBank.audio_path("reigi_m30", "01"), "", "reigi_m30 continua sem audio no jogo")
	for vid in CAND:
		for lid in SAMPLE_LINES:
			check(not VoiceBank.audio_path(vid, lid).contains("voices_v2"), "%s_%s: VoiceBank nunca aponta para voices_v2" % [vid, lid])


func test_candidate_wording_gives_each_one_a_way_of_speaking() -> void:
	check(String(VoiceCandidates.line_text("aniki_m40", "30")["ja"]).contains("おおきに"), "aniki fala kansai-ben")
	check(String(VoiceCandidates.line_text("rookie_m18", "17")["ja"]).contains("っす"), "novato fala de calouro (-ssu)")
	check(String(VoiceCandidates.line_text("oyaji_m60", "30")["ja"]).contains("わい"), "veterano fala de velho")
	check(String(VoiceCandidates.line_text("reigi_m30", "30")["ja"]).contains("ございます"), "educado em keigo")
	# a line without candidate wording falls back to the game text
	check_eq(String(VoiceCandidates.line_text("fierce_f20", "01")["ja"]), String(VoiceBank.text("fierce_f20", "01")["ja"]), "sem candidata = texto do jogo")


func _sorted(a: Array[String]) -> String:
	var b: Array[String] = a.duplicate()
	b.sort()
	return ",".join(b)
