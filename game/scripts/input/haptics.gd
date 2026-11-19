class_name Haptics
extends RefCounted
## T-219/T-464: phone vibration in one place. Respects Options > Controls > "Phone vibration" (Settings.haptics)
## and the TruckFeel strength. On PC Input.vibrate_handheld does nothing.
##
## T-464 (phone fix): many phones ignore pulses shorter than ~30-40 ms, so every pulse is raised to MIN_MS, the
## amplitude grows with the pulse length (light tap = weak, hard hit = long and strong), and at most one pulse
## fires every MIN_GAP_MS so a pile-up of events never turns into a constant buzz.

const MIN_MS: int = 40              # shorter pulses are not felt on most phones
const MAX_MS: int = 600
const MIN_GAP_MS: int = 150         # rate limit between two pulses
const AMP_MIN: float = 0.3
const AMP_MAX: float = 1.0
const SCRAPE_MS: float = 12.0       # below this a pulse is a scrape: barely a tick, never worth a buzz

static var last_ms: int = 0         # last requested duration after the option check (tests)
static var last_amplitude: float = 0.0
static var fired_count: int = 0     # pulses really sent to the phone (tests)
static var _last_fire_msec: int = -100000


## Final duration (ms) of a pulse of `ms` with these options; 0 = no vibration.
static func duration(ms: float, enabled: bool, feel: TruckFeel) -> int:
	if not enabled or ms <= 0.0:
		return 0
	return clampi(maxi(roundi(ms * feel.haptic_strength), MIN_MS), MIN_MS, MAX_MS)


## Amplitude 0..1 of a pulse: proportional to how hard the event is (its duration).
static func amplitude(ms: float, feel: TruckFeel) -> float:
	var k: float = clampf(ms / 160.0, 0.0, 1.0)
	return clampf(lerpf(AMP_MIN, AMP_MAX, k) * feel.haptic_amplitude / 0.8, AMP_MIN, AMP_MAX)


static func pulse(ms: float) -> void:
	var s: Node = (Engine.get_main_loop() as SceneTree).root.get_node_or_null("Settings")
	var on: bool = s == null or bool(s.get("haptics"))
	_fire(ms, on, TruckFeel.current(), Time.get_ticks_msec())


## Testable core: `now_msec` is injected. Returns true when a pulse was sent.
static func _fire(ms: float, enabled: bool, feel: TruckFeel, now_msec: int) -> bool:
	var d: int = duration(ms, enabled, feel)
	last_ms = d
	if d <= 0 or ms < SCRAPE_MS:
		return false
	if now_msec - _last_fire_msec < MIN_GAP_MS:
		return false
	_last_fire_msec = now_msec
	last_amplitude = amplitude(ms, feel)
	fired_count += 1
	Input.vibrate_handheld(d, last_amplitude)
	return true


static func reset_limiter() -> void:
	_last_fire_msec = -100000


## Pulse length (ms) for a collision of `force` (sim units, ~0.5 scrape .. 8+ hard hit); `k` scales it.
## Scrapes (force < 1) return a tick below SCRAPE_MS, which pulse() ignores.
static func impact_ms(force: float, k: float = 1.0) -> float:
	if force < 1.0:
		return SCRAPE_MS - 1.0
	return clampf((40.0 + force * 15.0) * k, 40.0, 220.0)
