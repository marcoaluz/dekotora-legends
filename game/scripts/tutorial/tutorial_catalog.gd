class_name TutorialCatalog
extends RefCounted
## T-630: the parts of the guided tutorial, read from data/tutorial/<id>.tres (TutorialPartDef).

const DIR := "res://data/tutorial/"

static var _cache: Dictionary = {}


static func part(id: String) -> TutorialPartDef:
	if not _cache.has(id):
		var p: String = "%s%s.tres" % [DIR, id]
		_cache[id] = load(p) as TutorialPartDef if ResourceLoader.exists(p) else null
	return _cache[id] as TutorialPartDef


static func all() -> Array[TutorialPartDef]:
	var out: Array[TutorialPartDef] = []
	for id in TutorialProgress.PARTS:
		var p: TutorialPartDef = part(id)
		if p != null:
			out.append(p)
	return out


## Every line id of every part, including the auto-throttle variants (voices list, tests).
static func line_ids() -> Array[String]:
	var out: Array[String] = []
	for p in all():
		for s in p.steps:
			for l in [s.line, s.auto_line]:
				if String(l) != "" and not out.has(String(l)):
					out.append(String(l))
	return out


## i18n key of a line.
static func text_key(line: String) -> String:
	return "mechanic.tut_" + line


static func text(line: String) -> String:
	return Tr.t(text_key(line))


## Voice file of the line ("" = not made yet: the line is only shown).
static func voice_path(line: String) -> String:
	return MechanicLines.voice_path("tut_" + line)


## Seconds the line needs: the voice's length or the text's (MechanicLines rule).
static func duration(line: String) -> float:
	return MechanicLines.duration("tut_" + line)
