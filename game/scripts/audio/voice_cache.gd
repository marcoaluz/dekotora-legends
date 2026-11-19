class_name VoiceCache
extends Node
## T-461: the voice lines read in the background and kept between scenes (a child of the AudioBus autoload, so the
## lines warmed by the loading screen are still there when the race, the dialogue or the result screen speaks).
## Reading a line from the disk the first time it is spoken froze the race for 130-150 ms (T-362); on the phone the
## read is slower. `warm(voices)` asks every line with audio of those voices to a background thread; `stream(path)`
## gives the line (already read = instant; still reading = waits for that one; never asked = reads it now, logged).
## Only the last MAX_VOICES voices stay in memory (each voice ~0,5 MB of compressed audio).
## Paths come from VoiceBank.audio_path (ResourceLoader.exists): never DirAccess on res:// (the APK has no .ogg).

const MAX_VOICES: int = 8

var sync_loads: int = 0                    # lines read on the spot (not warmed): tests and the log
var _streams: Dictionary = {}              # path -> AudioStream
var _warming: Dictionary = {}              # path -> true (asked to a thread)
var _voice_of: Dictionary = {}             # path -> voice id
var _order: Array[String] = []             # voices warmed, oldest first


## The cache of the running game (null in tests that run before the autoloads).
static func of() -> VoiceCache:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var bus: Node = tree.root.get_node_or_null("AudioBus") if tree != null else null
	return bus.get_node_or_null("VoiceCache") as VoiceCache if bus != null else null


## The stream of a voice line: through the cache when there is one, else a plain load. Null = no file.
static func fetch(path: String) -> AudioStream:
	if path == "":
		return null
	var c: VoiceCache = of()
	return c.stream(path) if c != null else prepared(load(path) as AudioStream)


## A voice line never loops (the import may have loop on).
static func prepared(s: AudioStream) -> AudioStream:
	if s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = false
	elif s is AudioStreamMP3:
		(s as AudioStreamMP3).loop = false
	elif s is AudioStreamWAV:
		(s as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_DISABLED
	return s


## Starts reading every line with audio of these voices (bank + own lines). Returns how many reads started.
func warm(voice_ids: Array[String]) -> int:
	var n: int = 0
	for vid in voice_ids:
		if vid == "" or VoiceBank.voice(vid) == null:
			continue
		_order.erase(vid)
		_order.append(vid)
		for lid in VoiceBank.spoken_ids(vid):
			var path: String = VoiceBank.audio_path(vid, lid)
			if path == "" or _streams.has(path) or _warming.has(path):
				continue
			_voice_of[path] = vid
			if ResourceLoader.load_threaded_request(path) == OK:
				_warming[path] = true
				n += 1
	_trim()
	set_process(not _warming.is_empty())
	return n


func has_ready(path: String) -> bool:
	return _streams.has(path)


func warming() -> int:
	return _warming.size()


func stream(path: String) -> AudioStream:
	if _streams.has(path):
		return _streams[path]
	var s: AudioStream = null
	if _warming.has(path):
		_warming.erase(path)
		s = ResourceLoader.load_threaded_get(path) as AudioStream     # usually done; else waits for this line only
	else:
		sync_loads += 1
		s = load(path) as AudioStream
		if VoiceLog.enabled():
			print("VOZ_T461 leitura_na_hora %s (nao estava pre-carregada)" % path)
	if s != null:
		_streams[path] = prepared(s)
	return s


func _process(_delta: float) -> void:
	for path in _warming.keys():
		var st: int = ResourceLoader.load_threaded_get_status(String(path))
		if st == ResourceLoader.THREAD_LOAD_LOADED:
			_warming.erase(path)
			var s: AudioStream = ResourceLoader.load_threaded_get(String(path)) as AudioStream
			if s != null:
				_streams[path] = prepared(s)
		elif st != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			if st == ResourceLoader.THREAD_LOAD_FAILED:
				ResourceLoader.load_threaded_get(String(path))
			_warming.erase(path)
			if VoiceLog.enabled():
				print("VOZ_T461 falhou_ao_ler %s" % path)
	if _warming.is_empty():
		set_process(false)


## Keeps only the newest MAX_VOICES voices in memory.
func _trim() -> void:
	while _order.size() > MAX_VOICES:
		var old: String = _order.pop_front()
		for path in _voice_of.keys():
			if String(_voice_of[path]) == old and not _warming.has(path):
				_streams.erase(path)
				_voice_of.erase(path)


func _exit_tree() -> void:
	for path in _warming.keys():                 # nothing left behind in the loader when the game closes
		ResourceLoader.load_threaded_get(String(path))
	_warming.clear()
	_streams.clear()
