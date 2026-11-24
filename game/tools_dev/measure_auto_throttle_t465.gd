extends SceneTree
## T-465: o acelerador "sempre no fundo" perde tempo nas curvas? (so leitura: nao mexe em perfil nem em numeros do jogo)
## Mesma corrida da T-432 (duelo 1 contra 1 da Campanha: jogador x rival da rota, StartGrid, transito da rota), com o
## "jogador" dirigido por um BotDriver (dificil, sem fechar ninguem) em tres jeitos de pisar:
##   manual = o bot de sempre (alivia e freia antes da curva: um bom jogador com o polegar no pedal);
##   auto   = acelerar automatico (regra do AutoThrottle.throttle): o bot so decide o FREIO; sem frear, pedal no fundo;
##   fundo  = pe no fundo e NUNCA freia (o jogador que liga o automatico e esquece o freio).
## A direcao (troca de faixa) e a mesma do bot nos tres. Mede: tempo de chegada, desfecho, carga, quanto tempo raspou o
## pneu (curve_ratio > 1) e escapou da faixa (escaping), batidas.
## Uso: godot --headless --path game -s res://tools_dev/measure_auto_throttle_t465.gd -- [--seeds=6] [--solo]
##      --solo = sem o rival (so o jogador e o transito: isola o efeito das curvas)

const ROUTES: Array[String] = ["kanto_1_coast", "kanto_2_viaduct", "kanto_3_mountain"]
const MODES: Array[String] = ["manual", "auto", "fundo"]
const BRAKE_LIFT: float = 0.05            # = AutoThrottle.BRAKE_LIFT
const DEMO_PARTS: Array[String] = ["fb_wrap_chrome", "visor_lamp_row", "deck_led_box", "skirt_neon_twin", "rb_chrome",
	"mural_ryu_nami", "hub_chrome", "grille_bars_led", "aux_round_lamps_pair", "rocket_led", "boxlight_dash_r",
	"boxlight_dash_l", "fender_extension", "rearpaint_hoo"]


func _initialize() -> void:
	var seeds: int = 6
	var solo: bool = false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--seeds="):
			seeds = int(a.substr(8))
		elif a == "--solo":
			solo = true
	print("T-465 acelerar automatico: %d sementes por rota, %s" % [seeds, "solo (sem rival)" if solo else "duelo com o rival"])
	print("%-17s %-7s %8s %8s %6s %7s %8s %8s %6s" % ["rota", "modo", "tempo", "dif", "venceu", "carga", "raspou_s", "escap_s", "batid"])
	var total: Dictionary = {}
	for r in ROUTES:
		var route: RouteDef = load("res://data/routes/%s.tres" % r) as RouteDef
		var rv: RivalDef = RivalCatalog.find(String(route.rival_id))
		var base_t: float = 0.0
		for m in MODES:
			var acc: Dictionary = {"time": 0.0, "wins": 0, "cargo": 0.0, "scrape": 0.0, "escape": 0.0, "hits": 0, "n": 0, "unfinished": 0}
			for s in seeds:
				var row: Dictionary = _run(route, rv, 7000 + s * 131, m, solo)
				acc["n"] = int(acc["n"]) + 1
				if float(row["time"]) > 0.0:
					acc["time"] = float(acc["time"]) + float(row["time"])
				else:
					acc["unfinished"] = int(acc["unfinished"]) + 1
				acc["wins"] = int(acc["wins"]) + (1 if bool(row["win"]) else 0)
				acc["cargo"] = float(acc["cargo"]) + float(row["cargo"])
				acc["scrape"] = float(acc["scrape"]) + float(row["scrape"])
				acc["escape"] = float(acc["escape"]) + float(row["escape"])
				acc["hits"] = int(acc["hits"]) + int(row["hits"])
			var n: float = float(acc["n"])
			var fin: float = maxf(n - float(acc["unfinished"]), 1.0)
			var t: float = float(acc["time"]) / fin
			if m == "manual":
				base_t = t
			print("%-17s %-7s %8.2f %+8.2f %3d/%-2d %7.2f %8.2f %8.2f %6.1f%s" % [r, m, t, t - base_t, int(acc["wins"]), int(n),
				float(acc["cargo"]) / n, float(acc["scrape"]) / n, float(acc["escape"]) / n, float(acc["hits"]) / n,
				"" if int(acc["unfinished"]) == 0 else "  (%d nao chegaram)" % int(acc["unfinished"])])
			var tot: Dictionary = total.get(m, {"dt": 0.0, "wins": 0, "n": 0})
			tot["dt"] = float(tot["dt"]) + (t - base_t)
			tot["wins"] = int(tot["wins"]) + int(acc["wins"])
			tot["n"] = int(tot["n"]) + int(n)
			total[m] = tot
	print("--- media das 3 rotas (segundos a mais que o manual por corrida; vitorias)")
	for m in MODES:
		var tot: Dictionary = total[m]
		print("%-7s %+7.2f s   %d/%d" % [m, float(tot["dt"]) / float(ROUTES.size()), int(tot["wins"]), int(tot["n"])])
	quit(0)


func _run(route: RouteDef, rv: RivalDef, seed_: int, mode: String, solo: bool) -> Dictionary:
	var track: Track = route.build_track()
	track.events = route.build_events(track, seed_)
	var sim := RaceSim.new(track, route.traffic, seed_)
	sim.deadline = route.deadline() + track.events.time_allowance()
	sim.freight = route.freight
	var count: int = 1 if solo else 2
	var drivers: Array[BotDriver] = []
	for i in count:
		var g: Vector2 = StartGrid.slot(i, count)
		sim.add_truck(g.x, g.y)
		var t: TruckSim = sim.trucks[i]
		t.is_bot = i != 0
		var parts: Array[Dictionary] = []
		var list: Array = Array(rv.part_ids) if i == 1 else DEMO_PARTS
		for pid in list:
			var path: String = "res://data/parts/%s.tres" % String(pid)
			var d: PartDef = load(path) as PartDef if ResourceLoader.exists(path) else null
			if d != null:
				parts.append(d.to_sim_part())
		t.set_loadout(parts)
		drivers.append(BotDriver.new(rv.difficulty if i == 1 else BotDriver.Difficulty.HARD, 100 + i, g.y, i == 1, i == 0))
	var scrape: float = 0.0
	var escape: float = 0.0
	var hits: int = 0
	while not sim.is_over() and sim.time < 420.0:
		for i in count:
			var cmd: Commands = drivers[i].command_for(sim, i, RaceSim.FIXED_DT)
			if i == 0:
				cmd = _shape(cmd, mode)
			sim.set_command(i, cmd)
		sim.step()
		var me: TruckSim = sim.trucks[0]
		if me.curve_ratio > 1.0:
			scrape += RaceSim.FIXED_DT
		if me.escaping:
			escape += RaceSim.FIXED_DT
		for e in sim.drain_events():
			var ty: String = String(e.get("type", ""))
			if (ty == "truck" and (int(e["a"]) == 0 or int(e["b"]) == 0)) or (ty in ["traffic", "obstacle"] and int(e.get("truck", -1)) == 0):
				hits += 1
		if sim.trucks[0].finish_position > 0 and (solo or sim.trucks[1].finish_position > 0):
			break
	var res: Dictionary = sim.result_for(0)
	var p: TruckSim = sim.trucks[0]
	return {"time": p.finish_time if p.finish_position > 0 and not p.timed_out else -1.0, "win": String(res["outcome"]) == "win" if not solo
		else p.finish_position > 0 and not p.timed_out, "cargo": float(res["cargo"]), "scrape": scrape, "escape": escape, "hits": hits}


## The three ways of using the pedals; the steering is always the bot's.
static func _shape(cmd: Commands, mode: String) -> Commands:
	match mode:
		"auto":                 # = AutoThrottle.throttle(.., true), inline: in -s mode the autoloads it depends on are missing
			return Commands.make(cmd.steer, 0.0 if cmd.brake >= BRAKE_LIFT else 1.0, cmd.brake, cmd.passing, cmd.horn)
		"fundo":
			return Commands.make(cmd.steer, 1.0, 0.0, cmd.passing, cmd.horn)
	return cmd
