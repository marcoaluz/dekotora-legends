class_name GarageSheet
extends RefCounted
## Ficha UNICA do painel direito da garagem (T-271): o item escolhido na lista da esquerda, com miniatura, nome,
## categoria, raridade, numeros reais (PartDef / GameState.preview), comparacao com o que esta instalado, preco e as
## acoes (comprar, instalar, remover, vender, pre-visualizar). So mostra o que existe nos dados; nada inventado.
## `scr` = tela da garagem (garage_screen.gd): gs, shop, preview, stats(), preview_part(), end_preview(), flash().
## Modelo, cabine, mecanica e reparo: GarageSheetMore.


## Cabecalho: miniatura grande, nome, linha da categoria e raridade.
static func header(box: VBoxContainer, kind: String, thumb: String, fallback: String, title: String, sub: String,
		rarity: Variant = null, dim: bool = false) -> void:
	box.add_child(PartThumbs.frame(kind, thumb, fallback, 88.0 if PartThumbs.has(kind, thumb) else 52.0, dim))
	var nm: Label = UiKit.heading(title, 18, GarageStyle.TEXT)
	nm.name = "SheetName"
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nm.custom_minimum_size = Vector2(60, 0)
	box.add_child(nm)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)
	var cat: Label = GarageStyle.text(sub, 11, GarageStyle.DIM)
	cat.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(cat)
	if rarity != null:
		var rt: Label = GarageStyle.rarity_tag(String(rarity), 10)
		rt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(rt)


static func stat(box: Control, icon_name: String, label: String, value: String, col: Color = GarageStyle.TEXT) -> HBoxContainer:
	var h: HBoxContainer = UiKit.stat_line(icon_name, label, value, col)
	box.add_child(h)
	return h


static func section(box: VBoxContainer, key: String) -> void:
	box.add_child(UiKit.divider())
	box.add_child(GarageStyle.caption(Tr.t(key), GarageStyle.DIM, 10))


static func primary(box: Control, text: String, icon_name: String = "") -> Button:
	var b: Button = UiKit.primary_button(text, icon_name, Vector2(0, 36))
	b.name = "Primary"
	b.add_theme_font_size_override("font_size", 14)
	b.add_theme_stylebox_override("normal", GarageStyle.box(GarageStyle.PINK.darkened(0.12), Color(0, 0, 0, 0), 0, 8, 10))
	b.add_theme_stylebox_override("hover", GarageStyle.box(GarageStyle.PINK, Color(1, 1, 1, 0.5), 1, 8, 10))
	b.clip_text = true
	box.add_child(b)
	return b


static func secondary(box: Control, text: String, icon_name: String = "") -> Button:
	var b: Button = GarageShop.small_button(text)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.clip_text = true
	b.add_theme_font_size_override("font_size", 13)
	if icon_name != "":
		b.icon = UiKit.icon(icon_name)
		b.add_theme_constant_override("icon_max_width", 14)
	b.add_theme_stylebox_override("normal", GarageStyle.box(Color(GarageStyle.PANEL2, 1.0), GarageStyle.EDGE, 1, 8, 8))
	box.add_child(b)
	return b


static func reason(box: Control, text: String) -> void:
	if text != "":
		var l: Label = GarageStyle.text(text, 12, GarageStyle.BAD)
		l.name = "Reason"
		box.add_child(l)


## Linha de diferenca (+/-) com cor: `good_when_negative` = menor e melhor (0-100 km/h).
static func delta_line(box: Control, icon_name: String, label: String, v: float, fmt: String, good_when_negative: bool) -> void:
	var col: Color = GarageStyle.DIM
	if absf(v) > 0.0001:
		col = UiTheme.GOOD if (v < 0.0) == good_when_negative else GarageStyle.BAD
	stat(box, icon_name, label, fmt % v, col)


# ---------------------------------------------------------------- peca

static func part(box: VBoxContainer, scr: Node, d: PartDef) -> void:
	var gs: Node = scr.gs
	var id: String = String(d.id)
	var st: int = scr.shop.part_state(d)
	var slot: String = String(d.slot)
	var area: String = GarageCategories.sub_of_slot(slot)
	header(box, "parts", id, area, Tr.t("part." + id), "%s · %s" % [Tr.t("slot." + slot), Tr.t("garage.cat." + area)],
			String(d.rarity), st == GarageCards.State.LOCKED or st == GarageCards.State.UNFIT)
	box.add_child(GarageCards.status_line(st, d.price, d.fame_required))
	if scr.preview.part_id == id:
		var pv: Label = GarageStyle.text("◉ " + Tr.t("garage.preview_hint"), 12, GaragePreviewUi.PREVIEW_COLOR)
		pv.name = "PreviewNote"
		box.add_child(pv)
	section(box, "garage.sheet_actions")
	_part_actions(box, scr, d, st)
	if slot == RoofBox.SLOT:                                # T-282: POR CIMA / POR BAIXO do deque (ve antes de comprar)
		GarageRoofBox.build(box, scr, d)
	if GateFit.SLOTS.has(slot):                             # T-283: imagem/cor de cada tampa da graneleira/lona
		GarageGate.build(box, scr, d)
	section(box, "garage.sheet_data")
	stat(box, "weight", Tr.t("garage.weight"), "%d kg" % int(d.weight_kg))
	stat(box, "shield", Tr.t("garage.durability"), "—" if d.durability <= 0.0 else str(int(d.durability)))
	stat(box, "trophy", Tr.t("garage.destaque"), "+%d" % d.fame, GarageStyle.PINK.lightened(0.3))
	stat(box, "map-pin", Tr.t("garage.protects"), _zones(d))
	if d.fame_required > 0:
		stat(box, "star", Tr.t("garage.fame_needed"), str(d.fame_required), GarageStyle.BAD if gs.fame() < d.fame_required else GarageStyle.TEXT)
	if d.fame_min > 0:
		stat(box, "star", Tr.t("garage.fame_suggested"), str(d.fame_min), GarageStyle.DIM)
	if st != GarageCards.State.INSTALLED:
		_compare(box, scr, d)
	_notes(box, gs, d, slot)
	if slot == DeckStack.LOWER_SLOT and st == GarageCards.State.INSTALLED:   # T-215: deque de 2 niveis
		GarageDeckStack.build(box, gs, scr.flash)
	GarageDecoStyle.build(box, gs, d, scr.flash)            # T-211: cor L/R, luzes e letreiro (peca comprada)


static func _zones(d: PartDef) -> String:
	if d.durability <= 0.0 or d.zones.is_empty():
		return Tr.t("garage.no_protection")
	var names: PackedStringArray = []
	for z in d.zones:
		names.append(Tr.t("zone." + String(z)))
	return ", ".join(names)


## Comparacao com a peca instalada no mesmo encaixe (ou com o encaixe vazio).
static func _compare(box: VBoxContainer, scr: Node, d: PartDef) -> void:
	var cur: String = scr.gs.installed_id(String(d.slot))
	section(box, "garage.sheet_compare")
	box.add_child(GarageStyle.text(Tr.t("garage.compare_with", [Tr.t("part." + cur) if cur != "" else Tr.t("garage.empty")]), 11, GarageStyle.DIM))
	var dd: Dictionary = GarageShop.delta(scr.stats({"install": String(d.id)}), scr.stats({}))
	delta_line(box, "weight", Tr.t("garage.mass"), float(dd["mass"]), "%+.0f kg", true)
	delta_line(box, "gauge", Tr.t("garage.zero100"), float(dd["zero100"]), "%+.1f s", true)
	delta_line(box, "trophy", Tr.t("garage.destaque"), float(dd["rating"]), "%+.0f", false)


static func _notes(box: VBoxContainer, gs: Node, d: PartDef, slot: String) -> void:
	if not gs.part_fits_truck(d) and gs.owns(String(d.id)):   # T-231/T-232/T-234: so em bau fechado / sem lugar da buzina
		var key: String = PartRules.reason_key(d, String(gs.profile.get("body", "base")), String(gs.profile.get("cab", "")),
				gs.profile["installed"] as Dictionary)
		reason(box, Tr.t("garage.no_horn_spot" if slot == "horn" else "garage.box_only" if key == "reason.unfit_box" else "garage.unfit_kept"))
	if not PartRules.conflicts_of(slot).is_empty():        # T-272 etapa 3 (P9): grade x frisos frontais
		box.add_child(GarageStyle.text(Tr.t("garage.exclusive_" + slot), 11, GarageStyle.DIM))
	if slot == "mural":                                    # T-232: cada mural tem um desenho em cada lado
		box.add_child(GarageStyle.text(Tr.t("garage.paint_both_sides"), 11, GarageStyle.DIM))


static func _part_actions(box: VBoxContainer, scr: Node, d: PartDef, st: int) -> void:
	var gs: Node = scr.gs
	var id: String = String(d.id)
	if not gs.owns(id):
		var why: String = gs.can_buy(d)
		var b: Button = primary(box, Tr.t("garage.buy_install"), "check")   # o preco esta na linha de estado, logo acima
		b.disabled = why != ""
		b.pressed.connect(func() -> void: scr.buy_install(id))
		reason(box, why)
		var only: Button = secondary(box, Tr.t("garage.buy_only"), "package")
		only.name = "BuyOnly"
		only.disabled = why != ""
		only.pressed.connect(func() -> void: scr.shop.buy_only(d))
	elif st != GarageCards.State.INSTALLED:
		var bi: Button = primary(box, Tr.t("garage.install"), "check")
		bi.disabled = gs.can_install(id) != ""                # T-272 etapa 3: mesma regra do GameState/servidor
		bi.pressed.connect(func() -> void:
			AudioBus.play_ui("ui_select")
			gs.install(id))
	if st != GarageCards.State.INSTALLED:                   # T-272 etapa 3 (P9): avisa o que sai ao instalar (grade x frisos)
		for s in PartRules.conflicts_of(String(d.slot)):
			if gs.installed_id(String(s)) != "":
				var sw: Label = GarageStyle.text(Tr.t("garage.exclusive_swap", [Tr.t("part." + gs.installed_id(String(s)))]), 11, GarageStyle.CYAN)
				sw.name = "ExclusiveSwap"
				box.add_child(sw)
		if String(d.slot) in ["front_bumper", "front_lip"] and gs.installed_id("aux_lights") != "":   # T-272 e4a (P14); T-281: extensao
			var inst: Dictionary = (gs.profile["installed"] as Dictionary).duplicate()
			inst[String(d.slot)] = id
			if not PartRules.drop_dependents(inst, String(gs.profile.get("body", "base")), String(gs.profile.get("cab", ""))).is_empty():
				var ad: Label = GarageStyle.text(Tr.t("garage.aux_drop"), 11, GarageStyle.CYAN)
				ad.name = "AuxDrop"
				box.add_child(ad)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	box.add_child(row)
	if scr.preview.part_id == id:
		var back: Button = secondary(row, Tr.t("garage.preview_back"), "rotate-ccw")
		back.name = "PreviewBack"
		back.pressed.connect(func() -> void:
			AudioBus.play_ui("ui_select")
			scr.end_preview())
	elif st != GarageCards.State.INSTALLED:
		var see: Button = secondary(row, Tr.t("garage.preview_show"), "eye")
		see.name = "PreviewShow"
		see.pressed.connect(func() -> void: scr.preview_part(id))
	if st == GarageCards.State.INSTALLED:
		var rm: Button = secondary(row, Tr.t("garage.remove"), "rotate-ccw")
		rm.name = "Remove"
		rm.pressed.connect(func() -> void:
			AudioBus.play_ui("ui_select")
			gs.uninstall(String(d.slot)))
	if gs.owns(id):
		var sell: Button = secondary(box, "%s  +%s" % [Tr.t("garage.sell"), Tr.yen(int(float(d.price) * 0.5))], "coins")
		sell.name = "Sell"
		sell.pressed.connect(func() -> void:
			AudioBus.play_ui("ui_buy")
			gs.sell(id))


# ---------------------------------------------------------------- sem item escolhido

## Encaixe sem peca escolhida: nome do encaixe, o que esta instalado e a dica.
static func empty_slot(box: VBoxContainer, scr: Node, slot: String) -> void:
	var area: String = GarageCategories.sub_of_slot(slot)
	header(box, "parts", "", area, Tr.t("slot." + slot), Tr.t("garage.cat." + area))
	box.add_child(GarageStyle.text(Tr.t("garage.compare_with", [Tr.t("garage.empty")]), 12, GarageStyle.DIM))
	box.add_child(GarageStyle.text(Tr.t("garage.preview_tap_hint"), 12, GaragePreviewUi.PREVIEW_COLOR))
	deco_summary(box, scr)


## Resumo da decoracao: massa e protecao por zona (o Destaque ja esta na barra de cima).
static func deco_summary(box: VBoxContainer, scr: Node) -> void:
	section(box, "garage.sheet_summary")
	var pv: Dictionary = scr.stats({})
	stat(box, "weight", Tr.t("garage.mass"), "%s kg" % GarageInfoPanel._thousands(roundi(float(pv["mass"]))))
	stat(box, "gauge", Tr.t("garage.zero100"), "%.1f s" % float(pv["zero100"]))
	var prot: Dictionary = scr.gs.zone_protection()
	for z in ["front", "rear", "left", "right"]:
		stat(box, "shield", "%s · %s" % [Tr.t("garage.protection"), Tr.t("zone." + z)], str(roundi(float(prot[z][0]))), GarageStyle.CYAN)


## PINTURA / LUZES / ADESIVOS: o que esta no caminhao agora (cor, padrao das luzes, quantos adesivos).
static func current_style(box: VBoxContainer, scr: Node, sub: String) -> void:
	var gs: Node = scr.gs
	match sub:
		"paint":                                     # T-273: cor da carga e da cabine (o destaque conta a da carga)
			for k in ["body", "cab"]:
				var hex: String = gs.paint_of(String(k)).to_lower()
				var nm: String = hex
				for pp in StyleCatalog.PAINTS:
					if String(pp["hex"]).to_lower() == hex:
						nm = Tr.t("paint." + String(pp["id"]))
				var sw := ColorRect.new()
				sw.name = "Swatch_" + String(k)
				sw.color = Color(hex)
				sw.custom_minimum_size = Vector2(0, 20)
				box.add_child(sw)
				stat(box, "package" if k == "body" else "car_front", Tr.t("garage.paint_part." + String(k)), nm)
			stat(box, "trophy", Tr.t("garage.destaque"), "+%d" % StyleCatalog.paint_points(gs.paint_of("body")), GarageStyle.PINK.lightened(0.3))
		"lights":
			stat(box, "lightbulb", Tr.t("garage.current"), Tr.t(LightPatterns.label_key(String(gs.profile.get("light_pattern", "steady")))))
		"decals":
			var list: Array = gs.profile.get("decals", []) as Array
			stat(box, "sticker", Tr.t("garage.decals"), str(list.size()))
			stat(box, "trophy", Tr.t("garage.destaque"), "+%d" % StyleCatalog.decal_points(list), GarageStyle.PINK.lightened(0.3))


## Cor travada em previa (so ver): nome, Fama que falta, voltar.
static func paint_preview(box: VBoxContainer, scr: Node) -> void:
	var pid: String = ""
	var need: int = 0
	for pp in StyleCatalog.PAINTS:
		if String(pp["hex"]).to_lower() == scr.preview.paint_hex:
			pid = String(pp["id"])
			need = int(pp["fame_required"])
	box.add_child(GarageStyle.caption("◉ " + Tr.t("garage.preview_tag"), GaragePreviewUi.PREVIEW_COLOR, 12))
	var sw := ColorRect.new()
	sw.color = Color(scr.preview.paint_hex)
	sw.custom_minimum_size = Vector2(0, 40)
	box.add_child(sw)
	box.add_child(UiKit.heading(Tr.t("paint." + pid) if pid != "" else scr.preview.paint_hex, 18))
	reason(box, Tr.t("garage.preview_paint_locked", [need]))
	var back: Button = secondary(box, Tr.t("garage.preview_back"), "rotate-ccw")
	back.name = "PreviewBack"
	back.pressed.connect(func() -> void: scr.end_preview())
