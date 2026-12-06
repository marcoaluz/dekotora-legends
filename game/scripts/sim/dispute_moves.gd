class_name DisputeMoves
extends DisputeState
## T-604: the moves of the rival's brain (DisputeBrain decides WHEN): attack with a signal first, line up in the
## slipstream, close the door (one move per approach), weave (Ren), mistakes under pressure. Only lane wishes, signal,
## Passing, horn and curve tolerance: never the truck, the limiter or the grip (rule C).

## Attack: signal (and Passing if aggressive) and pull out to pass, on the open side; gives up if closed twice.
func _attack(sim: RaceSim, driver: BotDriver, me: TruckSim, index: int, p: TruckSim, b: RivalBehavior, r: DisputeRules,
		aggr: float, gap_a: float, attack_gap: float, punish: bool) -> void:
	if _attack_lane >= 0:
		if me.lane == _attack_lane:
			if gap_a > attack_gap * 2.0 or p.z + p.length < me.z:   # fell back, or got past him: attack over
				_attack_lane = -1
			else:
				lane_wish = _attack_lane
		elif p.lane == _attack_lane:                              # he closed the door on me
			counts["closed"] += 1
			_closed += 1
			_attack_lane = -1
			_attack_cd = 1.5
			if _closed >= r.attack_give_up:
				_closed = 0
				_attack_cool = r.attack_cool_s
		elif _attack_pending <= 0.0:                              # could not pull out in time (someone alongside)
			_attack_lane = -1
			_attack_cd = 1.0
		else:
			lane_wish = _attack_lane
			tap_wait = r.attack_signal_s
		return
	if _attack_cool > 0.0 or _attack_cd > 0.0 or absf(p.x - me.x) > 0.25:
		return
	var horizon: float = BotDriver.REACTION_M[driver.difficulty] + me.speed * 1.3
	var order: Array[int] = [-1, 1]
	var cs: int = int(signf(_curve_ahead(sim, me, 150.0)))
	var ps: int = p.shown_signal()
	if ps != 0:
		order = [-ps, ps]                                          # he is moving to one side: the other one opens
	elif cs != 0:
		order = [cs, -cs]                                          # inside of the next curve (the shorter line)
	for s in order:
		var l: int = me.lane + s
		if Lanes.is_road_lane(l) and driver._open(sim, me, l) and driver._lane_side_clear(sim, me, index, l, -1) \
				and driver._obstacle_ahead(sim, me, index, Lanes.X[l], horizon * 1.2).is_empty():
			_attack_lane = l
			_attack_pending = 3.0
			lane_wish = l
			tap_wait = r.attack_signal_s
			passing = aggr >= 0.6 and me.passing_charge > 0.05
			if b.temperament == &"hot" or b.temperament == &"provoker":
				_horn_t = maxf(_horn_t, 0.4)
			counts["attack"] += 1
			_attack_cd = 2.5
			if punish:
				_punished_t = sim.time
			_emit(sim, index, "punish_error" if punish else "attack", {"side": s})
			return


## Draft: lines up behind the player (the slipstream of RaceSim does the rest).
func _draft(sim: RaceSim, driver: BotDriver, me: TruckSim, index: int, p: TruckSim, b: RivalBehavior, gap_a: float) -> void:
	if p.lane == me.lane and Lanes.is_road_lane(me.lane):
		lane_wish = me.lane                                       # in his slipstream: stays there
		wish_hold = 0.5
		return
	if _draft_cd > 0.0 or not Lanes.is_road_lane(p.lane) or absi(p.lane - me.lane) != 1:
		return
	_draft_cd = lerpf(6.0, 1.5, b.draft_use)
	if not driver._lane_side_clear(sim, me, index, p.lane, prey) or not driver._open(sim, me, p.lane):
		return
	var ob: Dictionary = driver._obstacle_ahead(sim, me, index, Lanes.X[p.lane], gap_a + 4.0)
	if not ob.is_empty() and int(ob.get("truck", -1)) != prey:
		return
	lane_wish = p.lane
	wish_hold = 1.2
	counts["draft"] += 1
	_emit(sim, index, "vanish_mirror")


## Defend: moves into the lane the player is in (or the inside of the curve), at most every interval, his nose behind
## my tail (never into his side: that would be a shove, which only the duel does).
func _defend(sim: RaceSim, driver: BotDriver, me: TruckSim, index: int, p: TruckSim, b: RivalBehavior, r: DisputeRules,
		gap_b: float, curve_ahead: float) -> void:
	if p.lane == me.lane and Lanes.is_road_lane(me.lane) and not b.defend_inside:
		lane_wish = me.lane                                       # the door is closed: holds it
		wish_hold = 0.5
	var diff: int = _diff()
	if _def_t > 0.0 or gap_b < r.defend_gap.x or _def_moves >= mini(maxi(b.defend_moves, 1), maxi(r.defend_cap[clampi(diff, 0, r.defend_cap.size() - 1)], 1)):
		return
	if p.speed < me.speed + r.defend_closing_mps and gap_b > r.defend_close_m:
		return                                                    # he is not coming up: nothing to defend yet
	var interval: float = b.defend_every_s
	var model: PlayerModel = ctx.model(prey)
	if model != null and model.is_on(PlayerModel.ATTACKER, ctx.adapt_rules.forget_stance_s * b.forget_mult, sim.time):
		interval = minf(interval, ctx.adapt_rules.attacker_defend_s)
		_hit(sim, index, PlayerModel.ATTACKER)
	interval = maxf(interval, r.defend_min_s)
	var step: int = 0
	if b.defend_inside and absf(curve_ahead) > r.error_curve_min:
		step = int(signf(curve_ahead))                         # keeps the inside: the player has to go round the outside
	elif p.lane != me.lane:
		step = signi(p.lane - me.lane)
	elif b.both_sides and p.shown_signal() != 0:
		step = p.shown_signal()                                # anticipates the side he signals
	if step == 0:
		return
	var l: int = me.lane + step
	if not Lanes.is_road_lane(l) or l == me.lane:
		return
	_def_t = 0.5
	if _rng.randf() >= b.lane_defense * r.at(r.defense_mult, diff, 1.0):   # T-621: Facil closes the door less often
		return
	if driver._lane_side_clear(sim, me, index, l, -1) and driver._open(sim, me, l) \
			and driver._obstacle_ahead(sim, me, index, Lanes.X[l], 30.0).is_empty():
		lane_wish = l
		wish_closing = true
		wish_hold = 1.5
		_def_t = interval
		_def_moves += 1
		counts["defend"] += 1
		_emit(sim, index, "door_closed")


## Ren: changes lane on his own looking for a gap while chasing.
func _weave(sim: RaceSim, driver: BotDriver, me: TruckSim, index: int, b: RivalBehavior) -> void:
	_weave_t = maxf(ctx.rules.weave_min_s, 1.0 / maxf(b.weave, 0.01))
	var horizon: float = BotDriver.REACTION_M[driver.difficulty] + me.speed * 1.3
	for s in ([1, -1] if _rng.randf() < 0.5 else [-1, 1]):
		var l: int = me.lane + int(s)
		if Lanes.is_road_lane(l) and driver._open(sim, me, l) and driver._lane_side_clear(sim, me, index, l, -1) \
				and driver._obstacle_ahead(sim, me, index, Lanes.X[l], horizon).is_empty():
			lane_wish = l
			counts["weave"] += 1
			return


## Under pressure, at the entry of a curve: brakes too early or runs wide (always within his own physics).
func _maybe_error(sim: RaceSim, me: TruckSim, index: int, b: RivalBehavior, r: DisputeRules, err_mult: float, curve_ahead: float) -> void:
	var in_curve: bool = absf(curve_ahead) > r.error_curve_min
	var entry: bool = in_curve and not _in_curve
	_in_curve = in_curve
	if not entry or _err_cd > 0.0 or _err_t > 0.0:
		return
	if _rng.randf() < clampf(b.error_pressure * err_mult, 0.0, 0.95):
		_err_t = r.error_time_s
		_err_cd = r.error_cool_s
		_err_wide = b.temperament == &"hot" or _rng.randf() < 0.4
		counts["error"] += 1
		_emit(sim, index, "error", {"wide": _err_wide})


func _apply_error(margin_base: float) -> void:
	if _err_t <= 0.0:
		return
	var r: DisputeRules = ctx.rules
	var m: float = curve_margin if curve_margin > 0.0 else margin_base
	active = true
	curve_margin = m + r.error_wide_add if _err_wide else m * r.error_brake_mult
