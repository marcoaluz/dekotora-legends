class_name GarageDeckStack
extends RefCounted
## Garagem: deques do 2o nivel (outro deque em cima do deque instalado, T-215). T-352 (pedido do Marco): sao itens
## NORMAIS da lista do encaixe "Segunda parte do teto" (roof_box), com os mesmos cartoes e a mesma ficha das outras
## pecas (COMPRAR E INSTALAR / SO COMPRAR / INSTALAR / VER NO CAMINHAO / REMOVER / VENDER), sem titulo nem botoes a
## parte (desfaz a secao da T-338). So entram os deques que CABEM em cima do deque instalado neste caminhao
## (GameState.stack_candidates, mesma conta do teste de encaixe). Por baixo nada muda: a peca de cima continua no
## encaixe extra `andon_top` do perfil, com a acao de rede `install_top` (save, rede e protocolo iguais).


## Deques que aparecem como cartoes na lista da Segunda parte do teto (vazio sem deque que aguente outro em cima).
static func candidates(gs: Node) -> Array[PartDef]:
	var none: Array[PartDef] = []
	var low: String = gs.installed_id(DeckStack.LOWER_SLOT)
	if low == "" or gs.part(low) == null or not DeckStack.accepts_top(gs.part(low).accessory_id):
		return none
	return gs.stack_candidates()


## O deque `d` aparece aqui como peca do 2o nivel (lista do encaixe roof_box aberta)?
static func is_top_item(slot_open: String, d: PartDef) -> bool:
	return slot_open == RoofBox.SLOT and d != null and String(d.slot) == DeckStack.LOWER_SLOT


## O deque `id` esta no 2o nivel agora (e cabe neste caminhao)?
static func on_top(gs: Node, id: String) -> bool:
	return id != "" and gs.top_id() == id and gs.stack_ok()


## O que ocupa o 2o nivel agora ("" = nada): o deque de cima ou a peca da Segunda parte do teto.
static func level2_now(gs: Node) -> String:
	if gs.stack_ok():
		return gs.top_id()
	return gs.installed_id(RoofBox.SLOT)


## COMPRAR E INSTALAR de um deque do 2o nivel: paga e ja poe em cima do deque instalado.
static func buy_install(scr: Node, d: PartDef) -> bool:
	var gs: Node = scr.gs
	if d != null and gs.buy(d) and gs.install_top(String(d.id)):
		AudioBus.play_ui("ui_buy")
		scr.flash(Tr.t("garage.bought", [Tr.t("part." + String(d.id))]))
		return true
	AudioBus.play_ui("ui_error")
	return false


## Acoes da ficha (os mesmos botoes e nomes de no das outras pecas: Primary, BuyOnly, PreviewShow, PreviewBack,
## Remove, Sell), so que instalar = por em cima do deque e remover = tirar de cima (o deque continua comprado).
## T-592: os botoes vao na barra fixa `ab` (GarageSheet.actions); o aviso do que sai fica na ficha (`box`).
static func actions(box: VBoxContainer, ab: VBoxContainer, scr: Node, d: PartDef, st: int) -> void:
	var gs: Node = scr.gs
	var id: String = String(d.id)
	var installed: bool = st == GarageCards.State.INSTALLED
	var specs: Array = []
	if not gs.owns(id):
		var why: String = gs.can_buy(d)
		var b: Button = GarageSheet.primary(ab, Tr.t("garage.buy_install"), "check")
		b.disabled = why != ""
		b.pressed.connect(func() -> void: scr.buy_install(id))
		GarageSheet.reason(ab, why)
		specs.append({"name": "BuyOnly", "text": Tr.t("garage.buy_only"), "icon": "package", "disabled": why != "",
				"press": func() -> void: scr.shop.buy_only(d)})
	elif not installed:
		var bi: Button = GarageSheet.primary(ab, Tr.t("garage.install"), "check")
		bi.disabled = not gs.stack_ok(id)                    # mesma regra do GameState/servidor (install_top)
		bi.pressed.connect(func() -> void:
			if gs.install_top(id):
				AudioBus.play_ui("ui_select")
			else:
				AudioBus.play_ui("ui_error"))
	if not installed:                                       # o 2o nivel e um so: avisa o que sai (continua comprado)
		var now: String = level2_now(gs)
		if now != "" and now != id:
			var sw: Label = GarageSheet.note(box, Tr.t("garage.exclusive_swap", [Tr.t("part." + now)]), KitPalette.LED_AMBER)
			sw.name = "ExclusiveSwap"
	var back_cb: Callable = func() -> void:
		AudioBus.play_ui("ui_select")
		scr.end_preview()
	var remove_cb: Callable = func() -> void:
		AudioBus.play_ui("ui_select")
		gs.uninstall(DeckStack.SLOT)
	var sell_cb: Callable = func() -> void:
		AudioBus.play_ui("ui_buy")
		gs.sell(id)
	if scr.preview.part_id == id:
		specs.append({"name": "PreviewBack", "text": Tr.t("garage.preview_back"), "icon": "rotate-ccw", "press": back_cb})
	elif not installed:
		specs.append({"name": "PreviewShow", "text": Tr.t("garage.preview_show"), "icon": "eye",
				"press": func() -> void: scr.preview_part(id)})
	if installed:
		specs.append({"name": "Remove", "text": Tr.t("garage.remove"), "icon": "rotate-ccw", "press": remove_cb})
	if gs.owns(id):
		specs.append({"name": "Sell", "text": "%s  +%s" % [Tr.t("garage.sell"), Tr.yen(EcoGame.sell_value(gs, d))], "icon": "coins",
				"press": sell_cb})
	GarageActionBar.keys(ab, specs)


## Comparacao com o que esta no 2o nivel agora (deque de cima, bau/cilindro ou vazio).
static func compare(box: VBoxContainer, scr: Node, d: PartDef) -> void:
	var now: String = level2_now(scr.gs)
	GarageSheet.section(box, "garage.sheet_compare")
	box.add_child(GarageStyle.text(Tr.t("garage.compare_with", [Tr.t("part." + now) if now != "" else Tr.t("garage.empty")]), 12, GarageStyle.DIM))
	var dd: Dictionary = GarageShop.delta(scr.stats({"install_top": String(d.id)}), scr.stats({}))
	GarageSheet.delta_line(box, "weight", Tr.t("garage.mass"), float(dd["mass"]), "%+.0f kg", true)
	GarageSheet.delta_line(box, "gauge", Tr.t("garage.zero100"), float(dd["zero100"]), "%+.1f s", true)
	GarageSheet.delta_line(box, "trophy", Tr.t("garage.destaque"), float(dd["rating"]), "%+.0f", false)


## Ficha vazia da Segunda parte do teto: por que os deques do 2o nivel nao estao na lista (sem deque, deque que nao
## aguenta outro em cima, nenhum cabe). Com deques na lista, nada a dizer.
static func empty_note(box: VBoxContainer, gs: Node) -> void:
	if not candidates(gs).is_empty():
		return
	var low: String = gs.installed_id(DeckStack.LOWER_SLOT)
	var key: String = "garage.stack_need_deck"
	if low != "" and gs.part(low) != null:
		key = "garage.stack_none" if DeckStack.accepts_top(gs.part(low).accessory_id) else "garage.stack_no_base"
	GarageSheet.note(box, Tr.t(key)).name = "StackHint"
