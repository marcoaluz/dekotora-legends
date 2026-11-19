class_name VoicePickList
extends RefCounted
## T-461: the texts and the sample playback of the player's voice. T-484: the list itself became the kit component
## VoicePicker (scenes/ui/kit/VoicePicker.tscn: rows MASCULINAS / FEMININAS, one card per voice with ▶); this file
## keeps what every screen needs to NAME a voice and to play its sample (sign-up summary, garage, Profile T-485).
## Never on screen: the voice id or a file name. Until Marco approves the names (PlayerVoiceCatalog.names_approved)
## a voice is "Voz N" (N fixed per row); after, the name of `voice.pick.name.<id>`.


## The card title: "Voz 3", or the approved name ("Sombrio").
static func short_name(vid: String) -> String:
	var n: int = PlayerVoiceCatalog.number_of(vid)
	if PlayerVoiceCatalog.current().names_approved:
		var key: String = "voice.pick.name." + vid
		var own: String = Tr.t(key)
		if own != key and own != "":
			return own
	return Tr.t("voice.pick.number", [maxi(n, 1)])


## A voice outside its row (summary, Profile): "Voz 3 · masculina", or "Sombrio · masculina" once approved.
static func full_name(vid: String) -> String:
	return Tr.t("voice.pick.full_" + PlayerVoiceCatalog.gender_of(vid), [short_name(vid)])


## Kept for old callers (garage, sign-up summary, the voice test screen): the friendly name of a voice.
static func label(v: VoiceDef) -> String:
	return full_name(v.id) if v != null else ""


## Plays the sample line of `vid` (PlayerVoiceCatalog.sample_of, on the Voice bus) and returns the subtitle to show
## (pt/en by Settings, never Japanese): "“Abre caminho! Vou mostrar a alma do Dekotora!”".
static func preview(gs: Node, vid: String) -> String:
	var lid: String = sample_line(vid)
	if lid == "":
		return ""
	var holder: Node = gs.get_node_or_null("/root/AudioBus") if gs != null and gs.is_inside_tree() else null
	var old: AudioStreamPlayer = holder.get_node_or_null("VoicePreview") as AudioStreamPlayer if holder != null else null
	var p: AudioStreamPlayer = VoiceOneShot.play(holder, old, vid, lid, "amostra", "jogador")
	if p != null:
		p.name = "VoicePreview"                         # one preview player under the AudioBus (no static node)
	var out: String = "“%s”" % subtitle(vid, lid)
	return out if VoiceBank.audio_path(vid, lid) != "" else out + "  " + Tr.t("garage.voice_no_audio")


## The sample line to play: the catalog's, swapped for a mild one when "Falas fortes" is off and it is strong.
static func sample_line(vid: String) -> String:
	var lid: String = PlayerVoiceCatalog.sample_of(vid)
	var l: VoiceLineDef = VoiceBank.line_of(vid, lid)
	if l != null and l.strong and not bool(Settings.voice_strong):
		lid = VoiceBank.substitute(vid, lid, "taunt", false)
	return lid


## Subtitle of a line of `vid` in the UI language (T-309).
static func subtitle(vid: String, lid: String) -> String:
	var text: Dictionary = VoiceBank.text(vid, lid)
	var subs: Array[String] = VoiceSubtitle.lines_for(text, Settings.sub_for(String(Settings.language)))
	return subs[0] if not subs.is_empty() else String(text["pt"])


## Length (s) of the sample (the card's sound wave lights for this long).
static func sample_secs(vid: String) -> float:
	var v: VoiceDef = VoiceBank.voice(vid)
	var lid: String = sample_line(vid)
	return float(v.audio_durations.get(lid, 2.5)) if v != null else 2.5
