extends TestCase
## T-501: cada cabine tem o seu som do motor, DERIVADO do som principal (T-404 "el" + escape da T-347), por dados
## (game/data/audio/cabsnd_<cabine>.tres, CabSound). Confere: os 7 perfis existem e sao validos, sao claramente
## diferentes entre si, o descritor leva a cabine ao som (o Canter sempre com a dele), as regras de mistura com o escape,
## o tom por faixa de giro, o ronco grave so no caminhao do jogador, e o FALLBACK (sem cabine / cabine sem arquivo /
## interruptor desligado = exatamente o som de antes). Nenhum arquivo de audio novo (pacote Android).
## T-506: a CABINE NAO ESCOLHE MAIS O SOM. Os perfis continuam (5 deles sao os sons de motor compraveis, EngineSoundShop);
## o descritor leva o som comprado em "engine_sound" (CabSound.sound_of) e sem compra todo caminhao toca o padrao.

const SEVEN: Array[String] = ["chata", "jac", "curta", "americana", "flat_wide", "flat_quad", "canter"]
## Distancia minima entre dois perfis (CabSound.distance: 1 = claramente diferente). Medido: 1,62.
const MIN_DISTANCE: float = 1.2


func _bus() -> Node:
	return Engine.get_main_loop().root.get_node("AudioBus")


func test_seven_profiles_exist_and_are_valid() -> void:
	var ids: Array[String] = CabSound.all_ids()
	check_eq(ids.size(), 7, "7 cabines no jogo (6 da garagem + a do Canter): %s" % ", ".join(ids))
	for c in SEVEN:
		check(c in ids, "%s e uma cabine do jogo" % c)
		var d: CabSoundDef = CabSound.def_for(c)
		check(d != null, "%s tem perfil de som (data/audio/cabsnd_%s.tres)" % [c, c])
		if d == null:
			continue
		check_eq(String(d.id), c, "%s: id do perfil" % c)
		var probs: Array[String] = CabSound.problems(d)
		check(probs.is_empty(), "%s: perfil valido (%s)" % [c, ", ".join(probs)])
		check(d.note != "", "%s: personalidade descrita" % c)


func test_profiles_are_clearly_different() -> void:
	var worst: float = 999.0
	var pair: String = ""
	for i in SEVEN.size():
		for j in range(i + 1, SEVEN.size()):
			var a: CabSoundDef = CabSound.def_for(SEVEN[i])
			var b: CabSoundDef = CabSound.def_for(SEVEN[j])
			if a == null or b == null:
				continue
			var dd: float = CabSound.distance(a, b)
			if dd < worst:
				worst = dd
				pair = "%s x %s" % [SEVEN[i], SEVEN[j]]
	check(worst >= MIN_DISTANCE, "perfis claramente diferentes: o par mais parecido (%s) tem %.2f (minimo %.1f)" % [pair, worst, MIN_DISTANCE])
	# cada cabine muda o resultado final (spec) em relacao ao som de antes e as outras
	var seen: Dictionary = {}
	for c in SEVEN:
		var fx: Dictionary = EngineSounds.spec("eng_i6_std", "turbo_single", "exh_std", false, "", false, "", c)["exh_fx"]
		var key: String = "%.2f|%.2f|%.2f|%.2f|%.0f|%.2f|%.2f" % [fx["boom_db"], fx["body_db"], fx["bark_db"], fx["air_db"],
			fx["lp_closed_hz"], fx["lp_res"], fx["drive"]]
		check(not seen.has(key), "%s: cor do escape propria (igual a %s?)" % [c, String(seen.get(key, ""))])
		seen[key] = c


func test_personalities_point_the_right_way() -> void:
	var am: CabSoundDef = CabSound.def_for("americana")
	var jac: CabSoundDef = CabSound.def_for("jac")
	var ch: CabSoundDef = CabSound.def_for("chata")
	var ca: CabSoundDef = CabSound.def_for("canter")
	if am == null or jac == null or ch == null or ca == null:
		check(false, "perfis carregam")
		return
	var am_fx: Dictionary = CabSound.frame_fx(am)
	check(CabSound.pitch_mul(am_fx, 0.0) < 1.0 and CabSound.pitch_mul(am_fx, 1.0) < 1.0, "americana: mais grave em todo o giro")
	check(am.drive > 0.1 and am.boom_db > 2.0, "americana: rouca e com grave")
	check(CabSound.has_sub(am_fx), "americana: ronco grave por baixo")
	var jac_fx: Dictionary = CabSound.frame_fx(jac)
	check(CabSound.pitch_mul(jac_fx, 1.0) > CabSound.pitch_mul(jac_fx, 0.0) * 1.05, "japonesa alta: o tom sobe mais rapido com o giro")
	check(jac.air_db > 0.0 and jac.lp_mul > 1.0, "japonesa alta: fina e limpa")
	check(ch.lp_mul < 0.8 and ch.air_db < 0.0, "cara chata: abafada")
	var top: float = 0.0
	var top_id: String = ""
	for c in SEVEN:
		var p: float = CabSound.pitch_mul(CabSound.frame_fx(CabSound.def_for(c)), 1.0)
		if p > top:
			top = p
			top_id = c
	check_eq(top_id, "canter", "a do Canter e a mais aguda no giro alto")
	check_near(CabSound.pitch_mul(am_fx, 0.0), pow(2.0, am.pitch_idle_st / 12.0), 1e-5, "tom na lenta em semitons")
	check_near(CabSound.pitch_mul({}, 0.7), 1.0, 1e-6, "sem cabine: tom de antes")


## T-506: o som vem do item comprado ("engine_sound"), nunca da cabine; a curta e a chata nao sao itens.
func test_sound_of_descriptor() -> void:
	check_eq(CabSound.sound_of({"cab": "americana", "body": "base"}), "", "cabine americana sem compra: som padrao")
	check_eq(CabSound.sound_of({"cab": "chata", "body": "canter"}), "", "Canter sem compra: som padrao (o leve)")
	check_eq(CabSound.sound_of({"engine_sound": "americana", "cab": "chata"}), "americana", "som comprado vale em qualquer cabine")
	check_eq(CabSound.sound_of({"engine_sound": "canter", "body": "base"}), "canter", "som do Canter num caminhao grande")
	check_eq(CabSound.sound_of({"engine_sound": "curta"}), "", "curta nao entra no jogo (Marco): padrao")
	check_eq(CabSound.sound_of({"engine_sound": "chata"}), "", "chata = o padrao, nao e item")
	check_eq(CabSound.sound_of({"engine_sound": 7}), "", "valor estranho: padrao")
	check_eq(CabSound.sound_of({"engine": "eng_v8"}), "", "descritor sem o campo (cliente antigo): padrao")


func test_fallback_is_the_sound_of_before() -> void:
	var base: Dictionary = EngineSounds.spec("eng_i6_std", "turbo_single", "exh_straight", false, "", false, "stack_side_triple")
	var none: Dictionary = EngineSounds.spec("eng_i6_std", "turbo_single", "exh_straight", false, "", false, "stack_side_triple", "")
	check_eq(none, base, "cabine vazia = spec identico ao de antes")
	check_eq(String(base["cab"]), "", "sem cabine: campo vazio")
	check(Dictionary(base["cab_fx"]).is_empty(), "sem cabine: nada por quadro")
	check(not base["exh_fx"].has("cab"), "sem cabine: escape sem a marca da cabine")
	var missing: Dictionary = EngineSounds.spec("eng_i6_std", "turbo_single", "exh_straight", false, "", false, "stack_side_triple", "nao_existe")
	check_eq(missing["exh_fx"], base["exh_fx"], "cabine sem arquivo: cor do escape de antes")
	check_eq(String(missing["cab"]), "", "cabine sem arquivo: fallback")
	check(not CabSound.enabled(PackedStringArray(["--cab-sound=off"])), "-- --cab-sound=off desliga")
	var cfg: EngineAudioConfig = EngineSoundMode.config()
	check(cfg.cab_sounds, "padrao: som por cabine ligado (data/audio/engine_audio.tres)")
	cfg.cab_sounds = false
	var off: Dictionary = EngineSounds.spec("eng_i6_std", "turbo_single", "exh_straight", false, "", false, "stack_side_triple", "americana")
	cfg.cab_sounds = true
	check_eq(off, base, "interruptor desligado: americana soa como antes")
	# som antigo (ElevenLabs "old"): a cabine nao entra
	var legacy: Dictionary = EngineSounds.spec("eng_i6_std", "turbo_single", "exh_std", false, "", true, "", "americana")
	check(not legacy.has("cab_fx"), "modo antigo (old): sem cabine, igual a antes")


func test_merge_rules() -> void:
	var fx: Dictionary = ExhaustSound.for_ids("exh_stack", "")
	var am: CabSoundDef = CabSound.def_for("americana")
	var m: Dictionary = CabSound.merge_fx(fx, am)
	check_near(float(m["boom_db"]), float(fx["boom_db"]) + am.boom_db, 1e-4, "tom soma")
	check_near(float(m["lp_closed_hz"]), clampf(float(fx["lp_closed_hz"]) * am.lp_mul, 300.0, 20000.0), 0.01, "abafador multiplica")
	check_near(float(m["drive"]), clampf(float(fx["drive"]) + am.drive, 0.0, 0.6), 1e-4, "aspereza soma")
	check_near(float(m["gain_db"]), float(fx["gain_db"]) + am.gain_db, 1e-4, "volume soma")
	check_near(float(m["open_db"]), float(fx["open_db"]) + am.open_db, 1e-4, "escape aberto soma onde existe")
	check_eq(String(m["cab"]), "americana", "marca da cabine (barramento compartilhado dos rivais)")
	check(ExhaustSound.key_of(m) != ExhaustSound.key_of(fx), "chave do barramento muda com a cabine")
	var none: Dictionary = ExhaustSound.neutral()
	var m2: Dictionary = CabSound.merge_fx(none, am)
	check_near(float(m2["open_db"]), -80.0, 1e-4, "sem camada de escape aberto: a cabine nao cria uma")
	check(float(m2["lp_open_hz"]) >= float(m2["lp_closed_hz"]), "abafador aberto >= fechado")


## T-506: trocar de cabine nao muda o som; o descritor leva "engine_sound" ("" sem compra).
func test_descriptor_and_garage_carry_the_cab() -> void:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.new_profile()
	gs.select_cab("americana")
	var desc: Dictionary = gs.truck_descriptor()
	check(desc.has("engine_sound"), "descritor da corrida tem o som do motor (protocolo 38)")
	check_eq(String(desc["engine_sound"]), "", "cabine americana sem compra: som padrao")
	var sd: Dictionary = EngineSounds.from_descriptor(desc, false)
	check_eq(String(sd.get("cab", "")), "", "corrida: som padrao (a cabine nao conta)")
	gs.new_profile()
	var s: Dictionary = EngineSounds.from_descriptor({"engine": "eng_i6_std", "turbo": "turbo_none", "exhaust": "exh_std",
		"cab": "flat_quad", "body": "alubox"}, false)
	check_eq(String(s["cab"]), "", "cabine flat_quad sem compra: padrao")
	var sc: Dictionary = EngineSounds.from_descriptor({"engine": "eng_i6_std", "turbo": "turbo_none", "exhaust": "exh_std",
		"cab": "chata", "body": "canter"}, false)
	check_eq(String(sc["cab"]), "", "Canter sem compra: padrao")
	check_eq(String(sc["voice"]), "i4", "Canter continua com o motor leve (4 cil.)")
	var sb: Dictionary = EngineSounds.from_descriptor({"engine": "eng_i6_std", "turbo": "turbo_none", "exhaust": "exh_std",
		"cab": "chata", "body": "base", "engine_sound": "flat_quad"}, false)
	check_eq(String(sb["cab"]), "flat_quad", "som comprado -> perfil dele")


## T-505: no modo "el" a americana agora toca os loops PROPRIOS (test_cab_loops_t505.gd) e a cor fica quase toda de fora;
## a cor da T-501 continua inteira como reserva (outro modo, outro motor, arquivo faltando): aqui, no modo "loops".
func test_engine_audio_applies_the_cab() -> void:
	(_bus() as Node).call("_setup_buses")
	var e := EngineAudio.new()
	e.mode_override = "loops"
	e.setup_spec(EngineSounds.spec("eng_i6_std", "turbo_none", "exh_std", true, "", false, "", "americana"), false)
	check_eq(e.cab_id(), "americana", "jogador: cabine em uso")
	check_eq(e.sub_bus(), EngineAudio.SUB_BUS, "americana: barramento do ronco grave")
	var idx: int = AudioServer.get_bus_index(EngineAudio.SUB_BUS)
	check(idx >= 0 and AudioServer.get_bus_effect_count(idx) == 1, "ronco: so um passa-baixa (custo)")
	if idx >= 0:
		check_eq(AudioServer.get_bus_send(idx), StringName(e.exhaust_bus()), "ronco passa pelo escape (mesma cor e tunel)")
	var subs: int = 0
	for n in e.layer_names():
		if n.begins_with(EngineAudio.SUB_PREFIX):
			subs += 1
	check_eq(subs, DieselMix.RPM_POINTS.size(), "ronco: uma camada por ponto de giro (so 2 tocam por vez)")
	for i in 40:
		e.update(1.0 / 30.0, 0.5, 1.0, 0.0, 1.0, 15.0)
	var active_sub: int = 0
	var on_pitch: float = 0.0
	var sub_pitch: float = 0.0
	for n in e.active_layers():
		if n.begins_with(EngineAudio.SUB_PREFIX):
			active_sub += 1
	for c in e.get_children():
		if c is AudioStreamPlayer and float(c.volume_db) > -79.0:
			if String(c.bus) == EngineAudio.SUB_BUS:
				sub_pitch = maxf(sub_pitch, float(c.pitch_scale))
			elif String(c.bus) == e.exhaust_bus() and String(c.stream.resource_path).contains("_on_"):
				on_pitch = maxf(on_pitch, float(c.pitch_scale))
	check(active_sub >= 1 and active_sub <= 2, "acelerando: 1 ou 2 camadas do ronco tocando (%d)" % active_sub)
	check_near(sub_pitch, on_pitch * 0.5, 0.02, "ronco uma oitava abaixo do motor (%.3f x %.3f)" % [sub_pitch, on_pitch])
	e.free()
	# mesma cena sem cabine: tom de antes
	var b := EngineAudio.new()
	b.mode_override = "loops"
	b.setup_spec(EngineSounds.spec("eng_i6_std", "turbo_none", "exh_std", true, "", false, "", ""), false)
	for i in 40:
		b.update(1.0 / 30.0, 0.5, 1.0, 0.0, 1.0, 15.0)
	var base_pitch: float = 0.0
	for c in b.get_children():
		if c is AudioStreamPlayer and float(c.volume_db) > -79.0 and String(c.stream.resource_path).contains("_on_"):
			base_pitch = maxf(base_pitch, float(c.pitch_scale))
	check_eq(b.cab_id(), "", "sem cabine")
	check_eq(b.sub_bus(), "", "sem cabine: sem ronco")
	check(on_pitch < base_pitch, "americana mais grave que o som de antes no mesmo giro (%.3f < %.3f)" % [on_pitch, base_pitch])
	b.free()


func test_no_sub_on_rivals_or_without_rumble() -> void:
	(_bus() as Node).call("_setup_buses")
	var r := EngineAudio.new()
	r.positional = true
	r.mode_override = "loops"
	r.setup_spec(EngineSounds.spec("eng_v8", "turbo_none", "exh_std", true, "", false, "", "americana"), false)
	check_eq(r.sub_bus(), "", "rival americana: sem ronco extra (custo)")
	check_eq(r.cab_id(), "americana", "rival: cabine tambem no som (cor e tom)")
	check(r.exhaust_bus().begins_with(ExhaustFx.RIVAL_PREFIX) and r.exhaust_bus().contains("c_americana"),
		"rival: barramento compartilhado por escape + cabine (%s)" % r.exhaust_bus())
	r.free()
	var j := EngineAudio.new()
	j.mode_override = "el"
	j.setup_spec(EngineSounds.spec("eng_i6_std", "turbo_none", "exh_std", true, "", false, "", "jac"), false)
	check_eq(j.sub_bus(), "", "japonesa alta: sem ronco grave")
	j.free()


func test_no_new_audio_files() -> void:
	var total: int = 0
	for c in SEVEN:
		var f := FileAccess.open(CabSound.PATH % c, FileAccess.READ)
		if f != null:
			total += f.get_length()
	check(total > 0 and total < 12 * 1024, "7 perfis = so dados (%d bytes; nenhum audio novo no APK)" % total)
