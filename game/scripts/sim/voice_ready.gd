class_name VoiceReady
extends RefCounted
## T-461: which voices really have audio. Pure data (no audio, no disk): a line "has audio" when its real length is
## in VoiceDef.audio_durations (tools/gen_voices.py --durations measures the generated files). The server may run
## without the audio files, so the bots' draw and the player's list never look at the disk; the tests keep the data
## equal to the files (tests/test_voices_t461.gd).
## Voices that are not complete stay out of the player's list and of the bots' draw: docs/VOZES_FALTANDO.md lists
## what Marco still has to generate in ElevenLabs.

const DEFAULT_F := "cool_f30"           # default of the female protagonist (male: VoiceBank.PLAYER_DEFAULT)


static func has_audio(voice_id: String, line_id: String) -> bool:
	var v: VoiceDef = VoiceBank.voice(voice_id)
	return v != null and line_id != "" and v.audio_durations.has(line_id)


## The lines this voice says in the race: the 24 of its profile, or its own lines (a boss).
static func race_lines(voice_id: String) -> Array[String]:
	var out: Array[String] = []
	var v: VoiceDef = VoiceBank.voice(voice_id)
	if v == null:
		return out
	if VoiceBank.has_own(voice_id):
		return VoiceBank.own_ids(voice_id)
	for id in v.lines:
		out.append(String(id))
	return out


## Lines of the race still without audio ([] = complete).
static func missing(voice_id: String) -> Array[String]:
	var out: Array[String] = []
	for id in race_lines(voice_id):
		if not has_audio(voice_id, id):
			out.append(id)
	return out


static func complete(voice_id: String) -> bool:
	return not race_lines(voice_id).is_empty() and missing(voice_id).is_empty()


## The player voices with every line generated (sorted). None complete = every player voice (never empty).
static func ids() -> Array[String]:
	var out: Array[String] = []
	for id in VoiceBank.voice_ids():
		if complete(id):
			out.append(id)
	return out if not out.is_empty() else VoiceBank.voice_ids()


## A voice the player can pick today (the list of the sign-up and of the garage). T-484: never a voice of the block
## list (PlayerVoiceCatalog.blocked = the 7 boss voices), even if one day it becomes a "jogador" voice by mistake.
static func selectable(voice_id: String) -> bool:
	return VoiceBank.is_player_voice(voice_id) and ids().has(voice_id) and not PlayerVoiceCatalog.is_blocked(voice_id)


## The voice of a player who never picked one (or picked one without audio): by the protagonist's gender.
static func default_for(gender: String) -> String:
	return DEFAULT_F if gender == "f" and complete(DEFAULT_F) else VoiceBank.PLAYER_DEFAULT
