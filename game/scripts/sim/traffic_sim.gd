class_name TrafficSim
extends RefCounted
## Carros comuns na pista: andam em faixas, mais devagar que os caminhoes, as vezes trocam de faixa.
## Determinístico (semente fixa) para rodar igual no servidor. Os carros que ficam para tras
## do ultimo caminhao reaparecem a frente do lider, entao a densidade fica sempre em volta do grupo.
##
## Tipos (T-124): carro comum, onibus (longo, lento, pesado) e esportivo (raro, rapido). O tipo de cada
## veiculo sai so do indice dele (Kind fixo a corrida toda), entao servidor e clientes concordam sem
## mandar nada pela rede. Quem alcanca um veiculo mais lento na mesma faixa tenta trocar de faixa e,
## se nao der, segue atras dele (ninguem atravessa o onibus).
## T-183: carro arremessado vira carro ACIDENTADO (Wreck): para, fica atravessado, e os outros desviam ou freiam.
## T-621: TRANSITO FIXO do trecho (TrafficGroups, RouteDef.traffic_groups): carros extras no fim de `cars`, estacionados
## longe ate o caminhao da frente chegar perto do ponto da rota; seguram a faixa e a velocidade, nao cedem a buzina e nao
## renascem. Sem grupos (null) a corrida e a de antes, bit a bit.

enum Density { LIGHT, NORMAL, HEAVY }
enum Kind { CAR, BUS, SPORT }

const LANES: Array[float] = [-0.5, 0.0, 0.5]       # = Lanes.ROAD: as 3 faixas de rolagem
const CAR_LEN: float = 4.5
const CAR_WIDTH_X: float = 0.27          # 1,9 m em unidades de x
const TRUCK_LEN: float = 12.0
const COUNT_BY_DENSITY: Array[int] = [8, 14, 22]
const MIN_SPEED: float = 15.0
const MAX_SPEED: float = 26.0
const LANE_CHANGE_RATE: float = 0.7      # x/s ao trocar de faixa
const SPAWN_AHEAD_MIN: float = 300.0
const SPAWN_AHEAD_MAX: float = 700.0
const DESPAWN_BEHIND: float = 150.0
const LANE_GAP: float = 20.5             # m livres entre carrocerias para entrar numa faixa
# por tipo (indice = Kind): comprimento (m), largura (unidades de x), velocidade (m/s) e massa (kg)
const KIND_LEN: Array[float] = [4.5, 13.3, 4.5]
const KIND_WIDTH_X: Array[float] = [0.27, 0.36, 0.28]
const KIND_SPEED_MIN: Array[float] = [15.0, 13.0, 29.0]
const KIND_SPEED_MAX: Array[float] = [26.0, 17.0, 34.0]
const KIND_MASS: Array[float] = [1500.0, 12000.0, 1400.0]
# um onibus a cada BUS_EVERY veiculos (a partir do 6o) e um esportivo a cada SPORT_EVERY (a partir do 5o)
const BUS_EVERY: int = 11
const SPORT_EVERY: int = 9
const FOLLOW_GAP: float = 8.0            # m de folga minima atras de um mais lento
const LOOK_AHEAD: float = 60.0           # m: ate onde enxerga quem esta a frente
const ACCEL: float = 3.0                 # m/s^2 para voltar a velocidade de cruzeiro
const BRAKE: float = 7.0                 # m/s^2 ao alcancar um mais lento
const CLOSURE_LOOK: float = 220.0        # T-139: m ahead where a car sees a closed lane and moves out of it
const CLOSURE_STOP_M: float = 6.0        # m kept in front of the closure when it cannot move out (waits for a gap)
const HORN_RANGE: float = 55.0           # T-144: m a frente do nariz de um caminhao buzinando em que o carro abre caminho


class Car:
	extends RefCounted
	var z: float = 0.0
	var x: float = 0.0
	var speed: float = 20.0
	var cruise: float = -1.0             # velocidade desejada (sorteada ao nascer; < 0 = usar `speed`)
	var lane: int = 0
	var timer: float = 5.0
	var color_id: int = 0
	var kind: int = Kind.CAR
	var length: float = CAR_LEN
	var width_x: float = CAR_WIDTH_X
	var mass: float = 1500.0
	## Thrown by a truck (T-141): state in the sim, so the server and every client draw the same thing.
	var out_t: float = 0.0               # s still out of control (AI paused)
	var vx: float = 0.0                  # x/s lateral slide
	var yaw: float = 0.0                 # rad body yaw (+ = left), on top of the lane yaw
	var yaw_rate: float = 0.0            # rad/s
	var y: float = 0.0                   # m above the road (hop)
	var vy: float = 0.0                  # m/s
	## Crashed (T-183): never drives again; obstacle until it is Wreck.DESPAWN_BEHIND m behind the last truck.
	var wrecked: bool = false
	var crash_t: float = 0.0             # s since the crash (visual: smoke, warning triangle; in the snapshot)
	## T-621: index of its fixed traffic group (TrafficGroups); -1 = ordinary traffic.
	var group: int = -1


var cars: Array[Car] = []
var density: int = Density.NORMAL
var hits: int = 0                          # contagem de batidas (debug / testes)
var honk_yields: int = 0                   # carros que sairam da frente por causa da buzina (testes)
var throws: int = 0                        # carros arremessados por caminhoes (T-141, testes)
var wrecks: int = 0                        # carros que viraram acidentados (T-183, testes)
var wreck_bumps: int = 0                   # contatos de carro do transito com um acidentado (T-183, testes)
var events: TrackEvents = null             # eventos de pista (T-139); null = pista livre
var groups: TrafficGroups = null           # T-621: transito fixo do trecho; null = nenhum
var _rng := RandomNumberGenerator.new()


## Tipo do veiculo de indice `i` (fixo: so depende do indice).
static func kind_for_index(i: int) -> int:
	if i % BUS_EVERY == 5:
		return Kind.BUS
	if i % SPORT_EVERY == 4:
		return Kind.SPORT
	return Kind.CAR


func _init(seed_: int = 1234, density_: int = Density.NORMAL) -> void:
	_rng.seed = seed_
	density = density_
	var n: int = COUNT_BY_DENSITY[density]
	var z: float = 80.0
	for i in n:
		var c := Car.new()
		c.kind = kind_for_index(i)
		c.length = KIND_LEN[c.kind]
		c.width_x = KIND_WIDTH_X[c.kind]
		c.mass = KIND_MASS[c.kind]
		z += _rng.randf_range(35.0, 110.0)
		_place(c, z)
		cars.append(c)


## Giro do corpo (rad, > 0 = esquerda) na troca de faixa: sobe e desce suave, no maximo TruckSim.MAX_BODY_YAW.
## Na curva o carro acompanha a pista (mesma regra dos caminhoes, T-132).
static func body_yaw(c: Car) -> float:
	if c.wrecked or c.out_t > 0.0 or c.yaw != 0.0:
		return c.yaw                    # arremessado/acidentado (T-141/T-183): o giro da batida manda
	var rem: float = LANES[c.lane] - c.x
	if absf(rem) < 0.001:
		return 0.0
	var p: float = clampf(1.0 - absf(rem) / Lanes.SPACING, 0.0, 1.0)
	return -signf(rem) * sin(PI * p) * TruckSim.MAX_BODY_YAW


func _place(c: Car, z: float) -> void:
	c.z = z
	c.lane = _rng.randi_range(0, LANES.size() - 1)
	c.x = LANES[c.lane]
	# mesmo sorteio de antes (a sequencia da semente nao muda); a faixa de velocidade e a do tipo
	var t: float = inverse_lerp(MIN_SPEED, MAX_SPEED, _rng.randf_range(MIN_SPEED, MAX_SPEED))
	c.cruise = lerpf(KIND_SPEED_MIN[c.kind], KIND_SPEED_MAX[c.kind], t)
	c.speed = c.cruise
	c.timer = _rng.randf_range(3.0, 10.0)
	c.color_id = _rng.randi_range(0, 5)
	_reseat(c)


## Eventos de pista (T-139): guarda a lista e tira os carros que estao numa faixa fechada.
func set_events(evs: TrackEvents) -> void:
	events = evs if not evs.is_empty() else null
	for c in cars:
		if c.group < 0:
			_reseat(c)


## T-621: transito fixo do trecho (TrafficGroups.sanitize/for_stretch). Chame uma vez, antes da largada. Lista vazia = nada.
func set_groups(list: Array[Dictionary]) -> void:
	if list.is_empty() or groups != null:
		return
	groups = TrafficGroups.new()
	groups.build(self, list)


## T-621: a car of a fixed group entering the road on a closed lane moves to the nearest open one (as at the start).
func reseat(c: Car) -> void:
	_reseat(c)


## Carro numa faixa que fecha logo ali: passa para a faixa aberta mais proxima (sem sortear: deterministico).
func _reseat(c: Car) -> void:
	if events == null or not events.lane_blocked_between(c.lane + 1, c.z - 40.0, c.z + 260.0):
		return
	var ol: int = events.nearest_open_lane(c.lane + 1, c.z - 40.0, c.z + 260.0)
	if ol >= 0:
		c.lane = ol - 1
		c.x = LANES[c.lane]


## Faixa (indice do transito) fechada por um evento entre z0 e z1?
func _closed(lane: int, z0: float, z1: float) -> bool:
	return events != null and events.lane_blocked_between(lane + 1, z0, z1)


## Faixa fechada a frente: sai dela para a aberta mais proxima; se nao da, para antes do bloqueio e espera a vez.
## Devolve a velocidade maxima permitida (INF = livre).
func _avoid_closure(c: Car, trucks: Array) -> float:
	var nose: float = c.z + c.length
	var bz: float = events.next_block(c.lane + 1, nose, CLOSURE_LOOK)
	if bz == INF:
		return INF
	if absf(c.x - LANES[c.lane]) < 0.05:
		var target: int = events.nearest_open_lane(c.lane + 1, c.z, bz + 60.0)
		if target >= 0:
			var nl: int = c.lane + signi(target - 1 - c.lane)
			if nl != c.lane and TrafficLook.lane_free(cars, nl, c.z, c) and not TrafficLook.truck_beside(nl, c, trucks) and not _closed(nl, c.z, nose + 10.0):
				c.lane = nl
				return INF
	return sqrt(BRAKE * maxf(bz - nose - CLOSURE_STOP_M, 0.0))


## Arremessa o carro (T-141; chamado pela Collision): nova velocidade para a frente, deslize lateral (x/s),
## giro (rad/s) e pulo (m/s para cima). Fica fora de controle por `seconds`.
func throw_car(c: Car, new_speed: float, vx: float, yaw_rate: float, vy: float, seconds: float) -> void:
	c.speed = maxf(new_speed, 0.0)
	c.vx = vx
	c.yaw_rate += yaw_rate
	if vy > 0.0 and c.y <= 0.0:
		c.vy = vy
	c.out_t = maxf(c.out_t, seconds)
	throws += 1
	if Wreck.mark(c):                    # T-183: nunca mais volta a andar
		wrecks += 1


func is_thrown(c: Car) -> bool:
	return c.out_t > 0.0 or c.y > 0.0


func wreck_count() -> int:
	var n: int = 0
	for c in cars:
		if c.wrecked:
			n += 1
	return n


func step(dt: float, leader_z: float, rear_z: float, trucks: Array = []) -> void:
	if groups != null:
		groups.update(self, leader_z)
	for c in cars:
		if c.group >= 0 and TrafficGroups.is_parked(c):
			continue                     # T-621: a fixed group car not on the road (yet, or any more)
		if c.cruise < 0.0:
			c.cruise = c.speed
		if c.wrecked or is_thrown(c):    # T-183: acidentado so desliza ate parar (nao volta a dirigir)
			ThrownCar.step(c, dt)
			if c.wrecked:
				Wreck.step(c, dt)
			if events != null:
				EventContact.car(events, c, dt)
			_respawn_if_behind(c, leader_z, rear_z)
			continue
		var target_speed: float = c.cruise
		if events != null:
			target_speed = minf(target_speed, _avoid_closure(c, trucks))
			target_speed = minf(target_speed, events.limit_ahead(c.z, c.z + c.length, 120.0, BRAKE * 0.5,
				TrackEvents.WORKS_LIMIT_KMH / 3.6))           # works: slows down to the posted limit
		var blk: Dictionary = TrafficLook.blocker(cars, c, trucks)
		if not blk.is_empty() and float(blk["speed"]) < c.cruise:
			# alcancou alguem mais lento: tenta a faixa da esquerda, depois a da direita; senao, segue atras
			var moved: bool = false
			if absf(c.x - LANES[c.lane]) < 0.05 and c.group < 0:     # T-621: a fixed group holds its lane
				for nl in [c.lane - 1, c.lane + 1]:
					if nl >= 0 and nl < LANES.size() and TrafficLook.lane_free(cars, nl, c.z, c) and not TrafficLook.truck_beside(nl, c, trucks) \
							and not _closed(nl, c.z, c.z + CLOSURE_LOOK):
						c.lane = nl
						moved = true
						break
			if not moved:
				target_speed = minf(target_speed, float(blk["speed"]))
		elif absf(c.x - LANES[c.lane]) < 0.05 and c.group < 0 and TrafficLook.honked(c, trucks):
			# buzina de um caminhao logo atras (T-144): sai da frente mais cedo, para o lado que estiver livre
			for nl in [c.lane - 1, c.lane + 1]:
				if nl >= 0 and nl < LANES.size() and TrafficLook.lane_free(cars, nl, c.z, c) and not TrafficLook.truck_beside(nl, c, trucks) \
						and not _closed(nl, c.z, c.z + CLOSURE_LOOK):
					c.lane = nl
					honk_yields += 1
					break
		c.speed = move_toward(c.speed, target_speed, (ACCEL if target_speed > c.speed else BRAKE) * dt)
		c.z += c.speed * dt
		var target_x: float = LANES[c.lane]
		c.x = move_toward(c.x, target_x, LANE_CHANGE_RATE * dt)
		if events != null:
			EventContact.car(events, c, dt)
		c.timer -= dt
		if c.timer <= 0.0 and c.group < 0:
			c.timer = _rng.randf_range(4.0, 12.0)
			var dir: int = -1 if _rng.randf() < 0.5 else 1
			var nl2: int = c.lane + dir
			if nl2 >= 0 and nl2 < LANES.size() and TrafficLook.lane_free(cars, nl2, c.z, c) and not _closed(nl2, c.z, c.z + CLOSURE_LOOK):
				c.lane = nl2
		_respawn_if_behind(c, leader_z, rear_z)
	wreck_bumps += Wreck.resolve_cars(cars)


func _respawn_if_behind(c: Car, leader_z: float, rear_z: float) -> void:
	if c.group >= 0:                     # T-621: the fixed traffic never respawns: parked once every truck is past it
		if c.z < rear_z - (Wreck.DESPAWN_BEHIND if c.wrecked else DESPAWN_BEHIND):
			TrafficGroups.park(c)
		return
	if c.z < rear_z - (Wreck.DESPAWN_BEHIND if c.wrecked else DESPAWN_BEHIND):
		Wreck.clear(c)
		c.out_t = 0.0
		c.vx = 0.0
		c.yaw = 0.0
		c.yaw_rate = 0.0
		c.y = 0.0
		c.vy = 0.0
		for attempt in 6:
			_place(c, leader_z + _rng.randf_range(SPAWN_AHEAD_MIN, SPAWN_AHEAD_MAX))
			if TrafficLook.lane_free(cars, c.lane, c.z, c):
				break
