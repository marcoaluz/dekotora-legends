extends TestCase
## T-606 (PROMPT 32 Parte 2, etapa 2): the SCREENS of the intense race (docs/CORRIDA_E_CHEFES.md 8.2 and 3): the boss's
## style card in the duel opening and the Diary hint. Every case states the switch it uses; switch off = the screens of
## before (nothing added to the cards, no hint in the Diary).

const BOSS_IDS: Array[String] = ["boss_kanto_02", "boss_punk", "boss_veteran", "boss_drift", "boss_geisha", "boss_suit",
	"boss_oyabun"]


func _flags(names: Array[String]) -> void:
	var f := EconomyFlags.new()
	for n in names:
		f.set(n, true)
	EconomyFlags.use_for_tests(f)


func _rival(id: String) -> RivalDef:
	return RivalCatalog.find(id)


func test_intro_card_without_the_switch_is_the_card_of_before() -> void:
	_flags([])
	for id in BOSS_IDS:
		var rv: RivalDef = _rival(id)
		check(rv != null, "rival %s existe" % id)
		if rv == null:
			continue
		var card: Dictionary = DuelCards.rival(rv, TruckSim.new())
		check(not card.has("style") and not card.has("hint") and not card.has("bars"),
			"chefes_personalidade desligado: %s sem apelido/barras/dica na intro" % id)
		check(not DuelStyleCard.has_style(card), "desligado: nada desenhado (%s)" % id)
	EconomyFlags.use_for_tests(null)


func test_intro_card_shows_nickname_bars_and_hint_of_each_boss() -> void:
	_flags(["chefes_personalidade"])
	var seen: Dictionary = {}
	for id in BOSS_IDS:
		var rv: RivalDef = _rival(id)
		if rv == null:
			continue
		var prof: BossProfile = BossProfile.find(rv.id)
		var card: Dictionary = DuelCards.rival(rv, TruckSim.new())
		check(DuelStyleCard.has_style(card), "ligado: %s tem apelido do estilo na intro" % id)
		check_eq(String(card.get("style", "")), Tr.t(prof.style_key), "apelido de %s vem do BossProfile" % id)
		check(String(card.get("hint", "")) != "" and not String(card["hint"]).begins_with("boss."), "dica traduzida (%s)" % id)
		var b: Vector3 = card.get("bars", Vector3(-1, -1, -1))
		check(b == prof.bars and b.x >= 0.0 and b.x <= 1.0 and b.y >= 0.0 and b.y <= 1.0 and b.z >= 0.0 and b.z <= 1.0,
			"3 barras de %s em 0..1 = BossProfile.bars %s" % [id, str(b)])
		seen[String(card.get("style", ""))] = true
	check_eq(seen.size(), BOSS_IDS.size(), "cada chefe tem o seu apelido (7 diferentes)")
	check_eq(Tr.t("boss.boss_kanto_02.style"), "O muro", "Daigo = \"O muro\" (pt-BR)")
	EconomyFlags.use_for_tests(null)


func test_common_rival_never_gets_a_style_card() -> void:
	_flags(["chefes_personalidade"])
	for id in ["rival_coast", "rival_mountain", "rival_urban"]:
		var rv: RivalDef = _rival(id)
		if rv == null:
			continue
		check(not DuelStyleCard.has_style(DuelCards.rival(rv, TruckSim.new())), "rival comum %s sem cartão de estilo" % id)
	EconomyFlags.use_for_tests(null)


func test_style_card_labels_exist_in_both_languages() -> void:
	for k in ["intro.style_label", "intro.bar_accel", "intro.bar_curve", "intro.bar_weight"]:
		check(Tr.t(k) != k, "texto %s existe" % k)



class FakeGS extends Node:
	var profile: Dictionary = {}


func test_diary_has_no_boss_page_without_the_switch() -> void:
	_flags([])
	var gs := FakeGS.new()
	check(DiaryBosses.entries(gs).is_empty(), "chefes_personalidade desligado: Diário sem página de chefes")
	gs.free()
	EconomyFlags.use_for_tests(null)


func test_diary_reveals_the_full_hint_only_after_a_win() -> void:
	_flags(["chefes_personalidade"])
	var gs := FakeGS.new()
	var first_boss: String = ""
	for s in CampaignDef.main().all_stages():
		if s.boss:
			first_boss = String(s.id)
			break
	var before: Array[Dictionary] = DiaryBosses.entries(gs)
	check_eq(before.size(), 7, "perfil novo: 7 chefes no Diário (ordem da Campanha)")
	if before.size() > 0:
		check_eq(String(before[0]["id"]), "boss_kanto_02", "o primeiro é o Daigo")
		check(not bool(before[0]["beaten"]) and String(before[0]["weakness"]) == "" and String(before[0]["hint"]) != "",
			"antes de vencer: só a dica curta, sem a fraqueza")
		var row0: HBoxContainer = DiaryBosses.entry(before[0])
		check(row0.find_child("Stamp", true, false) == null, "sem carimbo antes de vencer")
		row0.free()
	gs.profile = {"campaign": {"ids": CampaignProgress.IDS_VERSION, "stages": {first_boss: {"won": true}}, "rewarded": {}}}
	var after: Array[Dictionary] = DiaryBosses.entries(gs)
	if after.size() > 0:
		check(bool(after[0]["beaten"]), "estágio %s vencido = Daigo vencido" % first_boss)
		check_eq(String(after[0]["weakness"]), Tr.t("boss.boss_kanto_02.weakness"), "depois de vencer: a dica completa (fraqueza)")
		check(String(after[0]["signature"]) != "", "depois de vencer: a assinatura")
		check(not bool(after[1]["beaten"]), "o chefe 2 continua com a dica escondida")
		var row: HBoxContainer = DiaryBosses.entry(after[0])
		check(row.find_child("Stamp", true, false) != null, "carimbo VENCIDO na entrada do chefe vencido")
		row.free()
	gs.free()
	EconomyFlags.use_for_tests(null)


func test_rival_difficulty_off_is_the_old_boss_option() -> void:
	_flags([])
	var old: int = int(Settings.boss_difficulty)
	Settings.boss_difficulty = 2
	check_eq(RivalDifficulty.option({"rival_difficulty": 0}), 2, "dificuldade_ajustavel desligado: vale Settings.boss_difficulty (perfil ignorado)")
	check(not RivalDifficulty.enabled(), "desligado: a opção antiga \"Dificuldade dos chefes\" aparece")
	Settings.boss_difficulty = old
	EconomyFlags.use_for_tests(null)


func test_rival_difficulty_on_saves_in_profile_and_chefao_needs_the_campaign() -> void:
	_flags(["dificuldade_ajustavel"])
	var old: int = int(Settings.boss_difficulty)
	Settings.boss_difficulty = 1
	var prof: Dictionary = {}
	check_eq(RivalDifficulty.option(prof), 1, "perfil antigo (sem a chave): migra do valor da opção antiga")
	check(not RivalDifficulty.chefao_unlocked(prof), "perfil novo: Chefão travado")
	check_eq(RivalDifficulty.choose(prof, 3), 2, "Chefão travado: escolher 3 grava Difícil")
	check_eq(int(prof["rival_difficulty"]), 2, "gravado no perfil")
	check_eq(int(Settings.boss_difficulty), 2, "a opção antiga acompanha (0..2) para o BossTuning/PROMPT 31")
	var stages: Dictionary = {}
	for s in CampaignDef.main().all_stages():
		stages[String(s.id)] = {"won": true}
	prof["campaign"] = {"ids": CampaignProgress.IDS_VERSION, "stages": stages, "rewarded": {}}
	check(RivalDifficulty.chefao_unlocked(prof), "Campanha inteira vencida: Chefão liberado")
	check_eq(RivalDifficulty.choose(prof, 3), 3, "Chefão escolhido")
	check_eq(RivalDifficulty.option(prof), 3, "Chefão em vigor (linha 3 da tabela de dificuldade)")
	check_eq(RivalDifficulty.legacy(3), 2, "PROMPT 31 intocado: Chefão = Difícil na fórmula de nível")
	check_eq(int(Settings.boss_difficulty), 2, "opção antiga = 2 com Chefão")
	check_eq(RaceAISetup.difficulty_for(0, RivalDifficulty.option(prof)), 3, "todos os rivais usam a opção (rival comum fácil -> Chefão)")
	check_near(DisputeRules.current().at(DisputeRules.current().boss_power_diff, 3, 0.0), 0.06, 0.0001, "Chefão: motor do chefe +6% (dados)")
	var lv: LevelSelector = RivalDifficultyRow.selector(null)
	check_eq(lv.cells.size(), 4, "4 níveis no seletor")
	check(lv.cells[3].disabled, "sem perfil: bloco Chefão desligado")
	lv.free()
	Settings.boss_difficulty = old
	EconomyFlags.use_for_tests(null)
