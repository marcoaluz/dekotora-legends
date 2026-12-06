class_name RivalBehaviorTest
extends RefCounted
## T-606 (editor de rivais, aba Comportamento, botão ▶ Testar; docs/CORRIDA_E_CHEFES.md 10): 60 s of a REAL race of bots on
## the chosen stage (its route, its traffic, a fixed seed), the rival with his profile + the editor's adjustments and a
## dispute brain, against a reference pilot (BotDriver HARD in the player's slot, read by the brain as the human).
## The same pieces the race uses (RaceSim, RivalTruck, RaceAISetup); the brain is always on HERE (it is a test of the
## profile), whatever the switches say; nothing is saved and the game is not touched. Pure and deterministic.
## Returns {gaps: PackedFloat32Array (player ahead + / behind -, every SAMPLE_S), events: [{t, what}], counts, state_s,
## seconds, stage, player_pos}.

const SAMPLE_S: float = 0.5
const SEED: int = 7001
const SHOWN: Array[String] = ["chase_start", "attack", "punish_error", "door_closed", "vanish_mirror", "recover",
	"recovered_contact", "risk_taken", "phase_two", "error", "adapt_left", "adapt_right", "adapt_noticed"]


static func run(rv: RivalDef, stage_id: String, seconds: float = 60.0) -> Dictionary:
	var out: Dictionary = {"gaps": PackedFloat32Array(), "events": [], "counts": {}, "state_s": {}, "seconds": 0.0,
		"stage": stage_id, "player_pos": 0}
	var st: StageDef = StageCatalog.find(stage_id)
	if rv == null or st == null or st.route() == null:
		return out
	var route: RouteDef = st.route()
	var track: Track = route.build_track()
	track.events = route.build_events(track, SEED)
	var sim := RaceSim.new(track, route.traffic, SEED)
	sim.set_traffic_groups(RaceAISetup.fixed_traffic(route))   # T-621: as the race (ritmo_disputa)
	var g0: Vector2 = StartGrid.slot(0, 2)
	sim.add_truck(g0.x, g0.y)
	var pdesc: Dictionary = TruckConfig.basic_descriptor()
	pdesc["body"] = "base"
	TruckConfig.apply(sim.trucks[0], pdesc)
	sim.trucks[0].is_bot = false
	var pilot := BotDriver.new(BotDriver.Difficulty.HARD, 100, g0.y, false)
	var g1: Vector2 = StartGrid.slot(1, 2)
	sim.add_truck(g1.x, g1.y)
	var t1: TruckSim = sim.trucks[1]
	t1.is_bot = true
	var lv: RivalLevelDef = RivalCatalog.level(String(rv.id), 1)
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
	var bot := BotDriver.new(rv.difficulty, 101, g1.y, true)
	var prof: BossProfile = BossProfile.find(rv.id) if rv.boss else null
	var beh: RivalBehavior
	if prof != null:
		RaceAISetup.boss_truck(t1, bot, prof, 1, built, sim.trucks[0], pdesc, 1, false, stage_id, false)
		beh = RaceAISetup.boss_behavior(prof, 1, rv)
	else:
		RaceAISetup.match_parts_weight(t1, sim.trucks[0])
		beh = RaceAISetup.behavior_for(rv, 101)
	var ctx := DisputeContext.new(true, 1)
	ctx.boss_window = prof != null
	var br: DisputeBrain = RaceAISetup.attach(bot, beh, ctx, 101, 1)
	var next_sample: float = 0.0
	var gaps := PackedFloat32Array()
	var evs_out: Array = []
	while not sim.is_over() and sim.time < seconds:
		sim.set_command(0, pilot.command_for(sim, 0, RaceSim.FIXED_DT))
		sim.set_command(1, bot.command_for(sim, 1, RaceSim.FIXED_DT))
		sim.step()
		sim.drain_events()
		if br != null:
			for e in br.take_events():
				var what: String = String(e.get("what", ""))
				if what in SHOWN:
					evs_out.append({"t": float(e.get("time", sim.time)), "what": what})
		if sim.time >= next_sample:
			gaps.append(sim.trucks[0].z - sim.trucks[1].z)
			next_sample += SAMPLE_S
	out["gaps"] = gaps
	out["events"] = evs_out
	out["seconds"] = sim.time
	out["player_pos"] = 1 if sim.trucks[0].z >= sim.trucks[1].z else 2
	if br != null:
		out["counts"] = br.counts.duplicate()
		var ss: Dictionary = {}
		for i in DisputeBrain.STATE_IDS.size():
			ss[String(DisputeBrain.STATE_IDS[i])] = br.state_s[i]
		out["state_s"] = ss
	return out


## Distance chart (drawn): time on x, distance player-rival on y (above the middle line = player ahead), one tick per
## event of the brain.
class Chart extends Control:
	var gaps: PackedFloat32Array = PackedFloat32Array()
	var events: Array = []
	var seconds: float = 60.0

	func _init() -> void:
		custom_minimum_size = Vector2(0, 130)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, Color(0.02, 0.03, 0.06, 0.9))
		draw_rect(r, Color(1, 1, 1, 0.15), false, 1.0)
		var mid: float = r.size.y * 0.5
		draw_line(Vector2(0, mid), Vector2(r.size.x, mid), Color(1, 1, 1, 0.3), 1.0)
		var top: float = 30.0
		for g in gaps:
			top = maxf(top, absf(g))
		var f: Font = get_theme_default_font()
		draw_string(f, Vector2(4, 12), "+%d m" % roundi(top), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1, 1, 1, 0.6))
		draw_string(f, Vector2(4, r.size.y - 4), "-%d m" % roundi(top), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1, 1, 1, 0.6))
		var span: float = maxf(seconds, 1.0)
		for e in events:
			var x: float = float(e["t"]) / span * r.size.x
			draw_line(Vector2(x, r.size.y - 10), Vector2(x, r.size.y), Color("#ff2e88"), 2.0)
		if gaps.size() < 2:
			return
		var pts := PackedVector2Array()
		for i in gaps.size():
			var x: float = float(i) * RivalBehaviorTest.SAMPLE_S / span * r.size.x
			pts.append(Vector2(x, mid - gaps[i] / top * (mid - 6.0)))
		draw_polyline(pts, Color("#f5cc5a"), 2.0, true)
