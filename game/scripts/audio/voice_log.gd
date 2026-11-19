class_name VoiceLog
extends RefCounted
## T-461: one console line for every attempt to say a voice line (who, voice, line, file, found, played, where), only
## in test builds: `--voice-log` on the command line, the custom export feature "voice_log", or an Android debug build
## (the test APKs; read with `adb logcat -s godot`). Replaces the temporary T-460 lines (VOZ_T460).
## Format: VOZ_T461 onde=<corrida|dialogo|reacao|abertura|amostra> quem=<name> voz=<id> fala=<id> arquivo=<path|->
##         achou=<true|false> tocou=<true|false> [obs]

static var _on: int = -1                 # -1 = not read yet


static func enabled() -> bool:
	if _on < 0:
		_on = 1 if ("--voice-log" in OS.get_cmdline_user_args() or OS.has_feature("voice_log")
				or (OS.has_feature("android") and OS.is_debug_build())) else 0
	return _on == 1


## Tests: force the log on/off (-1 = back to the rule above).
static func force(on: int) -> void:
	_on = on


static func attempt(where: String, who: String, voice_id: String, line_id: String, path: String, played: bool,
		note: String = "") -> void:
	if not enabled():
		return
	print("VOZ_T461 onde=%s quem=%s voz=%s fala=%s arquivo=%s achou=%s tocou=%s%s" % [where, who if who != "" else "-",
		voice_id if voice_id != "" else "-", line_id if line_id != "" else "-", path if path != "" else "-",
		str(path != ""), str(played), (" " + note) if note != "" else ""])


## State of the voice bus (volume, mute, master): why a line that "played" could still be silent.
static func bus_state(bus_name: String) -> String:
	var bi: int = AudioServer.get_bus_index(bus_name)
	if bi < 0:
		return "bus=%s(nao existe)" % bus_name
	return "bus=%s vol=%.1fdB mudo=%s master=%.1fdB" % [bus_name, AudioServer.get_bus_volume_db(bi),
		str(AudioServer.is_bus_mute(bi)), AudioServer.get_bus_volume_db(0)]
