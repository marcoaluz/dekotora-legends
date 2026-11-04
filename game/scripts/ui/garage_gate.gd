class_name GarageGate
extends RefCounted
## T-283 (D3): ficha das tampas da graneleira/lona verde: escolher o que aparece em CADA tampa (cor lisa, mural de fabrica
## ou um mural/pintura da traseira que o jogador tem). A peca e gratis; a cor lisa usa as cores L/R da peca.

const COLS: int = 2


static func build(box: VBoxContainer, scr: Node, d: PartDef) -> void:
	var gs: Node = scr.gs
	var id: String = String(d.id)
	var slot: String = String(d.slot)
	var body: String = String(gs.profile.get("body", "base"))
	box.add_child(GarageStyle.text(Tr.t("garage.gate_img"), 13, GarageStyle.GOLD))
	if not gs.owns(id):
		box.add_child(GarageStyle.text(Tr.t("garage.gate_img.get_first"), 11, GarageStyle.DIM))
		return
	var cur: String = GateFit.image_of(gs.part_style(id), body)
	var opts: Array = [["color", Tr.t("garage.gate_img.color")]]
	if GateFit.FACTORY_ART.has(body):
		opts.append(["factory", Tr.t("garage.gate_img.factory")])
	var art_slot: String = String(GateFit.ART_SLOT.get(slot, ""))
	var owned_art: int = 0
	for pd in gs.parts_for_slot(art_slot):
		if gs.owns(String(pd.id)):
			opts.append([String(pd.id), Tr.t("part." + String(pd.id))])
			owned_art += 1
	var grid := GridContainer.new()
	grid.name = "GateImg"
	grid.columns = COLS
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	box.add_child(grid)
	for o in opts:
		var key: String = String(o[0])
		var b: Button = GarageShop.small_button(String(o[1]) + (" ✔" if key == cur else ""), 120)
		b.name = "Img_" + key
		b.clip_text = true
		b.disabled = key == cur
		b.pressed.connect(func() -> void:
			if gs.set_part_img(id, key):
				AudioBus.play_ui("ui_select"))
		grid.add_child(b)
	if owned_art == 0:
		box.add_child(GarageStyle.text(Tr.t("garage.gate_img.buy_art"), 11, GarageStyle.DIM))
