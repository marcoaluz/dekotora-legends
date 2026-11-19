extends Node
## AudioBus (autoload): barramentos (Music / SFX / Engine / UI / Ambient / Voice), carregamento de sons com loop,
## musica por tela com troca suave e efeitos pontuais. Volumes vem de Settings (Opcoes).
## Os arquivos ficam em game/assets/audio/ (gerados por tools/gen_audio.py, MP3).

const ROOT := "res://assets/audio/"
const FOLDERS: Array[String] = ["engines/", "sfx/truck/", "sfx/crash/", "sfx/ambient/", "sfx/ui/", "sfx/net/", "music/"]
## T-445: sound folders the race warms (`warm`). The menu asks for them after the race scene is read, so the race
## setup and the first second of the duel opening no longer share the CPU with ~100 sound loads.
const RACE_WARM: Array[String] = ["sfx/truck/", "sfx/crash/", "sfx/ui/", "sfx/ambient/", "sfx/net/"]
const LOOP_HINTS: Array[String] = ["_loop", "_idle", "_low", "_mid", "_high", "_whine", "_layer", "_rattle", "jake_brake", "engine_damaged"]
## T-404: files whose name STARTS with one of these always loop (el_<voice>_<on|off>_<rpm>.ogg: an OGG has no loop chunk).
const LOOP_PREFIXES: Array[String] = ["el_"]

var _streams: Dictionary = {}
var _warming: Dictionary = {}       # T-362: name -> path being loaded in the background (see `warm`)
var sync_loads: int = 0             # T-462: sounds read from the disk at the moment they were asked for (not warmed)
var last_sync: String = ""         # T-462: the last of them (tests / LOAD_T462 log)
var _music: AudioStreamPlayer
var _music_name: String = ""
var _sfx_pool: Array[AudioStreamPlayer] = []
var _ui_pool: Array[AudioStreamPlayer] = []
var _missing_warned: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_buses()
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	add_child(_music)
	for i in 10:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_sfx_pool.append(p)
	for i in 3:
		var u := AudioStreamPlayer.new()
		u.bus = "UI"
		add_child(u)
		_ui_pool.append(u)
	var vc := VoiceCache.new()                    # T-461: voice lines read in the background, kept between scenes
	vc.name = "VoiceCache"
	vc.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(vc)
	apply_settings()


func _setup_buses() -> void:
	for name in ["Music", "SFX", "Engine", "UI"]:
		if AudioServer.get_bus_index(name) < 0:
			AudioServer.add_bus()
			var idx: int = AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, name)
			AudioServer.set_bus_send(idx, "Master")
	# T-197: motor ouvido de dentro da cabine (abafado e grave); manda para Engine (segue o volume dos efeitos)
	if AudioServer.get_bus_index("EngineCab") < 0:
		AudioServer.add_bus()
		var cab: int = AudioServer.bus_count - 1
		AudioServer.set_bus_name(cab, "EngineCab")
		AudioServer.set_bus_send(cab, "Engine")
		var lp := AudioEffectLowPassFilter.new()
		lp.cutoff_hz = 900.0
		lp.resonance = 0.6
		AudioServer.add_bus_effect(cab, lp)
		var eq := AudioEffectEQ6.new()
		eq.set_band_gain_db(0, 5.0)              # 32 Hz: a cabine treme
		eq.set_band_gain_db(1, 4.0)              # 100 Hz
		AudioServer.add_bus_effect(cab, eq)
	# T-220: loops do motor no modo "mix": so medios/agudos (os graves vem do diesel procedural, EngineSynthVoice)
	if AudioServer.get_bus_index("EngineLoopsHP") < 0:
		AudioServer.add_bus()
		var hpi: int = AudioServer.bus_count - 1
		AudioServer.set_bus_name(hpi, "EngineLoopsHP")
		AudioServer.set_bus_send(hpi, "Engine")
		var hp := AudioEffectHighPassFilter.new()
		hp.cutoff_hz = EngineSoundMode.config().crossover_hz
		hp.resonance = 0.5
		AudioServer.add_bus_effect(hpi, hp)
	_setup_voice_buses()
	MixBuses.setup(AudioMixDef.current())          # T-463: Ambient, EQ on Engine/Ambient, limiter on Master


## T-276: falas dos rivais e do jogador. "Voice" (volume das Opcoes) <- "VoiceRadio" (rival longe: radio de faixa
## estreita) e "VoiceTunnel" (um pouco de eco). Music e Engine ganham um Amplify no fim: o "ducking" durante a fala.
func _setup_voice_buses() -> void:
	if AudioServer.get_bus_index("Voice") < 0:
		AudioServer.add_bus()
		var v: int = AudioServer.bus_count - 1
		AudioServer.set_bus_name(v, "Voice")
		AudioServer.set_bus_send(v, "Master")
	if AudioServer.get_bus_index("VoiceRadio") < 0:
		AudioServer.add_bus()
		var r: int = AudioServer.bus_count - 1
		AudioServer.set_bus_name(r, "VoiceRadio")
		AudioServer.set_bus_send(r, "Voice")
		var hp := AudioEffectHighPassFilter.new()
		hp.cutoff_hz = 420.0
		AudioServer.add_bus_effect(r, hp)
		var lp := AudioEffectLowPassFilter.new()
		lp.cutoff_hz = 2900.0
		lp.resonance = 0.8
		AudioServer.add_bus_effect(r, lp)
		var dist := AudioEffectDistortion.new()
		dist.mode = AudioEffectDistortion.MODE_OVERDRIVE
		dist.drive = 0.18
		dist.post_gain = -3.0
		AudioServer.add_bus_effect(r, dist)
	if AudioServer.get_bus_index("VoiceTunnel") < 0:
		AudioServer.add_bus()
		var t: int = AudioServer.bus_count - 1
		AudioServer.set_bus_name(t, "VoiceTunnel")
		AudioServer.set_bus_send(t, "Voice")
		var rv := AudioEffectReverb.new()
		rv.room_size = 0.55
		rv.damping = 0.6
		rv.wet = 0.18
		rv.dry = 0.9
		rv.predelay_msec = 35.0
		AudioServer.add_bus_effect(t, rv)
	for name in ["Music", "Engine"]:
		var idx: int = AudioServer.get_bus_index(name)
		if idx >= 0 and _duck_effect(idx) < 0:
			var amp := AudioEffectAmplify.new()
			amp.resource_name = "voice_duck"
			AudioServer.add_bus_effect(idx, amp)


func _duck_effect(bus: int) -> int:
	return MixBuses.tagged(bus, "voice_duck")


## T-276: abaixa motor e musica (dB <= 0) enquanto alguem fala. 0 = volta ao normal.
## T-463: never deeper than AudioMixDef.duck_max_db (-4 dB).
func set_duck(db: float) -> void:
	db = AudioMixDef.clamp_duck(db)
	for name in ["Music", "Engine"]:
		var idx: int = AudioServer.get_bus_index(name)
		var e: int = _duck_effect(idx) if idx >= 0 else -1
		if e >= 0:
			(AudioServer.get_bus_effect(idx, e) as AudioEffectAmplify).volume_db = db


func apply_settings() -> void:
	var s: Node = get_node_or_null("/root/Settings")
	if s == null:
		return
	_set_bus("Music", float(s.music_volume))
	_set_bus("SFX", float(s.sfx_volume))
	_set_bus("Engine", float(s.engine_volume))                # T-463: own slider
	_set_bus("UI", float(s.sfx_volume))
	_set_bus("Voice", float(s.voice_volume), AudioMixDef.current().voice_trim_db)   # T-276; T-463: + trim (clear over the music)


func _set_bus(name: String, linear: float, trim_db: float = 0.0) -> void:
	var idx: int = AudioServer.get_bus_index(name)
	if idx >= 0:
		AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(linear, 0.0001)) + trim_db)
		AudioServer.set_bus_mute(idx, linear <= 0.001)


## Carrega um som pelo nome (sem extensao) em qualquer pasta de audio. Loops sao ligados pelo nome.
## T-362: loads every sound of these folders (under ROOT) in the background. The race calls it while it is being
## set up, so the first gear change / hit / horn does not read the disk in the middle of a frame (measured: a
## 130-150 ms freeze for each sound played for the first time). Returns how many loads were started.
func warm(folders: Array[String]) -> int:
	var n: int = 0
	for folder in folders:
		for f in DirAccess.get_files_at(ROOT + folder):
			var file: String = f.trim_suffix(".import").trim_suffix(".remap")
			if not file.get_extension() in ["mp3", "ogg", "wav"]:
				continue
			var name: String = file.get_basename()
			if _streams.has(name) or _warming.has(name):
				continue
			var path: String = ROOT + folder + file
			if ResourceLoader.exists(path) and ResourceLoader.load_threaded_request(path) == OK:
				_warming[name] = path
				n += 1
	set_process(n > 0 or not _warming.is_empty())
	return n


## T-362: closing the game with loads still running: wait for them (nothing is left behind in the loader).
func _exit_tree() -> void:
	for name in _warming.keys():
		ResourceLoader.load_threaded_get(String(_warming[name]))
	_warming.clear()


## T-362: keeps the sounds that finished loading in the background (so nothing is left pending when the game closes).
func _process(_delta: float) -> void:
	if _warming.is_empty():
		set_process(false)
		return
	for name in _warming.keys():
		var st: int = ResourceLoader.load_threaded_get_status(String(_warming[name]))
		if st == ResourceLoader.THREAD_LOAD_LOADED:
			stream(name)
		elif st != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			_warming.erase(name)


func stream(name: String) -> AudioStream:
	if _streams.has(name):
		return _streams[name]
	var found: AudioStream = null
	if _warming.has(name):                          # T-362: asked for in the background by `warm`
		found = ResourceLoader.load_threaded_get(String(_warming[name])) as AudioStream
		_warming.erase(name)
	for folder in FOLDERS:
		if found != null:
			break
		for ext in [".mp3", ".ogg", ".wav"]:
			var path: String = ROOT + folder + name + ext
			if ResourceLoader.exists(path):
				found = load(path) as AudioStream
				sync_loads += 1                     # T-462: counted (the race must not get here after its build)
				last_sync = path
				break
		if found != null:
			break
	if found == null:
		if not _missing_warned.has(name):
			_missing_warned[name] = true
			push_warning("AudioBus: som nao encontrado: " + name)
	else:
		var looping: bool = name.begins_with("music_") or _is_music(name)
		for h in LOOP_HINTS:
			if name.contains(h):
				looping = true
		for pre in LOOP_PREFIXES:
			if name.begins_with(pre):
				looping = true
		if found is AudioStreamMP3:
			(found as AudioStreamMP3).loop = looping
		elif found is AudioStreamOggVorbis:
			(found as AudioStreamOggVorbis).loop = looping
		elif found is AudioStreamWAV and looping and (found as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_DISABLED:
			var w: AudioStreamWAV = found as AudioStreamWAV           # T-197: .wav sem loop no arquivo
			w.loop_mode = AudioStreamWAV.LOOP_FORWARD
			w.loop_begin = 0
			w.loop_end = int(round(w.get_length() * float(w.mix_rate)))
	_streams[name] = found
	return found


func _is_music(name: String) -> bool:
	return ResourceLoader.exists(ROOT + "music/" + name + ".mp3") and not name.begins_with("results_")


func play_sfx(name: String, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	var s: AudioStream = stream(name)
	if s == null:
		return
	for p in _sfx_pool:
		if not p.playing:
			p.stream = s
			p.volume_db = volume_db
			p.pitch_scale = pitch
			p.play()
			return
	_sfx_pool[0].stream = s       # sem player livre: reaproveita o primeiro
	_sfx_pool[0].volume_db = volume_db
	_sfx_pool[0].pitch_scale = pitch
	_sfx_pool[0].play()


func play_ui(name: String) -> void:
	var s: AudioStream = stream(name)
	if s == null:
		return
	for p in _ui_pool:
		if not p.playing:
			p.stream = s
			p.play()
			return


## T-444: the music player and the name of the music asked for last (ChromeSignature chains the menu music after it).
func music_player() -> AudioStreamPlayer:
	return _music


func music_name() -> String:
	return _music_name


## Musica de fundo com troca suave. `name` = arquivo em music/ (sem extensao). Devolve o Tween da troca (null se nada muda).
func play_music(name: String, fade: float = 0.8) -> Tween:
	if name == _music_name and _music.playing:
		return null
	_music_name = name
	var s: AudioStream = stream(name)
	if s == null:
		return null
	var tw := create_tween()
	if _music.playing:
		tw.tween_property(_music, "volume_db", -40.0, fade * 0.5)
	tw.tween_callback(func() -> void:
		_music.stream = s
		_music.volume_db = -40.0
		_music.play())
	tw.tween_property(_music, "volume_db", music_db(name), fade)
	return tw


## T-463: level of a music track in its player: AudioMixDef.music_player_db + the track gain (MusicGainDef).
static func music_db(name: String) -> float:
	return AudioMixDef.current().music_player_db + MusicGainDef.gain_db(name)


func stop_music(fade: float = 0.6) -> void:
	_music_name = ""
	if not _music.playing:
		return
	var tw := create_tween()
	tw.tween_property(_music, "volume_db", -40.0, fade)
	tw.tween_callback(_music.stop)


## Jingle curto (vitoria/derrota): para a musica e toca uma vez.
func play_jingle(name: String) -> void:
	stop_music(0.3)
	play_sfx(name, AudioMixDef.current().jingle_db + MusicGainDef.gain_db(name))     # T-463: was -2 dB
