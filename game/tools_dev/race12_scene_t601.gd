extends "res://scripts/road3d/race_scene_3d.gd"
## T-601 (PROMPT 32, Parte 1), DEV ONLY (scene res://tools_dev/race12_t601.tscn): the REAL race scene with up to 12
## opponents, to measure the frame cost (rendering, effects, memory) of the 12-opponent case PROMPT 32 asks for. The game
## itself never has more than 4 trucks (quick race 1 + 3, online 4, campaign 1 x 1); nothing here changes the game.
## Start it as a quick race (GameState.pending_quick = true, done by tools_dev/measure_frame12_t601.gd): the base scene
## builds the player + 3 bots, this adds the others in rows ahead of the grid with the same bot rules (random body from
## RIVAL_POOL, bot parts of TruckConfig, field colours, horn by seed, BotDriver easy/normal/hard in turn).
## --opponents=N (default 12).

const ROW_X: Array[float] = [0.0, -0.5, 0.5]


func _spawn_field() -> void:
	super._spawn_field()
	var total: int = 13
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--opponents="):
			total = int(a.substr(12)) + 1
	var n0: int = sim.trucks.size()
	for i in range(n0, total):
		var k: int = i - n0
		var g := Vector2(StartGrid.START_Z + StartGrid.GAP * float(2 + k / 3), ROW_X[k % 3])
		var idx: int = sim.add_truck(g.x, g.y)
		var t: TruckSim = sim.trucks[idx]
		t.is_bot = true
		var node := TruckNode.new()
		node.body_kind = _bot_body(i, null)
		node.cab_kind = BodyDef.default_cab(node.body_kind, RIVAL_CABS[i % RIVAL_CABS.size()])
		node.chrome_mode = "day" if tod.day_amount > 0.5 else "night"
		node.set_mural_glow(tod.mural_glow)
		node.plates = _plates
		add_child(node)
		var defs: Array[PartDef] = []
		for pid in TruckConfig.with_factory_parts(TruckConfig.bot_part_ids(i * 7 + 1, node.body_kind, node.cab_kind), node.body_kind):
			var d: PartDef = gs.part(pid)
			if d != null:
				defs.append(d)
		var parts: Array[Dictionary] = []
		for d in defs:
			parts.append(d.to_sim_part())
		t.set_loadout(parts)
		node.apply_loadout(defs, {})
		node.set_paint_color(FIELD_COLORS[i % FIELD_COLORS.size()])
		_horns.resize(i + 1)
		_horns[i] = HornCatalog.rival_horn(_sound_seed(i))
		_bots.append(BotDriver.new(i % 3, 100 + i, g.y, false))
		node.set_headlights(tod.headlights)
		node.set_light_pattern(LightPatterns.IDS[i % LightPatterns.IDS.size()])
		_trucks.append(node)
		_prev.append(Vector2(t.z, t.x))
	print("T601_RACE12 caminhoes=%d (adversarios=%d)" % [sim.trucks.size(), sim.trucks.size() - 1])
