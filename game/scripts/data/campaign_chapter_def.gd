class_name CampaignChapterDef
extends Resource
## T-313: a chapter of the campaign = a region of Japan: stages (races against rivals) that end in the BOSS duel.
## `stages` in order; the boss stage is the last one. A chapter without stages is a "coming soon" region on the map
## (padlock). `map_view` = the part of the map (lon0, lat0, lon1, lat1) shown when the chapter is open.

@export var id: StringName
@export var number: int = 1
@export var name_key: String = ""                   # i18n: "Capítulo 1 · Kantō"
@export var region_key: String = ""                 # i18n of the region plate on the map (romaji, no Japanese script)
@export var stages: Array[CampaignStageDef] = []
@export var map_view: Rect2 = Rect2(138.3, 34.75, 1.95, 1.3)   # x = lon0, y = lat0, size = (dlon, dlat)
@export var plate_at: Vector2 = Vector2(139.6, 35.7)          # lon/lat of the region plate on the Japan view


func boss_stage() -> CampaignStageDef:
	for s in stages:
		if s.boss:
			return s
	return null


func playable() -> bool:
	return not stages.is_empty()
