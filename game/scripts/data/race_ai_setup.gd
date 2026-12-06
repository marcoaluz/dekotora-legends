class_name RaceAISetup
extends RefCounted
## T-604 (PROMPT 32 Parte 2): the ONE place that turns the switches into what the rivals of a race get, so the offline
## race (race_scene_3d), the server room and the measuring tools build exactly the same thing. Pure (no scene tree).
## Switches (data/economy/flags.tres, all OFF = the race of before, bit for bit):
##   ritmo_disputa        every rival bot gets a DisputeBrain (chase, draft, attack, defend, recover, block)
##   rivais_adaptativos   the brains read a PlayerModel of the human they fight (needs ritmo_disputa)
##   chefes_personalidade the boss races with the truck on screen (model physics, his parts weigh what the player's weigh,
##                        the fixed attributes of BossProfile) and fights with his own profile per level
##   dificuldade_ajustavel the difficulty table of DisputeRules follows Opcoes > "Dificuldade dos rivais" for ALL rivals
##                        (off: common rivals use their RivalDef.difficulty, bosses the boss difficulty, as before)
## The sim never reads the switches: whoever builds the race reads them here and hands plain objects to the sim.

## (corrida_cinematica and corrida_intensa of docs/CORRIDA_E_CHEFES.md get their switch when they are built.)
const FLAGS: Array[String] = ["ritmo_disputa", "rivais_adaptativos", "chefes_personalidade", "dificuldade_ajustavel"]


static func on(flag: String) -> bool:
	return EconomyFlags.is_on(flag)


## Shared context of one race (null when the dispute is off: nobody gets a brain).
static func context(difficulty: int, has_boss: bool) -> DisputeContext:
	if not on("ritmo_disputa"):
		return null
	var ctx := DisputeContext.new(on("rivais_adaptativos"), difficulty)
	ctx.boss_window = has_boss
	return ctx


## Difficulty row of the brain: the player's option for everyone (switch on) or the rival's own (off).
static func difficulty_for(rival_difficulty: int, option: int) -> int:
	return clampi(option, 0, 3) if on("dificuldade_ajustavel") else clampi(rival_difficulty, 0, 2)


## Profile of a common rival: its own (`behavior` of the RivalDef), the editor's aggression on "estradeiro" (migration:
## nothing lost) or, without a rival, one of the 4 common profiles by the seed (same on server and client).
static func behavior_for(rv: RivalDef, seed_: int) -> RivalBehavior:
	if rv == null:
		return RivalBehavior.for_seed(seed_)
	if rv.behavior != &"":
		var b: RivalBehavior = RivalBehavior.find(rv.behavior)
		if b != null:
			return RivalBehavior.with_tweaks(b, rv.behavior_tweaks)
	return RivalBehavior.with_tweaks(RivalBehavior.from_aggression(rv.aggression), rv.behavior_tweaks)


## T-606: a boss's profile of the level with the editor's adjustments of his RivalDef (none = BossProfile as it is).
static func boss_behavior(prof: BossProfile, level: int, rv: RivalDef) -> RivalBehavior:
	return RivalBehavior.with_tweaks(prof.behavior(level), rv.behavior_tweaks if rv != null else {})


## Gives `bot` a brain (no-op without a context). Returns the brain (or null).
## (The weather never reaches the sim, T-380: only the boss truck's fixed rain grip is applied here, in boss_truck.)
static func attach(bot: BotDriver, behavior: RivalBehavior, ctx: DisputeContext, seed_: int, difficulty: int = -1) -> DisputeBrain:
	if ctx == null or bot == null:
		return null
	var br := DisputeBrain.new(behavior, ctx, seed_)
	br.start_grace = float(bot._bp("start_grace", BotDriver.DUEL_START_GRACE))
	br.difficulty = difficulty
	bot.brain = br
	return br


## T-621 (etapa 3, question 3): the route's FIXED traffic groups (TrafficGroups), the same for everyone, behind
## `ritmo_disputa` (the switch of the fight to the end). Off = no group: the race of before, bit for bit.
static func fixed_traffic(route: RouteDef) -> Array[Dictionary]:
	if route == null or not on("ritmo_disputa"):
		return [] as Array[Dictionary]
	return TrafficGroups.sanitize(route.traffic_groups)


## T-606 (decision 4 of Marco, 2026-12-04): COMMON rivals too (route rival, quick race bots) carry decorative parts that
## weigh what the PLAYER's weigh, like the bosses. Behind `ritmo_disputa` (the switch of the common rivals' fight); off =
## their parts weigh as before. Online the bots keep their weight (several humans, no single reference).
static func light_rivals() -> bool:
	return on("ritmo_disputa")


## The decorative parts of `t` scaled so that, together, they weigh what the player's weigh (each part keeps its share,
## so a part that falls off weighs right); the engine and the cargo stay. Returns the player's parts kg.
static func match_parts_weight(t: TruckSim, player: TruckSim) -> float:
	var player_parts: float = maxf(player.mass - player.base_mass - player.cargo_kg - player.engine_kg, 0.0)
	var own: float = 0.0
	for p in t.loadout:
		if not bool(p.get("broken", false)):
			own += float(p["weight"])
	var k: float = player_parts / own if own > 0.0 else 0.0
	for p in t.loadout:
		p["weight"] = float(p["weight"]) * k
	t.set_mass(player_parts + t.engine_kg, t.cargo_kg)
	return player_parts


## chefes_personalidade: the boss's truck = the model of his level + his decorative parts weighing what the player's weigh
## + the engine (workshop off: the player's engine + DisputeRules.boss_power_diff + BossProfile.power_add of the level; on: the
## RivalPerf level, PROMPT 31 formula untouched) + the fixed attributes of BossProfile. Then BotDriver.set_boss as before.
## `built` = RivalTruck.build(level). Returns {"power_bonus", "perf_level", "parts_kg", "mass"} for the logs and tests.
static func boss_truck(t: TruckSim, bot: BotDriver, prof: BossProfile, level: int, built: Dictionary, player: TruckSim,
		player_desc: Dictionary, difficulty: int, perf_on: bool, stage_id: String, rain: bool) -> Dictionary:
	TruckConfig.apply(t, built["descriptor"])
	var player_parts: float = match_parts_weight(t, player)
	var p_tuning: Dictionary = BossSetup.apply(t, bot, player_desc, difficulty, false)
	var out: Dictionary = {"power_bonus": 0.0, "perf_level": 0, "parts_kg": player_parts}
	if perf_on:
		var blv: int = RivalPerf.boss_level(player_desc.get("perf", {}) as Dictionary, stage_id, difficulty)
		PerfApply.apply(t, PerfCatalog.uniform(blv))
		out["perf_level"] = blv
	else:
		var dr: DisputeRules = DisputeRules.current()
		var bonus: float = dr.at(dr.boss_power_diff, difficulty, 0.0) + (prof.power_add_for(level) if prof != null else 0.0)
		BossSetup.engine(t, player_desc, 0.0)
		t.engine.max_torque *= 1.0 + clampf(bonus, -0.3, 0.3)     # BossSetup.engine only adds (max 0): here it may be less
		var eng: EngineDef = load("res://data/engines/%s.tres" % player_desc.get("engine", "eng_i6_std")) as EngineDef
		var kg: float = eng.weight_kg if eng != null else t.engine_kg
		t.mass += kg - t.engine_kg
		t.engine_kg = kg
		out["power_bonus"] = bonus
	if prof != null:
		t.engine.top_speed_mult = prof.top_speed_mult + prof.top_speed_add_for(level)
		t.grip_mult *= prof.grip_mult * (prof.rain_grip_mult if rain else 1.0)
		t.damage_mult *= prof.damage_mult
		t.brake_mult *= prof.brake_mult
		t.escape_add += prof.escape_add
		t.draft_range = prof.draft_range_m
	out["mass"] = t.mass
	out["tuning"] = p_tuning
	return out
