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
