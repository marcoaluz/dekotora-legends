extends TestCase
## T-314: o editor de rivais de verdade (cenas scenes/creator/): lista com 20 espacos e semaforo, ficha, novo /
## excluir / desfazer, busca, copiar nivel; a garagem edita o nivel num perfil-sandbox (o perfil do jogador nunca muda e
## volta igual); o teste rapido e a corrida normal (nivel pelo encontro, contador no save, teste sem mexer no perfil).

const IN_TREE := true
const TMP := "user://test_rival_editor_t314/"


func _root_copy() -> void:
	RivalCatalog.root = RivalCatalog.DIR
	var dicts: Array = []
	for id in RivalCatalog.ids():
		dicts.append(RivalJson.to_dict(id))
	_wipe(TMP)
	RivalCatalog.root = TMP
	for d in dicts:
		RivalJson.write(d)
	RivalStore.clear_history()
	RivalSession.search = ""
	RivalSession.sort_mode = "slot"
	RivalSession.spaces = RivalCatalog.START_SPACES
	RivalStore.backup_root = TMP + "backups/"


func _done() -> void:
	RivalCatalog.root = RivalCatalog.DIR
	RivalStore.clear_history()
	RivalStore.backup_root = "user://backups/"
	RivalSession.current_id = ""
	RivalSession.current_level = 1
	_wipe(TMP)


func _wipe(dir: String) -> void:
	if not DirAccess.dir_exists_absolute(dir):
		return
	for sub in DirAccess.get_directories_at(dir):
		_wipe(dir + sub + "/")
	for f in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir + f)
	DirAccess.remove_absolute(dir)


func _rows(ed: Node) -> Array:
	return ed.find_children("Row_*", "Button", true, false)


func _press(ed: Node, node_name: String) -> void:
	var b: Button = ed.find_child(node_name, true, false) as Button
	check(b != null, "botao %s existe" % node_name)
	if b != null:
		b.pressed.emit()


func test_list_sheet_and_actions() -> void:
	_root_copy()
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	RivalSession.current_id = "boss_kanto_02"
	var ed: Node = (load(CreatorGate.EDITOR_SCENE) as PackedScene).instantiate()
	tree.root.add_child(ed)
	var n0: int = RivalCatalog.ids().size()                  # T-369: os chefes novos entraram na lista (nao conte "4" fixo)
	check_eq(_rows(ed).size(), n0, "todos os rivais na lista")
	check_eq(ed.find_children("Free_*", "", true, false).size(), maxi(RivalCatalog.START_SPACES, n0) - n0, "comeca com 20 espacos (ou mais)")
	var boss_row: Node = ed.find_child("Row_boss_kanto_02", true, false)
	var coast_row: Node = ed.find_child("Row_rival_coast", true, false)
	check(String(boss_row.find_child("Dot1", true, false).get_meta("status")) in ["ready", "incomplete", "empty"], "semaforo do nivel 1 do chefe (T-511: o Marco monta o chefe 1 no Criador)")
	check(String(coast_row.find_child("Dot2", true, false).get_meta("status")) == "ready", "semaforo verde")
	check(coast_row.find_child("Dot3", true, false) == null, "T-375: so 2 niveis no semaforo")
	var name_edit: LineEdit = ed.find_child("F_name", true, false) as LineEdit
	check(name_edit != null and name_edit.text == RivalCatalog.find("boss_kanto_02").display_name, "ficha do rival escolhido")
	for f in ["F_kanji", "F_crest", "F_figure", "F_voice", "F_difficulty", "F_aggression", "F_boss", "F_boss_rank", "F_planned", "F_levels", "StageLevel_f01"]:
		check(ed.find_child(f, true, false) != null, "campo %s" % f)
	ed.new_rival()
	var nid: String = RivalSession.current_id
	check(nid != "boss_kanto_02" and RivalCatalog.exists(nid), "novo rival")
	check_eq(_rows(ed).size(), n0 + 1, "aparece na lista")
	ed.change_rival(func(r: RivalDef) -> void: r.display_name = "Corvo")
	check_eq(RivalCatalog.find(nid).display_name, "Corvo", "grava na hora")
	ed.undo()
	check_eq(RivalCatalog.find(nid).display_name, Tr.t("creator.new_name"), "desfazer")
	ed.redo()
	check_eq(RivalCatalog.find(nid).display_name, "Corvo", "refazer")
	ed.delete_rival()
	check(RivalCatalog.exists(nid), "1o clique so arma o excluir")
	ed.delete_rival()
	check(not RivalCatalog.exists(nid), "2o clique exclui")
	ed.undo()
	check(RivalCatalog.exists(nid), "desfazer traz de volta")
	RivalSession.search = "boss"
	ed.refresh()
	var with_boss: int = 0
	for rid in RivalCatalog.ids():
		if rid.contains("boss"):
			with_boss += 1
	check_eq(_rows(ed).size(), with_boss, "busca")
	RivalSession.search = ""
	ed.select("boss_kanto_02")
	_press(ed, "CopyPrev2")                         # T-375: boss 1's level 1 is empty -> nothing copied
	check(not RivalCatalog.level("boss_kanto_02", 2).is_empty() or RivalCatalog.level("boss_kanto_02", 1).is_empty(), "copiar de nivel vazio nao apaga o 2")
	ed.select("rival_coast")
	_press(ed, "Clear2")
	check(RivalCatalog.level("rival_coast", 2).is_empty(), "limpar nivel 2")
	var fall: int = int(RivalAppearance.choose({RivalAppearance.KEY: {"rival_coast": 5}}, RivalCatalog.find("rival_coast"))["level"])
	check_eq(fall, 1, "nivel 2 vazio: corrida usa o 1")
	_press(ed, "CopyPrev2")
	check(RivalCatalog.level("rival_coast", 2).same_as(RivalCatalog.level("rival_coast", 1)), "copiar do nivel anterior")
	check_eq(RivalCatalog.level("rival_coast", 2).level, 2, "copia fica no nivel 2")
	ed.select("boss_kanto_02")
	RivalLevelsView.test_level = 2
	RivalLevelsView.test_time = 0
	check(RivalLevelsView.prepare_test(ed.gs, true), "teste rapido prepara a corrida")
	check_eq(String(ed.gs.rival_test["rival"]), "boss_kanto_02", "rival do teste")
	check_eq([int(ed.gs.rival_test["level"]), String(ed.gs.rival_test["time"]), bool(ed.gs.rival_test["intro_only"])], [2, "day", true], "nivel, hora e so a abertura")
	check(ed.gs.pending_stage == null and ed.gs.last_duel_key == "", "sem etapa, abertura cheia")
	ed.gs.rival_test = {}
	check(ed.find_child("CompareTable", true, false) == null, "comparacao fechada")
	_press(ed, "Compare")
	check(ed.find_child("CompareTable", true, false) != null, "comparar com o meu caminhao lado a lado")
	tree.root.remove_child(ed)
	ed.free()
	_done()


func test_garage_edits_the_level_in_a_sandbox() -> void:
	_root_copy()
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var gs: Node = tree.root.get_node("GameState")
	var real: Dictionary = gs.profile
	var real_path: String = gs.save_path
	var rev: int = int(real.get("rev", 0))
	RivalSession.current_id = "rival_coast"
	RivalSession.current_level = 2
	var gar: Node = (load(CreatorGate.GARAGE_SCENE) as PackedScene).instantiate()
	tree.root.add_child(gar)
	check(not is_same(gs.profile, real), "garagem com o perfil-sandbox")
	check_eq(gs.save_path, RivalSandbox.SANDBOX_PATH, "nunca grava no perfil do jogador")
	check(bool(gs._mute_actions), "nada vai para a rede")
	check(gs.money() > 100_000_000 and gs.fame() >= 99_999, "sem limite de dinheiro e Fama")
	check(gs.owns("rocket_led") and gs.owns("hub_chrome"), "tudo liberado")
	check_eq(String(gs.profile["body"]), "pinkbox", "caminhao do rival no palco")
	check(gar.find_child("RivalBar", true, false) != null and gar.find_child("Stat_mass", true, false) != null, "barra do rival e numeros")
	var part: String = "hub_chrome"
	check_eq(gs.can_install(part), "", "calota cabe no bau rosa")
	gs.install(part)
	check_eq(String(RivalCatalog.level("rival_coast", 2).installed.get("hubcaps", "")), part, "instalar grava o nivel 2")
	check(not RivalCatalog.level("rival_coast", 1).installed.has("hubcaps"), "nivel 1 nao muda")
	gar.undo()
	check(not RivalCatalog.level("rival_coast", 2).installed.has("hubcaps"), "desfazer na garagem")
	check(not (gs.profile["installed"] as Dictionary).has("hubcaps"), "palco volta junto")
	gar.switch_level(1)
	check_eq(RivalSandbox.level_n, 1, "troca de nivel sem sair")
	gar.switch_level(3)
	check_eq(RivalSandbox.level_n, 1, "T-375: nao existe nivel 3")
	tree.root.remove_child(gar)
	gar.free()
	check(is_same(gs.profile, real), "perfil do jogador de volta (o mesmo)")
	check_eq(gs.save_path, real_path, "caminho do save de volta")
	check(not bool(gs._mute_actions), "rede de volta")
	check_eq(int(gs.profile.get("rev", 0)), rev, "perfil do jogador nao foi gravado")
	_done()


func _race(gs: Node, route_id: String) -> Node:
	gs.pending_route = load("res://data/routes/%s.tres" % route_id) as RouteDef
	gs.pending_contract = {}
	gs.pending_stage = null
	var scene: Node = (load("res://scenes/race/race3d.tscn") as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(scene)
	return scene


func test_race_uses_the_level_of_the_encounter_and_the_quick_test() -> void:
	RivalCatalog.root = RivalCatalog.DIR
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.new_profile()
	gs.profile[RivalAppearance.KEY] = {"rival_coast": 1}
	var race: Node = _race(gs, "kanto_1_coast")
	check_eq(race.sim.trucks.size(), 2, "duelo 1 contra 1")
	check_eq(race._trucks[1].body_kind, "pinkbox", "caminhao do nivel (baú rosa)")
	race._show_result()
	check_eq(RivalAppearance.encounters(gs.profile, "rival_coast"), 2, "fim da corrida = mais um encontro")
	race.free()                                      # now (queue_free would leave it in the tree for the next IN_TREE tests)
	var money: int = gs.money()
	gs.rival_test = {"rival": "boss_kanto_02", "level": 2, "time": "day", "intro_only": false, "back": CreatorGate.EDITOR_SCENE}
	var test: Node = _race(gs, "kanto_1_coast")
	check_eq(test._trucks[1].body_kind, "base", "teste rapido: rival escolhido (chefe 1)")
	check(test.tod.day_amount > 0.5, "hora escolhida (dia)")
	test._show_result()
	check_eq(RivalAppearance.encounters(gs.profile, "boss_kanto_02"), 0, "teste nao conta encontro")
	check_eq(gs.money(), money, "teste nao mexe no dinheiro")
	gs.rival_test = {}
	test.free()
	gs.new_profile()
