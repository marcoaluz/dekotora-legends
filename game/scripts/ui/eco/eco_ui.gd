class_name EcoUi
extends RefCounted
## T-434: small pieces of interface of the new economy (fuel, truck level, "coming soon" hook buttons). Each one
## returns null / nothing when its switch is off, so the screens stay exactly as before. Texts in i18n (eco.*).


## "4/6" plus "+1 em 12 min" (or "cheio"). {} when fuel is off.
static func fuel_info(gs: Node) -> Dictionary:
	var f: Dictionary = EcoGame.fuel(gs)
	if not bool(f["on"]):
		return {}
	var next: String = Tr.t("eco.fuel_full") if int(f["next_s"]) <= 0 else Tr.t("eco.fuel_next", [EcoGame.wait_text(int(f["next_s"]))])
	return {"value": "%d/%d" % [int(f["amount"]), int(f["tank"])], "next": next, "empty": int(f["amount"]) <= 0,
		"amount": int(f["amount"]), "next_s": int(f["next_s"]), "full_s": int(f["full_s"])}


## Lacquered chip like money/Fame (freight board, garage, Campaign). null when fuel is off.
static func fuel_plate(gs: Node) -> Control:
	var fi: Dictionary = fuel_info(gs)
	if fi.is_empty():
		return null
	var p: PanelContainer = GarageKitBars.plate("fuel", "gauge", Tr.t("eco.fuel"), "%s  %s" % [fi["value"], fi["next"]],
		KitPalette.LED_RED if bool(fi["empty"]) else KitPalette.CHROME)
	p.name = "Chip_fuel"
	return p


## Truck level chip with a LED progress bar to the next level. null when estrelas is off.
static func level_plate(gs: Node) -> Control:
	if not EcoGame.on("estrelas"):
		return null
	var p: EconomyParams = EcoGame.params()
	var dest: int = int(gs.destaque())
	var lv: int = Economy.truck_level(dest, p)
	var txt: String = Tr.t("eco.level_value", [lv, p.level_max, roundi(p.level_gain * float(lv - 1) * 100.0)])
	var plate: PanelContainer = GarageKitBars.plate("level", "laurel", Tr.t("eco.level"), txt, KitPalette.GOLD)
	plate.name = "Chip_level"
	var v: VBoxContainer = (plate.get_child(0) as HBoxContainer).get_child(1) as VBoxContainer
	var bar: LedBar = LedBar.make("", roundi(Economy.level_progress(dest, p) * 100.0), 6)
	bar.name = "LevelBar"
	bar.tooltip_text = Tr.t("eco.level_max") if lv >= p.level_max else Tr.t("eco.level_next", [Economy.level_missing(dest, p), lv + 1])
	v.add_child(bar)
	return plate


## Disabled "coming soon" button of a hook (ad / gems), only when its switch is on. null otherwise.
static func soon_button(source: String, text_key: String, args: Array = []) -> Button:
	if not EcoGame.on("ganchos_anuncio" if source == "ad" else "ganchos_gemas"):
		return null
	var b: Button = UiTheme.button(Tr.t(text_key, args), Vector2(0, 40))
	b.disabled = true                                  # AdProvider / GemProvider are stubs: nothing is granted
	b.name = "Soon_" + source
	b.tooltip_text = Tr.t("eco.soon_hint")
	return b


## Empty tank dialog: when it comes back, WAIT (close) or the free QUICK RACE; ad/gems as "coming soon" (switches).
## Added on top of `parent`; `on_quick` opens the quick race. Returns the dialog (tests).
static func fuel_notice(parent: Node, gs: Node, on_quick: Callable) -> Control:
	var fi: Dictionary = fuel_info(gs)
	var dim := ColorRect.new()
	dim.name = "FuelNotice"
	dim.color = Color(0, 0, 0, 0.6)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	parent.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	dim.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiTheme.box(Color("#1b1414"), KitPalette.GOLD, 2, 8, 16))
	panel.custom_minimum_size = Vector2(420, 0)
	center.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)
	v.add_child(UiTheme.label(Tr.t("eco.fuel_empty_title"), 22, KitPalette.LED_RED))
	var msg: Label = UiTheme.label(Tr.t("eco.fuel_empty_text", [EcoGame.wait_text(int(fi.get("next_s", 0))),
		EcoGame.wait_text(int(fi.get("full_s", 0)))]), 15)
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg.custom_minimum_size = Vector2(380, 0)
	v.add_child(msg)
	var quick: Button = UiTheme.button(Tr.t("eco.quick_free"), Vector2(0, 46))
	quick.name = "Quick"
	quick.pressed.connect(func() -> void:
		dim.queue_free()
		on_quick.call())
	v.add_child(quick)
	var wait: Button = UiTheme.button(Tr.t("eco.wait"), Vector2(0, 46))
	wait.name = "Wait"
	wait.pressed.connect(dim.queue_free)
	v.add_child(wait)
	for src in ["ad", "gems"]:
		var b: Button = soon_button(src, "eco.refuel_" + src)
		if b != null:
			v.add_child(b)
	wait.grab_focus.call_deferred()
	return dim
