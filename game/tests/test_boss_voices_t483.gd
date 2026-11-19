extends TestCase
## T-483: the 7 boss voices in the 12 Campaign stages. A simulated race per stage (tools_dev/boss_voice_sim_t483.gd:
## the real VoiceDirector, the stage's boss as a bot and the player, the race events forced by hand) checks that:
## - the start (short opening), the full opening, the boss's win and the boss's lose ALWAYS play a line of the right
##   situation with a file (40 seeds; before: 57-83% for the quiet bosses with chatty < 1);
## - overtaking, being overtaken, crashes and the provocation are raised and answered with a line that has a file;
## - win/lose are never cut by the "1 line every 8 s" rule, while the rule still holds for the other lines;
## - in a boss race the boss wins over a common rival (cuts his line at the finish); common rivals keep the old rules;
## - no boss voice reaches a common rival, a character that is not a boss, the player's list or the bots.

const Sim := preload("res://tools_dev/boss_voice_sim_t483.gd")
const BOSSES: Array[String] = ["daigo_tanaka", "reika_nakamura", "takeshi_mori", "ren_kurogane", "miyuki_kanzaki",
	"renji_kuroda", "daichi_shirogane"]


func _stages() -> Array[CampaignStageDef]:
	return CampaignDef.main().all_stages()


func test_every_stage_has_its_boss_voice_wired() -> void:
	check_eq(_stages().size(), 12, "12 fases")
	var seen: Dictionary = {}
	for st in _stages():
		var info: Dictionary = Sim.stage_info(st)
		var rv: RivalDef = info["rival"]
		check(rv != null and rv.boss, "%s: rival e chefe" % st.id)
		var c: CharacterDef = CharacterRegistry.find(String(st.stage_def().character_id))
		check(c != null and String(c.voice_id) == String(info["voice"]), "%s: voz do personagem == voz do rival (%s)" % [st.id, info["voice"]])
		var v: VoiceDef = VoiceBank.voice(String(info["voice"]))
		check(v != null and v.uso == "chefe" and VoiceReady.complete(v.id), "%s: voz de chefe completa" % st.id)
		seen[c.id if c != null else ""] = true
		var want: String = "final" if st.number >= 11 else ("rematch" if st.number >= 6 else "")
		check_eq(String(info["context"]), want, "%s: contexto da abertura" % st.id)
	for cid in BOSSES:
		check(seen.has(cid), "%s tem fase" % cid)


func test_must_moments_always_play_in_every_stage() -> void:
	for st in _stages():
		var op: Dictionary = Sim.opening(st)
		check_eq(float(op["rate"]), 1.0, "%s abertura cheia: fala de %s com arquivo (%s)" % [st.id, Sim.expected_situation(st, "entrada"), op["lines"]])
		for ev in ["entrada", "vitoria", "derrota"]:
			var r: Dictionary = Sim.rate(st, ev)
			check(bool(r["requested"]), "%s %s: gatilho pedido" % [st.id, ev])
			check_eq(float(r["rate"]), 1.0, "%s %s: o chefe fala SEMPRE (%d%%, %s)" % [st.id, ev, int(float(r["rate"]) * 100.0), r["lines"]])
			check((r["bad"] as Array).is_empty(), "%s %s: nenhuma fala errada ou sem arquivo %s" % [st.id, ev, r["bad"]])


func test_race_triggers_are_raised_and_answered() -> void:
	for st in _stages():
		for ev in ["provocacao", "ultrapassar", "ser_ultrapassado", "batida", "batida_transito"]:
			var r: Dictionary = Sim.rate(st, ev)
			check(bool(r["requested"]), "%s %s: a corrida pede a fala (%s)" % [st.id, ev, Sim.TRIGGER_OF[ev]])
			check(float(r["rate"]) > 0.0, "%s %s: o chefe responde (%d%%)" % [st.id, ev, int(float(r["rate"]) * 100.0)])
			check((r["bad"] as Array).is_empty(), "%s %s: fala da situacao certa com arquivo %s" % [st.id, ev, r["bad"]])
		var mild: Dictionary = Sim.rate(st, "provocacao", false)
		check(float(mild["rate"]) > 0.0, "%s: com Falas fortes desligada o chefe ainda revida" % st.id)
		for lid in mild["lines"]:
			check(not VoiceBank.line_of(String(Sim.stage_info(st)["voice"]), String(lid)).strong, "%s: revide leve (%s)" % [st.id, lid])


func test_win_and_lose_are_never_cut_by_the_8s_rule() -> void:
	for st in _stages():
		for ev in ["vitoria", "derrota"]:
			for gap in [0.5, 2.0, 5.0]:
				var a: Dictionary = Sim.after_recent_line(st, ev, gap)
				check(int(a["first"]) >= 1, "%s: o chefe falou antes" % st.id)
				check(String(a["said"]) != "", "%s %s %.1f s depois de outra fala: nao cortada" % [st.id, ev, gap])
				check(float(a["at"]) >= 0.0 and float(a["at"]) <= 0.05, "%s %s: na hora (%.2f s)" % [st.id, ev, float(a["at"])])


func test_8s_rule_still_holds_for_the_other_lines() -> void:
	for st in _stages():
		check_eq(Sim.non_must_after_recent_line(st, 2.0), "", "%s: ser ultrapassado 2 s depois de outra fala = calado (8 s)" % st.id)
		check(Sim.non_must_after_recent_line(st, 9.0) != "", "%s: 9 s depois fala de novo" % st.id)


func test_boss_wins_over_a_common_rival() -> void:
	for st in _stages():
		for ev in ["vitoria", "derrota"]:
			var b: Dictionary = Sim.boss_over_common(st, ev)
			check(bool(b["common_said"]), "%s: o rival comum estava falando" % st.id)
			check(String(b["boss_line"]) != "" and float(b["at"]) <= 0.05, "%s %s: o chefe corta o rival comum (%s)" % [st.id, ev, b])
	# same tick: both lose at the player's finish -> the boss talks
	var st0: CampaignStageDef = _stages()[0]
	var voices: Array[String] = [VoiceBank.PLAYER_DEFAULT, String(Sim.stage_info(st0)["voice"]), "anego_f30"]
	var s: RaceSim = Sim.make_sim(1)
	var d: VoiceDirector = Sim.make_director(voices, 3, "", true)
	d.step(s, [])
	s.time = Sim.T_EVENT
	var out: Array[Dictionary] = d.step(s, Sim.events_for("derrota", s))
	check(out.size() == 1 and int(out[0]["truck"]) == 1, "mesmo instante: o chefe fala primeiro (%s)" % [out])


func test_boss_far_ahead_still_says_his_win() -> void:
	var st: CampaignStageDef = _stages()[11]
	var voices: Array[String] = [VoiceBank.PLAYER_DEFAULT, String(Sim.stage_info(st)["voice"])]
	var s: RaceSim = Sim.make_sim()
	var d: VoiceDirector = Sim.make_director(voices, 4, "final", true)
	d.step(s, [])
	s.time = Sim.T_EVENT
	s.trucks[1].z = s.trucks[0].z + 1200.0
	var out: Array[Dictionary] = d.step(s, Sim.events_for("vitoria", s))
	check(out.size() == 1 and String(out[0]["trigger"]) == "win", "chefe 1200 m na frente: a vitoria sai no radio (%s)" % [out])


func test_common_rivals_keep_the_old_rules() -> void:
	var voices: Array[String] = [VoiceBank.PLAYER_DEFAULT, "anego_f30"]
	var s: RaceSim = Sim.make_sim()
	var d: VoiceDirector = Sim.make_director(voices, 1, "", true)
	d.step(s, [])
	s.time = Sim.T_EVENT
	d.inject(1, "provoked", 0)
	check_eq(d.step(s, []).size(), 1, "rival comum falou")
	Sim.run_for(d, s, 2.0)
	var said: Array[Dictionary] = d.step(s, Sim.events_for("derrota", s))
	said.append_array(Sim.run_for(d, s, Sim.END_WINDOW_S))
	check(said.is_empty(), "rival comum: a regra de 8 s continua valendo na chegada (%s)" % [said])


func test_player_button_does_not_cut_the_boss_finish_line() -> void:
	var st: CampaignStageDef = _stages()[0]
	var voices: Array[String] = [VoiceBank.PLAYER_DEFAULT, String(Sim.stage_info(st)["voice"])]
	var s: RaceSim = Sim.make_sim()
	var d: VoiceDirector = Sim.make_director(voices, 2, "", true)
	d.step(s, [])
	s.time = Sim.T_EVENT
	var first: Array[Dictionary] = d.step(s, Sim.events_for("derrota", s))
	check(first.size() == 1 and String(first[0]["trigger"]) == "lose", "o chefe disse a derrota")
	s.time += 0.2
	d.request_player(0, "tap", s.time)
	var cut: Array[Dictionary] = d.step(s, [])
	check(cut.is_empty(), "o botao VOZ nao corta a fala de derrota do chefe (%s)" % [cut])


func test_no_boss_voice_outside_the_bosses() -> void:
	for rv in RivalCatalog.all():
		var v: VoiceDef = VoiceBank.voice(String(rv.voice))
		if v != null and v.uso == "chefe":
			check(rv.boss, "%s: voz de chefe so em chefe" % rv.id)
	for cid in CharacterRegistry.ids():
		var c: CharacterDef = CharacterRegistry.find(cid)
		var v2: VoiceDef = VoiceBank.voice(String(c.voice_id))
		if v2 != null and v2.uso == "chefe":
			check_eq(String(c.role), "boss", "%s: voz de chefe so em chefe" % cid)
	for vid in VoiceBank.ids_of("chefe"):
		check(not VoiceReady.ids().has(vid), "%s fora da lista do jogador e dos bots" % vid)
		check(not VoiceReady.selectable(vid), "%s nao pode ser escolhida pelo jogador" % vid)
	for sd in 200:
		for i in 6:
			check_eq(VoiceBank.voice(VoiceBank.bot_voice(sd, i)).uso, "jogador", "bot nunca com voz de chefe")


func test_boss_voice_files_are_clean() -> void:
	for vid in VoiceBank.ids_of("chefe"):
		var v: VoiceDef = VoiceBank.voice(vid)
		check_eq(v.status, "pronta", "%s: status pronta (audio no jogo desde a T-422)" % vid)
		var seen: Dictionary = {}
		for ln in FileAccess.get_file_as_string("res://data/voices/%s/voz.tres" % vid).split("\n"):
			if ln.contains(" = ") and not ln.begins_with("\"") and not ln.begins_with("["):
				var key: String = ln.get_slice(" = ", 0)
				check(not seen.has(key), "%s voz.tres: campo %s repetido" % [vid, key])
				seen[key] = true
		var ids: Array[String] = VoiceBank.own_ids(vid)
		for f in DirAccess.get_files_at(VoiceBank.AUDIO_DIR + vid):
			if not f.ends_with(".import"):
				check(f.get_basename().trim_prefix(vid + "_") in ids, "%s: arquivo %s ligado a uma fala" % [vid, f])
