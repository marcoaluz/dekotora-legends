class_name EconomyParams
extends Resource
## T-434: every number of the economy, read by the pure functions of Economy / FuelTank / RepairQueue.
## Two files: res://data/economy/params.tres = the NEW economy approved by Marco (docs/ECONOMIA.md section 4, the
## "proposta" of docs/economia/parametros.json) and params_atual.tres = the numbers the game used before (kept to go
## back and to compare; with a switch off the game still runs its old code). Change balance here, never in code.

const PATH := "res://data/economy/params.tres"
const OLD_PATH := "res://data/economy/params_atual.tres"

@export_group("Pay")
@export var start_money: int = 20000                  # new profiles (curva_preco on)
@export var freight_mult: float = 0.3                 # route freight and contract value x this
@export var freight_round: int = 50                   # contract values are multiples of this
@export var position_bonus_win: float = 0.2           # 1st place: + this x freight
@export var fame_per_destaque: float = 0.1            # Fame of a win = base of the route + Destaque x this + ...
@export var fame_base_win: Dictionary = {"kanto_1_coast": 6, "kanto_2_viaduct": 9, "kanto_3_mountain": 12}
@export var fame_base_default: int = 6                # route not in fame_base_win
@export var fame_per_overtake: float = 1.0
@export var fame_loss: int = 2                        # Fame of a defeat
@export var fame_to_yen: int = 20                     # Fame bonus in yen per point
@export var loss_pay: float = 0.25                    # defeat within the deadline: this x (freight - spoiled cargo)
@export var timeout_pay: float = 0.0                  # deadline blown: this x (freight - spoiled cargo)
@export var combo_yen_per_point: int = 60
@export var combo_max: int = 3000
@export var daily_bonus_wins: int = 4                 # races pay freight x daily_bonus_mult until N wins in the day
@export var daily_bonus_mult: float = 1.75
@export var repeat_step: float = 0.25                 # the same route again the same day: -25% each time...
@export var repeat_floor: float = 0.25                # ...down to 25%; resets at midnight
@export var stage_reward_mult: float = 0.5            # Campaign stage prize (money) x this
@export var stage_min_destaque: Dictionary = {"f03": 80, "f04": 120, "f05": 160, "f06": 180, "f07": 200, "f08": 220,
	"f09": 240, "f10": 260, "f11": 290, "f12": 330}
@export var quick_freight: int = 1500                 # quick race (free, no fuel)
@export var quick_fame_max: int = 2                   # Fame of a quick race win is at most this (0 on a defeat)

@export_group("Prices")
@export var price_mult_rarity: Dictionary = {"comum": 2.0, "incomum": 4.5, "rara": 8.0, "lendaria": 11.0}
@export var price_round: int = 500                    # new prices are multiples of this
@export var classic_common_below: int = 15000         # part without rarity: "comum" below this price, else "incomum"
@export var price_mult_mech: float = 4.0              # engines, turbos, exhausts, upgrades
@export var price_mult_body: float = 3.0              # paid truck models
@export var sell_fraction: float = 0.5                # resale = this x what was PAID (old parts: x the old price)

@export_group("Truck level")
@export var level_destaque_step: int = 40             # level = 1 + Destaque / this ...
@export var level_max: int = 6                        # ... up to this
@export var level_gain: float = 0.06                  # + this x (level - 1) on the freight

@export_group("Fuel")
@export var fuel_tank: int = 6                        # races in a full tank
@export var fuel_recharge_min: float = 60.0           # minutes of real time per unit

@export_group("Repair")
@export var repair_paid_factor: float = 0.3           # pay now: price x damage x this
@export var repaint_paid_factor: float = 0.2          # mural: price x scratch x this
@export var repair_minutes: Dictionary = {"comum": 30, "incomum": 60, "rara": 120, "lendaria": 240}
@export var repair_min_minutes: float = 5.0           # a light dent still takes at least this
@export var system_repair_price: Dictionary = {"engine": 12000, "steering": 8000}   # x damage (0..1)
@export var road_repair_free_to: float = 60.0         # engine/steering below this get raised to it, free, before a race

@export_group("Clock")
@export var clock_jump_tolerance_s: int = 120         # wall clock vs. monotonic clock disagreeing by more = "jump"


static var _cache: EconomyParams = null
static var _old: EconomyParams = null


## The approved (new) parameters, cached.
static func current() -> EconomyParams:
	if _cache == null:
		_cache = load(PATH) as EconomyParams if ResourceLoader.exists(PATH) else EconomyParams.new()
	return _cache


## The numbers the game used before T-434 (reference only).
static func old() -> EconomyParams:
	if _old == null:
		_old = load(OLD_PATH) as EconomyParams if ResourceLoader.exists(OLD_PATH) else EconomyParams.new()
	return _old
