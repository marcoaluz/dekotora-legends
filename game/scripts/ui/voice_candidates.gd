class_name VoiceCandidates
extends RefCounted
## T-294: candidate voices (another SPEAKER for a character, from the ElevenLabs Voice Library) waiting for Marco's
## approval. Only the voice test scene uses them: the samples live in res://assets/audio/voices_v2/<voice>/ and
## res://assets/audio/voices_v2/candidates.json (written by tools/voice_library.py --export) holds the label and the
## candidate's own wording of each sample line. Nothing here touches VoiceBank or the game data.

const DIR: String = "res://assets/audio/voices_v2"
static var _data: Dictionary = {}
static var _loaded: bool = false


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	var path: String = DIR.path_join("candidates.json")
	if not FileAccess.file_exists(path):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary:
		_data = (parsed as Dictionary).get("voices", {})


static func voice_ids() -> Array[String]:
	_load()
	var out: Array[String] = []
	for k in _data.keys():
		out.append(String(k))
	out.sort()
	return out


static func of(voice_id: String) -> Dictionary:
	_load()
	return _data.get(voice_id, {})


## Candidate sample of this line ("" = none).
static func audio_path(voice_id: String, line_id: String) -> String:
	var p: String = DIR.path_join(voice_id).path_join("%s_%s.ogg" % [voice_id, line_id])
	return p if ResourceLoader.exists(p) else ""


## {ja, romaji, pt} the candidate says on this line (its own wording; empty = same as the game text).
static func line_text(voice_id: String, line_id: String) -> Dictionary:
	var lines: Dictionary = of(voice_id).get("lines", {})
	if lines.has(line_id):
		return lines[line_id]
	return VoiceBank.text(voice_id, line_id)
