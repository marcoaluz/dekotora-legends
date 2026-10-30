class_name GarageSlotPicker
extends RefCounted
## DECORACAO > lugar do caminhao (T-271): seletor compacto do encaixe (anterior / nome + lista / proximo) e os cartoes
## do encaixe aberto, na lista da esquerda. `scr` = tela da garagem (garage_screen.gd).

## Lugar do caminhao: seletor compacto do encaixe (anterior / nome + lista / proximo) e os cartoes do encaixe aberto.
## A lista de encaixes abre logo embaixo (sem janela) ao tocar no nome; escolher um fecha a lista.
static func build(scr: Node) -> void:
	var gs: Node = scr.gs
	var left: VBoxContainer = scr._left
	var fixed: VBoxContainer = scr._ui["left_fixed"]
	var cur: String = scr._slot
	var sub: String = scr._sub
	scr.shop.cards.clear()
	var slots: Array[String] = GarageCategories.slots_of(gs, sub)
	if slots.is_empty():
		return
	var i: int = slots.find(cur)
	var row := HBoxContainer.new()
	row.name = "SlotPicker"
	row.add_theme_constant_override("separation", 4)
	fixed.add_child(row)
	var many: bool = slots.size() > 1
	var prev: Button = GarageStyle.chip_button("", "chevron-left", false, 32)
	prev.name = "SlotPrev"
	prev.disabled = not many
	prev.pressed.connect(func() -> void: scr._pick_slot(slots[(maxi(i, 0) - 1 + slots.size()) % slots.size()], true))
	row.add_child(prev)
	var title: String = Tr.t("slot." + cur) if cur != "" else Tr.t("garage.pick_slot")
	if many and i >= 0:
		title += "  (%d/%d)" % [i + 1, slots.size()]
	var nb: Button = GarageStyle.chip_button(title, "chevron_up" if scr._slot_list else "chevron_down", true, 32)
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
	var nx: Button = GarageStyle.chip_button("", "chevron_right", false, 32)
	nx.name = "SlotNext"
	nx.disabled = not many
	nx.pressed.connect(func() -> void: scr._pick_slot(slots[(i + 1) % slots.size()], true))
	row.add_child(nx)
	if many and (scr._slot_list or cur == ""):
		var grid := GridContainer.new()
		grid.name = "SlotList"
		grid.columns = 2
		grid.add_theme_constant_override("h_separation", 4)
		grid.add_theme_constant_override("v_separation", 4)
		fixed.add_child(grid)
		for slot in slots:
			var inst: String = gs.installed_id(slot)
			var b: Button = GarageStyle.chip_button(Tr.t("slot." + slot), "circle-check" if inst != "" else "", slot == cur, 30)
			b.name = "Slot_" + slot
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.tooltip_text = "%s: %s" % [Tr.t("slot." + slot), Tr.t("part." + inst) if inst != "" else Tr.t("garage.empty")]
			if inst != "":
				b.add_theme_color_override("icon_normal_color", GarageStyle.PINK)
			b.pressed.connect(func() -> void: scr._pick_slot(slot, true))
			grid.add_child(b)
		fixed.add_child(UiKit.divider())
	if cur != "":
		var holder := VBoxContainer.new()
		holder.name = "SlotCards"
		left.add_child(holder)
		scr.shop.build_slot_cards(holder, cur, scr._sel, scr._select, scr._focus_primary)
