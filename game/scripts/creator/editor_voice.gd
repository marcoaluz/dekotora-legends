class_name EditorVoice
extends Node
## T-375 (editor only): plays a voice line inside the Creator (rival sheet, Banco de vozes, Fases). Own bus
## "EditorVoice" (sends to Master, NOT to "Voice": the game's volume options do not change it) with its own volume,
## saved in user://creator/editor_audio.cfg, and the voice post-processing of VoiceDef (AudioEffectPitchShift +
## speed, at most +-10%). A line without file is not an error: play() returns {"ok": false} with the subtitle, and
## the screen shows "sem áudio ainda". One per screen: EditorVoice.of(screen).

signal started(voice_id: String, line_id: String, text: Dictionary, has_audio: bool)
signal finished

const BUS := "EditorVoice"
const CFG := "user://creator/editor_audio.cfg"
const DEFAULT_VOLUME: float = 0.8

var quiet: bool = false                        # tests: never touch the audio device
var last: Dictionary = {}                      # last play(): {"voice", "line", "text", "ok"}
var _player: AudioStreamPlayer


## The EditorVoice of a screen (created on first use, child of `host`).
static func of(host: Node) -> EditorVoice:
	var ev: EditorVoice = host.get_node_or_null("EditorVoice") as EditorVoice
	if ev == null:
		ev = EditorVoice.new()
		ev.name = "EditorVoice"
		ev.quiet = bool(host.get("quiet")) if "quiet" in host else false
		host.add_child(ev)
	return ev


func _ready() -> void:
	ensure_bus()
	_player = AudioStreamPlayer.new()
	_player.bus = BUS
	add_child(_player)
	_player.finished.connect(func() -> void: finished.emit())


## Creates the bus once (with a disabled PitchShift) and applies the saved volume.
static func ensure_bus() -> int:
	var idx: int = AudioServer.get_bus_index(BUS)
	if idx < 0:
		AudioServer.add_bus()
		idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, BUS)
		AudioServer.set_bus_send(idx, "Master")
		var ps := AudioEffectPitchShift.new()
		AudioServer.add_bus_effect(idx, ps)
		AudioServer.set_bus_effect_enabled(idx, 0, false)
	_apply_volume(idx, volume())
	return idx


static func volume() -> float:
	var cf := ConfigFile.new()
	if cf.load(CFG) != OK:
		return DEFAULT_VOLUME
	return clampf(float(cf.get_value("editor", "voice_volume", DEFAULT_VOLUME)), 0.0, 1.0)


static func set_volume(v: float) -> void:
	var cf := ConfigFile.new()
	cf.load(CFG)
	cf.set_value("editor", "voice_volume", clampf(v, 0.0, 1.0))
	DirAccess.make_dir_recursive_absolute(CFG.get_base_dir())
	cf.save(CFG)
	var idx: int = AudioServer.get_bus_index(BUS)
	if idx >= 0:
		_apply_volume(idx, v)


static func _apply_volume(idx: int, v: float) -> void:
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(v, 0.0001)))
	AudioServer.set_bus_mute(idx, v <= 0.001)


## Lines of the voice in the editor list: the bank lines of its profile + the boss exclusive slots. T-394: a voice with
## its own lines (the 7 bosses) lists only them (that is what it says in the race; the bank profile is a reserve).
static func lines_of(voice_id: String) -> Array[String]:
	var out: Array[String] = []
	var v: VoiceDef = VoiceBank.voice(voice_id)
	if v == null:
		return out
	for k in VoiceBank.BOSS_LINES:
		if v.exclusive_lines.has(k):
			out.append(k)
	if VoiceBank.has_own(voice_id):
		out.append_array(VoiceBank.own_ids(voice_id))
		return out
	for id in v.lines:
		out.append(String(id))
	return out


## T-394: absolute path of the timbre sample of the voice (the mp3 Marco made in ElevenLabs, in the character folder;
## "" = none or missing). Editor only: the file lives in docs/, outside the game.
static func sample_file(voice_id: String) -> String:
	var v: VoiceDef = VoiceBank.voice(voice_id)
	if v == null or v.sample_path == "":
		return ""
	var p: String = ProjectSettings.globalize_path("res://").path_join("..").path_join(v.sample_path).simplify_path()
	return p if FileAccess.file_exists(p) else ""


## A sample line of the voice (random from the profile; a boss exclusive line with text comes first in the draw too).
static func sample_line(voice_id: String, rng: RandomNumberGenerator) -> String:
	var pool: Array[String] = []
	for id in lines_of(voice_id):
		if VoiceBank.has_text(voice_id, id):
			pool.append(id)
	return pool[rng.randi_range(0, pool.size() - 1)] if not pool.is_empty() else ""


## Line to hear "in context" (stage row, duel intro): the boss opening for that duel (T-394: `context` = "rematch" |
## "final" | "", RivalAppearance.duel_context), else a duel-start line, else any line.
static func context_line(voice_id: String, rng: RandomNumberGenerator, context: String = "") -> String:
	var lid: String = VoiceBank.opening_line(voice_id, context, true, rng)
	return lid if lid != "" else sample_line(voice_id, rng)


## Plays one line. {"ok": has audio and played, "text": {ja, romaji, pt, en}, "path"}. Never an error.
func play(voice_id: String, line_id: String) -> Dictionary:
	var text: Dictionary = VoiceBank.text(voice_id, line_id)
	var path: String = VoiceBank.audio_path(voice_id, line_id)
	var ok: bool = false
	if path != "" and not quiet and _player != null:
		var s: AudioStream = load(path) as AudioStream
		if s != null:
			if s is AudioStreamOggVorbis:
				(s as AudioStreamOggVorbis).loop = false
			elif s is AudioStreamMP3:
				(s as AudioStreamMP3).loop = false
			_apply_fx(VoiceBank.voice(voice_id))
			_player.stop()
			_player.stream = s
			_player.play()
			ok = true
	elif path != "" and quiet:
		ok = true                                  # tests: the file exists (nothing is played)
	last = {"voice": voice_id, "line": line_id, "text": text, "ok": ok, "path": path}
	started.emit(voice_id, line_id, text, ok)
	return last


## T-394: plays the timbre sample of the voice (the ElevenLabs mp3 in docs/Personagens). {"ok", "path"}. Never an error.
func play_sample(voice_id: String) -> Dictionary:
	var path: String = sample_file(voice_id)
	var ok: bool = false
	if path != "" and not quiet and _player != null:
		var s := AudioStreamMP3.new()
		s.data = FileAccess.get_file_as_bytes(path)
		s.loop = false
		if s.get_length() > 0.0:
			_apply_fx(null)                         # the sample as it was made (no post-processing)
			_player.stop()
			_player.stream = s
			_player.play()
			ok = true
	elif path != "" and quiet:
		ok = true
	last = {"voice": voice_id, "line": "sample", "text": {}, "ok": ok, "path": path}
	return last


func stop() -> void:
	if _player != null:
		_player.stop()


func playing() -> bool:
	return _player != null and _player.playing


## Speed on the player (pitch_scale) and the PitchShift compensates, so the result is: tempo = speed, pitch = fx_pitch.
func _apply_fx(v: VoiceDef) -> void:
	var speed: float = v.speed() if v != null else 1.0
	var pitch: float = v.pitch_scale() if v != null else 1.0
	if _player != null:
		_player.pitch_scale = speed
	var idx: int = ensure_bus()
	var shift: float = pitch / speed
	var fx: AudioEffectPitchShift = AudioServer.get_bus_effect(idx, 0) as AudioEffectPitchShift
	if fx != null:
		fx.pitch_scale = shift
		AudioServer.set_bus_effect_enabled(idx, 0, absf(shift - 1.0) > 0.001)


## Subtitle of the editor (the Creator is an EDITOR, not the game UI: it shows the Japanese line that is DATA, with the
## romaji and the Portuguese; docs/DECISOES.md T-375): "japonês · romaji · português".
static func caption(text: Dictionary) -> String:
	var parts: PackedStringArray = []
	for k in ["ja", "romaji", "pt"]:
		if String(text.get(k, "")) != "":
			parts.append(String(text[k]))
	return "  ·  ".join(parts)
