class_name DisputeContext
extends RefCounted
## T-604 (PROMPT 32 Parte 2): what all the fighting rivals of ONE race share: the rules (data/ai/), the switches decided
## by whoever builds the race (offline scene, server room, measuring tools; the sim never reads Settings or flags) and
## one PlayerModel per HUMAN truck (bots never model bots: between humans nothing of this applies). update() runs once
## per tick, called by the first DisputeBrain that thinks in that tick, i.e. always on the state of the previous tick.

var rules: DisputeRules
var adapt_rules: AdaptationRules
var adapt: bool = false                 # switch rivais_adaptativos (PlayerModel + reactions)
var difficulty: int = 1                 # 0 Facil .. 3 Chefao (DisputeRules tables)
var boss_window: bool = false           # bosses/Chefao look 40 s back
var models: Dictionary = {}             # human truck index -> PlayerModel
var _tick: int = -1


func _init(adapt_: bool = false, difficulty_: int = 1, rules_: DisputeRules = null, adapt_rules_: AdaptationRules = null) -> void:
	rules = rules_ if rules_ != null else DisputeRules.current()
	adapt_rules = adapt_rules_ if adapt_rules_ != null else AdaptationRules.current()
	adapt = adapt_
	difficulty = clampi(difficulty_, 0, 3)


func update(sim: RaceSim) -> void:
	if not adapt or sim.tick == _tick:
		return
	_tick = sim.tick
	for i in sim.trucks.size():
		if sim.trucks[i].is_bot:
			continue
		if not models.has(i):
			var w: int = adapt_rules.window_boss_s if boss_window or difficulty >= 3 else adapt_rules.window_s
			models[i] = PlayerModel.new(adapt_rules, i, w)
		(models[i] as PlayerModel).observe(sim)


func model(truck: int) -> PlayerModel:
	return models.get(truck, null) as PlayerModel if adapt else null
