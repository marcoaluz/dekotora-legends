class_name Economy
extends RefCounted
## T-434: the rules of the new economy (docs/ECONOMIA.md section 4) as PURE functions: numbers in, numbers out, every
## constant from an EconomyParams. No node, no Input, no profile access: the client, the tests and (later) the server
## (P64: the server decides money online) run the same code. The race simulation (scripts/sim/) is untouched: the
## result of RaceRules.build_result is "settled" here afterwards.


# ---------------------------------------------------------------- prices

## Rarity used by the price curve and the repair time. Parts without rarity (the classics) go by price; "raro" is a
## typo kept in one file (fender_checker_led).
static func rarity_of(rarity: String, base_price: int, p: EconomyParams) -> String:
	var r: String = "rara" if rarity == "raro" else rarity
	if r in ["comum", "incomum", "rara", "lendaria"]:
		return r
	return "comum" if base_price < p.classic_common_below else "incomum"


static func round_to(v: float, step: int) -> int:
	if step <= 1:
		return roundi(v)
	return roundi(v / float(step)) * step


## Shop price of a part: base price x multiplier of its rarity, rounded to price_round (same as the simulator).
static func part_price(base_price: int, rarity: String, p: EconomyParams) -> int:
	var r: String = rarity_of(rarity, base_price, p)
	return round_to(float(base_price) * float(p.price_mult_rarity.get(r, 1.0)), p.price_round)


static func mech_price(base_price: int, p: EconomyParams) -> int:
	return round_to(float(base_price) * p.price_mult_mech, p.price_round) if base_price > 0 else 0


static func body_price(base_price: int, p: EconomyParams) -> int:
	return round_to(float(base_price) * p.price_mult_body, p.price_round) if base_price > 0 else 0


## Resale: a fraction of what was PAID (so a part bought before the price curve does not sell for the new price).
static func sell_value(paid: int, p: EconomyParams) -> int:
	return int(float(paid) * p.sell_fraction)


# ---------------------------------------------------------------- earnings

## Freight of a contract/route under the new economy (x freight_mult, multiple of freight_round).
static func freight_of(base_freight: int, p: EconomyParams) -> int:
	return round_to(float(base_freight) * p.freight_mult, p.freight_round)


## Repeated route on the same day: 1st run 100%, then -repeat_step per run, never below repeat_floor.
static func repeat_mult(runs_today: int, p: EconomyParams) -> float:
	return maxf(p.repeat_floor, 1.0 - p.repeat_step * float(maxi(runs_today, 0)))


## Truck level (stars): 1 + Destaque / step, up to level_max.
static func truck_level(destaque: int, p: EconomyParams) -> int:
	return clampi(1 + maxi(destaque, 0) / maxi(p.level_destaque_step, 1), 1, maxi(p.level_max, 1))


static func level_mult(level: int, p: EconomyParams) -> float:
	return 1.0 + p.level_gain * float(maxi(level, 1) - 1)


## Progress toward the next level, 0..1 (1 = max level).
static func level_progress(destaque: int, p: EconomyParams) -> float:
	if truck_level(destaque, p) >= p.level_max:
		return 1.0
	var step: int = maxi(p.level_destaque_step, 1)
	return float(maxi(destaque, 0) % step) / float(step)


## Destaque missing for the next level (0 at the max level).
static func level_missing(destaque: int, p: EconomyParams) -> int:
	if truck_level(destaque, p) >= p.level_max:
		return 0
	var step: int = maxi(p.level_destaque_step, 1)
	return step - maxi(destaque, 0) % step


## Settles a race result with the new rules. `res` = RaceRules.build_result (+ StyleCombo: style_best). Overwrites
## freight, position_bonus, cargo_loss_yen, fame, style_bonus and pay, and writes `eco_lines` = the receipt lines
## ([i18n key, signed yen, args]) that ADD UP to pay (the result screen shows exactly what is credited).
## ctx: kind ("freight" | "stage" | "quick"), route_id, base_freight (old-economy freight of the race: contract value
## or route freight; ignored for quick), runs_today (earlier runs of this route today), wins_today, level (1 = no bonus).
static func settle(res: Dictionary, ctx: Dictionary, p: EconomyParams) -> void:
	var kind: String = String(ctx.get("kind", "freight"))
	var quick: bool = kind == "quick"
	var lines: Array = []
	var f0: int = p.quick_freight if quick else freight_of(int(ctx.get("base_freight", 0)), p)
	lines.append(["result.freight", f0, []])
	var f: int = f0
	if kind == "freight":
		var rm: float = repeat_mult(int(ctx.get("runs_today", 0)), p)
		var f1: int = int(float(f) * rm)
		if f1 != f:
			lines.append(["eco.line.repeat", f1 - f, [roundi(rm * 100.0)]])
		f = f1
	if not quick:
		var lv: int = maxi(int(ctx.get("level", 1)), 1)
		var f2: int = int(float(f) * level_mult(lv, p))
		if f2 != f:
			lines.append(["eco.line.level", f2 - f, [lv, roundi(p.level_gain * float(lv - 1) * 100.0)]])
		f = f2
		if int(ctx.get("wins_today", 0)) < p.daily_bonus_wins and p.daily_bonus_mult != 1.0:
			var f3: int = int(float(f) * p.daily_bonus_mult)
			if f3 != f:
				lines.append(["eco.line.daily", f3 - f, [p.daily_bonus_wins]])
			f = f3
	var outcome: String = String(res.get("outcome", "win"))
	var won: bool = outcome == "win"
	var loss: float = clampf(float(res.get("cargo_loss", 0.0)), 0.0, 1.0)
	var delivered: int = roundi(float(f) * (1.0 - loss))
	var fame: int = 0
	var pay: int = 0
	var pos_b: int = 0
	var fame_y: int = 0
	var combo: int = 0
	if delivered != f:
		lines.append(["result.cargo_row", delivered - f, []])
	if won:
		var base_fame: int = int(p.fame_base_win.get(String(ctx.get("route_id", "")), p.fame_base_default))
		fame = roundi(float(base_fame) + float(res.get("destaque", 0)) * p.fame_per_destaque
				+ float(res.get("overtakes", 0)) * p.fame_per_overtake)
		if quick:
			fame = mini(fame, p.quick_fame_max)
		pos_b = roundi(float(f) * p.position_bonus_win)
		fame_y = fame * p.fame_to_yen
		combo = mini(int(res.get("style_best", 0)) * p.combo_yen_per_point, p.combo_max)
		pay = delivered + pos_b + fame_y + combo
		lines.append(["result.position_bonus", pos_b, []])
		if fame_y > 0:
			lines.append(["result.fame_bonus", fame_y, [fame]])
		if combo > 0:
			lines.append(["result.style_bonus", combo, [int(res.get("style_best", 0))]])
	else:
		fame = 0 if quick else p.fame_loss
		var share: float = p.timeout_pay if outcome == "timeout" else p.loss_pay
		pay = roundi(float(f) * (1.0 - loss) * share)
		lines.append(["eco.line.loss_share" if outcome != "timeout" else "eco.line.timeout_share", pay - delivered,
			[roundi(share * 100.0)]])
	res["freight"] = f
	res["freight_base"] = f0
	res["cargo_loss_yen"] = f - delivered
	res["position_bonus"] = pos_b
	res["fame"] = fame
	res["style_bonus"] = combo
	res["pay"] = pay
	res["eco"] = true
	res["eco_kind"] = kind
	res["eco_lines"] = lines
	# hook "recover lost payment" (ad/gems, stub): what the spoiled cargo and a defeat cost on this race
	res["eco_lost_yen"] = maxi(f - delivered, 0) if won else maxi(f - pay, 0)


## Sum of receipt lines (must equal pay).
static func lines_total(lines: Array) -> int:
	var s: int = 0
	for l in lines:
		s += int((l as Array)[1])
	return s


# ---------------------------------------------------------------- repair

## Minutes of free (waiting) repair: by rarity; a dented part takes the damaged fraction of it (at least the minimum).
## `missing` = 0..1 (1 = broken or fully scratched).
static func repair_minutes(rarity: String, base_price: int, missing: float, p: EconomyParams) -> float:
	var full: float = float(p.repair_minutes.get(rarity_of(rarity, base_price, p), 60))
	var m: float = clampf(missing, 0.0, 1.0)
	if m <= 0.0:
		return 0.0
	return maxf(full * m, minf(p.repair_min_minutes, full))


## Paid (immediate) repair of a part. `price` = current shop price; mural = repaint (scratch).
static func repair_paid_cost(price: int, missing: float, is_mural: bool, p: EconomyParams) -> int:
	var f: float = p.repaint_paid_factor if is_mural else p.repair_paid_factor
	return roundi(float(price) * clampf(missing, 0.0, 1.0) * f)


static func system_repair_cost(system: String, health: float, p: EconomyParams) -> int:
	return roundi(float(p.system_repair_price.get(system, 0)) * (1.0 - clampf(health, 0.0, 100.0) / 100.0))


## T-436: what the crashes of one race cost in the free shop. `changes` = one entry per part (or mural) the race made
## worse: [rarity, base_price, missing_before, missing_after] (0..1). Returns {parts, minutes}: how many parts go to
## the shop and the free repair time of all of them (one mechanic: the times add up).
static func crash_shop(changes: Array, p: EconomyParams) -> Dictionary:
	var n: int = 0
	var mins: float = 0.0
	for c in changes:
		var a: Array = c as Array
		if float(a[3]) <= float(a[2]) + 0.0001:
			continue
		n += 1
		mins += repair_minutes(String(a[0]), int(a[1]), float(a[3]), p)
	return {"parts": n, "minutes": mins}


## Free road repair before a race: health below the floor goes up to it.
static func road_repair(health: float, p: EconomyParams) -> float:
	return maxf(health, p.road_repair_free_to)
