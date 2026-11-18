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
func warm(voice_ids: Array[String]) -> int:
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
	var s: AudioStream = _cache.get(path)
	if s == null:
		if _warming.has(path):                      # T-362: asked for in the background by `warm`
			_warming.erase(path)
			s = ResourceLoader.load_threaded_get(path) as AudioStream
		else:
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
	if OS.has_feature("android") and OS.is_debug_build():   # T-460 TEMP: bus state of each line (logcat of the test APK)
		var bi: int = AudioServer.get_bus_index(_player.bus)
		print("VOZ_T460 tocar %s bus=%s vol=%.1f dB mudo=%s master=%.1f dB tocando=%s dur=%.2f s" % [path, _player.bus,
			AudioServer.get_bus_volume_db(bi), str(AudioServer.is_bus_mute(bi)), AudioServer.get_bus_volume_db(0),
			str(_player.playing), s.get_length()])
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
	if not _warming.is_empty():                      # T-362: keep the lines that finished loading in the background
		for path in _warming.keys():
			var st: int = ResourceLoader.load_threaded_get_status(String(path))
			if st == ResourceLoader.THREAD_LOAD_LOADED:
				_warming.erase(path)
				var s: AudioStream = ResourceLoader.load_threaded_get(String(path)) as AudioStream
				if s is AudioStreamOggVorbis:
					(s as AudioStreamOggVorbis).loop = false
				elif s is AudioStreamMP3:
					(s as AudioStreamMP3).loop = false
				if s != null:
					_cache[path] = s
			elif st != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				_warming.erase(path)
	var target: float = duck_db if speaking() else 0.0
	var rate: float = absf(duck_db) / (DUCK_ATTACK if target < _duck else DUCK_RELEASE)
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
