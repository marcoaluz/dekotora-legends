class_name ResultCeremony
extends RefCounted
## T-308 etapa 1 / T-310: timeline of the result screen, in the Marco's order: (1) the race stays visible behind,
## (2) the panel slides in, (3) the title and the position land with a small impact, (4) the grade seal scales in
## (taiko), (5) the numbers appear one after the other while the yen and the Fame count up (coin ticks), (6) the
## condition bars fill, (7) the damaged parts flash one by one, (8) the NEW RECORD banner and the CONTINUE glint.
## Pure: `step(dt)` advances the clock and returns the events of the interval (the screen plays the sounds);
## `skip()` jumps to the end without sounds. Same input = same timeline (`--result-at=S` freezes it).
## T-328 (kit look): the result seal drops in with the title (seal()), the panel numbers count while they appear
## (count_k(i)), the ink stamp PAGO / NAO PAGO hits the receipt right after the payment ("hanko" event) and the neon
## CONTINUE switches on near the end (neon()). The order and the ~3 s length stay the same.

const PANEL_S: float = 0.5                  # T-328: 0.3 -> 0.5 (the plate falls and swings)
const TITLE_AT: float = 0.2
const TITLE_S: float = 0.3
const STAMP_AT: float = 0.45
const STAMP_S: float = 0.22
const ROWS_AT: float = 0.65
const ROW_STEP: float = 0.05
const ROW_S: float = 0.18
const FAME_AT: float = 0.9
const FAME_S: float = 0.6
const PAY_AT: float = 0.85
const PAY_S: float = 1.0
const BARS_AT: float = 1.1
const BARS_S: float = 0.8
const DAMAGE_AT: float = 1.95
const DAMAGE_STEP: float = 0.12
const DAMAGE_S: float = 0.35
const HIGHLIGHT_GAP: float = 0.15
const HIGHLIGHT_S: float = 0.35
const END_GAP: float = 0.25
const COIN_EVERY: float = 0.075             # one coin tick every 75 ms while the yen counts
const SEAL_S: float = 0.55                  # T-328: result seal (medal turns and lands, ribbon unfurls)
const COUNT_S: float = 0.6                  # T-328: a panel number counts up in this time after its row appears
const HANKO_GAP: float = 0.05               # T-328: stamp after the payment stops counting
const HANKO_NO_PAY: float = 0.35            # T-328: no payment = stamp after the receipt is printed (from PAY_AT)
const HANKO_S: float = 0.22
const NEON_S: float = 0.5                   # T-328: the neon CONTINUE switching on (ends at the end of the ceremony)

var t: float = 0.0
var pay: int = 0
var fame: int = 0
var rows: int = 0
var damages: int = 0
var has_highlight: bool = false
var pay_s: float = 0.0
var fame_s: float = 0.0
var highlight_at: float = -1.0
var end_at: float = 0.0
var skipped: bool = false
var hanko_at: float = 0.0
var _next_coin: float = 0.0


func _init(pay_: int = 0, fame_: int = 0, highlight: bool = false, rows_: int = 10, damages_: int = 0) -> void:
	pay = maxi(pay_, 0)
	fame = maxi(fame_, 0)
	rows = maxi(rows_, 0)
	damages = maxi(damages_, 0)
	has_highlight = highlight
	pay_s = PAY_S if pay > 0 else 0.0
	fame_s = FAME_S if fame > 0 else 0.0
	var last: float = maxf(maxf(PAY_AT + pay_s, BARS_AT + BARS_S), ROWS_AT + ROW_STEP * rows + ROW_S)
	last = maxf(last, FAME_AT + fame_s)
	if damages > 0:
		last = maxf(last, DAMAGE_AT + DAMAGE_STEP * (damages - 1) + DAMAGE_S)
	if has_highlight:
		highlight_at = last + HIGHLIGHT_GAP
		last = highlight_at + HIGHLIGHT_S
	end_at = last + END_GAP
	_next_coin = PAY_AT
	hanko_at = PAY_AT + pay_s + HANKO_GAP if pay > 0 else PAY_AT + HANKO_NO_PAY


static func from_result(res: Dictionary, rows_: int = 10, damages_: int = -1) -> ResultCeremony:
	var dmg: int = damages_
	if dmg < 0:
		dmg = (res.get("parts", []) as Array).filter(func(p: Dictionary) -> bool: return String(p.get("state", "ok")) != "ok").size()
	return ResultCeremony.new(int(res.get("pay", 0)), int(res.get("fame", 0)),
			not (res.get("highlights", []) as Array).is_empty(), rows_, mini(dmg, ResultCards.MAX_DAMAGES))


func done() -> bool:
	return t >= end_at


## Advances the clock; returns the events in (t_old, t_new]: "title", "stamp", "coin", "fame_done", "pay_done",
## "hanko" (T-328, the ink stamp), "damage" (once per damaged part), "highlight", "done".
func step(dt: float) -> Array[String]:
	var evs: Array[String] = []
	if done():
		return evs
	var t0: float = t
	t = minf(t + maxf(dt, 0.0), end_at)
	if _crossed(t0, TITLE_AT):
		evs.append("title")
	if _crossed(t0, STAMP_AT):
		evs.append("stamp")
	if pay_s > 0.0:
		while _next_coin <= t and _next_coin < PAY_AT + pay_s:     # _next_coin is always past the previous t
			evs.append("coin")
			_next_coin += COIN_EVERY
	if fame_s > 0.0 and _crossed(t0, FAME_AT + fame_s):
		evs.append("fame_done")
	if pay_s > 0.0 and _crossed(t0, PAY_AT + pay_s):
		evs.append("pay_done")
	if _crossed(t0, hanko_at):
		evs.append("hanko")
	for i in damages:
		if _crossed(t0, DAMAGE_AT + DAMAGE_STEP * i):
			evs.append("damage")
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
	_next_coin = PAY_AT + pay_s


static func _k(now: float, at: float, dur: float) -> float:
	if now <= at:
		return 0.0
	return 1.0 if dur <= 0.0 else clampf((now - at) / dur, 0.0, 1.0)


func panel() -> float:
	return _k(t, 0.0, PANEL_S)


func title() -> float:
	return _k(t, TITLE_AT, TITLE_S)


## Grade seal: 0 = not shown yet, 1 = landed.
func stamp() -> float:
	return _k(t, STAMP_AT, STAMP_S)


## Row `i` of the numbers (0..rows-1): 0 hidden .. 1 shown.
func row(i: int) -> float:
	return _k(t, ROWS_AT + ROW_STEP * i, ROW_S)


## Condition bars: 0..1 of the fill.
func bars() -> float:
	var k: float = _k(t, BARS_AT, BARS_S)
	return 1.0 - pow(1.0 - k, 2.0)


## Damaged part `i`: 0 hidden .. 1 shown; flash() = the short highlight right after it appears.
func damage(i: int) -> float:
	return _k(t, DAMAGE_AT + DAMAGE_STEP * i, DAMAGE_S)


func damage_flash(i: int) -> float:
	var k: float = damage(i)
	return 0.0 if k <= 0.0 or k >= 1.0 else sin(k * PI)


## Shown values (ease-out: fast at first, slowing down at the end, like a slot counter).
func pay_shown() -> int:
	return _count(pay, PAY_AT, pay_s)


func fame_shown() -> int:
	return _count(fame, FAME_AT, fame_s)


func _count(target: int, at: float, dur: float) -> int:
	if dur <= 0.0 or t >= at + dur:
		return target
	if t <= at:
		return 0
	var k: float = (t - at) / dur
	return roundi(float(target) * (1.0 - pow(1.0 - k, 3.0)))


## 0..1 of the count (pitch of the coin ticks rises with it).
func pay_progress() -> float:
	return 1.0 if pay_s <= 0.0 else clampf((t - PAY_AT) / pay_s, 0.0, 1.0)


func highlight() -> float:
	if highlight_at < 0.0 or t < highlight_at:
		return 0.0
	return clampf((t - highlight_at) / HIGHLIGHT_S, 0.0, 1.0)


## Seconds since the banner appeared (drives the repeating shine), -1 = not yet.
func since_highlight() -> float:
	return t - highlight_at if highlight_at >= 0.0 and t >= highlight_at else -1.0


## Seconds of the CONTINUE glint (starts a little before the end), -1 = not yet.
func button_glint() -> float:
	var at: float = end_at - END_GAP
	return t - at if t >= at else -1.0


## T-328: result seal, 0 = not shown .. 1 = landed with the ribbon open (ResultSeal.set_k).
func seal() -> float:
	return _k(t, TITLE_AT, SEAL_S)


## T-328: counting progress of the panel number in row `i` (CountUpLabel.set_k).
func count_k(i: int) -> float:
	return _k(t, ROWS_AT + ROW_STEP * i, COUNT_S)


## T-328: the ink stamp on the receipt (Hanko.set_stamp).
func hanko() -> float:
	return _k(t, hanko_at, HANKO_S)


## T-328: switch-on curve of the neon CONTINUE (NeonButton.flicker of it): 1 at the end of the ceremony.
func neon() -> float:
	return _k(t, end_at - NEON_S, NEON_S)
