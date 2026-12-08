extends Node3D
## Corrida em 3D (plano B): liga a simulacao (a mesma do plano A) a uma apresentacao 3D com
## estrada em malha, caminhoes .glb PBR, transito, cidade e camera atras do jogador.
## Debug: -- --autoplay  --start=600 [--start-speed=20]  --touch  --shot (sem HUD de toque)

const FIELD_COLORS: Array[Color] = [Color("#e9eef5"), Color("#d1303f"), Color("#3a73d6"), Color("#3fb26f")]
## Cabine dos bots por posicao no grid (o 0 e o jogador). Antes da T-129: classica, aero, curta, chata;
## as cabines por codigo viraram a nova mais parecida (aero -> jac).
const RIVAL_CABS: Array[String] = ["chata", "jac", "curta", "chata"]
## Modelo de cada bot da corrida offline (indice = lugar no grid; o 0 e o jogador): baú leve, longo e a graneleira (T-145).
const RIVAL_BODIES: Array[String] = ["base", "leve", "longo", "graneleira"]
## Modelos que podem ser sorteados para os bots e para o rival sem caminhao fixo (RivalDef.body = ""), T-218:
## os de sempre + os 5 caminhoes de homenagem. Forcar nas capturas: -- --rival-body=pinkbox
const RIVAL_POOL: Array[String] = BodyDef.BOT_POOL

var sim: RaceSim
var path: TrackPath
var player: int = 0
var input := LocalInput.new()
var _acc: float = 0.0
var _prev: Array[Vector2] = []            # (z, x) do tick anterior, por caminhao
var _trucks: Array[TruckNode] = []
var _bots: Array[BotDriver] = []
var _cam: Camera3D
var _traffic3d: Traffic3D
var _plates: LicensePlates            # placas de todos os veiculos (uma chamada de desenho)
var _hud: RaceHud
var _fx: Fx3D
var _autoplay: bool = false
var _countdown: float = 3.0
var _stage_def: StageDef = null                  # T-370: a fase (musica, duracao, pista calibrada); null fora da campanha
var _froute: FreightRouteDef = null              # T-513: a rota de frete do contrato (musica, hora/clima, transito, pista calibrada)
var _steer_smooth: float = 0.0
var _cargo_notice: Array[String] = []
var _lights_state: bool = true
var _mural_glow_state: float = -1.0
var _cinema := RaceCinema.new()         # cortes de camera da largada/chegada e clarao do tunel
var _finish_slam := FinishSlam.new()     # T-414: CHROME RACE FINISH (race_finish), no instante em que o caminhao cruza a linha
var _start_sound := RaceStartSound.new() # T-414: CHROME RACE START (race_start), a batida metalica cai no VAI (contagem em zero)
var _final_result: Dictionary = {}     # resultado fixado no instante em que a corrida acaba
var _debug_start: bool = false         # T-328: corrida de depuracao com --start= (nao vira recorde)
const END_SCREEN_DELAY: float = 2.6    # tempo do corte e do banner de chegada antes da tela de resultado
var _hud_layer: CanvasLayer             # HUD + botoes de toque (some na pausa para o menu nao ficar por cima deles)
var _demo: RaceDemo                    # capturas/depuracao (--demo=, --shots=)
var _cine: Object                      # T-515: modo cinema (so build de depuracao com --cinema=; CinemaHook)
var _over_time: float = 0.0          # tempo desde que a corrida acabou (atrasa a tela de tempo esgotado)
const TIMEOUT_SCREEN_DELAY: float = 1.8
var _shake: float = 0.0
var _was_escaping: bool = false         # curva rapida demais (T-132): vibra uma vez ao escapar
var _was_warn_full: bool = false
var _result_shown: bool = false
var _fps_printed: bool = false
var _debug_events: bool = false
var gs: Node
var route: RouteDef
var _pause_layer: CanvasLayer
var _pause_root: Control
var _fps_log: bool = false
var _fps_t: float = 0.0
var _fps_n: int = 0
var _fps_max_calls: int = 0           # --fps-log: maior numero de chamadas de desenho no periodo (batidas, T-141)
var _fps_age: float = 0.0              # s desde o 1o quadro (--fps-log: picos so depois de carregar)
var _pause_first: Button
var _touch: TouchControls            # T-362: controles na tela (pedais); visiveis conforme o ultimo dispositivo
var _hint: ControlsHint              # T-362: dica de controles na contagem (3 primeiras corridas)
var _coach: RaceCoach                # T-630: tutorial guiado da corrida (1a corrida, depois do GO)
var _warm: ShaderWarmup              # T-362: pre-aquecimento dos shaders na abertura/contagem (sem travadinha na corrida)
var _audio: RaceAudio
var _rival_audio: Array[EngineAudio] = []
var _prev_passing: bool = false
var online: bool = false
var sync: ClientSync
var _rival_idx: Array[int] = []
var _cmd_acc: float = 0.0
var _auto_driver: BotDriver
var tod: TimeOfDay
var climate: String = ""                # T-354: RaceClimate desta corrida (night, night_rain, day, dusk)
var rain: bool = false                  # T-354: chuva nesta corrida (clima "noite com chuva" ou a opcao Chuva)
var _tunnel: Tunnel3D
var _speed_fx: SpeedFx
var _scrape_t: float = 0.0
var _brake_fx: BrakeFx                  # T-144: fumaca dos pneus e marcas no asfalto na freada forte
var _truck_sfx: Array[TruckSfx] = []    # T-144: buzina e freio de cada caminhao (os outros com volume pela distancia)
var _turn_audio: TurnSignalAudio         # T-170: som da seta do jogador
var _horns: Array[String] = []          # som de buzina de cada caminhao (peca instalada ou a basica)
var _sound_loadouts: Dictionary = {}    # T-173: indice -> descritor (motor/turbo/escape) dos outros jogadores online
var _was_hard_braking: bool = false
var _impact: ImpactFx                   # T-141: faiscas, pedacos, chacoalhada e tremor das batidas
var _rail: Railway3D                    # T-154: ferrovia e trens
var _speed_blur: SpeedBlur               # T-189: borrao de velocidade (Ultra, opcional; null = desligado)
var _life: RaceLife                      # T-189: vida do cenario (so visual; null = Settings.fx_life desligado)
var _rain_fx: RainFx                     # T-189: spray atras dos caminhoes, respingos e som da chuva (null = sem chuva)
var _storm: RainStorm                    # T-380: raios, trovao, gotas na lente/para-brisa e limpador (so apresentacao)
var _intro: DuelIntro                   # T-156: abertura "frente a frente" (so apresentacao)
var _sun: DirectionalLight3D            # T-204: a abertura apaga o sol/lua enquanto o estudio esta na tela
var _nohud: bool = false
var _hud_demo: bool = false             # T-202: --hud-demo
var _net_racing: bool = false           # online: o servidor ja largou (s_state RACING)
var _freecam: Freecam                   # T-181: camera livre de exploracao (null = indisponivel; nunca online)
var _camv: RaceCamView                  # T-198: cameras da corrida (C) e retrovisor (R); so apresentacao, local
var _load_frames: int = 0               # T-208: quadros desde o fim do _ready (picos no log LOAD_T208)
var _headless: bool = DisplayServer.get_name() == "headless"
var _toll3d: TollPlaza3D                # T-207: praca de pedagio (cancelas e luz que segue o jogador)
var _feel: RaceFeel                     # T-219: peso do caminhao (balanco, emendas, congelamento, vibracao, sons)
var _drawn: Array[Vector2] = []         # T-198: (z, x) interpolados de cada caminhao no ultimo quadro (cameras sem tranco)
var _amb: RouteAmbience                 # T-217: outra pista, muros de pedra, marcos da rota (so visual)
var _vis_t: float = 0.0                 # T-217: relogio do cenario vivo (para na camera livre e na pausa)
var _exposure: ExposureAdapt            # T-217: adaptacao do olho na boca dos tuneis (PC Forward+; null = celular)
var _world_env: Environment
var _voice: VoiceRace                   # T-276: vozes dos rivais e botao de voz (V / botao VOZ)
var _rival_wanted: int = 0              # T-394: nivel pedido do caminhao do rival (RivalAppearance.duel_context)
var _dopamine: RaceDopamine             # T-321: combo de estilo, pausa dramatica e vibracao (so apresentacao)
var _cinematic: RaceCinematic           # T-606: momentos cinematograficos (corrida_cinematica; so imagem e som)
var _intense: RaceIntense               # T-606: tipos de ultrapassagem, pressao e vacuo (corrida_intensa)
var _replay: RaceReplay                 # T-611: replay de 8 s do melhor momento na tela de resultado (corrida_cinematica)
var _fov_punch: float = 0.0             # T-321: graus tirados do FOV neste quadro (soco da pausa dramatica)
var _cockpit: CockpitGlue               # T-325: camera de dentro da cabine (F / botao do volante); so apresentacao, local
# T-462: the build runs in steps (StagedBuild); these were the locals of the one long _ready they share
var _staged: StagedBuild
var _building: bool = false             # staged build (or its shader warm-up under the loading screen) still running
var _bq: int = 0
var _bscenery: StringName = &"city"
var _bworld: Dictionary = {}
var _btunnels: Array[Vector2] = []
var _bbridges: Array[Vector2] = []
var _brid: String = ""
var _broad: RoadMesh
var _bzone: Vector2 = Vector2.ZERO
var _bsigns: RoadSigns
var _bover_out: Array = []
var _buniq_z: float = -1.0
var _bcity: CityBuilder
var _bscenic: ScenicStretch
var _bpower: PowerLines3D
var _bside: Roadside3D
var _bopp: OppositeRoad3D                # T-462: the other carriageway, geometry started with the road


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS     # recebe o botao de pausa mesmo pausado
	_built("cena_carregada", 0.06)            # T-208: cronometro do carregamento (LOAD_T208)
	gs = get_node("/root/GameState")
	RaceDemo.decorate_profile(gs, OS.get_cmdline_user_args())
	_cine = CinemaHook.create(self, "race")          # T-515: gravacao de video (null no jogo normal)
	if _cine != null:
		_cine.call("prepare", gs)
	route = gs.pending_route
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--route="):
			route = load("res://data/routes/%s.tres" % a.substr(8)) as RouteDef
	var demo_fr: RouteDef = RaceDemo.fake_freight_route(OS.get_cmdline_user_args(), gs)   # T-513: --froute=rNN
	if demo_fr != null:
		route = demo_fr
	online = not Net.pending_setup.is_empty() and Net.online
	if online:
		route = load("res://data/routes/%s.tres" % Net.pending_setup["rules"]["route"]) as RouteDef
		sync = ClientSync.new()
		sync.setup(Net.pending_setup, Net.pending_truck)
		sim = sync.sim
		player = Net.pending_truck
	else:
		_stage_def = _load_stage_def()                  # T-370: campanha = pista calibrada para a musica da fase
		if _stage_def != null:
			route = RouteStretch.extended(route, _stage_def.extra_length_m, _stage_def.time_limit())
		else:
			_froute = FreightRace.route_for(gs, route, _quick())   # T-513: frete = pista calibrada para a musica da rota
			if _froute != null:
				route = _froute.race_route()
				print("FRETE_T513 rota=%s trecho=%s km=%.2f musica=%s (%s) clima=%s transito=%d" % [_froute.id, _froute.route_id,
					route.length_m() / 1000.0, _froute.music.get_file() if _froute.has_music() else "-", _froute.stage_time_text(),
					_froute.climate_id(), route.traffic])
		var track: Track = route.build_track() if route != null else Track.make_test_track()
		if "--no-sections" in OS.get_cmdline_user_args():  # T-153 depuracao: pista sem os trechos de 2 faixas (medir custo)
			track.set_lane_sections([])
		if "--no-toll" in OS.get_cmdline_user_args():     # T-207 depuracao: sem a praca de pedagio nova (comparar e medir)
			track.set_toll(-1.0)
		track.events = RaceDemo.track_events(OS.get_cmdline_user_args(), route, track)   # T-139 (--event=, --no-events)
		var density: int = route.traffic if route != null else TrafficSim.Density.NORMAL
		var fake: Dictionary = RaceDemo.fake_contract(OS.get_cmdline_user_args(), route)
		if not fake.is_empty():
			gs.pending_contract = fake
		sim = RaceSim.new(track, density)
		sim.set_traffic_groups(RaceAISetup.fixed_traffic(route))   # T-621: fixed traffic of the stretch (ritmo_disputa)
		sim.freight = route.freight if route != null and not _quick() else EcoGame.quick_freight()   # T-354 (T-434: 1.500 na curva nova)
		if not gs.pending_contract.is_empty():         # contrato do Mercado: o valor dele e o frete da corrida
			sim.freight = int(gs.pending_contract["reward"])
		sim.deadline = Contracts.deadline_of(gs.pending_contract) if not gs.pending_contract.is_empty() else 0.0   # T-354
		_cargo_notice = _build_cargo_notice(gs.pending_contract)
		if sim.deadline <= 0.0 and route != null and not _quick():   # T-354: corrida rapida continua sem prazo
			sim.deadline = route.deadline()
		if sim.deadline > 0.0:
			sim.deadline += track.events.time_allowance()     # T-139: o prazo estica com os eventos de pista
	path = TrackPath.new(sim.track, ArrivalLayout.runout(String(route.id) if route != null else ""))   # T-195: a estrada segue depois da chegada
	_bq = int(Settings.quality)
	MeshyProps3D.prefetch(String(route.id) if route != null else "")   # T-427: models load on a thread meanwhile
	UltraLook.apply_viewport(get_viewport(), _bq)    # escala 3D e antisserrilhado (T-189: FSR2 nativo no Ultra)
	tod = _resolve_time_of_day()
	_bscenery = route.scenery if route != null else &"city"
	_btunnels = route.tunnels if route != null else ([] as Array[Vector2])
	_bbridges = route.bridges if route != null else ([] as Array[Vector2])   # T-153
	if sim.track.lane_sections.is_empty():
		_bbridges = []
	_brid = String(route.id) if route != null else ""
	_staged = _build_steps()
	_building = StagedBuild.wanted(get_tree(), online, OS.get_cmdline_user_args())
	if not _building:
		_staged.run_all()                              # tests, headless, online, no loading screen: as before
		_finish_build()
		return
	process_mode = Node.PROCESS_MODE_DISABLED        # T-462: nothing of the half-built race runs between the steps
	_run_staged.call_deferred()


## T-462: the build steps (they were one long _ready). Same code and order; the fractions are the old progress marks.
func _build_steps() -> StagedBuild:
	var sb := StagedBuild.new()
	sb.on_step = func(step: String, f: float) -> void: _built(step, f)
	sb.add("ceu_e_estrada", 0.2, _b_road)
	sb.add("c_ponte_mobilia", 0.21, _b_furniture)
	sb.add("c_placas_kit", 0.22, _b_signs)
	sb.add("c_eventos_pedagio_tunel", 0.26, _b_events_toll_tunnel)
	sb.add("c_ferrovia", 0.31, _b_rail)
	sb.add("c_viaduto", 0.33, _b_overpass)
	sb.add("c_scenic", 0.46, _b_scenic)
	sb.add("c_cidade", 0.47, _b_city)
	sb.add("c_postes", 0.48, _b_power)
	sb.add("c_beira_estrada", 0.54, _b_roadside)
	sb.add("c_pessoas", 0.55, func() -> void: PeopleKit.populate(self, path, _brid, tod))   # T-186: pedagio e viaduto
	sb.add("c_pessoas_ambiente", 0.67, _b_ambience)
	sb.add("cenario", 0.69, _b_meshy)
	sb.add("c_vida_fx_transito", 0.71, _b_life_fx_traffic)
	sb.add("caminhoes_e_transito", 0.86, _b_field)
	sb.add("camera_hud_toque", 0.93, _b_camera_hud)
	sb.add("audio", 0.96, _setup_audio)
	sb.add("abertura_montada", 0.99, _b_intro)
	return sb


## T-462: staged build under the loading screen: a few steps per frame (the screen animates and shows the real
## progress), then the shaders are warmed behind the opaque screen (ShaderWarmup, load mode) and only then the race
## starts running and the fader opens. Never hangs: a step that fails ends the build like the synchronous one would.
func _run_staged() -> void:
	while not _staged.done():
		_staged.run_frame()
		await get_tree().process_frame
		if not is_inside_tree():
			return
	_finish_build()
	if _warm != null and is_instance_valid(_warm):
		_warm.load_mode = true
		_warm.process_mode = Node.PROCESS_MODE_ALWAYS
		while is_instance_valid(_warm) and _warm.running() and _warm.held_s < ShaderWarmup.LOAD_MAX_S:
			SceneFader.report(get_tree(), 0.99)
			await get_tree().process_frame
			if not is_inside_tree():
				return
		if is_instance_valid(_warm):
			_warm.load_mode = false                  # (cap reached: the rest goes on with small batches in the opening)
		LoadClock.mark("aquecimento_na_tela")
	process_mode = Node.PROCESS_MODE_ALWAYS
	_building = false


## T-462: the first frame of the race starts rendering (LOAD_T208: process time vs render time of that frame).
func _on_first_pre_draw() -> void:
	LoadClock.mark("1o_quadro_antes_render")


## T-462: true while the staged build (or its shader warm-up) still runs; the fader waits for it.
func is_building() -> bool:
	return _building


func _b_road() -> void:
	var world: Dictionary = WorldEnv.create(self, false, tod, _bscenery == &"mountain")
	_bworld = world
	_sun = world.get("sun") as DirectionalLight3D
	RouteAmbience.prepare(path, _brid, _bscenery, _btunnels, _bbridges)   # T-217
	var road := RoadMesh.new()
	_broad = road
	add_child(road)
	road.bridges = _bbridges
	var zone: Vector2 = ScenicZone.zone(_brid, path.track.length_m)   # T-188
	_bzone = zone
	road.bare = zone
	if zone.y >= path.track.length_m - 1.0:
		road.bare = Vector2(zone.x, path.end_m() + 1.0)   # T-195: o TerrainPatch tambem cobre a continuacao
	road.soft_spec = not UltraLook.active(_bq)        # T-195: sem pontos brilhantes no asfalto molhado
	road.begin_build(path, _bscenery, tod, _btunnels)   # T-462: geometry on a worker thread; nodes in _b_ambience
	var opp: OppositeLayout = OppositeLayout.of(path)
	if opp != null and not "--no-opp-road" in OS.get_cmdline_user_args():   # T-462: the other carriageway too
		_bopp = OppositeRoad3D.new()
		_bopp.name = "OppositeRoad"
		_bopp.begin_build(opp, tod, _bq, road.soft_spec)


func _b_furniture() -> void:
	if not _bbridges.is_empty():
		var structures := SectionStructures3D.new()  # T-153: pilares, longarinas e cabeceiras da ponte
		add_child(structures)
		structures.build(path, _bbridges, tod)
	var furniture := RoadFurniture.new()
	add_child(furniture)
	furniture.zone = _bzone
	furniture.build(path, _bscenery, tod, _btunnels, route.places if route != null else PackedStringArray())


func _b_signs() -> void:
	var signs := RoadSigns.new()                  # T-130: limites, avisos, chevrons, km, saida, tunel, pedagio
	_bsigns = signs
	add_child(signs)
	signs.build(path, _bscenery, tod, _btunnels, route.places if route != null else PackedStringArray(), _brid)
	var kit := KitProps3D.new()                   # T-146: outdoors e muros listrados nas bocas dos tuneis
	add_child(kit)
	kit.build(path, _bscenery, tod, _btunnels)


func _b_events_toll_tunnel() -> void:
	var events3d := TrackEvents3D.new()           # T-139: acidente, obras, estreitamento (mesma lista da simulacao)
	add_child(events3d)
	events3d.build(path, tod)
	if TollPlaza3D.enabled(sim.track):             # T-207: praca de pedagio (ilha central, 2 passagens, luzes)
		_toll3d = TollPlaza3D.new()
		add_child(_toll3d)
		_toll3d.build(path, tod, _bq)
	_tunnel = Tunnel3D.new()
	_tunnel.glare_peak = lerpf(0.35, 1.6, tod.day_amount)   # T-217: brilho da saida visto de dentro
	_tunnel.tod = tod
	_world_env = _bworld["env"] as Environment
	add_child(_tunnel)
	_tunnel.build(path, _btunnels, _bscenery, _bworld["sun"], _bworld["env"])


func _b_rail() -> void:
	var lane_signals := TunnelSignals3D.new()      # T-164: seta verde / X vermelho por faixa, ligados aos eventos
	add_child(lane_signals)
	lane_signals.build(path, _btunnels, tod)
	_tunnel.exited.connect(func() -> void:
		_cinema.tunnel_flash(tod.day_amount)
		_demo.queue_shot("saida_tunel", 0.12))
	_rail = Railway3D.new()                        # T-154: ferrovia ao lado da pista, viadutos e trens (so visual)
	add_child(_rail)
	_rail.build(path, _brid, _bscenery, tod)


func _b_overpass() -> void:
	_bover_out = OverpassLayout.keep_out(path, _brid) if Overpass3D.enabled() else []   # T-164
	var over := Overpass3D.new()                   # T-164: viaduto rodoviario cruzando por cima (Ponte A)
	add_child(over)
	over.build(path, _brid, tod, -1.2 - RoadMesh.deck_height(_bscenery), _rail.lines)


func _b_scenic() -> void:
	var rid: String = _brid
	_buniq_z = -1.0                                # T-193: the "only one car" (parked once per race, scenery only)
	if UniqueCar.enabled():
		var busy: Array[Vector2] = []
		for t in _btunnels + _bbridges:
			busy.append(Vector2(t.x, t.x + t.y))
		for o in OverpassLayout.for_route(rid):
			busy.append(Vector2(float(o["z"]), float(o["z"])))
		if CutLayout.of(path) != null:                 # T-217: not in a stone-wall cut
			busy.append_array(CutLayout.of(path).spans())
		_buniq_z = UniqueCar.spot_z(sim.track, rid, busy)
		if DanchiLayout.of(path) != null:              # T-217: no apartment block on the unique car's lot
			DanchiLayout.of(path).clear_around(_buniq_z, 30.0)
		var spot: Array = UniqueCar.SPOTS.get(rid, UniqueCar.DEFAULT_SPOT)
		_bover_out = _bover_out + UniqueCar.keep_out(path, _buniq_z, float(spot[1]) * float(spot[2]))
	_bcity = CityBuilder.new()
	_bcity.keep_out = RailwayLayout.keep_out(_rail.lines) + _bover_out
	_bscenic = ScenicStretch.new()                 # T-188: terreno, montanhas em camadas, quarteiroes, floresta
	add_child(_bscenic)
	_bscenic.build(path, rid, _bscenery, tod, _bzone, _bcity.keep_out, true)   # T-462: terrain grid on a worker


func _b_city() -> void:
	_bcity.zone = _bzone
	add_child(_bcity)
	_bcity.build(path, 21, _bscenery, tod)


func _b_power() -> void:
	if _bscenery == &"city" and _bzone.y > _bzone.x:      # T-193: far block of towers (docs/Modelos/Cidade)
		CityModels.add_skyline(_bscenic, path, tod, _bcity.keep_out)
	if _buniq_z >= 0.0:
		var uniq := UniqueCar.new()
		add_child(uniq)
		uniq.build(path, _brid, tod, _buniq_z, _bscenic.field)
	_bpower = PowerLines3D.new()                   # T-163: postes de energia com fios (montanha, litoral)
	add_child(_bpower)
	_bpower.keep_out = _bover_out
	_bpower.build(path, _brid, _bscenery, tod, _btunnels)


func _b_roadside() -> void:
	var side := Roadside3D.new()
	_bside = side
	add_child(side)
	side.overpass_out = _bover_out
	side.bridges = _bbridges
	side.pole_runs = PowerLineLayout.corridors(_bpower.poles)
	side.rails = _rail.lines                       # T-186: bosques fora da ferrovia, semente pela rota
	side.route_seed = _brid.hash()
	side.field = _bscenic.field                    # T-188: arvores e pedras sobre o terreno novo
	if path.end_m() > path.track.length_m + 1.0:      # T-195: cidade destino depois da chegada (so visual)
		var arrival := ArrivalCity.new()
		add_child(arrival)
		arrival.build(path, _brid, _bscenery, tod, _bcity.keep_out, side)
	side.left_taken = _bsigns._taken               # T-217: the green signs that move left keep clear of these
	side.build(path, _bscenery, tod, _btunnels)


func _b_ambience() -> void:
	_broad.finish_build()                          # T-462: the road geometry computed meanwhile becomes nodes here
	_bscenic.finish_build()                        # T-462: and the terrain grid
	_amb = RouteAmbience.new()                     # T-217: outra pista com transito, muros de pedra, marcos da rota
	_amb.pre_road = _bopp
	add_child(_amb)
	_amb.build(path, _brid, _bscenery, tod, _bq, _bscenic.field, func() -> float: return _vis_t, _broad.soft_spec,
		route.places if route != null else PackedStringArray(), _btunnels)


func _b_meshy() -> void:
	if MeshyProps3D.enabled():                     # T-427: Meshy signs and stage objects (after the rest: keeps clear of it)
		var meshy := MeshyProps3D.new()
		add_child(meshy)
		meshy.build(path, self, {"route_id": _brid, "kind": _bscenery, "tod": tod, "quality": _bq, "tunnels": _btunnels,
			"bridges": _bbridges, "field": _bscenic.field, "overpass_out": _bover_out + RailwayLayout.keep_out(_rail.lines),
			"pole_runs": _bside.pole_runs, "wire_lane": _bside.wire_lane, "places": route.places if route != null else PackedStringArray()})


func _b_life_fx_traffic() -> void:
	if RaceLife.enabled():                         # T-189: vento, passaros, fumaca, insetos, sombras de nuvem
		_life = RaceLife.new()
		add_child(_life)
		_life.build(path, _brid, _bscenery, tod, _bq, _bside, _btunnels, _bbridges, _bscenic.field, _bzone, _rail)
	_fx = Fx3D.new()
	add_child(_fx)
	_brake_fx = BrakeFx.new()
	add_child(_brake_fx)
	_plates = LicensePlates.new()
	add_child(_plates)
	_plates.set_level(AtlasQuads.level_for(tod))
	_traffic3d = Traffic3D.new()
	add_child(_traffic3d)
	_traffic3d.setup(path, sim.traffic, _plates)


func _b_field() -> void:
	if online:
		_spawn_field_online()
		_connect_net()
	else:
		_spawn_field()


func _b_camera_hud() -> void:
	var q: int = _bq
	var world: Dictionary = _bworld
	var tunnels: Array[Vector2] = _btunnels
	_impact = ImpactFx.new()
	add_child(_impact)
	var lens: Array[float] = []
	for t in sim.trucks:
		lens.append(t.length)
	_impact.setup(_fx, _trucks, lens, _traffic3d)
	_impact.sim = sim
	_feel = RaceFeel.new()
	add_child(_feel)
	_feel.setup(path, sim.trucks.size(), player, online, RoadMesh.deck_height(_bscenery) > 0.0, _bbridges)
	_cam = Camera3D.new()
	_cam.fov = 62.0
	_cam.near = 0.2
	_cam.far = BackdropKit.CAMERA_FAR if BackdropKit.mountains_available() else 900.0   # T-179: montanhas a 1-6 km
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--view-far="):              # depuracao T-179: comparar o custo (antes era 900)
			_cam.far = float(a.substr(11))
	add_child(_cam)
	_cam.make_current()
	_freecam = Freecam.attach(self, path, _cam, route, tod, online)    # T-181: F1 / --freecam / botao da pausa
	_speed_blur = SpeedBlur.attach(_cam, q, Settings.fx_motion_blur)
	if _life != null:
		_life.attach_camera(_cam)
	if rain:                                       # T-354: chuva do clima (ou da opcao Chuva)
		_rain_fx = RainFx.new()
		_rain_fx.with_sound = false                  # T-380: o som da chuva fica com a RainStorm
		add_child(_rain_fx)
		_rain_fx.setup(_trucks, _cam, tod, q)
	_speed_fx = SpeedFx.new()
	add_child(_speed_fx)
	var streaks := LightStreaks.new()
	streaks.rain_on = rain                       # T-354: gotas do clima
	add_child(streaks)
	streaks.setup(path, tod, _trucks, player, _traffic3d, func(i: int) -> float: return sim.trucks[i].speed, _cam)
	var layer := CanvasLayer.new()
	layer.layer = 5
	layer.scale = Vector2(2, 2)          # HUD e toque desenhados em 480x270
	add_child(layer)
	_hud_layer = layer
	if rain:                                       # T-380: tempestade (raios, trovao, gotas, limpador) por baixo do HUD
		var wet_layer := CanvasLayer.new()
		wet_layer.name = "RainLayer"
		wet_layer.layer = 4
		add_child(wet_layer)
		_storm = RainStorm.new()
		add_child(_storm)
		_storm.cockpit = func() -> bool: return _cockpit != null and _cockpit.used
		_storm.speed_of = func() -> float: return sim.trucks[player].speed if sim != null else 0.0
		_storm.setup(self, wet_layer, tod, q)
	_cinema.build(self)
	_hud = RaceHud.new()
	_hud.bind(sim, player)
	layer.add_child(_hud)
	var event_hud := EventHud.new()                 # T-139: avisos de acidente / obras / estreitamento
	event_hud.bind(sim, player)
	layer.add_child(event_hud)
	_hud.event_hud = event_hud                      # T-202: the HUD layout places the warnings
	event_hud.alert_shown.connect(func(_kind: int) -> void:
		_audio.event_alert()
		Haptics.pulse(60))
	var args: PackedStringArray = OS.get_cmdline_user_args()
	_autoplay = "--autoplay" in args
	if "--play-signature" in args:                   # T-414: ouvir a assinatura sonora (so depuracao; nada mais muda)
		ChromeSignature.play()
	_debug_events = "--debug-events" in args
	_demo = RaceDemo.new(args)
	if not online:
		_demo.setup(sim)
		_hud_demo = HudDemo.wanted(args)                # T-202: damaged truck + signal on (screenshots)
		if _hud_demo:
			HudDemo.damage(sim.trucks[player])
		for k in sim.trucks.size():
			_prev[k] = Vector2(sim.trucks[k].z, sim.trucks[k].x)
	var v0: float = 30.0
	for a in args:
		if a.begins_with("--start-speed="):            # depuracao: velocidade inicial com --start (m/s)
			v0 = float(a.substr(14))
	_nohud = "--nohud" in args
	if _nohud:
		layer.visible = false
	for a in args:
		if a.begins_with("--start="):
			var z0: float = float(a.substr(8))
			for k in sim.trucks.size():
				sim.trucks[k].z = z0 - float(k) * 14.0
				sim.trucks[k].speed = v0
				_prev[k] = Vector2(sim.trucks[k].z, sim.trucks[k].x)
			_countdown = 0.0
			_debug_start = true
	_touch = TouchControls.new()                     # T-362: sempre existe; so aparece se o ultimo dispositivo foi toque
	_touch.target = input
	if "--no-touch" in args:                          # T-202: --no-touch = PC layout in screenshots
		_touch.force = InputDevice.Overlay.NEVER
	elif "--touch" in args or gs.profile.get("force_touch", false):
		_touch.force = InputDevice.Overlay.ALWAYS
	layer.add_child(_touch)
	_touch.tapped.connect(_on_touch_tap)
	_touch.held.connect(_on_touch_hold)
	var touch: bool = _touch.active
	_hud.touch_layout = touch
	_camv = RaceCamView.new()
	add_child(_camv)
	_camv.anchor_node = _trucks[player]
	_camv.setup(path, sim.track.events, tunnels, _brid, layer, self,
			HudLayout.M, q, touch, world["env"])     # T-202: mirror at the top centre (the clocks went to the right)
	_hud.cam_button = _camv.button
	_hud.mirror = _camv.mirror
	_camv.layout(get_viewport().get_visible_rect().size.x / 2.0)
	RearMirror.hide_from_mirror(_cam)              # chuva, folhas e borrao presos na camera nao aparecem no espelho
	get_viewport().size_changed.connect(_on_view_resized)
	_setup_cockpit(q, world["env"])
	_build_pause_menu()
	_setup_auto_throttle(args)                      # T-465: before the hint (it says AUTO on the throttle row)
	_hint = ControlsHint.for_race(layer, _touch, _debug_start or _demo.active() or "--autoplay" in args or _cine != null)
	_setup_coach(layer, args)
	_warm = ShaderWarmup.start(self)
	_fps_log = "--fps-log" in args
	if PerfProbe.enabled():                      # T-289: medidor de desempenho (APK de teste; so le o motor)
		var probe := PerfProbe.new()
		probe.name = "PerfProbe"
		probe.route_id = _brid
		probe.time_id = String(tod.id) if tod != null else ""
		probe.extra = {"Caminhoes na pista": sim.trucks.size(), "Online": online}
		probe.phase_fn = func() -> String:
			if (_intro != null and _intro.running()) or _countdown > 0.0:
				return "abertura"
			return "fim" if sim.is_over() else "corrida"
		add_child(probe)
	if _fps_log:
		_print_surface_budget()
	if "--paused" in args:                       # depuracao: abre ja na tela de pausa (capturas)
		_toggle_pause.call_deferred()
		if "--pause-options" in args:            # T-336 capturas: as opcoes abertas na pausa
			_pause_options.call_deferred()
		for a in args:                           # T-362 capturas: --pause-review=keyboard|gamepad|touch (Rever controles)
			if a.begins_with("--pause-review="):
				var kind: int = InputDevice.IDS.find(a.substr(15))
				(func() -> void:
					var h: ControlsHint = ControlsHint.open_review(_pause_root)
					h.kind = maxi(kind, 0)).call_deferred()
	if _demo.mode.begins_with("result"):         # --demo=result|result_lose|result_timeout: so a tela (nao grava no perfil)
		_result_shown = true
		_open_result.call_deferred(ResultScreen.demo_result(_demo.mode), "res://scenes/menu/main_menu.tscn")


func _b_intro() -> void:
	_update_visuals(0.0, 0.0)
	_snap_camera()
	_setup_intro(OS.get_cmdline_user_args())
	_setup_voices()
	_setup_dopamine(_btunnels)


## End of the build (sync or staged): the hidden warm-ups of the effects, debug prints and the first-frame marks.
func _finish_build() -> void:
	var hidden: Vector3 = path.world_point(_player_z() + 22.0, _player_x(), -1.2)   # embaixo do asfalto, na frente da camera
	_impact.warmup(hidden)
	_traffic3d.wreck_fx.warmup(hidden)            # T-183: pisca-alerta, fumaca e triangulo do carro acidentado
	_brake_fx.warmup(hidden)
	DebugShot.arm(self, 4.0)            # --shot=ARQUIVO.png (capturas, T-138)
	DebugShot.force_window(self)        # --window=2400x1080 (capturas T-202, maior que o monitor)
	LoadClock.mark("ready_fim")
	if not _headless:              # (a method, not a lambda: a server signal never emitted headless outlives the script)
		RenderingServer.frame_pre_draw.connect(_on_first_pre_draw, CONNECT_ONE_SHOT)
	RenderingServer.frame_post_draw.connect(func() -> void:
		LoadClock.mark("1o_quadro_desenhado")
		if online and (_intro == null or _intro.kind != DuelPlan.FULL):
			Net.race_loaded(), CONNECT_ONE_SHOT)    # T-208: sem a abertura cheia, pronto no 1o quadro desenhado


## T-445: stopwatch mark (LOAD_T208) + the loading bar of the fader. The fader draws a frame in the middle of _ready,
## so only before the race camera exists (the half-built world is never drawn).
func _built(step: String, fraction: float) -> void:
	LoadClock.mark(step)
	if _building:                                   # T-462: staged build: the loop runs, the screen draws itself
		SceneFader.report(get_tree(), fraction)
	elif _cam == null:
		SceneFader.progress(get_tree(), fraction)


## Hora do dia e chuva (T-354: o "clima"): a da rota; a etapa da Campanha manda na hora (sem mudar nada); fora da
## Campanha vale o clima escolhido (corrida rapida, sala online, teste rapido do rival). --climate= / --time= depuram.
func _resolve_time_of_day() -> TimeOfDay:
	var cl: String = RaceClimate.of_route(route)
	if _stage() != null:                          # T-313: etapa da Campanha (o chefe de Kanto corre a noite)
		cl = _stage().climate_id()                # T-380: hora + chuva da fase (f03 dia com chuva, f08, f10)
	elif _froute != null:
		cl = _froute.climate_id()                 # T-513: hora + chuva da rota de frete
	elif online:
		var oc: String = RaceClimate.sanitize((Net.pending_setup.get("rules", {}) as Dictionary).get("climate", ""))
		if oc != "":
			cl = oc                                   # T-354: clima da sala (o mesmo para todos)
	elif String(gs.pending_climate) != "":
		cl = String(gs.pending_climate)           # T-354: clima escolhido na corrida rapida
	if not online and String(gs.rival_test.get("time", "")) != "":   # T-314: hora escolhida no teste rapido
		cl = String(gs.rival_test["time"])
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--time="):
			cl = a.substr(7)
		elif a.begins_with("--climate="):
			cl = a.substr(10)
	rain = RaceClimate.rain(cl) or Settings.fx_rain   # a opcao antiga "Chuva" continua valendo em toda corrida
	if "--no-rain" in OS.get_cmdline_user_args():
		rain = false
	climate = cl
	var t: TimeOfDay = AtmosTune.tune(TimeOfDay.by_id(RaceClimate.time_id(cl)))   # T-188: perspectiva aerea, luar, ceu novo
	return UltraLook.tune_tod(t, int(Settings.quality), rain)   # T-189: pista molhada


func _setup_audio() -> void:
	if not "--no-warmup" in OS.get_cmdline_user_args():      # T-362: sons da corrida lidos em segundo plano (sem travadinha na 1a troca de marcha)
		get_node("/root/AudioBus").warm(AudioBus.RACE_WARM)   # T-445: usually already warmed in the menu
	_audio = RaceAudio.new()
	_audio.sim = sim                             # T-141: volume das batidas dos outros pela distancia
	add_child(_audio)
	var music: String = "race_night_synthwave"
	if route != null:
		var rv: RivalDef = _route_rival()
		if rv != null and rv.boss:
			music = "boss_enka_rock"
		elif not tod.headlights:
			music = "race_day_rock"
	_audio.setup(sim.trucks[player], EngineSounds.from_descriptor(gs.truck_descriptor(), EngineSounds.player_legacy()), music,
		_stage_def.stream() if _stage_def != null else FreightRace.stream_of(_froute))   # T-298; T-513: musica do frete (sem = a de antes): "old" = ElevenLabs; T-370: musica da fase = relogio da corrida
	for k in range(_trucks.size()):
		if k != player:
			if not online:
				_rival_idx.append(k)
			# T-173: online = motor/turbo/escape do descritor do outro jogador; offline = sorteio so de som
			# T-347: offline, o escapamento alto que o rival mostra (pecas montadas no caminhao) tambem e o que se ouve
			var lo: Dictionary = _sound_loadouts.get(k, EngineSounds.with_visible_outlet(EngineSounds.rival_loadout(_sound_seed(k)),
				_trucks[k]._acc_nodes.keys()))
			# T-506: a cabine nao escolhe mais o som (T-501 saiu); online o descritor traz o som comprado de cada um
			_rival_audio.append(_audio.make_rival_engine(_trucks[k], EngineSounds.from_descriptor(lo), not online))
		var sfx := TruckSfx.new()
		var horn: String = gs.installed_horn() if k == player and not online else (_horns[k] if k < _horns.size() else "")
		sfx.setup(self if k == player else _trucks[k], k == player, horn)
		_truck_sfx.append(sfx)
	_turn_audio = TurnSignalAudio.new()          # T-170: tique-taque da seta e clique da alavanca (so do jogador)
	_turn_audio.setup_from_bus(self, sim.trucks[player])


## T-276: vozes. Offline: jogador = voz da garagem, rival da rota = a voz dele, bots = sorteio; online: a do grid
## (descritor `voice`; bots pela semente, igual ao servidor).
func _setup_voices() -> void:
	var voices: Array[String] = []
	var names: Array[String] = []
	var seed_: int = int(Net.pending_setup.get("seed", 0)) if online else randi()
	var rv: RivalDef = null if online else _route_rival()
	for k in sim.trucks.size():
		var vid: String = VoiceBank.bot_voice(seed_, k)
		var who: String = Tr.t("voice.rival_n", [k + 1])
		if online:
			for e in Net.pending_setup["grid"]:
				if int(e["idx"]) == k:
					who = String(e.get("name", who)) if String(e.get("name", "")) != "" else who
					if not bool(e["bot"]):
						vid = String((e["loadout"] as Dictionary).get("voice", VoiceBank.PLAYER_DEFAULT))
		elif k == player:
			vid = gs.player_voice()
		elif k == 1 and rv != null:
			vid = rv.voice if VoiceBank.is_valid(rv.voice) else vid
			who = RivalDef.shown_name(rv)
		if k == player:
			who = Tr.t("voice.you")
		voices.append(vid if VoiceBank.is_valid(vid) else VoiceBank.PLAYER_DEFAULT)
		names.append(who)
	var vc: VoiceCache = VoiceCache.of()           # T-462: every voice of the grid read in the background now (the
	if vc != null:                                 # loading screen warmed only the player's and the rival's)
		vc.warm(voices)
	_voice = VoiceRace.attach(self, sim, player, online, voices, names, seed_, _hud_layer, input)
	_voice.tunnel_amount = func() -> float: return _tunnel.amount if _tunnel != null else 0.0
	_voice.player_z = _player_z
	var full: bool = _intro != null and _intro.kind == DuelPlan.FULL
	if full:
		_voice.intro = _intro
		_voice.intro_rival = _intro.pair[1] if _intro.pair.size() > 1 else -1
		# T-461: the rival's opening line takes the place of the soft taiko (it was said under it and got lost)
		_intro.voice_line = _voice.intro_rival >= 0 and _voice.intro_rival < voices.size() \
				and sim.trucks[_voice.intro_rival].is_bot and VoiceReady.complete(voices[_voice.intro_rival])
	if rv != null:                                   # T-394: revanche (nivel 2) ou ultimo chefe (nivel unico)
		_voice.duel_context = RivalAppearance.duel_context(rv, _rival_wanted if _rival_wanted > 0
			else RivalAppearance.wanted_level(gs.profile, rv, String(_stage().id) if _stage() != null else ""))
	if not online:
		var bots: Dictionary = {}
		for b in _bots.size():
			bots[b + 1] = _bots[b]
		_voice.start_director(bots, full)


## T-321 (T-308 etapa 2): combo de estilo no HUD, pausa dramatica e vibracao. Offline o StyleCombo roda aqui depois
## de cada tick (o rival da rota = caminhao 1 vale +5 e pausa); online quem conta e o servidor (eventos "combo").
func _setup_dopamine(tunnels: Array[Vector2]) -> void:
	var boss: int = 1 if not online and _route_rival() != null and sim.trucks.size() > 1 else -1
	_dopamine = RaceDopamine.attach(self, sim, player, online, _hud, _hud_layer, tunnels, boss)
	_cinematic = RaceCinematic.attach(self, sim, player, _hud_layer)   # T-606: null com corrida_cinematica desligado
	if _cinematic != null:
		_cinematic.audio = _audio
		_cinematic.storm = _storm
		_cinematic.tunnel = _tunnel
		_cinematic.trucks = _trucks
	_replay = RaceReplay.attach(self, sim, player, _trucks, _traffic3d)   # T-611: null com corrida_cinematica desligado
	_intense = RaceIntense.attach(self, sim, player, _hud, online)   # T-606: null com corrida_intensa desligado
	if _intense != null:
		_intense.audio = _audio


## Corrida online: monta os caminhoes do grid recebido do servidor (pecas, tinta, bots).
func _spawn_field_online() -> void:
	var grid: Array = Net.pending_setup["grid"]
	for entry in grid:
		var i: int = int(entry["idx"])
		var node := TruckNode.new()
		node.chrome_mode = "day" if tod.day_amount > 0.5 else "night"
		node.set_mural_glow(tod.mural_glow)                                   # T-155: mural aceso a noite
		node.body_kind = String(entry["loadout"].get("body", "base"))      # o Canter tem outro tamanho na simulacao
		node.cab_kind = CabCatalog.normalize(entry["loadout"].get("cab", ""))   # descritor antigo/sem cabine -> padrao
		node.plates = _plates
		add_child(node)
		var defs: Array[PartDef] = []
		var styles: Dictionary = {}
		for p in entry["loadout"]["parts"]:
			var d: PartDef = gs.part(String(p["id"]))
			if d != null:
				defs.append(d)
				if p.has("style"):                                         # T-211: cor L/R e letreiro do outro jogador
					styles[String(p["id"])] = p["style"]
		node.apply_loadout(defs, styles)
		# T-173: buzina escolhida pelo outro jogador (descritor "horn"); servidor antigo/sem campo = a da peca
		_horns.append(HornCatalog.resolve(String(entry["loadout"].get("horn", "")), _horn_of(defs)))
		if not bool(entry["bot"]):
			_sound_loadouts[i] = entry["loadout"]
		var paint: String = String(entry.get("paint", "#e9eef5"))
		if bool(entry["bot"]):
			paint = FIELD_COLORS[i % FIELD_COLORS.size()].to_html(false)
			paint = "#" + paint if not paint.begins_with("#") else paint
		var cab_paint: String = String(entry["loadout"].get("cab_paint", paint)) if not bool(entry["bot"]) else paint
		node.set_paint_colors(Color(paint), Color(cab_paint if ProfileBuilds.valid_hex(cab_paint) else paint))   # T-273
		_trucks.append(node)
		var t: TruckSim = sim.trucks[i]
		_prev.append(Vector2(t.z, t.x))
		if i != player:
			_rival_idx.append(i)


func _connect_net() -> void:
	Net.snapshot_received.connect(func(d: PackedByteArray) -> void: sync.on_snapshot(d, Time.get_ticks_msec()))
	Net.damage_received.connect(func(d: Dictionary) -> void: sync.apply_damage(d))
	Net.events_received.connect(func(evs: Array) -> void:
		var typed: Array[Dictionary] = []
		typed.assign(evs)
		_handle_events(typed))
	Net.race_state_changed.connect(func(st: int) -> void:
		if st == Protocol.RoomState.RACING:
			_net_racing = true
			if _intro != null and _intro.running():      # T-156: atrasado em relacao ao servidor: larga junto
				_intro.finish_now()
			_countdown = 0.0)
	_net_racing = Net.room_state == Protocol.RoomState.RACING
	Net.race_ended.connect(_on_net_end)
	Net.disconnected_from_server.connect(func() -> void: SceneFader.go(get_tree(), "res://scenes/menu/main_menu.tscn"))
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--latency="):
			Net.debug_latency_ms = int(a.substr(10))
		elif a.begins_with("--loss="):
			Net.debug_loss = float(a.substr(7))
		elif a == "--nopredict":
			sync.predict = false


func _on_net_end(result: Dictionary) -> void:
	if _result_shown:
		return
	_result_shown = true
	Net.pending_setup = {}
	_audio.finish_race(int(result["position"]) == 1)
	_open_result(result, "res://scenes/lobby/lobby.tscn")


## Grid de largada, lado a lado (StartGrid). Campanha (rota com rival) = SEMPRE 1 contra 1: jogador + rival da rota
## (decisao do Marco, T-156). Corrida rapida (sem rota) = jogador + 3 bots. Cada um com pecas e acessorios proprios.
func _spawn_field() -> void:
	var rival: RivalDef = _route_rival()
	var rtruck: Dictionary = _rival_truck(rival)   # T-314: caminhao do nivel do rival (encontros no save)
	var base_diff: int = rival.difficulty if rival != null else BotDriver.Difficulty.NORMAL
	var n: int = StartGrid.CAMPAIGN_TRUCKS if rival != null else StartGrid.QUICK_TRUCKS
	var is_boss: bool = rival != null and rival.boss and _stage() != null
	var opt_diff: int = RivalDifficulty.option(gs.profile)   # T-606: 0..3 with dificuldade_ajustavel, else boss_difficulty
	var boss_diff: int = RivalDifficulty.legacy(opt_diff)   # BossTuning / PROMPT 31 formula (Chefao = Dificil there)
	var ai_ctx: DisputeContext = RaceAISetup.context(opt_diff, is_boss)   # T-604: null = switch off
	var wet: bool = RaceClimate.rain(climate)          # T-604: chuva do CLIMA da corrida (a opcao visual nao muda a simulacao)
	for i in n:
		var g: Vector2 = StartGrid.slot(i, n)
		var idx: int = sim.add_truck(g.x, g.y)
		var t: TruckSim = sim.trucks[idx]
		t.is_bot = i != 0
		var node := TruckNode.new()
		node.body_kind = String(gs.profile.get("body", "base")) if i == 0 else _bot_body(i, rival)
		if i == 1 and not rtruck.is_empty():
			node.body_kind = String(rtruck["body"])
		if i == 0:
			node.cab_kind = CabCatalog.normalize(gs.profile.get("cab", ""))
		elif i == 1 and not rtruck.is_empty():          # T-314: cabine do nivel do rival
			node.cab_kind = String(rtruck["cab"])
		else:                                           # T-240: homenagem = cabine de fabrica (Trovao Rosa etc.)
			node.cab_kind = BodyDef.default_cab(node.body_kind, RIVAL_CABS[i % RIVAL_CABS.size()])
		node.chrome_mode = "day" if tod.day_amount > 0.5 else "night"
		node.set_mural_glow(tod.mural_glow)                                   # T-155: mural aceso a noite
		node.plates = _plates
		if i == 0:                                      # gancho: placa escolhida pelo jogador (ainda sem tela)
			node.plate_cell = int(gs.profile.get("plate_cell", -1))
		add_child(node)
		if i == 0:
			gs.configure_truck(t)
			node.apply_loadout(gs.installed_part_defs(), gs.part_styles())
			node.set_paint_colors(Color(gs.paint_of("body")), Color(gs.paint_of("cab")))   # T-273: cabine e carga
			node.apply_decals(gs.profile.get("decals", []) as Array)
		else:
			var defs: Array[PartDef] = []
			var styles: Dictionary = {}
			var paint: Color = FIELD_COLORS[i]
			var diff: int = clampi(base_diff + (i - 2), 0, 2)
			if i == 1 and not rtruck.is_empty():
				defs = rtruck["defs"]                         # T-314: o que monta (mesmas regras da garagem)
				styles = rtruck["styles"]                     # T-313: cores do chefe (preto/vermelho, neon vermelho)
				paint = Color(String(rtruck["paint"]))
				diff = rival.difficulty
			else:
				# T-231: para-choque traseiro/foguete da oficina; T-272: + peca de fabrica do modelo (gueixa do baú rosa)
				for pid in TruckConfig.with_factory_parts(TruckConfig.bot_part_ids(i * 7 + base_diff, node.body_kind, node.cab_kind), node.body_kind):
					defs.append(gs.part(pid))
			var parts: Array[Dictionary] = []
			for d in defs:
				parts.append(d.to_sim_part())
			if i == 1 and not rtruck.is_empty() and bool(rtruck["custom_mech"]):
				TruckConfig.apply(t, rtruck["descriptor"])    # T-314: motor/turbo/escape do nivel (e a massa do modelo)
			else:
				t.set_loadout(parts)
			node.apply_loadout(defs, styles)
			if i == 1 and not rtruck.is_empty():
				node.set_paint_colors(paint, Color(String(rtruck["cab_paint"])))   # T-314: carga e cabine
				node.apply_decals(rtruck["decals"] as Array)
			else:
				node.set_paint_color(paint)
			_horns.resize(i + 1)
			var ph: String = _horn_of(defs, "")
			if i == 1 and not rtruck.is_empty() and String(rtruck["horn"]) != "":
				ph = String(rtruck["horn"])
			_horns[i] = ph if ph != "" else HornCatalog.rival_horn(_sound_seed(i))   # T-173: sem buzina na peca = sorteio
			_bots.append(BotDriver.new(diff, 100 + i, g.y, i == 1 and rival != null))
			var perf_on: bool = PerfRules.on() and gs.rival_test.is_empty()   # T-600: rivais acompanham o jogador
			var player_lv: Dictionary = gs.truck_descriptor().get("perf", {}) as Dictionary
			var bot: BotDriver = _bots[_bots.size() - 1]
			var prof: BossProfile = BossProfile.find(rival.id) if i == 1 and is_boss and RaceAISetup.on("chefes_personalidade") else null
			var lv_n: int = int(rtruck.get("level", 1)) if i == 1 and not rtruck.is_empty() else 1
			if not (i == 1 and is_boss) and RaceAISetup.light_rivals():   # T-606: pecas do rival comum pesam como as suas
				RaceAISetup.match_parts_weight(t, sim.trucks[0])
			if prof != null and not rtruck.is_empty():          # T-604: chefe com o caminhao da tela e o perfil dele
				var bt: Dictionary = RaceAISetup.boss_truck(t, bot, prof, lv_n, rtruck, sim.trucks[0], gs.truck_descriptor(),
					opt_diff, perf_on, String(_stage().id), wet)
				print("CHEFE_T604 %s nivel=%d massa=%.0f pecas_kg=%.0f motor+%.0f%% oficina=%d" % [rival.id, lv_n, float(bt["mass"]),
					float(bt["parts_kg"]), float(bt["power_bonus"]) * 100.0, int(bt["perf_level"])])
			elif i == 1 and is_boss:                             # T-313: chefe da Campanha
				var bp: Dictionary = BossSetup.apply(t, _bots[_bots.size() - 1], gs.truck_descriptor(), boss_diff, not perf_on)
				if perf_on:
					var blv: int = RivalPerf.boss_level(player_lv, String(_stage().id), boss_diff)
					PerfApply.apply(t, PerfCatalog.uniform(blv))
					print("CHEFE_T600 %s dificuldade=%d nivel_oficina=%d" % [rival.id, boss_diff, blv])
				else:
					print("CHEFE_T313 %s nivel=%d torque+%.0f%%" % [rival.id, boss_diff, float(bp["power_bonus"]) * 100.0])
			elif perf_on:                                    # T-600: rival de frete / corrida rapida = nivel do jogador - 1
				PerfApply.apply(t, RivalPerf.rival_levels(player_lv))
			if ai_ctx != null:                               # T-604: disputa ate o fim (perfil do chefe ou do rival)
				var beh: RivalBehavior = RaceAISetup.boss_behavior(prof, lv_n, rival) if prof != null else RaceAISetup.behavior_for(rival if i == 1 else null, 100 + i)
				var bdiff: int = RaceAISetup.difficulty_for(boss_diff if i == 1 and is_boss else diff, opt_diff)
				RaceAISetup.attach(bot, beh, ai_ctx, 100 + i, bdiff)
		node.set_headlights(tod.headlights)
		var pattern: String = LightPatterns.IDS[i % LightPatterns.IDS.size()]
		if i == 0:
			pattern = String(gs.profile.get("light_pattern", "steady"))
		elif i == 1 and not rtruck.is_empty():
			pattern = String(rtruck["light_pattern"])     # T-314
		node.set_light_pattern(pattern)
		_trucks.append(node)
		_prev.append(Vector2(t.z, t.x))
		_built("c_caminhao_%d" % i, 0.71 + 0.14 * float(i + 1) / float(n))


## T-314: caminhao do rival nesta corrida. Nivel pelo numero de ENCONTROS no save (1o = 1, 2o em diante = 2; T-375) ou
## o forcado pela etapa (RivalDef.stage_levels), pelo teste rapido do editor (GameState.rival_test) ou por
## `--rival-level=N`; nivel vazio cai no de baixo; sem nenhum = o caminhao antigo do RivalDef. {} = sem rival.
func _rival_truck(rival: RivalDef) -> Dictionary:
	if rival == null:
		return {}
	var force: int = int(gs.rival_test.get("level", 0)) if not gs.rival_test.is_empty() else 0
	if force == 0 and _stage_def != null and _stage_def.rival_level > 0:
		force = _stage_def.rival_level               # T-370: nivel do caminhao escolhido na fase (0 = automatico por encontro)
	var flag_body: String = ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--rival-level="):
			force = int(a.substr(14))
		elif a.begins_with("--rival-body="):
			flag_body = a.substr(13)
	var ch: Dictionary = RivalAppearance.choose(gs.profile, rival, String(_stage().id) if _stage() != null else "", force)
	var lv: RivalLevelDef = ch["def"]
	if lv == null:                                   # rival sem niveis: o caminhao de antes (modelo sorteado se nao tem)
		lv = RivalLevelDef.from_legacy(rival, 1, flag_body if flag_body != "" else (rival.body if rival.body != "" else _bot_body(1, null)))
	elif flag_body != "":                            # depuracao/capturas: --rival-body=ID troca so o modelo
		lv = lv.duplicate(true) as RivalLevelDef
		lv.body = flag_body
		lv.cab = BodyDef.default_cab(flag_body, "jac")
	var out: Dictionary = RivalTruck.build(lv)
	var parts: Array[PartDef] = out["defs"]
	parts.sort_custom(func(a: PartDef, b: PartDef) -> bool:   # da mais externa para a interna (TruckConfig.OUTER_ORDER)
		var ia: int = TruckConfig.OUTER_ORDER.find(String(a.slot))
		var ib: int = TruckConfig.OUTER_ORDER.find(String(b.slot))
		return (ia if ia >= 0 else 99) < (ib if ib >= 0 else 99))
	out["level"] = int(ch["level"])
	_rival_wanted = int(ch["wanted"])                 # T-394: o que o chefe diz na abertura (revanche / ultimo chefe)
	print("RIVAL_T314 %s nivel=%d pedido=%d encontros=%d pecas=%d" % [rival.id, int(ch["level"]), int(ch["wanted"]),
		RivalAppearance.encounters(gs.profile, String(rival.id)), parts.size()])
	return out


## Modelo de um bot offline (T-218): o rival da rota usa o dele (RivalDef.body); sem caminhao fixo, sorteia na hora
## entre RIVAL_POOL (cada corrida um). `--rival-body=ID` forca (capturas e testes).
func _bot_body(i: int, rival: RivalDef) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--rival-body="):
			return a.substr(13)
	if i == 1 and rival != null and rival.body != "":
		return rival.body
	return RIVAL_POOL[randi() % RIVAL_POOL.size()]


## Buzina que a lista de pecas traz (PartDef.horn) ou a basica (T-144).
static func _horn_of(defs: Array[PartDef], fallback: String = "horn_air_basic") -> String:
	for d in defs:
		if d != null and d.horn != "":
			return d.horn
	return fallback


## Semente do sorteio de som dos rivais offline (T-173): a mesma rota e lugar no grid = o mesmo motor e buzina.
func _sound_seed(i: int) -> int:
	return hash((String(route.id) if route != null else "quick") + ":%d" % i)


func _build_pause_menu() -> void:
	_pause_layer = CanvasLayer.new()
	_pause_layer.layer = 30
	_pause_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	_pause_layer.visible = false
	add_child(_pause_layer)
	var menu := PauseMenu.new()                  # pausa SEM escurecer a corrida (ATB-1), centralizada (T-138)
	menu.freecam_enabled = _freecam != null
	menu.freecam_pressed.connect(func() -> void:
		_toggle_pause()
		_freecam.activate())
	_pause_layer.add_child(menu)
	menu.resume_pressed.connect(_toggle_pause)
	menu.rematch_pressed.connect(_rematch)
	menu.giveup_pressed.connect(_give_up)
	menu.options_pressed.connect(_pause_options)
	menu.controls_pressed.connect(func() -> void:      # T-362: Rever controles
		var h: ControlsHint = ControlsHint.open_review(_pause_root)
		h.closed.connect(func() -> void:
			if _pause_first != null and _pause_layer.visible:
				_pause_first.grab_focus()))
	_pause_first = menu.first_button
	_pause_root = menu


## T-630: Oyassan's race tips (offline only, never in a debug race, editor test or cinema); read-only state.
func _setup_coach(layer: CanvasLayer, args: PackedStringArray) -> void:
	var ok: bool = not online and (TutorialGate.is_forced() or (gs.rival_test.is_empty() and not _debug_start 			and not _demo.active() and _cine == null and not "--autoplay" in args))
	var state := func() -> Dictionary:
		var t: TruckSim = sim.trucks[player]
		return {"racing": _countdown <= 0.0 and not _result_shown and not sim.is_over() and not (_intro != null and _intro.running()),
			"draft": t.draft, "hits": t.side_hits + t.jolts + t.cargo_hits + t.cargo_touches}
	_coach = RaceCoach.for_race(layer, _hud, _touch, state, ok)
	if _coach != null:
		var key: Button = (_pause_root as PauseMenu).add_tips_key(func() -> void:
			if is_instance_valid(_coach):
				_coach.skip_all())
		_coach.finished.connect(func(_s: bool) -> void:
			if is_instance_valid(key):
				key.visible = false)


## Revanche: recomeca a mesma corrida (mesma rota e contrato); o dano so entra no perfil ao terminar, entao volta ao estado de antes.
func _rematch() -> void:
	get_tree().paused = false
	SceneFader.go(get_tree(), "res://scenes/race/race3d.tscn")


## Desistir: sai para o menu sem resultado (nada e pago e o contrato continua no quadro).
func _give_up() -> void:
	get_tree().paused = false
	SceneFader.go(get_tree(), "res://scenes/menu/main_menu.tscn")


## Opcoes durante a pausa (mesma tela do menu; volume e controles valem na hora).
func _pause_options() -> void:
	var op := OptionsPanel.new()
	op.back_pressed.connect(func() -> void:
		op.queue_free()
		_refresh_auto_throttle()                     # T-465: the option changed in the pause counts at once
		_pause_first.grab_focus())
	op.language_changed.connect(func() -> void:     # T-309: reabre no idioma novo
		op.queue_free()
		_pause_options.call_deferred())
	_pause_root.add_child(op)


func _toggle_pause() -> void:
	if _result_shown or online or (_freecam != null and _freecam.active):
		return
	get_tree().paused = not get_tree().paused
	_pause_layer.visible = get_tree().paused
	_hud_layer.visible = not get_tree().paused and not _nohud and not (_intro != null and _intro.running() and _intro.kind == DuelPlan.FULL)
	if _pause_layer.visible and _pause_first != null:
		_pause_first.grab_focus()
	if _pause_layer.visible and _demo.shot_dir != "":
		get_tree().create_timer(0.8, true).timeout.connect(func() -> void: _demo.snap(get_viewport(), "pausa"))


## T-362: botoes de um toque dos controles na tela (cada um com o seu dedo: funcionam com o acelerador apertado).
func _on_touch_tap(id: String) -> void:
	match id:
		"camera":
			if _camv != null and _camv.button != null:
				_camv.button.pressed.emit()
		"pause":
			_toggle_pause()
		"cockpit":                                   # T-514: botao do volante = visao de dentro (igual a tecla F)
			if _cockpit != null:
				_cockpit.toggle()


## Segurar a CAMERA = visao de dentro da cabine (o mesmo que o icone do volante / tecla F).
func _on_touch_hold(id: String) -> void:
	if id == "camera" and _camv != null and _camv.button != null and _camv.button.cockpit_icon:
		_camv.button.cockpit_pressed.emit()


## T-217: adaptacao do olho na entrada/saida dos tuneis (so no PC com Forward+).
func _adapt_exposure(dt: float) -> void:
	if _exposure == null:
		if not ExposureAdapt.enabled() or _world_env == null:
			return
		_exposure = ExposureAdapt.new(_world_env, tod.day_amount, Settings.fx_reduce_flash)
	_exposure.step(dt, _tunnel.amount)


func _exit_tree() -> void:
	if _bopp != null and is_instance_valid(_bopp) and _bopp.get_parent() == null:   # T-462: left before it was added
		_bopp.finish_build()
		_bopp.free()
	RouteAmbience.release()                       # T-217: as tabelas da rota nao vazam para outra cena/teste


## T-613: the viewport keeps this connection while the race is out of the tree (tests remove it before freeing),
## and get_viewport() is null then.
func _on_view_resized() -> void:
	if not is_inside_tree() or _camv == null or not is_instance_valid(_camv):
		return
	_camv.layout(get_viewport().get_visible_rect().size.x / 2.0)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		var was: bool = get_tree().paused
		_toggle_pause()
		if get_tree().paused != was:                 # T-362: Esc tambem e "cancelar": sem isto o BackNav despausava na hora
			get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if get_tree().paused or (_freecam != null and _freecam.active):   # T-181: camera livre congela a corrida
		return
	if _cine != null:
		_cine.call("tick", delta)                    # T-515: marcas de inicio/fim da gravacao
	if _fps_log:                                 # depuracao: media de FPS a cada 5 s no terminal
		_fps_t += delta
		_fps_n += 1
		_fps_age += delta
		if delta > 0.05 and _fps_age > 1.5:
			print("PICO: quadro de %.0f ms (t=%.1f s, %d km/h, z=%d m)" % [delta * 1000.0, sim.time, int(sim.trucks[player].speed * 3.6),
					int(sim.trucks[player].z)])
		_fps_max_calls = maxi(_fps_max_calls, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		var in_intro: bool = _intro != null and _intro.running()      # T-156: periodos de 2 s durante a abertura
		if _fps_t >= (2.0 if in_intro else 5.0):
			print(("[abertura %s] " % _intro.band.phase if in_intro else "") + "FPS medio: %.1f  (desenhos: %d, max %d no periodo; triangulos: %d, texturas: %.1f MB, video: %.1f MB)" % [_fps_n / _fps_t, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), _fps_max_calls, Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
					Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
			_fps_t = 0.0
			_fps_n = 0
			_fps_max_calls = 0
	var dt: float = minf(delta, 0.1)
	_vis_t += dt                                     # T-217: relogio do cenario vivo (transito da outra pista)
	if _load_frames < 400 and not _headless:         # T-208: picos dos primeiros quadros (shaders compilando)
		_load_frames += 1
		if delta > 0.05:
			print("LOAD_T208 pico quadro %d: %.0f ms (abertura t=%.2f, %s)" % [_load_frames, delta * 1000.0,
					_intro.t if _intro != null else -1.0, _intro.band.phase if _intro != null else ""])
	if online and _intro != null:                    # T-208: o relogio comum so anda quando todos montaram a corrida
		_intro.clock_started = Net.race_clock_started
		if _intro.kind != DuelPlan.FULL:
			_intro.band.waiting = "" if Net.race_clock_started or _net_racing else Tr.t("intro.wait_players")
	if _intro != null and _intro.running():          # T-156: abertura frente a frente (a corrida espera na largada)
		_intro.update_to(_net_elapsed() if online else _intro.t + dt, dt, _cam)
		if _intro.running():
			_intro_frame(dt)
			return
	if _countdown > 0.0:
		var before: float = _countdown
		if online or _warm == null or not is_instance_valid(_warm) or not _warm.holding():
			_countdown -= dt                         # T-362: offline a contagem espera o pre-aquecimento (ate 6 s, 1a vez)
		if online and float(Net.pending_setup.get("countdown_total", 0.0)) > 0.0 and not _net_racing:
			var left: float = float(Net.pending_setup["countdown_total"]) - _net_elapsed()   # mesmo relogio do servidor
			_countdown = maxf(left, 0.0001) if left > -0.4 else 0.0     # espera o "largou" do servidor (ou 0,4 s a mais)
		_intro_count_shots(before)
		if ceilf(before) != ceilf(_countdown) and _countdown > 0.0:
			Haptics.pulse(50.0)                      # T-464: one tick per countdown second
		if before > RaceCinema.START_CUT_BEFORE and _countdown <= RaceCinema.START_CUT_BEFORE and not _result_shown:   # (T-310: --demo=result)
			_cinema.start_cut("start", RaceCinema.START_CUT_S, _cut_side())      # corte lateral na largada
		if before > 0.0 and _countdown <= 0.0:
			_hud.show_banner(Tr.t("hud.go"), 1.3)
			Haptics.pulse(200.0)                     # T-464: green light
	_cinema.update_flash(dt)
	if _dopamine != null:
		_dopamine.update(dt)                         # T-321 soco da camera; T-594: a corrida nunca espera (sem congelar)
	if _cinematic != null:
		_cinematic.update(dt)                        # T-606: kick de FOV, vento, som lento, tunel, raio no rival
	if _intense != null and sim != null:
		_intense.update(dt)                          # T-606: arco de pressao, icone e FOV do vacuo
	if online:
		_process_online(dt)
		return
	if _feel.consume_hitstop(delta):                 # T-219: batida grande congela 60-90 ms (so offline; online so a camera)
		return
	var racing: bool = _countdown <= 0.0 and (not sim.is_over() or _over_time < _end_delay())
	if racing:
		_race_frame(delta, dt)
	elif _countdown <= 0.0 and sim.is_over():
		sim.park_all()                               # T-353: no more ticks: wheels stop and engines idle with the trucks
	var alpha: float = clampf(_acc / RaceSim.FIXED_DT, 0.0, 1.0)
	_update_visuals(alpha, dt)
	_update_camera(dt)
	_update_hud()
	_update_audio(dt)
	_demo.update(get_viewport(), sim.trucks[player], dt)
	_tunnel.track_player(_replay.player_z() if _replay != null and _replay.playing else _player_z(), _trucks[player].global_position)   # T-611
	_adapt_exposure(dt)
	if _toll3d != null:
		_toll3d.update(sim, _player_z(), sim.trucks[player].x, dt)
	for k in sim.trucks.size():
		_trucks[k].sync_damage(sim.trucks[k].loadout)
	if _autoplay and not _fps_printed and Time.get_ticks_msec() > 6000:
		_fps_printed = true
		print("FPS_MEDIDO: ", Engine.get_frames_per_second(), "  draw_calls=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), "  tris=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), "  mem_MB=", OS.get_static_memory_usage() / 1048576)
	if sim.is_over() and not _result_shown:
		if _final_result.is_empty():
			_final_result = sim.result_for(player)          # fixa o resultado: o que acontece depois da linha nao conta
			if _dopamine != null:
				_dopamine.apply_result(_final_result)       # T-321: bonus de estilo (so na vitoria, com teto)
		_over_time += dt
		if _over_time >= _end_delay():
			_result_shown = true
			_show_result()


## T-465: acelerar automatico (Opcoes > Controles): offline para todos; online so VIP (o cliente confere o direito `vip`
## que veio do servidor; interruptor `vip` desligado = o online nao oferece). So muda o comando local (LocalInput).
## Aviso na contagem (junto do aviso da carga). Depuracao: `--opt=auto_throttle=true` liga sem gravar as opcoes;
## `--auto-throttle-as=online_vip|online_off` mostra o aviso do online bloqueado numa corrida offline (prints).
func _setup_auto_throttle(args: PackedStringArray) -> void:
	var want: bool = bool(Settings.auto_throttle)
	var on: bool = AutoThrottle.active(want, online, gs.profile)
	var key: String = AutoThrottle.notice_key(want, online, gs.profile)
	if OS.is_debug_build():
		for a in args:
			if a.begins_with("--auto-throttle-as="):
				on = false
				key = "hud.auto_throttle_vip" if a.substr(19) == AutoThrottle.ONLINE_VIP else "hud.auto_throttle_offline_only"
	input.auto_throttle = on
	_hud.auto_throttle = on
	if key != "":
		_cargo_notice.append(Tr.t(key))


## T-465: Opcoes abertas na pausa (so offline): liga/desliga na hora.
func _refresh_auto_throttle() -> void:
	var on: bool = AutoThrottle.active(bool(Settings.auto_throttle), online, gs.profile)
	input.auto_throttle = on
	_hud.auto_throttle = on


## One frame of the offline race: the player's command and the fixed ticks of the simulation with their events.
## T-606: its own function so the showcase (cinema mode, debug builds only) can run the SAME frames faster than real
## time (RaceCinema fast-forward); the game calls it once per frame, exactly as before.
func _race_frame(delta: float, dt: float) -> void:
	var cmd: Commands = input.poll()
	if _autoplay:
		cmd = Commands.make(0.0, 1.0, 0.0)
	if _demo.active():
		cmd = _demo.command(sim.time)
	if _cine != null:
		cmd = _cine.call("command", delta)          # T-515: bot de referencia + eventos do roteiro
	if sim.is_over():
		cmd = Commands.make(0.0, 0.0, 0.35)          # passou da linha: deixa o caminhao frear sozinho
	sim.set_command(player, cmd)
	_steer_smooth = lerpf(_steer_smooth, cmd.steer, minf(8.0 * dt, 1.0))
	_acc += dt                                   # T-594: a corrida nunca espera na ultrapassagem (era dt * escala da pausa)
	while _acc >= RaceSim.FIXED_DT:
		for k in _prev.size():
			_prev[k] = Vector2(sim.trucks[k].z, sim.trucks[k].x)
		for b in _bots.size():
			sim.set_command(b + 1, _bots[b].command_for(sim, b + 1, RaceSim.FIXED_DT))
		sim.step()
		var evs: Array[Dictionary] = sim.drain_events()
		if _dopamine != null:
			evs.append_array(_dopamine.after_step(evs))   # T-321: combo (le a sim; o rival reage a ele na fala)
		evs.append_array(_voice.after_step(evs))      # T-276: quem fala (offline; online e o servidor)
		_handle_events(evs)
		if _cine != null:
			_cine.call("on_events", evs)            # T-606: the showcase looks for its moment (debug builds only)
		_acc -= RaceSim.FIXED_DT


func _process_online(dt: float) -> void:
	if _countdown > 0.0:
		pass
	elif not _result_shown:
		var cmd: Commands = input.poll()
		if _autoplay:
			if _auto_driver == null:
				_auto_driver = BotDriver.new(BotDriver.Difficulty.NORMAL, 31, 0.0, false, true)
			cmd = _auto_driver.command_for(sim, player, dt)
		_steer_smooth = lerpf(_steer_smooth, cmd.steer, minf(8.0 * dt, 1.0))
		_cmd_acc += dt
		while _cmd_acc >= RaceSim.FIXED_DT:
			_cmd_acc -= RaceSim.FIXED_DT
			var tk: int = sync.local_step(cmd)
			Net.send_commands(tk, cmd)
		sync.interpolate(Time.get_ticks_msec(), dt)
	else:
		sim.park_all()                               # T-353: result shown: late snapshots don't spin wheels / rev engines
	_update_visuals(1.0, dt)
	if not _feel.consume_hitstop(dt):                # T-219: online o congelamento da batida e so da camera
		_update_camera(dt)
	_update_hud()
	_update_audio(dt)
	_tunnel.track_player(_replay.player_z() if _replay != null and _replay.playing else _player_z(), _trucks[player].global_position)   # T-611
	_adapt_exposure(dt)
	if _toll3d != null:
		_toll3d.update(sim, _player_z(), sim.trucks[player].x, dt)
	for k in sim.trucks.size():
		_trucks[k].sync_damage(sim.trucks[k].loadout)


func _player_z() -> float:
	return sync.my_draw_z() if online else sim.trucks[player].z


func _player_x() -> float:
	return sync.my_draw_x() if online else sim.trucks[player].x


func _update_audio(dt: float) -> void:
	var t: TruckSim = sim.trucks[player]
	_audio.update(dt, t, _countdown)
	_start_sound.update(_countdown)                   # T-414: largada (a batida metalica cai quando a contagem chega a zero)
	_finish_slam.update(_cinema)                      # T-414: relogio do corte da chegada (ja andou neste quadro)
	if _storm != null:
		_storm.audio = _audio
		_storm.update(dt, _audio.ambient_db(), _tunnel.amount)   # T-380: so apresentacao (relogio local, nao o da sim)
	if route != null:                                 # T-347: eco do tunel no escape do jogador
		_audio.set_tunnel(RoadMesh.in_tunnel(t.z + t.length * 0.5, route.tunnels))
	_audio.update_events(sim.track.events, t.z + t.length * 0.5)
	for k in _truck_sfx.size():
		_truck_sfx[k].update(sim.trucks[k], dt)
	_turn_audio.update(t)
	if _dopamine != null:
		_dopamine.horn(t.horn)                       # T-321: toque leve no celular ao buzinar
	_feel.update_audio(dt, t)                         # T-219: vibracao da carroceria e rangido ao frear
	for k in _rival_audio.size():
		var rt: TruckSim = sim.trucks[_rival_idx[k]]
		var r01: float = clampf((rt.rpm - EngineModel.IDLE_RPM) / (rt.engine.redline_rpm - EngineModel.IDLE_RPM), 0.0, 1.0)
		_rival_audio[k].update(dt, r01, rt.engine.throttle_now, rt.boost, 1.0, rt.speed)
	if t.passing_active and not _prev_passing:
		_audio.passing_pressed(gs.installed_horn())
		_speed_fx.passing_flash()
	_prev_passing = t.passing_active


func _handle_events(events: Array[Dictionary]) -> void:
	for e in events:
		_audio.on_event(e, player)
		_feel.on_event(e)                            # T-219: congelamento, vibracao, pancada grave, fumaca de pneu
		_demo.on_event(e, player, sim.time)
		_voice.on_event(e)                           # T-276: fala (legenda + som)
		if _dopamine != null:
			_dopamine.on_event(e)                    # T-321: combo no HUD, sons, vibracao e pausa dramatica
		if _cinematic != null:
			_cinematic.on_event(e)                   # T-606: momentos cinematograficos (so imagem e som)
		if _intense != null:
			_intense.on_event(e)                     # T-606: faixa do tipo de ultrapassagem
		if _replay != null:
			_replay.on_event(e)                      # T-611: nota do momento (o melhor vira o replay)
		if _debug_events:
			print("EVENTO frame=%d %s" % [Engine.get_frames_drawn(), e])
		match String(e["type"]):
			"overtake":
				if int(e["truck"]) == player:
					_hud.show_banner(Tr.t("hud.overtake"))
			"finish":
				if int(e["truck"]) == player:
					_hud.show_banner(Tr.t("hud.finish", [int(e["position"])]), 3.0)
					_cinema.start_cut("finish", RaceCinema.FINISH_CUT_S, _cut_side())      # corte lateral na chegada
			"timeout":
				if int(e["truck"]) == player:
					_hud.show_banner(Tr.t("hud.timeout"), 3.0)
			"truck":                                      # T-141: faiscas, pedacos e chacoalhada no ImpactFx
				_impact.on_event(e, player)
				_spawn_debris(int(e["a"]), e["broken_a"], String(e["zone_a"]))
				_spawn_debris(int(e["b"]), e["broken_b"], String(e["zone_b"]))
			"traffic", "event_obstacle":
				_impact.on_event(e, player)
				_spawn_debris(int(e["truck"]), e["broken"], String(e["zone"]))
			"passing_scare":
				if int(e["to"]) == player:
					_shake = maxf(_shake, 0.4)


func _spawn_debris(truck_index: int, broken: Array, zone: String) -> void:
	if truck_index == player and not broken.is_empty():
		Haptics.pulse(150.0)                         # T-464: a part broke off the player truck: strong and long
	if not _impact.enabled:
		return
	for id in broken:
		var node: TruckNode = _trucks[truck_index]
		var side: float = -1.0 if zone == "left" else (1.0 if zone == "right" else 0.0)
		var vel: Vector3 = node.global_transform.basis * Vector3(side * 3.0, 0.0, -2.0)
		_fx.debris(_impact.zone_point(truck_index, zone), vel)


func _update_visuals(alpha: float, dt: float) -> void:
	if _replay == null or not _replay.drive(dt):     # T-611: no resultado o replay poe caminhoes e carros
		_update_truck_nodes(alpha, dt)
		_traffic3d.refresh()
		if _replay != null:
			_replay.record(dt, _countdown <= 0.0 and not _result_shown and (_intro == null or not _intro.running()))
	if _cam != null:
		_rail.update(dt, _player_z(), sim.trucks[player].speed, _cam.global_position)
	if _speed_blur != null:
		_speed_blur.update(sim.trucks[player].speed)
	if _rain_fx != null:
		var speeds: Array[float] = []
		for t in sim.trucks:
			speeds.append(t.speed)
		_rain_fx.update(speeds)
	if _life != null and _cam != null:
		_life.update(dt, _player_z(), _cam.global_position, _tunnel.amount, sim.trucks[player].speed)


func _update_truck_nodes(alpha: float, dt: float) -> void:
	for k in sim.trucks.size():
		var t: TruckSim = sim.trucks[k]
		var z: float = lerpf(_prev[k].x, t.z, alpha)
		var x: float = lerpf(_prev[k].y, t.x, alpha)
		if online:
			z = _player_z() if k == player else t.z
			x = _player_x() if k == player else t.x
		var node: TruckNode = _trucks[k]
		if _drawn.size() != sim.trucks.size():
			_drawn.resize(sim.trucks.size())
		_drawn[k] = Vector2(z, x)
		var al: Vector2 = Vector2.ZERO                  # T-156: manobra de alinhamento no comeco da contagem
		if _intro != null and _intro.kind == DuelPlan.SHORT and _countdown > 0.0:   # T-204: depois da cheia ja estao no grid
			al = DuelShots.align_offset(t.x, DuelShots.align_progress(_countdown))
		node.transform = _impact.jolt(k, path.vehicle_transform(z, x + al.x, t.length, t.body_yaw() + al.y))
		node.animate(t.speed, dt, t.lean())
		_feel.update_truck(k, node, t, z, dt)          # T-219: balanco do bau (roll/pitch/suspensao; antes: lean x 0,11)
		var hz: bool = t.signal_dir == 0 and HudStatus.hazard(t, sim.time, _countdown <= 0.0)
		node.set_signal(2 if hz else t.shown_signal())   # T-202: 2 = hazard; T-239: seta acesa tambem durante a troca
		node.set_brake(t.brake_lamp, dt)                 # T-239: freio = todas as luzes vermelhas
		if _cam != null:
			_brake_fx.update_truck(k, node, t, _cam.global_position, dt, tod.headlights, _feel.tire_smoke(k), _feel.offroad_dust(t))


func _cam_target(z: float, x: float) -> Array[Vector3]:
	var k: float = sim.trucks[player].length / Collision.LEN       # Canter (7 m): camera um pouco mais perto e baixa
	if _camv != null:
		return _camv.rig.chase_target(z, x, k)                      # T-198: perto / padrao / longe (padrao = a de baixo)
	var pos: Vector3 = path.world_point(z - (10.0 + 4.5 * k), x * 0.85, 4.6 + 1.0 * k)
	var look: Vector3 = path.world_point(z + 14.0, x * 0.45, 1.8)
	return [pos, look]


func _snap_camera() -> void:
	var t: TruckSim = sim.trucks[player]
	var c: Array[Vector3] = _cam_target(_player_z(), _player_x())
	_cam.global_position = c[0]
	_cam.look_at(c[1], Vector3.UP)


## T-241: the race camera, then "look back / left / right" over it while the button is held (local only).
func _update_camera(dt: float) -> void:
	_cam.fov += _fov_punch                           # T-321: tira o soco do quadro anterior (o lerp do FOV fica limpo)
	_fov_punch = 0.0
	_camv.restore_base(_cam)
	if _cockpit != null:
		_cockpit.begin_frame()
	_update_camera_base(dt)
	if _cockpit != null:
		_cockpit.end_frame(_cam, 0.2)
	var t: TruckSim = sim.trucks[player]
	var allowed: bool = _countdown <= 0.0 and not _result_shown and _demo.cam_mode == "" and not _cinema.active()
	var me: Vector2 = _drawn[player] if _drawn.size() > player else Vector2(_player_z(), _player_x())
	var look_dir: int = input.look_dir() if input != null else RaceLook.Dir.NONE
	if _cockpit != null and _cockpit.used and _cockpit_look() in [RaceLook.Dir.LEFT, RaceLook.Dir.RIGHT]:
		allowed = false                               # T-325: dentro da cabine Q/E viram a cabeca (CockpitMotion)
	_camv.apply_look(dt, _cam, look_dir, allowed,
			Vector3(me.x, me.y * Track.ROAD_HALF_WIDTH_M, t.length),
			_shake * _feel.feel.impact_shake_m * _feel.shake_scale(), _feel.feel.cam_follow_rate)
	if _dopamine != null and _countdown <= 0.0 and not _result_shown:
		_fov_punch = _dopamine.fov_punch()               # T-321: soco da pausa dramatica (so a camera)
		_cam.fov -= _fov_punch
	if (_cinematic != null or _intense != null) and not _result_shown and (_intro == null or not _intro.running()):
		var kick: float = _cinematic.fov_offset(_countdown) if _cinematic != null else 0.0   # T-606: kick e travelling
		kick += _intense.fov_offset() if _intense != null and _countdown <= 0.0 else 0.0     # T-606: vacuo +2 graus
		_fov_punch -= kick
		_cam.fov += kick


func _update_camera_base(dt: float) -> void:
	var t: TruckSim = sim.trucks[player]
	var racing: bool = _countdown <= 0.0 and not _result_shown
	var ext: bool = _demo.cam_mode != "" or _cinema.active()
	_update_cam_view(dt, racing, ext)
	if _cine != null and racing and bool(_cine.call("camera", dt, _cam)):   # T-515: camera do roteiro
		_speed_fx.update(t.speed, dt)
		return
	if _demo.camera(_cam, path, _player_z(), _player_x(), t.length):
		return
	if _align_camera():
		return
	if _replay != null and _replay.camera(dt, _cam):   # T-611: camera do replay na tela de resultado
		return
	if _cinema.apply_cut(dt, _cam, _trucks[player]):
		_speed_fx.update(t.speed, dt)
		return
	if _cockpit != null and _cockpit.wanted and not ext:      # T-325: 1a pessoa (tambem na contagem curta)
		_shake = maxf(_shake - dt * 2.5, 0.0)
		_shake = maxf(_shake, _impact.take_shake())
		_cockpit.apply(dt, _cam, _cockpit_state(t))
		_speed_fx.update(t.speed, dt)
		_scrape_sparks(t, dt)
		return
	var z: float = _player_z()
	var me: Vector2 = _drawn[player] if _drawn.size() > player else Vector2(z, _player_x())
	if racing and _camv.apply_free(dt, _cam, Vector3(me.x, me.y * Track.ROAD_HALF_WIDTH_M, t.length), t.speed,
			_cam_rival()):                                        # T-198: cinema / orbita
		_speed_fx.update(t.speed, dt)
		_scrape_sparks(t, dt)
		return
	var ex: Array = _speed_fx.camera_extra(t.speed, sim.track.curve_at(z + 30.0), dt)   # atraso na curva + tremor
	var c: Array[Vector3] = _cam_target(z + t.speed * 0.02, _player_x())
	var right: Vector3 = path.right_at(z) * Track.ROAD_HALF_WIDTH_M
	var k: float = 1.0 - exp(-_feel.feel.cam_follow_rate * dt)     # T-219: camera com leve atraso (antes 14)
	_cam.global_position = _cam.global_position.lerp(c[0] + right * float(ex[0]), k)
	var look: Vector3 = c[1] + right * float(ex[1])
	_shake = maxf(_shake - dt * 2.5, 0.0)
	_shake = maxf(_shake, _impact.take_shake())
	var s: float = _shake * _feel.feel.impact_shake_m * _feel.shake_scale()      # T-219: antes 0,25 m fixo
	if s > 0.0:
		_cam.global_position += Vector3(randf_range(-s, s), randf_range(-s, s), randf_range(-s, s))
	_cam.look_at(look, Vector3.UP)
	_cam.global_position += _cam.global_basis * ((ex[2] as Vector3) * _camv.rig.fx_scale() * _feel.shake_scale())
	_cam.global_position += _cam.global_basis * _impact.sway_camera(player) * _feel.shake_scale()   # T-152: a camera sente o tranco
	var fov: float = _camv.rig.chase_fov() + (_speed_fx.fov_extra(t.speed) + t.draft * 6.0) * _camv.rig.fx_scale()
	_cam.fov = lerpf(_cam.fov, fov, minf(3.0 * dt, 1.0))
	if _camv.rig.blending():                                     # T-198: troca de camera suave
		var b: Array = _camv.rig.blend(_cam.global_position, look, fov, _trucks[player].global_position, dt)
		_cam.global_position = b[0]
		_cam.look_at(b[1], Vector3.UP)
		_cam.fov = b[2]
	_speed_fx.update(t.speed, dt)
	_scrape_sparks(t, dt)
	_feel.log_frame(dt, t, _cam.fov, _shake)


## T-325: camera de dentro da cabine (so apresentacao). A cabine vem da cabine do jogador e da peca de interior.
func _setup_cockpit(q: int, env: Environment) -> void:
	if _trucks.size() <= player or _trucks[player].model == null:
		return
	_cockpit = CockpitGlue.new()
	add_child(_cockpit)
	var interior: String = gs.installed_id("interior") if gs != null and gs.has_method("installed_id") else ""
	# T-391: banco, volante, painel, console e radio instalados (so aparecem aqui dentro); --interior-parts= (prints) forca
	var fit: Dictionary = InteriorParts.forced_from_args(OS.get_cmdline_user_args())
	if fit.is_empty() and gs != null and gs.get("profile") is Dictionary:
		fit = InteriorParts.fit_of((gs.profile as Dictionary).get("installed", {}) as Dictionary)
	_cockpit.setup(_trucks[player], interior, q, env, sim.trucks[player].engine.redline_rpm, _camv.button, fit)
	_cockpit.set_pitch_add(CockpitView.TOUCH_PITCH_DEG if _hud.touch_layout else 0.0)
	_camv.cockpit = _cockpit
	if _touch != null:                               # T-514: o botao do volante na tela acende enquanto estiver dentro
		_touch.set_lit("cockpit", _cockpit.wanted)
		_cockpit.toggled.connect(func(on: bool) -> void: _touch.set_lit("cockpit", on))
	_cockpit.changed.connect(func(inside: bool) -> void:
		_camv.in_cab = inside
		# Marco (2026-11-06): on the phone the big HUD speedometer covered the wheel/dash; the dash already shows speed
		if _hud != null and _hud.touch_layout and _hud.gauge != null:
			_hud.gauge.visible = not inside
		if _audio != null and _audio.player_engine != null:
			_audio.player_engine.set_interior(inside))


## T-325: para onde o jogador olha (--look= das capturas vale tambem dentro da cabine).
func _cockpit_look() -> int:
	if _camv != null and _camv.look.forced != RaceLook.Dir.NONE:
		return _camv.look.forced
	return input.look_dir() if input != null else RaceLook.Dir.NONE


## T-325: o que a cabine mostra neste quadro (so leitura do estado da corrida).
func _cockpit_state(t: TruckSim) -> Dictionary:
	var z: float = _player_z()
	var m: TruckMotion = _feel.motions[player] if _feel.motions.size() > player else null
	var hz: bool = t.signal_dir == 0 and HudStatus.hazard(t, sim.time, _countdown <= 0.0)
	return {"speed": t.speed, "rpm": t.rpm, "boost": t.boost, "engine": float(t.systems["engine"]),
		"progress": z / maxf(sim.track.length_m, 1.0), "signal": 2 if hz else t.shown_signal(), "brake": t.brake_lamp,
		"lights": _lights_state, "passing": t.passing_active, "lat_acc": m.lat_acc if m != null else 0.0,
		"long_acc": m.long_acc if m != null else 0.0, "curv": _feel.curvature(z + t.length * 0.8), "lean": t.lean(),
		"steer": _steer_smooth, "gear": t.gear, "hit": clampf(_shake, 0.0, 1.0) * _feel.shake_scale(),
		"look": _cockpit_look(),
		"sway": CockpitMotion.sway_scale(Settings.cockpit_sway, Settings.fx_reduce_shake),
		"mirror": _camv.mirror != null and _camv.mirror.enabled,
		"fov_extra": (_speed_fx.fov_extra(t.speed) * 0.35 + t.draft * 2.0) if Settings.fx_speed else 0.0}


## T-198: letterbox, retrovisor (com o caminhao mais perto atras) e estado das cameras.
func _update_cam_view(dt: float, racing: bool, external_cut: bool) -> void:
	var pz: float = _player_z()
	var gap: float = INF
	var is_rival: bool = false
	for k in sim.trucks.size():
		if k == player or sim.trucks[k].z >= pz:
			continue
		var g: float = maxf(pz - (sim.trucks[k].z + sim.trucks[k].length), 0.0)
		if g < gap:
			gap = g
			is_rival = k in _rival_idx
	var me: Vector2 = _drawn[player] if _drawn.size() > player else Vector2(pz, _player_x())
	_camv.update(dt, racing, external_cut, path, me.x, me.y, gap, is_rival)


## Rival da camera cinema: o da rota, ou o caminhao mais perto (corrida rapida). Vector3(z, lateral m, comprimento).
func _cam_rival() -> Vector3:
	var best: int = _rival_idx[0] if not _rival_idx.is_empty() else -1
	if best < 0:
		var d: float = INF
		for k in sim.trucks.size():
			if k != player and absf(sim.trucks[k].z - _player_z()) < d:
				d = absf(sim.trucks[k].z - _player_z())
				best = k
	if best < 0:
		return Vector3(NAN, 0.0, 0.0)
	var r: TruckSim = sim.trucks[best]
	var d2: Vector2 = _drawn[best] if _drawn.size() > best else Vector2(r.z, r.x)
	return Vector3(d2.x, d2.y * Track.ROAD_HALF_WIDTH_M, r.length)


## Faiscas ao raspar na mureta (a sim prende o caminhao no limite lateral |x| = 1,6).
func _scrape_sparks(t: TruckSim, dt: float) -> void:
	_scrape_t -= dt
	if absf(t.x) < 1.58 or t.speed < 8.0 or _scrape_t > 0.0:
		return
	_scrape_t = 0.06
	if _impact.enabled:
		_fx.sparks(_impact.zone_point(player, "left" if t.x < 0.0 else "right"), 6.0, _impact.amount)


func _update_hud() -> void:
	_update_truck_lights()
	if _touch != null:
		_hud.touch_layout = _touch.active        # T-362: o HUD acompanha os controles na tela
	if _hint != null and is_instance_valid(_hint):
		_hint.tick(_countdown, _hud_layer.visible)
	_hud.countdown = _countdown
	_hud.rival_idx = _rival_idx[0] if not _rival_idx.is_empty() else -1
	_hud.cargo_notice = _cargo_notice
	_hud.amber = maxf(1.0 - tod.day_amount, _tunnel.amount)     # T-202: gauge backlight (amber at night / tunnel)
	_hud.tunnel = _tunnel.amount
	_hud.headlights = tod.headlights or _tunnel.amount > 0.3
	if _hud_demo:
		HudDemo.hold_signal(sim.trucks[player])
		_hud.segments.pin(0)
	_curve_feedback(sim.trucks[player])
	for k in sim.trucks.size():
		var eng: float = float(sim.trucks[k].systems["engine"])
		_fx.set_smoke(k, _trucks[k], clampf((60.0 - eng) / 60.0, 0.0, 1.0))


## Curva rapida demais (T-132): vibra ao chegar no limite e ao escapar e treme a camera; o aviso escrito e do RaceHud.
func _curve_feedback(t: TruckSim) -> void:
	var warn_full: bool = _countdown <= 0.0 and t.curve_warning(sim.track) >= 1.0
	if (t.escaping and not _was_escaping) or (warn_full and not _was_warn_full):
		Haptics.pulse(220 if t.escaping else 70)
	if t.escaping:
		_shake = maxf(_shake, 0.25)
	if t.hard_braking:                         # T-144: freada forte treme de leve (e vibra no comeco)
		if _impact.enabled:
			_shake = maxf(_shake, 0.1 + 0.18 * t.brake_intensity)
		if not _was_hard_braking:
			Haptics.pulse(int(30.0 + 50.0 * t.brake_intensity))
	_was_hard_braking = t.hard_braking
	_was_escaping = t.escaping
	_was_warn_full = warn_full


## Luzinhas e farois: acesos de noite/fim de tarde e quando o jogador esta num tunel (de dia ficam fracos).
func _update_truck_lights() -> void:
	var inside: bool = _tunnel.amount > 0.3
	var glow: float = maxf(tod.mural_glow, MuralGlow.TUNNEL) if inside else tod.mural_glow   # T-155: mural no tunel
	if glow != _mural_glow_state:
		_mural_glow_state = glow
		for k in _trucks.size():
			_trucks[k].set_mural_glow(glow)
	var on: bool = tod.headlights or inside
	if on == _lights_state:
		return
	_lights_state = on
	for k in _trucks.size():
		_trucks[k].set_lights_on(on)
		_trucks[k].set_headlights(on)


## Linhas do aviso de carga mostrado na contagem regressiva (contrato do Mercado).
func _build_cargo_notice(c: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if c.is_empty() or not c.has("cargo"):
		return out
	out.append("%s · %.1f t" % [Tr.t("cargo." + String(c["cargo"])), float(c["weight_t"])])
	out.append(Tr.t("cargo.trait." + String(c.get("trait", "normal"))))
	return out


## Lado da camera do corte: o lado com menos caminhoes perto (+1 = direita do jogador, -1 = esquerda).
func _cut_side() -> float:
	var me: TruckSim = sim.trucks[player]
	var bias: float = 0.0
	for k in sim.trucks.size():
		if k != player and absf(sim.trucks[k].z - me.z) < 40.0:
			bias += signf(sim.trucks[k].x - me.x)
	return -1.0 if bias > 0.0 else 1.0


## Quanto espera (corte de chegada + banner) antes da tela de resultado.
func _end_delay() -> float:
	return TIMEOUT_SCREEN_DELAY if sim.trucks[player].timed_out else END_SCREEN_DELAY


func _show_result() -> void:
	var res: Dictionary = _final_result if not _final_result.is_empty() else sim.result_for(player)
	if _dopamine != null:
		_dopamine.apply_result(res)                  # T-321 (nao soma duas vezes)
	if _debug_start:
		res["debug_start"] = true                    # T-328: tempo de depuracao nao e recorde do trecho
	print("RESULTADO: ", res)
	_audio.finish_race(int(res["position"]) == 1)
	if not gs.rival_test.is_empty():               # T-314: teste rapido do editor de rivais (nada vai para o perfil)
		_open_result(res, String(gs.rival_test.get("back", "res://scenes/menu/main_menu.tscn")))
		return
	var rv_enc: RivalDef = _route_rival()
	if rv_enc != null:                             # T-314: mais um encontro com este rival (escolhe o nivel da proxima)
		print("RIVAL_T314 encontro %s = %d" % [rv_enc.id, RivalAppearance.record(gs.profile, String(rv_enc.id))])
	EcoGame.settle(gs, res, EcoGame.race_ctx(gs, _eco_kind(), String(route.id) if route != null else "", int(sim.freight)))   # T-434
	EcoGame.note_crash_cost(gs, res, sim.trucks[player])   # T-436: "as batidas custaram" (antes de gravar o dano no perfil)
	gs.apply_race_result(res, String(route.id) if route != null and not _quick() else "", sim.trucks[player])   # T-354: rapida nao grava recorde
	var stage: CampaignStageDef = _stage()
	if stage != null:                             # T-313: progresso e premio da etapa; a Campanha mostra o dialogo de depois
		print("CAMPANHA_T313 ", String(stage.id), " ", gs.apply_campaign_result(res))
	_open_result(res, "res://scenes/menu/main_menu.tscn", stage)


## Tela de resultado numa camada propria SEM escala (layout por containers, T-138). `next_scene` = para onde o CONTINUAR leva.
func _open_result(res: Dictionary, next_scene: String, stage: CampaignStageDef = null) -> void:
	_hud_layer.visible = false                   # HUD e toque somem: a tela de resultado fica limpa
	_cinema.start_cut("result", 1e6, -1.0)       # T-310: a corrida fica ao fundo, caminhao do jogador a esquerda do painel
	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	var screen := ResultScreen.new()
	layer.add_child(screen)
	screen.show_result(res)
	ScreenTutorials.result_opened(screen, not online and gs.rival_test.is_empty() and not _debug_start and _cine == null)   # T-630
	if stage != null:                            # T-369: o chefe reage (bravo e serio / debochando) no canto da tela
		screen.add_reaction(stage, String(res.get("outcome", "win")) == "win" and int(res.get("position", 1)) == 1)
		if screen.reaction != null and _voice != null and _voice.vplayer != null:   # T-483: the boss's reaction never
			var vp: VoicePlayer = _voice.vplayer                                     # plays over his race line
			screen.reaction.line_started.connect(func(i: int, _e: String) -> void:
				if i == 0 and is_instance_valid(vp):
					vp.stop())
	screen.continue_pressed.connect(func() -> void: SceneFader.go(get_tree(), next_scene))
	if _cinematic != null:
		_cinematic.add_photo(layer)                  # T-606: photo-finish (chegada com menos de 0,3 s)
	if _replay != null:
		_replay.play(layer)                          # T-611: replay do melhor momento atras do painel


## T-434: tipo da corrida para a economia (pagamento, combustivel, cansaco do trecho).
func _eco_kind() -> String:
	if _quick():
		return "quick"
	return "stage" if _stage() != null else "freight"


## T-354: corrida rapida (menu CORRIDA RAPIDA, trecho e clima escolhidos): sem rival, sem prazo, frete fixo de antes,
## nao grava recorde nem encontro. So offline e fora da Campanha/teste do rival.
func _quick() -> bool:
	return not online and gs != null and bool(gs.pending_quick) and gs.pending_stage == null and gs.rival_test.is_empty()


## T-313: etapa da Campanha desta corrida (so offline; com --route= de outra rota a etapa nao vale).
func _stage() -> CampaignStageDef:
	if online or gs == null or gs.pending_stage == null or route == null:
		return null
	return gs.pending_stage if String(gs.pending_stage.race_route_id()) == String(route.id) else null


## T-370: StageDef da etapa da Campanha desta corrida (so offline, sem teste rapido do editor, e so se tiver musica).
func _load_stage_def() -> StageDef:
	if not StageDef.ACTIVE_IN_RACE or online or gs == null or gs.pending_stage == null or route == null or not gs.rival_test.is_empty():
		return null
	var cs: CampaignStageDef = gs.pending_stage
	if String(cs.race_route_id()) != String(route.id):
		return null
	var sd: StageDef = cs.stage_def()
	return sd if sd != null and sd.has_music() else null


func _route_rival() -> RivalDef:
	if not online and not gs.rival_test.is_empty():   # T-314: teste rapido do editor (rival e nivel escolhidos)
		return RivalCatalog.find(String(gs.rival_test.get("rival", "")))
	if _quick():
		return null                                   # T-354: corrida rapida num trecho = 1 + 3 bots, sem rival nem encontro
	if _stage() != null:
		return _stage().rival()
	if route == null or String(route.rival_id) == "":
		return null
	return RivalCatalog.find_or_stub(String(route.rival_id), "rota %s" % route.id)   # T-511: rival apagado = bot generico


# ---------------------------------------------------------------- T-156: abertura "frente a frente"

## Decide a versao (cheia, curta, nenhuma) e monta a abertura. Depuracao: --intro=full|short|none, --no-intro;
## --start= e --demo= desligam (as capturas e medicoes antigas continuam iguais).
func _setup_intro(args: PackedStringArray) -> void:
	var forced: String = ""
	for a in args:
		if a.begins_with("--intro="):
			forced = a.substr(8)
	var pair: Array[int] = [player, -1]
	var cards: Array[Dictionary] = []
	var kind: String = DuelPlan.NONE
	var figure: String = ""                      # T-301: figura 3D do rival na apresentacao (RivalDef.figure)
	var guardians: Array[Dictionary] = DuelGuardians.classic()   # T-441: arte do guardiao de cada lado
	if online:
		kind = String(Net.pending_setup.get("intro", DuelPlan.NONE)) if forced == "" else forced
		pair = DuelPlan.online_pair(Net.pending_setup["grid"], player)
		for k in pair:
			for e in Net.pending_setup["grid"]:
				if int(e["idx"]) == k:
					cards.append(DuelCards.online(e, sim.trucks[k], int(Net.pending_setup["seed"])))
					if k == player:               # T-485: on my screen, my own Profile photo (the others see the gallery one)
						cards[-1]["avatar"] = AvatarDraw.local(gs)
		if _net_racing:
			kind = DuelPlan.NONE
	else:
		var rv: RivalDef = _route_rival()
		var key: String = "%s:%s" % [route.id, rv.id] if rv != null else ""
		var rematch: bool = key != "" and String(gs.last_duel_key) == key
		if rv != null:
			pair = [player, 1]
			cards = [DuelCards.player(gs, hash(key)), DuelCards.rival(rv, sim.trucks[1])]
			figure = rv.figure
			guardians = DuelGuardians.pair(String(gs.protagonist()), String(rv.id))
		var debug_off: bool = _countdown <= 0.0 or _demo.active() or "--no-intro" in args
		kind = DuelPlan.pick_offline(rv != null, sim.trucks.size(), rematch, forced if forced != "" else (DuelPlan.NONE if debug_off else ""))
		if kind != DuelPlan.NONE:
			gs.last_duel_key = key
	if kind == DuelPlan.FULL and (pair[1] < 0 or cards.size() < 2):
		kind = DuelPlan.SHORT
	_intro = DuelIntro.new()
	add_child(_intro)
	_intro.online = online
	_intro.demo = _demo
	_intro.audio = _audio
	_intro.sun = _sun
	if pair[1] >= 0:
		var j: int = pair[1] if pair[1] < player else pair[1] - 1        # _rival_audio: os outros caminhoes em ordem
		_intro.rival_engine = _rival_audio[j] if j < _rival_audio.size() else null
		var h: String = _horns[pair[1]] if pair[1] < _horns.size() else ""
		_intro.rival_horn = h if h.begins_with("horn_musical") else "horn_musical_1"
	for a in args:                                   # T-301 depuracao: --rival-figure=rival1 (qualquer rota) | none
		if a.begins_with("--rival-figure="):
			figure = "" if a.substr(15) == "none" else a.substr(15)
	_intro.rival_figure = figure
	_intro.guardians = guardians
	_intro.finished.connect(_on_intro_finished)
	if not online and bool(gs.rival_test.get("intro_only", false)):   # T-314: "Ver intro do duelo" volta ao editor
		_intro.finished.connect(func() -> void: SceneFader.go(get_tree(), String(gs.rival_test.get("back", "res://scenes/menu/main_menu.tscn"))))
	_intro.prepared.connect(func() -> void:          # T-208: abertura preparada (shaders aquecidos)
		LoadClock.mark("abertura_preparada")
		if online:
			Net.race_loaded())
	_intro.setup(kind, tod, _trucks, pair, cards, DuelCards.place_of(route))
	if _intro.running():
		_cam.attributes = UltraLook.intro_attributes(int(Settings.quality))   # T-189: profundidade de campo (Ultra)
		_hud_layer.visible = false
		print("ABERTURA: %s (%.1f s antes da contagem)" % [kind, DuelPlan.intro_seconds(kind)])


func _on_intro_finished() -> void:
	_cam.attributes = null
	_hud_layer.visible = not _nohud and not get_tree().paused
	_lights_state = not (tod.headlights or _tunnel.amount > 0.3)    # reaplica as luzes da hora do dia
	_update_truck_lights()
	if not online:
		_countdown = Protocol.COUNTDOWN_SECONDS
	_update_visuals(1.0, 0.0)
	_snap_camera()


## Quadro da abertura: a simulacao nao anda; o resto do mundo segue vivo (transito parado, trens, capturas).
func _intro_frame(dt: float) -> void:
	_cinema.update_flash(dt)
	_traffic3d.refresh()
	if _life != null:                      # T-189: passaros e fumaca seguem vivos na abertura
		_life.update(dt, _player_z(), _cam.global_position, _tunnel.amount, sim.trucks[player].speed)
	_demo.update(get_viewport(), sim.trucks[player], dt)
	if _intro.skipped:                     # online depois de pular: espera na largada, na tomada do alinhamento
		_update_visuals(1.0, dt)
		_align_camera()


## Online: segundos desde que o servidor comecou a contagem (setup + ping; igual em todos os clientes).
func _net_elapsed() -> float:
	if not Net.race_clock_started:                  # T-208: o servidor ainda espera alguem montar a corrida
		return 0.0
	var total: float = float(Net.pending_setup.get("countdown_total", Protocol.COUNTDOWN_SECONDS))
	return DuelPlan.online_elapsed(total, float(Net.pending_setup.get("countdown", total)), Net.pending_setup_msec,
		Time.get_ticks_msec(), Net.ping_ms)


## Tomada do alinhamento (comeco da contagem): alto atras do grid, descendo ate a camera da corrida.
func _align_camera() -> bool:
	if _intro == null or _intro.kind == DuelPlan.NONE or _countdown <= 0.0:
		return false
	var pr: float = DuelShots.align_progress(_countdown)
	if pr < 0.0:
		return false
	var zf: float = -INF
	var xm: float = 0.0
	for t in sim.trucks:
		zf = maxf(zf, t.z)
		xm += t.x
	var c: Array[Vector3] = _cam_target(_player_z(), _player_x())
	DuelShots.align_camera(_cam, path, zf, xm / float(sim.trucks.size()), pr, c[0], c[1])
	return true


## Capturas (--shots=) do alinhamento e da contagem.
func _intro_count_shots(before: float) -> void:
	if _intro == null or _intro.kind == DuelPlan.NONE:
		return
	if before > 2.4 and _countdown <= 2.4:
		_demo.queue_shot("duelo_5_alinhamento", 0.0)
	if before > 1.0 and _countdown <= 1.0:
		_demo.queue_shot("duelo_6_contagem", 0.0)
	if _intro.kind == DuelPlan.FULL:                 # T-204: prints da contagem no relogio da abertura (5,5 / 6,5 / 7,5 s)
		var total: float = DuelPlan.total_seconds(DuelPlan.FULL)
		for st in DuelPlan.COUNT_SHOT_TIMES:
			var left: float = total - st
			if before > left and _countdown <= left:
				_demo.queue_shot("abertura_%05.2fs" % st, 0.0)


## Depuracao (--fps-log): quantas superficies (≈ chamadas de desenho) cada parte da cena tem.
func _print_surface_budget() -> void:
	var out: Dictionary = {}
	for c in get_children():
		var key: String = c.get_class() if c.get_script() == null else String(c.get_script().get_global_name())
		var n: int = 0
		for m in c.find_children("*", "GeometryInstance3D", true, false) + ([c] if c is GeometryInstance3D else []):
			if m is MeshInstance3D and (m as MeshInstance3D).mesh != null:
				n += (m as MeshInstance3D).mesh.get_surface_count()
			elif m is MultiMeshInstance3D and (m as MultiMeshInstance3D).multimesh != null and (m as MultiMeshInstance3D).multimesh.mesh != null:
				n += (m as MultiMeshInstance3D).multimesh.mesh.get_surface_count()
		out[key] = int(out.get(key, 0)) + n
	print("SUPERFICIES: ", out)
