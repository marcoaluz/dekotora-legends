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


## Empty tank dialog (T-466: a DialogoDekotora): when it comes back, WAIT (close; also Esc / Back) or the free QUICK
## RACE; ad/gems as "coming soon" (switches, disabled keys). Over `parent`; `on_quick` opens the quick race.
## Returns the dialog (tests): answers "quick" or "wait".
static func fuel_notice(parent: Node, gs: Node, on_quick: Callable) -> DialogoDekotora:
	var fi: Dictionary = fuel_info(gs)
	var btns: Array = [{"id": "quick", "texto": Tr.t("eco.quick_free"), "estilo": "primario", "nome": "Quick"},
		{"id": "wait", "texto": Tr.t("eco.wait"), "estilo": "cancelar", "nome": "Wait"}]
	for src in ["ad", "gems"]:                         # same switches as soon_button (nothing is granted)
		if EcoGame.on("ganchos_anuncio" if src == "ad" else "ganchos_gemas"):
			btns.append({"id": "soon_" + src, "texto": Tr.t("eco.refuel_" + src), "estilo": "secundario",
				"nome": "Soon_" + src, "desligado": true, "dica": Tr.t("eco.soon_hint")})
	var dlg: DialogoDekotora = Dialogos.mostrar({"nome": "FuelNotice", "pai": parent, "titulo": Tr.t("eco.fuel_empty_title"),
		"texto": Tr.t("eco.fuel_empty_text", [EcoGame.wait_text(int(fi.get("next_s", 0))), EcoGame.wait_text(int(fi.get("full_s", 0)))]),
		"icone": "gauge", "tom": "perigo", "botoes": btns, "cancelar": "wait", "foco": "wait", "vertical": true})
	dlg.answered.connect(func(id: String) -> void:
		if id == "quick":
			on_quick.call())
	return dlg
