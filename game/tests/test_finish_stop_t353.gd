extends TestCase
## T-353: when the race ends the simulation stops stepping and the trucks stop on screen. Before the fix the frozen
## state still had the speed, rpm and throttle of the last tick: the wheels kept spinning and the engines kept
## revving (player and rivals). Now a frozen race holds every truck parked (speed 0, engine at idle, no throttle),
## so the wheels stop with the truck and the engine sound settles back to idle. Runs the REAL race scene (race3d.tscn).

const IN_TREE := true
const DT: float = 1.0 / 60.0


func _race() -> Node:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.new_profile()
	gs.pending_route = null
	gs.pending_contract = {}
	var scene: Node = (load("res://scenes/race/race3d.tscn") as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(scene)
	return scene


## Quick race, no countdown, no traffic, full throttle (autoplay). The player `to_finish` metres from the line at
## 25 m/s; the bots well behind, still racing at full throttle when the race is over.
func _ready(race: Node, to_finish: float) -> RaceSim:
	var sim: RaceSim = race.sim
	race._countdown = 0.0
	race._autoplay = true
	if race._intro != null and race._intro.running():
		race._intro.skip()
		race._countdown = 0.0
	if sim.traffic != null:
		sim.traffic.cars.clear()
	var me: TruckSim = sim.trucks[race.player]
	me.z = sim.finish_z - to_finish
	me.speed = 25.0
	for k in sim.trucks.size():
		if k != race.player:
			sim.trucks[k].z = me.z - 300.0 - 40.0 * k
			sim.trucks[k].speed = 25.0
	for k in race._prev.size():
		race._prev[k] = Vector2(sim.trucks[k].z, sim.trucks[k].x)
	return sim


## Frames until the result screen opens (false = never opened).
func _until_result(race: Node, max_frames: int) -> bool:
	for i in max_frames:
		race._process(DT)
		if race._result_shown:
			return true
	return false


func _frames(race: Node, n: int) -> void:
	for i in n:
		race._process(DT)


func _angles(race: Node) -> Array[PackedFloat32Array]:
	var out: Array[PackedFloat32Array] = []
	for node in race._trucks:
		out.append((node as TruckNode).wheels.angles.duplicate())
	return out


## After the end: every truck parked, wheels still, engines (player and rivals) at idle with no throttle.
func _check_parked(race: Node, label: String) -> void:
	var sim: RaceSim = race.sim
	_frames(race, 3)
	var a0: Array[PackedFloat32Array] = _angles(race)
	_frames(race, 60)
	var a1: Array[PackedFloat32Array] = _angles(race)
	for k in sim.trucks.size():
		var t: TruckSim = sim.trucks[k]
		var who: String = "%s caminhao %d%s" % [label, k, " (jogador)" if k == race.player else ""]
		check_eq(t.speed, 0.0, who + ": parado (velocidade 0)")
		check_near(t.rpm, EngineModel.IDLE_RPM, 0.01, who + ": giro na marcha lenta")
		check_eq(t.engine.throttle_now, 0.0, who + ": sem acelerador")
		check_eq(t.boost, 0.0, who + ": turbo vazio")
		check(a0[k].size() > 0, who + ": o modelo tem rodas")
		if race.get("_replay") == null:          # T-621: with corrida_cinematica ON the result screen plays the 8 s replay
			check(a0[k] == a1[k], who + ": as rodas nao giram mais (%s -> %s)" % [a0[k], a1[k]])   # (T-611): the wheels move in it
	var pe: EngineAudio = race._audio.player_engine
	check(pe._smooth_rpm < 0.02, label + ": som do motor do jogador voltou a lenta (rpm01 %.3f)" % pe._smooth_rpm)
	check(pe._smooth_throttle < 0.02, label + ": som do motor do jogador sem carga (%.3f)" % pe._smooth_throttle)
	for k in race._rival_audio.size():
		var ra: EngineAudio = race._rival_audio[k]
		check(ra._smooth_rpm < 0.02, label + ": som do rival %d na lenta (rpm01 %.3f)" % [k, ra._smooth_rpm])
		check(ra._smooth_throttle < 0.02, label + ": som do rival %d sem carga (%.3f)" % [k, ra._smooth_throttle])


func test_finish_line_parks_trucks_wheels_and_engines() -> void:
	var race: Node = _race()
	var sim: RaceSim = _ready(race, 30.0)
	var opened: bool = _until_result(race, 900)
	check(opened, "a tela de resultado abriu depois da chegada")
	check(sim.is_over(), "a corrida acabou")
	if opened:
		var tick: int = sim.tick
		_check_parked(race, "chegada")
		check_eq(sim.tick, tick, "depois do resultado a simulacao nao anda mais")
	race.free()


func test_timeout_parks_trucks_wheels_and_engines() -> void:
	var race: Node = _race()
	var sim: RaceSim = _ready(race, 2000.0)
	sim.deadline = sim.time + 1.0                    # prazo acaba com todos acelerando
	var opened: bool = _until_result(race, 900)
	check(opened, "a tela de tempo esgotado abriu")
	check(sim.trucks[race.player].timed_out, "o jogador perdeu pelo prazo")
	if opened:
		_check_parked(race, "tempo esgotado")
	race.free()


## Pure simulation: TruckSim.park / RaceSim.park_all (no scene).
func test_park_is_pure_and_keeps_position_and_gear() -> void:
	var sim := RaceSim.new()
	sim.add_truck(0.0, 0.0)
	sim.add_truck(0.0, 0.5)
	for i in 120:
		sim.set_command(0, Commands.make(0.0, 1.0, 0.0))
		sim.set_command(1, Commands.make(0.0, 1.0, 0.0))
		sim.step()
	var t: TruckSim = sim.trucks[0]
	check(t.speed > 5.0 and t.rpm > EngineModel.IDLE_RPM + 100.0, "andando antes de estacionar")
	var z: float = t.z
	var x: float = t.x
	var gear: int = t.gear
	sim.park_all()
	for k in sim.trucks.size():
		var p: TruckSim = sim.trucks[k]
		check_eq(p.speed, 0.0, "caminhao %d parado" % k)
		check_eq(p.lateral_vel, 0.0, "caminhao %d sem deslizar de lado" % k)
		check_eq(p.rpm, EngineModel.IDLE_RPM, "caminhao %d giro na lenta" % k)
		check_eq(p.engine.rpm, EngineModel.IDLE_RPM, "motor %d giro na lenta" % k)
		check_eq(p.engine.throttle_now, 0.0, "motor %d sem acelerador" % k)
		check_eq(p.engine.shifting, 0.0, "motor %d sem troca em andamento" % k)
		check(not p.engine.blowoff, "motor %d sem pssh" % k)
		check_eq(p.boost, 0.0, "caminhao %d turbo vazio" % k)
		check_eq(p.skid, 0.0, "caminhao %d pneu sem cantar" % k)
		check(not p.hard_braking and p.brake_intensity == 0.0, "caminhao %d sem freada forte (fumaca/som)" % k)
	check_eq(t.z, z, "estacionar nao move o caminhao")
	check_eq(t.x, x, "estacionar nao move de lado")
	check_eq(t.gear, gear, "a marcha fica (sem som de troca)")
