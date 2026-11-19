extends TestCase
## T-484: the player's voice picker. No boss voice ever reaches the player (block list in data + the picker), every
## pickable voice has a row (gender) and a sample line with audio and subtitle, the names stay "Voz N" until Marco
## approves them, changing the voice changes the next line of the voice button / wheel, there is a default voice and
## no technical id (voice id, file, ElevenLabs name) shows in any text of the picker.

const IN_TREE := true
const SAVE := "user://test_t484_profile.json"


class FakeGs extends Node:
	var voice: String = ""

	func player_voice() -> String:
		return voice if VoiceReady.selectable(voice) else VoiceReady.default_for("m")

	func set_voice(id: String) -> bool:
		if not VoiceReady.selectable(id):
			return false
		voice = id
		return true


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func _picker(gs: Node) -> VoicePicker:
	var p: VoicePicker = VoicePicker.make(gs)
	_root().add_child(p)
	return p


func _state() -> Node:
	var gs: Node = load("res://scripts/autoload/game_state.gd").new()
	gs.save_path = SAVE
	gs.new_profile()
	return gs


func _named_catalog(approved: bool) -> PlayerVoiceCatalog:
	var c: PlayerVoiceCatalog = PlayerVoiceCatalog.current().duplicate(true) as PlayerVoiceCatalog
	c.names_approved = approved
	return c


# ---------------------------------------------------------------- 1. no boss voice for the player

func test_boss_voices_are_blocked_and_never_shown() -> void:
	PlayerVoiceCatalog.use(null)
	var cat: PlayerVoiceCatalog = PlayerVoiceCatalog.current()
	var bosses: Array[String] = VoiceBank.ids_of("chefe")
	check_eq(bosses.size(), 7, "as 7 vozes de chefe existem")
	for b in bosses:
		check(cat.blocked.has(b), "%s na lista de bloqueio (player_voices.tres)" % b)
		check(not VoiceReady.selectable(b), "%s: nunca selecionavel" % b)
		check(not PlayerVoiceCatalog.pickable_all().has(b), "%s: fora do seletor" % b)
	var boss_names: Array[String] = []
	for b in bosses:
		boss_names.append(VoiceBank.voice(b).elevenlabs_name.to_lower())
	for vid in PlayerVoiceCatalog.pickable_all():
		var v: VoiceDef = VoiceBank.voice(vid)
		check_eq(v.uso, "jogador", "%s: voz do banco comum" % vid)
		check(v.elevenlabs_name == "" or not boss_names.has(v.elevenlabs_name.to_lower()), "%s: nao e a voz de um chefe" % vid)
	var gs := FakeGs.new()
	_root().add_child(gs)
	var p: VoicePicker = _picker(gs)
	for g in VoicePicker.GENDERS:
		p.show_tab(g)
		for vid in p.cards:
			check(not bosses.has(String(vid)) and not cat.blocked.has(String(vid)), "cartao %s nao e de chefe" % vid)
	check(not gs.set_voice("chefe_01"), "escolher voz de chefe e recusado")
	p.queue_free()
	gs.queue_free()


func test_block_list_wins_even_over_a_player_voice() -> void:
	var c: PlayerVoiceCatalog = _named_catalog(false)
	c.blocked.append("yankii_m35")
	PlayerVoiceCatalog.use(c)
	check(not VoiceReady.selectable("yankii_m35"), "bloqueada nao e selecionavel")
	check(not PlayerVoiceCatalog.pickable("m").has("yankii_m35"), "bloqueada fora do seletor")
	PlayerVoiceCatalog.use(null)
	check(VoiceReady.selectable("yankii_m35"), "sem bloqueio volta")


# ---------------------------------------------------------------- 2. gender + sample for every voice

func test_every_pickable_voice_has_gender_and_sample() -> void:
	PlayerVoiceCatalog.use(null)
	var cat: PlayerVoiceCatalog = PlayerVoiceCatalog.current()
	for vid in VoiceBank.voice_ids():
		check(cat.entry(vid) != null, "%s: tem entrada no catalogo (aparece quando ficar completa)" % vid)
	var numbers: Dictionary = {}
	for e in cat.entries:
		var key: String = "%s%d" % [e.gender, e.number]
		check(not numbers.has(key), "numero %s repetido" % key)
		numbers[key] = true
		check(e.number > 0, "%s: numero" % e.voice_id)
	check(PlayerVoiceCatalog.pickable("m").size() > 0 and PlayerVoiceCatalog.pickable("f").size() > 0, "as 2 fileiras com vozes")
	for vid in PlayerVoiceCatalog.pickable_all():
		var e: PlayerVoiceEntry = cat.entry(vid)
		var v: VoiceDef = VoiceBank.voice(vid)
		check(e.gender in ["m", "f"], "%s: genero m/f" % vid)
		check(e.gender_confirmed or PlayerVoiceCatalog.to_confirm().has(vid), "%s: genero confirmado ou 'a confirmar' explicito" % vid)
		if e.gender_confirmed:
			check_eq(e.gender, v.gender, "%s: genero igual ao da voz" % vid)
		var lid: String = VoicePickList.sample_line(vid)
		check(VoiceReady.has_audio(vid, lid), "%s: fala de amostra %s com audio" % [vid, lid])
		check(VoiceBank.audio_path(vid, lid) != "", "%s: arquivo da amostra existe" % vid)
		check(not VoiceBank.line_of(vid, e.sample_line).strong, "%s: amostra nao e fala forte" % vid)
		var t: Dictionary = VoiceBank.text(vid, lid)
		check(String(t["pt"]) != "" and String(t["en"]) != "", "%s: legenda pt e en da amostra" % vid)
		check(VoicePickList.sample_secs(vid) > 0.5, "%s: duracao da amostra" % vid)


# ---------------------------------------------------------------- 3. names: "Voz N" until approved

func test_names_flag_switches_from_numbers_to_names() -> void:
	PlayerVoiceCatalog.use(_named_catalog(false))
	var gs := FakeGs.new()
	_root().add_child(gs)
	var p: VoicePicker = _picker(gs)
	p.show_tab("m")
	var first: String = PlayerVoiceCatalog.pickable("m")[0]
	var card: VoiceCard = p.cards[first]
	check_eq(card.title.text, Tr.t("voice.pick.number", [1]), "sem aprovacao: 'Voz 1'")
	check(not card.number_tag.visible, "sem aprovacao: so o numero")
	var en: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/en.json"))
	for vid in VoiceBank.voice_ids():
		var key: String = "voice.pick.name." + vid
		check(Tr.t(key) != key, "%s: nome proposto em pt-BR" % vid)
		check(en.has(key), "%s: nome proposto em en" % vid)
	PlayerVoiceCatalog.use(_named_catalog(true))
	p.show_tab("m")
	card = p.cards[first]
	check_eq(card.title.text, Tr.t("voice.pick.name." + first), "aprovado: o nome")
	check(card.number_tag.visible and card.number_tag.text == Tr.t("voice.pick.number", [1]), "aprovado: 'Voz 1' embaixo")
	PlayerVoiceCatalog.use(null)
	p.queue_free()
	gs.queue_free()


# ---------------------------------------------------------------- 4. changing the voice changes the next line

func _next_line_voice(gs: Node, slot: String) -> String:
	var s := RaceSim.new(Track.make_test_track(), -1, 42)
	for i in 2:
		var g: Vector2 = StartGrid.slot(i, 2)
		s.add_truck(g.x, g.y)
		s.trucks[i].is_bot = i > 0
	var voices: Array[String] = [String(gs.call("player_voice")), "leader_m35"]   # what race_scene_3d gives the race
	var d := VoiceDirector.new()
	d.setup(voices, 5, true, true)
	d.step(s, [])
	d.request_player(0, slot, s.time)
	for i in 30:
		s.step()
		for e in d.step(s, s.drain_events()):
			if String(e["trigger"]).begins_with("player_"):
				return String(e["voice"])
	return ""


func test_changing_the_voice_changes_the_next_line_and_is_saved() -> void:
	PlayerVoiceCatalog.use(null)
	var gs: Node = _state()
	check(gs.call("set_voice", "aniki_m40"), "troca aceita")
	check_eq(_next_line_voice(gs, "tap"), "aniki_m40", "botao de voz fala com a voz nova")
	check_eq(String((gs.call("truck_descriptor") as Dictionary)["voice"]), "aniki_m40", "multiplayer manda so o id")
	check(gs.call("set_voice", "cool_f30"), "troca de novo (feminina)")
	check_eq(_next_line_voice(gs, "polite"), "cool_f30", "roda de falas fala com a voz nova")
	var again: Node = load("res://scripts/autoload/game_state.gd").new()
	again.save_path = SAVE
	again.load_profile()
	check_eq(String(again.call("player_voice")), "cool_f30", "a voz ficou no save")
	check(not gs.call("set_voice", "chefe_02"), "voz de chefe recusada no GameState")
	check_eq(String(gs.call("player_voice")), "cool_f30", "recusa nao muda a voz")
	gs.free()
	again.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


func test_picker_choice_goes_to_the_profile() -> void:
	PlayerVoiceCatalog.use(null)
	var gs: Node = _state()
	_root().add_child(gs)
	var p: VoicePicker = _picker(gs)
	var got: Array[String] = []
	p.picked.connect(func(v: String) -> void: got.append(v))
	p.show_tab("f")
	var vid: String = PlayerVoiceCatalog.pickable("f")[1]
	(p.cards[vid] as VoiceCard).pressed.emit()
	check_eq(String(gs.call("player_voice")), vid, "cartao escolhido vira a voz do perfil")
	check(got == [vid], "sinal picked")
	check((p.cards[vid] as VoiceCard).on and (p.cards[vid] as VoiceCard).chosen_tag.visible, "cartao aceso com SUA VOZ")
	check((p.cards[vid] as VoiceCard).is_playing(), "a onda acende enquanto a amostra toca")
	var other: String = PlayerVoiceCatalog.pickable("f")[0]
	check(not (p.cards[other] as VoiceCard).on, "os outros apagam")
	check((p.cards[vid] as VoiceCard).line.visible and p.last_line.length() > 4, "legenda da amostra dentro do cartao")
	(p.cards[other] as VoiceCard).play_key.pressed.emit()
	check(not (p.cards[vid] as VoiceCard).line.visible and (p.cards[other] as VoiceCard).line.visible, "uma legenda por vez")
	check_eq(String(gs.call("player_voice")), vid, "ouvir outra nao troca a escolha")
	p.queue_free()
	gs.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


# ---------------------------------------------------------------- 5. default voice

func test_default_voice_for_who_never_chose() -> void:
	PlayerVoiceCatalog.use(null)
	var gs: Node = _state()
	check(not gs.call("voice_chosen"), "perfil novo sem escolha")
	var m: String = String(gs.call("player_voice"))
	check(VoiceReady.selectable(m) and PlayerVoiceCatalog.pickable("m").has(m), "padrao do Kaito no seletor (%s)" % m)
	gs.call("set_protagonist", "female_protagonist")
	var f: String = String(gs.call("player_voice"))
	check(VoiceReady.selectable(f) and PlayerVoiceCatalog.pickable("f").has(f), "padrao da Aiko no seletor (%s)" % f)
	_root().add_child(gs)
	var p: VoicePicker = _picker(gs)
	check_eq(p.tab, "f", "abre na fileira da voz atual")
	check((p.cards[f] as VoiceCard).on, "voz padrao aparece escolhida")
	p.queue_free()
	gs.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


# ---------------------------------------------------------------- 6. no technical id on screen

func _technical(txt: String) -> String:
	var low: String = txt.to_lower()
	for vid in VoiceBank.all_ids():
		if low.contains(vid.to_lower()):
			return vid
	for vid in VoiceBank.all_ids():
		var en: String = VoiceBank.voice(vid).elevenlabs_name.to_lower()
		if en != "" and low.contains(en):
			return en
	for bad in ["_", ".ogg", ".mp3", ".wav", ".tres", "res://", "chefe", "rival_", "voice.pick"]:
		if low.contains(bad):
			return bad
	return ""


func test_no_technical_id_in_any_text() -> void:
	var gs := FakeGs.new()
	_root().add_child(gs)
	for approved in [false, true]:
		PlayerVoiceCatalog.use(_named_catalog(approved))
		var p: VoicePicker = _picker(gs)
		for g in VoicePicker.GENDERS:
			p.show_tab(g)
			for vid in p.cards.keys():
				p.listen(String(vid))
				for t in p.shown_texts():
					var bad: String = _technical(t)
					check(bad == "", "texto '%s' mostra '%s' (nomes aprovados=%s)" % [t, bad, approved])
			for vid in PlayerVoiceCatalog.pickable(g):
				check_eq(_technical(VoicePickList.full_name(vid)), "", "nome completo de %s sem id" % vid)
		p.queue_free()
	PlayerVoiceCatalog.use(null)
	gs.queue_free()


func test_component_scene_and_onboarding_use_it() -> void:
	var scene: Node = (load(VoicePicker.SCENE) as PackedScene).instantiate()
	check(scene is VoicePicker, "VoicePicker.tscn no kit")
	scene.free()
	var gs := FakeGs.new()
	_root().add_child(gs)
	var box := VBoxContainer.new()
	_root().add_child(box)
	GarageVoices.build(box, gs)
	check(box.find_child("VoicePicker", true, false) is VoicePicker, "garagem usa o componente")
	box.queue_free()
	gs.queue_free()
	var src: String = FileAccess.get_file_as_string("res://scripts/ui/account/onboarding_steps.gd")
	check(src.contains("VoicePicker.make("), "cadastro usa o componente")
