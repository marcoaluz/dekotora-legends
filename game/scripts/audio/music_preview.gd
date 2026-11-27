class_name MusicPreview
extends Node
## T-513: a SHORT PREVIEW of a music track (the freight sheet's play key: 10 s of the route's music). While it plays the
## background music of the screen (AudioBus music player) goes down and comes back when the preview ends, is stopped
## or the screen closes. One preview at a time per screen; pressing the same key again stops it. The level of the track
## is the game's (AudioMixDef.music_player_db + MusicGainDef, -14 LUFS like the race). Without a window (tests,
## headless) nothing is played: only the state changes (no leaked players at exit).

signal changed(id: String)                  # "" = stopped

const SECONDS: float = 10.0
const FADE_IN_S: float = 0.25
const FADE_OUT_S: float = 0.8
const DUCK_DB: float = -30.0                 # the background music under the preview
const START_FRACTION: float = 0.3            # where the preview starts (a fraction of the track: past the intro)

var playing_id: String = ""
var player: AudioStreamPlayer
var _left: float = 0.0
var _db: float = 0.0
var _bg: AudioStreamPlayer
var _bg_db: float = 0.0
var _fading: bool = false


func _ready() -> void:
	player = AudioStreamPlayer.new()
	player.bus = "Music"
	add_child(player)


static func audible() -> bool:
	return DisplayServer.get_name() != "headless"


## Plays `seconds` of `stream` (from START_FRACTION of it); the same `id` again = stop. Returns true if it started.
func toggle(id: String, stream: AudioStream, seconds: float = SECONDS) -> bool:
	if id == playing_id:
		stop()
		return false
	return play(id, stream, seconds)


func play(id: String, stream: AudioStream, seconds: float = SECONDS) -> bool:
	stop(true)
	if stream == null or player == null:
		return false
	playing_id = id
	_left = seconds
	_fading = false
	_db = AudioMixDef.current().music_player_db + MusicGainDef.gain_of_stream(stream)
	if audible():
		_duck_background(true)
		player.stream = stream
		player.volume_db = -40.0
		player.play(maxf(stream.get_length() * START_FRACTION, 0.0))
		player.create_tween().tween_property(player, "volume_db", _db, FADE_IN_S)
	changed.emit(id)
	return true


## Stops (with a short fade unless `now`) and brings the background music back.
func stop(now: bool = false) -> void:
	if playing_id == "":
		return
	playing_id = ""
	_left = 0.0
	if player != null and player.playing:
		if now or not is_inside_tree():
			player.stop()
		else:
			var tw: Tween = player.create_tween()
			tw.tween_property(player, "volume_db", -40.0, FADE_OUT_S * 0.5)
			tw.tween_callback(player.stop)
	_duck_background(false)
	changed.emit("")


func _process(dt: float) -> void:
	if playing_id == "":
		return
	_left -= dt
	if not _fading and _left <= FADE_OUT_S and audible() and player.playing:
		_fading = true
		player.create_tween().tween_property(player, "volume_db", -40.0, maxf(_left, 0.05))
	if _left <= 0.0:
		stop(true)


func _exit_tree() -> void:
	stop(true)


func _duck_background(down: bool) -> void:
	var bus: Node = (Engine.get_main_loop() as SceneTree).root.get_node_or_null("AudioBus")
	if bus == null or not bus.has_method("music_player"):
		return
	var bg: AudioStreamPlayer = bus.music_player()
	if bg == null:
		return
	if down:
		if _bg == null:
			_bg = bg
			_bg_db = bg.volume_db
		bg.create_tween().tween_property(bg, "volume_db", _bg_db + DUCK_DB, FADE_IN_S)
	elif _bg != null:
		if is_instance_valid(_bg):
			if _bg.is_inside_tree():
				_bg.create_tween().tween_property(_bg, "volume_db", _bg_db, FADE_OUT_S)
			else:
				_bg.volume_db = _bg_db
		_bg = null
