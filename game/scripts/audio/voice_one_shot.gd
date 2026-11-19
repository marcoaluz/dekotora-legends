class_name VoiceOneShot
extends RefCounted
## T-461: plays ONE voice line outside the race (Campaign dialogue, the boss's reaction on the result screen, the
## "Ouvir" of the voice list) on the Voice bus (Options volume), through the VoiceCache (no disk read when the line
## was warmed). Missing file = plays nothing, logged in test builds (VoiceLog), never an error.


## Plays `line_id` of `voice_id` on `player` (created under `holder` when null) and returns the player to keep.
## `where`/`who` only go to the log. `quiet` = tests (resolves and logs, plays nothing).
static func play(holder: Node, player: AudioStreamPlayer, voice_id: String, line_id: String, where: String,
		who: String = "", quiet: bool = false) -> AudioStreamPlayer:
	var path: String = VoiceBank.audio_path(voice_id, line_id) if line_id != "" else ""
	if path == "" or quiet or holder == null:
		VoiceLog.attempt(where, who, voice_id, line_id, path, false, "silencio" if quiet else "")
		return player
	var s: AudioStream = VoiceCache.fetch(path)
	if s == null:
		VoiceLog.attempt(where, who, voice_id, line_id, path, false, "nao_carregou")
		return player
	var p: AudioStreamPlayer = player
	if p == null or not is_instance_valid(p):
		p = AudioStreamPlayer.new()
		p.name = "VoiceOneShot"
		holder.add_child(p)
	p.bus = VoicePlayer._bus("Voice")
	p.stop()
	p.stream = s
	if p.is_inside_tree():
		p.play()
	VoiceLog.attempt(where, who, voice_id, line_id, path, p.playing, VoiceLog.bus_state(p.bus) if VoiceLog.enabled() else "")
	return p
