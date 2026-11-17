class_name DuelGuardians
extends RefCounted
## T-441: which guardian rises behind each truck in the duel opening. The player's guardian comes from the pilot
## chosen in the Campaign (Kaito = thunder wolf, Aiko = nine-tailed fox); each boss has its own emblem and aura colour.
## Anyone without an entry (common rivals, online, pilot not chosen yet) keeps the classic pair: Raijin on the
## player's side and Fujin on the rival's side. Pure data: no nodes.

const DIR := "res://assets/textures/duel/guardians/"
const RAIJIN := "res://assets/textures/duel/raijin.png"
const FUJIN := "res://assets/textures/duel/fujin.png"
const RAIJIN_TINT := Color(1.0, 0.72, 0.28)      # thunder gold
const FUJIN_TINT := Color(0.3, 0.9, 1.0)         # wind cyan

## Pilot id (GameState.protagonist()) -> [texture file, aura colour].
const PLAYER: Dictionary = {
	"male_protagonist": ["kaito_wolf", Color(0.3, 0.6, 1.0)],
	"female_protagonist": ["aiko_kitsune", Color(1.0, 0.38, 0.32)],
}

## Rival id (RivalDef.id) -> [texture file, aura colour].
const RIVAL: Dictionary = {
	"boss_kanto": ["boss1_dragon", Color(1.0, 0.45, 0.12)],
	"boss_kanto_02": ["boss1_dragon", Color(1.0, 0.45, 0.12)],
	"boss_punk": ["boss2_bear", Color(1.0, 0.18, 0.53)],
	"boss_veteran": ["boss3_tiger", Color(0.75, 0.88, 1.0)],
	"boss_drift": ["boss4_phoenix", Color(0.13, 0.8, 1.0)],
	"boss_geisha": ["boss5_sakura", Color(1.0, 0.6, 0.78)],
	"boss_suit": ["boss6_dragon", Color(0.25, 0.88, 0.63)],
	"boss_oyabun": ["boss7_masks", Color(0.75, 0.25, 1.0)],
}


static func player(protagonist: String) -> Dictionary:
	return _entry(PLAYER, protagonist, RAIJIN, RAIJIN_TINT)


static func rival(rival_id: String) -> Dictionary:
	return _entry(RIVAL, rival_id, FUJIN, FUJIN_TINT)


## [player side, rival side], each {"tex": String, "tint": Color}.
static func pair(protagonist: String, rival_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = [player(protagonist), rival(rival_id)]
	return out


static func classic() -> Array[Dictionary]:
	return pair("", "")


static func _entry(table: Dictionary, id: String, fallback_tex: String, fallback_tint: Color) -> Dictionary:
	if table.has(id):
		var row: Array = table[id]
		var path: String = DIR + String(row[0]) + ".png"
		if ResourceLoader.exists(path):
			return {"tex": path, "tint": row[1] as Color}
	return {"tex": fallback_tex, "tint": fallback_tint}
