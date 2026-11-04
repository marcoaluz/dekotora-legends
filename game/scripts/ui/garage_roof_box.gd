class_name GarageRoofBox
extends RefCounted
## T-282: ficha da "Segunda parte do teto" (bau ou cilindro): POR CIMA / POR BAIXO do deque. Peca que o jogador ainda nao
## tem: o botao mostra no caminhao como fica (previa, GaragePreview.pos_override), sem comprar. Peca comprada: a escolha
## fica salva (GameState.set_part_pos, gratis). Sem deque instalado a peca fica no teto (a escolha vale quando houver deque).


static func build(box: VBoxContainer, scr: Node, d: PartDef) -> void:
	var gs: Node = scr.gs
	var id: String = String(d.id)
	var owned: bool = gs.owns(id)
	var cur: String = RoofBox.pos_of(gs.part_style(id))
	if not owned:
		cur = scr.preview.pos_override if scr.preview.part_id == id and scr.preview.pos_override != "" else RoofBox.POS_TOP
	var deck_id: String = gs.installed_id(DeckStack.LOWER_SLOT)
	var data: Dictionary = gs.truck_sockets()
	var deck_acc: String = gs.part(deck_id).accessory_id if deck_id != "" and gs.part(deck_id) != null else ""
	var can_top: bool = deck_acc == "" or RoofBox.top_ok(data, deck_acc, d.accessory_id)
	var can_under: bool = deck_acc == "" or RoofBox.under_ok(data, deck_acc, d.accessory_id)
	box.add_child(GarageStyle.text(Tr.t("garage.roof_pos"), 13, GarageStyle.GOLD))
	var row := HBoxContainer.new()
	row.name = "RoofPos"
	row.add_theme_constant_override("separation", 4)
	box.add_child(row)
	for key in RoofBox.POSITIONS:
		var b: Button = GarageShop.small_button(Tr.t("garage.roof_pos." + key) + (" ✔" if key == cur else ""), 100)
		b.name = "Pos_" + key
		b.disabled = key == cur or (key == RoofBox.POS_TOP and not can_top) or (key == RoofBox.POS_UNDER and not can_under)
		b.pressed.connect(func() -> void: pick(scr, id, key))
		row.add_child(b)
	var note: String = ""
	if deck_acc == "":
		note = Tr.t("garage.roof_pos.no_deck")
	elif not can_top:
		note = Tr.t("garage.roof_pos.top_off")
	if note != "":
		box.add_child(GarageStyle.text(note, 11, GarageStyle.DIM))


## Escolhe a posicao: comprada = salva no perfil; nao comprada = previa no caminhao (antes de comprar).
static func pick(scr: Node, id: String, key: String) -> void:
	var gs: Node = scr.gs
	AudioBus.play_ui("ui_select")
	if gs.owns(id):
		gs.set_part_pos(id, key)
		if gs.installed_id(RoofBox.SLOT) != id:
			scr.preview_part(id)
		return
	scr.preview.set_part(id)
	scr.preview.pos_override = key
	scr.preview_part(id)
