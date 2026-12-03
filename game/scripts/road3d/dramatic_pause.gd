class_name DramaticPause
extends RefCounted
## T-308 etapa 2 (A3): the "pausa dramática" when the player passes the route rival / boss or makes a very close pass.
## T-594 (Marco: "retira o delay de quando faz ultrapassagem"): it no longer freezes nor slows the race. Before, the
## race scene held the fixed-step ticks for 0.2 s and ran at 0.3x for 0.35 s more (0.53 s of race lost on the wall
## clock at every pass of the boss). Now only the camera punch and the white edge flash remain: they start on the same
## frame as the overtake and never touch the time, offline or online. Presentation ONLY (the simulation never sees it).
## Deterministic: the timeline depends only on the time since the trigger. COOLDOWN_S between two punches.

const HOLD_S: float = 0.12                # full strength right after the pass
const FADE_S: float = 0.45                # then it fades out
const COOLDOWN_S: float = 6.0
const PUNCH_FOV: float = 7.0              # degrees narrower at the peak

var online: bool = false
var enabled: bool = true
var t: float = -1.0                       # wall seconds since the trigger (-1 = idle)
var count: int = 0
var _since_last: float = 1e9


func total() -> float:
	return HOLD_S + FADE_S


func active() -> bool:
	return t >= 0.0 and t < total()


## Starts a punch (ignored while one runs or during the cooldown). Returns true if it started.
func trigger() -> bool:
	if not enabled or active() or _since_last < COOLDOWN_S:
		return false
	t = 0.0
	_since_last = 0.0
	count += 1
	return true


## Advances by the real frame time `delta` (camera punch / flash only: the race time is never scaled).
func advance(delta: float) -> void:
	_since_last += delta
	if t < 0.0:
		return
	t += delta
	if t >= total():
		t = -1.0


## 0..1 strength of the camera punch / flash now (peak right after the pass, then fading).
func strength() -> float:
	if not active():
		return 0.0
	if t < HOLD_S:
		return 1.0
	return clampf(1.0 - (t - HOLD_S) / FADE_S, 0.0, 1.0)
