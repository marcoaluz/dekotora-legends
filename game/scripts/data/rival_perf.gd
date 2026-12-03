class_name RivalPerf
extends RefCounted
## T-600 item 5: the rivals follow the player (docs/PROGRESSAO.md 5.2, approved). With the workshop on, the campaign boss
## no longer COPIES the player's engine +4/10/16% (BossSetup of T-313, which made buying an engine worthless against him):
##   boss level  = round(mean of the player's levels) + boss_follow (-1) + difficulty (-1 / 0 / +1),
##                 held between the floor and the ceiling of the stage (PerfTuning.boss_band)
##   rival level = round(mean) + rival_follow (-1), at least rival_min (1): freight and quick race rivals, offline
## Every category of the boss/rival truck at that level (PerfApply). Pure: numbers only from data/performance/tuning.tres.


static func boss_level(player: Dictionary, stage_id: String, difficulty: int) -> int:
	var tu: PerfTuning = PerfTuning.current()
	var band: Vector2i = tu.band_of(stage_id)
	var adds: PackedInt32Array = tu.boss_difficulty_add
	var add: int = adds[clampi(difficulty, 0, adds.size() - 1)] if not adds.is_empty() else 0
	return clampi(roundi(PerfCatalog.mean(player)) + tu.boss_follow + add, band.x, band.y)


static func rival_level(player: Dictionary) -> int:
	var tu: PerfTuning = PerfTuning.current()
	return clampi(roundi(PerfCatalog.mean(player)) + tu.rival_follow, maxi(tu.rival_min, 1), PerfCatalog.data_max())


static func boss_levels(player: Dictionary, stage_id: String, difficulty: int) -> Dictionary:
	return PerfCatalog.uniform(boss_level(player, stage_id, difficulty))


static func rival_levels(player: Dictionary) -> Dictionary:
	return PerfCatalog.uniform(rival_level(player))
