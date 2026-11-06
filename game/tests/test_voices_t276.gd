extends TestCase
## T-276: voices of the rivals and the player's voice button. Data (every trigger has a line in every voice, the
## wheel fills for every voice, gender text), the director (one line at a time, 8 s per rival, no line twice in a
## row, deterministic, "Falas fortes" off), the player's button (4 s, retort, mood), the network room (only ids,
## never audio) and the presentation without audio files (subtitle, no crash).


func _sim(bots: int, traffic: int = -1) -> RaceSim:
	var s := RaceSim.new(Track.make_test_track(), traffic, 42)
	for i in bots + 1:
		var g: Vector2 = StartGrid.slot(i, bots + 1)
		s.add_truck(g.x, g.y)
		s.trucks[i].is_bot = i > 0
	return s


func _director(s: RaceSim, strong: bool = true, seed_: int = 9) -> VoiceDirector:
	var voices: Array[String] = []
	for i in s.trucks.size():
		voices.append(VoiceBank.voice_ids()[(i * 3) % VoiceBank.voice_ids().size()])
	var d := VoiceDirector.new()
	d.setup(voices, seed_, strong, false)
	return d


func test_bank_has_30_lines_and_every_voice_24() -> void:
	check_eq(VoiceBank.line_ids().size(), 30, "30 falas")
	check(VoiceBank.voice_ids().size() >= 10, "vozes de todos os arquetipos, homem e mulher")
	var genders: Dictionary = {}
	var ages: Dictionary = {}
	var wave1: Dictionary = {}
	for vid in VoiceBank.voice_ids():
		var v: VoiceDef = VoiceBank.voice(vid)
		check_eq(v.lines.size(), 24, "%s tem 24 falas" % vid)
		check(v.default_taunt in v.lines, "%s: provocacao padrao no perfil" % vid)
		check(v.timbre_pt != "" and v.design_prompt != "", "%s: timbre descrito" % vid)
		genders["%s:%s" % [v.archetype, v.gender]] = true
		ages["%s:%s" % [v.gender, v.age_band]] = true
		if v.wave == 1:
			wave1[v.gender] = int(wave1.get(v.gender, 0)) + 1
		for lid in v.lines:
			check(VoiceBank.line(lid) != null, "%s: fala %s existe" % [vid, lid])
			var tx: Dictionary = VoiceBank.text(vid, lid)
			check(String(tx["ja"]) != "" and String(tx["romaji"]) != "" and String(tx["pt"]) != "", "%s %s: texto" % [vid, lid])
			check(float(tx["duration"]) >= 0.6 and float(tx["duration"]) <= 2.5, "%s %s: duracao 0,6-2,5 s" % [vid, lid])
	for arch in ["yankii", "educado", "debochado", "veterano", "durona"]:
		check(genders.has(arch + ":m") and genders.has(arch + ":f"), "arquetipo %s com voz de homem e de mulher" % arch)
	for g in ["m", "f"]:
		for band in ["young", "adult", "old"]:
			check(ages.has(g + ":" + band), "voz %s %s" % [g, band])
	check(int(wave1.get("m", 0)) >= 1 and int(wave1.get("f", 0)) >= 1, "1a leva com homem e mulher")
	var total_wave1: int = int(wave1.get("m", 0)) + int(wave1.get("f", 0))
	check_eq(total_wave1, 3, "1a leva = 3 vozes x 24 falas")


func test_every_trigger_finds_a_line_in_every_voice() -> void:
	for t in VoiceRules.TRIGGERS:
		for vid in VoiceBank.voice_ids():
			check(not VoiceBank.candidates(vid, t, true).is_empty(), "gatilho %s sem fala na voz %s" % [t, vid])
	for lid in VoiceBank.line_ids():
		check(not VoiceBank.line(lid).triggers.is_empty(), "fala %s sem gatilho" % lid)
		for t in VoiceBank.line(lid).triggers:
			check(t in VoiceRules.TRIGGERS, "fala %s: gatilho %s conhecido" % [lid, t])


func test_female_voices_use_female_text() -> void:
	check(String(VoiceBank.text("anego_f30", "19")["ja"]).begins_with("あたし"), "mulher diz atashi (19)")
	check(String(VoiceBank.text("yankii_m35", "19")["ja"]).begins_with("俺"), "homem diz ore (19)")
	check(String(VoiceBank.text("reigi_f32", "19")["ja"]).contains("私"), "educada diz watashi em keigo")
	check(String(VoiceBank.text("reigi_m30", "09")["ja"]).contains("ください"), "educado xinga em keigo")


func test_wheel_fills_for_every_voice_with_and_without_strong_lines() -> void:
	var rng := RandomNumberGenerator.new()
	for vid in VoiceBank.voice_ids():
		for slot in ["tap"] + VoiceBank.WHEEL:
			check(VoiceBank.wheel_line(vid, slot, true, rng) != "", "%s: roda %s" % [vid, slot])
			var mild: String = VoiceBank.wheel_line(vid, slot, false, rng)
			check(mild != "" and not VoiceBank.line(mild).strong, "%s: roda %s sem falas fortes = fala leve" % [vid, slot])


func test_burst_of_every_trigger_plays_only_one_line() -> void:
	var s: RaceSim = _sim(1)
	var d: VoiceDirector = _director(s)
	d.step(s, [])                                         # the start line
	for i in 120:
		s.step()
		d.step(s, s.drain_events())
	for t in VoiceRules.TRIGGERS:
		d.inject(1, t, 0)
	s.step()
	var out: Array[Dictionary] = d.step(s, s.drain_events())
	check(out.size() <= 1, "rajada: no maximo 1 fala (%d)" % out.size())


## A whole quick race (1 human + 3 bots, traffic): lines never overlap, 8 s per rival, never the same line twice
## in a row, every event carries only ids.
func _race_lines(seed_: int, strong: bool = true) -> Array[Dictionary]:
	var s: RaceSim = _sim(3, TrafficSim.Density.NORMAL)
	var d: VoiceDirector = _director(s, strong, seed_)
	var bots: Array[BotDriver] = []
	for i in 4:
		bots.append(BotDriver.new(clampi(i - 1, 0, 2), seed_ + i, s.trucks[i].x, i == 1, i == 0))
	var all: Array[Dictionary] = []
	for tick in 30 * 150:
		for i in 4:
			s.set_command(i, bots[i].command_for(s, i, RaceSim.FIXED_DT))
		s.step()
		for e in d.step(s, s.drain_events()):
			e["t"] = s.time
			all.append(e)
		if tick % 150 == 0:
			d.request_player(0, "tap" if tick % 300 == 0 else VoiceBank.WHEEL[(tick / 150) % 4], s.time)
	return all


func test_race_lines_never_overlap_and_respect_cooldowns() -> void:
	var lines: Array[Dictionary] = _race_lines(3)
	check(lines.size() >= 8, "a corrida teve falas (%d)" % lines.size())
	var rules: VoiceRules = VoiceRules.current()
	var last_by: Dictionary = {}
	var last_line_by: Dictionary = {}
	for i in lines.size():
		var e: Dictionary = lines[i]
		check_eq(e.keys().size(), 7, "evento so com ids (tipo, caminhao, fala, voz, gatilho, duracao, t)")
		var player_line: bool = String(e["trigger"]).begins_with("player_")
		if i > 0 and not player_line:
			var p: Dictionary = lines[i - 1]
			check(float(e["t"]) + 1e-4 >= float(p["t"]) + float(p["dur"]), "fala %d comecou em cima da anterior (%.2f < %.2f)" % [i, float(e["t"]), float(p["t"]) + float(p["dur"])])
		var k: int = int(e["truck"])
		if not player_line:
			if last_by.has(k):
				check(float(e["t"]) - float(last_by[k]) >= rules.rival_cooldown - 1e-4, "rival %d falou 2x em menos de 8 s" % k)
			last_by[k] = float(e["t"])
		if last_line_by.has(k) and VoiceBank.voice(String(e["voice"])).lines.size() > 1:
			check(String(e["line"]) != String(last_line_by[k]) or player_line, "caminhao %d repetiu a fala %s" % [k, e["line"]])
		last_line_by[k] = String(e["line"])


func test_director_is_deterministic_and_strong_off_is_mild() -> void:
	var a: Array[Dictionary] = _race_lines(11)
	var b: Array[Dictionary] = _race_lines(11)
	check_eq(a.size(), b.size(), "mesma semente, mesmas falas")
	for i in mini(a.size(), b.size()):
		check(String(a[i]["line"]) == String(b[i]["line"]) and int(a[i]["truck"]) == int(b[i]["truck"]), "fala %d igual" % i)
	for e in _race_lines(11, false):
		check(not VoiceBank.line(String(e["line"])).strong, "Falas fortes desligado: %s e forte" % e["line"])
	check_eq(VoiceBank.substitute("yankii_m35", "09", "crash_suffered", true), "09", "com falas fortes nao troca")
	var sub: String = VoiceBank.substitute("yankii_m35", "09", "overtaken", false)
	check(sub == "25", "sem falas fortes: xingamento vira fala leve do mesmo gatilho (veio %s)" % sub)


func test_player_button_cooldown_retort_and_mood() -> void:
	var s: RaceSim = _sim(1)
	s.trucks[1].z = 20.0
	var d: VoiceDirector = _director(s)
	d.rules.retort_chance = 1.0
	var bot := BotDriver.new(1, 5, 0.0, true)
	d.drivers = {1: bot}
	d.step(s, [])
	check(d.request_player(0, "tap", s.time), "botao aceito")
	check(not d.request_player(0, "insult", s.time + 1.0), "recarga de 4 s")
	var said: Array[Dictionary] = []
	for i in 30 * 12:
		s.step()
		said.append_array(d.step(s, s.drain_events()))
	check(not said.is_empty() and String(said[0]["trigger"]) == "player_tap" and int(said[0]["truck"]) == 0, "fala do jogador saiu")
	check(bot.provoked_t > 0.0 or said.size() > 1, "rival provocado")
	var retort: bool = false
	for e in said:
		retort = retort or (String(e["trigger"]) == "provoked" and int(e["truck"]) == 1)
	check(retort, "rival revidou")
	check(d.request_player(0, "polite", s.time), "depois de 4 s aceita de novo")


func test_room_sends_only_ids_and_handles_the_button() -> void:
	var r := Room.new("VOZ234")
	var lo: Dictionary = {"parts": [], "engine": "eng_i6_std", "turbo": "turbo_none", "exhaust": "exh_std", "jake": false,
		"paint": "#d1303f", "voice": "anego_f30", "systems": {"engine": 100.0, "steering": 100.0}}
	r.add_member(100, "A", "CODEA", lo)
	r.set_rules(100, {"bots": 1})
	r.set_ready(100, true)
	r.try_start(100, 21)
	r.mark_loaded(100)
	r.advance(0.01)
	r.advance(r.countdown + 0.01)
	check_eq(r.state, Protocol.RoomState.RACING, "largou")
	check_eq(r.voice.voices[0], "anego_f30", "voz do jogador vem do descritor")
	r.step_tick()
	check(r.request_voice(100, "provoke"), "botao de voz no servidor")
	check(not r.request_voice(100, "provoke"), "recarga no servidor")
	var voice_evs: Array[Dictionary] = []
	for i in 10:
		r.step_tick()
	for e in r.drain_events():
		if String(e["type"]) == "voice":
			voice_evs.append(e)
			for v in e.values():
				check(not (v is Object) and not (v is PackedByteArray), "evento de voz sem audio")
	var mine: bool = false
	for e in voice_evs:
		mine = mine or (int(e["truck"]) == 0 and String(e["voice"]) == "anego_f30")
	check(mine, "a fala do jogador foi para os clientes")
	check(Protocol.VERSION >= 27, "protocolo subiu (27 = vozes; T-282: 28)")


func test_presentation_without_audio_files_shows_subtitle() -> void:
	var s: RaceSim = _sim(1)
	var vp := VoicePlayer.new()
	check(not vp.play("kozo_f18", "29"), "sem arquivo: nao toca e nao quebra")
	vp.free()
	var tx: Dictionary = {"pt": "Tá com medo?", "en": "Scared?", "romaji": "Bibitten no?", "ja": "ビビってんの？"}
	check_eq(VoiceSubtitle.lines_for(tx, 1), ["Tá com medo?"] as Array[String], "legenda em portugues (T-309: so a traducao)")
	check_eq(VoiceSubtitle.lines_for(tx, 2), ["Scared?"] as Array[String], "legenda em ingles")
	check_eq(VoiceSubtitle.lines_for({"pt": "a"}, 2), ["a"] as Array[String], "sem ingles cai no portugues")
	check(VoiceSubtitle.lines_for({"pt": "a"}, 0).is_empty(), "legenda desligada")
	check_eq(VoicePlayer.place_for(120.0, 70.0, 0.0, false), VoicePlayer.Place.RADIO, "rival longe = radio")
	check_eq(VoicePlayer.place_for(10.0, 70.0, 1.0, false), VoicePlayer.Place.TUNNEL, "no tunel = eco")
	check_eq(VoicePlayer.place_for(500.0, 70.0, 0.0, true), VoicePlayer.Place.CLEAN, "a propria voz e limpa")
	check(s.trucks.size() == 2, "sim de apoio")


func test_wheel_slots_and_touch_button() -> void:
	check_eq(VoiceWheel.slot_at(Vector2(0, -30)), 0, "cima = provocar")
	check_eq(VoiceWheel.slot_at(Vector2(30, 2)), 1, "direita = educado")
	check_eq(VoiceWheel.slot_at(Vector2(-30, 0)), 2, "esquerda = agradecer")
	check_eq(VoiceWheel.slot_at(Vector2(3, 30)), 3, "baixo = xingar")
	check_eq(VoiceWheel.slot_at(Vector2(2, 2)), -1, "centro = cancela")
	for sc in [0.7, 1.0, 1.25, 1.5]:
		var b: Dictionary = TouchControls.button_layout(Vector2(600, 270), sc)
		var v: Dictionary = b["voice"]
		for name in b:
			if name == "voice":
				continue
			var o: Dictionary = b[name]
			var mul: float = TouchControls.HIT_MUL if name in ["horn", "look"] else 1.0      # vizinhos: nem a area de toque encosta
			var gap: float = (v["center"] as Vector2).distance_to(o["center"]) - (float(v["radius"]) + float(o["radius"])) * mul
			check(gap > 0.0, "botao VOZ nao encosta em %s (escala %.2f)" % [name, sc])
		check((v["center"] as Vector2).y - float(v["radius"]) > 0.0, "botao VOZ dentro da tela (escala %.2f)" % sc)


func test_docs_list_every_voice_and_line() -> void:
	var csv: String = FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../docs/audio_vozes.csv"))
	var rows: int = csv.strip_edges().split("\n").size() - 1
	var want: int = 0
	for vid in VoiceBank.voice_ids():
		want += VoiceBank.voice(vid).lines.size()
	check_eq(rows, want, "docs/audio_vozes.csv tem uma linha por voz e fala (rode tools_dev/gen_voice_docs_t276.gd)")
