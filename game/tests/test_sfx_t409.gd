extends TestCase
## T-409: the finish TAM! TAM! TAM! (FinishSlam, on the clock of the finish camera cut) and the remade bolt of the duel
## opening (DuelIntro.bolt_sound). Runs in the tree (the AudioBus has its players): the play test really starts the
## sound on the SFX bus and stops it at once.

const IN_TREE := true
const SLAM_WAV: String = "res://assets/audio/sfx/ui/finish_slam_t409.wav"
const BOLT_WAV: String = "res://assets/audio/sfx/ui/duel_bolt_t409.wav"
const DT: float = 1.0 / 60.0


# ---------------------------------------------------------------- timing (injected frames)

## Runs a finish cut frame by frame like the race (camera first, then the audio). Returns [fires, cut time of the fire,
## camera "ahead" of the truck centre at that frame (m, 0 = abeam)].
func _run_cut(kind: String, frames: int, slam: FinishSlam, replace_at: int = -1) -> Array:
	var cin := RaceCinema.new()
	var cam := Camera3D.new()
	var truck := Node3D.new()
	cin.start_cut(kind, RaceCinema.FINISH_CUT_S, 1.0)
	var fires: int = 0
	var at: float = -1.0
	var ahead: float = 99.0
	for i in frames:
		if i == replace_at:
			cin.start_cut("result", 1e6, -1.0)       # the result screen takes the camera
		cin.apply_cut(DT, cam, truck)
		if slam.update(cin):
			fires += 1
			at = cin.cut_elapsed()
			var center: Vector3 = truck.position - truck.basis.z * 6.0
			ahead = (cam.position - center).dot(-truck.basis.z)
	cam.free()
	truck.free()
	return [fires, at, ahead]


func test_slam_once_when_the_truck_crosses_the_screen() -> void:
	var slam := FinishSlam.new()
	slam.quiet = true
	var r: Array = _run_cut("finish", 240, slam)
	check_eq(int(r[0]), 1, "toca uma vez so no corte da chegada")
	check(float(r[1]) >= FinishSlam.start_s() - 0.0001 and float(r[1]) < FinishSlam.start_s() + DT + 0.0001,
			"toca no quadro em que a camera fica de lado (%.3f s, esperado %.3f s)" % [float(r[1]), FinishSlam.start_s()])
	check(absf(float(r[2])) < 0.08, "nesse quadro o caminhao esta cruzando a tela (camera a %.2f m do centro)" % float(r[2]))
	var again: Array = _run_cut("finish", 240, slam)     # a second finish cut in the same race: nothing more
	check_eq(int(again[0]), 0, "nao repete na mesma corrida")


func test_slam_needs_the_finish_cut() -> void:
	var a := FinishSlam.new()
	a.quiet = true
	check_eq(int(_run_cut("start", 240, a)[0]), 0, "corte da largada nao toca")
	var b := FinishSlam.new()
	b.quiet = true
	check_eq(int(_run_cut("finish", 240, b, 40)[0]), 0, "resultado tomou a camera antes da passagem: nao toca")
	var c := FinishSlam.new()
	c.quiet = true
	check(not c.update(null), "sem cinema nao toca")


func test_slam_fits_the_cut_and_the_result_screen() -> void:
	check_near(RaceCinema.finish_abeam_s(), RaceCinema.FINISH_CUT_S * 2.0 / 3.0, 0.001, "camera de lado a 2/3 do corte")
	check_near(FinishSlam.start_s() + 2.0 * FinishSlam.hit_gap_s(), RaceCinema.FINISH_CUT_S, 0.001, "ultima batida no fim do corte")
	var end_delay: float = float((load("res://scripts/road3d/race_scene_3d.gd") as GDScript).get_script_constant_map()["END_SCREEN_DELAY"])
	check(FinishSlam.start_s() + FinishSlam.LENGTH_S <= end_delay, "acaba antes da tela de resultado (nao encosta no jingle)")


# ---------------------------------------------------------------- the files (WAV analysis)

## 16-bit PCM WAV -> [rate, frames as PackedFloat32Array of max(|L|,|R|), samples at full scale].
func _wav(path: String) -> Array:
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return [0, PackedFloat32Array(), 0]
	var b: PackedByteArray = f.get_buffer(f.get_length())
	var ch: int = b.decode_u16(22)
	var rate: int = b.decode_u32(24)
	var pos: int = 12
	var data_at: int = -1
	var data_len: int = 0
	while pos + 8 <= b.size():
		var id: String = b.slice(pos, pos + 4).get_string_from_ascii()
		var ln: int = b.decode_u32(pos + 4)
		if id == "data":
			data_at = pos + 8
			data_len = ln
			break
		pos += 8 + ln + (ln & 1)
	var out := PackedFloat32Array()
	var full: int = 0
	if data_at < 0:
		return [rate, out, 0]
	var frames: int = data_len / (2 * ch)
	out.resize(frames)
	for i in frames:
		var m: float = 0.0
		for c in ch:
			var v: int = b.decode_s16(data_at + (i * ch + c) * 2)
			if absi(v) >= 32767:
				full += 1
			m = maxf(m, absf(float(v) / 32768.0))
		out[i] = m
	return [rate, out, full]


func _peak(a: PackedFloat32Array, rate: int, t0: float, t1: float) -> float:
	var m: float = 0.0
	for i in range(int(t0 * rate), mini(int(t1 * rate), a.size())):
		m = maxf(m, a[i])
	return m


func test_slam_file_three_hits_growing() -> void:
	var w: Array = _wav(SLAM_WAV)
	var rate: int = int(w[0])
	var a: PackedFloat32Array = w[1]
	check(rate == 44100 and a.size() > 0, "WAV legivel (%s)" % SLAM_WAV)
	if a.is_empty():
		return
	var dur: float = float(a.size()) / float(rate)
	check(dur < 1.5, "dura menos de 1,5 s (%.2f s)" % dur)
	check_near(dur, FinishSlam.LENGTH_S, 0.01, "duracao igual a FinishSlam.LENGTH_S")
	check_eq(int(w[2]), 0, "sem amostra no teto (clipping)")
	var top: float = _peak(a, rate, 0.0, dur)
	check_near(linear_to_db(top), -1.0, 0.15, "normalizado em -1 dBFS")
	var g: float = FinishSlam.hit_gap_s()
	var p: Array[float] = []
	var dips: Array[float] = []
	for k in 3:
		p.append(_peak(a, rate, k * g, k * g + 0.15))
		dips.append(_peak(a, rate, k * g + 0.22, k * g + 0.30))
	check(p[0] < p[1] and p[1] < p[2], "3 batidas crescendo (%.2f %.2f %.2f)" % [p[0], p[1], p[2]])
	check(p[0] / p[2] > 0.72 and p[0] / p[2] < 0.92, "variacao pequena entre a 1a e a 3a (%.2f)" % (p[0] / p[2]))
	check_near(p[2], top, 0.001, "a ultima e a mais forte")
	for k in 2:
		check(linear_to_db(p[k]) - linear_to_db(dips[k]) > 8.0, "batida %d separada da seguinte (cai %.1f dB)" % [k + 1, linear_to_db(p[k]) - linear_to_db(dips[k])])
	check(linear_to_db(dips[2]) - linear_to_db(dips[0]) > 6.0, "so a ultima tem reverb (cauda mais longa)")
	check(_peak(a, rate, 0.0, 0.004) > 0.3, "a 1a batida comeca no inicio do arquivo (sem silencio antes)")


func test_bolt_file_crack_and_short_tail() -> void:
	var w: Array = _wav(BOLT_WAV)
	var rate: int = int(w[0])
	var a: PackedFloat32Array = w[1]
	check(a.size() > 0, "WAV legivel (%s)" % BOLT_WAV)
	if a.is_empty():
		return
	var dur: float = float(a.size()) / float(rate)
	check(dur < 2.5, "cauda mais curta que o trovao antigo de 3 s (%.2f s)" % dur)
	check_eq(int(w[2]), 0, "sem amostra no teto (clipping)")
	var top: float = _peak(a, rate, 0.0, dur)
	check_near(linear_to_db(top), -1.0, 0.15, "normalizado em -1 dBFS")
	check(_peak(a, rate, 0.0, 0.01) > 0.8 * top, "estalo logo no clarao (primeiros 10 ms)")
	check(linear_to_db(_peak(a, rate, dur - 0.3, dur)) < -30.0, "acaba sumindo (sem corte seco)")


# ---------------------------------------------------------------- the game uses them, on the SFX bus

func test_bolt_sound_of_the_duel_opening() -> void:
	check_eq(DuelIntro.bolt_sound(), "duel_bolt_t409", "o raio da abertura usa o som novo")
	check_eq(DuelIntro._thunder(), "duel_thunder", "o ronco dos guardioes continua com o trovao antigo")
	check(RaceAudio.has_sound("duel_thunder"), "o trovao antigo continua no projeto (reserva)")
	check_eq(DuelIntro.bolt_db(false), 0.0, "volume normal")
	check(DuelIntro.bolt_db(true) < 0.0, "reduzir claroes: estalo mais suave")
	var hits: int = 0
	var t: float = 0.0
	while t < DuelPlan.intro_seconds(DuelPlan.FULL):
		if DuelIntro._crossed(t, t + DT, DuelPlan.BOLT_AT):
			hits += 1
		t += DT
	check_eq(hits, 1, "o raio toca uma vez na abertura")


func test_slam_plays_on_the_sfx_bus_and_follows_the_options() -> void:
	var bus: Node = Engine.get_main_loop().root.get_node("AudioBus")
	var st: Node = Engine.get_main_loop().root.get_node("Settings")
	var s: AudioStream = bus.call("stream", FinishSlam.SOUND)
	check(s is AudioStreamWAV, "arquivo carregado pelo AudioBus")
	if s is AudioStreamWAV:
		check_eq((s as AudioStreamWAV).loop_mode, AudioStreamWAV.LOOP_DISABLED, "nao fica em loop")
	check(FinishSlam.play(), "FinishSlam.play toca")
	var player: AudioStreamPlayer = null
	for c in bus.get_children():
		if c is AudioStreamPlayer and (c as AudioStreamPlayer).stream == s and (c as AudioStreamPlayer).playing:
			player = c
	check(player != null, "um player do AudioBus esta tocando o som")
	if player != null:
		check_eq(String(player.bus), "SFX", "barramento dos efeitos (volume das Opcoes)")
		check_near(player.volume_db, FinishSlam.VOLUME_DB, 0.01, "volume do efeito")
		player.stop()
		player.stream = null                      # lets the playback go (no leak warning at exit)
	var sfx: int = AudioServer.get_bus_index("SFX")
	check(sfx >= 0 and AudioServer.get_bus_send(sfx) == "Master", "SFX vai para o Master (volume geral)")
	var keep: float = float(st.get("sfx_volume"))
	st.set("sfx_volume", 0.0)
	bus.call("apply_settings")
	check(AudioServer.is_bus_mute(sfx), "efeitos no zero = mudo")
	st.set("sfx_volume", 0.5)
	bus.call("apply_settings")
	check(not AudioServer.is_bus_mute(sfx) and AudioServer.get_bus_volume_db(sfx) < -5.0, "efeitos pela metade = mais baixo")
	st.set("sfx_volume", keep)
	bus.call("apply_settings")
