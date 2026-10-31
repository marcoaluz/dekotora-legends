class_name VoicePlayer
extends Node
## T-276: plays the voice lines (one at a time: a new line cuts the old one with a short fade, never on top).
## Bus by place: clean ("Voice"), radio ("VoiceRadio": the rival is far) or tunnel echo ("VoiceTunnel"). While a
## line plays, the engine and the music duck (AudioBus.set_duck, soft attack and release).
## Missing file (not generated yet in ElevenLabs) = plays nothing and returns false; never an error.

enum Place { CLEAN, RADIO, TUNNEL }
const BUSES: Array[String] = ["Voice", "VoiceRadio", "VoiceTunnel"]
const FADE_OUT_S: float = 0.08
const DUCK_ATTACK: float = 0.12          # s to go down
const DUCK_RELEASE: float = 0.45         # s to come back

var duck_db: float = -7.0
var played: int = 0                      # lines that really played (tests / test scene)
var _player: AudioStreamPlayer
var _old: AudioStreamPlayer              # the line being cut (fading out)
var _duck: float = 0.0
var _cache: Dictionary = {}


func _ready() -> void:
	_player = _make()
	_old = _make()


func _make() -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = _bus("Voice")
	add_child(p)
	return p


## Plays `line_id` with `voice_id` at `place` (Place). False = no file (the subtitle still shows).
func play(voice_id: String, line_id: String, place: int = Place.CLEAN) -> bool:
	var path: String = VoiceBank.audio_path(voice_id, line_id)
	if path == "":
		return false
	var s: AudioStream = _cache.get(path)
	if s == null:
		s = load(path) as AudioStream
		if s == null:
			return false
		if s is AudioStreamOggVorbis:
			(s as AudioStreamOggVorbis).loop = false
		elif s is AudioStreamMP3:
			(s as AudioStreamMP3).loop = false
		_cache[path] = s
	stop()
	_player.stream = s
	_player.bus = _bus(BUSES[clampi(place, 0, BUSES.size() - 1)])
	_player.volume_db = 0.0
	if _player.is_inside_tree():
		_player.play()
	played += 1
	return true


## Cuts the current line (short fade on the second player, so the next one starts clean).
func stop() -> void:
	if _player == null or not _player.playing:
		return
	var tmp: AudioStreamPlayer = _old
	_old = _player
	_player = tmp
	var tw := create_tween()
	tw.tween_property(_old, "volume_db", -40.0, FADE_OUT_S)
	tw.tween_callback(_old.stop)


func speaking() -> bool:
	return _player != null and _player.playing


func _process(dt: float) -> void:
	var target: float = duck_db if speaking() else 0.0
	var rate: float = absf(duck_db) / (DUCK_ATTACK if target < _duck else DUCK_RELEASE)
	var before: float = _duck
	_duck = move_toward(_duck, target, rate * dt)
	if _duck != before:
		var bus: Node = (Engine.get_main_loop() as SceneTree).root.get_node_or_null("AudioBus")
		if bus != null:
			bus.set_duck(_duck)


func _exit_tree() -> void:
	var bus: Node = (Engine.get_main_loop() as SceneTree).root.get_node_or_null("AudioBus")
	if bus != null:
		bus.set_duck(0.0)


## Bus name if it exists (tests run before AudioBus._ready: "Master").
static func _bus(name: String) -> String:
	return name if AudioServer.get_bus_index(name) >= 0 else "Master"


## Where a line from `dist_m` away sounds (the player's own line is always clean).
static func place_for(dist_m: float, radio_m: float, tunnel: float, own: bool) -> int:
	if own:
		return Place.TUNNEL if tunnel > 0.5 else Place.CLEAN
	if dist_m > radio_m:
		return Place.RADIO
	return Place.TUNNEL if tunnel > 0.5 else Place.CLEAN
