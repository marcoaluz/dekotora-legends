extends SceneTree
## T-445: tempo de cada transicao do caminho de verdade (linhas FLOW_T445 + LOAD_T208 no terminal).
## Perfil de teste (user://test_profile_t445.json; nunca o do Marco), piloto ja escolhido, 1a etapa da Campanha.
##   --flow=campaign : menu -> Campanha (tela do rival) -> CORRER (dialogo) -> corrida (abertura) -> resultado -> menu
##   --flow=garage   : menu -> garagem -> menu
##   --flow=opening  : T-462: abertura de verdade (SceneFader + tela de carregamento) ate a tela fechar
## Cada passo imprime o tempo do comando (ms), o tempo ate o 1o quadro desenhado depois dele e os quadros > 50 ms.
## Uso: godot --path game --rendering-method gl_compatibility --resolution 1280x576 -s res://tools_dev/measure_load_t445.gd
##          -- --flow=campaign --quality=1 --life=off [--menu-wait=3] [--no-prefetch] [--intro-wait=10]

var _flow: String = "campaign"
var _menu_wait: float = 3.0
var _intro_wait: float = 10.0
var _t: float = 0.0
var _step: String = "inicio"
var _step_t: float = 0.0
var _step_usec: int = 0
var _draw_wait: bool = false
var _phase: int = 0
var _scene_seen: Node = null
var _boot_usec: int = 0
var _prefetch_done: bool = false
var _hold: Array = []                  # experiment: --hold=ABS_LIST preloads these resources in the menu
var _hold_file: String = ""
const RACE := "res://scenes/race/race3d.tscn"
var _closed_ms: int = -1               # T-462 --flow=opening: when the loading screen closed
var _last_spike_ms: int = 0


func _initialize() -> void:
	_boot_usec = Time.get_ticks_usec()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--flow="):
			_flow = a.substr(7)
		elif a.begins_with("--menu-wait="):
			_menu_wait = float(a.substr(12))
		elif a.begins_with("--hold="):
			_hold_file = a.substr(7)
		elif a.begins_with("--intro-wait="):
			_intro_wait = float(a.substr(13))
	var gs: Node = root.get_node("GameState")
	gs.save_path = "user://test_profile_t445.json"
	gs.new_profile()
	gs.last_duel_key = ""
	gs.call("set_protagonist", "male_protagonist")
	RenderingServer.frame_post_draw.connect(_on_drawn)
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	_begin("abrir_menu")
	if _flow == "opening":                         # T-462: the real opening (SceneFader + loading screen + warm-up)
		(func() -> void: load("res://scripts/ui/components/scene_fader.gd").go(self, "res://scenes/menu/main_menu.tscn")).call_deferred()
		return
	change_scene_to_file("res://scenes/menu/main_menu.tscn")


func _begin(step: String) -> void:
	_step = step
	_step_t = 0.0
	_step_usec = Time.get_ticks_usec()
	_draw_wait = true


func _on_drawn() -> void:
	if _draw_wait:
		_draw_wait = false
		print("FLOW_T445 %-22s 1o quadro em %6d ms" % [_step, (Time.get_ticks_usec() - _step_usec) / 1000])


## Runs `fn`, prints how long the call itself held the main thread, then waits for the next drawn frame.
func _timed(step: String, fn: Callable) -> void:
	_begin(step)
	var t0: int = Time.get_ticks_usec()
	fn.call()
	print("FLOW_T445 %-22s comando   %6d ms" % [step, (Time.get_ticks_usec() - t0) / 1000])


func _process(delta: float) -> bool:
	if delta > 0.05 and _t > 0.0:
		var vp: RID = root.get_viewport_rid()
		print("FLOW_T445 pico %4d ms durante %s (+%.2f s)  process %.0f ms  render cpu %.0f gpu %.0f ms  recursos %d" % [
			int(delta * 1000.0), _step, _step_t, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
			RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu(),
			RenderingServer.viewport_get_measured_render_time_gpu(vp), Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)])
	_t += minf(delta, 0.25)
	_step_t += minf(delta, 0.25)
	if not _prefetch_done and ResourceLoader.load_threaded_get_status(RACE) == ResourceLoader.THREAD_LOAD_LOADED:
		_prefetch_done = true
		print("FLOW_T445 corrida lida em segundo plano (%.1f s desde o inicio)" % ((Time.get_ticks_usec() - _boot_usec) / 1e6))
	var cs: Node = current_scene
	if cs != _scene_seen and cs != null:
		_scene_seen = cs
		print("FLOW_T445 cena nova: %s (%d ms depois do passo %s)" % [cs.scene_file_path, (Time.get_ticks_usec() - _step_usec) / 1000, _step])
	if _flow == "opening":                      # T-462: screen closed, then 3 s more: when was the last frame > 50 ms
		var now_ms: int = (Time.get_ticks_usec() - _boot_usec) / 1000
		if delta > 0.05:
			_last_spike_ms = now_ms
		if _closed_ms < 0 and cs != null and cs.scene_file_path.ends_with("main_menu.tscn") and not root.has_node("SceneFader") 				and _step_t > 0.5:
			_closed_ms = now_ms
			print("FLOW_T445 abertura pronta (tela fechou) em %d ms" % _closed_ms)
		if _closed_ms >= 0 and now_ms - _closed_ms > 3000:
			print("FLOW_T445 menu liso (ultimo quadro > 50 ms) em %d ms" % maxi(_last_spike_ms, _closed_ms))
			return true
		return _t > 90.0
	if _flow == "garage":
		return _garage_flow(cs)
	return _campaign_flow(cs)


func _campaign_flow(cs: Node) -> bool:
	match _phase:
		0:
			if _step_t >= _menu_wait and cs != null and cs.has_method("_show_campaign"):
				_phase = 1
				if _hold_file != "":
					var t0: int = Time.get_ticks_usec()
					for line in FileAccess.get_file_as_string(_hold_file).split(String.chr(10), false):
						_hold.append(load(line.strip_edges()))
					print("FLOW_T445 hold: %d recursos em %d ms" % [_hold.size(), (Time.get_ticks_usec() - t0) / 1000])
				_timed("menu->campanha", func() -> void: cs.call("_show_campaign"))
		1:
			if _step_t >= 2.0:
				var b: Node = cs.find_child("CampaignBriefing", true, false)
				if b == null:
					print("FLOW_T445 ERRO sem CampaignBriefing")
					return true
				_phase = 2
				_timed("CORRER->dialogo", func() -> void: b.call("press_race"))
		2:
			if _step_t >= 1.5:
				var d: Node = _find_dialogue(cs)
				_phase = 3
				if d != null:
					_timed("dialogo->corrida", func() -> void: d.call("finish"))
				else:
					print("FLOW_T445 (sem dialogo: a corrida ja foi pedida)")
					_begin("dialogo->corrida")
		3:
			if cs != null and cs.scene_file_path.ends_with("race3d.tscn") and cs.get("_intro") != null \
					and cs.get("_intro").has_method("running") and cs.get("_intro").call("running"):
				_phase = 4
				_begin("abertura_rodando")
				print("FLOW_T445 abertura comecou %.0f ms depois do CORRER do dialogo" % (_t * 1000.0))
		4:
			if _step_t >= _intro_wait:
				_phase = 5
				_timed("corrida->resultado", func() -> void:
					cs.call("_open_result", load("res://scripts/ui/result_screen.gd").demo_result("result"), "res://scenes/menu/main_menu.tscn"))
		5:
			if _step_t >= 2.5:
				var rs: Node = cs.find_child("*ResultScreen*", true, false)
				_phase = 6
				if rs != null:
					_timed("resultado->menu", func() -> void: rs.emit_signal("continue_pressed"))
				else:
					_timed("resultado->menu", func() -> void: load("res://scripts/ui/components/scene_fader.gd").go(self, "res://scenes/menu/main_menu.tscn"))
		6:
			if cs != null and cs.scene_file_path.ends_with("main_menu.tscn") and _step_t > 3.0:
				print("FLOW_T445 fim (%.1f s)" % _t)
				return true
	return _t > 150.0


func _garage_flow(cs: Node) -> bool:
	match _phase:
		0:
			if _step_t >= _menu_wait and cs != null and cs.has_method("_choose"):
				_phase = 1
				_timed("menu->garagem", func() -> void: cs.call("_choose", "garage"))
		1:
			if cs != null and cs.scene_file_path.ends_with("garage.tscn") and _step_t >= 4.0:
				_phase = 2
				_timed("garagem->menu", func() -> void: load("res://scripts/ui/components/scene_fader.gd").go(self, "res://scenes/menu/main_menu.tscn"))
		2:
			if cs != null and cs.scene_file_path.ends_with("main_menu.tscn") and _step_t > 3.0:
				print("FLOW_T445 fim (%.1f s)" % _t)
				return true
	return _t > 90.0


func _find_dialogue(cs: Node) -> Node:
	for n in cs.find_children("*", "Control", true, false):
		if n.has_signal("finished") and n.has_method("finish") and n.has_method("advance"):
			return n
	return null
