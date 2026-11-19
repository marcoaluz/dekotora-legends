extends TestCase
## T-461: the screens and the playback side of the voices: the voice list (sign-up and garage: only complete voices,
## OUVIR + subtitle, choosing saves), the sign-up step "voice" after the character, the Campaign dialogue and the boss
## reaction picking a line with a file, the VoiceCache (background read, no read on the spot after warming), the
## VoiceLog and the duel range of the director (a boss that pulls away keeps talking on the radio).

const IN_TREE := true


class FakeGs extends Node:
	var voice: String = ""
	var sets: int = 0

	func player_voice() -> String:
		return voice if VoiceReady.selectable(voice) else VoiceReady.default_for("m")

	func set_voice(id: String) -> bool:
		if not VoiceReady.selectable(id):
			return false
		voice = id
		sets += 1
		return true


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func test_voice_list_only_complete_voices_with_listen() -> void:
	# T-484: the list became the kit VoicePicker (rows MASCULINAS / FEMININAS, cards with ▶); same rules
	var gs := FakeGs.new()
	_root().add_child(gs)
	var box := VBoxContainer.new()
	_root().add_child(box)
	var p: VoicePicker = VoicePicker.make(gs)
	box.add_child(p)
	var seen: int = 0
	for g in VoicePicker.GENDERS:
		p.show_tab(g)
		for vid in p.cards:
			seen += 1
			check(VoiceReady.selectable(vid) and not String(vid).begins_with("chefe_"), "%s: voz do banco comum com audio" % vid)
			check((p.cards[vid] as VoiceCard).play_key is Button, "%s: escolher e ouvir" % vid)
	check_eq(seen, PlayerVoiceCatalog.pickable_all().size(), "um cartao por voz completa")
	p.show_tab("m")
	var card: VoiceCard = p.cards["aniki_m40"]
	card.play_key.pressed.emit()
	check(p.last_line.contains("“") and card.line.visible and card.line.text == p.last_line, "ouvir mostra a legenda no cartao")
	check_eq(gs.sets, 0, "ouvir nao escolhe")
	card.pressed.emit()
	check_eq(gs.voice, "aniki_m40", "escolher grava a voz")
	check(p.last_line != "", "escolher tambem toca e legenda")
	box.queue_free()
	gs.queue_free()


func test_garage_uses_the_same_list() -> void:
	var gs := FakeGs.new()
	_root().add_child(gs)
	var box := VBoxContainer.new()
	_root().add_child(box)
	GarageVoices.build(box, gs)
	var p: VoicePicker = box.find_child("VoicePicker", true, false) as VoicePicker
	check(p != null, "garagem: mesmo componente")
	if p != null:
		p.show_tab("f")
		check(not p.cards.has("kozo_f18"), "garagem: voz sem audio fora")
	box.queue_free()
	gs.queue_free()


func test_onboarding_has_voice_step_after_character() -> void:
	check_eq(OnboardingFlow.STEPS.find("voice"), OnboardingFlow.STEPS.find("character") + 1, "voz logo depois do personagem")
	check_eq(Tr.t("onboard.title.voice") != "onboard.title.voice", true, "titulo do passo no i18n")


func test_dialogue_and_reaction_pick_lines_with_files() -> void:
	var st: CampaignStageDef = CampaignDef.main().stage("f01")
	var rv: RivalDef = st.rival()
	var d: DialogueBox = DialogueBox.make(rv, st.intro, Color.WHITE, "intro", CampaignVoice.context_of(st))
	d.quiet = true
	_root().add_child(d)
	check_eq(d.voice_ids.size(), st.intro.size(), "uma voz por fala")
	for i in st.intro.size():
		var player: bool = String(st.intro[i].get("who", "rival")) == "player"
		check(player == (d.voice_ids[i] == ""), "fala %d: rival com voz, jogador sem" % i)
		if not player:
			check(VoiceBank.audio_path(rv.voice, d.voice_ids[i]) != "", "fala %d do chefe com arquivo" % i)
	d.finish()
	var b: ReactionBox = ReactionBox.make(rv, st.reaction_lose, "reaction_lose")
	check(not b.voice_ids.is_empty() and VoiceBank.audio_path(rv.voice, b.voice_ids[0]) != "", "reacao do chefe com arquivo")
	b.free()


func test_voice_cache_warms_and_serves_without_disk_read() -> void:
	var vc := VoiceCache.new()
	_root().add_child(vc)
	var n: int = vc.warm(["chefe_01"])
	check(n >= 19, "le em segundo plano todas as falas do chefe (%d)" % n)
	var path: String = VoiceBank.audio_path("chefe_01", "intro_1")
	var s: AudioStream = vc.stream(path)
	check(s != null and s.get_length() > 0.5, "fala aquecida entregue")
	check(s is AudioStreamOggVorbis and not (s as AudioStreamOggVorbis).loop, "fala nunca em loop")
	check_eq(vc.sync_loads, 0, "nenhuma leitura na hora (estava pre-carregada)")
	vc.stream(VoiceBank.audio_path("anego_f30", "15"))
	check_eq(vc.sync_loads, 1, "fala nao aquecida: lida na hora e contada (log)")
	check(VoiceCache.fetch("") == null, "sem caminho: nada")
	vc.queue_free()


func test_one_shot_and_log_never_break() -> void:
	VoiceLog.force(1)
	var host := Node.new()
	_root().add_child(host)
	var p: AudioStreamPlayer = VoiceOneShot.play(host, null, "chefe_02", "intro_1", "dialogo", "teste")
	check(p != null and p.stream != null, "toca a fala do chefe no barramento de vozes")
	var q: AudioStreamPlayer = VoiceOneShot.play(host, null, "rival_01", "07", "dialogo", "teste")
	check(q == null, "sem arquivo: nada tocado, sem erro")
	check(VoiceLog.bus_state("Voice").begins_with("bus=Voice"), "estado do barramento no log")
	VoiceLog.force(-1)
	host.queue_free()


func _duel(bots: int, gap_m: float) -> int:
	var s := RaceSim.new(Track.make_test_track(), -1, 42)
	for i in bots + 1:
		var g: Vector2 = StartGrid.slot(i, bots + 1)
		s.add_truck(g.x, g.y)
		s.trucks[i].is_bot = i > 0
	for i in range(1, bots + 1):
		s.trucks[i].z = s.trucks[0].z + gap_m
	var voices: Array[String] = []
	for i in s.trucks.size():
		voices.append("chefe_01" if i > 0 else "yankii_m35")
	var d := VoiceDirector.new()
	d.setup(voices, 5, true, false)
	return d.step(s, [], RaceSim.FIXED_DT).size()


func test_duel_rival_talks_from_farther() -> void:
	check_eq(_duel(1, 500.0), 1, "duelo: chefe a 500 m ainda fala (radio)")
	check_eq(_duel(1, 900.0), 0, "duelo: alem de 700 m fica quieto")
	check_eq(_duel(2, 500.0), 0, "corrida de varios: 220 m como antes")
