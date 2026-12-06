extends SceneTree
## T-601 (PROMPT 32, Parte 1): INTENSITY METER of today's race, reproducible (fixed seeds), headless, changes nothing.
## Same setup as a campaign race (race_scene_3d.gd _spawn_field + BossSetup): the stage's calibrated track (RouteStretch +
## time limit), the route's events and traffic, 1 x 1 side by side (StartGrid), the boss's truck of the stage level
## (RivalAppearance/RivalTruck), the boss AI (BossTuning, difficulty --boss-diff, default 1 = Normal), StyleCombo and
## VoiceDirector observing (as offline). The PLAYER is one of the 7 styles of tools_dev/intensity_pilots_t601.gd.
##   --who=chefes (default): the 12 stages f01..f12 against their boss
##   --who=rivais: the 3 routes against the route's common rival (freight race), route length and deadline
##   --flag=off (default): progressao_desempenho OFF = today's demo/game: stock player truck, the boss copies its engine +
##                 power_bonus; --flag=on: the workshop levels (player at the typical level of the stage, boss = RivalPerf)
##   --styles=limpo,agressivo,...  --stages=f01,...  --seeds=3  --boss-diff=0|1|2  --commit=HASH
##   --rival=proto : the rival uses the PROTOTYPE AI of the proposal (tools_dev/rival_proto_t601.gd), same truck/physics
##   --proto=v1|v2 : prototype version (v1 = chases only within 250 m of sight; v2, default = chases by race position,
##                 at most `persistence` s); --proto-risk=0.08 : extra curve tolerance when chasing (default 0.03)
##   --rival-light : the rival's decorative parts weigh what the player's weigh (proposal 8.1, question 6), same physics
##   --out=ABS_DIR : writes intensidade_<tag>.csv (one line per race), distancia_<tag>.csv (gap every 1 s, first seed
##                 only) and vozes_<tag>.csv (voice lines by trigger, per stage). <tag> = <who>_<flag>[_d<diff>]
##   --eco=p32 | --eco=ritmo_disputa,rivais_adaptativos,chefes_personalidade,dificuldade_ajustavel : T-604 switches on

##   --groups=PAT@START+EVERY : T-621 experiment: fixed traffic groups made here (PAT = ele|xad|tam, see PATTERNS) every
##                 EVERY m from START, in place of the route's (RouteDef.traffic_groups); --groups=none = no group even with
##                 ritmo_disputa on. Without --groups: exactly what race_scene_3d gives (RaceAISetup.fixed_traffic). Tag "_g..."
##   --rule=FIELD[:IDX]=V | --prof=RIVAL:FIELD[:IDX]=V | --beh=RIVAL_nN:FIELD=V : T-621 tuning EXPERIMENTS: change, in
##                 memory only, a DisputeRules value, a BossProfile value or a boss behavior (data/ai/bosses/<id>.tres)
##                 for this run (the files are not touched; the final numbers go to tools/gen_ai_data_t604.py). Tag "_x"
##   --forte-draft : the "forte" pilot closes into the rival's slipstream (8 m) before pulling out (T-604; tag "_fd")
##                 for this run (EconomyFlags.use_for_tests), the rival is built by RaceAISetup EXACTLY as race_scene_3d does
##                 (boss truck by model + equal part weight + BossProfile, DisputeBrain). Tag gets "_<abbr>" (p32 = all 4)
## Usage: godot --headless --path game -s res://tools_dev/race_intensity_t601.gd -- --out=D:/.../docs/corrida

const Pilots := preload("res://tools_dev/intensity_pilots_t601.gd")
const Meter := preload("res://tools_dev/intensity_meter_t601.gd")
const Proto := preload("res://tools_dev/rival_proto_t601.gd")
const DT: float = RaceSim.FIXED_DT
const STAGES: PackedStringArray = ["f01", "f02", "f03", "f04", "f05", "f06", "f07", "f08", "f09", "f10", "f11", "f12"]
const RIVAL_ROUTES: PackedStringArray = ["kanto_1_coast", "kanto_2_viaduct", "kanto_3_mountain"]
## Typical workshop level of the player per stage (docs/PROGRESSAO.md, T-593), used only with --flag=on.
const TYPICAL: Dictionary = {"f01": 1, "f02": 1, "f03": 2, "f04": 2, "f05": 2, "f06": 3, "f07": 3, "f08": 3, "f09": 4, "f10": 4,
	"f11": 4, "f12": 5}
const SEED0: int = 7001

var who: String = "chefes"
var flag_on: bool = false
var boss_diff: int = 1
var proto_risk: float = -1.0           # --proto-risk=0.08: curve tolerance of the prototype when chasing (-1 = its default)
var rival_light: bool = false          # --rival-light: the rival's parts weigh what the player's weigh (proposal 8.1, question 6)
var proto_version: int = 2             # --proto=v1|v2 (tools_dev/rival_proto_t601.gd)
var proto: bool = false                # --rival=proto: the rival is the PROTOTYPE AI (tools_dev/rival_proto_t601.gd)
var commit: String = "?"
var eco: PackedStringArray = []        # T-604: switches on for this run
var forte_draft: bool = false          # T-604: --forte-draft = the "forte" pilot closes into the rival's slipstream to pass
var pokes: PackedStringArray = []     # T-621: --rule/--prof/--beh experiments (in memory)
var _poked: Array[Object] = []       # keeps the poked resources alive (a freed resource is re-read from disk: poke lost)
var group_spec: String = ""            # T-621: --groups=PAT@START+EVERY | none ("" = the route's, as the game)
## T-621: experimental group shapes (lane 1..3, dz m, kind, km/h). The final ones live in the route data.
const PATTERNS: Dictionary = {
	"ele": [{"lane": 2, "dz": 0.0, "kind": "bus", "kmh": 50.0}, {"lane": 3, "dz": 2.0, "kind": "bus", "kmh": 52.0},
		{"lane": 1, "dz": 30.0, "kind": "car", "kmh": 62.0}],
	"xad": [{"lane": 1, "dz": 0.0, "kind": "car", "kmh": 60.0}, {"lane": 2, "dz": 35.0, "kind": "bus", "kmh": 52.0},
		{"lane": 3, "dz": 70.0, "kind": "car", "kmh": 60.0}],
	"tam": [{"lane": 1, "dz": 0.0, "kind": "bus", "kmh": 50.0}, {"lane": 2, "dz": 0.0, "kind": "car", "kmh": 56.0},
		{"lane": 3, "dz": 0.0, "kind": "bus", "kmh": 50.0}],
}
const P32: PackedStringArray = ["ritmo_disputa", "rivais_adaptativos", "chefes_personalidade", "dificuldade_ajustavel"]
var version: String = ""
var rows: PackedStringArray = []
var traces: PackedStringArray = []
var voices: Dictionary = {}            # stage -> {trigger: count}
var ai_us: float = 0.0
var sim_us: float = 0.0
var obs_us: float = 0.0
var ticks: int = 0

const HEAD := "seed,versao,commit,modo,fase,rota,trecho_km,rival,rival_nivel,chefe,dificuldade_chefe,dificuldade_bot,caminhao_jogador,nivel_jogador,nivel_rival,hora,clima,transito,estilo,resultado,t_jogador_s,t_rival_s,dur_s,ultrap_dadas,ultrap_sofridas,trocas_lideranca,quase_batidas_rival,rente_transito,batidas_rival,batidas_transito,batidas_obstaculo,vacuo_jogador_s,vacuo_rival_s,dist_media_m,dist_max_m,dist_final_m,jogador_frente_pct,contato_s,morta_s,max_sem_contato_s,passadas_no_rival,rival_largado,rival_retomou,momentos,intervalo_medio_s,max_sem_evento_s,rival_fechadas,rival_espelhou,rival_cortes,lado_a_lado,rival_saiu_pista,susto_passing,falas,assist_s,jog_buzina_s,jog_passing_s,rival_caiu,rival_voltou,jogador_caiu,jogador_voltou,eventos,rival_defesas,rival_ataques,momentos_v1,intervalo_v1_s,max_sem_evento_v1_s,interruptores"


func _initialize() -> void:
	var styles: PackedStringArray = Pilots.STYLES
	var stages: PackedStringArray = STAGES if who == "chefes" else RIVAL_ROUTES
	var seeds: int = 3
	var seed_from: int = 0                 # T-604: --seed-from=N starts at SEED0 + N (and traces that one)
	var out_dir: String = ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--who="):
			who = a.substr(6)
		elif a.begins_with("--flag="):
			flag_on = a.substr(7) == "on"
		elif a.begins_with("--styles="):
			styles = a.substr(9).split(",")
		elif a.begins_with("--stages="):
			stages = a.substr(9).split(",")
		elif a.begins_with("--seed-from="):
			seed_from = int(a.substr(12))
		elif a.begins_with("--seeds="):
			seeds = int(a.substr(8))
		elif a.begins_with("--boss-diff="):
			boss_diff = int(a.substr(12))
		elif a == "--rival=proto":
			proto = true
		elif a.begins_with("--proto-risk="):
			proto_risk = float(a.get_slice("=", 1))
		elif a == "--rival-light":
			rival_light = true
		elif a.begins_with("--proto="):
			proto_version = int(a.get_slice("=", 1).trim_prefix("v"))
		elif a.begins_with("--commit="):
			commit = a.substr(9)
		elif a == "--forte-draft":
			forte_draft = true
		elif a.begins_with("--groups="):
			group_spec = a.substr(9)
		elif a.begins_with("--rule=") or a.begins_with("--prof=") or a.begins_with("--beh="):
			pokes.append(a.substr(2))
		elif a.begins_with("--eco="):
			var v: String = a.substr(6)
			eco = P32 if v == "p32" else v.split(",", false)
		elif a.begins_with("--out="):
			out_dir = a.substr(6)
	if who == "rivais" and stages == STAGES:
		stages = RIVAL_ROUTES
	version = String(ProjectSettings.get_setting("application/config/version", "?"))
	var ef := EconomyFlags.new()                    # T-604: only the switches asked for (never the user file)
	for n in eco:
		ef.set(n, true)
	EconomyFlags.use_for_tests(ef)
	for pk in pokes:
		_poke(pk)
	rows.append(HEAD)
	traces.append("fase,estilo,seed,t,gap_m,jogador_kmh,rival_kmh,faixa_jogador,faixa_rival")
	var t0: int = Time.get_ticks_msec()
	for sid in stages:
		for style in styles:
			for s in seeds:
				_race(sid, style, SEED0 + seed_from + s, s == 0)
	var tag: String = "%s_%s%s%s%s%s" % [who, "flag" if flag_on else "atual", ("_d%d" % boss_diff) if boss_diff != 1 else "",
		("_proto" if proto_version >= 2 else "_proto_v1") if proto else "",
		("_r%02d" % int(round(proto_risk * 100.0))) if proto and proto_risk >= 0.0 else "", "_leve" if rival_light else ""]
	if not eco.is_empty():
		tag += "_p32" if eco == P32 else "_" + "-".join(Array(eco).map(func(n: String) -> String: return n.substr(0, 5)))
	if forte_draft:
		tag += "_fd"
	if group_spec != "":
		tag += "_g" + group_spec.replace("@", "").replace("+", "_")
	if not pokes.is_empty():
		tag += "_x"
	print("T601 %d corridas em %.0f s; custo medio por tick (2 caminhoes): IA %.1f us, fisica %.1f us, observadores %.1f us" % [
		rows.size() - 1, (Time.get_ticks_msec() - t0) / 1000.0, ai_us / maxf(ticks, 1), sim_us / maxf(ticks, 1), obs_us / maxf(ticks, 1)])
	if out_dir != "":
		DirAccess.make_dir_recursive_absolute(out_dir)
		_write(out_dir.path_join("intensidade_%s.csv" % tag), rows)
		_write(out_dir.path_join("distancia_%s.csv" % tag), traces)
		var vl: PackedStringArray = ["fase,gatilho,falas"]
		for st in voices:
			var d: Dictionary = voices[st]
			for k in d:
				vl.append("%s,%s,%d" % [st, k, int(d[k])])
		_write(out_dir.path_join("vozes_%s.csv" % tag), vl)
	quit(0)


func _write(path: String, lines: PackedStringArray) -> void:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	f.store_string("\n".join(lines) + "\n")
	f.close()
	print("T601 gravado %s (%d linhas)" % [path, lines.size()])


## One race. Returns nothing; appends the CSV row (and the trace for the first seed).
func _race(sid: String, style: String, seed_: int, keep_trace: bool) -> void:
	var route: RouteDef
	var rv: RivalDef
	var stage_level: int = 0
	var tod: String = ""
	var climate: String = ""
	var is_stage: bool = who == "chefes"
	if is_stage:
		var st: StageDef = StageCatalog.find(sid)
		var camp: CampaignStageDef = load("res://data/campaign/%s.tres" % sid) as CampaignStageDef
		rv = RivalCatalog.find(String(camp.rival_id))
		route = RouteStretch.extended(st.route(), st.extra_length_m, st.time_limit())
		stage_level = st.rival_level
		tod = String(camp.time_id())
		climate = camp.climate_id()
	else:
		route = load("res://data/routes/%s.tres" % sid) as RouteDef
		rv = RivalCatalog.find_or_stub(String(route.rival_id), "t601")
		tod = String(route.get("time_of_day")) if "time_of_day" in route else ""
		climate = "-"
	var track: Track = route.build_track()
	track.events = route.build_events(track, seed_)
	var sim := RaceSim.new(track, route.traffic, seed_)
	sim.deadline = route.deadline() + track.events.time_allowance()
	sim.set_traffic_groups(_groups(route, track))     # T-621: as race_scene_3d (or the --groups experiment)
	# player (slot 0): stock truck (flag off) or the typical workshop level of the stage (flag on)
	var pl: int = int(TYPICAL.get(sid, 2)) if flag_on else 0
	var pdesc: Dictionary = TruckConfig.basic_descriptor()
	pdesc["body"] = "base"
	if flag_on:
		pdesc["perf"] = PerfCatalog.uniform(pl)
	var g0: Vector2 = StartGrid.slot(0, 2)
	sim.add_truck(g0.x, g0.y)
	TruckConfig.apply(sim.trucks[0], pdesc)
	sim.trucks[0].is_bot = false
	var pilot: BotDriver = Pilots.make(style, 100, g0.y, 1)
	pilot.set("draft_attack", forte_draft)
	# rival (slot 1): the level's truck, as race_scene_3d builds it
	var g1: Vector2 = StartGrid.slot(1, 2)
	sim.add_truck(g1.x, g1.y)
	var t1: TruckSim = sim.trucks[1]
	t1.is_bot = true
	var ch: Dictionary = RivalAppearance.choose({}, rv, sid if is_stage else "", stage_level)
	var lv: RivalLevelDef = ch["def"]
	var lv_n: int = lv.level if lv != null else 0
	if lv == null:
		lv = RivalLevelDef.from_legacy(rv, 1, rv.body if rv.body != "" else "base")
	var built: Dictionary = RivalTruck.build(lv)
	if bool(built["custom_mech"]):
		TruckConfig.apply(t1, built["descriptor"])
	else:
		var parts: Array[Dictionary] = []
		for d in built["defs"]:
			parts.append((d as PartDef).to_sim_part())
		t1.set_loadout(parts)
	var bot: BotDriver = Proto.new(rv.difficulty, 101, g1.y, true) if proto else BotDriver.new(rv.difficulty, 101, g1.y, true)
	var is_boss: bool = rv.boss and is_stage
	var wet: bool = RaceClimate.rain(climate) if is_stage else false
	var prof: BossProfile = BossProfile.find(rv.id) if is_boss and RaceAISetup.on("chefes_personalidade") else null
	var lv1: int = maxi(lv_n, 1)
	if proto:
		bot.set("version", proto_version)
		if proto_risk >= 0.0:
			bot.set("risk", proto_risk)
	var rival_lv: String = "-"
	if prof != null:                                # T-604: exactly race_scene_3d._spawn_field with chefes_personalidade
		var bt: Dictionary = RaceAISetup.boss_truck(t1, bot, prof, lv1, built, sim.trucks[0], pdesc, boss_diff, flag_on, sid, wet)
		rival_lv = str(bt["perf_level"]) if flag_on else "copia+%d%%" % int(round(float(bt["power_bonus"]) * 100.0))
	elif rv.boss and is_stage:
		BossSetup.apply(t1, bot, pdesc, boss_diff, not flag_on)
		if flag_on:
			var blv: int = RivalPerf.boss_level(pdesc["perf"], sid, boss_diff)
			PerfApply.apply(t1, PerfCatalog.uniform(blv))
			rival_lv = str(blv)
		else:
			rival_lv = "copia+%d%%" % int(round(float(BossTuning.current().params(boss_diff)["power_bonus"]) * 100.0))
	else:
		if RaceAISetup.light_rivals():              # T-606: as race_scene_3d (common rival: parts weigh what the player's do)
			RaceAISetup.match_parts_weight(t1, sim.trucks[0])
		if flag_on:
			PerfApply.apply(t1, RivalPerf.rival_levels(pdesc["perf"]))
			rival_lv = str(RivalPerf.rival_level(pdesc["perf"]))
	var ctx: DisputeContext = RaceAISetup.context(boss_diff, is_boss)   # T-604: null = ritmo_disputa off
	if ctx != null and not proto:
		var beh: RivalBehavior = RaceAISetup.boss_behavior(prof, lv1, rv) if prof != null else RaceAISetup.behavior_for(rv, 101)
		RaceAISetup.attach(bot, beh, ctx, 101, RaceAISetup.difficulty_for(boss_diff if is_boss else rv.difficulty, boss_diff))
	if rival_light:
		var p0: TruckSim = sim.trucks[0]
		t1.set_mass(maxf(p0.mass - p0.base_mass - p0.cargo_kg, 0.0), t1.cargo_kg)
	# observers, as offline (StyleCombo + VoiceDirector)
	var combo := StyleCombo.new()
	combo.setup(2, route.tunnels, 1 if rv.boss else -1)
	var vd := VoiceDirector.new()
	var vids: Array[String] = [VoiceBank.PLAYER_DEFAULT, rv.voice if VoiceBank.is_valid(rv.voice) else VoiceBank.bot_voice(seed_, 1)]
	vd.setup(vids, seed_, true, true)
	vd.drivers = {1: bot}
	var m: Meter = Meter.new()
	m.reset(bot)
	var limit: float = sim.deadline + 60.0
	var pp: Object = pilot
	while not sim.is_over() and sim.time < limit:
		var a0: int = Time.get_ticks_usec()
		sim.set_command(0, pilot.command_for(sim, 0, DT))
		sim.set_command(1, bot.command_for(sim, 1, DT))
		var a1: int = Time.get_ticks_usec()
		sim.step()
		var a2: int = Time.get_ticks_usec()
		var evs: Array[Dictionary] = sim.drain_events()
		evs.append_array(combo.step(sim, evs))
		var vev: Array[Dictionary] = vd.step(sim, evs)
		m.tick(sim, evs, vev)
		var a3: int = Time.get_ticks_usec()
		ai_us += a1 - a0
		sim_us += a2 - a1
		obs_us += a3 - a2
		ticks += 1
	var p: TruckSim = sim.trucks[0]
	m.finish(sim, p.finish_time if p.finish_time > 0.0 else sim.time)
	var res: String = "vitoria" if p.finish_position == 1 and not p.timed_out else ("prazo" if p.timed_out or p.finish_position == 0 else "derrota")
	var rr: Dictionary = m.r
	var vb: Dictionary = voices.get(sid, {})
	for k in m.voice_by_trigger:
		vb[k] = int(vb.get(k, 0)) + int(m.voice_by_trigger[k])
	voices[sid] = vb
	var ev_txt: String = "rival_pecas=%d;jog_massa=%d;rival_massa=%d;rival_corpo=%s" % [t1.loadout.size(), int(p.mass), int(t1.mass), String(built["body"])]
	if sim.traffic != null and sim.traffic.groups != null:     # T-621: fixed traffic groups that entered the road
		ev_txt += ";grupos=%d/%d" % [sim.traffic.groups.entries, sim.traffic.groups.defs.size()]
	if proto:
		ev_txt += ";proto_perseguindo_s=%.0f;proto_vacuo=%d;proto_ataques=%d;proto_defesas=%d" % [float(bot.get("chase_s")),
			int(bot.get("draft_moves")), int(bot.get("attacks")), int(bot.get("defends"))]
	if bot.brain != null:                           # T-604: what the dispute AI did (counts, s per state, adaptation)
		var br: DisputeBrain = bot.brain
		for k in br.counts:
			ev_txt += ";ia_%s=%d" % [k, int(br.counts[k])]
		for si in DisputeBrain.STATE_IDS.size():
			ev_txt += ";s_%s=%.0f" % [DisputeBrain.STATE_IDS[si], br.state_s[si]]
		for k in br.adapt_hits:
			ev_txt += ";adapt_%s=%d" % [k, int(br.adapt_hits[k])]
		if br.phase2_t >= 0.0:
			ev_txt += ";fase2_t=%.0f" % br.phase2_t
		ev_txt += ";perfil=%s" % String(br.behavior.id)
	if style == "agressivo":
		ev_txt += ";empurroes_tentados=%d" % int(pp.get("shoves_tried"))
	elif style == "defensivo":
		ev_txt += ";bloqueios_tentados=%d" % int(pp.get("blocks_tried"))
	elif style == "freia_tarde":
		ev_txt += ";freadas_fortes=%d" % int(pp.get("late_brakes"))
	var cols: Array = [seed_, version, commit, "flag" if flag_on else "atual", sid, String(route.id), "%.2f" % (route.length_m() / 1000.0),
		String(rv.id), lv_n, "sim" if rv.boss else "nao", boss_diff if rv.boss else -1, rv.difficulty, "base/eng_i6_std",
		pl if flag_on else 0, rival_lv, tod, climate, route.traffic, style, res,
		"%.1f" % (p.finish_time if p.finish_time > 0.0 else -1.0),
		"%.1f" % (t1.finish_time if t1.finish_time > 0.0 else -1.0), "%.1f" % float(rr["dur_s"]),
		rr["overtakes_given"], rr["overtakes_suffered"], rr["lead_changes"], rr["near_miss_rival"], rr["close_traffic"],
		rr["hits_rival"], rr["hits_traffic"], rr["hits_obstacle"], "%.1f" % float(rr["draft_player_s"]), "%.1f" % float(rr["draft_rival_s"]),
		"%.1f" % float(rr["gap_mean_m"]), "%.1f" % float(rr["gap_max_m"]), "%.1f" % float(rr["gap_final_m"]), "%.0f" % float(rr["ahead_pct"]),
		"%.1f" % float(rr["contact_s"]), "%.1f" % float(rr["dead_s"]), "%.1f" % float(rr["max_no_contact_s"]), rr["passes_on_rival"],
		rr["separated"], rr["recaptured"], rr["moments"], "%.1f" % float(rr["mean_between_s"]), "%.1f" % float(rr["max_no_moment_s"]),
		rr["rival_press"], rr["rival_mirror"], rr["rival_cut_in"], rr["side_by_side"], rr["rival_off_road"], rr["passing_scare"],
		rr["voice_lines"], "%.1f" % float(rr["assist_s"]), "%.1f" % (int(pp.get("horn_ticks")) * DT),
		"%.1f" % (int(pp.get("passing_ticks")) * DT), rr["rival_dropped"], rr["rival_back"], rr["player_dropped"],
		rr["player_back"], ev_txt, rr["rival_defend"], rr["rival_attack"], rr["moments_v1"], "%.1f" % float(rr["mean_between_v1_s"]),
		"%.1f" % float(rr["max_no_moment_v1_s"]), "+".join(eco) if not eco.is_empty() else "-"]
	var line: String = ",".join(cols.map(func(v: Variant) -> String: return str(v)))
	rows.append(line)
	print("T601 %s %-12s seed=%d %s caiu/voltou rival=%d/%d jogador=%d/%d" % [sid, style, seed_, res, rr["rival_dropped"],
		rr["rival_back"], rr["player_dropped"], rr["player_back"]])
	print("T601 %s %-12s seed=%d %s dadas=%d sofridas=%d dist_max=%.0f morta=%.0f s retomou=%d/%d max_sem_evento=%.0f s" % [sid, style,
		seed_, res, int(rr["overtakes_given"]), int(rr["overtakes_suffered"]), float(rr["gap_max_m"]), float(rr["dead_s"]),
		int(rr["recaptured"]), int(rr["separated"]), float(rr["max_no_moment_s"])])
	if keep_trace:
		for tl in m.trace:
			traces.append("%s,%s,%d,%s" % [sid, style, seed_, tl])


## T-621: the fixed traffic of this race: the route's (RaceAISetup.fixed_traffic, as the game) or the --groups experiment.
func _groups(route: RouteDef, track: Track) -> Array[Dictionary]:
	if group_spec == "":
		return RaceAISetup.fixed_traffic(route)
	var out: Array[Dictionary] = []
	if group_spec == "none":
		return out
	var pat: String = group_spec.get_slice("@", 0)
	var rest: String = group_spec.get_slice("@", 1)
	var z: float = float(rest.get_slice("+", 0))
	var every: float = maxf(float(rest.get_slice("+", 1)), 200.0)
	while z < track.length_m - 500.0:
		out.append({"z": z, "cars": PATTERNS.get(pat, PATTERNS["ele"])})
		z += every
	return TrafficGroups.sanitize(out)


## T-621: one tuning experiment, in memory only ("rule=fight_ease:0=0.94", "prof=boss_punk:power_add:1=0.08",
## "beh=boss_punk_n2:risk=0.08"). The loaded resources are cached, so the race builders see the change.
func _poke(spec: String) -> void:
	var kind: String = spec.get_slice("=", 0)
	var head: String = spec.substr(kind.length() + 1)          # after "rule=" / "prof=" / "beh="
	var target: Object = null
	var rest: String = head
	if kind == "rule":
		target = DisputeRules.current()
	elif kind == "prof":
		target = BossProfile.find(StringName(head.get_slice(":", 0)))
		rest = head.substr(head.get_slice(":", 0).length() + 1)
	elif kind == "beh":
		target = load("res://data/ai/bosses/%s.tres" % head.get_slice(":", 0))
		rest = head.substr(head.get_slice(":", 0).length() + 1)
	var lhs: String = rest.get_slice("=", 0)
	var val: float = float(rest.get_slice("=", 1))
	var field: String = lhs.get_slice(":", 0)
	if target == null or not field in target:
		push_error("T621 --%s: nao achei %s" % [kind, lhs])
		return
	if lhs.contains(":"):
		var arr: Variant = target.get(field)
		var i: int = int(lhs.get_slice(":", 1))
		if arr is PackedFloat32Array:
			var pa: PackedFloat32Array = arr
			pa[i] = val
			target.set(field, pa)
		elif arr is PackedInt32Array:
			var pi: PackedInt32Array = arr
			pi[i] = int(val)
			target.set(field, pi)
	elif typeof(target.get(field)) == TYPE_INT:
		target.set(field, int(val))
	elif typeof(target.get(field)) == TYPE_BOOL:
		target.set(field, val != 0.0)
	else:
		target.set(field, val)
	_poked.append(target)
	print("T621 experimento %s -> %s" % [spec, str(target.get(field))])
