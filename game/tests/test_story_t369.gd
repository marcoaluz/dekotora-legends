extends TestCase
## T-369: a Campanha de 7 chefes (T-380: 12 fases) com historia: protagonista escolhido (Kaito ou Aiko), o rosto dele(a) nas falas, o
## escolhedor, a reacao do chefe ao fim da corrida (bravo e depois serio / debocha) na tela de resultado, textos em pt-BR e en
## sem escrita japonesa e os rostos de todos os chefes.

const IN_TREE := true
const BOSSES: Array[String] = ["boss_kanto_02", "boss_punk", "boss_veteran", "boss_drift", "boss_geisha", "boss_suit", "boss_oyabun"]


func _root() -> Node:
	return Engine.get_main_loop().root


func _gs() -> Node:
	var gs: Node = _root().get_node("GameState")
	gs.new_profile()
	return gs


func _stages() -> Array[CampaignStageDef]:
	return CampaignDef.main().all_stages()


func _json(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path)) as Dictionary


func test_protagonist_is_saved_in_the_profile() -> void:
	var gs: Node = _gs()
	check_eq(gs.protagonist(), "", "perfil novo: ainda nao escolheu")
	gs.set_protagonist("nao_existe")
	check_eq(gs.protagonist(), "", "id invalido e ignorado")
	gs.set_protagonist("female_protagonist")
	check_eq(gs.protagonist(), "female_protagonist", "escolheu a Aiko")
	check_eq(String(gs.profile["protagonist"]), "female_protagonist", "fica no perfil")
	gs.profile["protagonist"] = "lixo"
	check_eq(gs.protagonist(), "", "valor estragado no save = nao escolheu")
	gs.new_profile()


func test_dialogue_shows_the_chosen_protagonist() -> void:
	var gs: Node = _gs()
	gs.set_protagonist("male_protagonist")
	var s: CampaignStageDef = _stages()[0]
	var d := DialogueBox.make(s.rival(), s.intro)
	d.quiet = true
	_root().add_child(d)
	d.advance()
	d.advance()                                        # linha 2 = o jogador falando
	check_eq(d.index, 1, "falando o jogador")
	check_eq(d._name.text, Tr.t("character.male_protagonist.name"), "o nome dele (Kaito), nao VOCE")
	check(d._pic.texture != null and d._pic.texture.resource_path.ends_with("male_protagonist_talk.png"), "rosto falando do protagonista")
	check(not d._pic.flip_h, "retrato nao espelhado")
	d.finish()
	# fala de vitoria do jogador: rosto "win"
	var d2 := DialogueBox.make(_stages().back().rival(), _stages().back().outro_win)
	d2.quiet = true
	_root().add_child(d2)
	for i in 3:
		d2.advance()
		d2.advance()
	check(d2.current_expression() == "win" or d2.index >= 2, "chegou a fala do jogador")
	d2.finish()
	gs.set_protagonist("female_protagonist")
	var d3 := DialogueBox.make(s.rival(), s.intro)
	d3.quiet = true
	_root().add_child(d3)
	d3.advance()
	d3.advance()
	check(d3._pic.texture.resource_path.ends_with("female_protagonist_talk.png"), "com a Aiko o rosto muda")
	check_eq(d3._name.text, Tr.t("character.female_protagonist.name"), "nome da Aiko")
	d3.finish()
	gs.new_profile()


func test_dialogue_without_protagonist_keeps_the_drawn_driver() -> void:
	_gs()
	var s: CampaignStageDef = _stages()[0]
	var d := DialogueBox.make(s.rival(), s.intro)
	d.quiet = true
	_root().add_child(d)
	d.advance()
	d.advance()
	check_eq(d._name.text, Tr.t("dialog.you"), "sem escolha: VOCE")
	check(d._pic.texture.resource_path.contains("driver_base"), "sem escolha: piloto desenhado")
	d.finish()


func test_picker_chooses_and_goes_away() -> void:
	var p: ProtagonistPicker = ProtagonistPicker.make()
	_root().add_child(p)
	var got: Array[String] = []
	p.chosen.connect(func(id: String) -> void: got.append(id))
	check_eq(p.buttons.size(), 2, "dois cartoes")
	p.pick("lixo")
	check(got.is_empty(), "id invalido nao escolhe")
	p.pick("female_protagonist")
	check_eq(got, ["female_protagonist"], "emitiu o escolhido")
	p.pick("male_protagonist")
	check_eq(got.size(), 1, "so escolhe uma vez")


func test_briefing_asks_once_and_shows_the_current_boss() -> void:
	var gs: Node = _gs()
	var b := CampaignBriefing.new()
	b.build(gs)                                        # nao quieto: pergunta o protagonista
	_root().add_child(b)
	b._ask_protagonist()
	var found: Array[Node] = _root().find_children("ProtagonistPicker", "", true, false)
	check(not found.is_empty(), "primeira vez: escolhe o piloto")
	check(Dialogos.atual() != null and Dialogos.atual().name == "ProtagonistDialog", "T-466: dentro de um DialogoDekotora")
	Dialogos.fechar_todos()
	gs.set_protagonist("male_protagonist")
	b._ask_protagonist()
	await_idle()
	check(String(b.rival.id) == "boss_kanto_02" and b.boss == b.rival, "a placa mostra o chefe ATUAL (o 1o)")
	b.queue_free()
	# tudo vencido: revanche com o ULTIMO chefe
	var gs2: Node = _gs()
	for s in _stages():
		CampaignProgress.record(gs2.profile, s, {"outcome": "win", "position": 1, "time": 150.0})
	var b2 := CampaignBriefing.new()
	b2.quiet = true
	b2.build(gs2)
	check(b2.all_done and String(b2.stage.rival_id) == "boss_oyabun", "campanha completa: revanche com o Oyabun")
	b2.free()
	gs2.new_profile()


func await_idle() -> void:
	pass


func test_reaction_box_angry_then_serious() -> void:
	var s: CampaignStageDef = _stages()[1]
	var box: ReactionBox = ReactionBox.make(s.rival(), s.reaction_win)
	box.quiet = true
	_root().add_child(box)
	check(not box.visible, "escondida ate comecar")
	var ended: Array = [0]
	box.finished.connect(func() -> void: ended[0] += 1)
	box.start()
	check(box.visible and box.busy(), "comecou")
	check_eq(box.current_expression(), "angry", "primeiro: bravo")
	check(box._pic.texture.resource_path.ends_with("boss_punk_goth_angry.png"), "rosto bravo da Reika Nakamura")
	box._process(30.0)
	check_eq(box.current_expression(), "confident", "depois: serio")
	check(box._pic.texture.resource_path.ends_with("boss_punk_goth.png"), "rosto serio (calmo)")
	box._process(60.0)
	check(not box.busy() and not box.visible and ended[0] == 1, "terminou uma vez")
	check_eq(box.shown_exprs, ["angry", "confident"], "bravo e depois serio")
	box.free()
	# perdeu: debocha
	var lose: ReactionBox = ReactionBox.make(s.rival(), s.reaction_lose)
	lose.quiet = true
	_root().add_child(lose)
	lose.start()
	check(lose._pic.texture.resource_path.ends_with("boss_punk_goth_win.png"), "perdeu: o chefe com o rosto de quem ganhou")
	lose.free()


func test_result_screen_adds_the_boss_reaction() -> void:
	var gs: Node = _gs()
	var res: Dictionary = ResultScreen.demo_result("result")
	var rs := ResultScreen.new()
	rs.quiet = true
	_root().add_child(rs)
	rs.show_result(res)
	check(rs.reaction == null, "sem etapa: sem reacao (frete, corrida rapida)")
	var st: CampaignStageDef = _stages()[2]
	rs.add_reaction(st, true, 0.0)
	check(rs.reaction != null and rs.reaction.rival.id == st.rival().id, "o chefe da etapa reage")
	check_eq(rs.reaction.lines.size(), st.reaction_win.size(), "falas de quem ganhou")
	var rs2 := ResultScreen.new()
	rs2.quiet = true
	_root().add_child(rs2)
	rs2.show_result(res)
	rs2.add_reaction(st, false, 0.0)
	check_eq(rs2.reaction.lines.size(), st.reaction_lose.size(), "falas de quem perdeu")
	rs.queue_free()
	rs2.queue_free()
	gs.new_profile()


func test_every_boss_has_faces_and_texts() -> void:
	var pt: Dictionary = _json("res://data/i18n/pt-BR.json")
	var en: Dictionary = _json("res://data/i18n/en.json")
	for id in BOSSES:
		var rv: RivalDef = RivalCatalog.find(id)
		check(rv != null and rv.boss, id + ": existe e e chefe")
		if rv == null:
			continue
		check(rv.figure != "", id + ": tem retrato")
		for ex in ["angry", "confident", "taunt", "talk", "win", "lose"]:
			var p: String = RivalFigure.expression_path(rv.figure, ex)
			check(p != "" and ResourceLoader.exists(p), "%s: rosto %s" % [id, ex])
		# T-511: the name key follows the id (RivalDef.shown_name); the other texts are the keys the rival points to
		# (a renamed/copied rival, e.g. boss_kanto_02, keeps the texts of boss_kanto)
		for key in ["rival.%s.name" % id, rv.title_key, rv.truck_key, rv.taunt_key, rv.refuse_key]:
			check(key != "" and pt.has(key) and en.has(key), "%s: texto %s" % [id, key])
	for s in _stages():
		for lines in [s.intro, s.outro_win, s.outro_lose, s.reaction_win, s.reaction_lose]:
			for ln in lines:
				var key: String = String(ln["key"])
				check(pt.has(key) and en.has(key), "pt e en: " + key)
				for d in [pt, en]:
					for c in String(d.get(key, "")):
						check(c.unicode_at(0) < 0x3000, "sem escrita japonesa em " + key)
				if String(ln["who"]) == "player":
					for pr in CharacterPortrait.PROTAGONISTS:
						var p: String = CharacterPortrait.expression_path(pr, String(ln["expr"]))
						check(p != "" and ResourceLoader.exists(p), "%s: rosto %s do %s" % [key, String(ln["expr"]), pr])
	for pr in CharacterPortrait.PROTAGONISTS:
		for k in ["name", "desc"]:
			check(pt.has("character.%s.%s" % [pr, k]) and en.has("character.%s.%s" % [pr, k]), "texto do protagonista " + pr)


func test_story_mentions_oyassan_and_ends_with_the_oyabun() -> void:
	var st: Array[CampaignStageDef] = _stages()
	var pt: Dictionary = _json("res://data/i18n/pt-BR.json")
	var all: String = ""
	for s in st:
		for ln in s.intro + s.outro_win:
			all += String(pt.get(String(ln["key"]), "")) + " "
	check(all.contains("Oyassan"), "a historia fala do Oyassan (o mecanico da garagem)")
	check(all.contains("Dinastia"), "a historia fala da Dinastia")
	check_eq(String(st.back().rival_id), "boss_oyabun", "o ultimo e o Oyabun (Yakuza)")
	var last_win: Array[Dictionary] = st.back().outro_win
	check(String(pt.get(String(last_win.back()["key"]), "")) != "", "a ultima fala do final existe")


## Cada uma das 12 fases (T-380) monta a corrida de verdade: rota, hora, rival chefe com o proprio caminhao e a voz dele.
func test_every_stage_builds_its_race() -> void:
	var gs: Node = _root().get_node("GameState")
	for s in _stages():
		gs.new_profile()
		gs.rival_test = {}
		gs.pending_contract = {}
		gs.pending_route = s.route()
		gs.pending_stage = s
		gs.pending_climate = ""
		var race: Node = (load("res://scenes/race/race3d.tscn") as PackedScene).instantiate()
		_root().add_child(race)
		check_eq(String(race.route.id), String(s.route_id), "%s: rota" % s.id)
		check_eq(String(race.tod.id), String(s.time_id()), "%s: hora" % s.id)
		var rv: RivalDef = race._route_rival()
		check(rv != null and String(rv.id) == String(s.rival_id) and rv.boss, "%s: o rival e o chefe" % s.id)
		check(race.sim != null and race.sim.trucks.size() >= 2, "%s: caminhoes na pista" % s.id)
		race.free()
	gs.pending_stage = null
	gs.pending_route = null
	gs.new_profile()
