extends TestCase
## T-414: CHROME RACE START / CHROME RACE FINISH / Chrome Dynasty signature (ElevenLabs, docs/audio_t414/README.md).
## Units: the start trigger on the countdown (RaceStartSound), the finish trigger on the cut clock (FinishSlam), the
## files (WAV 48 kHz 24 bit: length, peak, clipping, fades, matched loudness; OGG of the signature) and the SFX bus
## (volume of the Options, mute). Runs in the tree (the AudioBus has its players).

const IN_TREE := true
const START_WAV: String = "res://assets/audio/sfx/ui/race_start.wav"
const FINISH_WAV: String = "res://assets/audio/sfx/ui/race_finish.wav"
const SIG_OGG: String = "res://assets/audio/music/chrome_dynasty_signature.ogg"
const DT: float = 1.0 / 60.0


# ---------------------------------------------------------------- start trigger (countdown)

## Feeds a countdown that falls from `from` at 60 Hz; returns [fires, countdown of the fire].
func _count(rs: RaceStartSound, from: float) -> Array:
	var c: float = from
	var fires: int = 0
	var at: float = -1.0
	while c > -0.5:
		if rs.update(maxf(c, 0.0)):
			fires += 1
			at = c
		c -= DT
	return [fires, at]


func test_start_once_hit_on_the_green_light() -> void:
	var rs := RaceStartSound.new()
	rs.quiet = true
	var r: Array = _count(rs, 3.0)
	check_eq(int(r[0]), 1, "toca uma vez so na contagem")
	check(float(r[1]) <= RaceStartSound.HIT_S and float(r[1]) > RaceStartSound.HIT_S - DT - 0.001,
			"comeca HIT_S antes do VAI (contagem em %.3f s, esperado %.2f s)" % [float(r[1]), RaceStartSound.HIT_S])
	check_eq(int(_count(rs, 3.0)[0]), 0, "nao repete na mesma corrida")
	rs.reset()
	check_eq(int(_count(rs, 3.0)[0]), 1, "reset (nova corrida) arma de novo")


func test_start_never_without_a_countdown_or_when_late() -> void:
	var a := RaceStartSound.new()
	a.quiet = true
	check_eq(int(_count(a, 0.0)[0]), 0, "sem contagem (--start=, demo) nao toca")
	var b := RaceStartSound.new()
	b.quiet = true
	check_eq(int(_count(b, 0.5)[0]), 0, "quem entra com a contagem ja passada do ponto nao ouve atrasado")
	var c := RaceStartSound.new()
	c.quiet = true
	var fired: bool = c.update(3.0)
	fired = c.update(0.0) or fired            # online: o relogio do servidor pulou direto para o VAI
	check(not fired, "pulo direto para o VAI nao toca (o VAI ja passou)")


func test_start_does_not_fire_while_the_countdown_is_held() -> void:
	var rs := RaceStartSound.new()
	rs.quiet = true
	for i in 300:                              # pre-aquecimento: a contagem fica parada em 3 s
		check(not rs.update(3.0), "parada em 3 s nao toca")
	check_eq(int(_count(rs, 3.0)[0]), 1, "depois de liberada toca normalmente")


# ---------------------------------------------------------------- finish trigger (cut clock)

func _run_cut(kind: String, frames: int, slam: FinishSlam, replace_at: int = -1) -> Array:
	var cin := RaceCinema.new()
	var cam := Camera3D.new()
	var truck := Node3D.new()
	cin.start_cut(kind, RaceCinema.FINISH_CUT_S, 1.0)
	var fires: int = 0
	var at: float = -1.0
	for i in frames:
		if i == replace_at:
			cin.start_cut("result", 1e6, -1.0)       # the result screen takes the camera
		cin.apply_cut(DT, cam, truck)
		if slam.update(cin):
			fires += 1
			at = cin.cut_elapsed()
	cam.free()
	truck.free()
	return [fires, at]


func test_finish_once_on_the_line() -> void:
	var slam := FinishSlam.new()
	slam.quiet = true
	var r: Array = _run_cut("finish", 240, slam)
	check_eq(int(r[0]), 1, "toca uma vez so no corte da chegada")
	check(float(r[1]) < DT + 0.001, "no quadro da linha de chegada (%.3f s depois do inicio do corte)" % float(r[1]))
	check_eq(int(_run_cut("finish", 240, slam)[0]), 0, "nao repete na mesma corrida")


func test_finish_needs_the_finish_cut() -> void:
	var a := FinishSlam.new()
	a.quiet = true
	check_eq(int(_run_cut("start", 240, a)[0]), 0, "corte da largada nao toca")
	var c := FinishSlam.new()
	c.quiet = true
	check(not c.update(null), "sem cinema nao toca (tempo esgotado: o caminhao nao cruzou a linha)")


func test_finish_hit_lands_when_the_truck_crosses_the_screen() -> void:
	check_near(FinishSlam.hit_cut_s(), RaceCinema.finish_abeam_s(), 0.01, "impacto do arquivo = camera de lado (caminhao cruzando a tela)")
	check(FinishSlam.HIT_S < FinishSlam.LENGTH_S - 0.8, "ha cauda depois do impacto")


# ---------------------------------------------------------------- the files

## PCM WAV (16/24 bit) -> {rate, bits, ch, mono max(|L|,|R|) per frame, full-scale samples}.
func _wav(path: String) -> Dictionary:
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var b: PackedByteArray = f.get_buffer(f.get_length())
	var ch: int = b.decode_u16(22)
	var rate: int = b.decode_u32(24)
	var bits: int = b.decode_u16(34)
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
	var bytes: int = bits / 8
	var frames: int = data_len / (bytes * ch)
	var out := PackedFloat32Array()
	out.resize(frames)
	var full: int = 0
	var scale: float = float(1 << (bits - 1))
	for i in frames:
		var m: float = 0.0
		for c in ch:
			var p: int = data_at + (i * ch + c) * bytes
			var v: int = (b.decode_s16(p) if bits == 16 else (b[p] | (b[p + 1] << 8) | (b[p + 2] << 16)))
			if bits == 24 and v >= 0x800000:
				v -= 0x1000000
			if absi(v) >= int(scale) - 1:
				full += 1
			m = maxf(m, absf(float(v) / scale))
		out[i] = m
	return {"rate": rate, "bits": bits, "ch": ch, "a": out, "full": full}


func _peak(a: PackedFloat32Array, rate: int, t0: float, t1: float) -> float:
	var m: float = 0.0
	for i in range(int(t0 * rate), mini(int(t1 * rate), a.size())):
		m = maxf(m, a[i])
	return m


func _rms_db(a: PackedFloat32Array, rate: int, t0: float, t1: float) -> float:
	var s: float = 0.0
	var n: int = 0
	for i in range(int(t0 * rate), mini(int(t1 * rate), a.size())):
		s += a[i] * a[i]
		n += 1
	return linear_to_db(sqrt(s / maxf(float(n), 1.0)))


## Loudest 0.5 s (peak-envelope RMS, a stand-in for the build script's loudness) of the file.
func _loud(a: PackedFloat32Array, rate: int) -> float:
	var best: float = -120.0
	var step: int = int(0.1 * rate)
	for i in range(0, a.size() - int(0.5 * rate), step):
		best = maxf(best, _rms_db(a, rate, float(i) / rate, float(i) / rate + 0.5))
	return best


func _check_sfx_file(path: String, dur_expected: float) -> Dictionary:
	var w: Dictionary = _wav(path)
	check(not w.is_empty(), "WAV legivel (%s)" % path)
	if w.is_empty():
		return {}
	var rate: int = int(w["rate"])
	var a: PackedFloat32Array = w["a"]
	check_eq(rate, 48000, "48 kHz")
	check_eq(int(w["bits"]), 24, "24 bits")
	check_eq(int(w["ch"]), 2, "estereo")
	var dur: float = float(a.size()) / float(rate)
	check(dur >= 2.0 and dur <= 3.0 + 0.001, "2 a 3 s (%.2f s)" % dur)
	check_near(dur, dur_expected, 0.02, "duracao igual a constante do codigo")
	check_eq(int(w["full"]), 0, "sem amostra no teto (clipping)")
	var top: float = _peak(a, rate, 0.0, dur)
	# T-421: the finish B was kept as generated (peak -2.4 dBFS) because it already matches the start's loudness (the normalised
	# one was 2.2 dB louder than the start); so the peak may sit between -3 and -0.7 dBFS.
	check(linear_to_db(top) <= -0.7 and linear_to_db(top) >= -3.0, "pico entre -3 e -0,7 dBFS (%.2f)" % linear_to_db(top))
	check(_peak(a, rate, 0.0, 0.002) < 0.05, "fade de entrada (sem estalo no 1o milissegundo)")
	check(linear_to_db(_peak(a, rate, dur - 0.05, dur)) < -45.0, "fade de saida (acaba em silencio, sem corte seco)")
	return w


func test_start_file() -> void:
	var w: Dictionary = _check_sfx_file(START_WAV, RaceStartSound.LENGTH_S)
	if w.is_empty():
		return
	var a: PackedFloat32Array = w["a"]
	var rate: int = int(w["rate"])
	# a build-up: the first 0.3 s is much quieter than the second around the metallic hit
	var early: float = _rms_db(a, rate, 0.0, 0.3)
	var around: float = _rms_db(a, rate, RaceStartSound.HIT_S - 0.15, RaceStartSound.HIT_S + 0.15)
	check(around - early > 4.0, "cresce ate a batida (%.1f dB de subida)" % (around - early))
	check(_peak(a, rate, RaceStartSound.HIT_S - 0.1, RaceStartSound.HIT_S + 0.25) > 0.6, "a batida/pico esta em HIT_S")
	check(_rms_db(a, rate, RaceStartSound.HIT_S + 0.2, RaceStartSound.HIT_S + 0.8) > _rms_db(a, rate, 2.5, 3.0) + 3.0, "o rugido da arrancada cai ate o fim")


func test_finish_file() -> void:
	var w: Dictionary = _check_sfx_file(FINISH_WAV, FinishSlam.LENGTH_S)
	if w.is_empty():
		return
	var a: PackedFloat32Array = w["a"]
	var rate: int = int(w["rate"])
	check(_peak(a, rate, FinishSlam.HIT_S - 0.05, FinishSlam.HIT_S + 0.2) > 0.2, "ha energia no impacto (HIT_S)")
	check(_rms_db(a, rate, 0.5, 1.2) > _rms_db(a, rate, 0.0, 0.2) + 6.0, "a passagem cresce para o centro")


func test_start_and_finish_have_matched_loudness() -> void:
	var s: Dictionary = _wav(START_WAV)
	var f: Dictionary = _wav(FINISH_WAV)
	if s.is_empty() or f.is_empty():
		check(false, "arquivos presentes")
		return
	var d: float = absf(_loud(s["a"], int(s["rate"])) - _loud(f["a"], int(f["rate"])))
	check(d < 1.5, "mesma sensacao de volume entre largada e chegada (diferenca %.2f dB)" % d)


func test_signature_file() -> void:
	check(ChromeSignature.available(), "arquivo existe (%s)" % SIG_OGG)
	var st: AudioStream = load(SIG_OGG) as AudioStream
	check(st is AudioStreamOggVorbis, "OGG Vorbis (formato das musicas do projeto)")
	if st == null:
		return
	var len_s: float = st.get_length()
	check(len_s >= 10.0 and len_s <= 15.0, "10 a 15 s (%.2f s)" % len_s)
	check_near(len_s, ChromeSignature.LENGTH_S, 0.15, "duracao igual a constante do codigo")
	if st is AudioStreamOggVorbis:
		check(not (st as AudioStreamOggVorbis).loop, "nao repete")
	var src: Dictionary = _wav(ProjectSettings.globalize_path("res://").path_join("../docs/audio_t414/08_assinatura_B_atmosfera_e_entrada.wav"))
	if not src.is_empty():                                      # the 24-bit source (kept in docs/) is the one that was encoded
		check_eq(int(src["rate"]), 48000, "fonte WAV 48 kHz")
		check_eq(int(src["bits"]), 24, "fonte WAV 24 bits")
		check_eq(int(src["ch"]), 2, "fonte estereo")
		check_eq(int(src["full"]), 0, "fonte sem clipping")
		check_near(linear_to_db(_peak(src["a"], 48000, 0.0, 15.0)), -1.0, 0.15, "fonte normalizada em -1 dBFS")


func test_nothing_replaced_or_playing_by_default() -> void:
	# the race only plays the signature with the debug key (since T-444 it is the opening of the main menu, see
	# test_sound_choices_t444.gd); the old sounds are still in the project
	var f: FileAccess = FileAccess.open("res://scripts/road3d/race_scene_3d.gd", FileAccess.READ)
	var src: String = f.get_as_text() if f != null else ""
	check(src.contains("--play-signature"), "so a chave de depuracao toca a assinatura")
	for n in ["duel_thunder", "duel_bolt_thunder", "duel_bolt_t409", "finish_slam_t409", "countdown_go", "countdown_beep", "vs_taiko_hit"]:
		check(RaceAudio.has_sound(n), "som antigo continua no projeto: " + n)


func test_bolt_thunder_file_attacks_at_once_and_decays() -> void:
	var w: Dictionary = _wav("res://assets/audio/sfx/ui/duel_bolt_thunder.wav")
	check(not w.is_empty(), "WAV do trovao legivel")
	if w.is_empty():
		return
	var a: PackedFloat32Array = w["a"]
	var rate: int = int(w["rate"])
	var dur: float = float(a.size()) / float(rate)
	check(dur >= 2.5 and dur <= 4.0, "trovao de 2,5 a 4 s (%.2f s)" % dur)
	check(_peak(a, rate, 0.0, 0.0002) < 0.05, "comeca do zero (rampa de 4 ms, sem estalo)")
	check(_peak(a, rate, 0.0, 0.08) > 0.4 * _peak(a, rate, 0.0, dur), "o estalo vem logo no inicio (junto do clarao), sem chiado antes")
	check(_rms_db(a, rate, 0.0, 0.5) > _rms_db(a, rate, 2.0, 2.5) + 10.0, "ronco decai ate o fim")
	check(linear_to_db(_peak(a, rate, dur - 0.05, dur)) < -45.0, "acaba em silencio")


func test_duel_bolt_is_the_original_thunder_again() -> void:
	check_eq(DuelIntro.bolt_sound(), "duel_bolt_thunder", "o raio da abertura so faz TROVAO limpo (T-421; sem o chiado do duel_thunder)")
	check(RaceAudio.has_sound("duel_bolt_thunder"), "arquivo do trovao do raio existe")
	check_eq(DuelIntro._thunder(), "duel_thunder", "ronco dos guardioes intocado")


# ---------------------------------------------------------------- SFX bus: Effects volume and mute

func _playing(bus: Node, s: AudioStream) -> AudioStreamPlayer:
	for c in bus.get_children():
		if c is AudioStreamPlayer and (c as AudioStreamPlayer).stream == s and (c as AudioStreamPlayer).playing:
			return c
	return null


func test_sounds_play_on_the_sfx_bus_and_follow_the_options() -> void:
	var bus: Node = Engine.get_main_loop().root.get_node("AudioBus")
	var st: Node = Engine.get_main_loop().root.get_node("Settings")
	for pair in [[RaceStartSound.SOUND, RaceStartSound.VOLUME_DB, RaceStartSound.play], [FinishSlam.SOUND, FinishSlam.VOLUME_DB, FinishSlam.play]]:
		var s: AudioStream = bus.call("stream", String(pair[0]))
		check(s is AudioStreamWAV, "arquivo carregado pelo AudioBus: " + String(pair[0]))
		if s is AudioStreamWAV:
			check_eq((s as AudioStreamWAV).loop_mode, AudioStreamWAV.LOOP_DISABLED, "nao fica em loop")
		check((pair[2] as Callable).call(), "toca: " + String(pair[0]))
		var player: AudioStreamPlayer = _playing(bus, s)
		check(player != null, "um player do AudioBus esta tocando o som")
		if player != null:
			check_eq(String(player.bus), "SFX", "barramento dos efeitos (volume das Opcoes)")
			check_near(player.volume_db, float(pair[1]), 0.01, "volume do efeito")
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
