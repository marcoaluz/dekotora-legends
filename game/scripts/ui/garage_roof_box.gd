class_name GarageRoofBox
extends RefCounted
## T-282: ficha da "Segunda parte do teto" (bau ou cilindro): POR CIMA / POR BAIXO do deque. Peca que o jogador ainda nao
## tem: o botao mostra no caminhao como fica (previa, GaragePreview.pos_override), sem comprar. Peca comprada: a escolha
## fica salva (GameState.set_part_pos, gratis). Sem deque instalado a peca fica no teto (a escolha vale quando houver deque).
## T-450 (Marco: "quando coloco POR CIMA ele nao faz nada"): o botao aceso e a posicao DE FATO no caminhao (RoofBox.arrange),
## nao a pedida; a posicao que nao cabe com o deque instalado fica apagada mas clicavel e explica o motivo (aviso na tela
## e linha na ficha). Nunca falha calado.


## Deque frontal instalado (id do acessorio, "" sem deque) e dados do caminhao.
static func _deck(gs: Node) -> String:
	var deck_id: String = gs.installed_id(DeckStack.LOWER_SLOT)
	return gs.part(deck_id).accessory_id if deck_id != "" and gs.part(deck_id) != null else ""


## Posicao pedida (perfil ou previa) da peca `id`.
static func wanted(scr: Node, id: String) -> String:
	if scr.gs.owns(id):
		return RoofBox.pos_of(scr.gs.part_style(id))
	return scr.preview.pos_override if scr.preview.part_id == id and scr.preview.pos_override != "" else RoofBox.POS_TOP


## Posicao que vale de fato com o deque instalado (a pedida, ou a outra se a pedida nao cabe).
static func effective(gs: Node, d: PartDef, want: String) -> String:
	var deck_acc: String = _deck(gs)
	if deck_acc == "":
		return want
	var arr: Dictionary = RoofBox.arrange(gs.truck_sockets(), deck_acc, d.accessory_id, want)
	return String(arr.get("pos", want))


## Texto do motivo da posicao `pos` nao valer ("" = vale). Cita o deque instalado.
static func reason(gs: Node, d: PartDef, pos: String) -> String:
	var deck_acc: String = _deck(gs)
	var why: String = RoofBox.why_not(gs.truck_sockets(), deck_acc, d.accessory_id, pos)
	if why == "" or why == "no_deck":
		return ""
	var deck: PartDef = gs.part(gs.installed_id(DeckStack.LOWER_SLOT))
	var deck_name: String = Tr.t(deck.display_key) if deck != null else ""
	return Tr.t("garage.roof_pos.why." + why, [Tr.t("garage.roof_pos." + pos), deck_name])


static func build(box: VBoxContainer, scr: Node, d: PartDef) -> void:
	var gs: Node = scr.gs
	var id: String = String(d.id)
	var want: String = wanted(scr, id)
	var has_deck: bool = _deck(gs) != ""
	var now: String = effective(gs, d, want)
	box.add_child(GarageKit.engraved(Tr.t("garage.roof_pos"), "", 11))
	var row := HBoxContainer.new()
	row.name = "RoofPos"
	row.add_theme_constant_override("separation", 4)
	box.add_child(row)
	for key in RoofBox.POSITIONS:
		var b: Button = GarageKeys.choice(Tr.t("garage.roof_pos." + key), key == now, 80)
		b.name = "Pos_" + key
		b.disabled = key == now                      # (a aceso e o que esta no caminhao)
		var off: String = reason(gs, d, key) if has_deck else ""
		if off != "":
			b.modulate = Color(1, 1, 1, 0.45)          # apagado, mas clicavel: o clique explica o motivo
			b.tooltip_text = off
			b.set_meta("unfit", true)
		b.pressed.connect(func() -> void: pick(scr, id, key))
		row.add_child(b)
	if not has_deck:
		box.add_child(GarageStyle.text(Tr.t("garage.roof_pos.no_deck"), 11, GarageStyle.DIM))
		return
	if want != now:                                  # pediu uma e o caminhao mostra a outra: aviso bem visivel
		var warn: Label = GarageStyle.text(reason(gs, d, want) + " " + Tr.t("garage.roof_pos.now", [Tr.t("garage.roof_pos." + now)]),
				12, GarageStyle.WARN)
		warn.name = "RoofPosWarn"
		box.add_child(warn)
		return
	for key in RoofBox.POSITIONS:
		var why: String = reason(gs, d, key) if key != now else ""
		if why != "":
			box.add_child(GarageStyle.text(why, 11, GarageStyle.DIM))


## Escolhe a posicao: comprada = salva no perfil; nao comprada = previa no caminhao (antes de comprar). Posicao que nao
## cabe com o deque instalado: nada muda e a tela diz por que (T-450). Sem deque: salva e lembra que precisa de um deque.
static func pick(scr: Node, id: String, key: String) -> void:
	var gs: Node = scr.gs
	var d: PartDef = gs.part(id)
	var why: String = reason(gs, d, key) if d != null else ""
	if why != "":
		AudioBus.play_ui("ui_error")
		scr.flash(why)
		return
	AudioBus.play_ui("ui_select")
	if _deck(gs) == "":
		scr.flash(Tr.t("garage.roof_pos.no_deck"))
	if gs.owns(id):
		gs.set_part_pos(id, key)
		if gs.installed_id(RoofBox.SLOT) != id:
			scr.preview_part(id)
		return
	scr.preview.set_part(id)
	scr.preview.pos_override = key
	scr.preview_part(id)
