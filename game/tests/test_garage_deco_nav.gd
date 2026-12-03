extends TestCase
## T-177/T-271: aba DECORACAO da garagem. Abas e subcategorias fixas (fora da rolagem), todo encaixe num lugar do
## caminhao, lista de encaixes que abre na propria tela, cartoes alcancaveis arrastando a lista, e a previa da peca so
## no toque parado (arrastar sobre o cartao nao abre previa).

const IN_TREE := true


func _gs() -> Node:
	return Engine.get_main_loop().root.get_node("GameState")


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func _open_garage() -> Node:
	var gs: Node = _gs()
	gs.new_profile()
	gs.profile["money"] = 200000
	var scene: Node = (load("res://scenes/garage/garage.tscn") as PackedScene).instantiate()
	_root().add_child(scene)
	scene._set_tab("parts")
	_settle(scene)
	return scene


## O motor arruma os containers no proximo quadro; aqui forca o layout (de cima para baixo, algumas passadas).
func _settle(n: Node) -> void:
	for pass_i in 3:
		_sort(n)


func _sort(n: Node) -> void:
	if n is Container:
		(n as Container).notification(Container.NOTIFICATION_SORT_CHILDREN)
	for c in n.get_children():
		_sort(c)


func _slot_buttons(box: Node) -> Array[Button]:
	var out: Array[Button] = []
	for b in box.find_children("Slot_*", "Button", true, false):
		out.append(b as Button)
	return out


func _inside_scroll(n: Node) -> bool:
	var p: Node = n.get_parent()
	while p != null:
		if p is ScrollContainer:
			return true
		p = p.get_parent()
	return false


func _push(ev: InputEvent) -> void:
	_root().push_input(ev, true)


## Toque do Android: clique de mouse emulado + ScreenTouch.
func _touch(pos: Vector2, pressed: bool) -> void:
	var mb := InputEventMouseButton.new()
	mb.device = InputEvent.DEVICE_ID_EMULATION
	mb.button_index = MOUSE_BUTTON_LEFT
	mb.pressed = pressed
	mb.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	mb.position = pos
	mb.global_position = pos
	_push(mb)
	var st := InputEventScreenTouch.new()
	st.pressed = pressed
	st.position = pos
	_push(st)


func _drag(from: Vector2, to: Vector2, steps: int) -> void:
	var prev: Vector2 = from
	for k in range(1, steps + 1):
		var p: Vector2 = from.lerp(to, float(k) / float(steps))
		var mm := InputEventMouseMotion.new()
		mm.device = InputEvent.DEVICE_ID_EMULATION
		mm.button_mask = MOUSE_BUTTON_MASK_LEFT
		mm.position = p
		mm.global_position = p
		mm.relative = p - prev
		_push(mm)
		prev = p


func test_categories_are_fixed_and_cover_every_slot() -> void:
	var scene: Node = _open_garage()
	var gs: Node = _gs()
	var subs: GridContainer = scene._ui["subs"]
	check(subs.visible and not _inside_scroll(subs), "subcategorias fixas, fora da rolagem (sempre a mao)")
	check(not _inside_scroll(scene._ui["tabs"]), "abas fora da rolagem")
	check_eq(subs.get_child_count(), GarageCategories.subs_of("parts").size(), "Frente, Teto, Lateral, Traseira, Rodas, Interior, Pintura, Luzes, Adesivos (T-600: + Escape, Som, Buzina com a Oficina)")
	var covered: Array[String] = []
	for sub in GarageCategories.AREA_SUBS:
		covered.append_array(GarageCategories.slots_of(gs, sub))
	check_eq(covered.size(), gs.slots().size(), "todo encaixe aparece em um lugar do caminhao (e so em um)")
	for s in gs.slots():
		check(GarageDecoNav.area_of(String(s)) != "other", "encaixe %s tem lugar no caminhao" % s)
		check(String(s) in covered, "encaixe %s na lista" % s)
	check_eq(scene._sub, "front", "DECORACAO abre em Frente")
	check(scene._slot != "" and not scene.shop.cards.is_empty(), "Frente ja abre um encaixe com cartoes")
	scene._pick_slot("grille", true)
	check_eq(scene._slot, "grille", "escolher o encaixe abre as pecas")
	check_eq(scene.shop.cards.size(), gs.parts_for_slot("grille").size(), "um cartao por peca do encaixe")
	var fixed: Node = scene._ui["left_fixed"]
	check(fixed.find_child("SlotPicker", true, false) != null, "seletor do encaixe (anterior / nome / proximo)")
	check(not _inside_scroll(fixed), "seletor fixo, fora da rolagem dos cartoes")
	scene._set_sub("paint")
	check_eq(scene._slot, "", "trocar de subcategoria fecha o encaixe")
	check(_slot_buttons(scene._ui["left_fixed"]).is_empty() and _slot_buttons(scene._left).is_empty(), "PINTURA nao mostra os encaixes")
	check(scene._left.find_children("*", "GridContainer", true, false).size() > 0, "PINTURA mostra as cores")
	scene._set_sub("decals")
	check(scene._left.get_child_count() > 2, "ADESIVOS mostra os cartoes de adesivo")
	scene._set_tab("mech")
	check_eq(scene._sub, "engine", "MECANICA abre em Motor")
	check(scene._left.find_child("Cards", true, false) != null, "motores em cartoes")
	scene._set_tab("parts")
	check_eq(scene._sub, "front", "voltar a DECORACAO abre em Frente")
	scene.free()


func test_slot_list_opens_inline_and_reaches_every_slot() -> void:
	var scene: Node = _open_garage()
	var gs: Node = _gs()
	scene._set_sub("side")
	var fixed: Node = scene._ui["left_fixed"]
	var name_btn: Button = fixed.find_child("SlotName", true, false)
	check(name_btn != null, "botao com o nome do encaixe")
	name_btn.pressed.emit()
	var panel: Node = scene._ui["left_panel"]          # T-592: a lista abre na area dos cartoes (nao empurra nada)
	var slots: Array[Button] = _slot_buttons(panel)
	check_eq(slots.size(), GarageCategories.slots_of(gs, "side").size(), "a lista abre na propria tela (sem janela) com todos os encaixes da lateral")
	check(scene._left.find_child("SlotListPanel", true, false) != null and scene._left.find_child("SlotCards", true, false) == null,
			"T-592: lista aberta no lugar dos cartoes (nenhum cartao cortado embaixo dela)")
	var last: String = GarageCategories.slots_of(gs, "side").back()
	slots[slots.size() - 1].pressed.emit()
	check_eq(scene._slot, last, "tocar no ultimo encaixe abre ele")
	check(_slot_buttons(scene._ui["left_panel"]).is_empty(), "escolher fecha a lista")
	check(scene._left.find_child("SlotCards", true, false) != null, "T-592: e os cartoes voltam")
	(scene._ui["left_fixed"].find_child("SlotNext", true, false) as Button).pressed.emit()
	check_eq(scene._slot, GarageCategories.slots_of(gs, "side")[0], "proximo depois do ultimo volta ao primeiro")
	scene.free()


func test_touch_drag_reaches_last_card() -> void:
	var scene: Node = _open_garage()
	scene._pick_slot("front_bumper", true)
	_settle(scene)
	var sc: ScrollContainer = scene._left.get_parent() as ScrollContainer
	check(sc is TouchScroll, "lista da esquerda rola pelo toque")
	var ids: Array = scene.shop.cards.keys()
	var last: Control = scene.shop.cards[ids[ids.size() - 1]]
	var vis := Rect2(sc.global_position, sc.size)
	var start: Vector2 = vis.get_center()
	var sel0: String = scene._sel
	for k in 30:                                          # passadas de dedo de baixo para cima
		_touch(start, true)
		_drag(start, start + Vector2(0, -vis.size.y * 0.4), 8)
		_touch(start + Vector2(0, -vis.size.y * 0.4), false)
	var max_v: int = int(sc.get_v_scroll_bar().max_value - sc.get_v_scroll_bar().page)
	check(max_v > 0, "a lista e maior que a tela (da para testar a rolagem)")
	check_eq(sc.scroll_vertical, max_v, "arrastando chega ao fim da lista")
	_settle(scene)
	check(vis.grow(1.0).encloses(last.get_global_rect()), "o ultimo cartao (%s) fica inteiro na tela" % last.name)
	check(not scene.preview.active() and scene._sel == sel0, "arrastar nao escolheu nenhuma peca")
	scene.free()


func test_drag_over_part_card_does_not_preview_but_tap_does() -> void:
	var scene: Node = _open_garage()
	scene._pick_slot("front_bumper", true)
	_settle(scene)
	var card: Control = null
	var vis_rect: Rect2 = (scene._left.get_parent() as Control).get_global_rect()
	for id in scene.shop.cards:                      # cartao de peca nao instalada inteiro na tela (o arraste sobe 40)
		var cr: Rect2 = (scene.shop.cards[id] as Control).get_global_rect()
		if _gs().installed_id("front_bumper") != String(id) and vis_rect.encloses(cr) and cr.position.y > vis_rect.position.y + 50:
			card = scene.shop.cards[id]
			break
	check(card != null, "encaixe com cartao de peca para previa")
	if card == null:
		scene.free()
		return
	var r: Rect2 = card.get_global_rect()
	var p: Vector2 = r.get_center()                             # no meio do cartao
	_touch(p, true)
	_drag(p, p + Vector2(0, -40), 6)
	_touch(p + Vector2(0, -40), false)
	check(not scene.preview.active(), "arrastar sobre o cartao nao abre a previa")
	_settle(scene)
	(scene._left.get_parent() as TouchScroll)._stop()   # o embalo do arraste terminou
	r = card.get_global_rect()
	p = r.get_center()
	_touch(p, true)
	_touch(p, false)
	check(scene.preview.active(), "toque parado no cartao abre a previa")
	check_eq(scene._sel, String(card.get_meta("item_id")), "... e a ficha mostra a peca tocada")
	scene.free()
