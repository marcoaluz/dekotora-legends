class_name RivalSession
extends RefCounted
## T-314 (editor only): what the rival editor remembers between its screens (list/sheet <-> garage <-> quick race).
## Only memory: closing the game forgets it (the rivals themselves are saved on every change).

const SORTS: Array[String] = ["slot", "name", "campaign", "status"]

static var current_id: String = ""
static var current_level: int = 1
static var sort_mode: String = "slot"
static var search: String = ""
static var spaces: int = RivalCatalog.START_SPACES      # free spaces shown in the list (20 .. 30)
static var message: String = ""                         # notice shown once when the editor opens again


## Rival ids in the order of the list (sort + search). `stages` = id -> text of the campaign link.
static func ordered(ids: Array[String]) -> Array[String]:
	var out: Array[String] = []
	var q: String = search.strip_edges().to_lower()
	var keys: Dictionary = {}
	for id in ids:
		var rv: RivalDef = RivalCatalog.find(id)
		if rv == null:
			continue
		if q != "" and not (q in id.to_lower() or q in rv.display_name.to_lower() or q in RivalDef.shown_name(rv).to_lower()):
			continue
		out.append(id)
		match sort_mode:
			"name":
				keys[id] = RivalDef.shown_name(rv).to_lower()
			"campaign":
				var st: Array = RivalReport.stages_of(id)
				keys[id] = "%03d%03d" % [int(st[0]["chapter"]), int(st[0]["number"])] if not st.is_empty() else "999" + id
			"status":
				var n: int = 0
				for s in RivalValidator.statuses(id):
					n += 2 if s == RivalValidator.READY else (1 if s == RivalValidator.INCOMPLETE else 0)
				keys[id] = "%02d%s" % [9 - n, id]
			_:
				keys[id] = "%03d%s" % [rv.slot if rv.slot > 0 else 999, id]
	out.sort_custom(func(a: String, b: String) -> bool: return String(keys[a]) < String(keys[b]))
	return out


static func next_sort() -> void:
	sort_mode = SORTS[(SORTS.find(sort_mode) + 1) % SORTS.size()]
