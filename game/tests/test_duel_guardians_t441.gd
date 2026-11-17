extends TestCase
## T-441: guardiao do duelo por piloto e por chefe (arte nova em relevo); quem nao tem entrada usa Raijin/Fujin.


func test_every_boss_and_pilot_has_art_on_disk() -> void:
	for id in DuelGuardians.RIVAL:
		var g: Dictionary = DuelGuardians.rival(String(id))
		check(String(g["tex"]).begins_with(DuelGuardians.DIR), "chefe %s tem arte propria" % id)
		check(ResourceLoader.exists(String(g["tex"])), "arquivo existe: %s" % g["tex"])
	for id in DuelGuardians.PLAYER:
		var g2: Dictionary = DuelGuardians.player(String(id))
		check(String(g2["tex"]).begins_with(DuelGuardians.DIR), "piloto %s tem arte propria" % id)
		check(ResourceLoader.exists(String(g2["tex"])), "arquivo existe: %s" % g2["tex"])


func test_art_is_1024_by_1280_like_the_classic_pair() -> void:
	for id in DuelGuardians.RIVAL:
		var t: Texture2D = load(String(DuelGuardians.rival(String(id))["tex"])) as Texture2D
		check(t != null, "textura carrega: %s" % id)
		if t != null:
			check_eq(t.get_width(), 1024, "largura 1024: %s" % id)
			check_eq(t.get_height(), 1280, "altura 1280: %s" % id)


func test_unknown_ids_fall_back_to_raijin_and_fujin() -> void:
	var p: Array[Dictionary] = DuelGuardians.pair("", "rival_coast")
	check_eq(String(p[0]["tex"]), DuelGuardians.RAIJIN, "piloto nao escolhido = Raijin")
	check_eq(String(p[1]["tex"]), DuelGuardians.FUJIN, "rival comum = Fujin")
	check_eq(DuelGuardians.classic().size(), 2, "par classico tem os dois lados")


func test_stage_uses_the_pair_it_was_given() -> void:
	var st := DuelStage.new()
	st.guardians = DuelGuardians.pair("female_protagonist", "boss_oyabun")
	check_eq(String(st.guardians[0]["tex"]), DuelGuardians.DIR + "aiko_kitsune.png", "lado do jogador = kitsune da Aiko")
	check_eq(String(st.guardians[1]["tex"]), DuelGuardians.DIR + "boss7_masks.png", "lado do rival = mascaras do Oyabun")
	st.free()
