class_name ClockGuard
extends RefCounted
## T-434: protects the time-based economy (fuel, repair queue) from the device clock being moved. Never punishes,
## never takes anything away: it only refuses to GIVE extra time.
##   - While the game is open, the economy's time follows the MONOTONIC clock (it cannot be changed by the user): moving
##     the device clock back or forward changes nothing. The save is marked (`back` / `jump`).
##   - When the game opens, the time is the device clock minus `skew` (how far ahead the device clock was when we last
##     looked) and never below the latest time already seen. A clock moved back while the game was closed freezes the
##     timers until the real time catches up (marked `back`); a clock put back to the right time (after a jump) just
##     drops the skew, so nothing is lost.
##   - A jump forward while the game is CLOSED cannot be told apart from a real wait: it counts, but the fuel never
##     goes above a full tank, and putting the clock back afterwards only freezes the timers again.
## State in the save, profile.eco.clock = {seen, skew, back, jump, state, last_at} + the anchor of the session
## {sid, eff0, wall0, ticks0} (per profile, so the server can hold many). Pure: the caller passes the wall time (s) and
## the monotonic ms (TimeProvider).

static var _sid: int = 0         # this process (a new run of the game = a new session); 0 = not drawn yet


## Tests: the next look starts a new session (as if the game had been closed and opened).
static func reset_session() -> void:
	_sid = 0


static func _session() -> int:
	if _sid == 0:
		_sid = randi() % 2000000000 + 1
	return _sid


## Effective "now" for the economy (unix s). Updates `clock` (the save's eco.clock dictionary).
static func observe(clock: Dictionary, wall: int, ticks_ms: int, tolerance_s: int) -> int:
	var seen: int = int(clock.get("seen", 0))
	var skew: int = int(clock.get("skew", 0))
	var eff: int
	if int(clock.get("sid", 0)) != _session():       # first look in this session: the wall clock (minus the skew)
		eff = wall - skew
		if eff < seen - tolerance_s:                 # the clock was put back: forget the kept skew (it was fixed)...
			eff = wall
		_mark(clock, "back" if eff < seen - tolerance_s else "ok", wall)   # ...and if it is still behind, wait for it
		eff = maxi(eff, seen)
		clock["sid"] = _session()
		clock["eff0"] = eff
		clock["wall0"] = wall
		clock["ticks0"] = ticks_ms
	else:                                            # same session: only the monotonic clock counts
		var dt: int = maxi(ticks_ms - int(clock.get("ticks0", 0)), 0) / 1000
		eff = maxi(int(clock.get("eff0", 0)) + dt, seen)
		var diff: int = wall - (int(clock.get("wall0", 0)) + dt)
		_mark(clock, "ahead" if diff > tolerance_s else "back" if diff < -tolerance_s else "ok", wall)
	clock["seen"] = eff
	clock["skew"] = maxi(wall - eff, 0)
	return eff


## Counts each time the clock goes from fine to moved (not every look while it stays moved).
static func _mark(clock: Dictionary, state: String, wall: int) -> void:
	if String(clock.get("state", "ok")) == state:
		return
	if state == "back":
		clock["back"] = int(clock.get("back", 0)) + 1
		clock["last_at"] = wall
	elif state == "ahead":
		clock["jump"] = int(clock.get("jump", 0)) + 1
		clock["last_at"] = wall
	clock["state"] = state


## The save has a clock warning (moved back or jumped)?
static func flagged(clock: Dictionary) -> bool:
	return int(clock.get("back", 0)) > 0 or int(clock.get("jump", 0)) > 0
