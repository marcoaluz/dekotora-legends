extends TestCase
## T-280: the director holds the channel for the REAL length of each generated audio file (VoiceDef.audio_durations,
## written by `python tools/gen_voices.py --durations`), so a long take never runs under the next line.


## Every generated .ogg has its real length in the data, and it matches the file Godot plays (rerun --durations
## after generating or regenerating a line).
func test_audio_durations_match_the_files() -> void:
	var files: int = 0
	for vid in VoiceBank.voice_ids():
		var v: VoiceDef = VoiceBank.voice(vid)
		for lid in v.lines:
			var path: String = VoiceBank.audio_path(vid, lid)
			if path == "":
				check(not v.audio_durations.has(lid), "%s_%s: duracao gravada sem arquivo (rode --durations)" % [vid, lid])
				continue
			files += 1
			check(v.audio_durations.has(lid), "%s_%s: falta a duracao real (rode tools/gen_voices.py --durations)" % [vid, lid])
			var s: AudioStream = load(path) as AudioStream
			check(s != null, "%s_%s: audio carrega" % [vid, lid])
			if s != null and v.audio_durations.has(lid):
				check_near(float(v.audio_durations[lid]), s.get_length(), 0.05, "%s_%s: duracao gravada = arquivo" % [vid, lid])
	check(files >= 72, "leva 1 inteira medida (%d arquivos)" % files)


## The channel time is max(target, real): the long takes (above 2.5 s) keep it for their whole length.
func test_duration_is_the_longer_of_target_and_real() -> void:
	var long_lines: int = 0
	for vid in VoiceBank.voice_ids():
		var v: VoiceDef = VoiceBank.voice(vid)
		for lid in v.lines:
			var target: float = float(VoiceBank.text(vid, lid)["duration"])
			var real: float = float(v.audio_durations.get(lid, 0.0))
			check_near(VoiceBank.duration(vid, lid), maxf(target, real), 1e-6, "%s_%s: canal = maior entre alvo e real" % [vid, lid])
			if real > 2.5:
				long_lines += 1
	check(long_lines >= 14, "as falas acima de 2,5 s estao nos dados (%d)" % long_lines)
	# T-295: the yankii's long laugh (16) is another person now (2.6 s); any line over 3 s holds the channel that long
	var longest: float = 0.0
	for vid in VoiceBank.voice_ids():
		for lid in VoiceBank.voice(vid).audio_durations:
			longest = maxf(longest, VoiceBank.duration(vid, String(lid)))
	check(longest > 3.0, "a fala mais longa (%.2f s) segura o canal mais de 3 s" % longest)
	check_near(VoiceBank.duration("kozo_f18", "29"), float(VoiceBank.text("kozo_f18", "29")["duration"]), 1e-6, "voz sem audio usa o alvo")


## In a race the next line only starts after the real end of the previous one (+ gap).
func test_director_waits_for_the_real_end_of_long_lines() -> void:
	var s := RaceSim.new(Track.make_test_track(), -1, 42)
	for i in 2:
		var g: Vector2 = StartGrid.slot(i, 2)
		s.add_truck(g.x, g.y)
		s.trucks[i].is_bot = i > 0
	var d := VoiceDirector.new()
	var voices: Array[String] = ["yankii_m35", "yankii_m35"]
	d.setup(voices, 5, true, false)
	d.rules = d.rules.duplicate() as VoiceRules  # the loaded .tres is cached and shared: do not change it for others
	d.rules.rival_cooldown = 0.0                 # only the channel holds the bot back
	d.rules.state_cooldown = 0.0
	var evs: Array[Dictionary] = []
	for tick in 30 * 60:
		s.step()
		if tick % 3 == 0:
			d.inject(1, ["boost", "crash_given", "overtake", "lead_comfortable"][(tick / 3) % 4], 0)
		for e in d.step(s, s.drain_events()):
			e["t"] = s.time
			evs.append(e)
	check(evs.size() >= 10, "o rival falou (%d)" % evs.size())
	var long_seen: int = 0
	for i in evs.size():
		var e: Dictionary = evs[i]
		var real: float = float(VoiceBank.voice("yankii_m35").audio_durations.get(String(e["line"]), 0.0))
		check(float(e["dur"]) + 1e-6 >= real, "fala %s: evento com a duracao real" % e["line"])
		if real > 2.5:
			long_seen += 1
		if i > 0:
			var p: Dictionary = evs[i - 1]
			check(float(e["t"]) + 1e-4 >= float(p["t"]) + float(p["dur"]) + d.rules.gap_s, "fala %d em cima da anterior" % i)
	check(long_seen >= 1, "passou ao menos uma fala longa (%d)" % long_seen)
