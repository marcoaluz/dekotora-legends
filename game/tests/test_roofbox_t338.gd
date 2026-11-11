extends TestCase
## T-338 (pedido do Marco): as opcoes do 2o nivel do deque (outro deque em cima do deque) sairam da ficha do Deque frontal
## e ficam junto da "Segunda parte do teto" (baus/cilindros), que disputa o mesmo 2o nivel (T-282). Mesma conta de
## encaixe (stack_candidates), mesmo encaixe do perfil (andon_top), mesmos precos; save antigo continua valendo.
## T-352: a secao "2o NIVEL" com botoes proprios saiu; os deques sao cartoes normais da lista (test_roofbox_t352.gd).

const IN_TREE := true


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


## Save de antes da T-338: o deque ja posto no 2o nivel continua valendo (mesmo encaixe andon_top), aparece instalado
## na lista da Segunda parte do teto e conta na montagem.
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
	check_eq(String(scene._sel), "deck_led_box", "a lista abre com o deque de cima escolhido (o que esta instalado)")
	var c: Control = scene.shop.cards.get("deck_led_box")
	check(c != null and int(c.get_meta("state")) == GarageCards.State.INSTALLED, "cartao do deque de cima: instalado")
	check(scene._right.find_child("Remove", true, false) != null, "ficha com REMOVER (tira de cima)")
	scene.queue_free()
	gs.new_profile()
