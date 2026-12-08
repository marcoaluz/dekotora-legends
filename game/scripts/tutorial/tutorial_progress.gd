class_name TutorialProgress
extends RefCounted
## T-630: which parts of the guided tutorial the player already saw, kept in the PROFILE (a new career = the tutorial
## again; the same save on the phone and the PC). Pure: works on the profile Dictionary, no scene tree.
## Saved in `profile["tutorial"]` = {"v": 1, "seen": {"race": "done", "garage": "skipped", ...}}:
##   "done" = every line was shown; "skipped" = SKIP; "legacy" = the save already had progress when the tutorial came in
## (that player is never interrupted, but Options > "Rever o tutorial" brings every part back).
## No SAVE_VERSION change: the key only adds data (an older game ignores it; the server keeps it).

const KEY := "tutorial"
const VERSION: int = 1
## Parts in the order of the game (docs/DECISOES.md 2026-12-07 T-630).
const PARTS: Array[String] = ["race", "result", "garage", "mech", "modes"]


## New profile: nothing seen.
static func fresh(profile: Dictionary) -> void:
	profile[KEY] = {"v": VERSION, "seen": {}}


## Once per profile: a save from before the T-630 gets the key. A save with progress (raced, won a stage, delivered a
## freight) is marked "legacy" in every part so the tutorial never interrupts it; an empty save gets the tutorial.
## Returns true if the profile changed.
static func migrate(profile: Dictionary) -> bool:
	var cur: Variant = profile.get(KEY, null)
	if cur is Dictionary and int((cur as Dictionary).get("v", 0)) >= VERSION and (cur as Dictionary).get("seen", null) is Dictionary:
		return false
	var seen: Dictionary = {}
	if has_progress(profile):
		for p in PARTS:
			seen[p] = "legacy"
	profile[KEY] = {"v": VERSION, "seen": seen}
	return true


## Did this save already play? (races counted, stages won, records, freights delivered.)
static func has_progress(profile: Dictionary) -> bool:
	var st: Variant = profile.get("stats", null)
	if st is Dictionary and int((st as Dictionary).get("races", 0)) > 0:
		return true
	for k in ["routes_done"]:
		if profile.get(k, null) is Dictionary and not (profile[k] as Dictionary).is_empty():
			return true
	var camp: Variant = profile.get("campaign", null)
	if camp is Dictionary and (camp as Dictionary).get("stages", null) is Dictionary and not ((camp as Dictionary)["stages"] as Dictionary).is_empty():
		return true
	var fr: Variant = profile.get("freight_routes", null)
	if fr is Dictionary and (fr as Dictionary).get("routes", null) is Dictionary and not ((fr as Dictionary)["routes"] as Dictionary).is_empty():
		return true
	var ct: Variant = profile.get("contracts", null)
	if ct is Dictionary and (ct as Dictionary).get("done", null) is Array and not ((ct as Dictionary)["done"] as Array).is_empty():
		return true
	return false


static func _seen_dict(profile: Dictionary) -> Dictionary:
	if not (profile.get(KEY, null) is Dictionary):
		fresh(profile)
	var d: Dictionary = profile[KEY]
	if not (d.get("seen", null) is Dictionary):
		d["seen"] = {}
	return d["seen"]


## How the part was seen ("" = not yet).
static func state(profile: Dictionary, part: String) -> String:
	var d: Variant = profile.get(KEY, null)
	if not (d is Dictionary) or not ((d as Dictionary).get("seen", null) is Dictionary):
		return ""
	return String(((d as Dictionary)["seen"] as Dictionary).get(part, ""))


static func seen(profile: Dictionary, part: String) -> bool:
	return state(profile, part) != ""


## The part is over: `how` = "done" or "skipped".
static func mark(profile: Dictionary, part: String, how: String = "done") -> void:
	_seen_dict(profile)[part] = how


## Options > "Rever o tutorial": every part shows again the next time the player reaches it.
static func reset(profile: Dictionary) -> void:
	fresh(profile)


## Parts still to show, in order.
static func pending(profile: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for p in PARTS:
		if not seen(profile, p):
			out.append(p)
	return out


## The server sent a profile (online): what this device already saw is kept (union), so a part is never shown twice
## because the server's copy is older. A reset made here (local without the key) loses to the server: harmless.
static func carry(local: Dictionary, incoming: Dictionary) -> void:
	migrate(incoming)                                  # a server copy from before the T-630: legacy when it has progress
	var mine: Variant = local.get(KEY, null)
	if not (mine is Dictionary) or not ((mine as Dictionary).get("seen", null) is Dictionary):
		return
	var theirs: Dictionary = _seen_dict(incoming)
	for p in ((mine as Dictionary)["seen"] as Dictionary):
		if not theirs.has(p):
			theirs[p] = ((mine as Dictionary)["seen"] as Dictionary)[p]
