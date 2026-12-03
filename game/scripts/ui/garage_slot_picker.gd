class_name GarageSlotPicker
extends RefCounted
## DECORACAO > lugar do caminhao (T-271): seletor compacto do encaixe (anterior / nome + lista / proximo) e os cartoes
## do encaixe aberto, na lista da esquerda. `scr` = tela da garagem (garage_screen.gd).

## Lugar do caminhao: seletor compacto do encaixe (anterior / nome + lista / proximo) e os cartoes do encaixe aberto.
## A lista de encaixes abre logo embaixo (sem janela) ao tocar no nome, no lugar dos cartoes (T-592); escolher um fecha.
static func build(scr: Node) -> void:
	var gs: Node = scr.gs
	var left: VBoxContainer = scr._left
	var fixed: VBoxContainer = scr._ui["left_fixed"]
	var cur: String = scr._slot
	var sub: String = scr._sub
	scr.shop.cards.clear()
	scr.shop.slot_open = ""
	var slots: Array[String] = GarageCategories.slots_of(gs, sub)
	if slots.is_empty():
		return
	var i: int = slots.find(cur)
	var row := HBoxContainer.new()
	row.name = "SlotPicker"
	row.add_theme_constant_override("separation", 4)
	fixed.add_child(row)
	var many: bool = slots.size() > 1
	var prev: Button = GarageStyle.chip_button("", "chevron-left", false, 28)
	prev.name = "SlotPrev"
	prev.disabled = not many
	prev.pressed.connect(func() -> void: scr._pick_slot(slots[(maxi(i, 0) - 1 + slots.size()) % slots.size()], true))
	row.add_child(prev)
	var title: String = Tr.t("slot." + cur) if cur != "" else Tr.t("garage.pick_slot")
	if many and i >= 0:
		title += "  (%d/%d)" % [i + 1, slots.size()]
	var nb: Button = GarageStyle.chip_button(title, "chevron_up" if scr._slot_list else "chevron_down", true, 28)
	nb.name = "SlotName"
	nb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nb.alignment = HORIZONTAL_ALIGNMENT_LEFT
	nb.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	nb.disabled = not many
	nb.pressed.connect(func() -> void:
		AudioBus.play_ui("ui_select")
		scr._slot_list = not scr._slot_list
		scr._refresh())
	row.add_child(nb)
	var nx: Button = GarageStyle.chip_button("", "chevron_right", false, 28)
	nx.name = "SlotNext"
	nx.disabled = not many
	nx.pressed.connect(func() -> void: scr._pick_slot(slots[(i + 1) % slots.size()], true))
	row.add_child(nx)
	if many and (scr._slot_list or cur == ""):
		_slot_list(scr, left, slots, cur)                 # T-592: a lista ocupa o lugar dos cartoes (nada empurrado)
		return
	if cur != "":
		var holder := VBoxContainer.new()
		holder.name = "SlotCards"
		left.add_child(holder)
		scr.shop.build_slot_cards(holder, cur, scr._sel, scr._select, scr._focus_primary)   # T-352: na Segunda parte do
		                                                   # teto os deques do 2o nivel entram como cartoes normais


## T-592: lista de encaixes aberta = um painel de vidro (o "menu" do seletor) NA AREA DOS CARTOES, logo abaixo do
## seletor fixo, rolando com o dedo como a lista. Antes ela abria na parte fixa e empurrava os cartoes ate sobrar uma
## fresta (prints do celular do Marco). Escolher um encaixe (ou tocar de novo no nome) fecha e os cartoes voltam.
static func _slot_list(scr: Node, left: VBoxContainer, slots: Array[String], cur: String) -> void:
	var gs: Node = scr.gs
	var drop := PanelContainer.new()
	drop.name = "SlotListPanel"
	drop.add_theme_stylebox_override("panel", GarageKit.glass_box(KitPalette.NIGHT).pad(5, 5, 5, 5))
	left.add_child(drop)
	var grid := GridContainer.new()
	grid.name = "SlotList"
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	drop.add_child(grid)
	var h: float = 34.0 if UiScale.compact() else 30.0   # alvo de toque maior no celular
	for slot in slots:
		var inst: String = gs.installed_id(slot)
		var b: Button = GarageStyle.chip_button(Tr.t("slot." + slot), "circle-check" if inst != "" else "", slot == cur, h)
		b.name = "Slot_" + slot
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		GarageKeys.fit(b, 12, 10, true)              # T-333: nome comprido quebra em 2 linhas (nao corta)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.tooltip_text = "%s: %s" % [Tr.t("slot." + slot), Tr.t("part." + inst) if inst != "" else Tr.t("garage.empty")]
		if inst != "":                                 # encaixe com peca instalada: visto verde (LED do kit)
			b.add_theme_color_override("icon_normal_color", KitPalette.LED_GREEN)
			b.add_theme_color_override("icon_focus_color", KitPalette.LED_GREEN)
		b.pressed.connect(func() -> void: scr._pick_slot(slot, true))
		grid.add_child(b)


