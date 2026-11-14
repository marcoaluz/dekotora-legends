class_name FinishSlam
extends RefCounted
## T-409: the finish sound TAM! TAM! TAM! (three deep hits, a short reverb on the last one; tools/synth_t409_sfx.py).
## Presentation only. It follows the clock of the finish camera cut (RaceCinema), not the simulation: the first hit
## lands when the side camera is abeam of the truck (the truck crosses the screen, RaceCinema.finish_abeam_s) and the
## last one when the cut ends. Plays at most ONCE per race (one instance per race scene; a rematch reloads the
## scene). Not played if the cut never reaches that moment (the result screen replaced it, or no finish cut at all, as
## on a timeout). Goes through AudioBus.play_sfx = the "SFX" bus: follows the effects volume of the Options and its
## mute, under the Master bus.

const SOUND: String = "finish_slam_t409"
const VOLUME_DB: float = -1.0
const HITS: int = 3
## Length of the file (s): it ends before the result screen opens (RaceScene3D.END_SCREEN_DELAY = 2.6 s after the line).
const LENGTH_S: float = 1.3

var fired: bool = false
var fired_at: float = -1.0          # cut time (s) of the frame it started (log / tests)
var quiet: bool = false             # tests: decide without playing


## Cut time (s) of the first hit: the truck crossing the screen.
static func start_s() -> float:
	return RaceCinema.finish_abeam_s()


## Seconds between the hits: the three fill the rest of the cut (the last hit on the cut's end).
static func hit_gap_s() -> float:
	return (RaceCinema.FINISH_CUT_S - start_s()) / float(HITS - 1)


## Call every frame AFTER the camera (RaceCinema.apply_cut). Returns true on the one frame the slam starts.
func update(cinema: RaceCinema) -> bool:
	if fired or cinema == null or cinema.cut_kind() != "finish":
		return false
	if cinema.cut_elapsed() + 0.0001 < start_s():
		return false
	fired = true
	fired_at = cinema.cut_elapsed()
	if not quiet:
		print("CHEGADA_T409 TAM TAM TAM: %.2f s no corte da chegada (tocou=%s)" % [fired_at, play()])
	return true


## Plays the slam on the SFX bus. False when the AudioBus or the file is missing (nothing plays, no warning).
static func play() -> bool:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var bus: Node = tree.root.get_node_or_null("AudioBus") if tree != null else null
	if bus == null or not RaceAudio.has_sound(SOUND):
		return false
	bus.play_sfx(SOUND, VOLUME_DB)
	return true
