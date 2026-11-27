class_name FreightMarketLayout
extends RefCounted
## T-518: the fixed parts of the FREIGHT MARKET screen (FreightMarket), split out of it to keep the screen script short:
## the title band with the wooden plates (truck, money, Fame, fuel), the left steel plate (ROTAS DE FRETE: count and the
## touch list) and the right steel plate (the freight sheet scroll + the foot with ACEITAR). Only builds nodes; the pieces
## go into `ui` (FreightMarket.ui) under the same keys as before.


static func header(gs: Node, ui: Dictionary) -> HBoxContainer:
	var head := HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(GarageKitBars.title(Tr.t("market.title").to_upper(), "coin"))
	head.add_child(UiKit.spacer())
	var chips := HBoxContainer.new()
	chips.name = "Chips"
	chips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chips.add_theme_constant_override("separation", 6)
	chips.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var body: String = Tr.t("body." + String(gs.profile.get("body", "base")))
	chips.add_child(GarageKitBars.plate("truck", "cargo", Tr.t("market.truck"), "%s · %s %d t" % [body, Tr.t("market.capacity"), roundi(gs.capacity_t())], KitPalette.CHROME))
	chips.add_child(GarageKitBars.plate("money", "coin", Tr.t("garage.money"), Tr.yen(gs.money()), KitPalette.GOLD))
	chips.add_child(GarageKitBars.plate("fame", "star", Tr.t("garage.fame"), str(gs.fame()), KitPalette.CHROME))
	var fuel: Control = EcoUi.fuel_plate(gs)             # T-434: combustivel (so com o interruptor)
	if fuel != null:
		chips.add_child(fuel)
	head.add_child(chips)
	ui["chips"] = chips
	return head


## Left steel plate: QUADRO DE FRETES (engraved) + count, a groove, the labels in a touch list.
static func board_plate(ui: Dictionary) -> PanelContainer:
	var plate: PanelContainer = GarageKit.plate(8)
	plate.name = "Board"
	plate.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	plate.size_flags_stretch_ratio = 1.9
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	plate.add_child(v)
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(GarageKit.engraved(Tr.t("market.routes"), "cargo"))
	top.add_child(UiKit.spacer())
	var count: Label = KitPalette.label("", KitPalette.mono(), 12, KitPalette.TEXT_DIM)
	count.name = "Count"
	count.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(count)
	v.add_child(top)
	v.add_child(GarageKit.groove())
	var scroll := TouchScroll.new()                    # rola arrastando sobre as etiquetas (T-165/T-177)
	scroll.name = "BoardScroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	var list := VBoxContainer.new()
	list.name = "BoardList"
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 9)
	scroll.add_child(list)
	ui.merge({"left_panel": plate, "list": list, "scroll": scroll, "count": count})
	return plate


## Right steel plate: the freight sheet of the chosen contract (filled by FreightSheet on every choice).
static func sheet_plate(ui: Dictionary) -> PanelContainer:
	var plate: PanelContainer = GarageKit.plate(8)
	plate.name = "SheetPlate"
	plate.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	plate.size_flags_stretch_ratio = 1.0
	plate.custom_minimum_size = Vector2(286, 0)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 8)
	plate.add_child(outer)
	var scroll := TouchScroll.new()                    # a long rival line scrolls here instead of pushing the screen
	scroll.name = "SheetScroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)
	var v := VBoxContainer.new()
	v.name = "SheetBox"
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 7)
	scroll.add_child(v)
	var foot := VBoxContainer.new()                    # ACEITAR at the bottom, where the thumb is
	foot.name = "SheetFoot"
	outer.add_child(foot)
	ui.merge({"right_panel": plate, "sheet": v, "sheet_scroll": scroll, "sheet_foot": foot})
	return plate
