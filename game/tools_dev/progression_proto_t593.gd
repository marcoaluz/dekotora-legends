extends RefCounted
## T-593 (PROMPT 31, Parte 1): PROTOTYPE of the workshop levels ("Oficina com niveis"), ONLY for the measurements of
## docs/PROGRESSAO.md. NOT game code: nothing in scripts/ uses this file and it changes no data. It shows what the
## single point of Part 2 would do (one place that applies the levels on top of the weight and the cargo):
##   tires      -> grip x mult (curve limit, lane change authority, curve warning; the bot reads grip() too)
##   engine     -> peak torque + engine weight (reuses eng_i6_std / eng_i6_tuned / eng_v8; N2 and N4 are new numbers)
##   turbo      -> turbo gain / lag / min rpm (reuses turbo_none / turbo_single / turbo_twin; N2 and N4 new);
##                 optional extra top speed (option B of the doc, off by default)
##   brakes     -> brake force x mult (+ the existing jake_brake from N2)
##   suspension -> forgives the error: (a) loses the lane at 1,30 + 0,10 s x the safe speed (N5 1,40) instead of 1,30,
##                 (b) slides 30% less outward while scrubbing, (c) weight slows lane changes less (exponent of
##                 TruckSim.lane_mass_factor x (1 - 0,30 s)); the speed scrubbed is the same (not a speed upgrade); s = (level - 1) / 4
##   chassis    -> damage taken x mult (here: the parts' durability / mult, the same for the parts)
## Usage: var P = preload("res://tools_dev/progression_proto_t593.gd"); var t = P.make_truck({"tires": 3}, desc)

const CATS: Array[String] = ["tires", "engine", "turbo", "brakes", "suspension", "chassis"]

## One row per level (index 0 = N1, factory). Numbers = the PROPOSAL of docs/PROGRESSAO.md (section 3).
const LEVELS: Dictionary = {
	"tires": [{"grip": 1.00}, {"grip": 1.06}, {"grip": 1.12}, {"grip": 1.19}, {"grip": 1.25}],
	"engine": [{"torque": 1400.0, "kg": 0.0}, {"torque": 1550.0, "kg": 40.0}, {"torque": 1750.0, "kg": 80.0},
		{"torque": 1950.0, "kg": 160.0}, {"torque": 2200.0, "kg": 300.0}],
	"turbo": [{"gain": 0.0, "lag": 0.0, "min_rpm": 1500.0, "top_kmh": 0.0}, {"gain": 0.10, "lag": 0.6, "min_rpm": 1500.0, "top_kmh": 2.0},
		{"gain": 0.18, "lag": 0.8, "min_rpm": 1500.0, "top_kmh": 4.0}, {"gain": 0.24, "lag": 0.9, "min_rpm": 1400.0, "top_kmh": 6.0},
		{"gain": 0.30, "lag": 1.1, "min_rpm": 1300.0, "top_kmh": 8.0}],
	"brakes": [{"brake": 1.00, "jake": false}, {"brake": 1.06, "jake": true}, {"brake": 1.12, "jake": true},
		{"brake": 1.19, "jake": true}, {"brake": 1.25, "jake": true}],
	"suspension": [{"s": 0.0}, {"s": 0.25}, {"s": 0.5}, {"s": 0.75}, {"s": 1.0}],
	"chassis": [{"damage": 1.00}, {"damage": 0.94}, {"damage": 0.88}, {"damage": 0.81}, {"damage": 0.75}],
}
const SUSP_LANE_EXP: float = 0.30      # N5: the weight exponent of the lane change falls 30%
const SUSP_ESCAPE: float = 0.10        # N5: loses the lane at 1,40 x the safe speed instead of 1,30 (forgives the error)
const SUSP_SLIDE: float = 0.30         # N5: 30% less outward slide while scrubbing


## Engine with an optional extra top speed (option B) and traction multiplier (only for comparisons).
class ProtoEngine extends EngineModel:
	var top_add: float = 0.0           # m/s over EngineModel.MAX_SPEED
	var traction_mult: float = 1.0

	func step(dt: float, throttle: float, speed: float, speed_bonus: float = 0.0) -> float:
		var f: float = super.step(dt, throttle, speed, speed_bonus + top_add)
		var lim: float = TruckFeel.current().sim_traction_limit_n
		if traction_mult != 1.0 and f >= lim - 0.5 and throttle > 0.0 and shifting <= 0.0:
			var limiter: float = clampf((MAX_SPEED + speed_bonus + top_add - speed) / 3.0, 0.0, 1.0)
			var rpm_limit: float = clampf((redline_rpm * 1.08 - rpm) / (redline_rpm * 0.08), 0.0, 1.0)
			var tq: float = max_torque * torque_fraction(rpm) * (1.0 + exhaust_bonus) * (1.0 + turbo_gain * boost) * power_factor * body_torque
			var raw: float = tq * GEAR_RATIOS[gear - 1] * FINAL_DRIVE * DRIVE_EFFICIENCY / WHEEL_RADIUS * throttle * limiter * rpm_limit
			f = minf(raw, lim * traction_mult)
		return f


## Truck with the level multipliers. step() is TruckSim.step with 3 hooks (brake force, escape point, slide).
class ProtoTruck extends TruckSim:
	var grip_mult: float = 1.0
	var brake_mult: float = 1.0
	var susp: float = 0.0              # 0..1 (N1..N5)
	var levels: Dictionary = {}

	func grip() -> float:
		return super.grip() * grip_mult

	## Ratio (speed / safe speed) where the truck loses its lane: 1,30 at N1, 1,40 at N5 (suspension).
	func escape_ratio() -> float:
		return CurveGrip.ESCAPE_RATIO + SUSP_ESCAPE * susp

	func lane_mass_factor() -> float:
		var e: float = TruckFeel.current().sim_lane_mass_exp * (1.0 - SUSP_LANE_EXP * susp)
		return clampf(pow(MASS_REF / inertia_mass(), e), 0.4, LANE_LIGHT_MAX)

	func step(dt: float, cmd: Commands, track: Track) -> void:
		var speed_before: float = speed
		horn = cmd.horn
		shove_t = maxf(shove_t - dt, 0.0)
		var throttle: float = 0.0 if jolted() else cmd.throttle
		jolt_t = maxf(jolt_t - dt, 0.0)
		var curve: float = track.curve_at(z)
		curve_ratio = CurveGrip.ratio(speed, curve, grip())
		var esc_ratio: float = escape_ratio()                                                    # hook 2: suspension
		skid = clampf((curve_ratio - 1.0) / (esc_ratio - 1.0), 0.0, 1.0)
		escaping = curve_ratio > esc_ratio
		var force: float = engine.step(dt, throttle, speed, draft * DRAFT_SPEED_BONUS)
		if force > 0.0:
			force *= 1.0 + DRAFT_BOOST * draft
			if cargo_trait == "heavy":
				force *= HEAVY_ACCEL
		var resist: float = DRAG * speed * speed + ROLLING_RESISTANCE * mass * GRAVITY
		if speed > 0.0:
			force -= resist
		force -= cmd.brake * BRAKE_FORCE * brake_mult * (1.0 if speed > 0.0 else 0.0)            # hook 1: brakes
		# over the old escape point but under the new one: the tyres keep scrubbing hard (speed lost as at the old limit)
		var scrub: float = CurveGrip.SLIDE_DECEL if escaping else CurveGrip.scrub_decel(minf(curve_ratio, CurveGrip.ESCAPE_RATIO))
		var accel: float = force / inertia_mass() - GRAVITY * track.hill_at(z) * 0.5 - scrub
		speed = maxf(speed + accel * dt, 0.0)
		passing_active = cmd.passing and passing_charge > 0.02
		if passing_active:
			passing_charge = maxf(passing_charge - PASSING_DRAIN_RATE * dt, 0.0)
		elif speed > EngineModel.MAX_SPEED * 0.7:
			passing_charge = minf(passing_charge + PASSING_FILL_RATE * dt, 1.0)
		offroad = absf(x) > Lanes.OFFROAD_X
		if offroad and speed > OFFROAD_MAX_SPEED:
			speed = maxf(speed - OFFROAD_DECEL * dt, OFFROAD_MAX_SPEED)
		_lane_input(cmd.steer, dt, track)
		var feel: TruckFeel = TruckFeel.current()
		var authority: float = minf(speed / 6.0, 1.0) * grip() * (0.0 if escaping else 1.0)
		var vmax: float = feel.sim_lane_max_vel * agility
		var slide: float = -signf(curve) * skid * CurveGrip.MAX_SLIDE_M * (1.0 - SUSP_SLIDE * susp) / Track.ROAD_HALF_WIDTH_M
		var target_x: float = Lanes.X[lane] + slide                                              # hook 3: less slide
		var heavy: float = lane_mass_factor()
		var desired: float = clampf((target_x - x) * feel.sim_lane_gain * agility * heavy, -vmax, vmax) * authority
		lateral_vel += (desired - lateral_vel) * minf(feel.sim_steer_response * agility * heavy * dt, 1.0)
		var push: float = 0.0
		if escaping:
			push = -signf(curve) * (CurveGrip.ESCAPE_PUSH + CurveGrip.ESCAPE_GAIN * (curve_ratio - esc_ratio))
		x += (lateral_vel + push + steer_pull * steer_pull_dir) * dt
		x = clampf(x, -1.6, 1.6)
		z += speed * dt
		top_speed = maxf(top_speed, speed)
		event_contact = {} if track.events.is_empty() else EventContact.truck(track.events, self, dt)
		gear = engine.gear
		rpm = engine.rpm
		boost = engine.boost
		HardBrake.update(self, cmd.brake, speed_before, dt)


static func row(cat: String, level: int) -> Dictionary:
	return (LEVELS[cat] as Array)[clampi(level, 1, 5) - 1]


## Levels with every category filled (missing = 1).
static func full(levels: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for c in CATS:
		out[c] = clampi(int(levels.get(c, 1)), 1, 5)
	return out


static func uniform(n: int) -> Dictionary:
	var out: Dictionary = {}
	for c in CATS:
		out[c] = n
	return out


## A ProtoTruck built from a descriptor (TruckConfig.apply: parts, body, cargo, damage) with the levels on top.
## `top_speed_b`: option B (the turbo level also raises the top speed). `traction_mult`: comparison only.
static func make_truck(levels: Dictionary, desc: Dictionary, top_speed_b: bool = false, traction_mult: float = 1.0) -> ProtoTruck:
	var t := ProtoTruck.new()
	t.engine = ProtoEngine.new()
	TruckConfig.apply(t, desc)
	apply_levels(t, levels, top_speed_b, traction_mult)
	return t


## Applies the levels to a ProtoTruck already configured by TruckConfig.apply (engine/turbo of the descriptor are replaced).
static func apply_levels(t: ProtoTruck, levels: Dictionary, top_speed_b: bool = false, traction_mult: float = 1.0) -> void:
	var lv: Dictionary = full(levels)
	var old_engine_kg: float = float(t.levels.get("_engine_kg", 0.0))
	t.levels = lv
	var en: Dictionary = row("engine", lv["engine"])
	var tu: Dictionary = row("turbo", lv["turbo"])
	var br: Dictionary = row("brakes", lv["brakes"])
	var e: ProtoEngine = t.engine as ProtoEngine
	e.max_torque = float(en["torque"])
	e.redline_rpm = 2400.0 if lv["engine"] <= 2 else (2600.0 if lv["engine"] <= 4 else 2500.0)
	e.turbo_gain = float(tu["gain"])
	e.turbo_lag = float(tu["lag"])
	e.turbo_min_rpm = float(tu["min_rpm"])
	e.exhaust_bonus = 0.0               # proposal: the exhaust is look + sound; its +2..3% goes into the turbo level
	e.has_jake = bool(br["jake"])
	e.top_add = float(tu["top_kmh"]) / 3.6 if top_speed_b else 0.0
	e.traction_mult = traction_mult
	t.grip_mult = float(row("tires", lv["tires"])["grip"])
	t.brake_mult = float(br["brake"])
	t.susp = float(row("suspension", lv["suspension"])["s"])
	t.mass += float(en["kg"]) - old_engine_kg     # engine weight (real mass: grip, collisions, inertia)
	t.levels["_engine_kg"] = float(en["kg"])
	var dmg: float = float(row("chassis", lv["chassis"])["damage"])
	for p in t.loadout:                 # chassis: the same hit takes `dmg` of the durability (here: durability / dmg)
		if float(p["max"]) > 0.0:
			p["max"] = float(p["max"]) / dmg
			p["dur"] = float(p["dur"]) / dmg


## Descriptor of a "typical decorated" player truck: body "base", the factory bumpers and the parts a bot of seed 3 gets.
static func player_descriptor(decorated: bool = true) -> Dictionary:
	if not decorated:
		return TruckConfig.basic_descriptor()
	var d: Dictionary = TruckConfig.bot_descriptor(3, "base", CabCatalog.DEFAULT)
	d["body"] = "base"
	return d
