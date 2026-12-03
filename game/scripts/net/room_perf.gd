class_name RoomPerf
extends RefCounted
## T-600 item 4: room rule "Desempenho" (docs/PROGRESSAO.md section 7). "free" = each player races with the levels of
## the SERVER's profile (the descriptor the server built, never the client's); "equal" = every truck (players and bots)
## races with every category at PerfTuning.equal_room_level (N3); the decoration weight stays each one's.
## Only with the switch progressao_sala_igual on the server (off = always "free"). Pure.

const RULE_KEY := "perf"
const FREE := "free"
const EQUAL := "equal"


static func sanitize_rule(v: Variant) -> String:
	return EQUAL if v is String and String(v) == EQUAL and PerfRules.equal_room_on() else FREE


## The loadout a truck races with under `rule` (a copy; the lobby loadout is not changed).
static func loadout_for(desc: Dictionary, rule: String) -> Dictionary:
	var d: Dictionary = desc.duplicate(true)
	if rule == EQUAL:
		d["perf"] = PerfCatalog.uniform(PerfTuning.current().equal_room_level)
	return d
