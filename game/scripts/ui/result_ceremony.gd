class_name ResultCeremony
extends RefCounted
## T-308 (B1): timeline of the result "ceremony": the panel fades in, the yen counts up (coin ticks), then the Fame,
## the grade plate stamps down (taiko) and the NEW RECORD banner shines (sparkle). Pure: `step(dt)` advances the clock
## and returns the events of the interval (the screen plays the sounds); `skip()` jumps to the end without sounds.
## Same input = same timeline (screenshots with `--result-at=S` freeze it at S seconds).

const FADE_S: float = 0.3
const PAY_AT: float = 0.35
const PAY_S: float = 1.3
const FAME_GAP: float = 0.1
const FAME_S: float = 0.7
const STAMP_GAP: float = 0.15
const STAMP_S: float = 0.22                 # plate falling + overshoot
const LOSS_STAMP_AT: float = 0.6
const HIGHLIGHT_GAP: float = 0.45
const HIGHLIGHT_S: float = 0.35
const END_GAP: float = 0.3
const COIN_EVERY: float = 0.075             # one coin tick every 75 ms while the yen counts

var t: float = 0.0
var pay: int = 0
var fame: int = 0
var has_highlight: bool = false
var pay_at: float = PAY_AT
var pay_s: float = 0.0
var fame_at: float = 0.0
var fame_s: float = 0.0
var stamp_at: float = 0.0
var highlight_at: float = -1.0
var end_at: float = 0.0
var skipped: bool = false
var _next_coin: float = 0.0


func _init(pay_: int = 0, fame_: int = 0, highlight: bool = false) -> void:
	pay = maxi(pay_, 0)
	fame = maxi(fame_, 0)
	has_highlight = highlight
	pay_s = PAY_S if pay > 0 else 0.0
	fame_at = pay_at + pay_s + (FAME_GAP if pay > 0 else 0.0)
	fame_s = FAME_S if fame > 0 else 0.0
	if pay <= 0 and fame <= 0:
		stamp_at = LOSS_STAMP_AT
	else:
		stamp_at = fame_at + fame_s + STAMP_GAP
	var last: float = stamp_at + STAMP_S
	if has_highlight:
		highlight_at = stamp_at + HIGHLIGHT_GAP
		last = highlight_at + HIGHLIGHT_S
	end_at = last + END_GAP
	_next_coin = pay_at


static func from_result(res: Dictionary) -> ResultCeremony:
	return ResultCeremony.new(int(res.get("pay", 0)), int(res.get("fame", 0)), not (res.get("highlights", []) as Array).is_empty())


func done() -> bool:
	return t >= end_at


## Advances the clock; returns the events in (t_old, t_new]: "coin", "pay_done", "fame_done", "stamp", "highlight", "done".
func step(dt: float) -> Array[String]:
	var evs: Array[String] = []
	if done():
		return evs
	var t0: float = t
	t = minf(t + maxf(dt, 0.0), end_at)
	if pay_s > 0.0:
		while _next_coin <= t and _next_coin < pay_at + pay_s:     # _next_coin is always past the previous t
			evs.append("coin")
			_next_coin += COIN_EVERY
		if _crossed(t0, pay_at + pay_s):
			evs.append("pay_done")
	if fame_s > 0.0 and _crossed(t0, fame_at + fame_s):
		evs.append("fame_done")
	if _crossed(t0, stamp_at):
		evs.append("stamp")
	if highlight_at >= 0.0 and _crossed(t0, highlight_at):
		evs.append("highlight")
	if _crossed(t0, end_at):
		evs.append("done")
	return evs


func _crossed(t0: float, at: float) -> bool:
	return t0 < at and t >= at


## Jumps to the end (tap/key). No sound events.
func skip() -> void:
	skipped = true
	t = end_at
	_next_coin = pay_at + pay_s


## Shown values (ease-out: fast at first, slowing down at the end, like a slot counter).
func pay_shown() -> int:
	return _count(pay, pay_at, pay_s)


func fame_shown() -> int:
	return _count(fame, fame_at, fame_s)


func _count(target: int, at: float, dur: float) -> int:
	if dur <= 0.0 or t >= at + dur:
		return target
	if t <= at:
		return 0
	var k: float = (t - at) / dur
	return roundi(float(target) * (1.0 - pow(1.0 - k, 3.0)))


## 0..1 of the count (pitch of the coin ticks rises with it).
func pay_progress() -> float:
	return 1.0 if pay_s <= 0.0 else clampf((t - pay_at) / pay_s, 0.0, 1.0)


func fade() -> float:
	return clampf(t / FADE_S, 0.0, 1.0)


## Plate: 0 = not shown yet, 1 = landed.
func stamp() -> float:
	return clampf((t - stamp_at) / STAMP_S, 0.0, 1.0) if t >= stamp_at else 0.0


func highlight() -> float:
	if highlight_at < 0.0 or t < highlight_at:
		return 0.0
	return clampf((t - highlight_at) / HIGHLIGHT_S, 0.0, 1.0)


## Seconds since the banner appeared (drives the repeating shine), -1 = not yet.
func since_highlight() -> float:
	return t - highlight_at if highlight_at >= 0.0 and t >= highlight_at else -1.0
