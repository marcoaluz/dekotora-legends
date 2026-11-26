class_name IdAliases
extends RefCounted
## T-380: OLD ids -> NEW ids, so a save (and any data the Marco edited before) keeps loading after the bosses were renamed
## and the campaign became 12 stages (f01..f12). Pure (no scene tree). The source table of the stages is also in
## tools/campaign_story_t380.py (STAGE_ALIASES); test_campaign_t380 checks both are equal.
## Rival ids are folder names, not character names. T-511: the 1st boss folder became "boss_kanto_02" (RIVALS below).

## Campaign stage ids (profile["campaign"]["stages"/"rewarded"], RivalDef.stage_levels/planned_stage, pending stage).
## The old 6th and 7th bosses (the suit and the Yakuza) are now the last two stages (f11, f12).
const STAGES: Dictionary = {
	"ch1_boss_ryu": "f01", "ch1_boss_punk": "f02", "ch1_boss_veteran": "f03", "ch1_boss_drift": "f04",
	"ch1_boss_geisha": "f05", "ch1_boss_suit": "f11", "ch1_boss_oyabun": "f12",
}

## Character ids (CharacterRegistry, StageDef.character_id, voice suggestions).
const CHARACTERS: Dictionary = {
	"ryu": "daigo_tanaka", "reika": "reika_nakamura", "gen": "takeshi_mori", "yuma": "ren_kurogane",
	"kikuno": "miyuki_kanzaki", "todo": "renji_kuroda", "shishido": "daichi_shirogane",
}


## T-511: rival ids (RivalDef.id = folder of data/rivals/) that were renamed: old -> current. RivalCatalog.find and the
## encounter count (RivalAppearance) still find the rival by the old id (old saves, data edited before the rename).
const RIVALS: Dictionary = {"boss_kanto": "boss_kanto_02"}


static func rival(id: String) -> String:
	return String(RIVALS.get(id, id))


static func stage(id: String) -> String:
	return String(STAGES.get(id, id))


static func character(id: String) -> String:
	return String(CHARACTERS.get(id, id))


## The old id of a new stage ("" = none): a RivalDef.stage_levels written before T-380 still forces its level.
static func old_stage_of(new_id: String) -> String:
	for k in STAGES:
		if String(STAGES[k]) == new_id:
			return String(k)
	return ""


## Renames the keys of a Dictionary {old_id: value} in place (an existing new key wins). Returns how many moved.
static func remap_keys(d: Dictionary, table: Dictionary) -> int:
	var moved: int = 0
	for k in d.keys():
		var nk: Variant = table.get(String(k), null)
		if nk == null:
			continue
		if not d.has(nk):
			d[nk] = d[k]
		d.erase(k)
		moved += 1
	return moved
