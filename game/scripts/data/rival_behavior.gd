class_name RivalBehavior
extends Resource
## T-604 (PROMPT 32 Parte 2, docs/CORRIDA_E_CHEFES.md secoes 1, 2 e 4): HOW a rival fights for the position. Only
## decisions: the truck, the engine and the physics never change here (rule C). Read by DisputeBrain (sim, pure).
## Files: data/ai/behavior_<id>.tres (4 common profiles) and the boss profiles (BossProfile.behavior_n1/n2).
## Values 0..1 unless noted.

@export var id: StringName
@export var aggression: float = 0.5         # attacks sooner (bigger attack gap), presses/pairs up more
@export var lane_defense: float = 0.5       # DEFEND: closes the door when the player comes up behind (0 = never)
@export var patience: float = 0.5           # behind slow traffic: STUCK_DELAY x lerp(0.35, 1.0, patience) when fighting
@export var draft_use: float = 0.5          # DRAFT: lines up behind the player to take his slipstream (0 = never)
@export var risk: float = 0.03              # extra over the safe curve speed when fighting (0 .. 0.08; costs scrub/escape)
@export var error_pressure: float = 0.3     # chance of a mistake per curve while pressured (brakes early / runs wide)
@export var horn_reaction: float = 0.0      # player's horn/Passing spam: -1 ignores, 0 neutral, +1 gets angry
## cold = ignores provocation; hot = horn makes him aggressive and sloppy; precise = keeps lateral distance (avoids contact);
## provoker = answers with horn/Passing; balanced = neutral.
@export var temperament: StringName = &"balanced"
@export var persistence_s: float = 30.0     # s chasing by race position OUT OF SIGHT before giving up (in sight: always)
@export var can_block: bool = false         # BLOCK: closes the lane the player signalled from further away (block_range_m)
@export var block_range_m: float = 24.0     # BLOCK reaction range (the plain mirror of the duel works at 24 m)
@export var defend_every_s: float = 3.0     # minimum s between two DEFEND moves (the time the player has to react)
@export var defend_moves: int = 1           # DEFEND moves per approach (racing's "one move" rule): after them he holds his
                                            # line until the player drops back out of the defend range or gets past
@export var adapt_scale: float = 1.0        # multiplies the adaptation caps (AdaptationRules); 0 = does not adapt
@export var forget_mult: float = 1.0        # multiplies the forgetting times (2 = slow to forget a pattern)
## Boss signature knobs (0/false = off). See BossProfile for the readable texts.
@export var outside_react_add_s: float = 0.0   # extra reaction (s) to a pass on the OUTSIDE of the curve (Daigo's weakness)
@export var both_sides: bool = false        # DEFEND alternates sides: also closes the lane the player is NOT in (Daigo N2)
@export var defend_inside: bool = false     # DEFEND keeps the inside of the next curve, pushing the player out (Reika Nakamura N2)
@export var punish_error_s: float = 0.0     # after a player's mistake: attacks at once during this window (Miyuki)
@export var weave: float = 0.0              # changes lane on his own to look for a gap while chasing (Ren), moves/s
## Second phase (Daichi): at `phase2_at` of the route (0 = none) the brain switches to `phase2` (rule in data, P32 4.2).
@export var phase2_at: float = 0.0
@export var phase2: RivalBehavior = null


## Profile used when a rival has none: the editor's `aggression` (0..1) becomes the aggression of "estradeiro".
static func from_aggression(a: float) -> RivalBehavior:
	var b: RivalBehavior = find(&"estradeiro")
	if b == null:
		b = RivalBehavior.new()
		b.id = &"estradeiro"
	b = b.duplicate() as RivalBehavior
	b.aggression = clampf(a, 0.0, 1.0)
	return b


## T-606 (editor de rivais, aba Comportamento): the fields a rival may adjust over his base profile
## (RivalDef.behavior_tweaks). "phase2_id" = the profile of the second phase ("" = none).
const TWEAKABLE: Array[String] = ["aggression", "lane_defense", "patience", "draft_use", "risk", "error_pressure",
	"horn_reaction", "persistence_s", "temperament", "can_block", "phase2_at", "phase2_id"]


## A copy of `base` with the editor's adjustments (empty = `base` itself, untouched: the race of before).
static func with_tweaks(base: RivalBehavior, tweaks: Dictionary) -> RivalBehavior:
	if tweaks.is_empty() or base == null:
		return base
	var b: RivalBehavior = base.duplicate() as RivalBehavior
	for k in tweaks:
		var key: String = String(k)
		if not key in TWEAKABLE:
			continue
		if key == "phase2_id":
			b.phase2 = find(StringName(String(tweaks[k]))) if String(tweaks[k]) != "" else null
		elif key == "temperament":
			b.temperament = StringName(String(tweaks[k]))
		elif key == "can_block":
			b.can_block = bool(tweaks[k])
		else:
			b.set(key, float(tweaks[k]))
	return b


const DIR := "res://data/ai/"
const COMMON: Array[StringName] = [&"estradeiro", &"esquentado", &"frio", &"bloqueador"]


static func find(id: StringName) -> RivalBehavior:
	var path: String = DIR + "behavior_%s.tres" % String(id)
	return load(path) as RivalBehavior if ResourceLoader.exists(path) else null


## Common profile of a bot without a fixed rival (quick race, online): picked by the seed (same on server and client).
static func for_seed(seed_: int) -> RivalBehavior:
	var id: StringName = COMMON[absi(seed_) % COMMON.size()]
	var b: RivalBehavior = find(id)
	return b if b != null else RivalBehavior.new()
