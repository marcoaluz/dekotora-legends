class_name StageDef
extends Resource
## T-370 / T-380: a STAGE (a race) of the game, one file per stage in data/stages/<id>.tres (read through StageCatalog). The
## stage lasts as long as ITS MUSIC plus a margin: `duration()` is read from the audio file (AudioStream.get_length(), never
## typed by hand), the REFERENCE time is `duration + margin` (T-380: default 5 s; the music ends ~5 s before the reference
## bot arrives, then only the ambient sound plays until the finish line), and the track is calibrated
## (tools_dev/calibrar_pista.gd) so a reference bot takes that time within +-2 s: `extra_length_m` meters are added to (or
## cut from) the END of the route (RouteStretch), which does not move tunnels, events or scenery. The calibration is PER
## STAGE: several stages share one RouteDef (f01/f06/f09/f12 = the mountain) with different music, and the shared RouteDef
## is never changed. The campaign stage with the SAME id (CampaignStageDef) is the story of the stage; this is the race.
## One stage points to ONE character (CharacterRegistry id); the same character may be in several stages (rematches).
## Only offline (campaign): the online races keep the route as it is. Pure data.

const DEFAULT_MARGIN_S: float = 5.0              # T-380: reference = music + 5 s (T-370 used music - 12 s)
const DEFAULT_LIMIT_MULT: float = 1.25
const TOLERANCE_S: float = 2.0                   # T-380: calibration within +-2 s of the reference
const MIN_OK_S: float = 150.0                    # editor warning: shorter than 2:30
const MAX_OK_S: float = 360.0                    # editor warning: longer than 6:00

@export var id: StringName
@export var name_key: String = ""                # i18n (pt-BR / en)
@export var kanji: String = ""                   # world only (never in the UI, T-309)
@export var chapter: int = 1
@export var order: int = 1
@export var route_id: StringName = &""           # RouteDef id (data/routes/)
@export var time_of_day: StringName = &""        # night | dusk | day ("" = the route's)
@export var climate: String = ""                 # RaceClimate id ("" = by the time of day)
## Music file (res://assets/audio/music/<free name>.wav|ogg|mp3). tools/musicas.csv links each stage to its file; swap the
## file and the duration updates by itself (then run tools/recalibrar_tudo.sh).
@export var music: String = ""
## T-380: the ORIGINAL title of the music (with kanji: data only, the UI shows a music icon, T-309), where it came from
## (docs/Personagens/<folder>/<file>) and whether it is PROVISIONAL (e.g. f03 uses the same file as f01 until its own arrives).
@export var music_title: String = ""
@export var music_source: String = ""
@export var music_provisional: bool = false
@export var music_note: String = ""
@export var margin_s: float = DEFAULT_MARGIN_S
@export var time_limit_mult: float = DEFAULT_LIMIT_MULT   # race time limit = reference time x this (no economy rule)
@export var character_id: String = ""            # CharacterRegistry id ("" = the campaign stage's own rival)
@export var boss: bool = false
## Level of the rival's truck: 0 = automatic by encounter, 1 or 2 (a single-level rival always brings its only truck).
@export var rival_level: int = 0
@export var cargo: String = ""                   # "" = automatic (the best contract of the route that fits the truck)
## Calibration (written by tools_dev/calibrar_pista.gd, never by hand).
@export var extra_length_m: float = 0.0
@export var calibrated_duration: float = 0.0     # the music duration the calibration was made for (0 = never calibrated)
@export var calibrated_time_s: float = 0.0       # the reference bot's time on the calibrated track
@export var calibrated_length_m: float = 0.0     # the calibrated track length

## T-371: the Marco paused the "stage lasts as long as its music" part until he says which music goes in which stage. While
## false the race keeps the natural route and its own deadline, plays no stage music and the select screen shows no duration
## plate. The data, the calibration tools and the editor keep working. Turn it on (true) when the real music is in.
## T-380: the real music is in (Marco, 2026-11-13): ON.
static var ACTIVE_IN_RACE: bool = true

static var _len_cache: Dictionary = {}


func stream() -> AudioStream:
	return load(music) as AudioStream if music != "" and ResourceLoader.exists(music) else null


## Duration of the music in seconds, read from the file (0 = no music file).
func duration() -> float:
	if music == "":
		return 0.0
	var key: String = music
	if _len_cache.has(key):
		return float(_len_cache[key])
	var s: AudioStream = stream()
	var d: float = s.get_length() if s != null else 0.0
	_len_cache[key] = d
	return d


static func clear_cache() -> void:
	_len_cache.clear()


func has_music() -> bool:
	return duration() > 0.0


## Time the reference bot should take: duration + margin (T-380). This is also the "stage duration" on the metal plate.
func ref_time() -> float:
	return maxf(duration() + margin_s, 30.0) if has_music() else 0.0


## Race time limit (s): reference x multiplier (a setting of the stage; 0 = the route's own deadline).
func time_limit() -> float:
	return roundf(ref_time() * time_limit_mult) if has_music() else 0.0


## The music changed since the track was calibrated (or it never was): run "recalibrar tudo".
func is_stale() -> bool:
	return has_music() and absf(duration() - calibrated_duration) > 0.05


func route() -> RouteDef:
	var p: String = "res://data/routes/%s.tres" % route_id
	return load(p) as RouteDef if ResourceLoader.exists(p) else null


func character() -> CharacterDef:
	return CharacterRegistry.find(character_id)


## "m:ss" of a number of seconds (the metal plate of the stage select, the editor, the docs).
static func mmss(seconds: float) -> String:
	var s: int = int(round(seconds))
	return "%d:%02d" % [s / 60, s % 60]


func duration_text() -> String:
	return mmss(duration())


## T-380: what the stage select shows: the stage lasts music + margin ("m:ss").
func stage_time_text() -> String:
	return mmss(ref_time())


## Problems the editor warns about (i18n keys of `creator.stage.warn.*`), [] = ok.
func warnings() -> PackedStringArray:
	var out := PackedStringArray()
	if boss and (character_id == "" or not CharacterRegistry.exists(character_id)):
		out.append("boss_no_character")
	if music == "" or not has_music():
		out.append("no_music")
	else:
		var d: float = duration()
		if d < MIN_OK_S or d > MAX_OK_S:
			out.append("duration_range")
		if is_stale():
			out.append("stale")
		if music_provisional:
			out.append("music_provisional")
	var rv: RivalDef = CharacterRegistry.rival_of(character_id) if character_id != "" else null
	if rv != null and not RivalAppearance.level_ready(rv, rival_level):
		out.append("level_not_ready")
	return out
