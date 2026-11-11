extends TestCase
## T-352 (pedido do Marco): na garagem, os deques do 2o nivel (outro deque em cima do deque instalado) sao itens NORMAIS
## da lista "Segunda parte do teto": mesmos cartoes e mesma ficha das outras pecas, sem titulo "2o nivel" e sem botoes a
## parte (desfaz a secao da T-338). Regra de encaixe (stack_candidates), perfil (andon_top) e rede (install_top) iguais.

const IN_TREE := true
const ROOF_IDS: Array[String] = ["roofbox_chrome", "roofbox_led", "roofcyl_chrome", "roofcyl_twin_led"]


func _gs() -> Node:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.new_profile()
	gs.profile["money"] = 5000000
	gs.profile["fame"] = 900
	gs.profile["body"] = "base"
	gs.profile["cab"] = "chata"
	return gs


func _garage(slot: String) -> Node:
	var scene: Node = (load("res://scenes/garage/garage.tscn") as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(scene)
	scene._set_tab("parts")
	scene._pick_slot(slot, true)
	return scene


func _press(scene: Node, name: String) -> bool:
	var b: Button = scene._right.find_child(name, true, false) as Button
	if b == null or b.disabled:
		return false
	b.pressed.emit()
	return true


func _state(scene: Node, id: String) -> int:
	var c: Control = scene.shop.cards.get(id)
	return int(c.get_meta("state")) if c != null else -1


func test_decks_are_normal_cards_of_the_roof_box_list() -> void:
	var gs: Node = _gs()
	check(gs.buy(gs.part("deck_pods_round")) and gs.install("deck_pods_round"), "deque de canhoes instalado")
	var scene: Node = _garage(RoofBox.SLOT)
	var cands: Array[PartDef] = gs.stack_candidates()
	check(not cands.is_empty(), "ha deques que cabem em cima dos canhoes")
	check(cands.any(func(d: PartDef) -> bool: return String(d.id) == "deck_led_box"), "caixa cabe em cima dos canhoes")
	for id in ROOF_IDS:
		check(scene.shop.cards.has(id), "cartao do %s" % id)
	for d in cands:
		check(scene.shop.cards.has(String(d.id)), "deque %s e um cartao normal da lista" % d.id)
		check(scene._left.find_child("Card_" + String(d.id), true, false) != null, "na mesma grade de cartoes")
	check_eq(scene.shop.cards.size(), gs.parts_for_slot(RoofBox.SLOT).size() + cands.size(), "so baus/cilindros + deques que cabem")
	check(not scene.shop.cards.has("deck_pods_round"), "o deque de baixo nao entra (nao vai em cima de si mesmo)")
	for n in ["DeckStackSection", "StackCandidates", "Put_deck_led_box", "Buy_deck_led_box", "TakeOff_deck_led_box"]:
		check(scene.find_child(n, true, false) == null, "sem a secao/botoes a parte da T-338 (%s)" % n)
	var holder: Node = scene._left.find_child("SlotCards", true, false)
	var grids: int = 0
	for k in holder.get_children():
		if k is GridContainer:
			grids += 1
	check_eq(grids, 1, "uma grade so (baus, cilindros e deques juntos)")
	scene.queue_free()
	gs.new_profile()


func test_buy_install_puts_the_deck_on_top() -> void:
	var gs: Node = _gs()
	check(gs.buy(gs.part("deck_pods_round")) and gs.install("deck_pods_round"), "deque de canhoes instalado")
	check(gs.buy(gs.part("roofbox_led")) and gs.install("roofbox_led"), "bau de teto instalado")
	var scene: Node = _garage(RoofBox.SLOT)
	scene._select("deck_led_box")
	check_eq(String(scene._sel), "deck_led_box", "ficha do deque aberta")
	check(scene.preview.part_id == "deck_led_box" and scene.preview.top, "previa do deque EM CIMA do deque")
	var ids: Array = scene.preview.loadout(gs).map(func(d: PartDef) -> String: return String(d.id))
	check("deck_pods_round" in ids and "deck_led_box" in ids, "previa: o deque de baixo fica e o novo vai em cima")
	check(not "roofbox_led" in ids, "previa: o bau sai (o 2o nivel e um so)")
	check(bool((scene.preview.styles(gs).get("deck_led_box", {}) as Dictionary).get("top", false)), "previa: estilo top")
	check(scene.stage.truck.find_child("acc_deck_led_box_TOP", true, false) != null, "o palco monta o deque em cima")
	check(scene._right.find_child("ExclusiveSwap", true, false) != null, "aviso: instalar tira o bau")
	check(scene._right.find_child("BuyOnly", true, false) != null, "SO COMPRAR, como nas outras pecas")
	var money: int = gs.money()
	check(_press(scene, "Primary"), "COMPRAR E INSTALAR")
	check(gs.owns("deck_led_box"), "comprou")
	check_eq(gs.money(), money - gs.part("deck_led_box").price, "preco igual ao da loja")
	check_eq(gs.top_id(), "deck_led_box", "deque no 2o nivel (andon_top)")
	check_eq(gs.installed_id(DeckStack.LOWER_SLOT), "deck_pods_round", "o deque de baixo continua")
	check_eq(gs.installed_id(RoofBox.SLOT), "", "bau saiu do 2o nivel")
	check(gs.owns("roofbox_led"), "bau continua comprado")
	check_eq(_state(scene, "deck_led_box"), GarageCards.State.INSTALLED, "cartao: instalado")
	check(not scene.preview.active(), "a previa acabou (virou realidade)")
	# o bau, agora fora, avisa que tira o deque de cima
	scene._select("roofbox_led")
	check(scene._right.find_child("StackSwap", true, false) != null, "ficha do bau avisa: instalar tira o deque de cima")
	var ids2: Array = scene.preview.loadout(gs).map(func(d: PartDef) -> String: return String(d.id))
	check(not "deck_led_box" in ids2, "previa do bau tira o deque de cima")
	# REMOVER = tira de cima (continua comprado)
	scene._select("deck_led_box")
	check(_press(scene, "Remove"), "REMOVER")
	check_eq(gs.top_id(), "", "2o nivel vazio")
	check(gs.owns("deck_led_box"), "deque continua comprado")
	check_eq(_state(scene, "deck_led_box"), GarageCards.State.OWNED, "cartao: comprado, guardado")
	# INSTALAR (ja comprado)
	scene._select("deck_led_box")
	check(_press(scene, "Primary"), "INSTALAR")
	check_eq(gs.top_id(), "deck_led_box", "de volta em cima")
	scene.queue_free()
	gs.new_profile()


func test_front_deck_list_is_unchanged() -> void:
	var gs: Node = _gs()
	for id in ["deck_pods_round", "deck_led_box"]:
		gs.buy(gs.part(id))
	gs.install("deck_pods_round")
	gs.install_top("deck_led_box")
	var scene: Node = _garage(DeckStack.LOWER_SLOT)
	check_eq(_state(scene, "deck_pods_round"), GarageCards.State.INSTALLED, "Deque frontal: o de baixo instalado")
	check_eq(_state(scene, "deck_led_box"), GarageCards.State.OWNED, "o de cima aparece so como comprado ali")
	scene.queue_free()
	gs.new_profile()


func test_roof_box_without_deck_explains_in_the_sheet() -> void:
	var gs: Node = _gs()
	var scene: Node = _garage(RoofBox.SLOT)
	for d in gs.parts_for_slot(DeckStack.LOWER_SLOT):
		check(not scene.shop.cards.has(String(d.id)), "sem deque: nenhum deque na lista (%s)" % d.id)
	check_eq(String(scene._sel), "", "nada instalado: ficha do encaixe")
	check(scene._right.find_child("StackHint", true, false) != null, "a ficha diz para instalar um deque frontal")
	check(scene._left.find_child("DeckStackSection", true, false) == null, "sem secao a parte")
	scene.queue_free()
	gs.new_profile()


func test_stats_preview_for_level2() -> void:
	var gs: Node = _gs()
	check(gs.buy(gs.part("deck_pods_round")) and gs.install("deck_pods_round"), "deque instalado")
	var before: Dictionary = gs.preview({})
	var after: Dictionary = gs.preview({"install_top": "deck_led_box"})
	check(float(after["mass"]) > float(before["mass"]), "comparacao: o deque de cima soma peso")
	check_eq(gs.top_id(), "", "a conta nao muda o perfil")
	gs.new_profile()
