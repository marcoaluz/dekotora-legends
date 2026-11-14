extends TestCase
## T-409: the finish TAM! TAM! TAM! in the REAL race scene (race3d.tscn): the player crosses the line, the side camera
## cut starts, the slam plays once when the truck crosses the screen and is over before the result screen opens.

const IN_TREE := true
const DT: float = 1.0 / 60.0


func test_slam_in_the_race_scene() -> void:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.new_profile()
	gs.pending_route = null
	gs.pending_contract = {}
	var race: Node = (load("res://scenes/race/race3d.tscn") as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(race)
	var sim: RaceSim = race.sim
	race._countdown = 0.0
	race._autoplay = true
	if race._intro != null and race._intro.running():
		race._intro.skip()
		race._countdown = 0.0
	if sim.traffic != null:
		sim.traffic.cars.clear()
	var me: TruckSim = sim.trucks[race.player]
	me.z = sim.finish_z - 30.0
	me.speed = 25.0
	for k in sim.trucks.size():
		if k != race.player:
			sim.trucks[k].z = me.z - 300.0 - 40.0 * k
	for k in race._prev.size():
		race._prev[k] = Vector2(sim.trucks[k].z, sim.trucks[k].x)
	var slam: FinishSlam = race._finish_slam
	var cut_frame: int = -1
	var fire_frame: int = -1
	var result_frame: int = -1
	var playing_max: int = 0
	var bus: Node = Engine.get_main_loop().root.get_node("AudioBus")
	var s: AudioStream = bus.call("stream", FinishSlam.SOUND)
	for i in 900:
		race._process(DT)
		if cut_frame < 0 and race._cinema.cut_kind() == "finish":
			cut_frame = i
		if fire_frame < 0 and slam.fired:
			fire_frame = i
		var n: int = 0
		for c in bus.get_children():
			if c is AudioStreamPlayer and (c as AudioStreamPlayer).stream == s and (c as AudioStreamPlayer).playing:
				n += 1
		playing_max = maxi(playing_max, n)
		if race._result_shown:
			result_frame = i
			break
	check(cut_frame >= 0, "o corte da chegada comecou")
	check(fire_frame >= 0, "o TAM TAM TAM tocou")
	check_eq(playing_max, 1, "uma copia so tocando (sem repetir nem empilhar)")
	if fire_frame >= 0 and cut_frame >= 0:
		check_near(slam.fired_at, FinishSlam.start_s(), DT + 0.001, "no instante em que o caminhao cruza a tela")
		check_near(float(fire_frame - cut_frame + 1) * DT, FinishSlam.start_s(), 2.0 * DT, "quadros desde o inicio do corte")
	if fire_frame >= 0 and result_frame >= 0:
		check(float(result_frame - fire_frame) * DT >= FinishSlam.LENGTH_S - DT, "acaba antes da tela de resultado")
	for c in bus.get_children():                    # stop what this test started (no leak warning at exit)
		if c is AudioStreamPlayer:
			(c as AudioStreamPlayer).stop()
			(c as AudioStreamPlayer).stream = null
	race.free()
