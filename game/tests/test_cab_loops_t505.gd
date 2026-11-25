extends TestCase
## T-505: cada cabine tem o seu PROPRIO som de motor, RECRIADO no ElevenLabs a partir do som padrao (mesmo metodo da
## T-404: clipes afinados pelo giro, tools/gen_engine_t505.py + tools/el_cab_t505.py): loops
## el_cab_<cabine>_<on|off>_<rpm>.ogg. A cara chata (padrao) continua com os loops da T-404 (el_i6_*).
## Confere: os 60 arquivos existem, carregam em loop, emenda sem degrau, nivel igual ao do motor que substituem,
## relatorio da ferramenta (linha no giro certo, md5 do arquivo do jogo), sao DIFERENTES entre si (arquivos e medida de
## som), o jogo toca os loops da cabine no modo "el" com a cor da T-501 reduzida, e o FALLBACK (outro modo, outro motor,
## arquivo faltando = loops da voz + cor inteira da T-501). Peso no APK.
## T-506: os perfis sao agora SONS COMPRAVEIS (a cabine nao conta); o som comprado toca os loops dele em QUALQUER motor
## (6 cil., preparado, V8, leve), com o volume do motor para o qual os loops foram medidos. A curta tem os arquivos mas
## nao e item (test_engine_sound_shop_t506.gd).

const OWN: Array[String] = ["jac", "curta", "americana", "flat_wide", "flat_quad", "canter"]
const DIR: String = "res://assets/audio/engines/"
const REPORT: String = "res://data/audio/el_cab_t505.json"
## Peso dos 60 .ogg (o APK leva o .ogg como esta). Medido em docs/audio_t505/README.md.
const BUDGET_BYTES: int = 2200 * 1000
## Distancia minima de som entre duas cabines (tools/audio_t505_compare.py: 1 = claramente diferente).
const MIN_SOUND_DISTANCE: float = 2.0


func _bus() -> Node:
	return Engine.get_main_loop().root.get_node("AudioBus")


func _names(cab: String) -> Array[String]:
	var out: Array[String] = []
	for r in DieselMix.RPM_POINTS:
		for k in ["on", "off"]:
			out.append(DieselMix.layer("cab_" + cab, k, r, "el"))
	return out


func _all_names() -> Array[String]:
	var out: Array[String] = []
	for c in OWN:
		out.append_array(_names(c))
	return out


func _report() -> Dictionary:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(REPORT)) if FileAccess.file_exists(REPORT) else null
	return data as Dictionary if data is Dictionary else {}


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


func test_profiles_point_to_own_loops() -> void:
	for c in OWN:
		var d: CabSoundDef = CabSound.def_for(c)
		check(d != null, "%s: perfil carrega" % c)
		if d == null:
			continue
		check_eq(d.loops, "cab_" + c, "%s: conjunto de loops proprio" % c)
		check_eq(d.loops_voice, "i4" if c == "canter" else "i6", "%s: substitui o motor %s" % [c, d.loops_voice])
		check(CabSound.problems(d).is_empty(), "%s: perfil valido (%s)" % [c, ", ".join(CabSound.problems(d))])
		check(d.own_fx_scale <= 0.5, "%s: a cor da T-501 por cima dos loops proprios e reduzida (%.2f)" % [c, d.own_fx_scale])
	var ch: CabSoundDef = CabSound.def_for("chata")
	check(ch != null and ch.loops == "i6" and ch.loops_voice == "i6", "cara chata (padrao): os loops do som padrao (el_i6, T-404)")


func test_files_exist_and_loop() -> void:
	for c in OWN:
		check(EngineAudio.source_complete("cab_" + c, "el"), "%s: os 10 loops proprios existem" % c)
	for n in _all_names():
		var s: AudioStream = _bus().stream(n)
		check(s is AudioStreamOggVorbis, "%s carrega (ogg)" % n)
		if s is AudioStreamOggVorbis:
			check((s as AudioStreamOggVorbis).loop, "%s em loop" % n)
			check(s.get_length() > 2.5 and s.get_length() < 4.0, "%s dura %.2f s" % [n, s.get_length()])


## Arquivos distintos: nenhum loop de cabine e copia de outro (de outra cabine, nem do som padrao el_i6 / el_i4).
func test_files_are_distinct() -> void:
	var seen: Dictionary = {}
	var names: Array[String] = _all_names()
	for v in ["i6", "i4"]:
		for r in DieselMix.RPM_POINTS:
			for k in ["on", "off"]:
				names.append(DieselMix.layer(v, k, r, "el"))
	for n in names:
		var md: String = FileAccess.get_md5(DIR + n + ".ogg")
		check(md != "" and not seen.has(md), "%s: arquivo proprio (igual a %s?)" % [n, String(seen.get(md, ""))])
		seen[md] = n


func test_seam_has_no_step() -> void:
	for n in _all_names():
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
		check(worst <= 1.5 * p999, "%s: emenda sem degrau (%.2f x o maior degrau normal)" % [n, worst / maxf(p999, 1e-9)])


## Nivel: cada loop fica a menos de 1,5 dB do loop sintetizado do motor que ele substitui (i6, ou i4 no Canter): a
## mistura, o escape e os outros caminhoes continuam equilibrados (troca de cabine nao muda o volume).
func test_levels_match_the_replaced_voice() -> void:
	for c in OWN:
		var base: String = CabSound.def_for(c).loops_voice
		for r in DieselMix.RPM_POINTS:
			for k in ["on", "off"]:
				var el: AudioStream = _bus().stream(DieselMix.layer("cab_" + c, k, r, "el"))
				var syn: AudioStream = _bus().stream(DieselMix.layer(base, k, r, "syn"))
				if el == null or syn == null:
					check(false, "%s %s %d: arquivos para medir" % [c, k, int(r)])
					continue
				var a: float = _rms_db(_mix(el, 1.0), int(el.get_length() * AudioServer.get_mix_rate()))
				var b: float = _rms_db(_mix(syn, 1.0), int(syn.get_length() * AudioServer.get_mix_rate()))
				check(absf(a - b) < 1.5, "%s %s %d: nivel %.1f dB x motor %s %.1f dB" % [c, k, int(r), a, base, b])


## Relatorio da ferramenta (medido no .ogg decodificado): linha grave no giro certo, sem deriva, md5 do arquivo do jogo.
func test_report_matches_files() -> void:
	var rep: Dictionary = _report()
	check(not rep.is_empty(), "relatorio el_cab_t505.json le como JSON")
	var by_name: Dictionary = {}
	for q in rep.get("loops", []):
		by_name[String(q["name"])] = q
	for n in _all_names():
		check(by_name.has(n), "%s no relatorio" % n)
		if not by_name.has(n):
			continue
		var q: Dictionary = by_name[n]
		check_eq(String(q["md5"]), FileAccess.get_md5(DIR + n + ".ogg"), "%s: o relatorio mediu este arquivo" % n)
		check(bool(q["ok"]), "%s: CONFERE na ferramenta" % n)
		check(absf(float(q["line_err_pct"])) < 1.5, "%s: linha a %.2f%% do giro" % [n, float(q["line_err_pct"])])
		check(float(q["drift_st"]) < 0.35, "%s: tom firme (%.2f st)" % [n, float(q["drift_st"])])
		check_eq(int(q["samples"]), int(q["samples_wav"]), "%s: ogg com as amostras do loop" % n)


## Som diferente: tools/audio_t505_compare.py mede brilho, forma do espectro e altura da nota de cada cabine (a chata
## com os loops do som padrao) e grava a distancia do par mais parecido no relatorio, com o md5 dos arquivos medidos.
func test_cabs_sound_different() -> void:
	var cmp: Dictionary = _report().get("compare", {}) as Dictionary
	check(not cmp.is_empty(), "relatorio tem a comparacao entre as cabines")
	if cmp.is_empty():
		return
	var cabs: Dictionary = cmp.get("cabs", {}) as Dictionary
	for c in ["chata"] + OWN:
		check(cabs.has(c), "%s medida" % c)
	check(float(cmp["min_distance"]) >= MIN_SOUND_DISTANCE, "par mais parecido (%s) a %.1f (minimo %.1f)" % [
		String(cmp["min_pair"]), float(cmp["min_distance"]), MIN_SOUND_DISTANCE])
	var md: Dictionary = cmp.get("md5", {}) as Dictionary
	for n in _all_names():
		check_eq(String(md.get(n, "")), FileAccess.get_md5(DIR + n + ".ogg"), "%s: comparacao feita com este arquivo" % n)
	if cabs.has("americana") and cabs.has("chata") and cabs.has("canter"):
		check(float(cabs["americana"]["line"]) < float(cabs["chata"]["line"]), "americana mais grave que o padrao")
		check(float(cabs["americana"]["cent_on"]) < float(cabs["chata"]["cent_on"]), "americana mais escura que o padrao")


func test_engine_audio_plays_own_loops() -> void:
	(_bus() as Node).call("_setup_buses")
	for c in OWN + ["chata"]:
		var body: String = "canter" if c == "canter" else ""
		var s: Dictionary = EngineSounds.spec("eng_i6_std", "turbo_none", "exh_std", true, body, false, "", c)
		var want: String = "cab_" + c if c != "chata" else "i6"
		check_eq(String(s.get("cab_loops", "")), want, "%s: spec aponta os loops proprios" % c)
		var e := EngineAudio.new()
		e.mode_override = "el"
		e.setup_spec(s, false)
		check_eq(e.loop_voice(), want, "%s: toca os loops proprios" % c)
		check_eq(e.loop_source(), "el", "%s: fonte el" % c)
		check(e.layer_names().has(DieselMix.layer(want, "on", 1400.0, "el")), "%s: camada on_1400 propria" % c)
		check_eq(e.sub_bus(), "", "%s: sem ronco grave por cima (o som recriado ja tem o grave)" % c)
		check_near(CabSound.pitch_mul(e.cab_fx(), 1.0), 1.0, 1e-4, "%s: sem mudar o tom por cima" % c)
		var plain: Dictionary = EngineSounds.spec("eng_i6_std", "turbo_none", "exh_std", true, body, false, "", "")
		var fx: Dictionary = e.exhaust_fx()
		var pfx: Dictionary = plain["exh_fx"]
		for k in ["boom_db", "body_db", "bark_db", "air_db", "lp_closed_hz", "lp_res", "drive", "gain_db", "open_db", "turbo_db"]:
			check_near(float(fx.get(k, 0.0)), float(pfx.get(k, 0.0)), 1e-3, "%s: %s sem a cor da T-501 por cima" % [c, k])
		var st: Dictionary = EngineSounds.spec("eng_i6_std", "turbo_single", "exh_std", true, body, false, "", c)
		var pt: Dictionary = EngineSounds.spec("eng_i6_std", "turbo_single", "exh_std", true, body, false, "", "")
		check_near(float(st["turbo_db_own"]), float(pt["turbo_db"]), 1e-4, "%s: turbina no nivel do som padrao" % c)
		check_near(float(st["gain_db_own"]), float(pt["gain_db"]), 1e-4, "%s: volume no nivel do som padrao" % c)
		check_near(float(st["open_db_own"]), float(pt["open_db"]), 1e-4, "%s: escape aberto no nivel do som padrao" % c)
		for i in 30:
			e.update(0.05, 0.6, 1.0, 0.0, 1.0, 15.0)
		var act: Array[String] = e.active_layers()
		check(act.has(DieselMix.layer(want, "on", 1400.0, "el")) or act.has(DieselMix.layer(want, "on", 1900.0, "el")),
			"%s: acelerando toca os loops proprios (%s)" % [c, ", ".join(act)])
		e.free()


func test_fallback_keeps_t501() -> void:
	(_bus() as Node).call("_setup_buses")
	var s: Dictionary = EngineSounds.spec("eng_i6_std", "turbo_none", "exh_std", true, "", false, "", "americana")
	# outro modo (Opcoes > Audio > Loops): loops sintetizados da voz + a cor inteira da T-501 (com o ronco grave)
	var lp := EngineAudio.new()
	lp.mode_override = "loops"
	lp.setup_spec(s, false)
	check_eq(lp.loop_voice(), "i6", "modo loops: loops da voz")
	check_eq(lp.cab_fx(), s["cab_fx"], "modo loops: cor inteira da T-501")
	check_eq(lp.sub_bus(), EngineAudio.SUB_BUS, "modo loops: ronco grave da americana (T-501)")
	lp.free()
	# T-506: outro motor (V8 / 6 cil. preparado / leve): o som COMPRADO toca os loops dele em qualquer motor
	for eng in ["eng_v8", "eng_i6_tuned"]:
		var sv: Dictionary = EngineSounds.spec(eng, "turbo_none", "exh_std", true, "", false, "", "americana")
		check_eq(String(sv.get("cab_loops", "")), "cab_americana", "%s: loops do som comprado" % eng)
		var v := EngineAudio.new()
		v.mode_override = "el"
		v.setup_spec(sv, false)
		check_eq(v.loop_voice(), "cab_americana", "%s: toca o som comprado" % eng)
		check_eq(v.cab_fx(), sv["cab_fx_own"], "%s: cor reduzida (loops proprios)" % eng)
		v.free()
	var ca: Dictionary = EngineSounds.spec("eng_i6_std", "turbo_none", "exh_std", true, "canter", false, "", "americana")
	check_eq(String(ca["voice"]), "i4", "Canter: motor leve")
	check_eq(String(ca.get("cab_loops", "")), "cab_americana", "Canter com o Trovao V8: loops da americana")
	var big: Dictionary = EngineSounds.spec("eng_i6_std", "turbo_none", "exh_std", true, "", false, "", "canter")
	var light: Dictionary = EngineSounds.spec("eng_i6_std", "turbo_none", "exh_std", true, "canter", false, "", "canter")
	check_eq(String(big.get("cab_loops", "")), "cab_canter", "caminhao grande com o Marimbondo: loops do Canter")
	check_near(float(big["gain_db_own"]), float(light["gain_db_own"]), 1e-4,
		"volume segue o motor medido nos loops (i4), nao o do caminhao")
	var am6: Dictionary = EngineSounds.spec("eng_i6_std", "turbo_none", "exh_std", true, "", false, "", "americana")
	check_near(float(ca["gain_db_own"]), float(am6["gain_db_own"]), 1e-4, "americana no Canter: mesmo volume da americana no 6 cil.")
	# arquivo faltando: o conjunto nao esta completo = loops da voz + cor inteira
	var miss: Dictionary = s.duplicate()
	miss["cab_loops"] = "cab_nao_existe"
	check_eq(EngineAudio.own_cab_loops(miss, "el", false), "", "conjunto sem arquivos: nao usa")
	var m := EngineAudio.new()
	m.mode_override = "el"
	m.setup_spec(miss, false)
	check_eq(m.loop_voice(), "i6", "arquivo faltando: loops do som padrao")
	check_eq(m.loop_source(), "el", "arquivo faltando: continua no som el")
	check_eq(m.cab_fx(), s["cab_fx"], "arquivo faltando: cor inteira da T-501")
	m.free()
	# outros caminhoes seguem o dado do "el" (PC sim, celular ainda nao)
	check_eq(EngineAudio.own_cab_loops(s, "el", true), "cab_americana" if EngineAudio.el_allowed(true) else "",
		"rival: loops da cabine so onde o el vale para rivais")
	check_eq(EngineAudio.own_cab_loops(s, "loops", false), "", "fora do modo el: nao usa")
	# interruptor da T-501 desligado: nenhuma cabine (nem loops proprios)
	var cfg: EngineAudioConfig = EngineSoundMode.config()
	cfg.cab_sounds = false
	var off: Dictionary = EngineSounds.spec("eng_i6_std", "turbo_none", "exh_std", true, "", false, "", "americana")
	cfg.cab_sounds = true
	check(not off.has("cab_loops"), "cab_sounds = false: sem loops da cabine (som de antes)")


func test_apk_weight() -> void:
	var total: int = 0
	for n in _all_names():
		var f: FileAccess = FileAccess.open(DIR + n + ".ogg", FileAccess.READ)
		if f != null:
			total += f.get_length()
	check(total > 0 and total <= BUDGET_BYTES, "peso dos loops das cabines no APK: %.2f MB (<= %.2f MB)" % [total / 1.0e6, BUDGET_BYTES / 1.0e6])
