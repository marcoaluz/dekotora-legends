extends TestCase
## T-414: CHROME RACE START and CHROME RACE FINISH in the REAL race scene (race3d.tscn): the start sound lands its hit on
## the green light (countdown at zero), the finish sound starts on the frame the player crosses the line, once per
## race, for a win and for a loss, in consecutive races, and it is still playing when the result screen opens.

const IN_TREE := true
const DT: float = 1.0 / 60.0


func _bus() -> Node:
	return Engine.get_main_loop().root.get_node("AudioBus")


func _count_playing(s: AudioStream) -> int:
	var n: int = 0
	for c in _bus().get_children():
		if c is AudioStreamPlayer and (c as AudioStreamPlayer).stream == s and (c as AudioStreamPlayer).playing:
			n += 1
	return n


func _stop_all() -> void:
	for c in _bus().get_children():                  # stop what this test started (no leak warning at exit)
		if c is AudioStreamPlayer:
			(c as AudioStreamPlayer).stop()
			(c as AudioStreamPlayer).stream = null


func _make_race() -> Node:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.new_profile()
	gs.pending_route = null
	gs.pending_contract = {}
	var race: Node = (load("res://scenes/race/race3d.tscn") as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(race)
	if race._intro != null and race._intro.running():
		race._intro.skip()
	race._warm = null                                # no shader warm-up hold: the countdown runs at once
	race._autoplay = true
	if race.sim.traffic != null:
		race.sim.traffic.cars.clear()
	return race


func test_start_sound_lands_on_the_green_light() -> void:
	var race: Node = _make_race()
	race._countdown = 3.0
	race._start_sound.reset()
	var st: AudioStream = _bus().call("stream", RaceStartSound.SOUND)
	var fire_frame: int = -1
	var go_frame: int = -1
	var fires_seen: int = 0
	var playing_max: int = 0
	for i in 400:
		var was: bool = race._start_sound.fired
		race._process(DT)
		if race._start_sound.fired and not was:
			fire_frame = i
			fires_seen += 1
		if go_frame < 0 and race._countdown <= 0.0:
			go_frame = i
			break
		playing_max = maxi(playing_max, _count_playing(st))
	check(fire_frame >= 0, "o som da largada tocou durante a contagem")
	check(go_frame >= 0, "a contagem chegou ao VAI")
	check_eq(fires_seen, 1, "uma vez so")
	check(playing_max == 1, "uma copia tocando (sem empilhar)")
	if fire_frame >= 0 and go_frame >= 0:
		check_near(float(go_frame - fire_frame) * DT, RaceStartSound.HIT_S, 3.0 * DT, "a batida (HIT_S) cai no VAI: %d quadros antes" % (go_frame - fire_frame))
	for i in 600:                                    # racing: nothing replays
		race._process(DT)
	check(not race._start_sound.update(0.0) and _count_playing(st) <= 1, "nao toca de novo depois da largada")
	_stop_all()
	race.free()


func test_start_sound_every_race_and_not_without_countdown() -> void:
	var st: AudioStream = _bus().call("stream", RaceStartSound.SOUND)
	for n in 2:                                      # consecutive races = a fresh scene each time
		var race: Node = _make_race()
		race._countdown = 3.0
		race._start_sound.reset()
		for i in 400:
			race._process(DT)
			if race._countdown <= 0.0:
				break
		check(race._start_sound.fired, "corrida %d: a largada tocou" % (n + 1))
		_stop_all()
		race.free()
	var quiet: Node = _make_race()                   # a race that opens with no countdown (--start=, demos)
	quiet._countdown = 0.0
	quiet._start_sound.reset()
	for i in 60:
		quiet._process(DT)
	check(not quiet._start_sound.fired, "sem contagem nao toca")
	check_eq(_count_playing(st), 0, "nada tocando")
	_stop_all()
	quiet.free()


## Runs a finish like the T-409 test: the player crosses the line with the others far behind (win) or far ahead (loss).
func _finish_run(win: bool) -> Dictionary:
	var race: Node = _make_race()
	var sim: RaceSim = race.sim
	race._countdown = 0.0
	var me: TruckSim = sim.trucks[race.player]
	me.z = sim.finish_z - 30.0
	me.speed = 25.0
	for k in sim.trucks.size():
		if k != race.player:
			sim.trucks[k].z = (me.z - 300.0 - 40.0 * k) if win else (me.z + 40.0 + 10.0 * k)
	for k in race._prev.size():
		race._prev[k] = Vector2(sim.trucks[k].z, sim.trucks[k].x)
	var slam: FinishSlam = race._finish_slam
	var s: AudioStream = _bus().call("stream", FinishSlam.SOUND)
	var r: Dictionary = {"cut": -1, "fire": -1, "result": -1, "playing_max": 0, "playing_at_result": -1, "early": false, "position": 0}
	for i in 900:
		race._process(DT)
		if r["cut"] < 0 and race._cinema.cut_kind() == "finish":
			r["cut"] = i
		if r["fire"] < 0 and slam.fired:
			r["fire"] = i
			r["fired_at"] = slam.fired_at
		if slam.fired and r["cut"] < 0:
			r["early"] = true                        # fired before the finish cut (before the line)
		r["playing_max"] = maxi(int(r["playing_max"]), _count_playing(s))
		if race._result_shown:
			r["result"] = i
			r["playing_at_result"] = _count_playing(s)
			break
	r["position"] = int(race._final_result.get("position", 0))
	_stop_all()
	race.free()
	return r


func _check_finish(r: Dictionary, label: String) -> void:
	check(int(r["cut"]) >= 0, label + ": o corte da chegada comecou")
	check(int(r["fire"]) >= 0, label + ": o som da chegada tocou")
	check(not bool(r["early"]), label + ": nao tocou antes da linha")
	check_eq(int(r["playing_max"]), 1, label + ": uma copia so (sem repetir nem empilhar)")
	if int(r["fire"]) >= 0 and int(r["cut"]) >= 0:
		check_eq(int(r["fire"]), int(r["cut"]), label + ": no mesmo quadro em que o caminhao cruza a linha")
		check(float(r["fired_at"]) < DT + 0.001, label + ": no inicio do corte (%.3f s)" % float(r["fired_at"]))
	if int(r["fire"]) >= 0 and int(r["result"]) >= 0:
		check_eq(int(r["playing_at_result"]), 1, label + ": ainda tocando quando a tela de resultado abre (sobrevive a transicao)")


func test_finish_sound_win() -> void:
	var r: Dictionary = _finish_run(true)
	check_eq(int(r["position"]), 1, "vitoria: chegou em 1o")
	_check_finish(r, "vitoria")


func test_finish_sound_loss() -> void:
	var r: Dictionary = _finish_run(false)
	check(int(r["position"]) > 1, "derrota: chegou atras (posicao %d)" % int(r["position"]))
	_check_finish(r, "derrota")


func test_finish_sound_consecutive_races() -> void:
	var a: Dictionary = _finish_run(true)
	var b: Dictionary = _finish_run(false)           # a second race: the lock restarts with the new scene
	_check_finish(a, "corrida 1")
	_check_finish(b, "corrida 2")


func test_no_finish_sound_when_the_time_runs_out() -> void:
	var race: Node = _make_race()
	race._countdown = 0.0
	var me: TruckSim = race.sim.trucks[race.player]
	me.timed_out = true
	for i in 240:
		race._process(DT)
	check(not race._finish_slam.fired, "tempo esgotado: o caminhao nao cruzou a linha, nada toca")
	_stop_all()
	race.free()
