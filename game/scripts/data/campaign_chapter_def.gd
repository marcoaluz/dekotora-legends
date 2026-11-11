class_name CampaignChapterDef
extends Resource
## T-313: a chapter of the campaign = a region of Japan: stages (races against rivals) that end in the BOSS duel.
## `stages` in order; T-369: chapter 1 has 7 boss stages, the last one is the final boss. A chapter without stages is a "coming soon" region on the map
## (padlock). `map_view` = the part of the map (lon0, lat0, lon1, lat1) shown when the chapter is open.

@export var id: StringName
@export var number: int = 1
@export var name_key: String = ""                   # i18n: "Capítulo 1 · Kantō"
@export var region_key: String = ""                 # i18n of the region plate on the map (romaji, no Japanese script)
@export var stages: Array[CampaignStageDef] = []
@export var map_view: Rect2 = Rect2(138.3, 34.75, 1.95, 1.3)   # x = lon0, y = lat0, size = (dlon, dlat)
@export var plate_at: Vector2 = Vector2(139.6, 35.7)          # lon/lat of the region plate on the Japan view


## The FIRST boss of the chapter (T-369: all 7 stages of chapter 1 are bosses; the freight market refers to this one).
func boss_stage() -> CampaignStageDef:
	for s in stages:
		if s.boss:
			return s
	return null


## T-369: the last stage of the chapter (the final boss: the rematch after everything is won).
func final_stage() -> CampaignStageDef:
	return stages.back() if not stages.is_empty() else null


func playable() -> bool:
	return not stages.is_empty()
