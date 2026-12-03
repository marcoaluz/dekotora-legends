class_name PerfTuning
extends Resource
## T-600: the workshop rules that are not one level (data/performance/tuning.tres, docs/PROGRESSAO.md approved
## 2026-12-03): the categories in screen order, the top level, the "equal for everyone" level of an online room, how the
## campaign boss and the freight rivals follow the player, and the reference values of the garage bars.

const PATH := "res://data/performance/tuning.tres"

## Categories in the order of the Oficina list (one PerfLevelDef file per category and level).
@export var categories: PackedStringArray = PackedStringArray(["tires", "engine", "turbo", "brakes", "suspension", "chassis"])
@export var max_level: int = 5
## Online room rule "Desempenho: igual para todos": every category at this level (the decoration weight stays each one's).
@export var equal_room_level: int = 3
## Campaign boss: level = mean of the player's levels + boss_follow, then + the boss difficulty (Options: Easy/Normal/Hard),
## held between the stage floor and ceiling (boss_band: stage id -> Vector2i(floor, ceiling)).
@export var boss_follow: int = -1
@export var boss_difficulty_add: PackedInt32Array = PackedInt32Array([-1, 0, 1])
@export var boss_band: Dictionary = {}
## Freight/quick race rivals offline: player mean + rival_follow, never below rival_min (no stage band).
@export var rival_follow: int = -1
@export var rival_min: int = 1
## Garage bars: curvature of the "tight curve" of the stability stat (1,0 = 90 km/h safe for the 12 t truck).
@export var stat_curve: float = 1.3
## Garage bars: the same scale for every truck, stat -> Vector2(worst, best) (empty bar ... full bar). The numbers shown
## are always the measured ones; this only says how long the bar is.
@export var bar_ref: Dictionary = {"zero100": Vector2(30.0, 15.0), "r60_120": Vector2(30.0, 10.0),
	"brake_m": Vector2(90.0, 60.0), "grip": Vector2(0.85, 1.30), "curve_kmh": Vector2(95.0, 125.0),
	"damage_pct": Vector2(100.0, 70.0)}

static var _cache: PerfTuning = null


static func current() -> PerfTuning:
	if _cache == null:
		_cache = load(PATH) as PerfTuning if ResourceLoader.exists(PATH) else PerfTuning.new()
	return _cache


## Floor and ceiling of the boss level at stage `stage_id` (unknown stage = 1..max_level).
func band_of(stage_id: String) -> Vector2i:
	var v: Variant = boss_band.get(IdAliases.stage(stage_id), boss_band.get(stage_id, null))
	return v as Vector2i if v is Vector2i else Vector2i(1, max_level)
