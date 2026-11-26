class_name CampaignStageDef
extends Resource
## T-313: one stage of a campaign chapter: a race against a rival (or the chapter BOSS duel) on a route, at a given
## time of day, with the win condition, the reward of the FIRST win (money, Fame, an exclusive part) and the Fame
## needed to start it. The dialogue before and after (portrait + line) is data too. Read by CampaignProgress (pure)
## and the CAMPANHA screen; the race only reads `route_id`, `rival_id` and `time_of_day` through GameState.pending_stage.

@export var id: StringName
@export var number: int = 1                         # 1, 2, 3... inside the chapter (the boss is the last one)
@export var boss: bool = false                      # the chapter's boss duel
@export var route_id: StringName                    # RouteDef id (data/routes/)
@export var rival_id: StringName                    # RivalDef id (data/rivals/); "" = the route's rival
@export var time_of_day: StringName = &""          # TimeOfDay id (night, dusk, day); "" = the route's own
## Win condition: "first" = arrive first (the deadline of the race still applies, as in every race).
@export var win: StringName = &"first"
@export var fame_required: int = 0                  # Fame to START the stage (the previous one must be won too)
@export var reward_money: int = 0                   # first win only (on top of the race pay)
@export var reward_fame: int = 0                    # first win only (on top of the race Fame)
@export var reward_part: String = ""                # PartDef id(s) given on the first win, comma separated ("" = none)

## Map: the stop where the stage starts and the one where it ends (CampaignMap.CITY names).
@export var from_city: String = ""
@export var to_city: String = ""
## Dialogue lines: [{who: "rival" | "player", expr: "taunt" | "angry" | "confident" | "talk" | "win" | "lose", key: i18n key, voice: "07"}].
## `voice` = an existing voice line of the rival's voice (VoiceBank) played with the line ("" = silent).
@export var intro: Array[Dictionary] = []
@export var outro_win: Array[Dictionary] = []
@export var outro_lose: Array[Dictionary] = []
## T-369: the rival's REACTION when the race ends, shown on the result screen (ReactionBox): winning = he is ANGRY and then
## SERIOUS ("we'll meet again"); losing = he smirks. The story that follows is in outro_win / outro_lose (the Campaign screen).
@export var reaction_win: Array[Dictionary] = []
@export var reaction_lose: Array[Dictionary] = []
## Save migration (T-313): the old Campaign (T-301/T-304) counted `routes_done[route].won`; a profile that had won this
## route there starts with this stage won (reward money/Fame not paid again; the exclusive part is given).
@export var legacy_route: StringName = &""
## T-380: stages that must ALL be won before this one opens (besides the previous one): the last two bosses (f11, f12)
## open only after stages 1 to 10. Empty = only the previous stage (the linear order of the chapter).
@export var requires: PackedStringArray = []


func route() -> RouteDef:
	var p: String = "res://data/routes/%s.tres" % race_route_id()
	return load(p) as RouteDef if ResourceLoader.exists(p) else null


## T-380: the route of the race: the one chosen in the stage editor (StageDef.route_id), else this stage's own.
func race_route_id() -> StringName:
	var sd: StageDef = stage_def()
	if sd != null and sd.route_id != &"" and ResourceLoader.exists("res://data/routes/%s.tres" % sd.route_id):
		return sd.route_id
	return route_id


## T-370: the race side of this stage (data/stages/<id>.tres: music, duration, character), null if it has none.
func stage_def() -> StageDef:
	return StageCatalog.find(String(id))


## The rival of the stage: the character chosen in the stage (T-370, editor "Fases"), else its own, else the route's.
func rival() -> RivalDef:
	var sd: StageDef = stage_def()
	if sd != null and sd.character_id != "":
		var cr: RivalDef = CharacterRegistry.rival_of(sd.character_id, "fase %s (personagem %s)" % [id, sd.character_id])
		if cr != null:
			return cr
	var rid: String = String(rival_id)
	var where: String = "fase %s" % id
	if rid == "":
		var r: RouteDef = route()
		rid = String(r.rival_id) if r != null else ""
		where = "fase %s (rota %s)" % [id, race_route_id()]
	return RivalCatalog.find_or_stub(rid, where)        # T-314: data/rivals/<id>/rival.tres; T-511: missing = generic bot


## Time of day id of the race (the stage's or the route's).
func time_id() -> StringName:
	var sd: StageDef = stage_def()                     # T-380: the stage editor sets the time (and the climate)
	if sd != null and sd.time_of_day != &"":
		return sd.time_of_day
	if time_of_day != &"":
		return time_of_day
	var r: RouteDef = route()
	return r.time_of_day if r != null else &"night"


## T-380: the RaceClimate id of the race (the StageDef climate: "day_rain" in stage 3...; "" there = the time of day, dry).
func climate_id() -> String:
	var sd: StageDef = stage_def()
	if sd != null and sd.climate != "":
		return sd.climate
	return String(time_id())


## T-380: the single-level stages (the last two bosses): the rival brings his only truck.
func rival_level_label() -> String:
	var sd: StageDef = stage_def()
	var rv: RivalDef = rival()
	if rv != null and rv.single_level():
		return "final"
	return str(sd.rival_level) if sd != null and sd.rival_level > 0 else ""


func reward_parts() -> PackedStringArray:
	var out := PackedStringArray()
	for id in reward_part.split(",", false):
		out.append(id.strip_edges())
	return out
