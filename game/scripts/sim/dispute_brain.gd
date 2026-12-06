class_name DisputeBrain
extends DisputeMoves
## T-604 (PROMPT 32 Parte 2, docs/CORRIDA_E_CHEFES.md secoes 1 e 2): the "disputa ate o fim" of ONE rival. Pure sim:
## it only DECIDES (pedal, curve tolerance, patience behind traffic, which lane, signal, Passing, horn) and BotDriver
## turns that into the same Commands a player sends. Never touches the truck, the engine limiter or the grip (rule C):
## pace 1.0 = the top speed of HIS OWN truck; extra curve speed costs scrub and can make him escape like anyone.
## States (one at a time, readable on the road): CRUISE, CHASE, DRAFT, ATTACK, DEFEND, RECOVER, BLOCK.
## Information: only what a driver has (the player within DisputeRules.vis_ahead_m ahead / mirror_m behind, his lane,
## signal, brake lamp, horn; his race position, like the HUD shows), read from the previous tick: no future, no commands.
## Deterministic: its own RandomNumberGenerator from the bot seed (BotDriver's sequence never changes because of it).
## Files: DisputeState (outputs, telemetry) <- DisputeMoves (attack, draft, defend, weave, mistakes) <- DisputeBrain (this).


## The human to fight: the nearest one still racing (a driver knows his race position; vision limits apply below).
func _prey(sim: RaceSim, index: int, me: TruckSim) -> int:
	var best: int = -1
	var best_d: float = INF
	for j in sim.trucks.size():
		var o: TruckSim = sim.trucks[j]
		if j == index or o.is_bot or o.finish_position > 0:
			continue
		var d: float = absf(o.z - me.z)
		if d < best_d:
			best_d = d
			best = j
	return best


func think(sim: RaceSim, driver: BotDriver, me: TruckSim, index: int, dt: float) -> void:
	_reset_outputs()
	ctx.update(sim)
	var b: RivalBehavior = _behavior_now(sim, me, index)
	_def_t -= dt
	_attack_cd -= dt
	_attack_cool -= dt
	_draft_cd -= dt
	_err_cd -= dt
	_err_t -= dt
	_weave_t -= dt
	_recover_t -= dt
	_horn_t -= dt
	_attack_pending -= dt
	cruise_cap = ctx.rules.at(ctx.rules.cruise_pace, _diff(), 1.0)
	prey = _prey(sim, index, me)
	if prey < 0 or sim.time < start_grace or me.finish_position > 0:
		state = State.CRUISE
		_prev_dz = NO_DZ
		return
	var r: DisputeRules = ctx.rules
	var diff: int = _diff()
	var p: TruckSim = sim.trucks[prey]
	var dz: float = p.z - me.z
	var model: PlayerModel = ctx.model(prey)
	var aggr: float = b.aggression * r.at(r.aggr_mult, diff, 1.0)          # T-621: Facil fights less aggressively
	var ease: float = r.at(r.fight_ease, diff, 1.0)
	var err_mult: float = r.at(r.error_mult, diff, 1.0)
	var a_scale: float = b.adapt_scale * r.at(r.adapt_frac, diff, 0.5) if model != null else 0.0
	if a_scale > 0.0:
		var adj: Vector2 = _adapt(sim, index, b, model, a_scale)
		aggr = clampf(aggr + adj.x, 0.0, 1.0)
		err_mult *= adj.y
	var cap_n: float = r.at(r.chase_risk, 1, 0.03)
	var risk_eff: float = clampf(b.risk + r.at(r.chase_risk, diff, cap_n) - cap_n, 0.0, 0.08)
	var margin_base: float = BotDriver.CURVE_MARGIN[driver.difficulty]
	var fight_margin: float = (maxf(margin_base, r.chase_curve_floor) + risk_eff) * ease
	var curve_ahead: float = _curve_ahead(sim, me, 120.0)
	if b.outside_react_add_s > 0.0 and absf(curve_ahead) > r.error_curve_min:
		react_add = b.outside_react_add_s                 # Daigo: a pass on the OUTSIDE of the curve surprises him
		react_add_side = -int(signf(curve_ahead))
	if b.can_block:
		mirror_range = b.block_range_m
	if dz > 0.0:
		_fight_behind(sim, driver, me, index, p, b, r, model, dz, aggr, fight_margin, margin_base, risk_eff, ease, dt)
	else:
		_fight_ahead(sim, driver, me, index, p, b, r, dz, err_mult, curve_ahead, margin_base, ease)
	_voice_marks(sim, index, me, p, r, dz, curve_ahead, risk_eff, dt)
	_apply_error(margin_base)
	if _horn_t > 0.0:
		horn = true
		active = true
	_prev_dz = dz
	state_s[state] += dt


## The player is AHEAD: chase, draft, attack, recover.
func _fight_behind(sim: RaceSim, driver: BotDriver, me: TruckSim, index: int, p: TruckSim, b: RivalBehavior, r: DisputeRules,
		model: PlayerModel, dz: float, aggr: float, fight_margin: float, margin_base: float, risk_eff: float, ease: float,
		dt: float) -> void:
	var diff: int = _diff()
	if _prev_dz != NO_DZ and _prev_dz <= 0.0 and dz > 1.0:      # he just passed me
		_def_moves = 0
		_recover_t = r.recover_s
		counts["recover"] += 1
		_attack_lane = -1
		if aggr >= 0.6 or b.temperament == &"hot" or b.temperament == &"provoker":
			_horn_t = 0.6
		_emit(sim, index, "recover")
	var sees: bool = dz < r.vis_ahead_m
	if sees:
		_chase_out = 0.0
	else:
		_chase_out += dt
	var persist: float = b.persistence_s * r.at(r.persistence_frac, diff, 1.0)
	if not sees and _chase_out > persist:
		state = State.CRUISE
		return
	active = true
	pace = ease                                                  # 1.0 = all of HIS truck (T-621: less in Facil)
	curve_margin = fight_margin
	stuck_scale = lerpf(0.35, 1.0, b.patience)
	duel_pace = false
	state = State.CHASE
	if _recover_t > 0.0:
		state = State.RECOVER
		curve_margin = (maxf(margin_base, r.chase_curve_floor) + clampf(maxf(risk_eff, r.at(r.chase_risk, diff, 0.03)), 0.0, 0.08)) * ease
		stuck_scale = 0.35
	if not sees:
		return
	follow_gap = 6.0
	var gap_a: float = p.z - (me.z + me.length)                  # his tail ahead of my nose
	var attack_gap: float = r.attack_gap_m + r.attack_gap_aggr * aggr
	var punish: bool = _punish(sim, p, b, model, gap_a)
	if _attack_lane >= 0 or gap_a < attack_gap or punish:
		if state != State.RECOVER:
			state = State.ATTACK
		_attack(sim, driver, me, index, p, b, r, aggr, gap_a, attack_gap, punish)
	elif gap_a > r.draft_gap.x and gap_a < r.draft_gap.y and b.draft_use > 0.0:
		if state != State.RECOVER:
			state = State.DRAFT
		_draft(sim, driver, me, index, p, b, gap_a)
	if b.weave > 0.0 and gap_a < 80.0 and lane_wish < 0 and _weave_t <= 0.0:
		_weave(sim, driver, me, index, b)


## The player is BEHIND: does not relax, defends, blocks, can make mistakes under pressure.
func _fight_ahead(sim: RaceSim, driver: BotDriver, me: TruckSim, index: int, p: TruckSim, b: RivalBehavior, r: DisputeRules,
		dz: float, err_mult: float, curve_ahead: float, margin_base: float, ease: float) -> void:
	var gap_b: float = me.z - (p.z + p.length)                  # my tail ahead of his nose
	if gap_b < r.mirror_m:
		_pushed = true
	elif gap_b > r.vis_ahead_m:
		_pushed = false
	if _pushed:
		active = true
		pace = r.pressured_pace * ease
		if ease < 1.0:                                          # T-621 Facil: holds you off with less in the curves
			curve_margin = margin_base * ease
		if r.at(r.lead_duel_slow, _diff(), 1.0) <= 0.0:
			duel_pace = false                                   # T-621: never lifts just to stay alongside you
	if gap_b > r.defend_gap.y + 10.0:
		_def_moves = 0                                         # he dropped back: a new approach
	if gap_b < r.defend_gap.y and b.lane_defense > 0.0:
		state = State.DEFEND
		active = true
		_defend(sim, driver, me, index, p, b, r, gap_b, curve_ahead)
	elif b.can_block and gap_b < b.block_range_m:
		state = State.BLOCK
	else:
		state = State.CRUISE
	if gap_b < r.pressure_m:
		_maybe_error(sim, me, index, b, r, err_mult, curve_ahead)


## T-606: moments the rival SAYS something about (voice only: nothing here changes a decision, the RNG or the outputs).
##   chase_start        the player ahead pulled out of contact (crossed chase_call_m upwards), at most every chase_call_cool_s
##   recovered_contact  he had lost the player (> lost_contact_m for lost_contact_s) and is back on his tail (< regained_m)
##   risk_taken         he just passed the player in a curve with extra curve tolerance (risk_call or more)
func _voice_marks(sim: RaceSim, index: int, me: TruckSim, p: TruckSim, r: DisputeRules, dz: float, curve_ahead: float,
		risk_eff: float, dt: float) -> void:
	if dz > 0.0:
		var gap: float = p.z - (me.z + me.length)
		if gap > r.chase_call_m and _call_gap <= r.chase_call_m and sim.time >= _chase_call_t:
			_chase_call_t = sim.time + r.chase_call_cool_s
			_emit(sim, index, "chase_start")
		_lost_s = _lost_s + dt if gap > r.lost_contact_m else 0.0
		if _lost_s >= r.lost_contact_s:
			_lost = true
		if _lost and gap < r.regained_m:
			_lost = false
			_emit(sim, index, "recovered_contact")
		_call_gap = gap
	else:
		_call_gap = -1.0
		_lost_s = 0.0
		if _prev_dz != NO_DZ and _prev_dz > 0.0 and absf(curve_ahead) > r.error_curve_min and risk_eff >= r.risk_call:
			_emit(sim, index, "risk_taken")


## Attack right after a player's mistake (adaptation "errors", "late brake"; Miyuki's signature without adaptation).
func _punish(sim: RaceSim, p: TruckSim, b: RivalBehavior, model: PlayerModel, gap_a: float) -> bool:
	if gap_a > 40.0 or sim.time - _punished_t < 4.0:
		return false
	var now: float = sim.time
	var ad: AdaptationRules = ctx.adapt_rules
	if model != null:
		if b.punish_error_s > 0.0 and now - model.error_t <= b.punish_error_s:
			return true
		if model.is_on(PlayerModel.ERRORS, ad.forget_errors_s * b.forget_mult, now) and now - model.error_t <= 2.0:
			return true
		if model.is_on(PlayerModel.LATE, ad.forget_late_s * b.forget_mult, now) and p.hard_braking and gap_a < 30.0:
			return true
		return false
	return b.punish_error_s > 0.0 and (p.escaping or p.jolted())


## Reactions to the player's patterns (caps x a_scale). Returns (aggression add, mistake multiplier).
func _adapt(sim: RaceSim, index: int, b: RivalBehavior, model: PlayerModel, a_scale: float) -> Vector2:
	var ad: AdaptationRules = ctx.adapt_rules
	var now: float = sim.time
	var fm: float = b.forget_mult
	var out := Vector2(0.0, 1.0)
	if model.is_on(PlayerModel.HORN, ad.forget_horn_s * fm, now):
		match b.temperament:
			&"hot":
				out.x += ad.horn_aggr_add * a_scale
				out.y *= lerpf(1.0, ad.horn_error_mult, a_scale)
				_hit(sim, index, PlayerModel.HORN, "horn_annoyed")
			&"precise":
				no_press = true
				_hit(sim, index, PlayerModel.HORN, "horn_ignored")
			&"provoker":
				out.x += ad.horn_aggr_add * a_scale
				_hit(sim, index, PlayerModel.HORN, "horn_annoyed")
			_:
				_hit(sim, index, PlayerModel.HORN, "horn_ignored")
	if model.is_on(PlayerModel.ABRUPT, ad.forget_abrupt_s * fm, now):
		no_press = true
		_hit(sim, index, PlayerModel.ABRUPT)
	if model.is_on(PlayerModel.SIDE, ad.forget_side_s * fm, now) and model.side != 0:
		react_mult = lerpf(1.0, ad.side_react_mult, clampf(a_scale, 0.0, 1.0))
		react_side = model.side
		_hit(sim, index, PlayerModel.SIDE, "adapt_left" if model.side < 0 else "adapt_right")
	return out
