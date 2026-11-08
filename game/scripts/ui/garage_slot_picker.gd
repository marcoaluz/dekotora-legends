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
		var grid := GridContainer.new()
		grid.name = "SlotList"
		grid.columns = 2
		grid.add_theme_constant_override("h_separation", 4)
		grid.add_theme_constant_override("v_separation", 3)
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var sc := TouchScroll.new()                    # T-333: rola sozinha quando nao cabe (nunca empurra a tela)
		sc.name = "SlotListScroll"
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		sc.add_child(grid)
		fixed.add_child(sc)
		var room := func() -> void: _fit_list(scr, sc, grid)
		grid.minimum_size_changed.connect(room)
		sc.resized.connect(room)
		var vp: Viewport = fixed.get_viewport()             # janela redimensionada / celular girado: recalcula
		if vp != null:
			vp.size_changed.connect(room)
			sc.tree_exiting.connect(func() -> void:
				if vp.size_changed.is_connected(room):
					vp.size_changed.disconnect(room))
		room.call()
		for slot in slots:
			var inst: String = gs.installed_id(slot)
			var b: Button = GarageStyle.chip_button(Tr.t("slot." + slot), "circle-check" if inst != "" else "", slot == cur, 26)
			b.name = "Slot_" + slot
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			GarageKeys.fit(b, 11, 10, true)              # T-333: nome comprido quebra em 2 linhas (nao corta)
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.tooltip_text = "%s: %s" % [Tr.t("slot." + slot), Tr.t("part." + inst) if inst != "" else Tr.t("garage.empty")]
			if inst != "":                                 # encaixe com peca instalada: visto verde (LED do kit)
				b.add_theme_color_override("icon_normal_color", KitPalette.LED_GREEN)
				b.add_theme_color_override("icon_focus_color", KitPalette.LED_GREEN)
			b.pressed.connect(func() -> void: scr._pick_slot(slot, true))
			grid.add_child(b)
		fixed.add_child(GarageKit.groove())
	if cur != "":
		var holder := VBoxContainer.new()
		holder.name = "SlotCards"
		left.add_child(holder)
		scr.shop.build_slot_cards(holder, cur, scr._sel, scr._select, scr._focus_primary)
		if cur == RoofBox.SLOT:                            # T-338: o 2o nivel do deque (outro deque em cima) mora aqui
			holder.add_child(GarageKit.groove())
			GarageDeckStack.build(holder, gs, scr.flash)


## Altura da lista de encaixes: a da grade, mas nunca mais que o espaco que sobra na placa da esquerda (o resto da
## coluna continua com a altura dela). Assim a lista nunca empurra a barra de baixo para fora da tela (nome longo,
## ingles, 2 linhas); quando nao cabe, a lista rola com o dedo/roda.
static func _fit_list(scr: Node, sc: ScrollContainer, grid: Control) -> void:
	if not is_instance_valid(sc) or not is_instance_valid(grid) or not sc.is_inside_tree():
		return
	var panel: Control = scr._ui["left_panel"]
	var column: Control = panel.get_child(0) as Control
	var mid: Control = scr._ui["mid"]
	var screen: Control = mid.get_parent() as Control             # coluna da tela: barra de cima, meio, barra de baixo
	var bars: float = screen.get_combined_minimum_size().y - mid.get_combined_minimum_size().y
	var inner: float = panel.get_viewport_rect().size.y - 16.0 - bars - 30.0   # o que a TELA deixa (nao o tamanho de agora)
	var others: float = column.get_combined_minimum_size().y - sc.custom_minimum_size.y
	var want: float = grid.get_combined_minimum_size().y
	var h: float = want if inner <= 40.0 else clampf(inner - others - 4.0, minf(want, 56.0), want)
	if absf(sc.custom_minimum_size.y - h) > 0.5:
		sc.custom_minimum_size.y = h
