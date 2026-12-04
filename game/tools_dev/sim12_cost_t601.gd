extends SceneTree
## T-601 (PROMPT 32, Parte 1): CPU cost of the SIMULATION side with 12 opponents (player + 12 bots = 13 trucks), headless,
## per 1/30 s tick: AI (every BotDriver.command_for), physics (RaceSim.step: trucks, traffic, collisions, draft) and the
## observers the race runs offline after each tick (StyleCombo + VoiceDirector). Same code the server runs (P63/P64).
## The game today has at most 4 trucks (quick race/online) and 2 in the campaign: 13 is the PROMPT 32 stress case.
## Also counts how far the bots are from the player (input for an AI level of detail by distance).
## Usage: godot --headless --path game -s res://tools_dev/sim12_cost_t601.gd -- [--routes=kanto_2_viaduct,...] [--secs=120]
##        [--bots=12] [--kinds=hoje,prototipo,p32] [--out=ABS.csv]
## T-604: kind "p32" = today's BotDriver + the dispute brain (RaceAISetup.attach, common profile by seed, adaptation on).

const Pilots := preload("res://tools_dev/intensity_pilots_t601.gd")
const Proto := preload("res://tools_dev/rival_proto_t601.gd")
const DT: float = RaceSim.FIXED_DT


func _initialize() -> void:
	var routes: PackedStringArray = ["kanto_1_coast", "kanto_2_viaduct", "kanto_3_mountain"]
	var secs: float = 120.0
	var bots_list: PackedInt32Array = PackedInt32Array([1, 3, 12])
	var out_path: String = ""
	var kinds: PackedStringArray = ["hoje", "prototipo", "p32"]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--routes="):
			routes = a.substr(9).split(",")
		elif a.begins_with("--secs="):
			secs = float(a.substr(7))
		elif a.begins_with("--bots="):
			bots_list = PackedInt32Array(Array(a.substr(7).split(",")).map(func(s: String) -> int: return int(s)))
		elif a.begins_with("--out="):
			out_path = a.substr(6)
		elif a.begins_with("--kinds="):
			kinds = a.substr(8).split(",")
	var lines: PackedStringArray = ["ia,rota,bots,ticks,ia_media_us,ia_p99_us,ia_max_us,fisica_media_us,fisica_p99_us,fisica_max_us,obs_media_us,obs_p99_us,obs_max_us,total_media_us,total_p99_us,total_max_us,carros_transito_medio,bots_a_mais_de_300m_pct"]
	for kind in kinds:          # today's BotDriver, the prototype of the proposal (rival_proto_t601), T-604's brain
		for rid in routes:
			for nb in bots_list:
				lines.append(kind + "," + _run(rid, nb, secs, kind == "prototipo", kind == "p32"))
				print("T601_SIM12 " + lines[lines.size() - 1])
	if out_path != "":
		var f: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
		f.store_string("\n".join(lines) + "\n")
		f.close()
	quit(0)


func _run(rid: String, nbots: int, secs: float, proto: bool, p32: bool = false) -> String:
	var route: RouteDef = load("res://data/routes/%s.tres" % rid) as RouteDef
	var track: Track = route.build_track()
	track.events = route.build_events(track, 7001)
	var sim := RaceSim.new(track, route.traffic, 7001)
	var n: int = nbots + 1
	var drivers: Array[BotDriver] = []
	var ctx: DisputeContext = DisputeContext.new(true, 1) if p32 else null
	for i in n:
		var g: Vector2 = StartGrid.slot(i, n)
		sim.add_truck(g.x, g.y)
		var t: TruckSim = sim.trucks[i]
		TruckConfig.apply(t, TruckConfig.bot_descriptor(i * 7 + 1) if i > 0 else TruckConfig.basic_descriptor())
		t.is_bot = i != 0
		if i == 0:
			drivers.append(Pilots.make("limpo", 100, g.y, 1))
		else:
			var dif: int = clampi((i - 1) % 3, 0, 2)
			drivers.append(Proto.new(dif, 100 + i, StartGrid.lane_x(i), i == 1) if proto else BotDriver.new(dif, 100 + i, StartGrid.lane_x(i), i == 1))
			if p32:
				RaceAISetup.attach(drivers[i], RivalBehavior.for_seed(100 + i), ctx, 100 + i, 1)
	var combo := StyleCombo.new()
	combo.setup(n, route.tunnels, 1)
	var vd := VoiceDirector.new()
	var vids: Array[String] = []
	for i in n:
		vids.append(VoiceBank.PLAYER_DEFAULT if i == 0 else VoiceBank.bot_voice(7001, i))
	vd.setup(vids, 7001, true, true)
	var dmap: Dictionary = {}
	for i in range(1, n):
		dmap[i] = drivers[i]
	vd.drivers = dmap
	var ai: PackedFloat32Array = PackedFloat32Array()
	var ph: PackedFloat32Array = PackedFloat32Array()
	var ob: PackedFloat32Array = PackedFloat32Array()
	var tot: PackedFloat32Array = PackedFloat32Array()
	var cars: float = 0.0
	var far: float = 0.0
	var far_n: float = 0.0
	while sim.time < secs and not sim.is_over():
		var a0: int = Time.get_ticks_usec()
		for i in n:
			sim.set_command(i, drivers[i].command_for(sim, i, DT))
		var a1: int = Time.get_ticks_usec()
		sim.step()
		var a2: int = Time.get_ticks_usec()
		var evs: Array[Dictionary] = sim.drain_events()
		evs.append_array(combo.step(sim, evs))
		vd.step(sim, evs)
		var a3: int = Time.get_ticks_usec()
		ai.append(a1 - a0)
		ph.append(a2 - a1)
		ob.append(a3 - a2)
		tot.append(a3 - a0)
		cars += sim.traffic.cars.size() if sim.traffic != null else 0
		for i in range(1, n):
			far_n += 1.0
			if absf(sim.trucks[i].z - sim.trucks[0].z) > 300.0:
				far += 1.0
	var k: int = ai.size()
	return "%s,%d,%d,%s,%s,%s,%s,%.1f,%.0f" % [rid, nbots, k, _stats(ai), _stats(ph), _stats(ob), _stats(tot), cars / maxf(k, 1),
		100.0 * far / maxf(far_n, 1.0)]


func _stats(xs: PackedFloat32Array) -> String:
	var a: Array = Array(xs)
	a.sort()
	var s: float = 0.0
	for v in a:
		s += float(v)
	var n: int = a.size()
	return "%.0f,%.0f,%.0f" % [s / maxf(n, 1), float(a[clampi(int(ceil(0.99 * n)) - 1, 0, n - 1)]), float(a[n - 1])]
