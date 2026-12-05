class_name RivalVoiceView
extends RefCounted
## T-375 (editor only): the VOICE block of the rival sheet. Under the voice picker: OUVIR (a sample line drawn from the
## voice profile), FALAS DESTA VOZ (the list, each line with its own play button; a line without file shows "sem áudio
## ainda" in grey, never an error), BANCO DE VOZES (screen with every voice) and the editor's own volume. While a line
## plays the caption shows "japonês · romaji · português" (the Japanese is the line DATA; the Creator is an editor, not
## the game UI: docs/DECISOES.md T-375). Warnings of the cast (boss without voice, provisional voice...) in gold.

const BANK_SCENE := "res://scenes/creator/voice_bank.tscn"

static var lines_open: bool = false


static func build(box: VBoxContainer, ed: Node, rv: RivalDef) -> void:
	var vid: String = rv.voice
	var v: VoiceDef = VoiceBank.voice(vid)
	var ev: EditorVoice = EditorVoice.of(ed)
	var head: HFlowContainer = EditorLayout.flow()              # T-508: 4 keys + volume wrap (they pushed the sheet off the window)
	head.name = "VoiceBlock"
	box.add_child(head)
	var listen: Button = GarageStyle.chip_button(Tr.t("creator.voice.listen"), "", false, 26)   # text only: an icon hides the text
	listen.name = "VoiceListen"
	EditorLayout.keep_text(listen)
	listen.custom_minimum_size.x = 120.0
	listen.disabled = v == null
	head.add_child(listen)
	var open: Button = GarageStyle.chip_button(Tr.t("creator.voice.lines", [EditorVoice.lines_of(vid).size()]), "", false, 26)
	open.name = "VoiceLinesToggle"
	EditorLayout.keep_text(open)
	open.custom_minimum_size.x = 120.0
	open.disabled = v == null
	head.add_child(open)
	var sample: Button = GarageStyle.chip_button(Tr.t("creator.voice.sample"), "", false, 26)   # T-394: timbre (ElevenLabs mp3)
	sample.name = "VoiceSample"
	EditorLayout.keep_text(sample)
	sample.custom_minimum_size.x = 120.0
	sample.disabled = EditorVoice.sample_file(vid) == ""
	sample.tooltip_text = Tr.t("creator.voice.sample_hint", [v.elevenlabs_name if v != null and v.elevenlabs_name != "" else "-"])
	head.add_child(sample)
	var bank: Button = GarageStyle.chip_button(Tr.t("creator.voice.bank"), "", false, 26)
	bank.name = "VoiceBank"
	EditorLayout.keep_text(bank)
	bank.custom_minimum_size.x = 120.0
	bank.pressed.connect(func() -> void: SceneFader.go(ed.get_tree(), BANK_SCENE))
	head.add_child(bank)
	var vol := HBoxContainer.new()
	vol.size_flags_horizontal = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END
	head.add_child(vol)
	volume_slider(vol)
	var info: Label = _cap(status_text(vid), GarageStyle.DIM, 10)
	info.name = "VoiceInfo"
	box.add_child(info)
	var c: CharacterDef = CharacterRegistry.of_rival(String(rv.id))
	for i in VoiceCast.issues_of(String(c.id) if c != null else String(rv.id)):
		var w: Label = _cap(issue_text(i), GarageStyle.GOLD, 10)
		w.name = "VoiceWarn_" + String(i["code"])
		box.add_child(w)
	var cap: Label = GarageStyle.text("", 13, GarageStyle.CYAN)
	cap.name = "VoiceCaption"
	cap.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cap.custom_minimum_size = Vector2(40, 0)
	box.add_child(cap)
	var list := VBoxContainer.new()
	list.name = "VoiceLines"
	list.add_theme_constant_override("separation", 2)
	list.visible = lines_open
	box.add_child(list)
	if v != null:
		for lid in EditorVoice.lines_of(vid):
			list.add_child(line_row(ev, vid, lid, cap))
	listen.pressed.connect(func() -> void:
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		var lid: String = EditorVoice.sample_line(vid, rng)
		if lid == "":
			cap.text = Tr.t("creator.voice.sample_none")
			return
		show_play(cap, ev.play(vid, lid)))
	open.pressed.connect(func() -> void:
		lines_open = not lines_open
		list.visible = lines_open)
	sample.pressed.connect(func() -> void:
		var r: Dictionary = ev.play_sample(vid)
		cap.text = Tr.t("creator.voice.sample_playing", [v.elevenlabs_name]) if bool(r.get("ok", false)) else Tr.t("creator.voice.sample_missing")
		cap.add_theme_color_override("font_color", GarageStyle.CYAN if bool(r.get("ok", false)) else GarageStyle.DIM))


## One line of the voice list: play button, id, Portuguese caption, and "sem áudio ainda" in grey when no file.
static func line_row(ev: EditorVoice, vid: String, lid: String, cap: Label) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.name = "Line_" + lid
	h.add_theme_constant_override("separation", 6)
	var has_text: bool = VoiceBank.has_text(vid, lid)
	var has_audio: bool = VoiceBank.audio_path(vid, lid) != ""
	var b: Button = GarageStyle.chip_button("", "play", false, 22)
	b.name = "PlayLine"
	b.tooltip_text = Tr.t("creator.voice.listen")
	b.disabled = not has_text
	b.pressed.connect(func() -> void: show_play(cap, ev.play(vid, lid)))
	h.add_child(b)
	var name: String = Tr.t("creator.voice.line." + lid) if lid in VoiceBank.BOSS_LINES else lid
	var own: VoiceOwnLine = VoiceBank.line_of(vid, lid) as VoiceOwnLine     # T-394: "Revanche · rematch_2"
	if own != null:
		name = "%s · %s" % [Tr.t("creator.voice.sit." + own.situation), lid]
		if own.situation in ["chase", "contact", "sign", "horn", "adapt"]:   # T-606: the dispute triggers it answers
			name += " [%s]" % ", ".join(own.triggers)
	var tx: Dictionary = VoiceBank.text(vid, lid)
	var body: String = String(tx.get("pt", "")) if has_text else Tr.t("creator.voice.no_text")
	var l: Label = GarageStyle.text("%s  %s" % [name, body], 11, GarageStyle.TEXT if has_audio else GarageStyle.DIM, false)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.clip_text = true
	h.add_child(l)
	if not has_audio:
		var na: Label = GarageStyle.text(Tr.t("creator.voice.no_audio"), 10, GarageStyle.DIM, false)
		na.name = "NoAudio"
		h.add_child(na)
	return h


## Caption while a line plays ("sem áudio ainda" appended when there is no file).
static func show_play(cap: Label, r: Dictionary) -> void:
	var t: String = EditorVoice.caption(r.get("text", {}) as Dictionary)
	cap.text = t if bool(r.get("ok", false)) else "%s   (%s)" % [t, Tr.t("creator.voice.no_audio")]
	cap.add_theme_color_override("font_color", GarageStyle.CYAN if bool(r.get("ok", false)) else GarageStyle.DIM)


## The editor's own volume (does not touch the game options).
static func volume_slider(parent: Control) -> HSlider:
	parent.add_child(GarageStyle.text(Tr.t("creator.voice.volume"), 11, GarageStyle.DIM, false))
	var s := HSlider.new()
	s.name = "EditorVolume"
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = EditorVoice.volume()
	s.custom_minimum_size = Vector2(90, 20)
	s.value_changed.connect(func(x: float) -> void: EditorVoice.set_volume(x))
	parent.add_child(s)
	return s


## "chefe_01 · durona · voz de chefe · aguardando o Marco" (label of the picker and the bank).
static func voice_label(vid: String) -> String:
	if vid == "":
		return Tr.t("creator.voice_random")
	var v: VoiceDef = VoiceBank.voice(vid)
	if v == null:
		return Tr.t("creator.voice.missing", [vid])
	var k: String = "voice.name." + vid
	var nm: String = Tr.t(k) if Tr.t(k) != k else vid
	var ak: String = "creator.arch." + v.archetype
	var parts: PackedStringArray = [nm, Tr.t(ak) if Tr.t(ak) != ak else v.archetype, Tr.t("creator.voice.uso." + v.uso)]
	if v.waiting():
		parts.append(Tr.t("creator.voice.status.aguardando"))
	elif v.chosen():                                           # T-394: real ElevenLabs voice chosen by Marco
		parts.append(Tr.t("creator.voice.status." + v.status))
	if v.elevenlabs_name != "":
		parts.append(v.elevenlabs_name)
	return " · ".join(parts)


## "mulher, 26 anos · tom médio · ritmo rápido · dialeto padrão · usada por: Reika Nakamura".
static func status_text(vid: String) -> String:
	var v: VoiceDef = VoiceBank.voice(vid)
	if v == null:
		return Tr.t("creator.voice.none") if vid == "" else Tr.t("creator.voice.missing", [vid])
	var who: String = VoiceCast.users_text(vid)
	return Tr.t("creator.voice.traits", [Tr.t("creator.voice.gender." + v.gender), v.age, Tr.t("creator.voice.pitch." + v.pitch),
		Tr.t("creator.voice.rhythm." + v.rhythm), Tr.t("creator.voice.dialect." + v.dialect),
		who if who != "" else Tr.t("creator.voice.unused")])


static func issue_text(i: Dictionary) -> String:
	return Tr.t("creator.voice.issue." + String(i["code"]), [String(i.get("name", i["who"])), String(i["voice"])])


## Voice ids for the picker: boss voices, then rival voices, then player voices.
static func picker_ids() -> Array:
	var out: Array = []
	for u in VoiceCast.USES.slice(1) + [VoiceCast.USES[0]]:
		for vid in VoiceBank.ids_of(String(u)):
			out.append(vid)
	return out


static func _cap(text: String, color: Color, size: int) -> Label:
	var l: Label = GarageStyle.caption(text, color, size)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(40, 0)
	return l
