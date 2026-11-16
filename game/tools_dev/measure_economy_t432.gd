extends SceneTree
## T-432: mede o que UMA corrida faz com a economia (so leitura: nao mexe no perfil nem nos numeros do jogo).
## Duelo 1 contra 1 da Campanha (jogador x rival da rota, StartGrid), o "jogador" e um BotDriver (dificil, sem fechar
## ninguem, como no measure_duel da T-156) com um caminhao decorado (as pecas do perfil de demonstracao). Por corrida
## grava uma linha JSON: desfecho, carga, ultrapassagens, Fama, pagamento (com o bonus do combo), dano de cada peca
## (durabilidade que sobrou / maxima, quebrada), saude dos sistemas e batidas laterais (riscam murais).
## O simulador da economia (docs/economia/simulador.py) le esse arquivo para o custo de reparo e a chance de vitoria.
## Uso: godot --headless --path game -s res://tools_dev/measure_economy_t432.gd -- --seeds=8 --out=<arquivo.jsonl>
##      [--player=1] (0 facil, 1 normal, 2 dificil) [--parts=basic] (so os para-choques de fabrica)

const ROUTES: Array[String] = ["kanto_1_coast", "kanto_2_viaduct", "kanto_3_mountain"]
const DEMO_PARTS: Array[String] = ["fb_wrap_chrome", "visor_lamp_row", "deck_led_box", "skirt_neon_twin", "rb_chrome",
	"mural_ryu_nami", "hub_chrome", "grille_bars_led", "aux_round_lamps_pair", "rocket_led", "boxlight_dash_r",
	"boxlight_dash_l", "fender_extension", "rearpaint_hoo"]
const BASIC_PARTS: Array[String] = ["fb_basic", "rb_basic"]


func _initialize() -> void:
	var seeds: int = 8
	var out_path: String = "user://economy_t432.jsonl"
	var pdiff: int = BotDriver.Difficulty.HARD
	var ids: Array[String] = DEMO_PARTS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--seeds="):
			seeds = int(a.substr(8))
		elif a.begins_with("--out="):
			out_path = a.substr(6)
		elif a.begins_with("--player="):
			pdiff = int(a.substr(9))
		elif a == "--parts=basic":
			ids = BASIC_PARTS
	var f := FileAccess.open(out_path, FileAccess.WRITE)
	if f == null:
		push_error("nao consegui abrir " + out_path)
		quit(1)
		return
	for r in ROUTES:
		var route: RouteDef = load("res://data/routes/%s.tres" % r) as RouteDef
		var rv: RivalDef = RivalCatalog.find(String(route.rival_id))
		var wins: int = 0
		for s in seeds:
			var row: Dictionary = _run(route, rv, 5000 + s * 97, pdiff, ids)
			f.store_line(JSON.stringify(row))
			if String(row["outcome"]) == "win":
				wins += 1
		print("%-17s venceu %d/%d" % [r, wins, seeds])
	f.close()
	print("gravado: ", ProjectSettings.globalize_path(out_path) if out_path.begins_with("user://") else out_path)
	quit(0)


func _run(route: RouteDef, rv: RivalDef, seed_: int, pdiff: int, ids: Array[String]) -> Dictionary:
	var track: Track = route.build_track()
	track.events = route.build_events(track, seed_)
	var sim := RaceSim.new(track, route.traffic, seed_)
	sim.deadline = route.deadline() + track.events.time_allowance()
	sim.freight = route.freight
	var drivers: Array[BotDriver] = []
	for i in 2:
		var g: Vector2 = StartGrid.slot(i, 2)
		sim.add_truck(g.x, g.y)
		var t: TruckSim = sim.trucks[i]
		t.is_bot = i != 0
		var parts: Array[Dictionary] = []
		var list: Array = Array(rv.part_ids) if i == 1 else ids
		for pid in list:
			var d: PartDef = load("res://data/parts/%s.tres" % String(pid)) as PartDef if ResourceLoader.exists("res://data/parts/%s.tres" % String(pid)) else null
			if d != null:
				parts.append(d.to_sim_part())
		t.set_loadout(parts)
		drivers.append(BotDriver.new(rv.difficulty if i == 1 else pdiff, 100 + i, g.y, i == 1, i == 0))
	var combo := StyleCombo.new()
	combo.setup(2, route.tunnels, 1)
	while not sim.is_over() and sim.time < 420.0:
		for i in 2:
			sim.set_command(i, drivers[i].command_for(sim, i, RaceSim.FIXED_DT))
		sim.step()
		combo.step(sim, sim.drain_events())
		if sim.trucks[0].finish_position > 0 and sim.trucks[1].finish_position > 0:
			break
	var res: Dictionary = sim.result_for(0)
	StyleCombo.apply_to_result(res, combo.best_of(0))
	var p: TruckSim = sim.trucks[0]
	var parts_out: Array = []
	for lp in p.loadout:
		parts_out.append({"id": String(lp["id"]), "dur": float(lp["dur"]), "max": float(lp["max"]), "broken": bool(lp["broken"])})
	return {"route": String(route.id), "seed": seed_, "outcome": String(res["outcome"]), "position": int(res["position"]),
		"time": float(res["time"]), "deadline": float(res["deadline"]), "cargo": float(res["cargo"]),
		"overtakes": int(res["overtakes"]), "destaque": int(res["destaque"]), "fame": int(res["fame"]),
		"pay": int(res["pay"]), "style_best": int(res.get("style_best", 0)), "freight": int(res["freight"]),
		"side_hits": p.side_hits, "systems": {"engine": float(p.systems["engine"]), "steering": float(p.systems["steering"]),
		"cargo": float(p.systems["cargo"])}, "parts": parts_out}
