class_name StageCalibrator
extends RefCounted
## T-370: finds how many meters to add to (or cut from) the end of a stage's route so the reference bot (ReferenceBot) takes
## the stage's reference time within +-TOLERANCE_S. T-380: reference = music duration + margin (5 s), tolerance +-2 s.
## Secant-like iteration on the extra length.
## Pure (no scene tree): the headless tool (tools_dev/calibrar_pista.gd) and the tests call it.

const TOLERANCE_S: float = StageDef.TOLERANCE_S   # T-380: +-2 s of the reference time
const GOAL_S: float = 0.5                # the search stops when it is this close (s)
const MAX_ITER: int = 12


## Returns {extra_m, time_s, error (signed fraction), error_s (signed seconds), length_m, ref_s, base_time_s, base_length_m, iterations, ok (within the
## tolerance), clamped (the music is too short for the route: it was cut as much as it can be)}.
static func calibrate(stage: StageDef) -> Dictionary:
	var route: RouteDef = stage.route()
	var target: float = stage.ref_time()
	var out: Dictionary = {"extra_m": 0.0, "time_s": 0.0, "error": 1.0, "length_m": 0.0, "ref_s": target, "base_time_s": 0.0,
		"base_length_m": 0.0, "iterations": 0, "ok": false, "clamped": false}
	if route == null or target <= 0.0:
		return out
	var base_len: float = route.length_m()
	var t0: float = ReferenceBot.time_for(route)
	out["base_time_s"] = t0
	out["base_length_m"] = base_len
	var min_extra: float = RouteStretch.min_length(route) - base_len        # the most it can be cut (negative)
	var extra: float = maxf((target - t0) * (base_len / maxf(t0, 1.0)), min_extra)
	var best_extra: float = 0.0
	var best_t: float = t0
	var best_err: float = absf(t0 - target)
	for i in MAX_ITER:
		var r: RouteDef = RouteStretch.extended(route, extra)
		var t: float = ReferenceBot.time_for(r)
		var err: float = t - target
		out["iterations"] = i + 1
		if absf(err) < best_err:
			best_err = absf(err)
			best_extra = extra
			best_t = t
		if absf(err) <= GOAL_S:
			break
		var speed: float = r.length_m() / maxf(t, 1.0)                      # m/s of this attempt
		var next: float = maxf(extra + (target - t) * speed, min_extra)
		if is_equal_approx(next, extra):
			break
		extra = next
	var final_route: RouteDef = RouteStretch.extended(route, best_extra)
	out["extra_m"] = best_extra
	out["time_s"] = best_t
	out["error"] = (best_t - target) / target
	out["error_s"] = best_t - target
	out["length_m"] = final_route.length_m()
	out["ok"] = absf(best_t - target) <= TOLERANCE_S
	out["clamped"] = best_extra <= min_extra + 1.0 and best_t > target + TOLERANCE_S
	return out


## Stores the result in the stage (the caller saves it with StageCatalog.save).
static func apply(stage: StageDef, res: Dictionary) -> void:
	stage.extra_length_m = snappedf(float(res["extra_m"]), 0.1)
	stage.calibrated_duration = stage.duration()
	stage.calibrated_time_s = snappedf(float(res["time_s"]), 0.01)
	stage.calibrated_length_m = snappedf(float(res["length_m"]), 0.1)
