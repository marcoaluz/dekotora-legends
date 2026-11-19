extends TestCase
## T-292: six original voices described only by tone (somber villain, cold leader, stubborn rookie; serene cold woman,
## fierce young woman, shy gentle girl). Each says the same line ids in its own register, has its own name in the
## garage, enters the bots' draw, and so far has only 3 sample files for Marco to hear.

const NEW: Array[String] = ["boss_m50", "leader_m35", "rookie_m18", "cool_f30", "fierce_f20", "gentle_f18"]
const SAMPLES: Dictionary = {
	"boss_m50": ["01", "16", "19"], "leader_m35": ["02", "19", "30"], "rookie_m18": ["01", "14", "30"],
	"cool_f30": ["02", "19", "30"], "fierce_f20": ["01", "26", "29"], "gentle_f18": ["10", "27", "30"],
}


func test_six_new_voices_with_their_own_register() -> void:
	for vid in NEW:
		var v: VoiceDef = VoiceBank.voice(vid)
		check(v != null, "%s existe" % vid)
		if v == null:
			continue
		check_eq(v.wave, 3, "%s: leva 3 (T-292)" % vid)
		check_eq(v.lines.size(), 24, "%s: 24 falas do perfil" % vid)
		check(not v.overrides.is_empty(), "%s: texto proprio (overrides)" % vid)
		for lid in v.overrides:
			check(String(lid) in v.lines, "%s: texto proprio so para falas do perfil (%s)" % [vid, lid])
	check_eq(VoiceBank.voice("boss_m50").gender, "m", "vilao e homem")
	check_eq(VoiceBank.voice("gentle_f18").gender, "f", "timida e mulher")
	# the villain and the shy girl share the polite archetype's profile, but not its keigo text
	check(String(VoiceBank.text("boss_m50", "19")["ja"]).contains("俺"), "vilao diz ore, sem keigo")
	check(String(VoiceBank.text("gentle_f18", "30")["ja"]).contains("ございます"), "timida agradece em keigo")
	check(String(VoiceBank.text("leader_m35", "01")["ja"]) == "どけ。", "lider fala curto, sem grito")
	check(String(VoiceBank.text("reigi_m30", "19")["ja"]).contains("です"), "educado antigo continua em keigo")


func test_garage_shows_the_descriptive_name() -> void:
	# T-484: the garage names a voice "Voz N · masculina/feminina" until Marco approves the names (never the id)
	check_eq(GarageVoices.label(VoiceBank.voice("yankii_m35")), Tr.t("voice.pick.full_m", [Tr.t("voice.pick.number", [1])]), "voz 1 masculina")
	check(GarageVoices.label(VoiceBank.voice("gentle_f18")).ends_with(Tr.t("voice.pick.full_f", [""]).strip_edges()), "timida na fileira feminina")
	var names: Dictionary = {}
	for vid in NEW:
		var label: String = GarageVoices.label(VoiceBank.voice(vid))
		check(not label.begins_with("voice."), "%s: nome traduzido" % vid)
		names[label] = true
	check_eq(names.size(), NEW.size(), "6 nomes diferentes")


func test_only_three_samples_per_new_voice_with_real_length() -> void:
	# T-295: boss, leader, rookie, cool and gentle became other people (Voice Library) with the 24 lines; only the
	# fierce girl is still the T-292 Voice Design with its 3 samples
	for vid in NEW:
		var v: VoiceDef = VoiceBank.voice(vid)
		var have: Array[String] = []
		for lid in v.lines:
			if VoiceBank.audio_path(vid, lid) != "":
				have.append(lid)
		var want: String = ",".join(SAMPLES[vid]) if vid == "fierce_f20" else ",".join(v.lines)
		check_eq(",".join(have), want, "%s: %s" % [vid, "so as 3 amostras" if vid == "fierce_f20" else "24 falas (T-295)"])
		for lid in have:
			check(v.audio_durations.has(lid), "%s_%s: duracao real gravada" % [vid, lid])


func test_bots_can_draw_the_new_voices() -> void:
	var seen: Dictionary = {}
	for s in 400:
		for i in 6:
			seen[VoiceBank.bot_voice(s, i)] = true
	for vid in NEW:
		# T-461: only voices with every line generated enter the bots' draw (fierce_f20 has 3 of 24 today)
		check(seen.has(vid) == VoiceReady.complete(vid), "%s no sorteio dos bots so com o audio completo" % vid)
	check(Protocol.VERSION >= 30, "protocolo 30 (sorteio das vozes dos bots mudou)")
