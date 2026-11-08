class_name GarageDeckStack
extends RefCounted
## Garagem: secao "2o NIVEL: DEQUE EM CIMA DO DEQUE" (T-215). T-338 (pedido do Marco): saiu da ficha do Deque frontal e
## fica na lista do encaixe "Segunda parte do teto" (roof_box), logo abaixo dos baus/cilindros, porque os dois disputam o
## mesmo 2o nivel (T-282). So lista os deques que CABEM em cima do deque instalado neste caminhao
## (GameState.stack_candidates, mesma conta do teste de encaixe). Comprar, por em cima e tirar de cima. A peca de cima
## continua no encaixe extra `andon_top` do perfil (save e rede iguais).


static func build(box: VBoxContainer, gs: Node, flash: Callable) -> void:
	var sec := VBoxContainer.new()
	sec.name = "DeckStackSection"
	sec.add_theme_constant_override("separation", 4)
	box.add_child(sec)
	sec.add_child(GarageKit.engraved(Tr.t("garage.stack_title"), "cargo", 11))
	var low: String = gs.installed_id(DeckStack.LOWER_SLOT)
	if low == "" or gs.part(low) == null:
		sec.add_child(GarageShop.wl(Tr.t("garage.stack_need_deck"), 13, UiTheme.TEXT_DIM))
		return
	if not DeckStack.accepts_top(gs.part(low).accessory_id):
		sec.add_child(GarageShop.wl(Tr.t("garage.stack_no_base"), 13, UiTheme.TEXT_DIM))
		return
	var cands: Array[PartDef] = gs.stack_candidates()
	if cands.is_empty():
		sec.add_child(GarageShop.wl(Tr.t("garage.stack_none"), 13, UiTheme.TEXT_DIM))
		return
	sec.add_child(GarageShop.wl(Tr.t("garage.stack_hint"), 13, UiTheme.TEXT_DIM))
	var top: String = gs.top_id() if gs.stack_ok() else ""
	for i in cands.size():                           # o que esta em cima agora vem primeiro (a lista e longa)
		if String(cands[i].id) == top and i > 0:
			cands.push_front(cands.pop_at(i))
			break
	var list := VBoxContainer.new()
	list.name = "StackCandidates"
	sec.add_child(list)
	for d in cands:
		var id: String = String(d.id)
		var on: bool = id == top
		var cv: Array = GarageShop.card(KitPalette.GOLD if on else Color(1, 1, 1, 0.1))
		(cv[0] as Control).name = "Stack_" + id
		var line := HBoxContainer.new()               # miniatura a esquerda (como os cartoes da garagem) e o nome;
		line.add_theme_constant_override("separation", 8)   # o botao vai embaixo, na largura toda (nao alarga a lista)
		(cv[1] as VBoxContainer).add_child(line)
		var th: PanelContainer = PartThumbs.frame("parts", id, "roof", 50.0)
		th.custom_minimum_size = Vector2(72, 0)
		th.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(th)
		var nm := VBoxContainer.new()
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nm.alignment = BoxContainer.ALIGNMENT_CENTER
		line.add_child(nm)
		if on:                                       # em cima agora: lampada verde + nome dourado
			GarageKit.lamp_text(nm, Tr.t("part." + id), KitPalette.LED_GREEN, 14, KitPalette.GOLD)
		else:
			nm.add_child(GarageShop.wl(Tr.t("part." + id), 14, UiTheme.TEXT, 80.0))
		var row := HBoxContainer.new()
		(cv[1] as VBoxContainer).add_child(row)
		if not gs.owns(id):
			var b: Button = GarageShop.small_button("%s  %s" % [Tr.t("garage.buy"), Tr.yen(d.price)], 150)
			b.name = "Buy_" + id
			b.disabled = gs.can_buy(d) != ""
			b.pressed.connect(func() -> void:
				if gs.buy(d):
					AudioBus.play_ui("ui_buy")
					flash.call(Tr.t("garage.bought", [Tr.t("part." + id)]))
				else:
					AudioBus.play_ui("ui_error"))
			row.add_child(b)
		elif on:
			var rm: Button = GarageShop.small_button(Tr.t("garage.stack_remove"), 150)
			rm.name = "TakeOff_" + id
			rm.pressed.connect(func() -> void:
				AudioBus.play_ui("ui_select")
				gs.uninstall(DeckStack.SLOT))
			row.add_child(rm)
		else:
			var put: Button = GarageShop.small_button(Tr.t("garage.stack_put"), 150)
			put.name = "Put_" + id
			put.pressed.connect(func() -> void:
				if gs.install_top(id):
					AudioBus.play_ui("ui_select")
				else:
					AudioBus.play_ui("ui_error"))
			row.add_child(put)
		for k in row.get_children():
			(k as Control).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		list.add_child(cv[0])
