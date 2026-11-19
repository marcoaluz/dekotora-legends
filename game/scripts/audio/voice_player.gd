class_name VoicePlayer
extends Node
## T-276: plays the voice lines (one at a time: a new line cuts the old one with a short fade, never on top).
## Bus by place: clean ("Voice"), radio ("VoiceRadio": the rival is far) or tunnel echo ("VoiceTunnel"). While a
## line plays, the engine and the music duck (AudioBus.set_duck, soft attack and release).
## Missing file (not generated yet in ElevenLabs) = plays nothing and returns false; never an error.
## T-461: the log of each line (VoiceLog, test builds) is written by VoiceRace.say, which knows who talks.

enum Place { CLEAN, RADIO, TUNNEL }
const BUSES: Array[String] = ["Voice", "VoiceRadio", "VoiceTunnel"]
const FADE_OUT_S: float = 0.08
## T-463: softer ducking: at most AudioMixDef.duck_max_db (-4 dB), down in duck_attack_s, back in duck_release_s.

var duck_db: float = -4.0
var played: int = 0                      # lines that really played (tests / test scene)
var _player: AudioStreamPlayer
var _old: AudioStreamPlayer              # the line being cut (fading out)
var _duck: float = 0.0
var _cache: Dictionary = {}
var _warming: Dictionary = {}             # T-362: path -> true (being loaded in the background)


func _ready() -> void:
	_player = _make()
	_old = _make()


func _make() -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = _bus("Voice")
	add_child(p)
	return p


## T-362: loads every line of these voices in the background (race setup). Each line read from the disk when it was
## first spoken froze the race for 130-150 ms (the rival talks at the start and every few seconds). Returns how many.
## T-461: through the VoiceCache of the AudioBus (kept between scenes: the loading screen warms the rival before the
## race); without it (tests) a local cache.
func warm(voice_ids: Array[String]) -> int:
	var vc: VoiceCache = VoiceCache.of()
	if vc != null:
		return vc.warm(voice_ids)
	var n: int = 0
	var done: Dictionary = {}
	for vid in voice_ids:
		if vid == "" or done.has(vid):
			continue
		done[vid] = true
		for lid in VoiceBank.spoken_ids(vid):         # T-394: bank + the voice's own lines
			var path: String = VoiceBank.audio_path(vid, lid)
			if path == "" or _cache.has(path) or _warming.has(path):
				continue
			if ResourceLoader.load_threaded_request(path) == OK:
				_warming[path] = true
				n += 1
	return n


## Plays `line_id` with `voice_id` at `place` (Place). False = no file (the subtitle still shows).
func play(voice_id: String, line_id: String, place: int = Place.CLEAN) -> bool:
	var path: String = VoiceBank.audio_path(voice_id, line_id)
	if path == "":
		return false
	var s: AudioStream = _stream(path)
	if s == null:
		return false
	stop()
	_player.stream = s
	_player.bus = _bus(BUSES[clampi(place, 0, BUSES.size() - 1)])
	_player.volume_db = 0.0
	if _player.is_inside_tree():
		_player.play()
	played += 1
	return true


## The stream of a line: the AudioBus VoiceCache, else the local cache (tests).
func _stream(path: String) -> AudioStream:
	var vc: VoiceCache = VoiceCache.of()
	if vc != null:
		return vc.stream(path)
	var s: AudioStream = _cache.get(path)
	if s == null:
		if _warming.has(path):                      # T-362: asked for in the background by `warm`
			_warming.erase(path)
			s = ResourceLoader.load_threaded_get(path) as AudioStream
		else:
			s = load(path) as AudioStream
		if s == null:
			return null
		_cache[path] = VoiceCache.prepared(s)
	return s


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
	if not _warming.is_empty():                      # T-362: keep the lines that finished loading (local cache)
		for path in _warming.keys():
			var st: int = ResourceLoader.load_threaded_get_status(String(path))
			if st == ResourceLoader.THREAD_LOAD_LOADED:
				_warming.erase(path)
				var s: AudioStream = ResourceLoader.load_threaded_get(String(path)) as AudioStream
				if s != null:
					_cache[path] = VoiceCache.prepared(s)
			elif st != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				_warming.erase(path)
	var mix: AudioMixDef = AudioMixDef.current()
	var depth: float = AudioMixDef.clamp_duck(duck_db)
	var target: float = depth if speaking() else 0.0
	var rate: float = absf(depth) / maxf(mix.duck_attack_s if target < _duck else mix.duck_release_s, 0.01)
	var before: float = _duck
	_duck = move_toward(_duck, target, rate * dt)
	if _duck != before:
		var bus: Node = (Engine.get_main_loop() as SceneTree).root.get_node_or_null("AudioBus")
		if bus != null:
			bus.set_duck(_duck)


func _exit_tree() -> void:
	for path in _warming.keys():                     # T-362: loads still running: wait (nothing left behind in the loader)
		ResourceLoader.load_threaded_get(String(path))
	_warming.clear()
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
