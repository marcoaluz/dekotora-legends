extends TestCase
## T-606 (PROMPT 32 Parte 2; docs/CORRIDA_E_CHEFES.md 6): the cinematic moments (switch corrida_cinematica) are picture and
## sound only. The SAME race with and without them gives the same result bit by bit; the FOV kick, the limit of 1 dramatic
## moment every 20 s, the photo-finish and the single "Reduzir efeitos" key.

const IN_TREE := true


func _flags(names: Array[String]) -> void:
	var f := EconomyFlags.new()
	for n in names:
		f.set(n, true)
	EconomyFlags.use_for_tests(f)


func _race(names: Array[String]) -> Node:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.new_profile()
	_flags(names)                                    # after new_profile (it reloads the switches)
	gs.pending_route = load("res://data/routes/kanto_3_mountain.tres") as RouteDef
	gs.pending_contract = {}
	var scene: Node = (load("res://scenes/race/race3d.tscn") as PackedScene).instantiate()
	seed(4242)                                       # the track events are rolled with randi() (RaceDemo.track_events)
	Engine.get_main_loop().root.add_child(scene)
	return scene


## 20 s of the real race scene (bots, traffic, autoplay) -> a text with every truck's state and the events seen.
func _run(names: Array[String]) -> Array:
	var race: Node = _race(names)
	race._countdown = 0.0
	race._autoplay = true
	if race._intro != null and race._intro.running():
		race._intro.skip()
		race._countdown = 0.0
	for i in 1200:
		race._process(1.0 / 60.0)
	var attached: bool = race.get("_cinematic") != null
	var sim: RaceSim = race.sim
	var out: PackedStringArray = ["t=%.4f" % sim.time]
	for t in sim.trucks:
		out.append("%.6f|%.6f|%.6f|%.6f|%d" % [t.z, t.x, t.speed, t.cargo_integrity(), t.lane_changes])
	for c in sim.traffic.cars:
		out.append("%.5f|%.5f" % [c.z, c.x])
	race.free()
	EconomyFlags.use_for_tests(null)
	return ["\n".join(out), attached]


func test_same_race_with_and_without_the_effects() -> void:
	var off: Array = _run([])
	var off2: Array = _run([])
	check(String(off[0]) == String(off2[0]), "sem efeitos, duas vezes: a mesma corrida (base da comparação)")
	var on: Array = _run(["corrida_cinematica"])
	check(not bool(off[1]), "desligado: nada anexado (a corrida de antes)")
	check(bool(on[1]), "ligado: RaceCinematic anexado")
	check(String(off[0]) == String(on[0]), "mesma corrida bit a bit com e sem efeitos (20 s, bots e trânsito)")
	check_eq(DieselMix.doppler_max, DieselMix.DOPPLER_MAX, "Doppler volta a ±6% quando a corrida fecha")
	check_eq(AudioServer.playback_speed_scale, 1.0, "som na velocidade normal depois")


func _cine(n_trucks: int = 2) -> RaceCinematic:
	_flags(["corrida_cinematica"])
	var sim := RaceSim.new()
	for k in n_trucks:
		sim.add_truck(0.0, -0.5 + k * 0.5)
	var host := Node.new()
	Engine.get_main_loop().root.add_child(host)
	var c: RaceCinematic = RaceCinematic.attach(host, sim, 0, null)
	c.quiet = true
	c.set("_fx_speed", true)
	c.set("_fx_drama", true)
	EconomyFlags.use_for_tests(null)
	return c


func test_fov_kick_on_overtake_and_slipstream() -> void:
	var c: RaceCinematic = _cine()
	check_near(c.fov_offset(0.0), 0.0, 0.001, "sem nada: FOV normal")
	c.on_event({"type": "overtake", "truck": 0, "over": 1})
	check_near(c.fov_offset(0.0), RaceCinematic.KICK_FOV, 0.001, "fim da sua ultrapassagem: +3°")
	c.update(0.2)
	check_near(c.fov_offset(0.0), RaceCinematic.KICK_FOV * 0.5, 0.05, "metade em 0,2 s")
	c.update(0.25)
	check_near(c.fov_offset(0.0), 0.0, 0.001, "acabou em 0,4 s")
	c.sim.trucks[0].draft = 0.6
	c.update(0.01)
	check(c.fov_offset(0.0) > 2.5 and c.kicks == 2, "entrada no vácuo: outro kick")
	check(c.fov_offset(3.0) > 8.0, "contagem: travelling (+6°) somado")
	c.set("_fx_speed", false)
	check_near(c.fov_offset(0.0), 0.0, 0.001, "linhas de velocidade desligadas: sem kick")
	c.get_parent().free()


func test_one_dramatic_moment_every_20_s() -> void:
	var c: RaceCinematic = _cine()
	c.sim.trucks[1].x = c.sim.trucks[0].x + TruckSim.WIDTH_X + 0.05     # 0.35 m of side clearance: tight
	check(RaceCinematic.clearance_m(c.sim.trucks[0], c.sim.trucks[1]) < RaceCinematic.TIGHT_M, "folga < 0,9 m")
	c.update(1.0)
	c.on_event({"type": "overtake", "truck": 1, "over": 0})
	check_eq(c.dramas, 1, "passada apertada do rival: 1 momento")
	c.update(5.0)
	c.on_event({"type": "overtake", "truck": 0, "over": 1})
	check_eq(c.dramas, 1, "5 s depois: limite de 20 s")
	c.update(16.0)
	c.on_event({"type": "truck", "a": 0, "b": 1})
	c.on_event({"type": "overtake", "truck": 1, "over": 0})
	check_eq(c.dramas, 1, "logo depois de uma batida sua: nada")
	c.update(1.5)
	c.on_event({"type": "overtake", "truck": 0, "over": 1})
	check_eq(c.dramas, 2, "passou o limite e a batida: outro momento")
	c.update(0.3)
	check(AudioServer.playback_speed_scale == 1.0, "teste quieto: o som não muda")
	c.set("_fx_drama", false)
	c.update(30.0)
	c.on_event({"type": "overtake", "truck": 0, "over": 1})
	check_eq(c.dramas, 2, "pausa dramática desligada: sem momento")
	c.sim.trucks[1].x = 0.5
	c.get_parent().free()


func test_photo_finish_under_0_3_s() -> void:
	var c: RaceCinematic = _cine()
	c.sim.trucks[0].finish_time = 100.0
	c.sim.trucks[1].finish_time = 100.5
	c.on_event({"type": "finish", "truck": 0})
	check(c.photo_gap < 0.0, "0,5 s de diferença: sem photo-finish")
	c.sim.trucks[1].finish_time = 100.2
	c.on_event({"type": "finish", "truck": 1})
	check_near(c.photo_gap, 0.2, 0.001, "0,2 s: photo-finish")
	c.update(0.016)
	var layer := CanvasLayer.new()
	c.get_parent().add_child(layer)
	check(c.add_photo(layer) != null and layer.find_child("PhotoFinish", true, false) != null, "quadro na tela de resultado")
	c.get_parent().free()


func test_reduce_effects_single_key() -> void:
	var s := Node.new()
	s.set_script(load("res://scripts/autoload/settings.gd"))
	ReduceEffects.apply(s, true)
	check(s.fx_reduce_all and not s.fx_speed and not s.haptics and s.fx_reduce_shake and not s.fx_impact
		and not s.fx_drama and s.fx_reduce_flash and s.fx_ui_reduce, "Reduzir efeitos: todas as chaves de uma vez")
	ReduceEffects.apply(s, false)
	check(not s.fx_reduce_all and s.fx_speed and s.haptics and not s.fx_reduce_shake and s.fx_drama and not s.fx_reduce_flash,
		"desligar volta cada chave ao padrão")
	s.free()
	EconomyFlags.use_for_tests(EconomyFlags.new())
	check(not ReduceEffects.enabled(), "a opção só existe com corrida_cinematica")
	EconomyFlags.use_for_tests(null)


func test_options_master_key_flips_the_others_on_screen() -> void:
	var st: Node = Engine.get_main_loop().root.get_node("Settings")
	var keep: Dictionary = {}
	for k in ReduceEffects.ON_VALUES:
		keep[k] = st.get(k)
	keep["fx_reduce_all"] = st.get("fx_reduce_all")
	OptionsKit.save_path = "user://test_options_t606.cfg"
	for on in [false, true]:
		var names: Array[String] = []
		if on:
			names.append("corrida_cinematica")
		_flags(names)
		var op := OptionsPanel.new()
		Engine.get_main_loop().root.add_child(op)
		op._show("graphics")
		var sw: Node = op.find_child("ReduceAll", true, false)
		check((sw != null) == on, "chave \"Reduzir efeitos\" só com corrida_cinematica (%s)" % on)
		if sw != null:
			(sw as BaseButton).button_pressed = true          # emits toggled: applies + saves
			check(not bool(st.get("fx_speed")) and bool(st.get("fx_reduce_flash")) and bool(st.get("fx_reduce_all")),
				"ligar a chave muda as outras no Settings")
		op.free()
	for k in keep:
		st.set(k, keep[k])
	if FileAccess.file_exists(OptionsKit.save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(OptionsKit.save_path))
	OptionsKit.save_path = ""
	EconomyFlags.use_for_tests(null)
