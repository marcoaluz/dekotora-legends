class_name DramaticPause
extends RefCounted
## T-308 etapa 2 (A3): "pausa dramática" when the player passes the route rival / boss or makes a very close pass:
## a short freeze (FREEZE_S), slow motion (SLOW_S at SLOW_SCALE) and a smooth return (EASE_S), plus a camera punch
## and a white edge flash. Presentation ONLY:
##  - offline the race scene multiplies the frame time it feeds to the fixed-step accumulator by `time_scale()`: the
##    simulation still advances by whole 1/30 s ticks with the same commands, so every tick gives the same result as
##    without the pause (it only arrives later on the wall clock), like the T-219 hit-stop;
##  - online the simulation belongs to the server: `time_scale()` is always 1 and only the camera punch / flash play.
## Deterministic: the timeline depends only on the time since the trigger. COOLDOWN_S between two pauses.

const FREEZE_S: float = 0.2
const SLOW_S: float = 0.35
const SLOW_SCALE: float = 0.3
const EASE_S: float = 0.2
const COOLDOWN_S: float = 6.0
const PUNCH_FOV: float = 7.0              # degrees narrower at the peak

var online: bool = false
var enabled: bool = true
var t: float = -1.0                       # wall seconds since the trigger (-1 = idle)
var count: int = 0
var _since_last: float = 1e9


func total() -> float:
	return FREEZE_S + SLOW_S + EASE_S


func active() -> bool:
	return t >= 0.0 and t < total()


## Starts a pause (ignored while one runs or during the cooldown). Returns true if it started.
func trigger() -> bool:
	if not enabled or active() or _since_last < COOLDOWN_S:
		return false
	t = 0.0
	_since_last = 0.0
	count += 1
	return true


## Advances by the real frame time `delta`; returns the scale for the simulation time of this frame (offline).
func advance(delta: float) -> float:
	_since_last += delta
	if t < 0.0:
		return 1.0
	var s: float = scale_at(t)
	t += delta
	if t >= total():
		t = -1.0
	return 1.0 if online else s


## Time scale at `x` seconds after the trigger (pure).
static func scale_at(x: float) -> float:
	if x < 0.0:
		return 1.0
	if x < FREEZE_S:
		return 0.0
	if x < FREEZE_S + SLOW_S:
		return SLOW_SCALE
	if x < FREEZE_S + SLOW_S + EASE_S:
		var k: float = (x - FREEZE_S - SLOW_S) / EASE_S
		return lerpf(SLOW_SCALE, 1.0, k * k * (3.0 - 2.0 * k))
	return 1.0


## 0..1 strength of the camera punch / flash now (peak at the freeze, fading through the slow part).
func strength() -> float:
	if not active():
		return 0.0
	if t < FREEZE_S:
		return 1.0
	return clampf(1.0 - (t - FREEZE_S) / (SLOW_S + EASE_S), 0.0, 1.0)
