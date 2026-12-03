extends SceneTree
## T-593 (PROMPT 31, Parte 1): the 12 campaign stages with the PROPOSED workshop levels (prototype
## tools_dev/progression_proto_t593.gd). Same setup as a campaign race (race_scene_3d.gd): the stage's calibrated track
## (RouteStretch + time limit), the route's events and traffic, 1 x 1 side by side (StartGrid), the boss's truck of the
## stage level (RivalAppearance/RivalTruck), the boss AI (BossTuning, Normal). The "player" is a BotDriver HARD that does
## not duel (drives well, as in measure_duel.gd), with a typical decorated truck.
##   --rule=matrix : player at uniform level P vs boss at uniform level B (both with the proto levels)
##   --rule=atual  : TODAY's boss rule (BossSetup): the boss copies the player's engine/turbo + 10% torque (Normal);
##                   the other categories of the boss stay N1
##   --rule=proposta: the boss FOLLOWS the player (docs/PROGRESSAO.md 3f): boss level = player level - 1, between the floor
##                   and the ceiling of the stage (BOSS_BAND); player "T" = the typical level of the stage (TYPICAL)
##   --rule=solo   : player alone (time against the stage reference time)
##   --no-traffic : no traffic cars (isolates the truck's own performance on the stage's track)
##   --pilot=good (default): the player-bot drives at 100% of the top speed (a human holds the pedal down on the straights;
##                   BotDriver HARD caps itself at 97%, the boss at 99%). --pilot=cautious = BotDriver HARD as it is.
## Prints one line per (stage, P, B): wins of the player, mean times, timeouts. Changes nothing in the game.
## Usage: godot --headless --path game -s res://tools_dev/measure_progression_campaign_t593.gd -- --rule=matrix
##        --stages=f01,f02 --player=1,3,5 --boss=1,2,3 --seeds=4 [--rain=0.85] [--out=ABS.csv]

const P := preload("res://tools_dev/progression_proto_t593.gd")
const DT: float = RaceSim.FIXED_DT

var rain_grip: float = 1.0
var pilot: String = "good"
var no_traffic: bool = false
## Typical uniform level of the player at each stage (PROGRESSAO.md) and the band of the boss (floor, ceiling).
const TYPICAL: Dictionary = {"f01": 1, "f02": 1, "f03": 2, "f04": 2, "f05": 2, "f06": 3, "f07": 3, "f08": 3, "f09": 4, "f10": 4,
	"f11": 4, "f12": 5}
const BOSS_BAND: Dictionary = {"f01": Vector2i(1, 2), "f02": Vector2i(1, 2), "f03": Vector2i(1, 2), "f04": Vector2i(1, 3),
	"f05": Vector2i(2, 3), "f06": Vector2i(2, 4), "f07": Vector2i(2, 4), "f08": Vector2i(2, 4), "f09": Vector2i(3, 5),
	"f10": Vector2i(3, 5), "f11": Vector2i(3, 5), "f12": Vector2i(3, 5)}


## The player-bot that holds the pedal down (speed fraction 1,0); everything else is BotDriver HARD without duel.
class GoodPilot extends BotDriver:
	func _bp(key: String, normal: Variant) -> Variant:
		if key == "speed_fraction" and boss.is_empty():
			return 1.0
		return super._bp(key, normal)


func _initialize() -> void:
	var rule: String = "matrix"
	var stages: PackedStringArray = PackedStringArray(["f01", "f02", "f03", "f04", "f05", "f06", "f07", "f08", "f09", "f10", "f11", "f12"])
	var players: PackedStringArray = PackedStringArray(["1", "3", "5"])
	var bosses: PackedStringArray = PackedStringArray(["1", "2", "3", "4", "5"])
	var seeds: int = 4
	var out_path: String = ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--rule="):
			rule = a.substr(7)
		elif a.begins_with("--stages="):
			stages = a.substr(9).split(",")
		elif a.begins_with("--player="):
			players = a.substr(9).split(",")
		elif a.begins_with("--boss="):
			bosses = a.substr(7).split(",")
		elif a.begins_with("--seeds="):
			seeds = int(a.substr(8))
		elif a.begins_with("--out="):
			out_path = a.substr(6)
		elif a.begins_with("--rain="):
			rain_grip = float(a.substr(7))
		elif a == "--no-traffic":
			no_traffic = true
		elif a.begins_with("--pilot="):
			pilot = a.substr(8)
	var lines: PackedStringArray = ["stage,rule,player,boss,seeds,wins,player_s,boss_s,ref_s,limit_s,timeouts,touches,rain,pilot"]
	for sid in stages:
		var st: StageDef = StageCatalog.find(sid)
		var camp: Resource = load("res://data/campaign/%s.tres" % sid)
		var rv: RivalDef = RivalCatalog.find(String(camp.get("rival_id")))
		var route: RouteDef = RouteStretch.extended(st.route(), st.extra_length_m, st.time_limit())
		var blist: PackedStringArray = PackedStringArray(["-"]) if rule != "matrix" else bosses
		for ps in players:
			for bs in blist:
				var acc: Dictionary = {"win": 0, "p": 0.0, "b": 0.0, "late": 0, "touch": 0}
				var pl: int = int(TYPICAL[sid]) if ps == "T" else int(ps)
				var bl: int = int(bs) if bs != "-" else 0
				if rule == "proposta":
					var band: Vector2i = BOSS_BAND[sid]
					bl = clampi(pl - 1, band.x, band.y)
				for s in seeds:
					_race(st, rv, route, rule, pl, bl, 3000 + s * 131, acc)
				var line: String = "%s,%s,%s,%s,%d,%d,%.1f,%.1f,%.1f,%.1f,%d,%.1f,%.2f" % [sid, rule, ps, bs, seeds, int(acc["win"]),
					float(acc["p"]) / seeds, float(acc["b"]) / seeds, st.ref_time(), route.deadline(), int(acc["late"]),
					float(acc["touch"]) / seeds, rain_grip]
				line = line.replace(",%s,%s," % [ps, bs], ",%s%s,%s," % [ps, ("=" + str(pl)) if ps == "T" else "", str(bl) if bl > 0 else bs]) + "," + pilot
				lines.append(line)
				print("CAMP_T593 " + line)
	if out_path != "":
		var f: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
		f.store_string("\n".join(lines) + "\n")
		f.close()
	quit(0)


func _player_levels(n: int) -> Dictionary:
	return P.uniform(n)


func _race(st: StageDef, rv: RivalDef, route: RouteDef, rule: String, pl: int, bl: int, seed_: int, acc: Dictionary) -> void:
	var track: Track = route.build_track()
	track.events = route.build_events(track, seed_)
	var sim := RaceSim.new(track, -1 if no_traffic else route.traffic, seed_)
	sim.deadline = route.deadline() + track.events.time_allowance()
	var n: int = 1 if rule == "solo" else 2
	var drivers: Array[BotDriver] = []
	# player (slot 0)
	var g0: Vector2 = StartGrid.slot(0, n)
	sim.add_truck(g0.x, g0.y)
	var pt: P.ProtoTruck = P.make_truck(_player_levels(pl), P.player_descriptor(true))
	pt.grip_mult *= rain_grip
	_place(sim, 0, pt, g0)
	if pilot == "good":
		drivers.append(GoodPilot.new(BotDriver.Difficulty.HARD, 100, g0.y, false, true))
	else:
		drivers.append(BotDriver.new(BotDriver.Difficulty.HARD, 100, g0.y, false, true))
	if n == 2:
		var g1: Vector2 = StartGrid.slot(1, n)
		sim.add_truck(g1.x, g1.y)
		var bt: P.ProtoTruck = _boss_truck(st, rv)
		if rule == "atual":                          # BossSetup today: the player's engine/turbo/jake + power_bonus
			var bonus: float = float(BossTuning.current().params(1)["power_bonus"])
			var pe: EngineModel = pt.engine
			var be: EngineModel = bt.engine
			be.max_torque = pe.max_torque * (1.0 + bonus)
			be.redline_rpm = pe.redline_rpm
			be.turbo_gain = pe.turbo_gain
			be.turbo_lag = pe.turbo_lag
			be.turbo_min_rpm = pe.turbo_min_rpm
			be.exhaust_bonus = pe.exhaust_bonus
			be.has_jake = pe.has_jake
		else:
			P.apply_levels(bt, P.uniform(bl))
		bt.grip_mult *= rain_grip
		_place(sim, 1, bt, g1)
		var bot := BotDriver.new(rv.difficulty, 101, g1.y, true)
		bot.set_boss(BossTuning.current().params(1))
		drivers.append(bot)
	var limit: float = sim.deadline + 60.0
	while not sim.is_over() and sim.time < limit:
		for i in n:
			sim.set_command(i, drivers[i].command_for(sim, i, DT))
		sim.step()
		for e in sim.drain_events():
			if String(e.get("type", "")) == "truck":
				acc["touch"] += 1
		var done: bool = true
		for t in sim.trucks:
			if t.finish_position <= 0:
				done = false
		if done:
			break
	var p: TruckSim = sim.trucks[0]
	acc["p"] += p.finish_time if p.finish_time > 0.0 else sim.time
	if n == 2:
		var b: TruckSim = sim.trucks[1]
		acc["b"] += b.finish_time if b.finish_time > 0.0 else sim.time
		if p.finish_position == 1 and not p.timed_out:
			acc["win"] += 1
	elif p.finish_time > 0.0 and not p.timed_out:
		acc["win"] += 1
	if p.timed_out or p.finish_position == 0:
		acc["late"] += 1


## Replaces the TruckSim that RaceSim.add_truck made at `i` by the prototype truck, at the same grid position.
func _place(sim: RaceSim, i: int, t: TruckSim, g: Vector2) -> void:
	t.z = g.x
	t.x = g.y
	t.lane = Lanes.nearest(g.y)
	t.is_bot = i != 0
	sim.trucks[i] = t


## The boss's truck of the stage level, as race_scene_3d builds it (custom mechanics -> TruckConfig.apply, else only the parts).
func _boss_truck(st: StageDef, rv: RivalDef) -> P.ProtoTruck:
	var t := P.ProtoTruck.new()
	t.engine = P.ProtoEngine.new()
	var ch: Dictionary = RivalAppearance.choose({}, rv, String(st.id), st.rival_level)
	var lv: RivalLevelDef = ch["def"]
	if lv == null:
		TruckConfig.apply(t, TruckConfig.basic_descriptor())
		return t
	var out: Dictionary = RivalTruck.build(lv)
	if bool(out["custom_mech"]):
		TruckConfig.apply(t, out["descriptor"])
	else:
		var parts: Array[Dictionary] = []
		for d in out["defs"]:
			parts.append((d as PartDef).to_sim_part())
		t.set_loadout(parts)
	return t
