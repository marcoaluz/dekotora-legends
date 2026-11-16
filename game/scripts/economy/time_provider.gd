class_name TimeProvider
extends RefCounted
## T-434: the one place the economy reads the time (fuel refill, repair queue, "today" of the daily counters).
## Today: the device clock (unix seconds). Later, online: the server time (set server_offset). Tests: set fake_now
## and fake_ticks. Nobody in scripts/economy/ calls Time.* directly.

static var fake_now: int = -1          # >= 0: tests force the wall clock (unix seconds)
static var fake_ticks: int = -1        # >= 0: tests force the monotonic clock (ms since start)
static var server_offset: int = 0      # later: server time - device time (online)


## Wall clock, unix seconds (UTC).
static func now() -> int:
	if fake_now >= 0:
		return fake_now
	return int(Time.get_unix_time_from_system()) + server_offset


## Monotonic clock (ms since the app started): never goes back, not changed by the user.
static func ticks_ms() -> int:
	if fake_ticks >= 0:
		return fake_ticks
	return Time.get_ticks_msec()


## Local calendar day "YYYY-MM-DD" of a unix time (the daily bonus and the route fatigue reset at local midnight).
static func day_of(unix: int) -> String:
	var bias_s: int = 0
	if fake_now < 0:
		bias_s = int(Time.get_time_zone_from_system().get("bias", 0)) * 60
	var d: Dictionary = Time.get_date_dict_from_unix_time(unix + bias_s)
	return "%04d-%02d-%02d" % [int(d["year"]), int(d["month"]), int(d["day"])]


static func reset_fakes() -> void:
	fake_now = -1
	fake_ticks = -1
