class_name BotDriver
extends RefCounted
## IA dos rivais: gera Commands como se fosse um jogador (mesma entrada que o humano e a rede).
## Controle por faixas: escolhe a faixa alvo e "toca" duas vezes (seta, depois troca), como o jogador.
## Freia antes de curvas fortes e desvia do transito, mas DEMORA para tentar sair de tras de um carro lento
## (STUCK_DELAY): quem e rapido na reta trava no transito. Sem "borracha": a velocidade desejada nunca
## depende de quem esta na frente ou atras (so de curva, transito e do duelo). O rival (`rival = true`
## ou dificuldade >= NORMAL) emparelha ao lado do jogador, "espelha" a seta dele para fechar a faixa e
## empurra de lado (a batida lateral e o empurrao normais da simulacao). 3 dificuldades.

enum Difficulty { EASY, NORMAL, HARD }

const SPEED_FRACTION: Array[float] = [0.72, 0.86, 0.97]     # fracao da velocidade maxima
const CURVE_MARGIN: Array[float] = [0.85, 0.92, 1.0]        # fator sobre a velocidade segura da curva
const REACTION_M: Array[float] = [14.0, 10.0, 7.0]          # distancia de reacao base (m)
const TAP_WAIT: Array[float] = [0.3, 0.25, 0.12]            # s entre o toque da seta e o toque da troca
const STUCK_DELAY: Array[float] = [0.8, 1.0, 1.6]           # s freando atras do transito antes de tentar sair
const REACT_DELAY: Array[float] = [0.7, 0.35, 0.15]         # s para reagir a seta do jogador
const DUEL_CHANCE: Array[float] = [0.3, 0.5, 0.9]           # chance, por checagem (1 s), de abrir duelo estando ao lado
const DUEL_RANGE_M: float = 16.0                            # |dz| abaixo disto = lado a lado
const DUEL_SEEK_M: float = 70.0                             # distancia em que enxerga o jogador
const DUEL_TIME: Vector2 = Vector2(5.0, 9.0)                # s de duelo (emparelhado)
const PRESS_EVERY: Vector2 = Vector2(1.6, 3.2)              # s entre uma "fechada" e outra
const PRESS_TIME: float = 1.4                               # s mirando a faixa do jogador
## T-156 (largada lado a lado, 1 contra 1): o rival nao abre duelo nos primeiros segundos, nao segura o jogador no
## acostamento (deixa ele voltar) e nunca anda abaixo de 80% do proprio ritmo so para ficar ao lado (sem "borracha":
## antes ele podia andar a 50 km/h ao lado de quem foi empurrado para o acostamento e os dois estouravam o prazo).
const DUEL_START_GRACE: float = 8.0                         # s depois da largada sem duelo
const DUEL_MIN_PACE: float = 0.8                            # fracao da velocidade desejada que o duelo respeita
const CLOSURE_LOOK: float = 260.0                           # T-139: m a frente em que enxerga uma faixa fechada (sai cedo dela)
const OVERTAKE_LOOK: float = 120.0                          # m: para ultrapassar, a faixa so precisa estar aberta ate aqui
const MUST_MOVE_M: float = 110.0                            # m: daqui em diante sai da faixa fechada mesmo atras de um lento
const CLOSURE_BRAKE: float = 3.5                            # m/s^2 para parar antes do bloqueio se nao consegue sair
const WORKS_LIMIT_F: Array[float] = [0.9, 0.95, 1.0]        # fator sobre o limite das obras (a tolerancia e +5 km/h)
const WORKS_LOOK: float = 260.0                             # m a frente em que comeca a frear para o limite das obras
const WORKS_BRAKE: float = 1.5                              # m/s^2 planejados (freio proporcional atrasa ~WORKS_BRAKE/1,25 m/s; T-183: 1,8 dava 1,44 > tolerancia de 5 km/h)
const WRECK_LOOK_S: float = 1.2                             # T-183: s a mais de visao para um carro acidentado (parado)
const WRECK_MARGIN_X: float = 0.02                          # T-183: folga lateral (x) para passar ao lado do acidentado
const ZIPPER_M: float = 120.0                               # T-207: preso ao lado de alguem com a faixa fechando ate aqui: cai para tras dele
const ZIPPER_DROP: float = 2.0                              # m/s abaixo de quem esta ao lado (abre a vaga atras dele)
static var blocked_hysteresis: float = 1.25                    # T-219: preso atras de um lento, o relogio de ultrapassar segue ate 25% mais longe
const LEAVE_MIN_SPEED: float = 2.0                          # T-207: saindo da faixa fechada perto do bloqueio: rola devagar (sem velocidade nao vira)

var difficulty: int = Difficulty.NORMAL
var rival: bool = false                # duela com o jogador mesmo na dificuldade facil
var preferred_lane: int = Lanes.CENTER
var target_lane: int = Lanes.CENTER
var target_x: float:
	get:
		return Lanes.X[target_lane]
var duel_count: int = 0                # duelos iniciados (testes)
var press_count: int = 0               # vezes que mirou a faixa do jogador para empurrar (testes)
var mirror_count: int = 0              # vezes que fechou a faixa que o jogador sinalizou (testes)
var out_of_road_count: int = 0         # vezes em que saiu da pista (testes)
var closure_moves: int = 0             # trocas de faixa para fugir de um bloqueio (testes)
var _rng := RandomNumberGenerator.new()
var _lane_timer: float = 0.0
var _tap_timer: float = 0.0
var _last_dir: int = 0
var _closing_lane: int = -1            # faixa do jogador que ele quer fechar de proposito (ignora quem esta ao lado)
var _blocked_time: float = 0.0
var _duel_t: float = 0.0
var _duel_check: float = 0.0
var _press_t: float = 1.0
var _pressing_t: float = 0.0
var _react_t: float = 0.0
var _seen_signal: int = 0
var _was_off: bool = false
var provoked_t: float = 0.0            # T-276: s left of bad mood (the player's voice line): opens the duel for sure
## T-313: campaign BOSS (BossTuning.params): pairs up more, presses longer, cuts in front after passing, uses Passing.
## Empty = a normal rival (nothing changes, not even the random sequence).
var boss: Dictionary = {}
var cut_in_count: int = 0              # times the boss cut into the player's lane in front of him (tests)
var boost_count: int = 0               # ticks the boss held Passing to catch the player (tests)
var _cut_check: float = 0.0
var _prey_dz: float = INF              # last distance to the player (> 0: the player is ahead)
## T-604 (PROMPT 32): the "disputa ate o fim" (DisputeBrain: chase, draft, attack, defend, recover, block). null = the AI of
## before, bit for bit (the switch ritmo_disputa off, the player's autopilot, test clients).
var brain: DisputeBrain = null
var _margin_override: float = -1.0     # T-604: curve margin of this tick decided by the brain (-1 = CURVE_MARGIN)
var _tap_wait_once: float = -1.0       # T-604: signal time of the next lane change (attack warning)
var _brain_close_t: float = 0.0        # T-604: s the lane closed by a DEFEND move stays "closing" (then normal again)


## `no_duel_`: o bot dirige um HUMANO (piloto automatico, cliente de teste) e nao deve duelar com outros humanos.
func _init(difficulty_: int = Difficulty.NORMAL, seed_: int = 1, preferred_x_: float = 0.0, rival_: bool = false, no_duel_: bool = false) -> void:
	difficulty = difficulty_
	rival = (rival_ or difficulty_ >= Difficulty.NORMAL) and not no_duel_
	_rng.seed = seed_
	preferred_lane = clampi(Lanes.nearest(preferred_x_), Lanes.FIRST, Lanes.LAST)
	target_lane = preferred_lane


## T-313: turns this rival into the chapter's boss (values from BossTuning.params; the sim never reads Settings).
func set_boss(p: Dictionary) -> void:
	boss = p.duplicate()
	rival = true


func _bp(key: String, normal: Variant) -> Variant:
	return boss.get(key, normal) if not boss.is_empty() else normal


func _safe_speed(curve: float, grip: float) -> float:
	return TruckSim.curve_safe_speed(curve, grip) * (_margin_override if _margin_override > 0.0 else CURVE_MARGIN[difficulty])


## Menor gap (m) a frente em um corredor de x (carro ou caminhao). Devolve {gap, speed} ou {} se livre.
func _obstacle_ahead(sim: RaceSim, me: TruckSim, index: int, x: float, horizon: float) -> Dictionary:
	var best: Dictionary = {}
	var half: float = (TruckSim.WIDTH_X + 0.3) * 0.5
	var nose: float = me.z + me.length
	if sim.traffic != null:
		for c in sim.traffic.cars:
			if c.wrecked:                     # T-183: parado, girado; ve de mais longe e desvia sem esperar (command_for)
				var r: Rect2 = Wreck.footprint(c)
				var gw: float = r.position.x - nose
				if gw > -2.0 and gw < horizon + me.speed * WRECK_LOOK_S and Wreck.overlaps_x(r, x, TruckSim.WIDTH_X * 0.5 + WRECK_MARGIN_X):
					if best.is_empty() or gw < float(best["gap"]):
						best = {"gap": gw, "speed": c.speed, "truck": -1, "wreck": true}
				continue
			var gap: float = c.z - nose
			if gap > -2.0 and gap < horizon and absf(c.x - x) < half + 0.05:
				if best.is_empty() or gap < float(best["gap"]):
					best = {"gap": gap, "speed": c.speed, "truck": -1}
	for j in sim.trucks.size():
		if j == index:
			continue
		var o: TruckSim = sim.trucks[j]
		var gap2: float = o.z - nose
		if gap2 > -2.0 and gap2 < horizon and absf(o.x - x) < half + 0.1:
			if best.is_empty() or gap2 < float(best["gap"]):
				best = {"gap": gap2, "speed": o.speed, "truck": j}
	return best


func _lane_free(sim: RaceSim, me: TruckSim, index: int, lane: int, horizon: float) -> bool:
	return Lanes.is_road_lane(lane) and _open(sim, me, lane, OVERTAKE_LOOK) and _obstacle_ahead(sim, me, index, Lanes.X[lane], horizon).is_empty() \
			and _lane_side_clear(sim, me, index, lane)


## Faixa sem bloqueio (evento de pista) do caminhao ate CLOSURE_LOOK a frente.
func _open(sim: RaceSim, me: TruckSim, lane: int, look: float = CLOSURE_LOOK) -> bool:
	return not sim.track.events.lane_blocked_between(lane, me.z, me.z + me.length + look)


## Evento de pista a frente na faixa alvo: vai cedo para a faixa aberta mais proxima (uma de cada vez, sem
## bater de lado); se nao da, freia para parar antes do bloqueio e espera a vez. Devolve a velocidade desejada.
func _closure(sim: RaceSim, me: TruckSim, index: int, desired: float) -> float:
	var evs: TrackEvents = sim.track.events
	if evs.is_empty():
		return desired
	var nose: float = me.z + me.length
	desired = _leaving(evs, me, nose, desired)
	var bz: float = evs.next_block(target_lane, me.z, me.length + CLOSURE_LOOK)
	if bz == INF:
		return desired
	var goal: int = evs.nearest_open_lane(target_lane, me.z, bz + 80.0)
	if goal >= 0 and goal != target_lane:
		var step_lane: int = target_lane + signi(goal - target_lane)
		if bz - nose > MUST_MOVE_M and not _obstacle_ahead(sim, me, index, Lanes.X[step_lane], 60.0).is_empty():
			return desired                       # ultrapassando um lento: termina antes de voltar (ainda ha espaco)
		if not me.lane_closed_ahead(step_lane, sim.track) and _lane_side_clear(sim, me, index, step_lane):
			target_lane = step_lane
			_lane_timer = 0.8
			_closing_lane = -1
			closure_moves += 1
			return _leaving(evs, me, nose, desired)
		if bz - nose < ZIPPER_M:                 # T-207: alguem ao lado na mesma velocidade: cai para tras dele e entra
			desired = minf(desired, maxf(_side_speed(sim, me, index, step_lane) - ZIPPER_DROP, 0.0))
	return minf(desired, sqrt(2.0 * CLOSURE_BRAKE * maxf(bz - nose - 8.0, 0.0)))


## T-207: o corpo ainda esta numa faixa que fecha logo a frente (trocando para a aberta): nao avanca para dentro do
## bloqueio antes de sair dele, mas sem parar de todo (parado o caminhao nao vira).
func _leaving(evs: TrackEvents, me: TruckSim, nose: float, desired: float) -> float:
	var body: int = Lanes.nearest(me.x)
	if body == target_lane:
		return desired
	var bzb: float = evs.next_block(body, me.z, me.length + CLOSURE_LOOK)
	if bzb == INF:
		return desired
	return minf(desired, maxf(sqrt(2.0 * CLOSURE_BRAKE * maxf(bzb - nose - 1.0, 0.0)), LEAVE_MIN_SPEED))


## Menor velocidade de quem esta ao lado (sobreposto em z) na faixa `lane`; a propria velocidade se ninguem.
func _side_speed(sim: RaceSim, me: TruckSim, index: int, lane: int) -> float:
	var lx: float = Lanes.X[lane]
	var best: float = me.speed
	var found: bool = false
	for j in sim.trucks.size():
		var o: TruckSim = sim.trucks[j]
		if j != index and absf(o.x - lx) < 0.45 and o.z < me.z + me.length + 4.0 and o.z + o.length + 4.0 > me.z:
			best = o.speed if not found else minf(best, o.speed)
			found = true
	if sim.traffic != null:
		for c in sim.traffic.cars:
			if absf(c.x - lx) < 0.4 and c.z < me.z + me.length + 4.0 and c.z + c.length + 4.0 > me.z:
				best = c.speed if not found else minf(best, c.speed)
				found = true
	return best


## T-183: acidentado na frente e nenhuma faixa de rolagem livre: o acostamento vizinho, se estiver livre.
## T-604: how close to follow the truck ahead (m, nose to tail) instead of hanging back at 95% of its speed; -1 = the rule
## of before. Only the dispute brain (its prey) sets it; the measuring pilots (tools_dev) override it.
func _follow_gap(obstacle: Dictionary) -> float:
	if brain != null and brain.active and brain.follow_gap > 0.0 and int(obstacle.get("truck", -1)) == brain.prey:
		return brain.follow_gap
	return -1.0


func _shoulder_escape(sim: RaceSim, me: TruckSim, index: int, horizon: float) -> Array[int]:
	var out: Array[int] = []
	for step_ in [-1, 1]:
		var nl: int = target_lane + int(step_)
		if (nl == Lanes.SHOULDER_L or nl == Lanes.SHOULDER_R) and _obstacle_ahead(sim, me, index, Lanes.X[nl], horizon).is_empty() 				and _lane_side_clear(sim, me, index, nl):
			out.append(nl)
	return out


## Ninguem ao lado (caminhao ou carro sobreposto em z) na faixa `lane`: trocar para ela nao bate de lado.
func _lane_side_clear(sim: RaceSim, me: TruckSim, index: int, lane: int, ignore: int = -1) -> bool:
	var lx: float = Lanes.X[lane]
	var margin: float = 4.0
	for j in sim.trucks.size():
		if j != index and j != ignore:
			var o: TruckSim = sim.trucks[j]
			if absf(o.x - lx) < 0.45 and o.z < me.z + me.length + margin and o.z + o.length + margin > me.z:
				return false
	if sim.traffic != null:
		for c in sim.traffic.cars:
			if c.wrecked:                     # T-183: corpo girado do acidentado
				var r: Rect2 = Wreck.footprint(c)
				if Wreck.overlaps_x(r, lx, 0.4 - TrafficSim.CAR_WIDTH_X * 0.5) and r.position.x < me.z + me.length + margin 						and r.end.x + margin > me.z:
					return false
			elif absf(c.x - lx) < 0.4 and c.z < me.z + me.length + margin and c.z + c.length + margin > me.z:
				return false
	return true


## Caminhao humano mais proximo (em z) dentro de DUEL_SEEK_M. -1 se nao ha.
func _find_prey(sim: RaceSim, me: TruckSim, index: int) -> int:
	var best: int = -1
	var best_d: float = DUEL_SEEK_M
	for j in sim.trucks.size():
		var o: TruckSim = sim.trucks[j]
		if j == index or o.is_bot or o.finish_position > 0:
			continue
		var d: float = absf(o.z - me.z)
		if d < best_d:
			best_d = d
			best = j
	return best


## Traduz "quero ir para target_lane" em toques: seta, espera, troca. Devolve a direcao (-1/0/+1) deste tick.
func _lane_tap(sim: RaceSim, me: TruckSim, index: int, dt: float) -> int:
	var want: int = signi(target_lane - me.lane)
	if want != 0 and me.signal_dir == want and target_lane != _closing_lane and not _lane_side_clear(sim, me, index, me.lane + want):
		target_lane = me.lane                   # apareceu alguem ao lado depois da seta: desiste
		want = 0
	var out: int = 0
	if want == 0:
		_tap_timer = 0.0
	elif me.signal_dir != want:
		if _last_dir == 0:
			out = want                  # 1o toque: liga a seta
		_tap_timer = _tap_wait_once if _tap_wait_once > 0.0 else TAP_WAIT[difficulty]
	else:
		_tap_timer -= dt
		if _tap_timer <= 0.0 and _last_dir == 0:
			out = want                  # 2o toque: executa a troca
			_tap_wait_once = -1.0
	_last_dir = out
	return out


## T-276: the player's voice line made this rival angry for `seconds` (VoiceDirector).
func provoke(seconds: float) -> void:
	provoked_t = maxf(provoked_t, seconds)


func command_for(sim: RaceSim, index: int, dt: float) -> Commands:
	var me: TruckSim = sim.trucks[index]
	if provoked_t > 0.0:
		provoked_t = maxf(provoked_t - dt, 0.0)
	var track: Track = sim.track
	var speed: float = me.speed
	var look: float = 30.0 + speed * 1.6
	if brain != null:                                  # T-604: decide the fight first (state of the previous tick)
		brain.think(sim, self, me, index, dt)
	var fight: bool = brain != null and brain.active
	var frac: float = float(_bp("speed_fraction", SPEED_FRACTION[difficulty]))
	if fight and brain.pace > 0.0:
		frac = brain.pace                              # up to 100% of HIS OWN truck (same limiter as anyone)
	elif brain != null:
		frac = minf(frac, brain.cruise_cap)            # T-621: CRUISE pedal of the difficulty (1.0 = as before)
	_margin_override = brain.curve_margin if fight else -1.0
	var vmax: float = me.engine.max_speed() * frac     # T-604: his own top speed (BossProfile.top_speed_mult; 1 = before)
	# velocidade segura para a curva mais forte a frente
	var safe: float = vmax
	var probe: float = 10.0
	while probe <= look + 40.0:
		safe = minf(safe, _safe_speed(track.curve_at(me.z + probe), me.grip()) + probe * 0.02)
		probe += 12.0
	var desired: float = minf(vmax, safe)
	desired = _closure(sim, me, index, desired)
	if not track.events.is_empty():              # obras: chega no limite e passa por elas sem sacudir a carga
		desired = minf(desired, track.events.limit_ahead(me.z, me.z + me.length, WORKS_LOOK, WORKS_BRAKE,
			TrackEvents.WORKS_LIMIT_KMH / 3.6 * WORKS_LIMIT_F[difficulty]))
	# obstaculo na faixa atual / desejada
	var horizon: float = REACTION_M[difficulty] + speed * 1.3
	var obstacle: Dictionary = _obstacle_ahead(sim, me, index, Lanes.X[target_lane], horizon)
	# T-219: histerese. Ja preso atras de alguem, o relogio de "preso" continua com o lento ate 25% mais longe (so para
	# decidir ultrapassar; a velocidade segue a regra de sempre). Sem isto o bot podia seguir exatamente na borda do
	# horizonte (o obstaculo pisca, _blocked_time zera e ele nunca ultrapassa: aconteceu com a aceleracao mais lenta).
	var trailing: bool = false
	if obstacle.is_empty() and _blocked_time > 0.0 and blocked_hysteresis > 1.0:
		obstacle = _obstacle_ahead(sim, me, index, Lanes.X[target_lane], horizon * blocked_hysteresis)
		trailing = not obstacle.is_empty()
	var passing: bool = false
	_lane_timer -= dt
	if obstacle.is_empty():
		_blocked_time = 0.0
	else:
		_blocked_time += dt
		# tenta desviar para uma faixa vizinha livre, mas so depois de ficar STUCK_DELAY preso atras (trava no transito)
		var options: Array[int] = []
		for step_ in [-1, 1]:
			var nl: int = target_lane + int(step_)
			if _lane_free(sim, me, index, nl, horizon * 1.2):
				options.append(nl)
		var wreck: bool = bool(obstacle.get("wreck", false))     # T-183: carro acidentado nao anda: sai ja
		if options.is_empty() and wreck:
			options = _shoulder_escape(sim, me, index, horizon)     # sem faixa livre: passa pelo acostamento
		var stuck: float = STUCK_DELAY[difficulty] * (brain.stuck_scale if fight else 1.0)
		if not options.is_empty() and (_lane_timer <= 0.0 or wreck) and (_blocked_time >= stuck or wreck):
			target_lane = options[_rng.randi_range(0, options.size() - 1)] if options.size() > 1 else options[0]
			_lane_timer = 1.0
			passing = int(obstacle["truck"]) >= 0
		elif not trailing and _follow_gap(obstacle) > 0.0:
			# T-604: glued behind the player (draft / attack): closes down to follow_gap instead of hanging back
			desired = minf(desired, float(obstacle["speed"]) + clampf((float(obstacle["gap"]) - _follow_gap(obstacle)) * 0.5, -6.0, 8.0))
		elif not trailing:
			desired = minf(desired, float(obstacle["speed"]) * 0.95)
			if float(obstacle["gap"]) < 6.0:
				desired = minf(desired, float(obstacle["speed"]) * 0.7)
	if obstacle.is_empty() and _lane_timer <= 0.0 and target_lane != preferred_lane and _duel_t <= 0.0:
		var back: int = target_lane + signi(preferred_lane - target_lane)
		if _lane_free(sim, me, index, back, horizon * 1.4):
			target_lane = back
	# abre espaco para quem usa Passing logo atras
	for j in sim.trucks.size():
		var o: TruckSim = sim.trucks[j]
		if j != index and o.passing_active and me.z - o.z > 0.0 and me.z - o.z < 35.0 and absf(me.x - o.x) < 0.3:
			if brain != null and j == brain.prey and not brain.behavior.temperament in [&"balanced", &"precise"]:
				continue                              # T-604: a fighting rival does not move over for the player he fights
			var dir: int = 1 if me.x >= o.x else -1
			var yl: int = clampi(me.lane + dir, Lanes.FIRST, Lanes.LAST)
			if _open(sim, me, yl):
				target_lane = yl
				_lane_timer = 1.5
	# duelo com o jogador: emparelha, espelha a seta e empurra
	if rival:
		desired = _duel(sim, me, index, dt, desired, obstacle)
		if not boss.is_empty() and _prey_dz > 4.0 and _prey_dz < float(boss.get("boost_gap_m", 45.0)) and me.passing_charge > 0.05 				and sim.time >= float(boss.get("start_grace", DUEL_START_GRACE)):
			passing = true                        # T-313: the boss boosts to catch the player just ahead
			boost_count += 1
		if target_lane != me.lane and not _open(sim, me, target_lane):
			target_lane = me.lane if _open(sim, me, me.lane) else target_lane   # never duels into a closed lane
	if brain != null and brain.lane_wish >= 0 and Lanes.is_road_lane(brain.lane_wish) and _open(sim, me, brain.lane_wish):
		if target_lane != brain.lane_wish:            # T-604: draft / attack / defend / weave
			target_lane = brain.lane_wish
			_lane_timer = maxf(_lane_timer, brain.wish_hold)
		if brain.wish_closing:
			_closing_lane = brain.lane_wish
			_brain_close_t = 1.5
		if brain.tap_wait > 0.0:
			_tap_wait_once = brain.tap_wait
	if brain != null and brain.passing and me.passing_charge > 0.05:
		passing = true
	if _brain_close_t > 0.0:
		_brain_close_t -= dt
		if _brain_close_t <= 0.0 and _duel_t <= 0.0 and _pressing_t <= 0.0:
			_closing_lane = -1
	# fora da pista (acostamento): volta para a faixa mais proxima
	if not Lanes.is_road_lane(me.lane) and target_lane == me.lane:
		target_lane = clampi(me.lane, Lanes.FIRST, Lanes.LAST)
	# acelerador/freio para a velocidade desejada
	var throttle: float = 0.0
	var brake: float = 0.0
	if speed < desired - 0.5:
		throttle = 1.0
	elif speed < desired + 0.5:
		throttle = 0.3
	else:
		brake = clampf((speed - desired) * 0.25, 0.0, 1.0)
	var off: bool = absf(me.x) > 1.0               # saiu de verdade da pista (alem do acostamento)
	if off and not _was_off:
		out_of_road_count += 1
	_was_off = off
	return Commands.make(float(_lane_tap(sim, me, index, dt)), throttle, brake, passing, brain != null and brain.horn)


## Logica do duelo. Devolve a velocidade desejada (so o duelo pode reduzi-la para ficar ao lado; nunca passa de `desired`).
func _duel(sim: RaceSim, me: TruckSim, index: int, dt: float, desired: float, obstacle: Dictionary) -> float:
	var pi: int = _find_prey(sim, me, index)
	_prey_dz = INF
	if pi < 0:
		_duel_t = 0.0
		_seen_signal = 0
		return desired
	var prey: TruckSim = sim.trucks[pi]
	var dz: float = prey.z - me.z                    # > 0: o jogador esta a frente
	_prey_dz = dz
	if sim.time < float(_bp("start_grace", DUEL_START_GRACE)) or not Lanes.is_road_lane(prey.lane):   # T-156: largada limpa; acostamento: deixa voltar
		_duel_t = 0.0
		_pressing_t = 0.0
		_closing_lane = -1
		return desired
	# 1) espelha a seta do jogador: vai para a faixa que ele quer, depois do tempo de reacao
	var mirror_r: float = brain.mirror_range if brain != null and brain.mirror_range > 0.0 else DUEL_RANGE_M * 1.5
	if prey.signal_dir != 0 and absf(dz) < mirror_r:
		if _seen_signal != prey.signal_dir:
			_seen_signal = prey.signal_dir
			_react_t = float(_bp("react_delay", REACT_DELAY[difficulty]))
			if brain != null:                             # T-604: adaptation (favourite side) and Daigo's outside weakness
				if brain.react_side != 0 and prey.signal_dir == brain.react_side:
					_react_t *= brain.react_mult
				if brain.react_add_side != 0 and prey.signal_dir == brain.react_add_side:
					_react_t += brain.react_add
		_react_t -= dt
		var wanted: int = prey.lane + prey.signal_dir
		if _react_t <= 0.0 and Lanes.is_road_lane(wanted) and wanted != me.lane and absf(me.lane - wanted) <= 1 and _open(sim, me, wanted):
			target_lane = wanted
			_closing_lane = wanted
			_lane_timer = 1.0
			mirror_count += 1
			_react_t = 9.0                            # uma reacao por seta
	else:
		_seen_signal = 0
	# T-313: the boss, just ahead of the player after passing him, cuts into his lane ("fecha")
	if not boss.is_empty():
		_cut_check -= dt
		var gap: Vector2 = boss.get("cut_in_gap", Vector2(6.0, 34.0))
		# (the player's own truck does not count as "beside": cutting in close in front of him IS the move; his nose
		# must be behind the boss's tail)
		if _cut_check <= 0.0 and -dz > gap.x and -dz < gap.y and prey.lane != me.lane and Lanes.is_road_lane(prey.lane) 				and prey.z + prey.length < me.z - 1.0:
			_cut_check = 0.5
			if _rng.randf() < float(boss.get("cut_in_chance", 0.6)) and _open(sim, me, prey.lane) 					and _lane_side_clear(sim, me, index, clampi(me.lane + signi(prey.lane - me.lane), Lanes.FIRST, Lanes.LAST), pi):
				target_lane = clampi(me.lane + signi(prey.lane - me.lane), Lanes.FIRST, Lanes.LAST)
				_closing_lane = target_lane
				_lane_timer = 1.2
				cut_in_count += 1
	# 2) abre duelo quando esta ao lado
	_duel_check -= dt
	if _duel_t <= 0.0 and _duel_check <= 0.0 and absf(dz) < DUEL_RANGE_M:
		_duel_check = 1.0
		var roll: float = _rng.randf()                    # always rolled: the random sequence never depends on the mood
		if roll < float(_bp("duel_chance", DUEL_CHANCE[difficulty])) or provoked_t > 0.0:
			var pe: Vector2 = _bp("press_every", PRESS_EVERY)
			_duel_t = _rng.randf_range(DUEL_TIME.x, DUEL_TIME.y)
			_press_t = _rng.randf_range(pe.x, pe.y)
			duel_count += 1
	if _duel_t <= 0.0:
		return desired
	_duel_t -= dt
	if absf(dz) > DUEL_RANGE_M * 2.5:
		_duel_t = 0.0                                # perdeu o jogador de vista
		return desired
	# 3) fica ao lado: mesma velocidade, ajustada pela diferenca de posicao
	var v_keep: float = prey.speed + clampf(dz * 0.3, -6.0, 6.0)
	var out: float = minf(desired, maxf(v_keep, desired * DUEL_MIN_PACE))
	if brain != null and not brain.duel_pace:
		out = desired                                  # T-604: attacking/chasing: alongside is a pass, not a place to stay
	# 4) faixa: vizinha do jogador; de vez em quando mira a faixa dele para empurrar
	if _pressing_t > 0.0:
		_pressing_t -= dt
		var lane_p: int = clampi(prey.lane, Lanes.FIRST, Lanes.LAST)
		if brain != null:                               # T-621 (dispute AI only): one lane at a time and never into a
			lane_p = clampi(me.lane + signi(lane_p - me.lane), Lanes.FIRST, Lanes.LAST)   # closed one (the toll island:
			if not _open(sim, me, lane_p):              # the Dificil boss used to cross it pressing you at the start)
				lane_p = me.lane
				_pressing_t = 0.0
		if lane_p != target_lane:
			target_lane = lane_p
		_closing_lane = lane_p
		if _pressing_t <= 0.0:
			_closing_lane = -1
	else:
		_press_t -= dt
		if _press_t <= 0.0 and (obstacle.is_empty() or float(obstacle["gap"]) > 12.0) and not (brain != null and brain.no_press):
			var pe2: Vector2 = _bp("press_every", PRESS_EVERY)
			_press_t = _rng.randf_range(pe2.x, pe2.y)
			_pressing_t = float(_bp("press_time", PRESS_TIME))
			press_count += 1
		elif _lane_timer <= 0.0:
			var side: int = 1 if me.x >= prey.x else -1
			var next_to: int = prey.lane + side
			if not Lanes.is_road_lane(next_to):
				next_to = prey.lane - side
			if Lanes.is_road_lane(next_to) and next_to != target_lane and _lane_free(sim, me, index, next_to, 10.0):
				target_lane = next_to
				_lane_timer = 1.0
	return out
