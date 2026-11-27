class_name GameEdition
extends RefCounted
## T-519: which edition is running (full game or demo). Pure helper (no scene tree): CampaignProgress, the Campaign
## screen, the menu notice and EconomyFlags ask it. Sources, in order:
##   1. use_for_tests(def) (tests only);
##   2. the export feature tag "demo" (preset "Android Demo": custom_features="demo") or `-- --edition=demo` (PC, prints);
##   3. otherwise the full game (EditionDef.new(): every stage open, nothing frozen).

const FEATURE := "demo"
const DEMO_PATH := "res://data/edition/demo.tres"
const ARG := "--edition="

static var _forced: EditionDef = null
static var _cached: EditionDef = null


static func current() -> EditionDef:
	if _forced != null:
		return _forced
	if _cached == null:
		_cached = _build()
	return _cached


static func is_demo() -> bool:
	return not current().is_full()


static func stage_allowed(stage_id: String) -> bool:
	return current().allows_stage(stage_id)


## Tests: force an edition (null = back to the normal sources).
static func use_for_tests(def: EditionDef) -> void:
	_forced = def
	_cached = null


## The demo definition read from the data file (tests and the build).
static func demo_def() -> EditionDef:
	return load(DEMO_PATH) as EditionDef if ResourceLoader.exists(DEMO_PATH) else null


## Last stage of `chapter` this edition allows (the rematch target when everything allowed is won); null = none.
static func last_allowed(chapter: CampaignChapterDef) -> CampaignStageDef:
	if chapter == null:
		return null
	for i in range(chapter.stages.size() - 1, -1, -1):
		if stage_allowed(String(chapter.stages[i].id)):
			return chapter.stages[i]
	return null


## Text of an edition key ("" when the key is empty).
static func text(key: String) -> String:
	return Tr.t(key) if key != "" else ""


static func _wanted_id() -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(ARG):
			return a.substr(ARG.length())
	return FEATURE if OS.has_feature(FEATURE) else "full"


static func _build() -> EditionDef:
	if _wanted_id() == FEATURE:
		var d: EditionDef = demo_def()
		if d != null:
			return d
		push_error("T-519: edicao demo pedida mas %s nao existe" % DEMO_PATH)
	return EditionDef.new()
