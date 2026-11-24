class_name EcoGame
extends RefCounted
## T-434: the bridge between GameState (the offline profile) and the economy module. Every function checks its switch
## (EconomyFlags): with it off it returns exactly what the game did before T-434, so the call sites can always call
## here. `gs` = the GameState node (or a GameState instance on the server: same methods). Numbers come from
## EconomyParams; the rules from Economy / FuelTank / RepairQueue / ClockGuard (pure).



static func on(flag: String) -> bool:
	return EconomyFlags.is_on(flag)


static func params() -> EconomyParams:
	return EconomyParams.current()


## Effective time for the economy (clock guard applied), unix s.
static func now(gs: Object) -> int:
	return EcoProfile.now(gs.profile, params())


# ---------------------------------------------------------------- prices (curva_preco)

static func part_price(d: PartDef) -> int:
	if d == null:
		return 0
	if not on("curva_preco"):
		return d.price
	return Economy.part_price(d.price, String(d.rarity), params())


static func mech_price(base: int) -> int:
	return Economy.mech_price(base, params()) if on("curva_preco") else base


static func body_price(base: int) -> int:
	return Economy.body_price(base, params()) if on("curva_preco") else base


## Resale value of an owned part: 50% of what was paid (parts bought before T-434: of the old price).
static func sell_value(gs: Object, d: PartDef) -> int:
	if d == null:
		return 0
	if Wallet.part_from_gems(gs.profile, String(d.id)):   # T-489: gems never become yen (a gem part is not sold)
		return 0
	if not on("curva_preco"):
		return int(float(d.price) * 0.5)
	var own: Dictionary = (gs.profile["owned"] as Dictionary).get(String(d.id), {}) as Dictionary
	return Economy.sell_value(int(own.get("paid", d.price)), params())


static func start_money() -> int:
	return (params() if on("curva_preco") else EconomyParams.old()).start_money


static func quick_freight() -> int:
	return (params() if on("curva_preco") else EconomyParams.old()).quick_freight


## Destaque a Campaign stage asks for (0 = none / switch off).
static func stage_min_destaque(stage_id: String) -> int:
	return int(params().stage_min_destaque.get(stage_id, 0)) if on("curva_preco") else 0


static func stage_reward_money(money: int) -> int:
	return roundi(float(money) * params().stage_reward_mult) if on("curva_preco") else money


## Value shown on a contract of the freight board (new economy: x0.3 and the route's fatigue today).
static func contract_value(gs: Object, c: Dictionary) -> int:
	var base: int = int(c.get("reward", 0))
	if not on("curva_preco"):
		return base
	var p: EconomyParams = params()
	var f: int = Economy.freight_of(base, p)
	return int(float(f) * Economy.repeat_mult(EcoProfile.runs_today(gs.profile, String(c.get("route", "")), now(gs)), p))


## Fatigue of a route today (1.0 = fresh). Switch off: always 1.
static func route_fatigue(gs: Object, route_id: String) -> float:
	if not on("curva_preco"):
		return 1.0
	return Economy.repeat_mult(EcoProfile.runs_today(gs.profile, route_id, now(gs)), params())


# ---------------------------------------------------------------- truck level (estrelas)

static func level(gs: Object) -> int:
	return Economy.truck_level(int(gs.destaque()), params()) if on("estrelas") else 1


# ---------------------------------------------------------------- fuel (combustivel)

## {on, amount, tank, next_s, full_s}
static func fuel(gs: Object) -> Dictionary:
	if not on("combustivel"):
		return {"on": false, "amount": 0, "tank": 0, "next_s": 0, "full_s": 0}
	var p: EconomyParams = params()
	var t: int = now(gs)
	var st: Dictionary = EcoProfile.fuel(gs.profile)
	return {"on": true, "amount": FuelTank.amount(st, t, p), "tank": p.fuel_tank,
		"next_s": FuelTank.seconds_to_next(st, t, p), "full_s": FuelTank.seconds_to_full(st, t)}


## Can a race of this kind start? {ok, wait_s}. Quick races never need fuel (the free way out).
static func race_gate(gs: Object, kind: String) -> Dictionary:
	var f: Dictionary = fuel(gs)
	if not bool(f["on"]) or kind == "quick" or int(f["amount"]) > 0:
		return {"ok": true, "wait_s": 0}
	return {"ok": false, "wait_s": int(f["next_s"])}


## Right before a race (menu): free road repair of engine/steering and 1 unit of fuel (freight/stage).
## Returns false if there is no fuel (the race must not start). Saves the profile when it changes something.
static func before_race(gs: Object, kind: String) -> bool:
	var changed: bool = road_repair(gs)
	if on("combustivel") and kind != "quick":
		if not FuelTank.spend(EcoProfile.fuel(gs.profile), now(gs), params()):
			if changed:
				gs.save_profile()
			return false
		changed = true
	if changed:
		gs.save_profile()
	return true


# ---------------------------------------------------------------- repair (reparo_tempo)

static func road_repair(gs: Object) -> bool:
	if not on("reparo_tempo"):
		return false
	var changed: bool = false
	var sys: Dictionary = gs.profile["systems"]
	for s in ["engine", "steering"]:
		var h: float = float(sys.get(s, 100.0))
		var nh: float = Economy.road_repair(h, params())
		if nh > h:
			sys[s] = nh
			changed = true
	return changed


## Part `id` is in the repair shop now (out of the truck)?
static func in_shop(gs: Object, id: String) -> bool:
	if not on("reparo_tempo"):
		return false
	var own: Variant = (gs.profile["owned"] as Dictionary).get(id, null)
	return own is Dictionary and RepairQueue.in_shop(own, now(gs))


## Damage of a part, 0..1 (1 = broken; mural = scratch).
static func part_missing(gs: Object, id: String) -> float:
	var d: PartDef = gs.part(id)
	var own: Variant = (gs.profile["owned"] as Dictionary).get(id, null)
	if d == null or not (own is Dictionary):
		return 0.0
	if d.durability <= 0.0:
		return clampf(float((own as Dictionary).get("scratch", 0.0)), 0.0, 1.0)
	if bool((own as Dictionary).get("broken", false)):
		return 1.0
	return clampf(1.0 - float((own as Dictionary).get("dur", d.durability)) / d.durability, 0.0, 1.0)


## Pay-now repair cost (new: price x damage x 0,3; old: GameState's own formula).
static func paid_repair_cost(gs: Object, id: String) -> int:
	var d: PartDef = gs.part(id)
	if d == null or not gs.owns(id) or in_shop(gs, id):
		return 0
	return Economy.repair_paid_cost(part_price(d), part_missing(gs, id), d.durability <= 0.0, params())


static func system_repair_cost(health: float, system: String) -> int:
	return Economy.system_repair_cost(system, health, params())


## Minutes the free repair of part `id` takes.
static func repair_minutes(gs: Object, id: String) -> float:
	var d: PartDef = gs.part(id)
	if d == null:
		return 0.0
	return Economy.repair_minutes(String(d.rarity), d.price, part_missing(gs, id), params())


## Sends the part to the free shop (queue). Returns the instant it is ready (0 = nothing to do).
static func repair_free(gs: Object, id: String) -> int:
	var d: PartDef = gs.part(id)
	if not on("reparo_tempo") or d == null or not gs.owns(id) or in_shop(gs, id):
		return 0
	var mins: float = repair_minutes(gs, id)
	if mins <= 0.0:
		return 0
	var n: int = mechanics(gs)                       # T-496: VIP = 2nd mechanic (1 without: the T-434 queue)
	RepairQueue.fit_mechanics(gs.profile["owned"], n, now(gs))
	return RepairQueue.enqueue(gs.profile["owned"], id, mins, d.durability, now(gs), n)


## T-496: mechanics working in the free shop for this profile (VIP 2, otherwise 1).
static func mechanics(gs: Object) -> int:
	return VipState.mechanics(gs.profile)


## Damaged parts not yet in the shop, shortest job first.
static func damaged_parts(gs: Object) -> Array[String]:
	var out: Array[String] = []
	for id in gs.profile["owned"]:
		if part_missing(gs, String(id)) > 0.0 and not in_shop(gs, String(id)) and gs.part(String(id)) != null:
			out.append(String(id))
	out.sort_custom(func(a: String, b: String) -> bool: return repair_minutes(gs, a) < repair_minutes(gs, b))
	return out


## Shop jobs still running [{id, ready_at, left_s}] (also tidies finished ones).
static func shop_jobs(gs: Object) -> Array:
	if not on("reparo_tempo"):
		return []
	var t: int = now(gs)
	RepairQueue.collect(gs.profile["owned"], t)
	RepairQueue.fit_mechanics(gs.profile["owned"], mechanics(gs), t)   # T-496: the VIP ended = 1 mechanic again
	return RepairQueue.jobs(gs.profile["owned"], t)


# ---------------------------------------------------------------- race payment

## Context of the race for Economy.settle (kind: freight | stage | quick).
static func race_ctx(gs: Object, kind: String, route_id: String, base_freight: int) -> Dictionary:
	var t: int = now(gs)
	return {"kind": kind, "route_id": route_id, "base_freight": base_freight,
		"runs_today": EcoProfile.runs_today(gs.profile, route_id, t),
		"wins_today": EcoProfile.wins_today(gs.profile, t), "level": level(gs)}


## Settles an OFFLINE race result before GameState.apply_race_result credits it (online: the server decides, P64).
## curva_preco on: the whole new payment (Economy.settle). Only estrelas on: the old payment + the level bonus.
## Then notes the race in today's counters. What `res` says after this is exactly what gets credited.
static func settle(gs: Object, res: Dictionary, ctx: Dictionary) -> void:
	var p: EconomyParams = params()
	if on("curva_preco"):
		Economy.settle(res, ctx, p)
	elif on("estrelas") and String(res.get("outcome", "win")) == "win" and String(ctx.get("kind", "")) != "quick":
		var lv: int = int(ctx.get("level", 1))
		var bonus: int = roundi(float(res.get("freight", 0)) * (Economy.level_mult(lv, p) - 1.0))
		if bonus > 0:
			res["level_bonus"] = bonus
			res["level"] = lv
			res["pay"] = int(res.get("pay", 0)) + bonus
	if on("curva_preco") or on("estrelas") or on("combustivel"):
		EcoProfile.note_race(gs.profile, String(ctx.get("kind", "")), String(ctx.get("route_id", "")),
			String(res.get("outcome", "")), int(res.get("pay", 0)), now(gs))


## T-436: "the crashes cost: ¥X of cargo + N parts in the shop (~Y)" on the result screen (reparo_tempo on).
## Call AFTER settle (cargo_loss_yen = the receipt's cargo line) and BEFORE GameState.apply_race_result (the profile
## still has the parts as they were before the race). Writes res["eco_crash"] = {cargo_yen, parts, minutes}.
static func note_crash_cost(gs: Object, res: Dictionary, truck: TruckSim) -> void:
	if not on("reparo_tempo") or truck == null:
		return
	var owned: Dictionary = gs.profile["owned"]
	var changes: Array = []
	for lp in truck.loadout:
		var id: String = String(lp["id"])
		var d: PartDef = gs.part(id)
		var own: Variant = owned.get(id, null)
		if d == null or not (own is Dictionary) or float(lp["max"]) <= 0.0 or d.durability <= 0.0:
			continue
		var before: float = 1.0 if bool((own as Dictionary).get("broken", false)) \
				else clampf(1.0 - float((own as Dictionary).get("dur", d.durability)) / d.durability, 0.0, 1.0)
		var after: float = 1.0 if bool(lp["broken"]) else clampf(1.0 - float(lp["dur"]) / float(lp["max"]), 0.0, 1.0)
		changes.append([String(d.rarity), d.price, before, after])
	var scuff: float = DamageModel.MURAL_SCRATCH_PER_HIT * truck.side_scuff   # same rule as apply_race_result
	if scuff > 0.0:
		for d in gs.installed_part_defs():
			if d.durability <= 0.0 and owned.get(String(d.id), null) is Dictionary:
				var s0: float = clampf(float((owned[String(d.id)] as Dictionary).get("scratch", 0.0)), 0.0, 1.0)
				changes.append([String(d.rarity), d.price, s0, minf(s0 + scuff, 1.0)])
	var shop: Dictionary = Economy.crash_shop(changes, params())
	res["eco_crash"] = {"cargo_yen": maxi(int(res.get("cargo_loss_yen", 0)), 0), "parts": int(shop["parts"]),
		"minutes": float(shop["minutes"])}


## Text "12 min" / "1 h 05 min" for a wait in seconds.
static func wait_text(seconds: int) -> String:
	var m: int = maxi(ceili(float(seconds) / 60.0), 0)
	if m < 60:
		return Tr.t("eco.min", [m])
	return Tr.t("eco.hour_min", [m / 60, "%02d" % (m % 60)])
