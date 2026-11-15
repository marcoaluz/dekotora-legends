class_name FinishSlam
extends RefCounted
## CHROME RACE FINISH (T-414): the finish sound (race_finish.wav, ElevenLabs pass-by + low thump + chrome clang; see
## docs/audio_t414/README.md). Replaces the T-409 TAM! TAM! TAM! (finish_slam_t409.wav stays in the project, unused).
## Presentation only. It starts on the frame the player's truck crosses the finish line (the "finish" event starts the
## side camera cut, RaceCinema.start_cut), so the pass-by whoosh rides the truck leaving the line and the low impact
## (HIT_S into the file) lands when the side camera is abeam of the truck (RaceCinema.finish_abeam_s: the truck crosses
## the screen). Plays at most ONCE per race (one instance per race scene; a rematch reloads the scene). Not played if
## the player never crosses the line (timeout) or the result screen took the camera first. Same sound for a win and a
## loss. It goes through AudioBus.play_sfx = the "SFX" bus (Effects volume of the Options and its mute, under Master) and
## the AudioBus is an autoload, so the sound keeps playing through the change to the result screen / scene.

const SOUND: String = "race_finish"
const VOLUME_DB: float = -1.0
## Seconds into the file where the low impact + chrome clang attack starts (measured on 05_chegada_B: the 10 ms low-band RMS
## jumps from -22 dB at 1.24 s to -9.7 dB at 1.26 s; the peak is 1.32 s). RaceCinema.finish_abeam_s() is 1.267 s: 7 ms apart.
const HIT_S: float = 1.26
## Length of the file (s).
const LENGTH_S: float = 3.0

var fired: bool = false
var fired_at: float = -1.0          # cut time (s) of the frame it started (log / tests)
var quiet: bool = false             # tests: decide without playing


## Cut time (s) at which the sound starts: the line itself (the cut starts on the finish event).
static func start_s() -> float:
	return 0.0


## Cut time (s) of the impact inside the file: the camera abeam of the truck.
static func hit_cut_s() -> float:
	return start_s() + HIT_S


## Call every frame AFTER the camera (RaceCinema.apply_cut). Returns true on the one frame the sound starts.
func update(cinema: RaceCinema) -> bool:
	if fired or cinema == null or cinema.cut_kind() != "finish":
		return false
	if cinema.cut_elapsed() + 0.0001 < start_s():
		return false
	fired = true
	fired_at = cinema.cut_elapsed()
	if not quiet:
		print("CHEGADA_T414 race_finish: %.2f s no corte da chegada (tocou=%s)" % [fired_at, play()])
	return true


## Plays the sound on the SFX bus. False when the AudioBus or the file is missing (nothing plays, no warning).
static func play() -> bool:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var bus: Node = tree.root.get_node_or_null("AudioBus") if tree != null else null
	if bus == null or not RaceAudio.has_sound(SOUND):
		return false
	bus.play_sfx(SOUND, VOLUME_DB)
	return true
