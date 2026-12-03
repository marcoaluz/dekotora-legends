class_name BotClient
extends Node
## Cliente automatico (headless) para testar o multiplayer de ponta a ponta sem celular:
## conecta, cria ou entra numa sala, fica pronto, (se for o anfitriao) inicia a corrida, dirige com
## BotDriver usando predicao/reconciliacao e imprime o resultado.
## Uso:  godot --headless --path game -- --bot-client --ip=127.0.0.1 --port=24600 --name=Ana --code=AAAAAAAA --create --players=2
##       godot --headless --path game -- --bot-client --join=KX4T9Q --name=Beto --code=BBBBBBBB
## Opcoes: --route=kanto_1_coast --bots=1 --latency=150 --loss=0.02 --nopredict --quit-after=240

var host_mode: bool = false
var join_code: String = ""
var expected_players: int = 2
var route: String = "kanto_1_coast"
var bots: int = 1
var sync: ClientSync
var driver: BotDriver
var racing: bool = false
var _acc: float = 0.0
var _started_sent: bool = false
var _elapsed: float = 0.0
var _wrecks_max: int = 0                  # T-183: mais carros acidentados vistos ao mesmo tempo (vindos do servidor)
var _thrown_events: int = 0               # T-183: batidas que arremessaram carro do transito
var _voice_events: int = 0                # T-276: falas recebidas (evento "voice")
var _voice_mine: int = 0                  # T-276: falas do proprio botao de voz que voltaram do servidor
var _voice_acc: float = 0.0
var _combo_events: int = 0                # T-321: eventos "combo" do meu caminhao (o servidor conta)
var _combo_best: int = 0
var _combo_breaks: int = 0
var _combo_other: int = 0                 # combo de outro caminhao (o cliente so mostra o proprio)
var _body: String = ""
var _max_runtime: float = 300.0
var _log_acc: float = 0.0
var _name: String = "Bot"
var _err_max: float = 0.0               # T-152: maior erro da predicao (m, ao longo da pista) na corrida
var _err_sum: float = 0.0
var _err_n: int = 0
var _err_big: int = 0                   # snapshots com erro acima de 1 m
var _start_predicted_msec: int = 0      # T-156: hora da largada pelo relogio da abertura (setup + ping)
var _horn: String = ""                  # T-173: --horn=ID
var _voice_id: String = ""              # T-276: --voice=ID (voz do botao de voz)
var _exhaust: String = ""               # T-173: --exhaust=ID
var _load_delay: float = 0.0            # T-208: --load-delay=MS (simula um celular lento montando a corrida)
var _perf_rule: String = ""             # T-600: --perf-rule=equal (anfitriao cria a sala "Desempenho igual para todos")


func _ready() -> void:
	var ip: String = "127.0.0.1"
	var port: int = Protocol.DEFAULT_PORT
	var code: String = "BOTCODE1"
	var gs: Node = get_node("/root/GameState")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--ip="):
			ip = a.substr(5)
		elif a.begins_with("--port="):
			port = int(a.substr(7))
		elif a.begins_with("--name="):
			_name = a.substr(7)
		elif a.begins_with("--code="):
			code = a.substr(7)
		elif a == "--create":
			host_mode = true
		elif a.begins_with("--join="):
			join_code = a.substr(7)
		elif a.begins_with("--players="):
			expected_players = int(a.substr(10))
		elif a.begins_with("--route="):
			route = a.substr(8)
		elif a.begins_with("--bots="):
			bots = int(a.substr(7))
		elif a.begins_with("--latency="):
			Net.debug_latency_ms = int(a.substr(10))
		elif a.begins_with("--loss="):
			Net.debug_loss = float(a.substr(7))
		elif a.begins_with("--max-runtime="):
			_max_runtime = float(a.substr(14))
		elif a.begins_with("--body="):
			_body = a.substr(7)
		elif a.begins_with("--horn="):
			_horn = a.substr(7)
		elif a.begins_with("--voice="):
			_voice_id = a.substr(8)
		elif a.begins_with("--exhaust="):
			_exhaust = a.substr(10)
		elif a.begins_with("--perf-rule="):
			_perf_rule = a.substr(12)
		elif a.begins_with("--load-delay="):
			_load_delay = float(a.substr(13)) / 1000.0
		elif a.begins_with("--token="):          # T-454: server in account mode (tools/net_test.sh with ACCOUNT=1)
			Net.access_token = a.substr(8)
	# perfil proprio e isolado para este bot (nao mexe no perfil real do Marco)
	gs.save_path = "user://botclient_%s.json" % code
	gs.new_profile()
	gs.profile["player_code"] = code
	if _body != "":
		gs.profile["body"] = _body      # testa outra carroceria na rede (ex.: graneleira)
	Net.player_name = _name
	Net.welcome.connect(_on_welcome)
	Net.account_received.connect(func(acc: Dictionary) -> void:
		print("[botclient %s] CONTA_T454: %s #%04d direitos=%s gemas=%d convidado=%s" % [_name, acc["display_name"],
				int(acc["name_tag"]), str(acc["entitlements"]), int(acc["gems"]), str(acc["anonymous"])]))
	Net.error_received.connect(func(m: String) -> void: print("[botclient %s] erro do servidor: %s" % [_name, m]))
	Net.room_joined.connect(func(c: String) -> void: print("[botclient %s] entrou na sala %s" % [_name, c]))
	Net.lobby_updated.connect(_on_lobby)
	Net.race_setup_received.connect(_on_setup)
	Net.snapshot_received.connect(func(d: PackedByteArray) -> void:
		if sync != null:
			sync.on_snapshot(d, Time.get_ticks_msec())
			if racing:
				var e: float = absf(sync.last_error.x)
				_err_max = maxf(_err_max, e)
				_err_sum += e
				_err_n += 1
				_err_big += 1 if e > 1.0 else 0)
	Net.damage_received.connect(func(d: Dictionary) -> void:
		if sync != null:
			sync.apply_damage(d))
	Net.events_received.connect(_on_events)
	Net.race_state_changed.connect(func(s: int) -> void:
		print("[botclient %s] estado da sala: %d" % [_name, s])
		if s == Protocol.RoomState.COUNTDOWN and sync != null:   # T-208: todos montaram; o relogio comum comeca agora
			_predict_start(Net.pending_setup)
		if s == Protocol.RoomState.RACING and _start_predicted_msec > 0:
			print("[botclient %s] LARGADA: o servidor largou %d ms depois da hora prevista pelo relogio da abertura" % [_name, Time.get_ticks_msec() - _start_predicted_msec])
		racing = s == Protocol.RoomState.RACING)
	Net.race_ended.connect(_on_end)
	Net.disconnected_from_server.connect(func() -> void:
		print("[botclient %s] desconectado" % _name)
		get_tree().quit(2))
	Net.connection_failed.connect(func() -> void:
		print("[botclient %s] falha de conexao" % _name)
		get_tree().quit(3))
	var err: int = Net.connect_to(ip, port)
	print("[botclient %s] conectando em %s:%d (%d)" % [_name, ip, port, err])


func _on_welcome(profile: Dictionary) -> void:
	print("[botclient %s] conectado; dinheiro %d, codigo %s" % [_name, int(profile["money"]), profile["player_code"]])
	var gs: Node = get_node("/root/GameState")
	# T-173: buzina e escapamento como um jogador faria na garagem online (acoes repassadas ao servidor, que valida)
	if _horn != "":
		gs.set_horn(_horn)
	if _voice_id != "":
		gs.set_voice(_voice_id)
	if _exhaust != "":
		if not gs.owns_mech(_exhaust):
			gs.buy_mech(_exhaust)
		gs.install_mech(_exhaust)
	if not host_mode:                            # T-273: cabine trocada, cor da cabine e modelo salvo, tudo pela rede
		if gs.buy(gs.part("visor_single_line")):
			gs.install("visor_single_line")   # T-389: era visor_basic (classica, saiu da loja)
		gs.set_paint("cab", "#2b2f3a")
		gs.save_preset("cab", "Rede: teste")
		gs.select_cab("jac")
		gs.load_preset("cab", "Rede: teste")
		# T-272 etapa 3: grade x frisos (instalar os frisos tira a grade, no servidor tambem) e compra de peca que nao cabe
		# mandada direto ao servidor (como um cliente adulterado): o servidor recusa sozinho e diz o motivo
		for id in ["grille_bars_led", "front_trim_set"]:
			if gs.owns(id) or gs.buy(gs.part(id)):
				gs.install(id)
		gs.select_body("graneleira")
		gs.action_performed.emit("buy_part", "rocket_round")
		gs.select_body("base")
		# T-272 etapa 4a: LED do retrovisor (opcao paga, guardada no servidor) e farois auxiliares recusados no servidor
		# quando o para-choque instalado ja tem luzes (P14)
		if gs.owns("mirror_stay_l") or gs.buy(gs.part("mirror_stay_l")):
			gs.install("mirror_stay_l")
			gs.set_part_ledopt("mirror_stay_l", true)
		if gs.owns("fb_wrap_lamps") or gs.buy(gs.part("fb_wrap_lamps")):
			gs.install("fb_wrap_lamps")
		# T-281: os farois agora encaixam no para-choque de paineis de luz (o servidor aceita); a unica recusa que sobrou e
		# a extensao no para-choque de FABRICA das planas/Canter (motivo novo)
		if gs.owns("aux_cannon") or gs.buy(gs.part("aux_cannon")):
			gs.install("aux_cannon")
		var cab_was: String = String(gs.profile.get("cab", ""))
		gs.select_cab("flat_wide")
		gs.uninstall("front_bumper")
		if gs.owns("bumper_extension_lip") or gs.buy(gs.part("bumper_extension_lip")):
			gs.install("bumper_extension_lip")
		gs.action_performed.emit("install", "aux_cannon")
		gs.select_cab(cab_was)
		# T-272 etapa 6: placas compradas (frente com a cabine, tras com a carga) e contorno da porta de tras recusado na
		# graneleira (so bau fechado) pelo servidor
		for id in ["plate_led_front", "plate_bulbs_rear"]:
			if gs.owns(id) or gs.buy(gs.part(id)):
				gs.install(id)
		gs.select_body("graneleira")
		# T-283 (D4/D3): o contorno da porta de tras agora cabe na graneleira (tampa de tras); tampa direita com o mural de
		# fabrica (estilo img, guardado no servidor); mural da loja recusado na graneleira (a imagem vai nas Tampas)
		if gs.owns("boxlight_neon_rear") or gs.buy(gs.part("boxlight_neon_rear")):
			gs.install("boxlight_neon_rear")
		if gs.owns("gate_paint_r") or gs.buy(gs.part("gate_paint_r")):
			gs.install("gate_paint_r")
		gs.set_part_img("gate_paint_r", "color")
		gs.set_part_img("gate_paint_r", "factory")
		if gs.owns("mural_ryu_kumo") or gs.buy(gs.part("mural_ryu_kumo")):   # (comprar pode: vale nas tampas)
			gs.action_performed.emit("install", "mural_ryu_kumo")
		# T-282: segunda parte do teto POR BAIXO do deque (posicao guardada no servidor, acao set_part_pos)
		for id in ["deck_led_box", "roofbox_led"]:
			if gs.owns(id) or gs.buy(gs.part(id)):
				gs.install(id)
		gs.set_part_pos("roofbox_led", "under")
		gs.select_body("base")
		# T-291: neon de chao entre as rodas (peca nova, cor da luz guardada no servidor no estilo `neon`)
		if gs.owns("underglow_twin") or gs.buy(gs.part("underglow_twin")):
			gs.install("underglow_twin")
			gs.set_part_light("underglow_twin", "neon", "rosa")
			gs.set_part_pattern("underglow_twin", "sequential")   # T-340: modo das luzes da peca (acao set_part_pattern)
	if not host_mode and PerfRules.on():         # T-600: Oficina pela rede (o servidor confere preco, saldo e trava)
		gs.perf_up("tires")                      # N2 (sem trava): comprado aqui e no servidor
		gs.action_performed.emit("perf_up", "tires")   # como cliente adulterado: N3 sem vencer a fase 3 -> o servidor recusa
	var loadout: Dictionary = gs.truck_descriptor()
	if host_mode:
		var rules: Dictionary = Protocol.default_rules()
		rules["route"] = route
		rules["bots"] = bots
		if _perf_rule != "":
			rules[RoomPerf.RULE_KEY] = _perf_rule
		Net.create_room(rules, loadout)
	elif join_code != "":
		Net.join_room(join_code, loadout)


func _on_lobby(state: Dictionary) -> void:
	var members: Array = state["members"]
	var me_ready: bool = false
	for m in members:
		if int(m["peer"]) == Net.my_peer_id:
			me_ready = bool(m["ready"])
	if not me_ready and int(state["state"]) == Protocol.RoomState.LOBBY:
		Net.set_ready(true)
	print("[botclient %s] lobby: sala %s, %d jogadores, estado %d" % [_name, state["code"], members.size(), int(state["state"])])
	if host_mode and not _started_sent and members.size() >= expected_players:
		var all_ready: bool = true
		for m in members:
			if not bool(m["ready"]):
				all_ready = false
		if all_ready:
			_started_sent = true
			print("[botclient %s] todos prontos: iniciando a corrida" % _name)
			Net.start_race()


func _on_setup(setup: Dictionary, my_truck: int) -> void:
	sync = ClientSync.new()
	sync.predict = not ("--nopredict" in OS.get_cmdline_user_args())
	sync.setup(setup, my_truck)
	driver = BotDriver.new(BotDriver.Difficulty.NORMAL, 7 + my_truck, StartGrid.lane_x(my_truck), false, true)
	print("[botclient %s] abertura %s, contagem total %.1f s" % [_name, String(setup.get("intro", "?")), float(setup.get("countdown_total", 0.0))])
	# T-208: um jogador de verdade demora para montar a corrida; o servidor espera todos (--load-delay=MS simula)
	get_tree().create_timer(_load_delay).timeout.connect(func() -> void:
		print("[botclient %s] corrida montada depois de %.1f s: avisando o servidor" % [_name, _load_delay])
		Net.race_loaded())
	print("[botclient %s] corrida montada: %d caminhoes, meu indice %d, predicao %s" % [_name, sync.sim.trucks.size(), my_truck, sync.predict])
	for entry in setup["grid"]:                 # T-173: o som que cada caminhao vai tocar (descritor da rede)
		var lo: Dictionary = entry["loadout"]
		print("[botclient %s] SOM: caminhao %d bot=%s buzina=%s escape=%s motor=%s" % [_name, int(entry["idx"]), str(bool(entry["bot"])),
			String(lo.get("horn", "?")), String(lo.get("exhaust", "?")), String(EngineSounds.from_descriptor(lo)["set"])])
		if lo.has("perf"):                          # T-600: niveis com que o servidor monta cada caminhao
			print("[botclient %s] T600_CORRIDA: caminhao %d bot=%s perf=%s" % [_name, int(entry["idx"]), str(bool(entry["bot"])),
				JSON.stringify(PerfCatalog.full(lo["perf"]))])
		if bool(entry["bot"]):                      # T-272 etapa 3 (P7): bots com viseira/deque/contorno que cabem
			var bp: String = JSON.stringify(lo.get("parts", []))
			print("[botclient %s] BOT_PECAS: caminhao %d modelo=%s viseira=%s pecas=%d" % [_name, int(entry["idx"]),
				String(lo.get("body", "?")), str(bp.contains("visor_")), (lo.get("parts", []) as Array).size()])
		if not bool(entry["bot"]):                  # T-273: cabine e cor da cabine que o servidor guardou
			print("[botclient %s] CABINE: caminhao %d cab=%s cor_cabine=%s viseira=%s" % [_name, int(entry["idx"]), String(lo.get("cab", "?")),
				String(lo.get("cab_paint", "?")), str(JSON.stringify(lo.get("parts", [])).contains("visor_single_line"))])


## T-156: relogio da abertura/largada como o cliente de verdade calcula (inicio do relogio + ping).
func _predict_start(setup: Dictionary) -> void:
	var total: float = float(setup.get("countdown_total", Protocol.COUNTDOWN_SECONDS))
	var left0: float = total - DuelPlan.online_elapsed(total, float(setup["countdown"]), Net.pending_setup_msec, Time.get_ticks_msec(), Net.ping_ms)
	_start_predicted_msec = Time.get_ticks_msec() + int(left0 * 1000.0)
	print("[botclient %s] relogio comum comecou: abertura e contagem de %.1f s, largada prevista em %d ms" % [_name, total, int(left0 * 1000.0)])


func _on_events(events: Array) -> void:
	for e in events:
		if String(e["type"]) in ["truck", "traffic", "finish"]:
			print("[botclient %s] evento: %s" % [_name, JSON.stringify(e)])
		if String(e["type"]) == "traffic" and bool(e.get("thrown", false)):
			_thrown_events += 1
		if String(e["type"]) == "combo" or String(e["type"]) == "combo_break":   # T-321
			if sync != null and int(e["truck"]) == sync.me:
				if String(e["type"]) == "combo":
					_combo_events += 1
					_combo_best = maxi(_combo_best, int(e["value"]))
				else:
					_combo_breaks += 1
			else:
				_combo_other += 1
		if String(e["type"]) == "voice":                # T-276
			_voice_events += 1
			if sync != null and int(e["truck"]) == sync.me:
				_voice_mine += 1
			print("[botclient %s] VOZ: caminhao %d voz=%s fala=%s gatilho=%s" % [_name, int(e["truck"]), String(e["voice"]),
				String(e["line"]), String(e["trigger"])])


func _on_end(result: Dictionary) -> void:
	print("[botclient %s] PRED: erro maximo %.2f m, medio %.3f m, acima de 1 m em %d de %d snapshots" % [
		_name, _err_max, _err_sum / maxf(float(_err_n), 1.0), _err_big, _err_n])
	print("[botclient %s] RESULTADO posicao=%d pagamento=%d fama=%d carga=%.2f tempo=%.1f" % [
		_name, int(result["position"]), int(result["pay"]), int(result["fame"]), float(result["cargo"]), float(result["time"])])
	print("[botclient %s] ACIDENTADOS: carros arremessados (eventos) %d, maximo de acidentados ao mesmo tempo no cliente %d" % [
		_name, _thrown_events, _wrecks_max])
	var gs: Node = get_node("/root/GameState")      # T-273: o perfil que voltou do servidor guardou o modelo salvo
	print("[botclient %s] T273_PERFIL: cab=%s cor_cabine=%s modelos_cabine=%d guardadas=%s" % [_name, String(gs.profile.get("cab", "")),
		gs.paint_of("cab"), gs.presets("cab").size(), JSON.stringify((gs.profile.get("builds", {}) as Dictionary).get("cab", {}).keys())])
	print("[botclient %s] T272E3_PERFIL: grade=%s friso=%s grade_comprada=%s foguete=%s" % [_name, gs.installed_id("grille"),
		gs.installed_id("front_trim"), str(gs.owns("grille_bars_led")), str(gs.owns("rocket_round"))])
	print("[botclient %s] T272E4A_PERFIL: led_retrovisor=%d para_choque=%s farol_aux_comprado=%s farol_aux_instalado=%s" % [_name,
		int(gs.part_style("mirror_stay_l").get("ledopt", -1)), gs.installed_id("front_bumper"), str(gs.owns("aux_cannon")),
		gs.installed_id("aux_lights")])
	var gb: Dictionary = (((gs.profile.get("builds", {}) as Dictionary).get("body", {}) as Dictionary).get("graneleira", {}) as Dictionary)
	print("[botclient %s] T283_PERFIL: tampa_dir=%s img=%s contorno_porta=%s" % [_name, String((gb.get("installed", {}) as Dictionary).get("gate_r", "")),
		String(gs.part_style("gate_paint_r").get("img", "")), str(gs.owns("boxlight_neon_rear"))])
	print("[botclient %s] T291_PERFIL: neon_chao=%s luz=%s" % [_name, gs.installed_id("underglow"),
		String(gs.part_style("underglow_twin").get("neon", ""))])
	print("[botclient %s] T340_PERFIL: neon_chao=%s modo=%s" % [_name, gs.installed_id("underglow"), gs.part_light_mode("underglow_twin")])
	print("[botclient %s] T282_PERFIL: teto=%s posicao=%s deque=%s" % [_name, gs.installed_id("roof_box"),
		String(gs.part_style("roofbox_led").get("pos", "top")), gs.installed_id("andon")])
	print("[botclient %s] T272E6_PERFIL: placa_frente=%s placa_tras=%s contorno_porta_comprado=%s" % [_name,
		gs.installed_id("plate_front"), gs.installed_id("plate"), str(gs.owns("boxlight_neon_rear"))])
	print("[botclient %s] VOZES_REDE: falas recebidas %d, do meu botao %d" % [_name, _voice_events, _voice_mine])
	if PerfRules.on():                              # T-600: o perfil que voltou do servidor
		print("[botclient %s] T600_PERFIL: pneus=%d motor=%d" % [_name, PerfProfile.level(gs.profile, "tires"),
			PerfProfile.level(gs.profile, "engine")])
	print("[botclient %s] COMBO_REDE: eventos %d, melhor x%d, quebras %d, de outros %d, resultado style_best=%d style_bonus=%d" % [
		_name, _combo_events, _combo_best, _combo_breaks, _combo_other, int(result.get("style_best", -1)), int(result.get("style_bonus", -1))])
	print("[botclient %s] BOTCLIENT_DONE" % _name)
	get_tree().create_timer(0.5).timeout.connect(func() -> void: get_tree().quit(0))


func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed > _max_runtime:
		print("[botclient %s] tempo maximo estourou" % _name)
		get_tree().quit(4)
		return
	if not racing or sync == null:
		return
	_acc += delta
	while _acc >= RaceSim.FIXED_DT:
		_acc -= RaceSim.FIXED_DT
		var cmd: Commands = driver.command_for(sync.sim, sync.me, RaceSim.FIXED_DT)
		var tk: int = sync.local_step(cmd)
		Net.send_commands(tk, cmd)
	sync.interpolate(Time.get_ticks_msec(), delta)
	_voice_acc += delta
	if _voice_acc >= 6.0:                          # T-276: aperta o botao de voz de vez em quando (provocacao)
		_voice_acc = 0.0
		Net.send_voice("tap")
	if sync.sim.traffic != null:                    # T-183: carros acidentados que chegaram pelo snapshot
		_wrecks_max = maxi(_wrecks_max, sync.sim.traffic.wreck_count())
	_log_acc += delta
	if _log_acc >= 5.0:
		_log_acc = 0.0
		var t: TruckSim = sync.my_truck()
		print("[botclient %s] z=%.0f vel=%.1f km/h erro_pred=%.3f m snapshots=%d ping=%d ms" % [
			_name, t.z, t.speed * 3.6, sync.last_error.x, sync.snapshots_received, Net.ping_ms])
