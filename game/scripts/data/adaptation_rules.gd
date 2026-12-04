class_name AdaptationRules
extends Resource
## T-604 (PROMPT 32 Parte 2, docs/CORRIDA_E_CHEFES.md secao 2): what the rivals learn from the PLAYER'S RECENT driving
## (PlayerModel, sliding window of 1 s buckets) and the caps/forgetting of each reaction. data/ai/adaptation.tres.
## Only the past: every count comes from what already happened (the state of the previous tick), never from a command
## before it happens. A pattern switches a reaction on; the reaction stays `forget_*` s after the pattern stops.

const PATH := "res://data/ai/adaptation.tres"

@export var window_s: int = 30                 # buckets of 1 s
@export var window_boss_s: int = 40            # bosses and "Chefao" look further back
@export var near_m: float = 60.0               # horn/Passing count only this close to a rival
@export var pass_look_m: float = 40.0          # overtakes (trucks and traffic) counted within this distance
## Thresholds (in the window)
@export var side_min_passes: int = 2           # side pattern: at least this many passes ...
@export var side_min_share: float = 0.7        # ... and this share on one side
@export var late_brake_min: int = 2            # hard brakes above the safe speed of the curve ahead
@export var late_brake_over: float = 1.05      # "above": speed > safe speed of the curve ahead x this
@export var horn_min_s: float = 4.0            # horn seconds near a rival (20 s window, horn_window_s) ...
@export var passing_min: int = 3               # ... or this many Passing presses
@export var horn_window_s: int = 20
@export var abrupt_min: int = 3                # 2 lane changes in less than abrupt_gap_s, this many times
@export var abrupt_gap_s: float = 1.5
@export var errors_min: int = 2                # traffic/obstacle hits, curve escapes
@export var stance_share: float = 0.65         # attacker/defender: share of the close time spent behind / ahead
@export var stance_min_s: float = 6.0          # ... with at least this much close time in the window
## Caps (x RivalBehavior.adapt_scale x difficulty adapt_frac)
@export var side_react_mult: float = 0.5       # reaction to a signal on the player's favourite side x this
@export var horn_aggr_add: float = 0.3         # hot temper: + aggression
@export var horn_error_mult: float = 1.5       # hot temper: x mistake chance
@export var abrupt_lateral_m: float = 0.5      # keeps this much more lateral room before pairing (no pressing)
@export var attacker_defend_s: float = 2.0     # the player attacks a lot: defend interval (floor DisputeRules.defend_min_s)
## Forgetting (s after the pattern stops; x RivalBehavior.forget_mult)
@export var forget_side_s: float = 15.0
@export var forget_late_s: float = 20.0
@export var forget_horn_s: float = 15.0
@export var forget_abrupt_s: float = 15.0
@export var forget_errors_s: float = 10.0
@export var forget_stance_s: float = 20.0


static func current() -> AdaptationRules:
	return load(PATH) as AdaptationRules if ResourceLoader.exists(PATH) else AdaptationRules.new()
