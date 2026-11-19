class_name VoicePickList
extends RefCounted
## T-461: the list of voices the player can pick, in the sign-up (step "voice", right after the character) and in the
## garage (MECHANICS > HORN). Only the voices of the common bank with every line generated (VoiceReady.ids: never a
## boss's exclusive voice, never a voice still without audio), men first, then women. Each row = the voice key (lamp
## on = the chosen one) + OUVIR (plays its default taunt on the Voice bus); under the list, the subtitle of what was
## heard (pt/en by Settings, never Japanese). Choosing = GameState.set_voice: saved in the profile and sent to the
## server in the descriptor `voice` (the online voice button speaks with it). No price: choosing a voice is free.

## Builds the list into `box`; `on_pick(vid)` is called after a choice. Returns the subtitle label.
static func build(box: VBoxContainer, gs: Node, on_pick: Callable = Callable(), px: int = 14) -> Label:
	var cur: String = String(gs.call("player_voice"))
	var said: Label = KitPalette.label("", KitPalette.text(), px, KitPalette.LED_AMBER)
	said.name = "VoiceSaid"
	said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	said.custom_minimum_size = Vector2(200, 0)
	var keys: Array[Button] = []
	for gender in ["m", "f"]:
		var cap: Label = KitPalette.label(Tr.t("garage.voice_" + gender), KitPalette.text(true), px - 1, KitPalette.GOLD)
		box.add_child(cap)
		for vid in VoiceReady.ids():
			var v: VoiceDef = VoiceBank.voice(vid)
			if v == null or v.gender != gender:
				continue
			var row := HBoxContainer.new()
			row.name = "VoiceRow_" + vid
			row.add_theme_constant_override("separation", 6)
			box.add_child(row)
			var pick: Button = GarageKeys.key(label(v), "", vid == cur, 38.0, px, true)
			pick.name = "Pick"
			pick.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			pick.alignment = HORIZONTAL_ALIGNMENT_LEFT
			pick.tooltip_text = v.timbre_pt
			row.add_child(pick)
			keys.append(pick)
			var listen: Button = GarageKeys.key(Tr.t("voice.listen"), "play", false, 38.0, px - 1, false)
			listen.name = "Listen"
			listen.custom_minimum_size.x = 112
			row.add_child(listen)
			pick.pressed.connect(func() -> void:
				if String(gs.call("player_voice")) != vid:
					gs.call("set_voice", vid)
				for k in keys:
					if is_instance_valid(k):
						GarageKeys.style(k, k == pick)
				said.text = preview(gs, vid)
				if on_pick.is_valid():
					on_pick.call(vid))
			listen.pressed.connect(func() -> void: said.text = preview(gs, vid))
	box.add_child(said)
	return said


## "Yankii, 35 anos"; a voice with its own name in the i18n (`voice.name.<id>`, T-292) uses it: "Sombrio, 50 anos".
static func label(v: VoiceDef) -> String:
	var key: String = "voice.name." + v.id
	var own: String = Tr.t(key)
	return Tr.t("voice.label", [own if own != key else Tr.t("voice.arch." + v.archetype), v.age])


## Plays the default taunt of `vid` (the voice button's short tap) and returns the subtitle text to show.
static func preview(gs: Node, vid: String) -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = Time.get_ticks_msec()
	var lid: String = VoiceBank.wheel_line(vid, "tap", bool(Settings.voice_strong), rng)
	if lid == "":
		return ""
	var text: Dictionary = VoiceBank.text(vid, lid)
	var holder: Node = gs.get_node_or_null("/root/AudioBus") if gs != null else null
	var old: AudioStreamPlayer = holder.get_node_or_null("VoicePreview") as AudioStreamPlayer if holder != null else null
	var p: AudioStreamPlayer = VoiceOneShot.play(holder, old, vid, lid, "amostra", "jogador")
	if p != null:
		p.name = "VoicePreview"                         # one preview player under the AudioBus (no static node)
	var subs: Array[String] = VoiceSubtitle.lines_for(text, Settings.sub_for(String(Settings.language)))   # T-309
	var out: String = "\"%s\"" % (subs[0] if not subs.is_empty() else String(text["pt"]))
	return out if VoiceBank.audio_path(vid, lid) != "" else out + "  " + Tr.t("garage.voice_no_audio")
