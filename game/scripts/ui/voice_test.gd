extends Control
## T-276: voice test scene (scenes/tools/voice_test.tscn). Pick a voice, click a line to hear it (subtitle always),
## simulate a trigger through the real VoiceDirector (8 s per rival, one line at a time), a burst of every trigger,
## and the player's voice button. Headless check: `-- --burst` prints VOICE_TEST lines and quits.
## T-294: lines with a candidate sample (another speaker, res://assets/audio/voices_v2) get a NOVA button next to them.
## `-- --candidates` prints VOICE_CAND lines (every candidate sample loads) and quits.

var _sim: RaceSim
var _voice: VoiceRace
var _layer: CanvasLayer
var _vid: String = VoiceBank.PLAYER_DEFAULT
var _list: VBoxContainer
var _log: Label
var _trigger: OptionButton
var _acc: float = 0.0
var _logged: int = 0
var _headless_burst: bool = false
var _burst_t: float = -1.0
var _cand_player: AudioStreamPlayer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sim = RaceSim.new(Track.make_test_track(), -1)
	_sim.add_truck(0.0, 0.0)
	_sim.add_truck(30.0, 0.5)
	_sim.trucks[1].is_bot = true
	_layer = CanvasLayer.new()
	_layer.layer = 5
	_layer.scale = Vector2(2, 2)
	add_child(_layer)
	_rebuild_voice()
	_build_ui()
	_headless_burst = "--burst" in OS.get_cmdline_user_args()
	if "--candidates" in OS.get_cmdline_user_args():
		_check_candidates()
		return
	if _headless_burst:
		_burst()


func _rebuild_voice() -> void:
	if _voice != null:
		_voice.queue_free()
		for c in _layer.get_children():
			c.queue_free()
	var voices: Array[String] = [VoiceBank.PLAYER_DEFAULT, _vid]
	var names: Array[String] = [Tr.t("voice.you"), _vid]
	_voice = VoiceRace.attach(self, _sim, 0, false, voices, names, 7, _layer, null)
	_voice.start_director({}, true)


func _build_ui() -> void:
	var root := HBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 16)
	add_child(root)
	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(520, 0)
	root.add_child(left)
	left.add_child(UiTheme.label(Tr.t("voice_test.title"), 22, UiTheme.PINK))
	var hint: Label = UiTheme.label(Tr.t("voice_test.hint"), 13, UiTheme.TEXT_DIM)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left.add_child(hint)
	var vrow := HBoxContainer.new()
	vrow.add_child(UiTheme.label(Tr.t("voice_test.voice"), 16))
	var vob := OptionButton.new()
	var ids: Array[String] = VoiceBank.voice_ids()
	for id in ids:
		var v: VoiceDef = VoiceBank.voice(id)
		vob.add_item("%s  (%s, %s)" % [id, GarageVoices.label(v), Tr.t("voice_test.wave", [v.wave])])
	vob.selected = maxi(ids.find(_vid), 0)
	vob.item_selected.connect(func(i: int) -> void:
		_vid = ids[i]
		_rebuild_voice()
		_fill_lines())
	vrow.add_child(vob)
	left.add_child(vrow)
	var scroll := TouchScroll.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED   # T-294: the NOVA button stays in view
	left.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	_fill_lines()
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(right)
	right.add_child(UiTheme.label(Tr.t("voice_test.trigger"), 16))
	_trigger = OptionButton.new()
	for t in VoiceRules.TRIGGERS:
		_trigger.add_item(t)
	right.add_child(_trigger)
	var go: Button = UiTheme.button(Tr.t("voice_test.trigger"), Vector2(0, 40))
	go.pressed.connect(func() -> void: _voice.director.inject(1, VoiceRules.TRIGGERS[_trigger.selected], 0))
	right.add_child(go)
	var burst: Button = UiTheme.button(Tr.t("voice_test.burst"), Vector2(0, 40))
	burst.pressed.connect(_burst)
	right.add_child(burst)
	var pb: Button = UiTheme.button(Tr.t("voice_test.player"), Vector2(0, 40))
	pb.pressed.connect(func() -> void: _voice.press("tap"))
	right.add_child(pb)
	_log = UiTheme.label("", 13, UiTheme.TEXT)
	_log.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(_log)


func _fill_lines() -> void:
	for c in _list.get_children():
		c.queue_free()
	var v: VoiceDef = VoiceBank.voice(_vid)
	var cand: Dictionary = VoiceCandidates.of(_vid)
	if not cand.is_empty():
		var info: Label = UiTheme.label(Tr.t("voice_test.cand_info", [String(cand.get("label", ""))]), 13, UiTheme.PINK)
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_list.add_child(info)
	for lid in v.lines:
		var tx: Dictionary = VoiceBank.text(_vid, lid)
		var has: bool = VoiceBank.audio_path(_vid, lid) != ""
		var row := HBoxContainer.new()
		var b: Button = UiTheme.button("%s  %s  %s%s" % [lid, String(tx["ja"]), String(tx["pt"]), "" if has else "  " + Tr.t("voice_test.no_audio")], Vector2(0, 34))
		b.add_theme_font_size_override("font_size", 13)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.clip_text = true
		b.tooltip_text = b.text
		b.pressed.connect(func() -> void: _voice.say(1, _vid, lid, "test"))
		var path: String = VoiceCandidates.audio_path(_vid, lid)
		if path != "":   # T-294: the candidate (another speaker) says the same line: old x new side by side
			var nb: Button = UiTheme.button(Tr.t("voice_test.new"), Vector2(84, 34))
			nb.add_theme_font_size_override("font_size", 13)
			var ctx: Dictionary = VoiceCandidates.line_text(_vid, lid)
			nb.tooltip_text = "%s  %s" % [String(ctx.get("ja", "")), String(ctx.get("pt", ""))]
			nb.pressed.connect(func() -> void:
				_voice.vplayer.stop()
				_play_candidate(path)
				_log.text = "%s_v2 %s  %s  %s" % [_vid, lid, String(ctx.get("ja", "")), String(ctx.get("pt", ""))])
			row.add_child(nb)   # left of the line, always visible
		row.add_child(b)
		_list.add_child(row)


## T-294: plays a candidate sample straight from res://assets/audio/voices_v2 (outside the VoiceBank: nothing in the
## game data changes until Marco approves the new voice).
func _play_candidate(path: String) -> void:
	if _cand_player == null:
		_cand_player = AudioStreamPlayer.new()
		_cand_player.bus = "Voice" if AudioServer.get_bus_index("Voice") >= 0 else "Master"
		add_child(_cand_player)
	var s: AudioStream = load(path) as AudioStream
	if s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = false
	_cand_player.stream = s
	_cand_player.play()


func _check_candidates() -> void:
	var n: int = 0
	var bad: int = 0
	for vid in VoiceCandidates.voice_ids():
		for lid in VoiceBank.voice(vid).lines:
			var path: String = VoiceCandidates.audio_path(vid, lid)
			if path == "":
				continue
			var s: AudioStream = load(path) as AudioStream
			n += 1
			bad += int(s == null)
			print("VOICE_CAND %s %s %s %.2f s" % [vid, lid, "ok" if s != null else "ERRO", s.get_length() if s != null else 0.0])
	print("VOICE_CAND_DONE vozes=%d amostras=%d erros=%d" % [VoiceCandidates.voice_ids().size(), n, bad])
	get_tree().quit(1 if bad > 0 else 0)


func _burst() -> void:
	for t in VoiceRules.TRIGGERS:
		_voice.director.inject(1, t, 0)
	_burst_t = 0.0


func _process(dt: float) -> void:
	_acc += dt
	while _acc >= RaceSim.FIXED_DT:
		_acc -= RaceSim.FIXED_DT
		_sim.step()
		var evs: Array[Dictionary] = _sim.drain_events()
		for e in _voice.after_step(evs):
			_voice.on_event(e)
	if _voice.log_lines.size() != _logged:
		_logged = _voice.log_lines.size()
		var rows: PackedStringArray = []
		for l in _voice.log_lines.slice(maxi(0, _logged - 12)):
			rows.append("%s %s %s audio=%s" % [String(l["voice"]), String(l["line"]), String(l["trigger"]), str(l["audio"])])
			if _headless_burst:
				print("VOICE_TEST t=%.2f %s" % [_sim.time, rows[rows.size() - 1]])
		_log.text = "\n".join(rows)
	if _burst_t >= 0.0:
		_burst_t += dt
		if _headless_burst and _burst_t > 3.0:
			print("VOICE_TEST_DONE falas=%d (rajada de %d gatilhos: so 1 toca, o resto respeita a regra de uma fala por vez)" % [_voice.log_lines.size(), VoiceRules.TRIGGERS.size()])
			get_tree().quit(0)
