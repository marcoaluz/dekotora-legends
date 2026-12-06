extends TestCase
## T-621 (PROMPT 32 Parte 2, etapa 3; question 3): FIXED traffic of the stretch (TrafficGroups, RouteDef.traffic_groups).
## Reproducible: fixed seeds, a straight road, the conditions in each message. Covers: switch off = no group (the race of
## before, bit for bit); the groups enter only when the LEADING truck comes close (never because of the gap or of who
## leads); they hold lane and speed, never respawn and are parked once everybody is past; the same seed = the same race;
## the ordinary traffic's random sequence does not change while no group is on the road; stages keep / repeat / drop the
## groups with the stretch length; the server sends them in the setup and the client builds the same list; every route has
## groups inside the road.

const DT: float = RaceSim.FIXED_DT
const GROUP: Dictionary = {"z": 900.0, "appear_m": 300.0, "cars": [
	{"lane": 2, "dz": 0.0, "kind": "bus", "kmh": 50.0}, {"lane": 3, "dz": 2.0, "kind": "bus", "kmh": 52.0}]}


func _straight(len_m: float = 6000.0) -> Track:
	var t := Track.new()
	t.add_section(len_m, 0.0)
	return t


func _flags(names: Array[String]) -> void:
	var f := EconomyFlags.new()
	for n in names:
		f.set(n, true)
	EconomyFlags.use_for_tests(f)


func _groups(list: Array) -> Array[Dictionary]:
	return TrafficGroups.sanitize(list)


## Truck 0 alone at constant speed `v` (m/s) from z0, lane 2; `extra` = a second truck at that z (or none if NAN).
func _sim(groups: Array[Dictionary], z0: float = 0.0, v: float = 27.0, seed_: int = 21, extra_z: float = NAN) -> RaceSim:
	var sim := RaceSim.new(_straight(), TrafficSim.Density.LIGHT, seed_)
	sim.set_traffic_groups(groups)
	sim.add_truck(z0, Lanes.X[1])
	if not is_nan(extra_z):
		sim.add_truck(extra_z, Lanes.X[3])
	for t in sim.trucks:
		t.speed = v
	return sim


func _hold(sim: RaceSim, v: float) -> void:
	for i in sim.trucks.size():
		var t: TruckSim = sim.trucks[i]
		sim.set_command(i, Commands.make(0.0, 1.0 if t.speed < v else 0.2, 0.0))


func _group_cars(sim: RaceSim) -> Array[TrafficSim.Car]:
	var out: Array[TrafficSim.Car] = []
	for c in sim.traffic.cars:
		if c.group >= 0:
			out.append(c)
	return out


func test_switch_off_no_groups() -> void:
	var route: RouteDef = load("res://data/routes/kanto_3_mountain.tres") as RouteDef
	_flags([])
	check_eq(RaceAISetup.fixed_traffic(route).size(), 0, "ritmo_disputa desligado: nenhum grupo fixo")
	_flags(["ritmo_disputa"])
	check(RaceAISetup.fixed_traffic(route).size() > 0, "ritmo_disputa ligado: os grupos da rota")
	# with no group the traffic is the one of before, bit for bit (same seed, 60 s)
	var a: RaceSim = _sim([] as Array[Dictionary])
	var b := RaceSim.new(_straight(), TrafficSim.Density.LIGHT, 21)
	b.add_truck(0.0, Lanes.X[1])
	b.trucks[0].speed = 27.0
	for k in 1800:
		_hold(a, 27.0)
		_hold(b, 27.0)
		a.step()
		b.step()
	var same: bool = a.traffic.cars.size() == b.traffic.cars.size()
	for i in mini(a.traffic.cars.size(), b.traffic.cars.size()):
		same = same and a.traffic.cars[i].z == b.traffic.cars[i].z and a.traffic.cars[i].x == b.traffic.cars[i].x
	check(same and a.trucks[0].z == b.trucks[0].z, "lista vazia = corrida de antes, bit a bit (semente 21, 60 s)")
	EconomyFlags.use_for_tests(null)


func test_enters_when_the_leader_comes_close() -> void:
	var sim: RaceSim = _sim(_groups([GROUP]))
	var cars: Array[TrafficSim.Car] = _group_cars(sim)
	check_eq(cars.size(), 2, "2 carros do grupo no fim da lista do transito")
	var entered_at: float = -1.0
	for k in 900:
		_hold(sim, 27.0)
		sim.step()
		if entered_at < 0.0 and not TrafficGroups.is_parked(cars[0]):
			entered_at = sim.trucks[0].z
			check_near(cars[0].z, 900.0, 1.0, "entra no ponto da rota (z 900)")
			check_eq(cars[0].lane, 1, "na faixa 2 dos dados (indice 1 do transito)")
	check(entered_at >= 600.0 and entered_at < 601.0, "entra quando o caminhao da frente chega a 300 m (z do caminhao %.1f)" % entered_at)


func test_entry_depends_only_on_the_leader() -> void:
	# same leader, a second truck far behind or right alongside: the group enters at the same tick
	var ticks: Array[int] = []
	for extra in [-400.0, -5.0]:
		var sim: RaceSim = _sim(_groups([GROUP]), 0.0, 27.0, 21, float(extra))
		var cars: Array[TrafficSim.Car] = _group_cars(sim)
		var at: int = -1
		for k in 900:
			_hold(sim, 27.0)
			sim.step()
			if at < 0 and not TrafficGroups.is_parked(cars[0]):
				at = sim.tick
		ticks.append(at)
	check(ticks[0] > 0 and ticks[0] == ticks[1], "mesmo tick com o outro caminhao 400 m atras ou ao lado (%s)" % str(ticks))


func test_holds_lane_and_speed_then_parks() -> void:
	var sim: RaceSim = _sim(_groups([GROUP]), 0.0, 27.0)
	var cars: Array[TrafficSim.Car] = _group_cars(sim)
	var lanes_ok: bool = true
	var speed_ok: bool = true
	var seen: bool = false
	var bot := BotDriver.new(BotDriver.Difficulty.HARD, 5, Lanes.X[1], false, true)   # drives round the group, horn held
	for k in 6000:                         # 200 s: two buses almost abreast take a while to get round
		var cmd: Commands = bot.command_for(sim, 0, DT)
		cmd.horn = true
		sim.set_command(0, cmd)
		sim.step()
		for c in cars:
			if TrafficGroups.is_parked(c):
				continue
			seen = true
			lanes_ok = lanes_ok and c.lane == (1 if c == cars[0] else 2)
			speed_ok = speed_ok and absf(c.speed - c.cruise) < 0.01
	check(seen, "o grupo entrou na pista")
	check(lanes_ok, "segura a faixa (nem a buzina do caminhao tira o carro da faixa)")
	check(speed_ok, "segura a velocidade (50 e 52 km/h)")
	check(TrafficGroups.is_parked(cars[0]) and TrafficGroups.is_parked(cars[1]), "todos passaram: estacionado de vez")
	check_eq(sim.traffic.groups.entries, 1, "entrou uma vez so (nao renasce)")


func test_same_seed_same_race() -> void:
	var trace: Array[String] = []
	for run in 2:
		var sim: RaceSim = _sim(_groups([GROUP, {"z": 2200.0, "cars": [{"lane": 1, "kind": "car", "kmh": 60.0}]}]))
		var s: String = ""
		for k in 4500:
			_hold(sim, 27.0)
			sim.step()
			if k % 300 == 0:
				for c in sim.traffic.cars:
					s += "%.3f,%.3f;" % [c.z, c.x]
		trace.append(s)
	check(trace[0] == trace[1], "mesma semente = mesmo transito com os grupos (2 vezes, 150 s)")


func test_ordinary_traffic_untouched_before_entry() -> void:
	var a: RaceSim = _sim(_groups([{"z": 5000.0, "cars": [{"lane": 2, "kind": "bus", "kmh": 50.0}]}]))
	var b: RaceSim = _sim([] as Array[Dictionary])
	for k in 1500:                           # 50 s at 27 m/s: the leader is at ~1350 m, the group waits for 4700 m
		_hold(a, 27.0)
		_hold(b, 27.0)
		a.step()
		b.step()
	var same: bool = true
	for i in b.traffic.cars.size():
		same = same and a.traffic.cars[i].z == b.traffic.cars[i].z and a.traffic.cars[i].lane == b.traffic.cars[i].lane
	check(same, "o transito comum (sorteio da semente) nao muda enquanto o grupo espera")


func test_stretch_keeps_repeats_and_drops() -> void:
	var list: Array = [{"z": 1000.0, "cars": [{"lane": 1}]}, {"z": 3000.0, "cars": [{"lane": 3}]}]
	var cut: Array[Dictionary] = TrafficGroups.for_stretch(list, 4000.0, 2800.0, 300.0)
	check_eq(cut.size(), 1, "trecho mais curto (2,8 km): o grupo de 3 km sai")
	var longer: Array[Dictionary] = TrafficGroups.for_stretch(list, 4000.0, 7600.0, 300.0)
	var zs: Array = longer.map(func(g: Dictionary) -> float: return float(g["z"]))
	check_eq(zs, [1000.0, 3000.0, 5000.0, 7000.0], "trecho mais longo (7,6 km): os grupos repetem a cada 4 km")
	var route: RouteDef = load("res://data/routes/kanto_3_mountain.tres") as RouteDef
	var st: RouteDef = RouteStretch.extended(route, 2553.2, 300.0)
	check(st.traffic_groups.size() > route.traffic_groups.size(), "fase 12 (mais longa) ganha os grupos repetidos")
	for g in st.traffic_groups:
		check(float(g["z"]) + TrafficGroups.span_m(g) <= st.length_m() - RouteStretch.EDGE_END_M, "grupo antes da chegada (z %.0f)" % float(g["z"]))


func test_sanitize() -> void:
	var g: Array[Dictionary] = TrafficGroups.sanitize([{"z": 50.0, "cars": [{"lane": 9, "kind": "tank", "kmh": 300.0}, {"kind": "car"}]}, 3])
	check_eq(g.size(), 1, "so o grupo valido")
	var c: Dictionary = g[0]["cars"][0]
	check_eq((g[0]["cars"] as Array).size(), 1, "carro sem faixa sai")
	check(c["lane"] == 3 and c["kind"] == "car" and float(c["kmh"]) == TrafficGroups.MAX_KMH, "faixa, tipo e velocidade limitados")


func test_routes_have_groups_on_the_road() -> void:
	for rid in ["kanto_1_coast", "kanto_2_viaduct", "kanto_3_mountain"]:
		var route: RouteDef = load("res://data/routes/%s.tres" % rid) as RouteDef
		var gs: Array[Dictionary] = TrafficGroups.sanitize(route.traffic_groups)
		check(gs.size() >= 2, "%s tem trânsito fixo (%d grupos)" % [rid, gs.size()])
		for g in gs:
			check(float(g["z"]) > 650.0 and float(g["z"]) + TrafficGroups.span_m(g) < route.length_m() - 300.0,
				"%s: grupo em z %.0f dentro da pista (depois do pedagio, antes da chegada)" % [rid, float(g["z"])])


func test_server_setup_and_client_same_list() -> void:
	_flags(["ritmo_disputa"])
	var route: RouteDef = load("res://data/routes/kanto_1_coast.tres") as RouteDef
	var list: Array[Dictionary] = RaceAISetup.fixed_traffic(route)
	var setup: Dictionary = {"seed": 77, "rules": {"route": "kanto_1_coast", "traffic": 0}, "grid": [
		{"idx": 0, "bot": false, "loadout": TruckConfig.basic_descriptor()}], "traffic_groups": list}
	var cs := ClientSync.new()
	cs.setup(setup, 0)
	var server := RaceSim.new(route.build_track(), 0, 77)
	server.set_traffic_groups(list)
	check_eq(cs.sim.traffic.cars.size(), server.traffic.cars.size(), "cliente com a mesma lista de carros do servidor")
	check(cs.sim.traffic.groups != null and cs.sim.traffic.groups.defs.size() == list.size(), "cliente com os mesmos grupos")
	check(Protocol.VERSION >= 40, "protocolo 40 (T-621: transito fixo no setup)")
	EconomyFlags.use_for_tests(null)


func test_server_room_groups_and_pass_kinds() -> void:
	# server room, 1 human + 1 bot, coast, light traffic, seed 11: switches on = groups in the setup and kinds of overtake
	_flags(["ritmo_disputa", "corrida_intensa"])
	var lo: Dictionary = TruckConfig.basic_descriptor()
	var room := Room.new("T621ON")
	room.add_member(100, "A", "AAAAAAAA", lo.duplicate(true))
	room.set_rules(100, {"bots": 1, "traffic": 0, "route": "kanto_1_coast"})
	room.set_ready(100, true)
	room.try_start(100, 11)
	var setup: Dictionary = room.race_setup()
	check((setup["traffic_groups"] as Array).size() > 0, "setup do servidor leva o transito fixo da rota")
	check(room.sim.traffic.groups != null, "a simulacao do servidor tem os grupos")
	check(room.sim.pass_kinds != null, "corrida_intensa no servidor: a sala classifica as ultrapassagens")
	EconomyFlags.use_for_tests(EconomyFlags.new())
	var room2 := Room.new("T621OF")
	room2.add_member(100, "A", "AAAAAAAA", lo.duplicate(true))
	room2.set_rules(100, {"bots": 1, "traffic": 0, "route": "kanto_1_coast"})
	room2.set_ready(100, true)
	room2.try_start(100, 11)
	check((room2.race_setup()["traffic_groups"] as Array).is_empty() and room2.sim.traffic.groups == null, "desligado: sem grupos")
	check(room2.sim.pass_kinds == null, "desligado: sala como antes (sem tipo de ultrapassagem)")
	EconomyFlags.use_for_tests(null)
