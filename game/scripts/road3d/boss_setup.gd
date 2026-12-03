class_name BossSetup
extends RefCounted
## T-313: the campaign BOSS in an offline race: his truck copies the PLAYER's engine, turbo and exhaust with
## BossTuning.power_bonus more torque (always a little above the player, whatever he bought), his AI gets the boss
## profile (BotDriver.set_boss) and every part gets his colours (RivalDef.part_style: black/red with red LED and neon).
## Difficulty = Settings.boss_difficulty (Opcoes > Jogo). Only offline: online rivals are people and server bots.
## T-600: with the workshop on (progressao_desempenho) the boss no longer copies the engine: `copy_engine` = false and
## the race gives him the levels of RivalPerf (player level - 1 inside the stage band; the difficulty = -1/0/+1 level).


## Engine of the boss's sim truck: the player's descriptor (engine/turbo/exhaust/jake) + `bonus` torque.
static func engine(t: TruckSim, player_desc: Dictionary, bonus: float) -> void:
	var eng: EngineDef = load("res://data/engines/%s.tres" % player_desc.get("engine", "eng_i6_std")) as EngineDef
	var tur: TurboDef = load("res://data/engines/%s.tres" % player_desc.get("turbo", "turbo_none")) as TurboDef
	var exh: ExhaustDef = load("res://data/engines/%s.tres" % player_desc.get("exhaust", "exh_std")) as ExhaustDef
	t.engine.configure(eng, tur, exh, bool(player_desc.get("jake", false)))
	t.engine.max_torque *= 1.0 + maxf(bonus, 0.0)


## Applies the whole boss setup to grid slot `t` driven by `bot`. Returns the tuning values used.
static func apply(t: TruckSim, bot: BotDriver, player_desc: Dictionary, level: int, copy_engine: bool = true) -> Dictionary:
	var p: Dictionary = BossTuning.current().params(level)
	if copy_engine:
		engine(t, player_desc, float(p["power_bonus"]))
	else:
		p["power_bonus"] = 0.0
	bot.set_boss(p)
	return p
