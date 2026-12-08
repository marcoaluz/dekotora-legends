class_name TutorialGate
extends RefCounted
## T-630: may the guided tutorial show in this run, and which part? Pure rules (tested) + thin wrappers that read the
## real run (DisplayServer, command line, edition, workshop switch).
##  - never without a window (tests, server) and never in an automatic capture: any command-line argument outside
##    ALLOWED turns it off (--shot, --screen, --demo, --autoplay, --cinema, --mech-say...);
##  - `-- --tutorial=<part>` forces that part (captures / checking), shows it even if already seen and NEVER writes the
##    profile; with it, every other part stays off;
##  - a part whose feature does not exist in this edition/run is not shown (`features`).

const ARG := "--tutorial="
## Arguments that do not turn the tutorial off (the normal game started with options).
const ALLOWED: Array[String] = ["--edition=", "--lang=", "--ui-scale", "--tutorial=", "--no-title", "--title", "--no-signature",
	"--no-prefetch", "--no-warmup"]


## Pure: the run allows the tutorial at all?
static func run_allowed(headless: bool, args: PackedStringArray) -> bool:
	if headless:
		return false
	if forced(args) != "":
		return true                                    # forced part: captures pass --shot and friends
	for a in args:
		var ok: bool = false
		for p in ALLOWED:
			if a.begins_with(p):
				ok = true
				break
		if not ok:
			return false
	return true


## Pure: the part forced by `--tutorial=` ("" = none).
static func forced(args: PackedStringArray) -> String:
	for a in args:
		if a.begins_with(ARG):
			return a.substr(ARG.length())
	return ""


## Pure: should part `part` open now? `profile` = the player's profile; `features` = what exists (see features()).
static func wants(part: TutorialPartDef, profile: Dictionary, headless: bool, args: PackedStringArray, features: Dictionary) -> bool:
	if part == null or not run_allowed(headless, args):
		return false
	if part.needs != "" and not bool(features.get(part.needs, false)):
		return false
	if part.steps_for(features).is_empty():
		return false
	var f: String = forced(args)
	if f != "":
		return f == part.id
	return not TutorialProgress.seen(profile, part.id)


## What exists in this run: the MECÂNICA tab (the Oficina com níveis off; it is never taught, decision 4 of T-630).
static func features() -> Dictionary:
	return {"mech_tab": not PerfRules.on()}


## The real run: should `part_id` open now for `profile`?
static func wants_now(part_id: String, profile: Dictionary) -> bool:
	return wants(TutorialCatalog.part(part_id), profile, DisplayServer.get_name() == "headless", OS.get_cmdline_user_args(), features())


## Captures: `--tutorial-step=N` starts the forced part on line N (0 = the first).
static func forced_step(args: PackedStringArray) -> int:
	for a in args:
		if a.begins_with("--tutorial-step="):
			return maxi(int(a.substr(16)), 0)
	return 0


## Captures: `--tutorial-device=keyboard|gamepad|touch` = the controls of that device in the race box (-1 = the real one).
static func forced_device(args: PackedStringArray) -> int:
	for a in args:
		if a.begins_with("--tutorial-device="):
			return InputDevice.IDS.find(a.substr(18))
	return -1


## Forced by the command line: the result is not written in the profile.
static func is_forced() -> bool:
	return forced(OS.get_cmdline_user_args()) != ""
