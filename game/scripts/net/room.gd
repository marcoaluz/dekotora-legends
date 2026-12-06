class_name Room
extends RefCounted
## Uma sala multiplayer: jogadores, regras, lobby e a corrida autoritativa. Nao conhece a rede:
## o servidor (server_main.gd) entrega comandos e le snapshots/eventos. Isso permite testar tudo
## sem abrir portas (tests/test_net_room.gd).

const GRID_X: Array[float] = [0.0, -0.5, 0.5, 0.0]   # faixas do grid (centro, esq., dir., centro); posicoes: StartGrid
const GRID_GAP: float = 14.0                         # (antes da T-156: um atras do outro; agora lado a lado, StartGrid)
const END_AFTER_FIRST_FINISH: float = 30.0     # s para os outros chegarem depois do primeiro humano


class Member:
	extends RefCounted
	var peer_id: int = 0
	var name: String = ""
	var player_code: String = ""
	var ready: bool = false
	var loadout: Dictionary = {}                # descritor (TruckConfig)
	var truck_idx: int = -1
	var connected: bool = true
	var last_cmd: Commands = Commands.new()
	var ack_tick: int = 0                       # ultimo comando do cliente aplicado
	var loaded: bool = false                    # T-208: ja montou a corrida e preparou a abertura (c_race_loaded)


var code: String = ""
var host_peer: int = 0
var rules: Dictionary = Protocol.default_rules()
var state: int = Protocol.RoomState.LOBBY
var members: Dictionary = {}                    # peer_id -> Member
var order: Array[int] = []                      # peers na ordem dos slots
var sim: RaceSim
var drivers: Dictionary = {}                    # truck_idx -> BotDriver
var events: Array[Dictionary] = []              # eventos do tick (colisao, ultrapassagem, chegada...)
var damage_updates: Array[int] = []             # indices de caminhoes cujo dano mudou neste tick
var seed_value: int = 0
var traffic_groups: Array[Dictionary] = []   # T-621: fixed traffic of this race (sent in the setup)
var countdown: float = 0.0
var end_timer: float = -1.0
var results: Dictionary = {}                    # peer_id -> resultado final
var bot_names: Dictionary = {}                  # truck_idx -> nome do bot
var bot_loadouts: Dictionary = {}               # truck_idx -> descritor do bot (T-218: com o modelo sorteado)
var race_loadouts: Dictionary = {}              # T-600: truck_idx -> descritor do jogador NA CORRIDA (regra Desempenho)
var intro: String = DuelPlan.SHORT              # T-156: abertura "frente a frente" (full) ou curta; o countdown inclui ela
var countdown_total: float = Protocol.COUNTDOWN_SECONDS
var race_rules: Dictionary = {}                 # regras usadas nesta corrida (comboio: transito mais leve)
## O servidor liga depois de mandar o setup: o quadro que montou a corrida (lento) nao entra na contagem (T-156).
var hold_first_frame: bool = false
## T-208: depois do setup a sala espera todos os jogadores montarem a corrida (ou Protocol.LOAD_WAIT_MAX) e so entao
## comeca a contagem; o servidor avisa a todos com s_state(COUNTDOWN) no mesmo instante (ninguem perde a abertura).
var loading: bool = false
var load_wait: float = 0.0
var _last_race_sig: String = ""                 # mesma rota e mesmas pessoas da corrida anterior = revanche (versao curta)
var _acc: float = 0.0
var _prev_damage: Dictionary = {}               # truck_idx -> assinatura do dano
var voice: VoiceDirector                        # T-276: quem fala (o servidor decide; os clientes so tocam)
var combo: StyleCombo                           # T-321: combo de estilo (o servidor conta; vai nos s_events, campo novo)


func _init(code_: String = "") -> void:
	code = code_


# ---------------------------------------------------------------- lobby

func add_member(peer: int, name: String, player_code: String, loadout: Dictionary) -> String:
	if state != Protocol.RoomState.LOBBY:
		return "corrida em andamento"
	if members.size() >= Protocol.MAX_PLAYERS:
		return "sala cheia"
	var m := Member.new()
	m.peer_id = peer
	m.name = name.substr(0, 16) if name != "" else "Jogador"
	m.player_code = player_code
	m.loadout = loadout
	members[peer] = m
	order.append(peer)
	if host_peer == 0:
		host_peer = peer
	return ""


func remove_member(peer: int) -> void:
	if not members.has(peer):
		return
	var m: Member = members[peer]
	m.connected = false
	if state == Protocol.RoomState.LOBBY:
		members.erase(peer)
		order.erase(peer)
		if host_peer == peer:
			host_peer = order[0] if not order.is_empty() else 0
	elif sim != null and m.truck_idx >= 0:
		# jogador saiu no meio da corrida: um bot assume o caminhao ate o fim
		sim.trucks[m.truck_idx].is_bot = true
		drivers[m.truck_idx] = BotDriver.new(BotDriver.Difficulty.NORMAL, 900 + peer, StartGrid.lane_x(m.truck_idx), false, true)
		sim.set_command(m.truck_idx, Commands.new())


func set_ready(peer: int, ready: bool) -> void:
	if members.has(peer) and state == Protocol.RoomState.LOBBY:
		(members[peer] as Member).ready = ready


func set_loadout(peer: int, loadout: Dictionary) -> void:
	if members.has(peer) and state == Protocol.RoomState.LOBBY:
		(members[peer] as Member).loadout = loadout
		(members[peer] as Member).ready = false


func set_rules(peer: int, new_rules: Dictionary) -> bool:
	if peer != host_peer or state != Protocol.RoomState.LOBBY:
		return false
	for k in Protocol.default_rules():
		if new_rules.has(k):
			rules[k] = new_rules[k]
	rules["bots"] = clampi(int(rules["bots"]), 0, 3)
	rules["traffic"] = clampi(int(rules["traffic"]), 0, 2)
	rules["climate"] = RaceClimate.sanitize(rules.get("climate", ""))   # T-354
	rules[RoomPerf.RULE_KEY] = RoomPerf.sanitize_rule(rules.get(RoomPerf.RULE_KEY, RoomPerf.FREE))   # T-600
	for m in members.values():
		(m as Member).ready = false
	return true


func all_ready() -> bool:
	if members.is_empty():
		return false
	for m in members.values():
		if not (m as Member).ready:
			return false
	return true


## Estado enviado aos clientes (lobby).
func lobby_state() -> Dictionary:
	var list: Array = []
	for p in order:
		var m: Member = members[p]
		list.append({"peer": p, "name": m.name, "ready": m.ready, "host": p == host_peer,
			"paint": m.loadout.get("paint", "#e9eef5")})   # T-571: never the player code (it is the profile password)
	return {"code": code, "state": state, "rules": rules, "members": list}


func is_empty() -> bool:
	for m in members.values():
		if (m as Member).connected:
			return false
	return true


# ---------------------------------------------------------------- corrida

## Host pede o inicio (ou todos prontos). Cria a simulacao e comeca a contagem.
func try_start(peer: int, seed_: int) -> String:
	if peer != host_peer:
		return "só o anfitrião inicia"
	if state != Protocol.RoomState.LOBBY:
		return "já iniciada"
	if not all_ready():
		return "nem todos estão prontos"
	_build_race(seed_)
	state = Protocol.RoomState.COUNTDOWN
	# T-156: 2 jogadores = abertura frente a frente; 3-4 ou revanche = curta. O servidor espera a abertura inteira
	# antes de largar, e todos os clientes tocam a cena pelo mesmo relogio (setup + ping): ninguem larga atrasado.
	var sig: String = "%s|%s" % [rules["route"], ",".join(PackedStringArray(order.map(func(p: int) -> String: return (members[p] as Member).player_code)))]
	intro = DuelPlan.pick_online(order.size(), sim.trucks.size(), sig == _last_race_sig)
	_last_race_sig = sig
	countdown_total = DuelPlan.total_seconds(intro)
	_setup_voice()
	countdown = countdown_total
	loading = true
	load_wait = 0.0
	for p in order:
		(members[p] as Member).loaded = false
	return ""


func _build_race(seed_: int) -> void:
	seed_value = seed_
	var route: RouteDef = load("res://data/routes/%s.tres" % rules["route"]) as RouteDef
	var track: Track = route.build_track() if route != null else Track.make_test_track()
	if route != null and bool(rules.get("events", true)):
		track.events = route.build_events(track, seed_)       # T-139: o servidor sorteia e manda no setup
	race_rules = rules.duplicate()
	race_rules["traffic"] = DuelPlan.convoy_traffic(int(rules["traffic"]), order.size())   # T-156: comboio (3-4) = mais leve
	race_rules["convoy"] = order.size() >= 3
	race_rules[RoomPerf.RULE_KEY] = RoomPerf.sanitize_rule(rules.get(RoomPerf.RULE_KEY, RoomPerf.FREE))   # T-600
	var perf_rule: String = String(race_rules[RoomPerf.RULE_KEY])
	sim = RaceSim.new(track, int(race_rules["traffic"]), seed_)
	traffic_groups = RaceAISetup.fixed_traffic(route)     # T-621: fixed traffic of the stretch (server switch ritmo_disputa)
	sim.set_traffic_groups(traffic_groups)
	if RaceAISetup.on("corrida_intensa"):                  # T-621: online the SERVER classifies the overtakes too (clean /
		sim.pass_kinds = PassKinds.new()                   # tight / forced); the "overtake" events carry the kind to the clients
	sim.freight = route.freight if route != null else 25000
	sim.deadline = (route.deadline() + track.events.time_allowance()) if route != null else 0.0   # T-139: folga dos eventos
	combo = StyleCombo.new()                    # T-321: online nao ha chefe da Campanha (boss -1); tunel x2 da rota
	var tunnels: Array[Vector2] = []
	if route != null:
		tunnels = route.tunnels
	combo.setup(0, tunnels, -1)
	drivers.clear()
	bot_loadouts.clear()
	race_loadouts.clear()
	var bots: int = mini(int(rules["bots"]), Protocol.MAX_PLAYERS - order.size())
	var n: int = order.size() + bots
	var slot: int = 0
	for p in order:
		var m: Member = members[p]
		var g: Vector2 = StartGrid.slot(slot, n)                # T-156: lado a lado (ate 3 por fileira)
		var idx: int = sim.add_truck(g.x, g.y)
		m.truck_idx = idx
		race_loadouts[idx] = RoomPerf.loadout_for(m.loadout, perf_rule)   # T-600: "igual" = todos no N3 (copia)
		TruckConfig.apply(sim.trucks[idx], race_loadouts[idx])
		slot += 1
	var names: Array[String] = ["Sakura Tachibana", "Tetsuji Tatsumi", "Hikaru Tsukishima"]   # T-615: name; the nickname is the title
	# T-604: the server's switch ritmo_disputa (and rivais_adaptativos): the BOTS fight to the end and learn from the humans.
	# Between humans nothing of this applies (only bots get a brain; the model only watches humans). The clients only see
	# the bots' positions, signals and lights in the snapshot, as before: no protocol change.
	var ai_ctx: DisputeContext = RaceAISetup.context(1, false)
	for b in bots:
		var g2: Vector2 = StartGrid.slot(slot, n)
		var idx2: int = sim.add_truck(g2.x, g2.y)
		var t: TruckSim = sim.trucks[idx2]
		t.is_bot = true
		var body: String = BodyDef.BOT_POOL[absi(seed_ + 7 * b) % BodyDef.BOT_POOL.size()]   # T-218: sorteio pela semente
		var cab: String = BodyDef.default_cab(body, CabCatalog.DEFAULT)                     # T-240
		# T-231: pecas da oficina sorteadas; T-272 etapa 3: mais pecas (P7) e so as que cabem neste caminhao
		var desc: Dictionary = TruckConfig.bot_descriptor(seed_ + 13 * b, body, cab)
		desc["body"] = body
		desc["cab"] = cab
		var bot_ids: Array[String] = []                 # T-272: + peca de fabrica do modelo (gueixa do baú rosa), peso 0
		for p in desc["parts"]:
			bot_ids.append(String(p["id"]))
		var with_f: Array[String] = TruckConfig.with_factory_parts(bot_ids, String(desc["body"]))
		for k in range(bot_ids.size(), with_f.size()):
			(desc["parts"] as Array).append({"id": with_f[k]})
		if perf_rule == RoomPerf.EQUAL:              # T-600: na sala "igual" os bots tambem no N3
			desc = RoomPerf.loadout_for(desc, perf_rule)
		bot_loadouts[idx2] = desc
		TruckConfig.apply(t, desc)
		drivers[idx2] = BotDriver.new(clampi(b, 0, 2), seed_ + 10 + b, g2.y)
		RaceAISetup.attach(drivers[idx2], RivalBehavior.for_seed(seed_ + 10 + b), ai_ctx, seed_ + 10 + b,
			RaceAISetup.difficulty_for(clampi(b, 0, 2), 1))
		bot_names[idx2] = names[b % names.size()]
		slot += 1


## T-276: voz de cada caminhao (humano = descritor `voice`; bot = sorteio pela semente, igual ao cliente) e o diretor.
func _setup_voice() -> void:
	var voices: Array[String] = []
	for i in sim.trucks.size():
		voices.append(VoiceBank.bot_voice(seed_value, i))
	for p in order:
		var m: Member = members[p]
		var v: String = String(m.loadout.get("voice", VoiceBank.PLAYER_DEFAULT))
		if m.truck_idx >= 0:
			voices[m.truck_idx] = v if VoiceReady.selectable(v) else VoiceBank.PLAYER_DEFAULT   # T-461: so voz com audio
	voice = VoiceDirector.new()
	voice.setup(voices, seed_value, true, intro == DuelPlan.FULL)     # clientes filtram "Falas fortes"
	voice.drivers = drivers


## T-276: o jogador apertou o botao de voz (`slot` = "tap" ou VoiceBank.WHEEL). Recarga de 4 s aqui.
func request_voice(peer: int, slot: String) -> bool:
	if voice == null or state != Protocol.RoomState.RACING or not members.has(peer):
		return false
	var m: Member = members[peer]
	return m.truck_idx >= 0 and voice.request_player(m.truck_idx, slot, sim.time)


func apply_command(peer: int, tick: int, steer: float, throttle: float, brake: float, passing: bool, horn: bool = false) -> void:
	if not members.has(peer):
		return
	var m: Member = members[peer]
	if tick < m.ack_tick:
		return                                  # comando antigo/duplicado
	m.last_cmd = Commands.make(steer, throttle, brake, passing, horn)
	m.ack_tick = tick


## T-208: o jogador `peer` montou a corrida e esta pronto para ver a abertura.
func mark_loaded(peer: int) -> void:
	if members.has(peer):
		(members[peer] as Member).loaded = true


## Todos os jogadores conectados ja montaram a corrida?
func all_loaded() -> bool:
	for p in order:
		var m: Member = members[p]
		if m.connected and not m.loaded:
			return false
	return true


## Avanca a sala em tempo real (chamado todo frame pelo servidor).
func advance(delta: float) -> void:
	if state == Protocol.RoomState.COUNTDOWN:
		if loading:                     # T-208: espera todos montarem a corrida; o quadro que libera nao conta
			load_wait += delta
			if all_loaded() or load_wait >= Protocol.LOAD_WAIT_MAX:
				loading = false
				hold_first_frame = false        # este quadro (o do aviso a todos) ja e o "segurado"
			return
		if hold_first_frame:            # T-156: os clientes contam a partir do setup; o servidor, do quadro seguinte
			hold_first_frame = false
			return
		countdown -= delta
		if countdown <= 0.0:
			state = Protocol.RoomState.RACING
			_acc = 0.0
		return
	if state != Protocol.RoomState.RACING:
		return
	_acc += delta
	while _acc >= Protocol.SERVER_TICK and state == Protocol.RoomState.RACING:
		_acc -= Protocol.SERVER_TICK
		step_tick()


## Um tick da simulacao (30/s): comandos dos humanos, IA dos bots, fisica, colisao, chegada.
func step_tick() -> void:
	for p in order:
		var m: Member = members[p]
		if m.truck_idx >= 0 and not sim.trucks[m.truck_idx].is_bot:
			sim.set_command(m.truck_idx, m.last_cmd)
	for idx in drivers:
		sim.set_command(int(idx), (drivers[idx] as BotDriver).command_for(sim, int(idx), RaceSim.FIXED_DT))
	sim.step()
	var evs: Array[Dictionary] = sim.drain_events()
	if combo != null:                           # T-321: observador puro (nao muda a fisica); o rival reage ao combo
		evs.append_array(combo.step(sim, evs, RaceSim.FIXED_DT))
	events.append_array(evs)
	if voice != null:
		events.append_array(voice.step(sim, evs, RaceSim.FIXED_DT))   # T-276: (evento, fala, voz); nunca audio
	_track_damage_changes(evs)
	if end_timer < 0.0:
		for p in order:
			var m2: Member = members[p]
			if m2.truck_idx >= 0 and sim.trucks[m2.truck_idx].finish_position > 0 and not sim.trucks[m2.truck_idx].is_bot:
				end_timer = END_AFTER_FIRST_FINISH
				break
	elif end_timer > 0.0:
		end_timer -= RaceSim.FIXED_DT
	if sim.is_over() or (end_timer >= 0.0 and end_timer <= 0.0):
		_finish()


func _track_damage_changes(evs: Array[Dictionary]) -> void:
	for e in evs:
		match String(e["type"]):
			"truck":
				_mark_damage(int(e["a"]))
				_mark_damage(int(e["b"]))
			"traffic", "event_obstacle", "event_cone", "event_scrape", "event_plates":   # T-139: dano/carga dos eventos
				_mark_damage(int(e["truck"]))
			"overtake":                                  # T-621: a forced overtake costs a little cargo (PassKinds)
				if String(e.get("kind", "")) == "forced":
					_mark_damage(int(e["truck"]))


func _mark_damage(idx: int) -> void:
	if idx not in damage_updates:
		damage_updates.append(idx)


## Dano completo de um caminhao (enviado so quando muda).
func damage_of(idx: int) -> Dictionary:
	var t: TruckSim = sim.trucks[idx]
	var parts: Array = []
	for p in t.loadout:
		parts.append([String(p["id"]), float(p["dur"]), bool(p["broken"])])
	return {"idx": idx, "parts": parts, "systems": t.systems.duplicate(), "mass": t.mass, "penalty": t.cargo_penalty}


func _finish() -> void:
	if state == Protocol.RoomState.FINISHED:
		return
	state = Protocol.RoomState.FINISHED
	for p in order:
		var m: Member = members[p]
		if m.truck_idx < 0:
			continue
		var res: Dictionary = sim.result_for(m.truck_idx)
		res["persist_damage"] = int(rules["damage"]) == Protocol.DamageMode.REAL
		res["truck_idx"] = m.truck_idx
		res["parts_final"] = damage_of(m.truck_idx)
		if combo != null:                       # T-321: bonus de estilo (so na vitoria, com teto); cliente antigo ignora
			StyleCombo.apply_to_result(res, combo.best_of(m.truck_idx))
		results[p] = res


func snapshot() -> PackedByteArray:
	var acks: Array = []
	for i in sim.trucks.size():
		acks.append(0)
	for p in order:
		var m: Member = members[p]
		if m.truck_idx >= 0:
			acks[m.truck_idx] = m.ack_tick
	return Snapshot.pack(sim, acks)


func drain_events() -> Array[Dictionary]:
	var out: Array[Dictionary] = events.duplicate()
	events.clear()
	return out


func drain_damage_updates() -> Array[int]:
	var out: Array[int] = damage_updates.duplicate()
	damage_updates.clear()
	return out


## Dados para o cliente montar a corrida (mesma pista/semente/grid).
func race_setup() -> Dictionary:
	var grid: Array = []
	for i in sim.trucks.size():
		var entry: Dictionary = {"idx": i, "bot": sim.trucks[i].is_bot, "name": String(bot_names.get(i, "")), "peer": 0, "paint": "#e9eef5", "loadout": bot_loadouts.get(i, TruckConfig.basic_descriptor())}
		grid.append(entry)
	for p in order:
		var m: Member = members[p]
		var e: Dictionary = grid[m.truck_idx]
		e["peer"] = p
		e["name"] = m.name
		e["paint"] = m.loadout.get("paint", "#e9eef5")
		e["loadout"] = race_loadouts.get(m.truck_idx, m.loadout)   # T-600: o que o servidor simula (regra Desempenho)
	return {"seed": seed_value, "rules": race_rules if not race_rules.is_empty() else rules, "grid": grid, "countdown": countdown,
		"tick": sim.tick, "events": sim.track.events.to_array(), "lane_sections": sim.track.lane_sections,   # T-153: trechos de 2 faixas
		"intro": intro, "countdown_total": countdown_total,                      # T-156: abertura e relogio da largada
		"traffic_groups": traffic_groups}                                        # T-621: transito fixo do trecho ([] = nenhum)
