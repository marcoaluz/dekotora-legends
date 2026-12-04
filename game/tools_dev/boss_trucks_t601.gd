extends SceneTree
## T-601 (PROMPT 32, Parte 1): what each BOSS truck really is IN THE SIMULATION today, level by level, next to how it looks
## (body/cab chosen in the rival editor). Builds the truck exactly as race_scene_3d._spawn_field does:
##   - the level has its own mechanics (RivalLevelDef.engine != "") -> TruckConfig.apply(descriptor): the BODY counts
##     (mass, length, agility, torque_mult);
##   - otherwise -> TruckSim.set_loadout(parts): the body is ONLY visual, the sim truck is the default 8 t / 12 m one;
##   - then BossSetup: flag off = the player's engine +power_bonus (Normal); flag on = PerfApply at --level (default 3).
## Measures on a straight/curve test track (same functions as tools_dev/measure_progression_t593.gd): 0-100, 60-120,
## top speed, 100-0 braking, lane change at 80 km/h, safe speed of curve 1,0, push ratio vs the stock player truck.
## T-604: --p32 = the boss as chefes_personalidade builds it (RaceAISetup.boss_truck: model on screen, parts weighing what the
## player's weigh, BossProfile attributes; engine = player's + bonus at --diff (default 1) or the RivalPerf level with --flag=on).
## Usage: godot --headless --path game -s res://tools_dev/boss_trucks_t601.gd -- [--flag=on] [--level=3] [--native] [--p32] [--out=ABS.csv]

const DT: float = RaceSim.FIXED_DT
const KMH: float = 3.6
const BOSSES: PackedStringArray = ["boss_kanto_02", "boss_punk", "boss_veteran", "boss_drift", "boss_geisha", "boss_suit", "boss_oyabun"]
const RIVALS: PackedStringArray = ["rival_coast", "rival_urban", "rival_mountain"]

var flag_on: bool = false
var perf_level: int = 3
var native: bool = false               # --native: the level's descriptor WITH its body, no BossSetup (the truck "as designed")
var p32: bool = false                  # --p32: RaceAISetup.boss_truck (T-604)
var diff: int = 1


func _initialize() -> void:
	var out_path: String = ""
	for a in OS.get_cmdline_user_args():
		if a == "--flag=on":
			flag_on = true
		elif a == "--native":
			native = true
		elif a == "--p32":
			p32 = true
		elif a.begins_with("--diff="):
			diff = int(a.substr(7))
		elif a.begins_with("--level="):
			perf_level = int(a.substr(8))
		elif a.begins_with("--out="):
			out_path = a.substr(6)
	var lines: PackedStringArray = ["quem,nivel,visual_corpo,visual_cabine,mecanica_propria,corpo_na_fisica,motor,massa_kg,comprimento_m,agilidade,torque_mult,torque_pico_nm,zero100_s,r60_120_s,vel_final_kmh,freio100_m,troca_faixa_s,curva1_segura_kmh,dano_mult,empurrao_vs_jogador,pecas,dificuldade_bot"]
	var pdesc: Dictionary = TruckConfig.basic_descriptor()
	pdesc["body"] = "base"
	if flag_on:
		pdesc["perf"] = PerfCatalog.uniform(perf_level)
	var player_mass: float = _player(pdesc).mass
	lines.append(_row("jogador_fabrica", 0, "base", "-", true, "base", pdesc, func() -> TruckSim: return _player(pdesc), player_mass, -1))
	for id in BOSSES + RIVALS:
		var rv: RivalDef = RivalCatalog.find(id)
		if rv == null:
			continue
		for n in range(1, rv.level_count() + 1):
			var lv: RivalLevelDef = RivalCatalog.level(id, n)
			if lv == null or lv.is_empty():
				continue
			var built: Dictionary = RivalTruck.build(lv)
			var custom: bool = bool(built["custom_mech"])
			var make := func() -> TruckSim: return _rival(rv, built, pdesc, n)
			lines.append(_row(id, n, String(built["body"]), String(built["cab"]), custom, String(built["body"]) if custom or native else "padrao(8t/12m)",
				pdesc, make, player_mass, rv.difficulty))
	for l in lines:
		print("T601_CAMINHAO " + l)
	if out_path != "":
		var f: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
		f.store_string("\n".join(lines) + "\n")
		f.close()
	quit(0)


func _player(pdesc: Dictionary) -> TruckSim:
	var t := TruckSim.new()
	TruckConfig.apply(t, pdesc)
	return t


## The boss/rival truck as the race builds it (see the header).
func _rival(rv: RivalDef, built: Dictionary, pdesc: Dictionary, n: int = 1) -> TruckSim:
	var t := TruckSim.new()
	if p32 and rv.boss:
		var bot := BotDriver.new(rv.difficulty, 1, 0.0, true)
		var stage: String = "f%02d" % [0, 1, 2, 3, 4, 5, 11, 12][clampi(rv.boss_rank, 0, 7)] if n == 1 else "f%02d" % [0, 6, 8, 7, 9, 10, 11, 12][clampi(rv.boss_rank, 0, 7)]
		RaceAISetup.boss_truck(t, bot, BossProfile.find(rv.id), n, built, _player(pdesc), pdesc, diff, flag_on, stage, false)
		return t
	if native:
		TruckConfig.apply(t, built["descriptor"])
		return t
	if bool(built["custom_mech"]):
		TruckConfig.apply(t, built["descriptor"])
	else:
		var parts: Array[Dictionary] = []
		for d in built["defs"]:
			parts.append((d as PartDef).to_sim_part())
		t.set_loadout(parts)
	if rv.boss:
		var bot := BotDriver.new(rv.difficulty, 1, 0.0, true)
		BossSetup.apply(t, bot, pdesc, 1, not flag_on)
		if flag_on:
			PerfApply.apply(t, PerfCatalog.uniform(perf_level))
	elif flag_on:
		PerfApply.apply(t, PerfCatalog.uniform(maxi(perf_level - 1, 1)))
	return t


func _row(who: String, n: int, body: String, cab: String, custom: bool, sim_body: String, _pdesc: Dictionary, make: Callable,
		player_mass: float, diff: int) -> String:
	var t: TruckSim = make.call()
	var e: EngineModel = t.engine
	var torque: float = e.max_torque * (1.0 + e.exhaust_bonus) * (1.0 + e.turbo_gain) * e.body_torque
	var acc: Dictionary = _accel(make.call())
	var safe: float = CurveGrip.safe_speed(1.0, t.grip()) * KMH
	return "%s,%d,%s,%s,%s,%s,%.0f,%.0f,%.1f,%.2f,%.2f,%.0f,%.1f,%.1f,%.0f,%.0f,%.2f,%.0f,%.2f,%.2f,%d,%d" % [who, n, body, cab,
		"sim" if custom else "nao", sim_body, e.max_torque, t.mass, t.length, t.agility, e.body_torque, torque, float(acc["t100"]),
		float(acc["t120"]) - float(acc["t60"]), float(acc["top"]) * KMH, _brake(make.call()), _lane(make.call()), safe, t.damage_mult,
		t.mass / player_mass, t.loadout.size(), diff]


func _straight(len_m: float) -> Track:
	var t := Track.new()
	t.add_section(len_m, 0.0, 0.0, 20.0)
	return t


func _accel(t: TruckSim) -> Dictionary:
	var track := _straight(5000.0)
	var out: Dictionary = {"t60": -1.0, "t100": -1.0, "t120": -1.0, "top": 0.0}
	var cmd := Commands.make(0.0, 1.0)
	var time: float = 0.0
	while t.z < 4000.0 and time < 300.0:
		t.step(DT, cmd, track)
		time += DT
		for k in [["t60", 60.0], ["t100", 100.0], ["t120", 120.0]]:
			if float(out[k[0]]) < 0.0 and t.speed * KMH >= float(k[1]):
				out[k[0]] = time
	out["top"] = t.speed
	return out


func _brake(t: TruckSim) -> float:
	var track := _straight(5000.0)
	var time: float = 0.0
	while t.speed * KMH < 100.0 and time < 120.0:
		t.step(DT, Commands.make(0.0, 1.0), track)
		time += DT
	var z0: float = t.z
	while t.speed > 0.05 and time < 240.0:
		t.step(DT, Commands.make(0.0, 0.0, 1.0), track)
		time += DT
	return t.z - z0


func _hold(t: TruckSim, kmh: float) -> Commands:
	var err: float = kmh / KMH - t.speed
	return Commands.make(0.0, clampf(err * 0.8, 0.0, 1.0), clampf(-err * 0.5, 0.0, 1.0))


## At 80 km/h one lane to the right: seconds from the 2nd tap until within 0,1 m of the new lane centre.
func _lane(t: TruckSim) -> float:
	var track := _straight(5000.0)
	var time: float = 0.0
	while time < 40.0 and absf(t.speed * KMH - 80.0) > 0.5:
		t.step(DT, _hold(t, 80.0), track)
		time += DT
	for i in 20:
		t.step(DT, _hold(t, 80.0), track)
	for s in [1.0, 0.0, 0.0, 1.0]:
		var c: Commands = _hold(t, 80.0)
		c.steer = s
		t.step(DT, c, track)
	var goal: float = Lanes.X[t.lane]
	var tl: float = 0.0
	while tl < 10.0:
		t.step(DT, _hold(t, 80.0), track)
		tl += DT
		if absf(t.x - goal) * Track.ROAD_HALF_WIDTH_M < 0.1:
			return tl
	return tl
