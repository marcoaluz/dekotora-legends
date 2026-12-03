class_name EditionDef
extends Resource
## T-519: one EDITION of the game (data/edition/<id>.tres). The full game is a plain EditionDef.new() (everything open);
## the demo is res://data/edition/demo.tres, switched on by the export feature tag "demo" (preset "Android Demo") or
## `-- --edition=demo` on the PC. Same code, same save: the edition only HIDES/LOCKS things, it never changes or deletes
## data in the profile (a full-game save opened in the demo comes back intact in the full game).

@export var id: StringName = &"full"
## Campaign stages that can be played (ids of data/campaign/fNN.tres). Empty = every stage (full game).
@export var stages: PackedStringArray = []
## i18n key of the small notice shown in the menu and on the Campaign screen ("" = no notice).
@export var banner_key: String = ""
## i18n keys of the "end of the demo" box shown after the last allowed stage is won for the first time.
@export var end_title_key: String = ""
@export var end_text_key: String = ""
## i18n key of the line under the stage list when every allowed stage is won (replaces campaign.all_done).
@export var all_done_key: String = ""
## i18n key of the padlock reason of a stage that is not in this edition.
@export var locked_key: String = ""
## true = the economy switches come only from data/economy/flags.tres (Options > Advanced and --eco= are ignored).
@export var freeze_economy: bool = false
## T-584: true = the freight market hides the freight routes without a music file (the data stays; only the list hides).
@export var freight_needs_music: bool = false
## T-600: highest workshop level sold and used in this edition (demo: 3; 0 = every level of the data, full game).
## Only hides/limits: a full-game save with N5 keeps it and races with N3 in the demo.
@export var perf_max_level: int = 0


func is_full() -> bool:
	return stages.is_empty()


## T-584: can the freight market show route `fr` in this edition?
func allows_freight(fr: FreightRouteDef) -> bool:
	return fr != null and (not freight_needs_music or fr.has_music())


func allows_stage(stage_id: String) -> bool:
	return stages.is_empty() or stages.has(IdAliases.stage(stage_id))
