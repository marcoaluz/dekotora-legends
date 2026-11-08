extends TestCase
## T-338 (pedido do Marco): as opcoes do 2o nivel do deque (outro deque em cima do deque) sairam da ficha do Deque frontal
## e ficam junto da "Segunda parte do teto" (baus/cilindros), que disputa o mesmo 2o nivel (T-282). Mesma conta de
## encaixe (stack_candidates), mesmo encaixe do perfil (andon_top), mesmos precos; save antigo continua valendo.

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


func _btn(root: Node, name: String) -> Button:
	return root.find_child(name, true, false) as Button


func test_front_deck_sheet_has_no_level2_shop() -> void:
	var gs: Node = _gs()
	check(gs.buy(gs.part("deck_pods_round")) and gs.install("deck_pods_round"), "deque de canhoes instalado")
	var scene: Node = _garage(DeckStack.LOWER_SLOT)
	check_eq(String(scene._sel), "deck_pods_round", "ficha do deque instalado aberta")
	check(scene._right.find_child("DeckStackSection", true, false) == null, "ficha do Deque frontal sem a secao do 2o nivel")
	check(scene._right.find_child("StackCandidates", true, false) == null, "nem a lista de compra")
	check(scene._left.find_child("DeckStackSection", true, false) == null, "lista do Deque frontal sem a secao")
	check(scene._right.find_child("StackMoved", true, false) != null, "aviso de onde ficou o 2o nivel")
	scene.queue_free()
	gs.new_profile()


func test_roof_box_lists_roof_parts_and_level2_decks() -> void:
	var gs: Node = _gs()
	check(gs.buy(gs.part("deck_pods_round")) and gs.install("deck_pods_round"), "deque de canhoes instalado")
	var scene: Node = _garage(RoofBox.SLOT)
	for id in ROOF_IDS:
		check(scene.shop.cards.has(id), "cartao do %s na Segunda parte do teto" % id)
	var list: Node = scene._left.find_child("StackCandidates", true, false)
	var cands: Array[PartDef] = gs.stack_candidates()
	check(list != null, "lista do 2o nivel junto da Segunda parte do teto")
	if list != null:
		check_eq(list.get_child_count(), cands.size(), "todas as opcoes que cabem (mesma conta da T-215)")
		for d in cands:
			check(list.find_child("Stack_" + String(d.id), true, false) != null, "opcao %s listada" % d.id)
	check(cands.any(func(d: PartDef) -> bool: return String(d.id) == "deck_led_box"), "caixa cabe em cima dos canhoes")
	# comprar pela lista nova: mesmo preco
	var money: int = gs.money()
	var buy: Button = _btn(scene._left, "Buy_deck_led_box")
	check(buy != null and not buy.disabled, "botao de compra do deque de cima")
	if buy != null:
		buy.pressed.emit()
	check(gs.owns("deck_led_box"), "comprou")
	check_eq(gs.money(), money - gs.part("deck_led_box").price, "preco igual ao da loja")
	# a peca do teto instalada sai quando o deque vai para o 2o nivel (um so 2o nivel, T-282)
	check(gs.buy(gs.part("roofbox_led")) and gs.install("roofbox_led"), "bau de teto instalado")
	var put: Button = _btn(scene._left, "Put_deck_led_box")
	check(put != null, "botao PÔR EM CIMA")
	if put != null:
		put.pressed.emit()
	check_eq(gs.top_id(), "deck_led_box", "deque no 2o nivel (andon_top)")
	check_eq(gs.installed_id(RoofBox.SLOT), "", "bau de teto saiu do 2o nivel")
	check(gs.owns("roofbox_led"), "bau continua comprado")
	check(scene._right.find_child("StackSwap", true, false) != null, "ficha do bau (ainda aberta) avisa: instalar tira o deque de cima")
	scene._pick_slot(RoofBox.SLOT, true)
	check(scene._right.find_child("StackNow", true, false) != null, "ficha da Segunda parte do teto diz o que esta no 2o nivel")
	scene._select("roofbox_chrome")
	check(scene._right.find_child("StackSwap", true, false) != null, "aviso tambem no bau ainda nao comprado")
	var off: Button = _btn(scene._left, "TakeOff_deck_led_box")
	check(off != null, "botao TIRAR DE CIMA")
	if off != null:
		off.pressed.emit()
	check_eq(gs.top_id(), "", "2o nivel vazio")
	check(gs.owns("deck_led_box"), "deque continua comprado")
	scene.queue_free()
	gs.new_profile()


func test_roof_box_without_deck_explains() -> void:
	var gs: Node = _gs()
	var scene: Node = _garage(RoofBox.SLOT)
	check(scene._left.find_child("DeckStackSection", true, false) != null, "secao aparece sem deque")
	check(scene._left.find_child("StackCandidates", true, false) == null, "sem deque: nada para comprar")
	scene.queue_free()
	gs.new_profile()


## Save de antes da T-338: o deque ja posto no 2o nivel continua valendo (mesmo encaixe andon_top), aparece aceso na
## lista nova e conta na montagem.
func test_old_save_keeps_the_top_deck() -> void:
	var gs: Node = _gs()
	for id in ["deck_pods_round", "deck_led_box"]:
		gs.add_owned(gs.part(id))
	gs.profile["installed"]["andon"] = "deck_pods_round"
	gs.profile["installed"][DeckStack.SLOT] = "deck_led_box"
	gs.migrate_profile()
	check_eq(gs.top_id(), "deck_led_box", "andon_top intacto depois da migracao")
	check(gs.stack_ok(), "continua cabendo")
	var ids: Array = gs.installed_part_defs().map(func(d: PartDef) -> String: return String(d.id))
	check("deck_led_box" in ids, "conta na montagem (peso, destaque, rede)")
	var scene: Node = _garage(RoofBox.SLOT)
	check(_btn(scene._left, "TakeOff_deck_led_box") != null, "aparece como posto em cima na lista nova")
	scene.queue_free()
	gs.new_profile()
