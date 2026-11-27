class_name RaceDemo
extends RefCounted
## Ferramenta de depuracao das capturas (nao entra no jogo normal). Argumentos depois de `--`:
##   --demo=lanes   o jogador toca a seta/troca sozinho (direita, direita, esquerda, esquerda...)
##   --demo=close   o rival comeca ao lado do jogador na faixa da direita; o jogador tenta ir para la
##   --demo=brake   acelera, buzina (1 a 2,5 s) e da uma freada forte de 4,5 a 7,5 s (T-144; use com --start-speed=28)
##   --demo=crash   carros do transito lentos na faixa do jogador; ele acelera e bate (T-141: arremesso, faiscas, pedacos)
##   --shots=PASTA  salva PNGs (troca de faixa e batida lateral) na PASTA
##   --cam=DZ,LAT,H,LDZ,LLAT,LH camera fixa relativa ao jogador (m): posicao (z a frente, lateral, altura) e alvo
##   --cam=top|high|side camera presa ao caminhao do jogador: de cima (30 m), bem alta (75 m) ou alta de lado (T-132)
##   --cam=wreck    T-183: camera normal ate a 1a batida; depois olha o carro acidentado mais recente (de tras e de lado)
##   --nohud        esconde o HUD e os botoes (capturas limpas; lido pela RaceScene3D)
##   --snap-every=S com --shots: tambem uma captura a cada S segundos (t01, t02...; placas e sinalizacao, T-130)
##   --burst=S      com --shots: aos S segundos, 2 capturas em quadros SEGUIDOS (roda_1, roda_2; rodas girando, T-133)
## Exemplo: godot --path game res://scenes/race/race3d.tscn -- --demo=close --shots=C:/tmp/capt

var mode: String = ""
var shot_dir: String = ""
var _taps: Array = []                  # [tempo da corrida (s), direcao]
var _queue: Array = []                 # [tempo real (s) para tirar, nome]
var _clock: float = 0.0
var _last_lane_changes: int = 0
var _last_close: float = -99.0
var _count: Dictionary = {}
var _cam: PackedFloat32Array = []
var cam_mode: String = ""              # top | high | side (T-132)
var _snap_every: float = 0.0
var _next_snap: float = 0.0
var _burst_at: float = -1.0
var _burst_left: int = 2
var _sim: RaceSim                      # --demo=crash: olha o transito para a captura "batida_antes" (T-152)


func _init(args: PackedStringArray) -> void:
	for a in args:
		if a.begins_with("--demo="):
			mode = a.substr(7)
		elif a.begins_with("--shots="):
			shot_dir = a.substr(8)
		elif a.begins_with("--cam="):
			if a.substr(6) in ["top", "high", "side", "wreck"]:
				cam_mode = a.substr(6)
			else:
				for v in a.substr(6).split(","):
					_cam.append(float(v))
		elif a.begins_with("--snap-every="):
			_snap_every = float(a.substr(13))
			_next_snap = _snap_every
		elif a.begins_with("--burst="):
			_burst_at = float(a.substr(8))
	if mode == "lanes":
		_taps = [[1.0, 1], [1.5, 1], [5.0, -1], [5.5, -1], [9.0, 1], [9.5, 1]]
	elif mode == "close":
		_taps = [[1.0, 1], [1.5, 1], [4.0, 1], [4.5, 1], [7.0, 1], [7.5, 1]]
	if shot_dir != "":
		DirAccess.make_dir_recursive_absolute(shot_dir)


## `--contract=ceramica`: contrato de teste com esse tipo de carga (para ver o aviso, o prazo e a perda de carga sem passar pelo Mercado).
## T-513 (depuracao/capturas): `--froute=r03` corre a rota de frete r03 como se o contrato dela tivesse sido aceito (trecho,
## hora/clima, transito, pista calibrada e musica). Devolve o trecho base (null = sem a flag ou rota inexistente).
static func fake_freight_route(args: PackedStringArray, gs: Node) -> RouteDef:
	for a in args:
		if a.begins_with("--froute="):
			var fr: FreightRouteDef = FreightRouteCatalog.find(a.substr(9))
			if fr == null or fr.route() == null:
				return null
			var base: RouteDef = load("res://data/routes/%s.tres" % fr.route_id) as RouteDef
			gs.set("pending_stage", null)
			gs.set("pending_contract", {"id": "demo_froute", "froute": String(fr.id), "route": String(fr.route_id), "origin": "Origem",
				"destination": "Destino", "cargo": "madeira", "weight_t": 4.0, "reward": base.freight, "fragility": 1.0, "trait": "normal",
				"needs": "any", "deadline_s": fr.deadline()})
			return base
	return null


static func fake_contract(args: PackedStringArray, route: RouteDef) -> Dictionary:
	for a in args:
		if a.begins_with("--contract="):
			var path: String = "res://data/cargo/%s.tres" % a.substr(11)
			if not ResourceLoader.exists(path) or route == null:
				return {}
			var c: CargoDef = load(path) as CargoDef
			var perishable: bool = c.trait_kind == &"perishable"
			return {"id": "demo", "route": String(route.id), "origin": "Origem", "destination": "Destino", "cargo": String(c.id),
				"weight_t": (c.weight_min_t + c.weight_max_t) * 0.5, "reward": Contracts.reward(route, c, (c.weight_min_t + c.weight_max_t) * 0.5),
				"fragility": c.fragility, "trait": String(c.trait_kind),
				"deadline_s": roundf(route.deadline() * (Contracts.PERISHABLE_DEADLINE if perishable else 1.0))}
	return {}


## Eventos de pista da corrida offline (T-139): os fixos da rota + o sorteio com uma semente nova a cada corrida.
##   --no-events                 pista livre
##   --event-seed=N              semente do sorteio (repete os mesmos eventos)
##   --event=TIPO[:FAIXAS][@Z][+COMPRIMENTO]  forca um evento no lugar dos da rota (pode repetir), ex.:
##       --event=accident:2-3@900   --event=works:3@700+170   --event=narrow:1@800
##   TIPO = accident | works | narrow; FAIXAS 1..3 (1 = esquerda); Z = inicio do afunilamento (m)
static func track_events(args: PackedStringArray, route: RouteDef, track: Track) -> TrackEvents:
	var seed_: int = randi()
	var forced: TrackEvents = null
	for a in args:
		if a == "--no-events":
			return TrackEvents.new()
		elif a.begins_with("--event-seed="):
			seed_ = int(a.substr(13))
		elif a.begins_with("--event="):
			if forced == null:
				forced = TrackEvents.new()
			forced.add(parse_event(a.substr(8)))
	if forced != null:
		return forced
	return route.build_events(track, seed_) if route != null else TrackEvents.new()


static func parse_event(s: String) -> Dictionary:
	var at: PackedStringArray = s.split("@")
	var head: PackedStringArray = at[0].split(":")
	var kind: String = head[0]
	var defaults: Dictionary = {"accident": [[2, 3], 110.0], "works": [[3], 170.0], "narrow": [[3], 420.0]}
	var d: Array = defaults.get(kind, [[3], 170.0])
	var lanes: Array = d[0]
	if head.size() > 1:
		lanes = []
		var ends: PackedStringArray = head[1].replace(",", "-").split("-")
		for l in range(int(ends[0]), int(ends[ends.size() - 1]) + 1):
			lanes.append(l)
	var z: float = 600.0
	var length: float = float(d[1])
	if at.size() > 1:
		var zl: PackedStringArray = at[1].split("+")
		z = float(zl[0])
		if zl.size() > 1:
			length = float(zl[1])
	return {"kind": kind, "z": z, "length": length, "lanes": lanes}


## `--decorated`: perfil de demonstracao (caminhao cheio de pecas, pintura, adesivos e luzes) gravado em
## user://demo_profile.json, nunca no perfil real. Chamar antes de montar a corrida.
## `--decorated --noparts`: o mesmo perfil de teste, mas so o caminhao de fabrica (aceita --body= e --cab=).
static func decorate_profile(gs: Node, args: PackedStringArray) -> void:
	if not ("--decorated" in args):
		return
	gs.save_path = "user://demo_profile.json"
	gs.new_profile()
	gs.profile["money"] = 900000
	gs.profile["fame"] = 500
	for a in args:                                   # T-485 capturas: foto e nome do Perfil (nome so na memoria)
		if a.begins_with("--profile-avatar="):
			ProfileInfo.set_avatar(gs.profile, a.substr(17))
		elif a.begins_with("--profile-name="):
			Settings.player_name = a.substr(15)
	if "--noparts" in args:                          # caminhao de fabrica, branco e sem adesivos (comparar o bau, T-136)
		for a in args:
			if a.begins_with("--body="):
				gs.profile["body"] = a.substr(7)
			elif a.begins_with("--cab="):
				gs.profile["cab"] = CabCatalog.normalize(a.substr(6))
		return
	# T-272 etapa 3: sem as pecas que sairam do jogo (asa dourada, mural raios, ornamentos, lanternas)
	for id in ["fb_wrap_chrome", "visor_lamp_row", "deck_led_box", "skirt_neon_twin", "rb_chrome", "mural_ryu_nami",
			"hub_gold", "grille_bars_led", "aux_round_lamps_pair", "rocket_led", "boxlight_dash_r", "boxlight_dash_l"]:
		var d: PartDef = gs.part(id)
		if d != null and gs.buy(d):
			gs.install(id)
	gs.profile["paint"] = "#ff2e88"
	gs.profile["light_pattern"] = "sequential"
	for a in args:                                   # --cab=chata / --body=leve / --parts=...: so no perfil demo
		if a.begins_with("--cab="):
			gs.profile["cab"] = CabCatalog.normalize(a.substr(6))
		elif a.begins_with("--body="):
			gs.profile["body"] = a.substr(7)
		elif a.begins_with("--parts="):                  # --parts=kw_bumper,fumi_wing: pecas a mais (medir custo, T-126)
			for pid in a.substr(8).split(","):
				var pd: PartDef = gs.part(pid)
				if pd != null and gs.buy(pd):
					gs.install(pid)
	gs.profile["decals"] = [
		{"id": "kanji_bakusou", "slot": "side_l", "x": -0.55, "y": 0.0, "size": 0.45, "color": "#f5cc5a"},
		{"id": "estrela", "slot": "side_r", "x": -0.55, "y": 0.0, "size": 0.4, "color": "#21e6ff"},
		{"id": "raio", "slot": "rear", "x": 0.0, "y": 0.0, "size": 0.7, "color": "#21e6ff"},
		{"id": "sol", "slot": "cab", "x": 0.0, "y": 0.1, "size": 0.5, "color": "#ffffff"}]


## Camera de depuracao (--cam=...): devolve true se assumiu a camera neste quadro.
func camera(cam: Camera3D, path: TrackPath, z: float, x: float = 0.0, length: float = Collision.LEN) -> bool:
	if cam_mode == "wreck":
		return _wreck_camera(cam, path)
	if cam_mode != "":
		_place_camera(cam, path, z, x, length)
		return true
	if _cam.size() < 6:
		return false
	var w: float = Track.ROAD_HALF_WIDTH_M
	cam.global_position = path.world_point(z + _cam[0], _cam[1] / w, _cam[2])
	cam.look_at(path.world_point(z + _cam[3], _cam[4] / w, _cam[5]), Vector3.UP)
	return true


## --cam=top|high|side: camera presa ao caminhao em (z, x), olhando o meio dele (alinhamento na faixa, T-132).
func _place_camera(cam: Camera3D, path: TrackPath, z: float, x: float, length: float) -> void:
	var mid: float = z + length * 0.5
	if cam_mode == "side":
		cam.global_position = path.world_point(mid - 4.0, x - 2.6, 11.0)
		cam.look_at(path.world_point(mid, x, 1.0), Vector3.UP)
		return
	var ahead: float = 0.0 if cam_mode == "top" else 30.0
	cam.global_position = path.world_point(mid + ahead, x, 30.0 if cam_mode == "top" else 75.0)
	cam.look_at(path.world_point(mid + ahead, x, 1.0), path.forward_at(mid + ahead))   # frente da pista para cima


## --cam=wreck (T-183): de tras e do lado de dentro da pista, olhando o carro acidentado mais recente.
func _wreck_camera(cam: Camera3D, path: TrackPath) -> bool:
	if _sim == null or _sim.traffic == null:
		return false
	var best: TrafficSim.Car = null
	for c in _sim.traffic.cars:
		if c.wrecked and (best == null or c.crash_t < best.crash_t):
			best = c
	if best == null:
		return false
	var r: Rect2 = Wreck.footprint(best)
	var cz: float = r.get_center().x
	var cx: float = r.get_center().y
	var side: float = -0.45 if cx > 0.0 else 0.45
	cam.global_position = path.world_point(cz - 19.0, cx + side, 3.4)       # ve o carro e o triangulo (9 m atras)
	cam.look_at(path.world_point(cz - 4.0, cx, 0.6), Vector3.UP)
	return true


## T-183: estado dos carros acidentados no console (antes/depois), uma linha por segundo.
func _print_wrecks() -> void:
	for k in _sim.traffic.cars.size():
		var c: TrafficSim.Car = _sim.traffic.cars[k]
		if c.wrecked:
			print("ACIDENTADO carro %d: z=%.1f x=%.2f giro=%.0f graus v=%.1f m/s ha %.1f s (caminhao em z=%.0f)" % [k, c.z, c.x,
				rad_to_deg(c.yaw), c.speed, c.crash_t, _sim.trucks[0].z])


func active() -> bool:
	return mode != ""


## Prepara o grid: no modo "close" o rival (indice 1) comeca ao lado do jogador, na faixa da direita.
func setup(sim: RaceSim) -> void:
	_sim = sim
	if mode == "crash" and sim.traffic != null and sim.traffic.cars.size() >= 3:
		var p: TruckSim = sim.trucks[0]
		var lane_t: int = clampi(p.lane - 1, 0, 2)             # faixa do jogador no indice do transito
		for k in 3:
			var c: TrafficSim.Car = sim.traffic.cars[k]
			c.z = p.z + p.length + 70.0 + k * 140.0
			c.lane = lane_t
			c.x = TrafficSim.LANES[lane_t]
			c.cruise = 9.0 if k != 1 else 6.0
			c.speed = c.cruise
			c.timer = 999.0
	if mode == "close" and sim.trucks.size() > 1:
		var r: TruckSim = sim.trucks[1]
		r.z = sim.trucks[0].z - 2.0
		r.lane = Lanes.LAST
		r.x = Lanes.X[Lanes.LAST]


## Comando do jogador no modo demo: acelera e toca as setas nos instantes combinados.
func command(race_time: float) -> Commands:
	var steer: float = 0.0
	for tap in _taps:
		if race_time >= float(tap[0]) and race_time < float(tap[0]) + 0.12:
			steer = float(tap[1])
	if mode == "brake":
		var braking: bool = race_time >= 4.5 and race_time < 7.5
		return Commands.make(0.0, 0.0 if braking else 1.0, 1.0 if braking else 0.0, false, race_time >= 1.0 and race_time < 2.5)
	return Commands.make(steer, 0.85, 0.0)


func on_event(e: Dictionary, player: int, race_time: float) -> void:
	if mode != "" and String(e["type"]) == "traffic" and int(e["truck"]) == player:     # T-152: quanto a batida custou
		print("BATIDA t=%.2f s zona=%s forca=%.1f m/s: %.0f -> %.0f km/h (penalidade %.0f%%)" % [race_time, String(e["zone"]),
			float(e["force"]), float(e.get("speed_before", 0.0)) * 3.6, float(e.get("speed_after", 0.0)) * 3.6, float(e.get("penalty", 0.0)) * 100.0])
	if shot_dir != "" and String(e["type"]) == "finish" and int(e["truck"]) == player:
		_queue.append([_clock + 0.9, "chegada"])
		return
	if shot_dir != "" and String(e["type"]) == "traffic" and int(e["truck"]) == player and race_time - _last_close >= 2.0:
		_last_close = race_time
		_queue.append([_clock + 0.1, "batida_a"])
		_queue.append([_clock + 0.22, "batida_b"])
		_queue.append([_clock + 0.6, "batida_c"])
		_queue.append([_clock + 1.0, "batida_d"])       # T-152: tranco acabou (velocimetro branco de novo)
		_queue.append([_clock + 2.5, "batida_e"])       # ... e voltando a acelerar
		return
	if shot_dir == "" or String(e["type"]) != "truck":
		return
	if int(e["a"]) != player and int(e["b"]) != player:
		return
	if race_time - _last_close < 3.0:
		return
	_last_close = race_time
	_queue.append([_clock + 0.05, "fechamento_a"])
	_queue.append([_clock + 0.5, "fechamento_b"])


## Chame todo quadro (depois de avancar a simulacao).
func update(viewport: Viewport, player_truck: TruckSim, dt: float) -> void:
	_clock += dt
	if mode == "crash" and _sim != null and _sim.traffic != null and floorf(_clock) != floorf(_clock - dt):
		_print_wrecks()
	if shot_dir == "":
		return
	if _snap_every > 0.0 and _clock >= _next_snap:
		_save(viewport, "t%02d" % roundi(_next_snap / _snap_every))
		_next_snap += _snap_every
	if _burst_at >= 0.0 and _clock >= _burst_at and _burst_left > 0:
		_burst_left -= 1                              # um por quadro: roda_1 e roda_2 sao quadros seguidos
		_save(viewport, "roda")
		print("RODA: velocidade %.1f m/s, dt %.4f s" % [player_truck.speed, dt])
	if mode == "crash" and _sim != null and _sim.traffic != null and _about_to_hit(player_truck):
		_save(viewport, "batida_antes")           # T-152: velocimetro logo antes da batida (uma por carro, ate 3)
	if _clock > 1.5 and not _count.has("largada"):
		_save(viewport, "largada")                # contagem regressiva: mostra o aviso da carga
	if player_truck.lane_changes != _last_lane_changes:
		_last_lane_changes = player_truck.lane_changes
		_queue.append([_clock + 0.05, "troca_a"])
		_queue.append([_clock + 0.35, "troca_b"])
		_queue.append([_clock + 0.65, "troca_c"])
	if player_truck.hard_braking and not _count.has("freada_marcada"):       # T-144: fumaca e marcas
		_count["freada_marcada"] = true
		_queue.append([_clock + 0.6, "freada_a"])
		_queue.append([_clock + 1.4, "freada_b"])
	if player_truck.horn and not _count.has("buzina_marcada"):
		_count["buzina_marcada"] = true
		_queue.append([_clock + 0.3, "buzina"])
	if player_truck.signal_dir != 0 and not _count.has("seta_%d" % _last_lane_changes):
		_count["seta_%d" % _last_lane_changes] = true
		_queue.append([_clock + 0.1, "seta"])
	var keep: Array = []
	for q in _queue:
		if _clock >= float(q[0]):
			_save(viewport, String(q[1]))
		else:
			keep.append(q)
	_queue = keep


## --demo=crash: um carro do transito na linha do caminhao a menos de ~0,25 s do nariz (so uma vez por aproximacao).
var _armed: bool = true
func _about_to_hit(t: TruckSim) -> bool:
	var near: bool = false
	for c in _sim.traffic.cars:
		var gap: float = c.z - (t.z + t.length)
		if absf(c.x - t.x) < (TruckSim.WIDTH_X + c.width_x) * 0.5 and gap > 0.0 and gap < maxf(t.speed - c.speed, 0.0) * 0.25:
			near = true
	var fire: bool = near and _armed
	_armed = not near
	return fire


## Agenda uma captura daqui a `delay` s (tempo real).
func queue_shot(name: String, delay: float) -> void:
	if shot_dir != "":
		_queue.append([_clock + delay, name])


## Captura avulsa (ex.: tela de pausa).
func snap(viewport: Viewport, name: String) -> void:
	if shot_dir != "":
		_save(viewport, name)


func _save(viewport: Viewport, name: String) -> void:
	var n: int = int(_count.get(name, 0)) + 1
	_count[name] = n
	if n > 3:
		return
	await RenderingServer.frame_post_draw
	var img: Image = viewport.get_texture().get_image()
	var path: String = "%s/%s_%d.png" % [shot_dir, name, n]
	img.save_png(path)
	print("CAPTURA: ", path)
