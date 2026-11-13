class_name CampaignDef
extends Resource
## T-313: the whole campaign (data/campaign/campaign.tres): chapters in order (each a region with stages and a boss)
## and the extra region plates of the Japan map (highways of chapters that do not exist yet, with a padlock).

const PATH := "res://data/campaign/campaign.tres"

@export var chapters: Array[CampaignChapterDef] = []
## Plates on the Japan view that are not chapters yet: [{key: i18n, lon, lat}] (romaji names, padlock).
@export var future_plates: Array[Dictionary] = []

## (No static cache: the ResourceLoader already caches it, and a static reference leaks at exit.)
static func main() -> CampaignDef:
	return load(PATH) as CampaignDef if ResourceLoader.exists(PATH) else CampaignDef.new()


## Every stage of every chapter, in play order.
func all_stages() -> Array[CampaignStageDef]:
	var out: Array[CampaignStageDef] = []
	for c in chapters:
		out.append_array(c.stages)
	return out


func stage(id: String) -> CampaignStageDef:
	var want: String = IdAliases.stage(id)                    # T-380: old ids (ch1_boss_*) still find their stage
	for s in all_stages():
		if String(s.id) == want:
			return s
	return null


func chapter_of(stage_id: String) -> CampaignChapterDef:
	for c in chapters:
		for s in c.stages:
			if String(s.id) == stage_id:
				return c
	return null
