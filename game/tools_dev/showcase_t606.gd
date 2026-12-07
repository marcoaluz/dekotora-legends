extends SceneTree
## T-606 (PROMPT 32 Parte 2 item 13; docs/CORRIDA_E_CHEFES.md 7, pergunta 14 = tools_dev): the SHOWCASE for the trailer.
## For each scenario it runs the REAL race of a Campaign stage (the race scene in cinema mode, headless, faster than real
## time) with a few seeds of the reference pilot, finds the moment in what the simulation reported (ShowcaseMoments: tight
## pass, shove and revenge, boss crash, duel in the rain, tunnel) and writes a cinema shot that starts 3 s before it,
## without HUD and with free cameras: tools/cinema/shots/s0N_*.json. Nothing is fabricated: the shot replays the same
## race (same stage, route, climate, seeds and switches) and only skips the minutes before the moment (RaceCinema "ff_s").
## The traffic is the route's (fixed); each try changes the reference pilot's seed and the track events' seed (seed + 4).
## Run (project root):
##   godot --headless --path game -s res://tools_dev/showcase_t606.gd [-- --only=s01 --seeds=6 --truck=hero]
## Watch one in a window:   godot --path game res://scenes/race/race3d.tscn -- --cinema=ABS/tools/cinema/shots/s01_....json
## Record the video:        python tools/cinema/record.py tools/cinema/shots/s01_....json   (tools/cinema/README.md)
## Result table: docs/corrida/t606/vitrine/momentos.csv

## T-608: the 6 race switches, exactly what data/economy/flags.tres ships (--eco= turns every OTHER switch off, so the
## run does not depend on this PC's Options > Advanced file)
const ECO := "--eco=ritmo_disputa,rivais_adaptativos,chefes_personalidade,dificuldade_ajustavel,corrida_cinematica,corrida_intensa"
## T-608: the cinema's reference pilot (BotDriver) gets STUCK in today's races: on the coast it stops for good at ~1.68 km
## behind a track event (closure), and from the grid it was squeezed onto the right shoulder at the toll (~15 s) and crawled
## there at 14 m/s. So every scan found nothing. The scans now run without track events (NO_EVENTS = --no-events, like the
## a01 shot; the fixed traffic of the route stays) and the scenarios with "start_m" start there (RaceDemo --start=, both
## trucks side by side at START_SPEED), past the toll plaza. The bug itself is reported to the coordinator (T-608).
const NO_EVENTS: bool = true
const START_M: float = 600.0
const START_SPEED: float = 22.0
const SCENARIOS: Array[Dictionary] = [
	{"name": "s01_rente_serra_noite", "start_m": START_M, "stage": "f01", "route": "kanto_3_mountain", "climate": "night", "find": "rente", "title": "Passada rente na serra à noite (Daigo)",
		"cams": [["chase", 0.0], ["overtake", 2.4]]},
	{"name": "s02_encostao_revanche", "start_m": START_M, "stage": "f07", "route": "kanto_1_coast", "climate": "dusk", "find": "encostao", "title": "Encostão e revanche (Takeshi, nível 2)",
		"cams": [["chase", 0.0], ["rival", 3.0], ["tele_rear", 6.0]]},
	{"name": "s03_batida_chefe", "start_m": START_M, "stage": "f04", "route": "kanto_3_mountain", "climate": "day", "find": "batida", "title": "Batida do chefe (Ren Kurogane)",
		"cams": [["drone", 0.0], ["rival", 2.6]]},
	{"name": "s04_duelo_chuva", "start_m": START_M, "stage": "f08", "route": "kanto_2_viaduct", "climate": "night_rain", "find": "duelo", "title": "Duelo na chuva à noite (Reika Nakamura, nível 2)",
		"cams": [["chase", 0.0], ["side_low", 2.5]]},
	{"name": "s05_tunel", "start_m": START_M, "stage": "f01", "route": "kanto_3_mountain", "climate": "night", "find": "tunel", "title": "Túnel com o rival colado (serra)",
		"cams": [["chase", 0.0], ["tele_rear", 3.0]]},
	{"name": "s06_largada", "stage": "f12", "route": "kanto_3_mountain", "climate": "night", "find": "", "title": "Largada contra o Daichi Shirogane",
		"cams": [["side_low", 0.0], ["chase", 3.5]]},
	# T-608: slipstream behind the boss (a common rival on the coast, no stage, gave nothing in 6 seeds)
	{"name": "s07_vacuo", "start_m": START_M, "stage": "f03", "route": "kanto_1_coast", "climate": "day", "find": "vacuo", "title": "Vácuo atrás do Takeshi Mori (costa de dia)",
		"cams": [["chase", 0.0], ["tele_rear", 3.5]]},
	{"name": "s08_vacuo_transito", "start_m": START_M, "stage": "", "route": "kanto_1_coast", "climate": "day", "find": "vacuo_any", "title": "Vácuo no trânsito (costa de dia, rival comum Sakura Tachibana)",
		"cams": [["chase", 0.0], ["tele_rear", 3.5]]},
	{"name": "s09_rente_rival", "start_m": START_M, "stage": "", "route": "kanto_1_coast", "climate": "day", "find": "rente", "title": "Passada rente com a rival comum Sakura Tachibana (costa de dia)",
		"cams": [["chase", 0.0], ["overtake", 2.4]]},
]
const PRE_S: float = 3.0
const SCAN_TIMEOUT_MS: int = 150000
const SHOT_S: float = 8.0

var root_dir: String = ""
## T-624: the player's truck of the scans and of the shots written (CinemaProfile: "marco" = the truck saved in the
## real profile, read only; "hero" = the garage clip's truck). Another truck races differently: re-scan, never reuse ff_s.
var truck: String = "marco"


func _initialize() -> void:
	root_dir = ProjectSettings.globalize_path("res://").path_join("..").simplify_path()
	var only: String = ""
	var seeds: int = 5
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.substr(7)
		elif a.begins_with("--seeds="):
			seeds = maxi(int(a.substr(8)), 1)
		elif a.begins_with("--truck="):
			truck = a.substr(8)
	var csv: PackedStringArray = ["cena,fase,momento,semente,t_momento_s,ff_s,arquivo"]
	DirAccess.make_dir_recursive_absolute(root_dir.path_join("docs/corrida/t606/vitrine"))
	for sc in SCENARIOS:
		if only != "" and not String(sc["name"]).begins_with(only):
			continue
		var best: Array = [-1, -1.0]             # [seed, t]
		if String(sc["find"]) == "":
			best = [7, 0.0]
		else:
			var tight: Array = [-1, -1.0, 99.0]  # rente: the tightest pass seen [seed, t, clearance m]
			for k in seeds:
				var sd: int = 7 + k
				var res: Array = _scan(sc, sd)
				var t: float = float(res[0])
				print("SHOWCASE %s semente=%d momento=%s" % [sc["name"], sd, ("%.1f s" % t) if t >= 0.0 else "nenhum"])
				if float(res[2]) < float(tight[2]):
					tight = [sd, float(res[1]), float(res[2])]
				if t >= 0.0:
					best = [sd, t]
					break
			if int(best[0]) < 0 and String(sc["find"]) == "rente" and int(tight[0]) >= 0 and float(tight[2]) <= 1.5:   # up to "clean" (section 5)
				best = [int(tight[0]), float(tight[1])]          # none under 0.9 m: the tightest real pass
				print("SHOWCASE %s: nenhuma abaixo de 0,9 m; a mais apertada = %.2f m" % [sc["name"], float(tight[2])])
			elif int(best[0]) < 0 and int(tight[0]) >= 0:
				print("SHOWCASE %s: a passada mais apertada foi a %.2f m (longe demais para a cena)" % [sc["name"], float(tight[2])])
		if int(best[0]) < 0:
			csv.append("%s,%s,%s,-,-,-,-" % [sc["name"], sc["stage"], sc["find"]])
			var stale: String = root_dir.path_join("tools/cinema/shots/%s.json" % sc["name"])
			if FileAccess.file_exists(stale):                # a shot of an older run would not be this race any more
				DirAccess.remove_absolute(stale)
			continue
		var path: String = _write_shot(sc, int(best[0]), float(best[1]))
		csv.append("%s,%s,%s,%d,%.2f,%.2f,%s" % [sc["name"], sc["stage"], sc["find"] if String(sc["find"]) != "" else "largada",
			int(best[0]), float(best[1]), maxf(float(best[1]) - PRE_S, 0.0), path.get_file()])
	var csv_path: String = root_dir.path_join("docs/corrida/t606/vitrine/momentos.csv")
	if only != "" and FileAccess.file_exists(csv_path):   # T-608: --only keeps the rows of the other scenarios
		var done: PackedStringArray = []
		for row in csv.slice(1):
			done.append(row.get_slice(",", 0))
		var merged: PackedStringArray = [csv[0]]
		for row in FileAccess.get_file_as_string(csv_path).split("\n", false).slice(1):
			if not row.get_slice(",", 0) in done:
				merged.append(row)
		merged.append_array(csv.slice(1))
		csv = merged
	var f := FileAccess.open(csv_path, FileAccess.WRITE)
	f.store_string("\n".join(csv) + "\n")
	f.close()
	print("SHOWCASE_FIM %d cenas" % (csv.size() - 1))
	quit(0)


## Runs the stage once (headless race scene, cinema scan): [first moment after 4 s (-1 = none), t of the tightest pass,
## its side clearance in m (99 = no pass)].
func _scan(sc: Dictionary, sd: int) -> Array:
	var tmp: String = OS.get_user_data_dir().path_join("showcase_scan_t606.json")
	var shot: Dictionary = {"name": "scan_" + String(sc["name"]), "scene": "race", "hud": false, "seed": sd, "event_seed": sd + 4,
		"stage": sc["stage"], "truck": truck, "intro": "none", "start": "go", "duration_s": 1, "scan": true, "find": sc["find"]}
	if float(sc.get("start_m", 0.0)) > 0.0:
		shot["start_m"] = float(sc["start_m"])
	if NO_EVENTS:
		shot["no_events"] = true
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	f.store_string(JSON.stringify(shot, " "))
	f.close()
	var res_path: String = OS.get_user_data_dir().path_join("showcase_scan_t606.txt")
	if FileAccess.file_exists(res_path):
		DirAccess.remove_absolute(res_path)
	shot["out"] = res_path
	f = FileAccess.open(tmp, FileAccess.WRITE)
	f.store_string(JSON.stringify(shot, " "))
	f.close()
	var args: PackedStringArray = ["--headless", "--path", root_dir.path_join("game"), "res://scenes/race/race3d.tscn", "--",
		"--cinema=" + tmp, "--no-intro", "--event-seed=%d" % (sd + 4), "--route=" + String(sc["route"]),
		"--climate=" + String(sc["climate"]), ECO, "--opt=music_volume=0.0"]
	if float(sc.get("start_m", 0.0)) > 0.0:
		args.append_array(PackedStringArray(["--start=%d" % int(sc["start_m"]), "--start-speed=%d" % int(START_SPEED)]))
	if NO_EVENTS:
		args.append("--no-events")
	var pid: int = OS.create_process(OS.get_executable_path(), args)
	var t0: int = Time.get_ticks_msec()
	while OS.is_process_running(pid):
		if Time.get_ticks_msec() - t0 > SCAN_TIMEOUT_MS:   # a stuck run (seen once: f07 seed 10) never blocks the rest
			OS.kill(pid)
			print("SHOWCASE aviso: %s semente %d passou de %d s, parada" % [sc["name"], sd, SCAN_TIMEOUT_MS / 1000])
			break
		OS.delay_msec(250)
	var log: String = FileAccess.get_file_as_string(res_path) if FileAccess.file_exists(res_path) else ""
	var tight: Array = [-1.0, 99.0]
	for m in RegEx.create_from_string("SHOWCASE_PASS t=([0-9.]+) por=[0-9]+ folga=(-?[0-9.]+)").search_all(log):
		if float(m.get_string(1)) >= 4.0 and float(m.get_string(2)) < float(tight[1]):
			tight = [float(m.get_string(1)), float(m.get_string(2))]
	if not log.contains("SHOWCASE_DONE"):
		print("SHOWCASE aviso: varredura sem fim (%s semente %d)" % [sc["name"], sd])
	for m in RegEx.create_from_string("SHOWCASE_MOMENT kind=[a-z_]+ t=([0-9.]+)").search_all(log):
		if float(m.get_string(1)) >= 4.0:
			return [float(m.get_string(1)), tight[0], tight[1]]
	return [-1.0, tight[0], tight[1]]


func _write_shot(sc: Dictionary, sd: int, t: float) -> String:
	var ff: float = maxf(t - PRE_S, 0.0)
	var cams: Array = []
	for c in sc["cams"]:
		cams.append({"at": snappedf(ff + float(c[1]), 0.01), "cam": String(c[0]), "blend": 0.5 if float(c[1]) > 0.0 else 0.0})
	var shot: Dictionary = {"name": sc["name"], "scene": "race", "title": sc["title"] + " (T-606, corrida real)",
		"hud": false, "seed": sd, "event_seed": sd + 4, "stage": sc["stage"], "route": sc["route"], "climate": sc["climate"], "truck": truck, "intro": "none",
		"start": "go", "pre_s": PRE_S if ff <= 0.0 else 0.0, "ff_s": snappedf(ff, 0.01), "duration_s": SHOT_S,
		"cameras": cams, "events": [], "args": [ECO], "music": false}
	if float(sc.get("start_m", 0.0)) > 0.0:
		shot["start_m"] = int(sc["start_m"])
		shot["start_speed"] = START_SPEED
	if NO_EVENTS:
		shot["no_events"] = true
	var path: String = root_dir.path_join("tools/cinema/shots/%s.json" % sc["name"])
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(shot, " ") + "\n")
	f.close()
	return path
