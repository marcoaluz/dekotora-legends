class_name DisputeRules
extends Resource
## T-604 (PROMPT 32 Parte 2, docs/CORRIDA_E_CHEFES.md secoes 1 e 3): the "disputa ate o fim" states of the rivals
## (CRUISE, CHASE, DRAFT, ATTACK, DEFEND, RECOVER, BLOCK) and the difficulty table. data/ai/dispute.tres. Pure numbers:
## DisputeBrain (sim) reads them; nothing here touches the physics (rule C: the same truck, the same engine limiter).
## Index of the difficulty arrays: 0 Facil, 1 Normal, 2 Dificil, 3 Chefao.

const PATH := "res://data/ai/dispute.tres"

## What a driver sees: the player up to `vis_ahead_m` ahead and `mirror_m` behind (mirror). Nothing beyond, nothing future.
@export var vis_ahead_m: float = 250.0
@export var mirror_m: float = 60.0
@export var draft_gap: Vector2 = Vector2(8.0, 60.0)     # DRAFT: player this far ahead (m, tail to nose)
@export var attack_gap_m: float = 18.0                  # ATTACK: closer than this behind the player (x lerp by aggression)
@export var attack_gap_aggr: float = 10.0               # + this much for aggression 1.0
@export var attack_signal_s: float = 0.5                # signal (and Passing for the aggressive) before pulling out
@export var attack_give_up: int = 2                     # closed this many times: gives up attacking for attack_cool_s
@export var attack_cool_s: float = 6.0
@export var defend_gap: Vector2 = Vector2(4.0, 30.0)    # DEFEND: the player this far behind (m, his nose to my tail)
@export var defend_min_s: float = 2.0                   # floor of the defend interval (adaptation can lower it to this)
@export var recover_s: float = 5.0                      # RECOVER after being passed ("raiva"): max risk
@export var pressure_m: float = 15.0                    # someone this close behind = under pressure (errors, HUD)
@export var pressured_pace: float = 1.0                 # pace when the player is in the mirror (does not relax)
@export var chase_curve_floor: float = 1.0              # when fighting: at least the safe curve speed (+ risk)
@export var error_curve_min: float = 0.004              # curvature that counts as "a curve" for mistakes
@export var error_brake_mult: float = 0.82              # mistake "brakes early": curve speed x this, for error_time_s
@export var error_wide_add: float = 0.12                # mistake "runs wide": + this over the safe speed, for error_time_s
@export var error_time_s: float = 1.4
@export var error_cool_s: float = 4.0                   # at most one mistake per this many s
@export var weave_min_s: float = 2.5                    # Ren: at least this between two weave moves
## Difficulty table (docs/CORRIDA_E_CHEFES.md secao 3). Only decisions; never physics, attributes or grip.
## cruise_pace: pedal while NOT fighting (DisputeState.cruise_cap; wired in T-621, before it was not read). Measured: almost
## no effect (the curves, not the top speed, set the pace), kept as approved.
@export var cruise_pace: PackedFloat32Array = PackedFloat32Array([0.72, 0.86, 0.97, 1.0])
@export var chase_risk: PackedFloat32Array = PackedFloat32Array([0.0, 0.03, 0.06, 0.08])   # cap of the profile's risk
@export var persistence_frac: PackedFloat32Array = PackedFloat32Array([0.6, 1.0, 1.0, 1.0])
@export var adapt_frac: PackedFloat32Array = PackedFloat32Array([0.0, 0.5, 1.0, 1.0])
@export var error_mult: PackedFloat32Array = PackedFloat32Array([1.6, 1.0, 0.6, 0.6])
@export var react_s: PackedFloat32Array = PackedFloat32Array([0.7, 0.35, 0.15, 0.1])
## chefes_personalidade, workshop OFF: the boss copies the player's engine + this (by difficulty) + BossProfile.power_add.
## (The old BossTuning.power_bonus +4/10/16% made up for the 0,6-1,9 t of extra parts he carried; now his parts weigh what
## the player's weigh, so the bonus is the boss's own, small, and the difficulty comes mostly from how he drives.)
## T-606: Facil -5% (Marco, 2026-12-04; was -4%). Normal/Dificil/Chefao unchanged.
@export var boss_power_diff: PackedFloat32Array = PackedFloat32Array([-0.05, 0.0, 0.04, 0.06])
## T-621 (etapa 3): how hard the rival FIGHTS, by difficulty (only decisions: never above his own truck, rule C).
##   fight_ease    x the pedal and x the curve tolerance while fighting (chasing you, or holding you off with you in
##                 his mirror). Facil: he drives the fight less hard (lifts earlier, enters the curves with room).
##   aggr_mult     x the profile's aggression (attack distance, Passing when attacking).
##   defense_mult  x the profile's lane defense (chance of closing the door) ...
##   defend_cap    ... and at most this many door closings per approach.
@export var fight_ease: PackedFloat32Array = PackedFloat32Array([0.93, 1.0, 1.0, 1.0])
@export var aggr_mult: PackedFloat32Array = PackedFloat32Array([0.6, 1.0, 1.0, 1.0])
@export var defense_mult: PackedFloat32Array = PackedFloat32Array([0.5, 1.0, 1.0, 1.0])
@export var defend_cap: PackedInt32Array = PackedInt32Array([1, 9, 9, 9])
##   lead_duel_slow 1 = ahead of you in the fight, he may still lift (down to 80%) to stay alongside you in a duel (the old
##                 T-156 duel); 0 = he never lifts for that: alongside, he presses but keeps his pace.
@export var lead_duel_slow: PackedFloat32Array = PackedFloat32Array([1.0, 1.0, 1.0, 1.0])
@export var defend_closing_mps: float = 0.5             # DEFEND only when the player is coming up (faster than me by this)...
@export var defend_close_m: float = 12.0                # ... or already this close behind
## T-606: when the rival SAYS something (voice only; DisputeBrain._voice_marks, DisputeVoice). Never a decision.
@export var chase_call_m: float = 40.0                  # the player ahead pulled out of contact: "chase_start"
@export var chase_call_cool_s: float = 20.0
@export var lost_contact_m: float = 60.0                # lost the player ahead (this far, this long)...
@export var lost_contact_s: float = 3.0
@export var regained_m: float = 15.0                    # ... and back on his tail: "recovered_contact"
@export var risk_call: float = 0.05                     # passed in a curve with at least this curve tolerance: "risk_taken"
@export var shove_mass_ratio: float = 1.15              # side contact, heavier than the other by this: "shove_given"
@export var shove_min_dv: float = 1.5                   # m/s of the contact (lighter touches say nothing)
@export var reward_mult: PackedFloat32Array = PackedFloat32Array([1.0, 1.0, 1.0, 1.0])     # hook only (economy decides later)


static func current() -> DisputeRules:
	return load(PATH) as DisputeRules if ResourceLoader.exists(PATH) else DisputeRules.new()


func at(arr: PackedFloat32Array, difficulty: int, fallback: float) -> float:
	return arr[clampi(difficulty, 0, arr.size() - 1)] if not arr.is_empty() else fallback
