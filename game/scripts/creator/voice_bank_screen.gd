extends Control
## T-375: tela BANCO DE VOZES do Modo Criador (so PC). Todas as vozes, agrupadas pelo papel (chefe, rival, jogador),
## cada uma com OUVIR (fala de amostra), idade, tom, ritmo, dialeto, arquétipo, quem usa, e o destaque de vozes
## repetidas (voz de chefe usada por mais de um) ou muito parecidas (mesmo gênero, arquétipo e faixa de tom). Em cima,
## os avisos do elenco (chefe sem voz, voz provisória). Volume próprio do editor. Depuração: -- --creator --shot=ABS.png.

var _rows: VBoxContainer
var _cap: Label
var quiet: bool = false                        # tests: no sounds


func _ready() -> void:
	theme = load("res://scripts/creator/rival_editor.gd").dense_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = UiTheme.NIGHT
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var margin: MarginContainer = UiKit.screen_margin(12, 8)
	add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 6)
	margin.add_child(root)
	root.add_child(_toolbar())
	root.add_child(GarageStyle.text(Tr.t("creator.voice.bank_hint"), 11, GarageStyle.DIM))
	_cap = GarageStyle.text("", 14, GarageStyle.CYAN)
	_cap.name = "VoiceCaption"
	root.add_child(_cap)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	_rows = VBoxContainer.new()
	_rows.name = "Rows"
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows.add_theme_constant_override("separation", 3)
	scroll.add_child(_rows)
	EditorVoice.of(self)
	refresh()
	DebugShot.force_window(self)
	DebugShot.arm(self)


func _toolbar() -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	h.add_child(UiKit._icon_rect("volume-2", 16, UiTheme.PINK))
	h.add_child(UiKit.heading(Tr.t("creator.voice.bank_title"), 17))
	h.add_child(UiKit.spacer())
	RivalVoiceView.volume_slider(h)
	for t in [["creator.tab.rivals", "users", CreatorGate.EDITOR_SCENE, "Rivals"], ["creator.tab.stages", "flag", "res://scenes/creator/stage_editor.tscn", "Stages"],
			["creator.btn.menu", "house", "res://scenes/menu/main_menu.tscn", "Menu"]]:
		var b: Button = GarageStyle.chip_button(Tr.t(String(t[0])), String(t[1]), false, 24)
		b.name = String(t[3])
		EditorLayout.keep_text(b)                                # T-508: an icon key showed no text
		var scene: String = String(t[2])
		b.pressed.connect(func() -> void: SceneFader.go(get_tree(), scene))
		h.add_child(b)
	return h


func refresh() -> void:
	for c in _rows.get_children():
		_rows.remove_child(c)
		c.queue_free()
	var iss: Array = VoiceCast.issues()
	if not iss.is_empty():
		_rows.add_child(UiKit.heading(Tr.t("creator.voice.cast_warnings", [iss.size()]).to_upper(), 13, GarageStyle.GOLD))
		for i in iss:
			var w: Label = GarageStyle.text("• " + RivalVoiceView.issue_text(i), 11, GarageStyle.GOLD)
			w.name = "Warn_%s_%s" % [String(i["code"]), String(i["who"]).validate_node_name()]
			_rows.add_child(w)
	for u in ["chefe", "rival", "jogador"]:
		var ids: Array[String] = VoiceBank.ids_of(u)
		_rows.add_child(UiKit.heading(Tr.t("creator.voice.group." + u, [ids.size()]).to_upper(), 14, GarageStyle.CYAN))
		for vid in ids:
			_rows.add_child(row(vid))


func row(vid: String) -> PanelContainer:
	var v: VoiceDef = VoiceBank.voice(vid)
	var p: PanelContainer = GarageStyle.panel()
	p.name = "Voice_" + vid
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	p.add_child(h)
	var b: Button = GarageStyle.chip_button(Tr.t("creator.voice.listen"), "", false, 24)
	b.name = "Listen"
	b.clip_text = false
	b.custom_minimum_size.x = 110.0
	b.pressed.connect(func() -> void: listen(vid))
	h.add_child(b)
	if v.sample_path != "":                                    # T-394: timbre sample (the ElevenLabs mp3 of the character)
		var sb: Button = GarageStyle.chip_button(Tr.t("creator.voice.sample"), "", false, 24)
		sb.name = "Sample"
		sb.clip_text = false
		sb.custom_minimum_size.x = 120.0
		sb.disabled = EditorVoice.sample_file(vid) == ""
		sb.pressed.connect(func() -> void: listen_sample(vid))
		h.add_child(sb)
	var txt := VBoxContainer.new()
	txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	txt.add_theme_constant_override("separation", 0)
	h.add_child(txt)
	txt.add_child(UiKit.heading(RivalVoiceView.voice_label(vid), 13, GarageStyle.TEXT if not v.waiting() else GarageStyle.DIM, false))
	txt.add_child(GarageStyle.text(RivalVoiceView.status_text(vid) + " · " + Tr.t("creator.arch." + v.archetype), 11, GarageStyle.DIM))
	var flags := PackedStringArray()
	var color: Color = GarageStyle.DIM
	var n_users: int = VoiceCast.users(vid).size()
	if v.uso == "chefe" and n_users > 1:
		flags.append(Tr.t("creator.voice.repeated"))
		color = GarageStyle.BAD
	var sim: Array[String] = VoiceCast.similar(vid)
	if not sim.is_empty():
		flags.append(Tr.t("creator.voice.similar", [", ".join(sim)]))
		if color != GarageStyle.BAD:
			color = GarageStyle.GOLD
	var raw: Array[String] = VoiceCast.similar_raw(vid).filter(func(x: String) -> bool: return not x in sim)
	if not raw.is_empty():                                     # T-394: alike in the sample, kept apart by the fx
		flags.append(Tr.t("creator.voice.similar_raw", [", ".join(raw)]))
		if color == GarageStyle.DIM:
			p.set_meta("flag", "similar_raw")
	if not flags.is_empty():
		var f: Label = GarageStyle.text(" · ".join(flags), 11, color)
		f.name = "Flags"
		f.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		f.custom_minimum_size = Vector2(40, 0)
		txt.add_child(f)
		if color != GarageStyle.DIM:
			p.set_meta("flag", "repeated" if color == GarageStyle.BAD else "similar")
	var audio: int = 0
	for lid in EditorVoice.lines_of(vid):
		if VoiceBank.audio_path(vid, lid) != "":
			audio += 1
	var al: Label = GarageStyle.text(Tr.t("creator.voice.audio_count", [audio, EditorVoice.lines_of(vid).size()]), 11,
		GarageStyle.TEXT if audio > 0 else GarageStyle.DIM, false)
	al.name = "AudioCount"
	h.add_child(al)
	return p


## Plays a sample line of the voice and shows the caption (or "sem áudio ainda").
func listen(vid: String) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var lid: String = EditorVoice.sample_line(vid, rng)
	if lid == "":
		_cap.text = Tr.t("creator.voice.sample_none")
		return {}
	var r: Dictionary = EditorVoice.of(self).play(vid, lid)
	RivalVoiceView.show_play(_cap, r)
	return r


## T-394: plays the timbre sample of the voice (or says it is missing).
func listen_sample(vid: String) -> Dictionary:
	var v: VoiceDef = VoiceBank.voice(vid)
	var r: Dictionary = EditorVoice.of(self).play_sample(vid)
	_cap.text = Tr.t("creator.voice.sample_playing", [v.elevenlabs_name if v != null else vid]) if bool(r.get("ok", false)) 		else Tr.t("creator.voice.sample_missing")
	return r


func _unhandled_key_input(event: InputEvent) -> void:
	var k: InputEventKey = event as InputEventKey
	if k != null and k.pressed and not k.echo and k.keycode == KEY_ESCAPE:
		SceneFader.go(get_tree(), CreatorGate.EDITOR_SCENE)
		get_viewport().set_input_as_handled()
