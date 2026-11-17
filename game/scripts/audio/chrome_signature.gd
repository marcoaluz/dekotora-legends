class_name ChromeSignature
extends RefCounted
## CHROME DYNASTY sonic signature (T-414/T-421): music/chrome_dynasty_signature.ogg = Marco's choice
## `docs/audio_t414/08_assinatura_B_atmosfera_e_entrada.wav` (14 s, stereo, instrumental, ElevenLabs).
## T-444: it is the OPENING of the game: the first time the main menu opens in a session it plays once on the Music bus
## (music volume of the Options) and, when it ends, the menu music comes in (`play_opening`). Coming back to the menu
## later in the same session goes straight to the menu music. `-- --no-signature` skips it (debug).
## To hear it again during a race for a check: `-- --play-signature` (race scene, SFX bus).

const SOUND: String = "chrome_dynasty_signature"
const LENGTH_S: float = 14.05
## Short fade-in: the file already opens with 3 s of low atmosphere (the 0.8 s of the other screens would eat it).
const OPENING_FADE_S: float = 0.1

static var _opening_done: bool = false


static func available() -> bool:
	return ResourceLoader.exists("res://assets/audio/music/" + SOUND + ".ogg")


## True while the opening has not played yet in this session (and it is not switched off by `--no-signature`).
static func opening_pending() -> bool:
	return not _opening_done and not "--no-signature" in OS.get_cmdline_user_args()


## Tests only: back to "game just opened".
static func reset_opening() -> void:
	_opening_done = false


## T-444: the opening of the game. Plays the signature once as music and chains `next_music` when it ends.
## False (nothing done) if it already played in this session, is switched off, or is missing: then the caller starts
## its own music as before.
static func play_opening(next_music: String) -> bool:
	if not opening_pending():
		return false
	var bus: Node = _bus()
	if bus == null or not available():
		return false
	_opening_done = true
	bus.play_music(SOUND, OPENING_FADE_S)
	var player: AudioStreamPlayer = bus.music_player()
	player.finished.connect(func() -> void:
		if bus.music_name() == SOUND:          # the player left the menu meanwhile: that screen's music stays
			bus.play_music(next_music), CONNECT_ONE_SHOT)
	return true


## Plays it once on the SFX bus (not on the Music bus: the music of the screen is left alone). False if missing.
static func play(volume_db: float = -3.0) -> bool:
	var bus: Node = _bus()
	if bus == null or not available():
		return false
	bus.play_sfx(SOUND, volume_db)
	return true


static func _bus() -> Node:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	return tree.root.get_node_or_null("AudioBus") if tree != null else null
