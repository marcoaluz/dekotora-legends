extends TestCase
## T-354: 3 stretches x 4 climates (night, night with rain, day, dusk) and the new race lengths (Montanha ~3:30,
## Praia ~4:00, Cidade com tunel ~5:00). The Campaign keeps its order and its fixed times; old contracts kept in the
## profile with the short deadline get the deadline of the stretch of today (read only).

const IN_TREE := true
const ROUTES: Array[String] = ["kanto_1_coast", "kanto_2_viaduct", "kanto_3_mountain"]
## Target race time (s) of each stretch = what Marco asked (T-354).
const TARGET: Dictionary = {"kanto_3_mountain": 210.0, "kanto_1_coast": 240.0, "kanto_2_viaduct": 300.0}


func _route(id: String) -> RouteDef:
	return load("res://data/routes/%s.tres" % id) as RouteDef


func test_four_climates() -> void:
	check_eq(RaceClimate.IDS.size(), 4, "4 climas")
	for c in ["night", "night_rain", "day", "dusk"]:
		check(RaceClimate.valid(c), "%s valido" % c)
		check(ResourceLoader.exists("res://data/time/%s.tres" % RaceClimate.time_id(c)), "%s tem preset de hora" % c)
	check_eq(RaceClimate.time_id("night_rain"), &"night", "noite com chuva = noite")
	check(RaceClimate.rain("night_rain"), "noite com chuva chove")
	for c in ["night", "day", "dusk"]:
		check(not RaceClimate.rain(c), "%s sem chuva" % c)
	check_eq(RaceClimate.sanitize("tempestade"), "", "clima desconhecido vira o da rota")
	check_eq(RaceClimate.sanitize(null), "", "sem clima = o da rota")
	check_eq(RaceClimate.sanitize("day"), "day", "clima valido passa")
	var all: Array[String] = RaceClimate.IDS.duplicate()
	all.append("")
	for c in all:
		check(Tr.t(RaceClimate.key(c)) != RaceClimate.key(c), "texto do clima %s" % c)


func test_twelve_variations_resolve() -> void:
	var n: int = 0
	for r in ROUTES:
		check(_route(r) != null, "rota %s" % r)
		for c in RaceClimate.IDS:
			check(TimeOfDay.by_id(RaceClimate.time_id(c)).id == RaceClimate.time_id(c), "%s + %s" % [r, c])
			n += 1
	check_eq(n, 12, "3 pistas x 4 climas")


func test_routes_keep_their_own_time_when_nobody_chooses() -> void:
	check_eq(RaceClimate.of_route(_route("kanto_1_coast")), "dusk", "Praia = entardecer")
	check_eq(RaceClimate.of_route(_route("kanto_2_viaduct")), "night", "Cidade = noite")
	check_eq(RaceClimate.of_route(_route("kanto_3_mountain")), "day", "Montanha = dia")


func test_campaign_order_and_times_unchanged() -> void:
	var st: Array[CampaignStageDef] = CampaignDef.main().all_stages()
	var ids: Array[String] = []
	for s in st:
		ids.append("%s@%s" % [s.route_id, s.climate_id()])
	check_eq(ids, ["kanto_3_mountain@night", "kanto_2_viaduct@dusk", "kanto_1_coast@day_rain", "kanto_3_mountain@night",
		"kanto_1_coast@dusk", "kanto_3_mountain@dusk", "kanto_1_coast@day", "kanto_2_viaduct@night_rain", "kanto_3_mountain@night",
		"kanto_1_coast@dusk_rain", "kanto_2_viaduct@night", "kanto_3_mountain@night"],
		"Campanha oficial (T-380, 12 fases): rota, hora e chuva de cada fase")


func test_lengths_follow_the_durations() -> void:
	var m: float = _route("kanto_3_mountain").length_m()
	var c: float = _route("kanto_1_coast").length_m()
	var v: float = _route("kanto_2_viaduct").length_m()
	check(m < c and c < v, "Montanha < Praia < Cidade (%.0f / %.0f / %.0f m)" % [m, c, v])
	for r in ROUTES:
		var rd: RouteDef = _route(r)
		check(rd.deadline() > float(TARGET[r]) * 0.95, "%s: prazo %.0f s cabe a corrida de %.0f s" % [r, rd.deadline(), TARGET[r]])
		check(rd.deadline() < float(TARGET[r]) * 1.25, "%s: prazo nao folgado demais" % r)
		for e in rd.events:
			check(float(e["z"]) + float(e["length"]) < rd.length_m() - TrackEvents.RANDOM_END_GAP, "%s: evento antes da chegada" % r)


## One race per stretch with the hard bot (route traffic, no events): finishes near the asked duration.
func test_hard_bot_time_near_the_target() -> void:
	for r in ROUTES:
		var rd: RouteDef = _route(r)
		var track: Track = rd.build_track()
		track.events = TrackEvents.new()
		var sim := RaceSim.new(track, rd.traffic, 901)
		var bots: Array[BotDriver] = []
		for k in 2:
			var idx: int = sim.add_truck(-float(k) * 14.0, Room.GRID_X[k])
			sim.trucks[idx].is_bot = true
			bots.append(BotDriver.new(2 - k, 70 + k, Room.GRID_X[k], false, true))
		while not sim.is_over() and sim.time < 500.0:
			for k in bots.size():
				sim.set_command(k, bots[k].command_for(sim, k, RaceSim.FIXED_DT))
			sim.step()
			sim.drain_events()
		var t: float = sim.trucks[0].finish_time
		check(t > 0.0, "%s: o bot chega" % r)
		check(absf(t - float(TARGET[r])) < float(TARGET[r]) * 0.12, "%s: %.1f s perto de %.0f s" % [r, t, TARGET[r]])
		check(t < rd.deadline() + track.events.time_allowance(), "%s: dentro do prazo" % r)


func test_old_contract_gets_the_new_deadline() -> void:
	var r: RouteDef = _route("kanto_1_coast")
	var old: Dictionary = {"route": "kanto_1_coast", "trait": "normal", "deadline_s": 133.0}
	check_near(Contracts.deadline_of(old), r.deadline(), 0.01, "contrato antigo: prazo do trecho de hoje")
	var per: Dictionary = {"route": "kanto_1_coast", "trait": "perishable", "deadline_s": 106.0}
	check_near(Contracts.deadline_of(per), roundf(r.deadline() * Contracts.PERISHABLE_DEADLINE), 0.01, "perecivel antigo")
	var rs: Array[RouteDef] = [r]
	var fresh: Dictionary = Contracts.generate(5, rs, func(_r: RouteDef) -> bool: return true, "base")[0]
	check_near(Contracts.deadline_of(fresh), float(fresh["deadline_s"]), 0.01, "contrato novo: prazo guardado")
	var long_one: Dictionary = {"route": "kanto_1_coast", "trait": "normal", "deadline_s": 999.0}
	check_near(Contracts.deadline_of(long_one), 999.0, 0.01, "nunca encurta um prazo")
	check_near(Contracts.deadline_of({"deadline_s": 77.0}), 77.0, 0.01, "sem trecho = o guardado")


func test_room_rules_carry_a_valid_climate() -> void:
	check(Protocol.default_rules().has("climate"), "regra climate existe")
	check(Protocol.VERSION >= 33, "protocolo subiu (pista e regra novas)")
	var room := Room.new("TEST01")
	room.host_peer = 1
	room.set_rules(1, {"climate": "night_rain"})
	check_eq(String(room.rules["climate"]), "night_rain", "sala aceita noite com chuva")
	room.set_rules(1, {"climate": "neve"})
	check_eq(String(room.rules["climate"]), "", "clima invalido = o da rota")


func _race(route_id: String, climate: String, stage: CampaignStageDef = null) -> Node:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.new_profile()
	gs.rival_test = {}
	gs.pending_contract = {}
	gs.pending_route = _route(route_id)
	gs.pending_stage = stage
	gs.pending_climate = climate
	var scene: Node = (load("res://scenes/race/race3d.tscn") as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(scene)
	return scene


func _has_rain_fx(n: Node) -> bool:
	return n.find_child("RainFx", true, false) != null


func test_race_scene_uses_the_climate() -> void:
	var s: Node = Engine.get_main_loop().root.get_node("Settings")
	var keep_rain: bool = s.fx_rain
	s.fx_rain = false
	var race: Node = _race("kanto_3_mountain", "night_rain")
	check_eq(race.climate, "night_rain", "corrida com o clima escolhido")
	check(race.rain, "chove")
	check_eq(race.tod.id, &"night", "hora = noite")
	check(race.tod.headlights, "farois acesos")
	check(_has_rain_fx(race), "efeito de chuva montado")
	race.free()
	race = _race("kanto_3_mountain", "")
	check_eq(race.climate, "day", "sem escolha = hora da rota (Montanha de dia)")
	check(not race.rain and not _has_rain_fx(race), "sem chuva")
	race.free()
	var boss: CampaignStageDef = load("res://data/campaign/f01.tres") as CampaignStageDef
	race = _race("kanto_3_mountain", "day", boss)
	check_eq(race.tod.id, &"night", "Campanha manda: a fase 1 (Daigo) corre a noite mesmo com clima escolhido")
	check(not race.rain, "Campanha sem chuva")
	race.free()
	var wet: CampaignStageDef = load("res://data/campaign/f03.tres") as CampaignStageDef   # T-380: dia com chuva
	race = _race("kanto_1_coast", "night", wet)
	check_eq(race.tod.id, &"day", "fase 3 de dia")
	check(race.rain and race.climate == "day_rain", "fase 3 com chuva (clima so da Campanha)")
	race.free()
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.pending_stage = null
	gs.pending_climate = ""
	gs.pending_route = null
	s.fx_rain = keep_rain
