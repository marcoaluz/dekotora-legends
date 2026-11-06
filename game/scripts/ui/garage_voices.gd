class_name GarageVoices
extends RefCounted
## T-276: garage, MECHANICS > HORN tab: the player's voice (the race voice button). Men and women, all ages;
## pressing one picks it and plays its default taunt (only the subtitle when the file is not generated yet).

static var _preview: AudioStreamPlayer


static func build(box: VBoxContainer, gs: Node) -> void:
	box.add_child(UiKit.heading(Tr.t("garage.voice_title").to_upper(), 18, UiTheme.PINK))
	box.add_child(GarageShop.wl(Tr.t("garage.voice_hint"), 12, UiTheme.TEXT_DIM))
	var cur: String = gs.player_voice()
	var said := GarageShop.wl("", 12, UiTheme.CYAN)
	for gender in ["m", "f"]:
		box.add_child(GarageShop.wl(Tr.t("garage.voice_" + gender), 13, UiTheme.GOLD))
		var grid := GridContainer.new()
		grid.columns = 2
		grid.add_theme_constant_override("h_separation", 6)
		grid.add_theme_constant_override("v_separation", 6)
		box.add_child(grid)
		for vid in VoiceBank.voice_ids():
			var v: VoiceDef = VoiceBank.voice(vid)
			if v.gender != gender:
				continue
			var on: bool = vid == cur
			var b: Button = UiTheme.button(label(v) + ("  ✔" if on else ""), Vector2(0, 38))
			b.add_theme_font_size_override("font_size", 14)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.tooltip_text = v.timbre_pt
			b.add_theme_stylebox_override("normal", UiTheme.box(Color(1, 0.18, 0.53, 0.2) if on else Color(1, 1, 1, 0.04), UiTheme.PINK if on else Color(1, 1, 1, 0.12), 1, 8, 8))
			b.pressed.connect(func() -> void:
				if not on:
					gs.set_voice(vid)
				said.text = preview(gs, vid))
			grid.add_child(b)
	box.add_child(said)


## "Yankii, 35 anos"; a voice with its own name in the i18n (`voice.name.<id>`, T-292) uses it: "Sombrio, 50 anos".
static func label(v: VoiceDef) -> String:
	var key: String = "voice.name." + v.id
	var own: String = Tr.t(key)
	return Tr.t("voice.label", [own if own != key else Tr.t("voice.arch." + v.archetype), v.age])


## Plays the default taunt of `vid` (Voice bus) and returns the subtitle text shown under the list.
static func preview(gs: Node, vid: String) -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = Time.get_ticks_msec()
	var lid: String = VoiceBank.wheel_line(vid, "tap", bool(Settings.voice_strong), rng)
	if lid == "":
		return ""
	var text: Dictionary = VoiceBank.text(vid, lid)
	var path: String = VoiceBank.audio_path(vid, lid)
	var bus: Node = gs.get_node_or_null("/root/AudioBus")
	if path != "" and bus != null:
		if _preview == null or not is_instance_valid(_preview):
			_preview = AudioStreamPlayer.new()
			_preview.bus = VoicePlayer._bus("Voice")
			bus.add_child(_preview)
		_preview.stream = load(path) as AudioStream
		_preview.play()
	var subs: Array[String] = VoiceSubtitle.lines_for(text, Settings.sub_for(String(Settings.language)))   # T-309
	var out: String = "\"%s\"" % (subs[0] if not subs.is_empty() else String(text["pt"]))
	return out if path != "" else out + "  " + Tr.t("garage.voice_no_audio")
