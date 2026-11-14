class_name ChromeSignature
extends RefCounted
## CHROME DYNASTY sonic signature (T-414): music/chrome_dynasty_signature.ogg, 14 s, stereo, instrumental, ElevenLabs.
## A READY resource for future use (intro, logo, trailer, unlocks). NOTHING plays it today and no existing music was
## replaced. To hear it in the game for a check: run the race with `-- --play-signature` (plays once at the start of the
## scene, on the SFX bus; nothing else changes).

const SOUND: String = "chrome_dynasty_signature"
const LENGTH_S: float = 14.05


static func available() -> bool:
	return ResourceLoader.exists("res://assets/audio/music/" + SOUND + ".ogg")


## Plays it once on the SFX bus (not on the Music bus: the music of the screen is left alone). False if missing.
static func play(volume_db: float = -3.0) -> bool:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var bus: Node = tree.root.get_node_or_null("AudioBus") if tree != null else null
	if bus == null or not available():
		return false
	bus.play_sfx(SOUND, volume_db)
	return true
