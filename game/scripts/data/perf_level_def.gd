class_name PerfLevelDef
extends Resource
## T-600 (PROMPT 31, Parte 2): ONE level of ONE workshop category ("Oficina com niveis", docs/PROGRESSAO.md).
## File: data/performance/<category>_n<level>.tres. Level 1 = factory (free). Every number of the level lives here
## (nothing in the code): price, the stage that unlocks it and the effect on the truck. PerfApply reads it (the single
## point that applies the levels to a TruckSim, the same on the client and on the server).
## A field that the category does not use keeps its neutral value (1.0 multiplier, 0.0 addition, "" id).

@export var category: StringName = &""          # tires | engine | turbo | brakes | suspension | chassis
@export var level: int = 1
@export var name_key: String = ""                # i18n key of the level name ("perf.tires.n3" = "Pneu esportivo")
## Base price in yen (like every .tres: EcoGame.mech_price multiplies by the new economy curve when curva_preco is on).
@export var price: int = 0
## Campaign stage that must be won before buying this level (switch progressao_travas_campanha). "" = no lock.
@export var lock_stage: String = ""
## Engine level: the EngineDef used (torque, redline, weight). "" = the descriptor's engine is not touched.
@export var engine_id: String = ""
## Turbo level: the TurboDef used (gain, lag, minimum rpm). "" = not touched.
@export var turbo_id: String = ""
## Tyres: grip multiplier (curve limit, lane change authority, curve warning; the bot reads the same grip()).
@export var grip_mult: float = 1.0
## Brakes: service brake force multiplier and the engine brake (jake_brake) from this level on.
@export var brake_mult: float = 1.0
@export var jake: bool = false
## Suspension ("forgives the error"): + on the ratio where the truck loses its lane (1,30 -> 1,40 at N5), multiplier of
## the outward slide while scrubbing and of the weight exponent of the lane change (less punishment of the weight).
@export var escape_add: float = 0.0
@export var slide_mult: float = 1.0
@export var lane_exp_mult: float = 1.0
## Chassis and protection: multiplier of the damage the truck takes (parts first, then engine/steering).
@export var damage_mult: float = 1.0
## Old mechanical items (owned_mech ids) that a profile from before the workshop turns into THIS level (save migration).
@export var legacy_ids: PackedStringArray = PackedStringArray()
