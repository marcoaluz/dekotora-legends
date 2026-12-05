extends TestCase
## T-611 (PROMPT 32 Parte 2, item 9; docs/CORRIDA_E_CHEFES.md 7): the replay of the best moment on the result screen
## (switch corrida_cinematica). It only records what was drawn: the SAME race with and without it is equal bit by bit,
## also while the replay plays; the ring keeps the last 8 s; the clip goes from 6 s before the moment to 2 s after;
## the best moment wins (ties: the later); slow motion only around the moment.

const IN_TREE := true


func _flags(names: Array[String]) -> void:
	var f := EconomyFlags.new()
	for n in names:
		f.set(n, true)
	EconomyFlags.use_for_tests(f)


func _race(names: Array[String]) -> Node:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.new_profile()
	_flags(names)                                    # after new_profile (it reloads the switches)
	gs.pending_route = load("res://data/routes/kanto_3_mountain.tres") as RouteDef
	gs.pending_contract = {}
	var scene: Node = (load("res://scenes/race/race3d.tscn") as PackedScene).instantiate()
	seed(4242)                                       # the track events are rolled with randi() (RaceDemo.track_events)
	Engine.get_main_loop().root.add_child(scene)
	return scene


func _state(race: Node) -> String:
	var sim: RaceSim = race.sim
	var out: PackedStringArray = ["t=%.4f" % sim.time]
	for t in sim.trucks:
		out.append("%.6f|%.6f|%.6f|%.6f|%d|%d" % [t.z, t.x, t.speed, t.cargo_integrity(), t.lane_changes, t.overtakes])
	for c in sim.traffic.cars:
		out.append("%.5f|%.5f" % [c.z, c.x])
	return "\n".join(out)


## 20 s of the real race scene (bots, traffic, autoplay) -> [state, replay attached, frames recorded].
func _run(names: Array[String], play_after: bool = false) -> Array:
	var race: Node = _race(names)
	race._countdown = 0.0
	race._autoplay = true
	if race._intro != null and race._intro.running():
		race._intro.skip()
		race._countdown = 0.0
	for i in 1200:
		race._process(1.0 / 60.0)
	var rp: RaceReplay = race.get("_replay")
	var attached: bool = rp != null
	var frames: int = rp.rec.count if rp != null else 0
	var st: String = _state(race)
	var extra: Dictionary = {}
	if play_after and rp != null:
		check(rp.play(null), "o replay começa com o que foi gravado")
		var before: Transform3D = (race._trucks[0] as Node3D).transform
		for i in 120:                                # 2 s of replay: only pictures (visuals + camera)
			race._update_visuals(1.0, 1.0 / 60.0)
			race._update_camera(1.0 / 60.0)
		extra["moved"] = not (race._trucks[0] as Node3D).transform.is_equal_approx(before)
		extra["after"] = _state(race)
		extra["clip"] = rp.clip
	race.free()
	EconomyFlags.use_for_tests(null)
	return [st, attached, frames, extra]


func test_same_race_with_and_without_the_replay() -> void:
	var off: Array = _run([])
	var on: Array = _run(["corrida_cinematica"], true)
	check(not bool(off[1]), "desligado: nada anexado (a corrida de antes)")
	check(bool(on[1]), "ligado: RaceReplay anexado")
	check(int(on[2]) > 500, "gravou ~30 quadros por segundo em 20 s (%d)" % int(on[2]))
	check(String(off[0]) == String(on[0]), "mesma corrida bit a bit com e sem o replay (20 s, bots e trânsito)")
	var ex: Dictionary = on[3]
	check(String(ex.get("after", "")) == String(on[0]), "tocar o replay não mexe na simulação")
	check(bool(ex.get("moved", false)), "no replay o seu caminhão volta para onde estava")
	var clip: RaceReplayClip = ex.get("clip")
	check(clip != null and clip.duration() > 7.5 and clip.duration() <= 8.05, "clipe de ~8 s (%.2f)" % (clip.duration() if clip != null else -1.0))


## Recorder with fake nodes: n trucks and m cars; returns it after `secs` of 60 FPS frames.
func _rec(trucks: int, cars: int) -> Array:
	var sim := RaceSim.new()
	var nodes: Array = []
	for k in trucks:
		sim.add_truck(0.0, -0.5 + 0.5 * k)
		nodes.append(Node3D.new())
	var cnodes: Array = []
	var csims: Array = []
	for c in cars:
		cnodes.append(Node3D.new())
		csims.append(TrafficSim.Car.new())
	return [RaceReplayRecorder.new(trucks, cars), sim, nodes, cnodes, csims]


func _feed(r: Array, secs: float, moments: Dictionary = {}) -> void:
	var rec: RaceReplayRecorder = r[0]
	var sim: RaceSim = r[1]
	var steps: int = int(secs * 60.0)
	for s in steps:
		var dt: float = 1.0 / 60.0
		for k in (r[2] as Array).size():
			((r[2] as Array)[k] as Node3D).position = Vector3(0.0, 0.0, -(rec.clock + dt) * 25.0)
			sim.trucks[k].z = (rec.clock + dt) * 25.0
		var at: int = int(roundf(rec.clock * 60.0))
		if moments.has(at):
			rec.note(moments[at])
		if rec.tick(dt):
			rec.write(r[2], sim.trucks, r[3], r[4])
	for n in r[2]:
		(n as Node3D).free()
	for n in r[3]:
		(n as Node3D).free()


func test_ring_keeps_8_s_and_clip_window() -> void:
	var r: Array = _rec(4, 3)
	var rec: RaceReplayRecorder = r[0]
	check_eq(rec.cap, 242, "anel de 8 s a 30 Hz (+2)")
	_feed(r, 20.0, {600: {"score": 40.0, "other": 1, "kind": "pass"}})    # moment at 10 s
	check(rec.count >= 595 and rec.count <= 605, "30 quadros por segundo a 60 FPS (%d)" % rec.count)
	var c: RaceReplayClip = rec.clip
	check(c != null, "2 s depois do momento o clipe foi cortado")
	check_near(c.duration(), 8.0, 0.05, "clipe de 8 s")
	check_near(c.focus_t, 6.0, 0.05, "momento a 6 s do começo (2 s depois dele)")
	check_eq(c.other, 1, "o outro caminhão do momento")
	var ok: bool = true
	for i in c.frames - 1:
		ok = ok and c.time_at(i + 1) > c.time_at(i)
	check(ok, "quadros em ordem de tempo")
	var z_focus: float = c.value(c.truck_offset(0), 11, c.index_at(c.focus_t), 0.0)
	check_near(z_focus, 250.0, 1.0, "o caminhão está onde estava no momento (z = 10 s x 25 m/s)")
	check(rec.bytes() < 200 * 1024, "anel pequeno (%d KB)" % (rec.bytes() / 1024))


func test_clip_across_the_ring_wrap_and_fallback() -> void:
	var r: Array = _rec(2, 0)
	var rec: RaceReplayRecorder = r[0]
	_feed(r, 13.0)
	var c: RaceReplayClip = rec.finish()                 # no moment: the last 8 s (the ring wrapped at 8 s)
	check(c != null and c.kind == "end", "sem momento: os últimos 8 s")
	check_near(c.duration(), 8.0, 0.05, "8 s mesmo com o anel dando a volta")
	check_near(c.time_at(0) + c.data[0], 5.0, 0.1, "começa 8 s antes do fim")
	var ok: bool = true
	for i in c.frames - 1:
		ok = ok and c.time_at(i + 1) > c.time_at(i)
	check(ok, "ordem certa depois da volta do anel")


func test_best_moment_wins_ties_go_to_the_later() -> void:
	var r: Array = _rec(2, 0)
	var rec: RaceReplayRecorder = r[0]
	_feed(r, 30.0, {300: {"score": 70.0, "other": 1, "kind": "pass_tight"}, 900: {"score": 40.0, "other": 1, "kind": "pass"},
			1500: {"score": 70.0, "other": 1, "kind": "pass_tight"}})
	var c: RaceReplayClip = rec.finish()
	check(c.kind == "pass_tight" and c.score == 70.0, "a de nota maior")
	check_near(c.time_at(0) + c.data[0] + c.focus_t, 25.0, 0.1, "empate: a mais recente (25 s)")
	var r2: Array = _rec(2, 0)
	var rec2: RaceReplayRecorder = r2[0]
	_feed(r2, 11.0, {600: {"score": 90.0, "other": 1, "kind": "photo"}})
	var c2: RaceReplayClip = rec2.finish()                # the race ended 1 s after the moment: cut with what there is
	check(c2.kind == "photo" and c2.focus_t > 5.5 and c2.duration() < 7.5, "momento no fim: corta com o que tem")


func test_moment_scores() -> void:
	var sim := RaceSim.new()
	sim.add_truck(0.0, 0.0)
	sim.add_truck(0.0, 0.5)
	sim.add_truck(0.0, -0.5)
	sim.finish_z = 5000.0
	var mine: float = float(RaceReplayMoment.score({"type": "overtake", "truck": 0, "over": 1}, sim, 0)["score"])
	var theirs: float = float(RaceReplayMoment.score({"type": "overtake", "truck": 1, "over": 0}, sim, 0)["score"])
	var tight: float = float(RaceReplayMoment.score({"type": "overtake", "truck": 0, "over": 1, "kind": "tight"}, sim, 0)["score"])
	var others: float = float(RaceReplayMoment.score({"type": "overtake", "truck": 1, "over": 2}, sim, 0)["score"])
	check(tight > mine and mine > theirs and theirs > 0.0, "apertada > sua > a do rival (%s %s %s)" % [tight, mine, theirs])
	check_eq(others, 0.0, "ultrapassagem entre rivais não conta")
	sim.trucks[1].x = sim.trucks[0].x + TruckSim.WIDTH_X + 0.05      # 0.36 m side clearance, no PassKinds
	check_eq(float(RaceReplayMoment.score({"type": "overtake", "truck": 0, "over": 1}, sim, 0)["score"]), tight,
			"sem PassKinds a folga lateral decide a apertada")
	var hit: Dictionary = RaceReplayMoment.score({"type": "truck", "a": 2, "b": 0, "force": 2.0}, sim, 0)
	check(float(hit["score"]) == 35.0 and int(hit["other"]) == 2, "encostão: 25 + 5 por m/s, com o outro caminhão")
	check_eq(float(RaceReplayMoment.score({"type": "voice", "truck": 1}, sim, 0)["score"]), 0.0, "fala não é momento")
	sim.trucks[0].finish_time = 100.0
	sim.trucks[1].finish_time = 100.6
	check_eq(float(RaceReplayMoment.score({"type": "finish", "truck": 0}, sim, 0)["score"]), RaceReplayMoment.FINISH, "chegada")
	sim.trucks[1].finish_time = 100.2
	var photo: Dictionary = RaceReplayMoment.score({"type": "finish", "truck": 1}, sim, 0)
	check(float(photo["score"]) == RaceReplayMoment.PHOTO and int(photo["other"]) == 1, "photo-finish vale mais que tudo")


func test_slow_motion_only_around_the_moment() -> void:
	check_near(RaceReplay.rate_at(0.0, 6.0), 1.0, 0.001, "longe do momento: velocidade normal")
	check_near(RaceReplay.rate_at(6.0, 6.0), RaceReplay.SLOW, 0.001, "no momento: câmera lenta")
	check_near(RaceReplay.rate_at(8.0, 6.0), 1.0, 0.001, "depois: normal de novo")
	var prev: float = RaceReplay.rate_at(4.0, 6.0)
	var jump: float = 0.0
	for i in 400:
		var r: float = RaceReplay.rate_at(4.0 + i * 0.01, 6.0)
		jump = maxf(jump, absf(r - prev))
		prev = r
	check(jump < 0.05, "entra e sai devagar (sem tranco: %.3f)" % jump)


func test_clip_blend_and_respawn_jump() -> void:
	var c := RaceReplayClip.new()
	c.n_trucks = 0
	c.n_cars = 1
	c.stride = RaceReplayClip.stride_for(0, 1)
	c.frames = 3
	c.data.resize(c.stride * 3)
	var zs: Array[float] = [0.0, 10.0, 200.0]          # the 3rd frame: the car was respawned far ahead
	for i in 3:
		var p: int = i * c.stride
		c.data[p] = i / 30.0
		c.data[p + 3] = zs[i]
		c.data[p + 7] = 1.0                              # quaternion w
	var off: int = c.car_offset(0)
	check_near(c.pose(off, 0, 0.5).origin.z, 5.0, 0.001, "entre dois quadros: no meio")
	check_near(c.pose(off, 1, 0.4).origin.z, 10.0, 0.001, "carro que renasceu longe: sem arrastar pela pista")
	check_eq(c.index_at(1.5 / 30.0), 1, "busca do quadro pelo tempo")
	check_eq(c.index_at(9.0), 1, "depois do fim: o último par")


func test_switch_off_attaches_nothing() -> void:
	EconomyFlags.use_for_tests(EconomyFlags.new())
	var host := Node.new()
	Engine.get_main_loop().root.add_child(host)
	check(RaceReplay.attach(host, RaceSim.new(), 0, [], null) == null, "corrida_cinematica desligado: sem replay")
	_flags(["corrida_cinematica"])
	var sim := RaceSim.new()
	sim.add_truck(0.0, 0.0)
	var r: RaceReplay = RaceReplay.attach(host, sim, 0, [Node3D.new()], null)
	check(r != null and r.rec.n_cars == 0, "ligado: anexado (sem trânsito, sem carros)")
	check(not r.play(null), "nada gravado: não toca")
	for n in r.trucks:
		(n as Node3D).free()
	host.free()
	EconomyFlags.use_for_tests(null)
