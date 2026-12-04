extends RefCounted
## T-601 (PROMPT 32, Parte 1): the 7 PLAYER STYLES of the intensity meter (tools_dev/race_intensity_t601.gd).
## Each style is a BotDriver that drives a HUMAN truck (no duel: `no_duel_` = true) with the same Commands a person
## gives (lane taps, throttle, brake, Passing, horn). Only a measuring tool: the game never uses this file.
##   limpo        clean/ideal: full pedal on the straights (a human holds it down; BotDriver HARD caps at 97%),
##                curves at the safe speed, no contact on purpose
##   agressivo    full pedal, enters curves 8% hotter, flashes Passing at the rival just ahead, steers into the rival's
##                lane when side by side (the shove of the normal collision rules)
##   defensivo    97% pedal, curves 5% under the limit, moves into the rival's lane when the rival is right behind
##   esquerda     always overtakes on the LEFT (to the right only after 6 s stuck), cruises in the right lane
##   freia_tarde  enters curves 14% hotter and never brakes softly: coasts, then brakes hard (late braking)
##   buzina_farol clean driving + horn half of the time + Passing (high beam flash) whenever the bar has charge
##   foge         runs away: full pedal, curves 4% hotter, horn at the traffic just ahead, Passing at the rival ahead
## Extra (not one of the 7, --styles=forte): a STRONG human reference (the bot "player" is weaker than a person, T-593):
##   forte        full pedal, curves 10% hotter (scrubbing, below the 30% escape), overtakes traffic without waiting

const LEFT_GIVE_UP_S: float = 6.0
const STYLES: PackedStringArray = ["limpo", "agressivo", "defensivo", "esquerda", "freia_tarde", "buzina_farol", "foge"]


static func make(style: String, seed_: int, lane_x: float, rival_idx: int = 1) -> BotDriver:
	var p := Pilot.new(style, seed_, lane_x)
	p.rival_idx = rival_idx
	return p


class Pilot extends BotDriver:
	var style: String = "limpo"
	var speed_frac: float = 1.0
	var margin: float = 1.0
	var rival_idx: int = 1
	var draft_attack: bool = false          # T-604: --forte-draft (see _follow_gap)
	var horn_ticks: int = 0                 # ticks with the horn held (tests/report)
	var passing_ticks: int = 0              # ticks with Passing pressed
	var shoves_tried: int = 0               # aggressive: times it steered into the rival's lane
	var blocks_tried: int = 0               # defensive: times it moved into the rival's lane to block
	var late_brakes: int = 0                # late braker: hard brake starts
	var _t: float = 0.0
	var _act_t: float = 0.0
	var _was_braking: bool = false

	func _init(style_: String, seed_: int, lane_x: float) -> void:
		super(BotDriver.Difficulty.HARD, seed_, lane_x, false, true)
		style = style_
		match style:
			"agressivo":
				margin = 1.08
			"defensivo":
				speed_frac = 0.97
				margin = 0.95
			"esquerda":
				preferred_lane = Lanes.LAST
				target_lane = Lanes.LAST
			"freia_tarde":
				margin = 1.14
			"foge":
				margin = 1.04
			"forte":
				margin = 1.10

	func _bp(key: String, normal: Variant) -> Variant:
		if key == "speed_fraction" and boss.is_empty():
			return speed_frac
		return super._bp(key, normal)

	## T-604: "forte" (a strong human) closes into the rival's slipstream (8 m) before pulling out, instead of hanging
	## back at 95% of his speed far outside the draft (with equal trucks that never passes). Only with --forte-draft.
	func _follow_gap(obstacle: Dictionary) -> float:
		if style == "forte" and draft_attack and int(obstacle.get("truck", -1)) == rival_idx:
			return 8.0
		return super._follow_gap(obstacle)

	func _safe_speed(curve: float, grip: float) -> float:
		return TruckSim.curve_safe_speed(curve, grip) * margin

	## "esquerda": while blocked behind someone, the lanes to the right are not an option (a person gives up and goes
	## right only after LEFT_GIVE_UP_S stuck: without it the bot could wait behind a slow car until the deadline).
	func _lane_free(sim: RaceSim, me: TruckSim, index: int, lane: int, horizon: float) -> bool:
		if style == "esquerda" and _blocked_time > 0.0 and _blocked_time < LEFT_GIVE_UP_S and lane > me.lane:
			return false
		return super._lane_free(sim, me, index, lane, horizon)

	func command_for(sim: RaceSim, index: int, dt: float) -> Commands:
		var me: TruckSim = sim.trucks[index]
		_t += dt
		_act_t -= dt
		var rv: TruckSim = sim.trucks[rival_idx] if rival_idx >= 0 and rival_idx < sim.trucks.size() and rival_idx != index else null
		var dz: float = (rv.z - me.z) if rv != null else INF      # > 0: the rival is ahead
		if rv != null and sim.time > 8.0:
			_pre(sim, me, index, rv, dz)
		if style == "forte" and _blocked_time > 0.0:
			_blocked_time = maxf(_blocked_time, STUCK_DELAY[difficulty])   # a person pulls out at once
		var c: Commands = super.command_for(sim, index, dt)
		_post(sim, me, rv, dz, c)
		if c.horn:
			horn_ticks += 1
		if c.passing:
			passing_ticks += 1
		return c

	func _pre(sim: RaceSim, me: TruckSim, index: int, rv: TruckSim, dz: float) -> void:
		if _act_t > 0.0 or not Lanes.is_road_lane(rv.lane):
			return
		if style == "agressivo" and absf(dz) < 12.0 and absi(rv.lane - me.lane) == 1:
			target_lane = rv.lane
			_closing_lane = rv.lane
			_lane_timer = 1.4
			_act_t = 3.0
			shoves_tried += 1
		elif style == "defensivo" and dz < -4.0 and dz > -45.0 and rv.lane != me.lane:
			var step_lane: int = me.lane + signi(rv.lane - me.lane)
			if Lanes.is_road_lane(step_lane) and _lane_side_clear(sim, me, index, step_lane):
				target_lane = step_lane
				_lane_timer = 1.5
				_act_t = 2.5
				blocks_tried += 1

	func _post(sim: RaceSim, me: TruckSim, rv: TruckSim, dz: float, c: Commands) -> void:
		var rival_ahead: bool = rv != null and dz > 5.0 and dz < 45.0
		match style:
			"agressivo":
				c.passing = rival_ahead and me.passing_charge > 0.05
			"freia_tarde":
				if c.brake > 0.0 and c.brake < 0.7:
					c.brake = 0.0
					c.throttle = 0.0
				elif c.brake >= 0.7:
					c.brake = 1.0
				var braking: bool = c.brake >= 0.99
				if braking and not _was_braking:
					late_brakes += 1
				_was_braking = braking
			"buzina_farol":
				c.horn = fmod(_t, 4.0) < 2.0
				c.passing = me.passing_charge > 0.05
			"foge", "forte":
				c.passing = rival_ahead and me.passing_charge > 0.05
				c.horn = _traffic_close(sim, me)

	func _traffic_close(sim: RaceSim, me: TruckSim) -> bool:
		if sim.traffic == null:
			return false
		var nose: float = me.z + me.length
		for car in sim.traffic.cars:
			var g: float = car.z - nose
			if g > 0.0 and g < 40.0 and absf(car.x - me.x) < 0.25:
				return true
		return false
