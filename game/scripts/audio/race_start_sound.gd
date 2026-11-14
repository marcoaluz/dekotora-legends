class_name RaceStartSound
extends RefCounted
## CHROME RACE START (T-414): the start sound (race_start.wav, ElevenLabs diesel swell + metallic clang; see
## docs/audio_t414/README.md). A 3 s build-up of heavy engines with rising pressure whose metallic hit (HIT_S into the
## file) is laid on the green light: it starts HIT_S seconds before the countdown reaches zero ("VAI" / countdown_go,
## the real start of the race, RaceScene3D._countdown) and the roar of the launch rides over the first seconds of racing.
## Presentation only. Plays once per race scene (a rematch reloads the scene; reset() also re-arms it), through
## AudioBus.play_sfx = the "SFX" bus (Effects volume and mute of the Options, under Master). The countdown beeps and the
## "go" beep (RaceAudio) are not touched. Not played when there is no countdown (debug --start=, demos) or when the
## countdown is already past HIT_S on the first frame seen (a client joining late online).

const SOUND: String = "race_start"
const VOLUME_DB: float = -1.0
## Seconds into the file where the clang lands (tools/audio_t414_build.py: the peak of the swell).
const HIT_S: float = 1.01
## Length of the file (s).
const LENGTH_S: float = 3.0

var fired: bool = false
var fired_at: float = -1.0          # countdown value (s) of the frame it started (log / tests)
var quiet: bool = false             # tests: decide without playing
var _prev: float = -1.0


func reset() -> void:
	fired = false
	fired_at = -1.0
	_prev = -1.0


## Call every frame with the race countdown (s left to the green light). True on the one frame the sound starts.
func update(countdown: float) -> bool:
	var before: float = _prev
	_prev = countdown
	if fired or before <= HIT_S or countdown > HIT_S or countdown <= 0.0:
		return false
	fired = true
	fired_at = countdown
	if not quiet:
		print("LARGADA_T414 race_start: contagem em %.2f s (tocou=%s)" % [countdown, play()])
	return true


## Plays the sound on the SFX bus. False when the AudioBus or the file is missing (nothing plays, no warning).
static func play() -> bool:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var bus: Node = tree.root.get_node_or_null("AudioBus") if tree != null else null
	if bus == null or not RaceAudio.has_sound(SOUND):
		return false
	bus.play_sfx(SOUND, VOLUME_DB)
	return true
