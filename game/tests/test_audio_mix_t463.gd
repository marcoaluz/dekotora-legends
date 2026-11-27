extends TestCase
## T-463 "a musica e a energia do jogo": ganho por faixa (MusicGainDef), barramentos e ordem de volume (AudioMixDef +
## MixBuses), EQ leve no Motor/Ambiente, ducking das falas no maximo -4 dB e voltando rapido, migracao das opcoes so de
## quem nunca mexeu no slider, faixa sem ganho = 0 dB. Nenhum teste grava o settings.cfg do PC.

const IN_TREE := true
const TMP_CFG := "user://test_settings_t463.cfg"
const TMP_CFG2 := "user://test_settings_t463_b.cfg"
const MUSIC_DIR := "res://assets/audio/music/"


func _bus() -> Node:
	return Engine.get_main_loop().root.get_node("AudioBus")


func _st() -> Node:
	return Engine.get_main_loop().root.get_node("Settings")


func _rm(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _vol(name: String) -> float:
	return AudioServer.get_bus_volume_db(AudioServer.get_bus_index(name))


# ------------------------------------------------------------------------------------------- ganho por faixa

func test_music_gains_are_sane_and_point_to_real_tracks() -> void:
	var mg: MusicGainDef = MusicGainDef.current()
	check(ResourceLoader.exists(MusicGainDef.PATH), "data/audio/music_gain.tres existe")
	check_near(mg.target_lufs, -14.0, 0.01, "alvo -14 LUFS")
	check_near(mg.peak_dbtp, -1.0, 0.01, "pico -1 dBTP")
	check(mg.gains_db.size() >= 15, "todas as musicas medidas (%d)" % mg.gains_db.size())
	for k in mg.gains_db:
		var g: float = float(mg.gains_db[k])
		check(g >= -6.0 and g <= 6.0, "%s: ganho %.1f dB numa faixa razoavel (-6..+6)" % [k, g])
		var found: bool = false
		for ext in [".ogg", ".mp3", ".wav"]:
			found = found or ResourceLoader.exists(MUSIC_DIR + String(k) + ext)
			found = found or ResourceLoader.exists(MUSIC_DIR + "frete/" + String(k) + ext)   # T-513: musicas dos fretes
		check(found, "%s: a faixa existe em assets/audio/music" % k)
	for n in range(1, 13):                                   # as 12 musicas das fases estao todas la
		var has: bool = false
		for k in mg.gains_db:
			has = has or String(k).begins_with("f%02d_" % n)
		check(has, "fase %d tem ganho" % n)


func test_track_without_gain_is_zero_db() -> void:
	check_eq(MusicGainDef.gain_db("musica_que_nao_existe"), 0.0, "faixa sem entrada = 0 dB")
	check_eq(MusicGainDef.gain_db("fase_prov_3min"), 0.0, "silencio provisorio fica sem ganho")
	check_eq(MusicGainDef.gain_of_stream(null), 0.0, "sem stream = 0 dB")
	check_eq(MusicGainDef.gain_of_stream(AudioStreamGenerator.new()), 0.0, "stream feito no codigo (sem arquivo) = 0 dB")
	var f05: float = float(MusicGainDef.current().gains_db["f05_miyuki_n1"])
	check_eq(MusicGainDef.gain_db("res://assets/audio/music/f05_miyuki_n1.ogg"), f05, "caminho res:// acha a faixa")
	check_eq(MusicGainDef.gain_db("f05_miyuki_n1.ogg"), f05, "nome com extensao acha a faixa")
	var bad := MusicGainDef.new()
	bad.gains_db = {"x": 99.0}
	check_eq(bad.gain_of("x"), MusicGainDef.LIMIT_DB, "entrada quebrada nunca passa de 12 dB")


func test_music_players_use_the_track_gain() -> void:
	var bus: Node = _bus()
	var mix: AudioMixDef = AudioMixDef.current()
	check_near(float(bus.call("music_db", "f05_miyuki_n1")), mix.music_player_db + MusicGainDef.gain_db("f05_miyuki_n1"), 0.001,
			"musica de tela = player + ganho da faixa")
	check_near(float(bus.call("music_db", "nao_existe")), mix.music_player_db, 0.001, "faixa sem ganho toca no nivel do player")
	check(mix.music_player_db > -4.0, "player da musica mais alto que o antigo -4 dB")
	var stage: AudioStream = load(MUSIC_DIR + "f05_miyuki_n1.ogg")
	var ra := RaceAudio.new()
	ra.music_db = mix.music_player_db + MusicGainDef.gain_of_stream(stage)
	check_near(ra.music_db, mix.music_player_db + MusicGainDef.gain_db("f05_miyuki_n1"), 0.001, "musica da fase com o ganho dela")
	ra.free()


# ------------------------------------------------------------------------------------------------- barramentos

func test_buses_exist_with_light_eq_and_limiter() -> void:
	_bus().call("_setup_buses")
	for b in ["Master", "Music", "Engine", "SFX", "Voice", "Ambient", "UI"]:
		check(AudioServer.get_bus_index(b) >= 0, "barramento %s existe" % b)
	check_eq(AudioServer.get_bus_send(AudioServer.get_bus_index("Ambient")), &"SFX", "Ambiente segue o volume dos efeitos")
	check_eq(AudioMixDef.ambient_bus(), "Ambient", "loops de ambiente vao para o Ambiente")
	for b in ["Engine", "Ambient"]:
		var eq: AudioEffectEQ6 = MixBuses.eq_of(b)
		check(eq != null, "%s tem o EQ6 (leve: 6 bandas, codigo nativo)" % b)
		if eq == null:
			continue
		var lo_mid: float = eq.get_band_gain_db(2)            # 320 Hz: medios-graves que cobrem a musica
		check(lo_mid <= -2.0, "%s: corte nos medios-graves (320 Hz %.1f dB)" % [b, lo_mid])
		for i in AudioMixDef.EQ_BANDS:
			var g: float = eq.get_band_gain_db(i)
			check(g <= 0.0 and g >= -6.0, "%s banda %d: corte leve (%.1f dB)" % [b, i, g])
		check_eq(eq.get_band_gain_db(0), 0.0, "%s: 32 Hz intacto" % b)
	for b in ["Music", "SFX", "Voice", "Master"]:
		check(MixBuses.eq_of(b) == null, "%s sem EQ (so Motor e Ambiente)" % b)
	check(MixBuses.tagged(AudioServer.get_bus_index("Master"), MixBuses.LIMITER_TAG) >= 0, "limitador no Master")
	_bus().call("_setup_buses")                               # de novo: nada duplica
	var n: int = 0
	var eng: int = AudioServer.get_bus_index("Engine")
	for i in AudioServer.get_bus_effect_count(eng):
		n += 1 if AudioServer.get_bus_effect(eng, i).resource_name == MixBuses.EQ_TAG else 0
	check_eq(n, 1, "um EQ so no Motor depois de montar 2 vezes")


func test_factory_volumes_put_the_music_in_front() -> void:
	var st: Node = _st()
	var keep: Dictionary = {}
	for k in AudioMixDef.SLIDERS:
		keep[k] = st.get(k)
		st.set(k, AudioMixDef.default_of(k))
	_bus().call("_setup_buses")
	_bus().call("apply_settings")
	var mix: AudioMixDef = AudioMixDef.current()
	var music: float = _vol("Music") + mix.music_player_db
	var engine: float = _vol("Engine")
	var ambient: float = _vol("SFX") + _vol("Ambient")
	check_near(_vol("Music"), 0.0, 0.01, "Musica de fabrica no maximo")
	check(engine < 0.0 and engine >= -6.0, "Motor um pouco abaixo (%.1f dB)" % engine)
	check(ambient < engine, "Ambiente abaixo do motor (%.1f dB)" % ambient)
	check(_vol("Music") > _vol("SFX") and _vol("SFX") > engine, "ordem: Musica > Efeitos > Motor")
	check(music > engine, "musica (player + barramento %.1f) na frente do motor (%.1f)" % [music, engine])
	check(_vol("Voice") >= 0.0, "Vozes com a folga para ficar claras sobre a musica (%.1f dB)" % _vol("Voice"))
	check_eq(mix.music_volume, 1.0, "fabrica: musica 100%")
	check(mix.engine_volume < 0.8 + 0.001 and mix.engine_volume > 0.5, "fabrica: motor um pouco abaixo")
	for k in keep:
		st.set(k, keep[k])
	_bus().call("apply_settings")


func test_engine_has_its_own_slider() -> void:
	var st: Node = _st()
	var keep_e: float = float(st.get("engine_volume"))
	var keep_s: float = float(st.get("sfx_volume"))
	st.set("engine_volume", 0.0)
	st.set("sfx_volume", 1.0)
	_bus().call("apply_settings")
	check(AudioServer.is_bus_mute(AudioServer.get_bus_index("Engine")), "motor no zero = mudo")
	check(not AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")), "efeitos continuam (sliders separados)")
	st.set("engine_volume", keep_e)
	st.set("sfx_volume", keep_s)
	_bus().call("apply_settings")


# ---------------------------------------------------------------------------------------------------- ducking

func test_ducking_is_soft_and_fast() -> void:
	var mix: AudioMixDef = AudioMixDef.current()
	check(mix.duck_max_db >= -4.0 and mix.duck_max_db < 0.0, "ducking no maximo -4 dB (%.1f)" % mix.duck_max_db)
	check(mix.duck_release_s <= 0.3, "volta rapido (%.2f s)" % mix.duck_release_s)
	check(mix.duck_attack_s <= 0.15, "desce rapido (%.2f s)" % mix.duck_attack_s)
	check(VoiceRules.current().duck_db >= -4.0, "regras das vozes pedem no maximo -4 dB")
	var vp := VoicePlayer.new()
	check(vp.duck_db >= -4.0, "VoicePlayer padrao -4 dB")
	vp.free()
	check_eq(AudioMixDef.clamp_duck(-7.0), mix.duck_max_db, "pedido de -7 vira -4")
	check_eq(AudioMixDef.clamp_duck(-2.0), -2.0, "pedido leve passa igual")
	check_eq(AudioMixDef.clamp_duck(3.0), 0.0, "nunca aumenta")
	var bus: Node = _bus()
	bus.call("_setup_buses")
	bus.call("set_duck", -7.0)
	for b in ["Music", "Engine"]:
		var idx: int = AudioServer.get_bus_index(b)
		var e: int = MixBuses.tagged(idx, "voice_duck")
		check(e >= 0, "%s tem o ducking" % b)
		if e >= 0:
			check_near((AudioServer.get_bus_effect(idx, e) as AudioEffectAmplify).volume_db, -4.0, 0.001, "%s abaixa so 4 dB" % b)
	bus.call("set_duck", 0.0)


# -------------------------------------------------------------------------------------------------- migracao

func _cfg(values: Dictionary, version: int = 0, touched: Array = []) -> ConfigFile:
	var cfg := ConfigFile.new()
	for k in values:
		cfg.set_value("audio", k, values[k])
	if version > 0:
		cfg.set_value("audio", "mix_version", version)
		cfg.set_value("audio", "touched", touched)
	return cfg


func test_migration_old_file_untouched_gets_new_defaults() -> void:
	var mix: AudioMixDef = AudioMixDef.current()
	var r: Dictionary = AudioMixDef.read_saved(_cfg({"music_volume": 0.8, "sfx_volume": 1.0, "voice_volume": 0.9}))
	check_eq(r["music_volume"], mix.music_volume, "musica antiga de fabrica (0,8) -> nova")
	check_eq(r["sfx_volume"], mix.sfx_volume, "efeitos antigos de fabrica -> novos")
	check_eq(r["voice_volume"], mix.voice_volume, "vozes antigas de fabrica -> novas")
	check_eq(r["engine_volume"], mix.engine_volume, "motor (novo) de fabrica")
	check((r["touched"] as Array).is_empty(), "ninguem mexeu")
	var empty: Dictionary = AudioMixDef.read_saved(ConfigFile.new())
	check_eq(empty["music_volume"], mix.music_volume, "arquivo sem audio = fabrica")


func test_migration_old_file_keeps_what_the_player_moved() -> void:
	var mix: AudioMixDef = AudioMixDef.current()
	var r: Dictionary = AudioMixDef.read_saved(_cfg({"music_volume": 0.5, "sfx_volume": 0.6, "voice_volume": 0.9}))
	check_near(float(r["music_volume"]), 0.5, 0.0001, "mexeu na musica: mantem 0,5")
	check_near(float(r["sfx_volume"]), 0.6, 0.0001, "mexeu nos efeitos: mantem 0,6")
	check_near(float(r["engine_volume"]), 0.6, 0.0001, "motor seguia os efeitos: fica com o valor dele")
	check_eq(r["voice_volume"], mix.voice_volume, "vozes nao mexidas -> fabrica nova")
	var t: Array = r["touched"]
	check("music_volume" in t and "sfx_volume" in t and "engine_volume" in t and not "voice_volume" in t, "marcados: %s" % str(t))
	var r2: Dictionary = AudioMixDef.read_saved(_cfg({"music_volume": 0.8004, "sfx_volume": 1.0}))
	check_eq(r2["music_volume"], mix.music_volume, "igual ao padrao antigo (arredondado) = nao mexeu")


func test_migration_new_file_follows_factory_only_for_untouched() -> void:
	var mix: AudioMixDef = AudioMixDef.current()
	var r: Dictionary = AudioMixDef.read_saved(_cfg({"music_volume": 0.3, "sfx_volume": 0.2, "engine_volume": 0.1,
			"voice_volume": 0.4}, AudioMixDef.VERSION, ["music_volume", "voice_volume", "algo_estranho"]))
	check_near(float(r["music_volume"]), 0.3, 0.0001, "mexida: mantem")
	check_near(float(r["voice_volume"]), 0.4, 0.0001, "mexida: mantem")
	check_eq(r["sfx_volume"], mix.sfx_volume, "nao mexida: segue a fabrica (mesmo com outro valor gravado)")
	check_eq(r["engine_volume"], mix.engine_volume, "nao mexida: segue a fabrica")
	check(not "algo_estranho" in (r["touched"] as Array), "chave desconhecida ignorada")
	var r3: Dictionary = AudioMixDef.read_saved(_cfg({"music_volume": 7.0}, AudioMixDef.VERSION, ["music_volume"]))
	check_eq(r3["music_volume"], 1.0, "valor fora de 0..1 e cortado")


func test_settings_round_trip_saves_version_and_touched() -> void:
	var st: Node = _st()
	var keep: Dictionary = {"voice_subs": st.get("voice_subs"), "quality": st.get("quality"), "language": st.get("language")}
	for k in AudioMixDef.SLIDERS:
		keep[k] = st.get(k)
	var keep_t: Array = (st.get("audio_touched") as Array).duplicate()
	var old := _cfg({"music_volume": 0.8, "sfx_volume": 0.4, "voice_volume": 0.9})
	old.set_value("audio", "voice_subtitles", int(keep["voice_subs"]))
	old.set_value("graphics", "version", 2)
	old.set_value("graphics", "quality", int(keep["quality"]))
	old.set_value("general", "language", String(keep["language"]))
	old.save(TMP_CFG)
	st.call("load_settings", TMP_CFG)
	check_eq(float(st.get("music_volume")), AudioMixDef.default_of("music_volume"), "Settings: musica nao mexida -> fabrica nova")
	check_near(float(st.get("sfx_volume")), 0.4, 0.0001, "Settings: efeitos mexidos -> mantidos")
	check_near(float(st.get("engine_volume")), 0.4, 0.0001, "Settings: motor herda os efeitos mexidos")
	st.call("touch_audio", "music_volume")
	st.call("touch_audio", "music_volume")
	st.call("touch_audio", "nao_e_slider")
	st.set("music_volume", 0.65)
	st.call("save_settings", TMP_CFG2)
	var back := ConfigFile.new()
	back.load(TMP_CFG2)
	check_eq(int(back.get_value("audio", "mix_version", 0)), AudioMixDef.VERSION, "grava a versao da mistura")
	var t: Array = back.get_value("audio", "touched", [])
	check_eq(t.count("music_volume"), 1, "musica marcada uma vez")
	check(not "nao_e_slider" in t, "so sliders entram na lista")
	var again: Dictionary = AudioMixDef.read_saved(back)
	check_near(float(again["music_volume"]), 0.65, 0.0001, "reabrindo: a musica mexida fica")
	check_near(float(again["sfx_volume"]), 0.4, 0.0001, "reabrindo: efeitos mexidos ficam")
	check_eq(again["voice_volume"], AudioMixDef.default_of("voice_volume"), "reabrindo: vozes seguem a fabrica")
	for k in keep:
		st.set(k, keep[k])
	(st.get("audio_touched") as Array).assign(keep_t)
	_bus().call("apply_settings")
	_rm(TMP_CFG)
	_rm(TMP_CFG2)


func test_old_mix_for_listening_before_and_after() -> void:
	var o: AudioMixDef = AudioMixDef.old_mix()                # -- --mix=old: o som de antes, para comparar
	check_near(o.music_volume, 0.8, 0.0001, "antes: musica 80%")
	check_near(o.music_player_db, -4.0, 0.0001, "antes: player -4 dB")
	check_near(o.duck_max_db, -7.0, 0.0001, "antes: abaixava 7 dB")
	for i in AudioMixDef.EQ_BANDS:
		check_eq(o.engine_eq_db[i], 0.0, "antes: motor sem EQ")
	check(not AudioMixDef.old_mode(), "os testes rodam com a mistura nova")
