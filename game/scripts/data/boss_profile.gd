class_name BossProfile
extends Resource
## T-604 (PROMPT 32 Parte 2, docs/CORRIDA_E_CHEFES.md secao 8): personality of a campaign BOSS, keyed by the rival id
## (data/ai/bosses/<rival_id>.tres). Only with the switch `chefes_personalidade` on (EconomyFlags); off = the boss of
## before (BossSetup of T-313/T-600), bit for bit.
##   - the TRUCK: he races with the model that appears on screen (BodyDef of his level: mass, length, agility, torque) and
##     his decorative parts weigh what the PLAYER's weigh (question 6). On top, the FIXED attributes of his truck below
##     (rule C: they never change during the race; nobody gets better in everything: each gain has a cost).
##   - the BEHAVIOUR of each level (Level 2 / rematch changes how he drives, not his weight) and the texts of the duel intro
##     and the Diary (nickname, hint, signature, weakness: i18n keys).
##   - the reward HOOK (data only; the shop/economy link comes with PROMPT 28).

const DIR := "res://data/ai/bosses/"

@export var rival_id: StringName
@export var style_key: String = ""            # nickname of the style ("O muro"), i18n
@export var hint_key: String = ""             # hint in the duel intro / Diary, i18n
@export var signature_key: String = ""        # what he does (readable), i18n
@export var weakness_key: String = ""         # how to beat him (shown in full in the Diary after a win), i18n
@export var behavior_n1: RivalBehavior = null
@export var behavior_n2: RivalBehavior = null # null = the Level 1 one (single-level bosses)
## Fixed attributes of his truck (1 / 0 = the model as it is)
@export var top_speed_mult: float = 1.0       # top speed of his engine limiter (light trucks a little higher)
@export var grip_mult: float = 1.0            # tyres (curve limit)
@export var rain_grip_mult: float = 1.0       # extra grip factor when the stage rains (Reika Nakamura's weakness)
@export var damage_mult: float = 1.0          # damage taken (heavy/tough < 1 < light/fragile)
@export var brake_mult: float = 1.0           # service brake (a heavy truck that brakes badly < 1)
@export var escape_add: float = 0.0           # stability at the curve limit (+ = loses the lane later)
@export var draft_range_m: float = 28.0       # slipstream he gives to who is behind him (frontal area; 28 = everyone today)
## Engine with the workshop OFF (he copies the player's engine + BossTuning.power_bonus): + this per level [N1, N2].
## With the workshop ON the level comes from RivalPerf (PROMPT 31 formula, untouched).
@export var power_add: PackedFloat32Array = PackedFloat32Array([0.0, 0.0])
## + top speed of the limiter by level (the Level 2 truck is the "new claws" of the rematch; power alone does not help on
## the long straights, where both run at the limiter).
@export var top_speed_add: PackedFloat32Array = PackedFloat32Array()
## Hint shown in the intro with 3 bars (0..1): acceleration, curve, weight. Read by the UI only.
@export var bars: Vector3 = Vector3(0.5, 0.5, 0.5)
## Reward hook (PROMPT 28; NOT wired to the shop/economy): {"kit": id, "part": id, "title": key, "frame": id, "diary": key}.
@export var reward_hook: Dictionary = {}


static func find(rival_id: StringName) -> BossProfile:
	var path: String = DIR + "%s.tres" % String(rival_id)
	return load(path) as BossProfile if ResourceLoader.exists(path) else null


## Behaviour of the level (1 or 2). Level 2 without its own = Level 1.
func behavior(level: int) -> RivalBehavior:
	if level >= 2 and behavior_n2 != null:
		return behavior_n2
	return behavior_n1 if behavior_n1 != null else RivalBehavior.new()


func top_speed_add_for(level: int) -> float:
	if top_speed_add.is_empty():
		return 0.0
	return top_speed_add[clampi(level - 1, 0, top_speed_add.size() - 1)]


func power_add_for(level: int) -> float:
	if power_add.is_empty():
		return 0.0
	return power_add[clampi(level - 1, 0, power_add.size() - 1)]
