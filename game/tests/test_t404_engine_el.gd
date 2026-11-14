extends TestCase
## T-404: som novo dos motores = clipes do ElevenLabs AFINADOS pelo giro (el_<voz>_<on|off>_<rpm>.ogg,
## tools/el_engine_t404.py). Modo "el" (Opcoes > Audio > Som do motor); PADRAO desde a T-418 (Marco aprovou); "loops"
## (os sintetizados de antes) continua como opcao. T-418: V8 acelerando refeito (clipe v8_on_c).
## Confere: arquivos, loop sem degrau na emenda (medido pelo decodificador do jogo), nivel igual ao dos loops sintetizados
## (a mistura e os escapamentos continuam equilibrados), relatorio da ferramenta, opcao nova, padrao igual, nada apagado,
## peso no APK.

const EL_VOICES: Array[String] = ["i6", "i6t", "v8", "i4"]
const DIR: String = "res://assets/audio/engines/"
const REPORT: String = "res://data/audio/el_engine_t404.json"
## Peso dos 40 .ogg (o APK leva o .ogg como esta): medido 1,09 MB.
const BUDGET_BYTES: int = 1300 * 1000


func _bus() -> Node:
	return Engine.get_main_loop().root.get_node("AudioBus")


func _names() -> Array[String]:
	var out: Array[String] = []
	for v in EL_VOICES:
		for r in DieselMix.RPM_POINTS:
			for k in ["on", "off"]:
				out.append(DieselMix.layer(v, k, r, "el"))
	return out


## Um giro (ou mais) do loop, pelo decodificador do proprio jogo (o mesmo caminho que toca na corrida).
func _mix(s: AudioStream, turns: float) -> PackedVector2Array:
	var pb: AudioStreamPlayback = s.instantiate_playback()
	pb.start(0.0)
	return pb.mix_audio(1.0, int(round(s.get_length() * AudioServer.get_mix_rate() * turns)) + 64)


func _rms_db(buf: PackedVector2Array, n: int) -> float:
	var acc: float = 0.0
	var i: int = 0
	while i < n:
		acc += buf[i].x * buf[i].x
		i += 2
	return 10.0 * log(acc / (n / 2.0) + 1e-12) / log(10.0)


func test_files_exist_and_loop() -> void:
	for v in EL_VOICES:
		check(EngineAudio.source_complete(v, "el"), "%s: os 10 loops novos existem" % v)
	for n in _names():
		var s: AudioStream = _bus().stream(n)
		check(s is AudioStreamOggVorbis, "%s carrega (ogg)" % n)
		if s is AudioStreamOggVorbis:
			check((s as AudioStreamOggVorbis).loop, "%s em loop" % n)
			check(s.get_length() > 2.5 and s.get_length() < 4.0, "%s dura %.2f s" % [n, s.get_length()])


## Emenda: toca duas voltas e compara o maior degrau entre amostras em volta da emenda com os degraus do proprio loop
## (percentil 99,9). <= 1 = a emenda nao tem degrau maior do que o som ja tem; limite 1,5 (medido: 0,4 a 0,9).
func test_seam_has_no_step() -> void:
	for n in _names():
		var s: AudioStream = _bus().stream(n)
		if not (s is AudioStreamOggVorbis):
			continue
		var turn: int = int(round(s.get_length() * AudioServer.get_mix_rate()))
		var buf: PackedVector2Array = _mix(s, 2.0)
		var steps := PackedFloat32Array()
		steps.resize(turn - 65)
		for i in range(1, turn - 64):
			steps[i - 1] = absf(buf[i].x - buf[i - 1].x)
		steps.sort()
		var p999: float = steps[int(steps.size() * 0.999)]
		var worst: float = 0.0
		for i in range(turn - 48, turn + 48):
			worst = maxf(worst, absf(buf[i].x - buf[i - 1].x))
		check(worst <= 1.5 * p999, "%s: emenda sem degrau (%.2f x o maior degrau normal do loop)" % [n, worst / maxf(p999, 1e-9)])


## Nivel: cada loop novo fica a menos de 1,5 dB do loop sintetizado do mesmo motor/carga/giro (os volumes do jogo, DIESEL_DB
## e os perfis dos escapamentos foram medidos em cima deles), entao os motores continuam equilibrados entre si.
func test_levels_match_the_synth_loops() -> void:
	var spread_lo: float = 99.0
	var spread_hi: float = -99.0
	for v in EL_VOICES:
		for r in DieselMix.RPM_POINTS:
			for k in ["on", "off"]:
				var el: AudioStream = _bus().stream(DieselMix.layer(v, k, r, "el"))
				var syn: AudioStream = _bus().stream(DieselMix.layer(v, k, r, "syn"))
				if el == null or syn == null:
					continue
				var a: float = _rms_db(_mix(el, 1.0), int(el.get_length() * AudioServer.get_mix_rate()))
				var b: float = _rms_db(_mix(syn, 1.0), int(syn.get_length() * AudioServer.get_mix_rate()))
				check(absf(a - b) < 1.5, "%s %s %d: nivel %.1f dB x sintetizado %.1f dB" % [v, k, int(r), a, b])
				if k == "on" and int(r) == 1900:
					spread_lo = minf(spread_lo, a)
					spread_hi = maxf(spread_hi, a)
	check(spread_hi - spread_lo < 8.0, "acelerando a 1900 rpm os 4 motores ficam numa faixa de %.1f dB" % (spread_hi - spread_lo))


## Relatorio da ferramenta (medido no .ogg decodificado): a linha grave de cada loop esta na frequencia das explosoes do
## giro (rpm x cilindros / 120), sem deriva, e o relatorio fala do arquivo que esta no jogo (md5).
func test_report_matches_files() -> void:
	check(FileAccess.file_exists(REPORT), "relatorio el_engine_t404.json existe")
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(REPORT))
	check(data is Dictionary, "relatorio le como JSON")
	if not (data is Dictionary):
		return
	var by_name: Dictionary = {}
	for q in (data as Dictionary).get("loops", []):
		by_name[String(q["name"])] = q
	var cyl: Dictionary = {"i6": 6, "i6t": 6, "v8": 8, "i4": 4}
	for n in _names():
		check(by_name.has(n), "%s no relatorio" % n)
		if not by_name.has(n):
			continue
		var q: Dictionary = by_name[n]
		check_eq(String(q["md5"]), FileAccess.get_md5(DIR + n + ".ogg"), "%s: o relatorio mediu este arquivo" % n)
		check(bool(q["ok"]), "%s: CONFERE na ferramenta" % n)
		var fire: float = float(q["rpm"]) * float(cyl[String(q["voice"])]) / 120.0
		check_near(float(q["firing_hz"]), fire, 0.02, "%s: frequencia das explosoes" % n)
		check(absf(float(q["line_hz"]) / (float(q["m"]) * fire) - 1.0) < 0.015, "%s: linha em %.1f Hz = %s x %.1f Hz" % [
			n, float(q["line_hz"]), str(q["m"]), fire])
		check(float(q["drift_st"]) < 0.35, "%s: tom firme dentro do loop (%.2f semitons)" % [n, float(q["drift_st"])])
		check_eq(int(q["samples"]), int(q["samples_wav"]), "%s: o ogg tem o mesmo numero de amostras do loop" % n)


## T-418: o som novo e o PADRAO (jogador novo e save sem escolha = Settings.engine_sound ""); os modos de antes continuam,
## e quem escolheu "loops" em Opcoes fica nos sintetizados.
func test_el_is_default_and_loops_still_an_option() -> void:
	var cfg: EngineAudioConfig = EngineSoundMode.config()
	check_eq(cfg.mode, "el", "PC: o padrao e o som novo")
	check_eq(cfg.mode_mobile, "el", "celular: o padrao e o som novo")
	check_eq(EngineSoundMode.resolve("", "", false, cfg), "el", "sem mexer em Opcoes = som novo (PC)")
	check_eq(EngineSoundMode.resolve("", "", true, cfg), "el", "sem mexer em Opcoes = som novo (celular)")
	check_eq(EngineSoundMode.resolve("", "loops", false, cfg), "loops", "quem escolheu loops continua nos sintetizados")
	check_eq(EngineSoundMode.resolve("", "loops", true, cfg), "loops", "no celular tambem")
	check_eq(EngineAudioConfig.new().mode, "el", "sem o arquivo de dados: tambem o som novo")
	for m in ["rec", "loops", "synth", "mix", "old", "el"]:
		check(m in EngineSoundMode.MODES, "modo %s disponivel" % m)
	check_eq(EngineSoundMode.resolve("", "el", false, cfg), "el", "Opcoes > Audio aceita o som novo")
	check_eq(EngineSoundMode.resolve("", "el", true, cfg), "el", "no celular tambem")
	check_eq(EngineSoundMode.cmdline_mode(PackedStringArray(["--engine-sound=el"])), "el", "le --engine-sound=el")
	check(not EngineSounds.legacy_for_mode("el"), "o som novo usa as regras do diesel (nao as camadas antigas)")
	for lang in ["pt-BR", "en"]:
		var tr: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/%s.json" % lang))
		check(tr is Dictionary and String((tr as Dictionary).get("options.engine_sound_el", "")) != "", "%s: nome da opcao nova" % lang)


## Mesma logica do jogo por cima: so os 10 loops ON/OFF trocam; escape (ExhaustFx), turbina, freio-motor e estalos iguais.
func test_layers_follow_mode() -> void:
	(_bus() as Node).call("_setup_buses")
	var cases: Array = [["eng_i6_std", "", "i6"], ["eng_i6_tuned", "", "i6t"], ["eng_v8", "", "v8"], ["eng_i6_std", "canter", "i4"]]
	for c in cases:
		var spec: Dictionary = EngineSounds.spec(String(c[0]), "turbo_single", "exh_chrome_cut", true, String(c[1]))
		var base := EngineAudio.new()
		base.mode_override = "loops"
		base.setup_spec(spec, true)
		var e := EngineAudio.new()
		e.mode_override = "el"
		e.setup_spec(spec, true)
		check_eq(e.loop_source(), "el", "%s: modo el toca os loops novos" % c[2])
		check_eq(e.sound_mode, "el", "%s: informa o modo el" % c[2])
		check_eq(base.loop_source(), "syn", "%s: modo loops continua nos sintetizados" % c[2])
		var want: Array[String] = []
		for n in base.layer_names():
			want.append(n.replace("syn_%s_on_" % c[2], "el_%s_on_" % c[2]).replace("syn_%s_off_" % c[2], "el_%s_off_" % c[2]))
		want.sort()
		var got: Array[String] = e.layer_names()
		got.sort()
		check_eq(got, want, "%s: mesmas camadas, so ON/OFF trocam" % c[2])
		check_eq(e.exhaust_fx(), base.exhaust_fx(), "%s: mesmo perfil de escapamento" % c[2])
		check(e.proc == null, "%s: sem sintetizador no modo el" % c[2])
		e.update(0.1, 0.0, 0.0, 0.0)
		e.update(0.1, 0.0, 0.0, 0.0)
		check(e.active_layers().has("el_%s_off_700" % c[2]), "%s: lenta toca el_off_700 (%s)" % [c[2], ", ".join(e.active_layers())])
		for i in 40:
			e.update(0.05, 0.6, 1.0, 0.5)
		var act: Array[String] = e.active_layers()
		check(act.has("el_%s_on_1400" % c[2]) or act.has("el_%s_on_1900" % c[2]), "%s: acelerando toca on_1400/1900 (%s)" % [c[2], ", ".join(act)])
		check(not act.has("el_%s_off_700" % c[2]), "%s: acelerando nao toca a lenta" % c[2])
		e.free()
		base.free()
	var cfg: EngineAudioConfig = EngineSoundMode.config()
	var r := EngineAudio.new()                               # outros caminhoes: pelo dado (PC ligado, celular desligado)
	r.positional = true
	r.mode_override = "el"
	r.setup_spec(EngineSounds.spec("eng_i6_std", "turbo_none", "exh_std"), false)
	check_eq(r.loop_source(), "el" if EngineAudio.el_allowed(true) else "syn", "rival segue engine_audio.tres")
	check(cfg.el_rivals and not cfg.el_rivals_mobile, "rivais com o som novo no PC, ainda nao no celular")
	check(EngineAudio.el_allowed(false), "o caminhao do jogador sempre pode")
	r.free()
	check(not EngineAudio.source_complete("zz", "el"), "voz sem arquivos = nao completa (cai nos sintetizados)")


## Nenhum audio de motor antigo foi removido (os outros modos continuam tocando).
func test_no_old_engine_audio_removed() -> void:
	var must: Array[String] = ["engine_damaged_rattle", "engine_start", "exhaust_straight_layer", "jake_brake",
		"turbo_single_whine", "turbo_twin_whine", "turbo_blowoff_1", "turbo_blowoff_2", "syn_exh_pop_1", "syn_exh_pop_2",
		"syn_exh_crack_1", "syn_exh_crack_2", "syn_exh_crack_3", "syn_exh_bwap_1", "syn_exh_bwap_2"]
	for set_name in ["i6_std", "i6_tuned", "v8"]:
		for b in EngineAudio.BANDS:
			must.append("%s_%s" % [set_name, b])
	for p in EngineSounds.PROFILES:
		must.append_array(EngineSounds.profile_layers(p))
	for v in ["i6", "i6t", "v8", "i4"]:
		for r in DieselMix.RPM_POINTS:
			for k in ["on", "off"]:
				must.append(DieselMix.layer(v, k, r, "syn"))
				if v != "v8":
					must.append(DieselMix.layer(v, k, r, "rec"))
		for r in DieselMix.JAKE_POINTS:
			must.append(DieselMix.layer(v, "jake", r))
		for r in DieselMix.OPEN_POINTS:
			must.append(DieselMix.layer(v, "open", r))
	var missing: Array[String] = []
	for n in must:
		if not EngineSounds.has_engine_file(n):
			missing.append(n)
	check(missing.is_empty(), "audio de motor antigo no lugar (%d conferidos; faltando: %s)" % [must.size(), ", ".join(missing)])


func test_apk_weight() -> void:
	var total: int = 0
	for n in _names():
		var f: FileAccess = FileAccess.open(DIR + n + ".ogg", FileAccess.READ)
		if f != null:
			total += f.get_length()
	check(total > 0 and total <= BUDGET_BYTES, "peso dos loops novos no APK: %.2f MB (<= %.2f MB)" % [total / 1.0e6, BUDGET_BYTES / 1.0e6])
