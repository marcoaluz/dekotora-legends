extends TestCase
## T-606 (PROMPT 32 Parte 2, etapa 2): the COMPORTAMENTO part of the rival editor (docs/CORRIDA_E_CHEFES.md 10):
## adjustments over the base profile (RivalDef.behavior_tweaks), what the brain receives, the ▶ Testar run (60 s of a real
## bot race, seed 7001, deterministic) and the view itself. No switch involved: the editor is a tool; the race only reads
## the profile with ritmo_disputa on (tests of T-604).


func test_no_tweak_is_the_profile_itself() -> void:
	var b: RivalBehavior = RivalBehavior.find(&"frio")
	check(RivalBehavior.with_tweaks(b, {}) == b, "sem ajuste: o MESMO objeto (corrida igual à de antes)")
	var rv := RivalDef.new()
	rv.behavior = &"frio"
	check(RaceAISetup.behavior_for(rv, 1) == b, "rival sem ajuste recebe o perfil frio como está")


func test_tweaks_override_only_their_fields() -> void:
	var b: RivalBehavior = RivalBehavior.find(&"estradeiro")
	var t: RivalBehavior = RivalBehavior.with_tweaks(b, {"aggression": 0.9, "risk": 0.07, "can_block": true,
		"temperament": "hot", "phase2_at": 0.6, "phase2_id": "esquentado", "nao_existe": 5})
	check(t != b, "com ajuste: uma cópia")
	check_near(t.aggression, 0.9, 0.0001, "agressividade ajustada")
	check_near(t.risk, 0.07, 0.0001, "risco ajustado")
	check(t.can_block and t.temperament == &"hot", "bloquear e temperamento ajustados")
	check(t.phase2 != null and t.phase2.id == &"esquentado" and is_equal_approx(t.phase2_at, 0.6), "2ª fase: esquentado aos 60%")
	check_near(t.patience, b.patience, 0.0001, "campo não ajustado continua o do perfil")
	check_near(b.aggression, 0.5, 0.0001, "o perfil base (arquivo) não muda")


func test_boss_tweaks_go_over_his_boss_profile() -> void:
	var prof: BossProfile = BossProfile.find(&"boss_kanto_02")
	var rv: RivalDef = RivalCatalog.find("boss_kanto_02")
	check(rv.behavior_tweaks.is_empty(), "Daigo sem ajustes nos dados")
	check(RaceAISetup.boss_behavior(prof, 1, rv) == prof.behavior(1), "sem ajuste: o perfil do chefe como está")
	var copy: RivalDef = rv.duplicate() as RivalDef
	copy.behavior_tweaks = {"lane_defense": 0.2}
	check_near(RaceAISetup.boss_behavior(prof, 2, copy).lane_defense, 0.2, 0.0001, "ajuste vale também no nível 2")


func test_test_run_is_a_real_deterministic_60_s_race() -> void:
	var rv: RivalDef = RivalCatalog.find("boss_kanto_02")
	var a: Dictionary = RivalBehaviorTest.run(rv, "f01")
	var b: Dictionary = RivalBehaviorTest.run(rv, "f01")
	var gaps: PackedFloat32Array = a["gaps"]
	check(float(a["seconds"]) >= 59.9, "60 s simulados (f01, semente 7001): %.1f" % float(a["seconds"]))
	check(gaps.size() >= 119, "uma amostra de distância a cada 0,5 s (%d)" % gaps.size())
	check(a["gaps"] == b["gaps"] and str(a["events"]) == str(b["events"]), "mesma fase e semente = mesmo resultado")
	check(not (a["state_s"] as Dictionary).is_empty(), "segundos em cada estado do cérebro")
	var c: RivalDef = rv.duplicate() as RivalDef
	c.behavior_tweaks = {"lane_defense": 0.0, "aggression": 1.0, "risk": 0.08}
	var d: Dictionary = RivalBehaviorTest.run(c, "f01")
	check(d["gaps"] != a["gaps"] or str(d["counts"]) != str(a["counts"]), "ajuste (sem defesa de faixa) muda o que ele faz no teste")


func test_view_builds_and_shows_a_result() -> void:
	var box := VBoxContainer.new()
	var ed := Node.new()
	var rv: RivalDef = RivalCatalog.find("rival_coast")
	RivalBehaviorView.build(box, ed, rv)
	check(box.find_child("BehaviorGrid", true, false) != null, "grade de ajustes")
	check(box.find_child("TestBehavior", true, false) != null, "botão Testar")
	check(box.find_child("F_aggression", true, false) != null and box.find_child("F_phase2_id", true, false) != null,
		"campos de agressividade e da 2ª fase")
	var boss_box := VBoxContainer.new()
	RivalBehaviorView.build(boss_box, ed, RivalCatalog.find("boss_kanto_02"))
	check(boss_box.find_child("TruckBars", true, false) != null, "chefe: 3 barras do caminhão")
	var out := VBoxContainer.new()
	RivalBehaviorView.show_result(out, RivalBehaviorTest.run(RivalCatalog.find("rival_coast"), "f01", 20.0))
	check(out.find_child("TestChart", true, false) != null and out.find_child("TestEvents", true, false) != null,
		"resultado: gráfico + eventos")
	box.free()
	boss_box.free()
	out.free()
	ed.free()
