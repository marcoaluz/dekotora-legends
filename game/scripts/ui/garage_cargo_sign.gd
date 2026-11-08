class_name GarageCargoSign
extends RefCounted
## T-339: ficha das "Placas do teto da carga": onde a placa aparece no teto do bau (FRENTE / TRAS / AS DUAS). Peca que o
## jogador ainda nao tem: o botao mostra no caminhao como fica (previa, GaragePreview.pos_override), sem comprar; "COMPRAR E
## INSTALAR" compra ja na posicao vista (garage_screen.buy_install). Peca comprada: a escolha fica salva
## (GameState.set_part_pos, gratis).

const ORDER: Array[String] = ["front", "rear", "both"]


static func build(box: VBoxContainer, scr: Node, d: PartDef) -> void:
	var gs: Node = scr.gs
	var id: String = String(d.id)
	var cur: String = CargoSign.pos_of(gs.part_style(id))
	if not gs.owns(id):
		cur = scr.preview.pos_override if scr.preview.part_id == id and scr.preview.pos_override in CargoSign.POSITIONS \
				else CargoSign.POS_BOTH
	box.add_child(GarageKit.engraved(Tr.t("garage.sign_pos"), "", 11))
	var row := HBoxContainer.new()
	row.name = "SignPos"
	row.add_theme_constant_override("separation", 4)
	box.add_child(row)
	for key in ORDER:
		var b: Button = GarageKeys.choice(Tr.t("garage.sign_pos." + key), key == cur, 70)
		b.name = "Pos_" + key
		b.disabled = key == cur
		b.pressed.connect(func() -> void: pick(scr, id, key))
		row.add_child(b)
	box.add_child(GarageStyle.text(Tr.t("garage.sign_pos.note"), 11, GarageStyle.DIM))


## Escolhe a posicao: comprada = salva no perfil; nao comprada = previa no caminhao (antes de comprar).
static func pick(scr: Node, id: String, key: String) -> void:
	var gs: Node = scr.gs
	AudioBus.play_ui("ui_select")
	if gs.owns(id):
		gs.set_part_pos(id, key)
		if gs.installed_id(CargoSign.SLOT) != id:
			scr.preview_part(id)
		return
	scr.preview.set_part(id)
	scr.preview.pos_override = key
	scr.preview_part(id)
