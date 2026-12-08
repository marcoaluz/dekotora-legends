class_name RaceTutorialRun
extends RefCounted
## T-630: WHEN each line of the race part shows. Pure (no nodes): the race coach feeds it every frame with the time,
## whether the race is running and what the player's truck is doing (read-only copies of the simulation numbers), and
## draws whatever `current()` says. Nothing here ever writes to the simulation.
##  - the first line waits `delay_s` of racing after the GO (the controls hint of the countdown is gone by then);
##  - a line stays MIN_SHOW_S or the time its voice/text needs, whichever is longer; a tap ends it earlier;
##  - a line with `wait_event` comes when it happens ("draft": the player in the slipstream; "hit": the player hit
##    something) or, at the latest, `delay_s` after the previous one.

const MIN_SHOW_S: float = 6.0
const MAX_SHOW_S: float = 11.0
const EVENT_SETTLE_S: float = 1.0          # an event right after the previous line waits this long
const DRAFT_MIN: float = 0.3

var steps: Array[TutorialStepDef] = []
var auto_throttle: bool = false
var index: int = 0                         # next / current step
var showing: bool = false
var finished: bool = false
var skipped: bool = false
var shown_count: int = 0
var _wait: float = 0.0                     # racing seconds since the previous line ended (or the start)
var _show_t: float = 0.0
var _show_len: float = 0.0
var _event: bool = false
var _hits0: int = -1
var first_delay: float = -1.0              # captures: the first line shown waits this long instead (-1 = its delay_s)
var durations: Dictionary = {}             # line -> seconds (tests can fill it; else TutorialCatalog.duration)


func _init(steps_: Array[TutorialStepDef] = [], auto_: bool = false) -> void:
	steps = steps_
	auto_throttle = auto_
	finished = steps.is_empty()


## The step on the screen (null = none).
func current() -> TutorialStepDef:
	return steps[index] if showing and index < steps.size() else null


func current_line() -> String:
	var s: TutorialStepDef = current()
	return s.line_for(auto_throttle) if s != null else ""


## One frame. `racing` = after the GO and before the finish; `draft` = the player's slipstream 0..1; `hits` = how many
## times the player hit something so far (any growing counter). Returns "show", "hide", "done" or "".
func tick(dt: float, racing: bool, draft: float, hits: int) -> String:
	if finished:
		return ""
	if showing:
		_show_t += dt
		if _show_t >= _show_len:
			return _end_line()
		return ""
	if not racing:
		return ""
	var s: TutorialStepDef = steps[index]
	if _hits0 < 0:
		_hits0 = hits
	_wait += dt
	if s.wait_event == "draft" and draft >= DRAFT_MIN:
		_event = true
	elif s.wait_event == "hit" and hits > _hits0:
		_event = true
	var need: float = first_delay if first_delay >= 0.0 and shown_count == 0 else s.delay_s
	var ready: bool = _wait >= need or (_event and _wait >= EVENT_SETTLE_S)
	if not ready:
		return ""
	showing = true
	_show_t = 0.0
	_show_len = clampf(_duration(s.line_for(auto_throttle)), MIN_SHOW_S, MAX_SHOW_S)
	shown_count += 1
	return "show"


## The player tapped the box: this line ends now.
func next_line() -> String:
	return _end_line() if showing else ""


## SKIP (pause menu): the part ends; nothing more shows.
func skip_all() -> void:
	showing = false
	finished = true
	skipped = true


func _end_line() -> String:
	showing = false
	index += 1
	_wait = 0.0
	_event = false
	_hits0 = -1
	if index >= steps.size():
		finished = true
		return "done"
	return "hide"


func _duration(line: String) -> float:
	if durations.has(line):
		return float(durations[line])
	return TutorialCatalog.duration(line)
