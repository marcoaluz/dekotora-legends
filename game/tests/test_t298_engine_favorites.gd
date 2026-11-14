extends TestCase
## T-298: padrao do som do motor pelos favoritos do Marco (docs/audio_t298/analise.txt): loops sintetizados (T-197)
## com o 6 cil. refeito, escape padrao com um pouco de ronco aberto (so no caminhao do jogador), escape reto menos
## aspero, turbina simples mais baixa, Canter mais alto. Todos os modos continuam (rec, loops, synth, mix, old).


func _bus() -> Node:
	return Engine.get_main_loop().root.get_node("AudioBus")


## T-418: o padrao passou ao som novo ("el", T-404); os loops sintetizados da T-298 continuam como opcao.
func test_loops_mode_still_selectable() -> void:
	var cfg: EngineAudioConfig = EngineSoundMode.config()
	check_eq(cfg.mode, "el", "PC: padrao = som novo desde a T-418")
	check_eq(cfg.mode_mobile, "el", "celular: padrao = som novo desde a T-418 (loops tambem: sem o sintetizador)")
	check_eq(EngineSoundMode.resolve("", "loops", false, cfg), "loops", "Opcoes > Audio aceita os loops sintetizados")
	for m in ["rec", "loops", "synth", "mix", "old"]:
		check(m in EngineSoundMode.MODES, "modo %s continua disponivel" % m)
	check_eq(EngineSoundMode.resolve("", "old", false, cfg), "old", "Opcoes > Audio aceita o som antigo (ElevenLabs)")
	check_eq(EngineSoundMode.resolve("", "rec", true, cfg), "rec", "gravacao real continua na opcao")
	check_eq(EngineSoundMode.cmdline_mode(PackedStringArray(["--engine-sound=old"])), "old", "le --engine-sound=old")


func test_player_legacy_follows_mode() -> void:
	check(EngineSounds.legacy_for_mode("old"), "modo old = arquivos do ElevenLabs no caminhao do jogador")
	for m in ["rec", "loops", "synth", "mix", ""]:
		check(not EngineSounds.legacy_for_mode(m) or EngineSounds.legacy_default, "modo '%s' nao usa o ElevenLabs" % m)
	var old: Dictionary = EngineSounds.spec("eng_i6_std", "turbo_single", "exh_std", true, "", EngineSounds.legacy_for_mode("old"))
	check(not old.has("voice"), "spec antigo: sem voz do diesel sintetizado")


func test_exhaust_layers_tuned() -> void:
	var std: Dictionary = EngineSounds.spec("eng_i6_std", "turbo_none", "exh_std", false)
	check(float(std["open_db"]) > -60.0 and float(std["open_db"]) <= -8.0, "escape padrao: um pouco de ronco aberto (%.1f dB)" % float(std["open_db"]))
	check(bool(std.get("open_near_only", false)), "ronco do escape padrao so no caminhao do jogador (custo)")
	var straight: Dictionary = EngineSounds.spec("eng_i6_tuned", "turbo_none", "exh_straight", false)
	check(float(straight["open_db"]) <= -3.0, "escape reto menos aspero (era -1 dB)")
	check(float(straight["open_db"]) > float(std["open_db"]), "reto continua mais aberto que o padrao")
	var single: Dictionary = EngineSounds.spec("eng_i6_std", "turbo_single", "exh_std", false)
	var twin: Dictionary = EngineSounds.spec("eng_v8", "turbo_twin", "exh_stack", false)
	check(float(single["turbo_db"]) < 0.0, "turbina simples mais baixa (assobio 1,45 kHz em evidencia)")
	check_eq(float(twin["turbo_db"]), 0.0, "turbina dupla igual (V8 favorito)")
	var canter: Dictionary = EngineSounds.spec("eng_i6_std", "turbo_none", "exh_std", false, "canter")
	check(float(canter["gain_db"]) > float(std["gain_db"]), "Canter (i4) mais alto que antes")


func test_open_layer_only_near() -> void:
	(_bus() as Node).call("_setup_buses")
	var spec: Dictionary = EngineSounds.spec("eng_i6_std", "turbo_none", "exh_std")
	var p := EngineAudio.new()
	p.mode_override = "loops"
	p.setup_spec(spec, false)
	check_eq(p.loop_source(), "syn", "padrao: loops sintetizados")
	check(p.layer_names().has(DieselMix.layer("i6", "open", 1600.0)), "jogador: camada do ronco aberto")
	for i in 120:
		p.update(0.016, 0.5, 1.0, 0.0, 1.0, 20.0)
	check(p.active_layers().has(DieselMix.layer("i6", "open", 1600.0)), "acelerando: ronco aberto toca (%s)" % ", ".join(p.active_layers()))
	p.free()
	var r := EngineAudio.new()
	r.positional = true
	r.mode_override = "loops"
	r.setup_spec(spec, false)
	check(not r.layer_names().has(DieselMix.layer("i6", "open", 1600.0)), "rival com escape padrao: sem camada extra (custo)")
	r.free()
	var old := EngineAudio.new()
	old.mode_override = "old"
	old.setup_spec(spec, false)
	check_eq(old.loop_source(), "syn", "modo old com spec do diesel (rival): loops sintetizados, nao gravacao")
	check(old.proc == null, "modo old: sintetizador desligado")
	old.free()
