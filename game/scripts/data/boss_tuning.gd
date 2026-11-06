class_name BossTuning
extends Resource
## T-313: how hard a campaign BOSS drives (data/campaign/boss_tuning.tres), one value per difficulty of
## Opcoes > Jogo > Dificuldade dos chefes (0 Facil, 1 Normal, 2 Dificil). The boss's truck copies the PLAYER's engine,
## turbo and exhaust and gets `power_bonus` more torque (always a bit above the player); his AI pairs up more often,
## closes the lane for longer, cuts in front after passing and uses Passing (boost) when the player is just ahead.
## Numbers = PROPOSAL (docs/BALANCEAMENTO.md, T-313).

const PATH := "res://data/campaign/boss_tuning.tres"

@export var power_bonus: PackedFloat32Array = PackedFloat32Array([0.04, 0.10, 0.16])
@export var speed_fraction: PackedFloat32Array = PackedFloat32Array([0.95, 0.99, 1.0])
@export var duel_chance: PackedFloat32Array = PackedFloat32Array([0.7, 0.95, 1.0])
@export var press_every_min: PackedFloat32Array = PackedFloat32Array([2.0, 1.4, 1.0])
@export var press_every_max: PackedFloat32Array = PackedFloat32Array([3.4, 2.4, 1.8])
@export var press_time: PackedFloat32Array = PackedFloat32Array([1.4, 1.8, 2.2])
@export var react_delay: PackedFloat32Array = PackedFloat32Array([0.35, 0.2, 0.1])
@export var start_grace: PackedFloat32Array = PackedFloat32Array([8.0, 6.0, 5.0])
@export var cut_in_chance: PackedFloat32Array = PackedFloat32Array([0.35, 0.65, 0.9])
@export var boost_gap_m: float = 45.0          # uses Passing when the player is ahead by less than this
@export var cut_in_gap: Vector2 = Vector2(6.0, 34.0)   # boss ahead of the player by this much (m): cuts into his lane


static func current() -> BossTuning:
	return load(PATH) as BossTuning if ResourceLoader.exists(PATH) else BossTuning.new()


## Plain values for BotDriver.set_boss (the sim never reads Settings).
func params(level: int) -> Dictionary:
	var i: int = clampi(level, 0, 2)
	return {"speed_fraction": speed_fraction[i], "duel_chance": duel_chance[i],
		"press_every": Vector2(press_every_min[i], press_every_max[i]), "press_time": press_time[i],
		"react_delay": react_delay[i], "start_grace": start_grace[i], "cut_in_chance": cut_in_chance[i],
		"boost_gap_m": boost_gap_m, "cut_in_gap": cut_in_gap, "power_bonus": power_bonus[i]}
