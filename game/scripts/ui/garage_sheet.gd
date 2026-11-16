class_name GarageSheet
extends RefCounted
## Ficha UNICA do painel direito da garagem (T-271): o item escolhido na lista da esquerda, com miniatura, nome,
## categoria, raridade, numeros reais (PartDef / GameState.preview), comparacao com o que esta instalado, preco e as
## acoes (comprar, instalar, remover, vender, pre-visualizar). So mostra o que existe nos dados; nada inventado.
## `scr` = tela da garagem (garage_screen.gd): gs, shop, preview, stats(), preview_part(), end_preview(), flash().
## Modelo, cabine, mecanica e reparo: GarageSheetMore.


## Item mostrado agora (o neon acende de novo so quando muda).
static var _item: String = ""
## Brasao de cada secao da ficha (gravada como no resultado: DESEMPENHO, CONDICAO...).
const SECTION_KAMON: Dictionary = {"garage.sheet_actions": "wrench", "garage.sheet_data": "gauge",
	"garage.sheet_compare": "bolt", "garage.sheet_summary": "cargo", "garage.presets.missing_title": "cracked",
	"garage.presets.what": "cargo"}


## Cabecalho (T-333): a miniatura numa vitrine de vidro (com a plaquinha da raridade) e a ETIQUETA DE LOJA de papel
## presa por um clipe, com o nome (SheetName) e a linha da categoria. O preco/estado entra na etiqueta (`price`).
static func header(box: VBoxContainer, kind: String, thumb: String, fallback: String, title: String, sub: String,
		rarity: Variant = null, dim: bool = false) -> void:
	_item = kind + ":" + thumb + ":" + title
	var th: PanelContainer = PartThumbs.frame(kind, thumb, fallback, 88.0 if PartThumbs.has(kind, thumb) else 52.0, dim)
	th.name = "Showcase"
	box.add_child(th)
	if rarity != null:
		var over := HBoxContainer.new()
		over.mouse_filter = Control.MOUSE_FILTER_IGNORE
		over.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		over.add_child(GarageStyle.rarity_tag(String(rarity), 10))
		th.add_child(over)
	box.add_child(GarageKitBars.tag(title, sub))


## Linha de preco/estado na etiqueta do cabecalho (ou a linha de estado comum, sem etiqueta logo acima).
static func price(box: VBoxContainer, st: int, value: int, fame: int, custom: String = "") -> void:
	var last: Node = box.get_child(box.get_child_count() - 1) if box.get_child_count() > 0 else null
	if last is PaperSlip and last.has_meta("kit_tag"):
		GarageKitBars.price_line(last as PaperSlip, _item, st, value, fame, custom)
	else:
		box.add_child(GarageCards.status_line(st, value, fame, custom))


## Linha de numero no vidro do painel (LCD): agrupa as linhas seguidas numa janela so. `icon_name` ficou so na
## assinatura (o painel de LED nao tem icone por linha; o brasao vai no titulo da secao).
static func stat(box: Control, _icon_name: String, label: String, value: String, col: Color = GarageStyle.TEXT) -> BoxContainer:
	var row: BoxContainer = GarageKit.lcd_row(label, value, GarageKit.led_colour(col))
	GarageKit.well_box(box).add_child(row)
	return row


static func section(box: VBoxContainer, key: String) -> void:
	box.add_child(GarageKit.engraved(Tr.t(key), String(SECTION_KAMON.get(key, "wheel"))))


## Acao principal da ficha: o neon da tela (desligado = tubo apagado).
static func primary(box: Control, text: String, _icon_name: String = "") -> Button:
	return GarageKeys.neon(box, text, _item)


## Acao secundaria: tecla de painel com icone de utilidade.
static func secondary(box: Control, text: String, icon_name: String = "") -> Button:
	var b: Button = GarageKeys.key(text, icon_name, false, 34, 14, false)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	GarageKeys.fit(b, 14, 10)
	box.add_child(b)
	return b


## Motivo de nao poder (sem saldo, falta Fama...): lampada vermelha e o texto. O Label se chama "Reason".
static func reason(box: Control, text: String) -> void:
	if text != "":
		var l: Label = GarageKit.lamp_text(box, text, KitPalette.LED_RED, 13, KitPalette.LED_RED.lightened(0.25))
		l.name = "Reason"


## Nota (aviso que nao impede): lampada da cor e o texto. Devolve o Label (o nome fica com quem chama).
static func note(box: Control, text: String, col: Color = KitPalette.TEXT_DIM) -> Label:
	return GarageKit.lamp_text(box, text, col if col != KitPalette.TEXT_DIM else KitPalette.STEEL, 12,
			KitPalette.TEXT if col != KitPalette.TEXT_DIM else KitPalette.TEXT_DIM)


## Linha de diferenca (+/-) com cor: `good_when_negative` = menor e melhor (0-100 km/h).
static func delta_line(box: Control, icon_name: String, label: String, v: float, fmt: String, good_when_negative: bool) -> void:
	var col: Color = GarageStyle.DIM
	if absf(v) > 0.0001:
		col = KitPalette.LED_GREEN if (v < 0.0) == good_when_negative else KitPalette.LED_RED
	stat(box, icon_name, label, fmt % v, col)


# ---------------------------------------------------------------- peca

static func part(box: VBoxContainer, scr: Node, d: PartDef) -> void:
	var gs: Node = scr.gs
	var id: String = String(d.id)
	var st: int = scr.shop.part_state(d)
	var slot: String = String(d.slot)
	var top: bool = GarageDeckStack.is_top_item(String(scr._slot), d)   # T-352: deque do 2o nivel (Segunda parte do teto)
	var shown_slot: String = RoofBox.SLOT if top else slot
	var area: String = GarageCategories.sub_of_slot(shown_slot)
	header(box, "parts", id, area, Tr.t("part." + id), "%s · %s" % [Tr.t("slot." + shown_slot), Tr.t("garage.cat." + area)],
			String(d.rarity), st == GarageCards.State.LOCKED or st == GarageCards.State.UNFIT)
	price(box, st, EcoGame.part_price(d), d.fame_required)   # T-434
	if d.rival_exclusive != "":                             # T-382: peca exclusiva de um rival
		note(box, RivalExclusive.label(d), GarageStyle.GOLD).name = "RivalExclusive"
	var desc_key: String = "part.%s.desc" % id              # T-382: descricao da peca (so as que tem texto)
	if Tr.t(desc_key) != desc_key:
		note(box, Tr.t(desc_key)).name = "PartDesc"
	if slot in PaintFit.GROUP_SLOTS and TarpSkin.takes(String(gs.profile.get("body", "base")), slot) \
			and not (gs.truck_sockets().get("sockets", {}) as Dictionary).has(slot if slot != "mural" else "mural_r"):
		note(box, Tr.t("garage.tarp_art_hint_dump" if String(gs.profile.get("body", "")) == "dump" else "garage.tarp_art_hint")).name = "TarpArtHint"   # T-398: nesta carga a pintura vai na lona
	if scr.preview.part_id == id:
		var pv: Label = note(box, Tr.t("garage.preview_hint"), GaragePreviewUi.PREVIEW_COLOR)
		pv.name = "PreviewNote"
	section(box, "garage.sheet_actions")
	if top:
		GarageDeckStack.actions(box, scr, d, st)
	else:
		_part_actions(box, scr, d, st)
	if ExhaustSound.def_for(id) != null:                    # T-347: escapamento alto com som proprio: OUVIR com esta peca
		var lb: Button = secondary(box, Tr.t("garage.listen"), "volume-2")
		lb.name = "Listen"
		lb.pressed.connect(func() -> void: GarageHorns.preview_engine(gs, {"parts": [{"id": id}]}))
	if slot == RoofBox.SLOT:                                # T-282: POR CIMA / POR BAIXO do deque (ve antes de comprar)
		GarageRoofBox.build(box, scr, d)
	if slot == CargoSign.SLOT:                              # T-339: placa na frente, atras ou nas duas pontas do teto da carga
		GarageCargoSign.build(box, scr, d)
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
		if top:
			GarageDeckStack.compare(box, scr, d)
		else:
			_compare(box, scr, d)
	if top:
		note(box, Tr.t("garage.stack_hint")).name = "StackHint"
	else:
		_notes(box, gs, d, slot)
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
	box.add_child(GarageStyle.text(Tr.t("garage.compare_with", [Tr.t("part." + cur) if cur != "" else Tr.t("garage.empty")]), 12, GarageStyle.DIM))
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
		note(box, Tr.t("garage.exclusive_" + slot))
	if slot == "mural":                                    # T-232: cada mural tem um desenho em cada lado
		note(box, Tr.t("garage.paint_both_sides"))
	var installed: bool = gs.installed_id(slot) == String(d.id)
	if slot == DeckStack.LOWER_SLOT and installed and DeckStack.accepts_top(d.accessory_id):   # T-338: 2o nivel mudou de lugar
		note(box, Tr.t("garage.stack_moved")).name = "StackMoved"
	if slot == RoofBox.SLOT and not installed and gs.stack_ok():   # T-338: o deque de cima sai (2o nivel e um so)
		note(box, Tr.t("garage.stack_swap_box", [Tr.t("part." + gs.top_id())]), KitPalette.LED_AMBER).name = "StackSwap"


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
				var sw: Label = note(box, Tr.t("garage.exclusive_swap", [Tr.t("part." + gs.installed_id(String(s)))]), KitPalette.LED_AMBER)
				sw.name = "ExclusiveSwap"
		if String(d.slot) in ["front_bumper", "front_lip"] and gs.installed_id("aux_lights") != "":   # T-272 e4a (P14); T-281: extensao
			var inst: Dictionary = (gs.profile["installed"] as Dictionary).duplicate()
			inst[String(d.slot)] = id
			if not PartRules.drop_dependents(inst, String(gs.profile.get("body", "base")), String(gs.profile.get("cab", ""))).is_empty():
				var ad: Label = note(box, Tr.t("garage.aux_drop"), KitPalette.LED_AMBER)
				ad.name = "AuxDrop"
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
		var sell: Button = secondary(box, "%s  +%s" % [Tr.t("garage.sell"), Tr.yen(EcoGame.sell_value(gs, d))], "coins")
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
	if slot == RoofBox.SLOT:                              # T-352: por que nao ha deques do 2o nivel na lista (se nao ha)
		GarageDeckStack.empty_note(box, scr.gs)
	note(box, Tr.t("garage.preview_tap_hint"), GaragePreviewUi.PREVIEW_COLOR)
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


## PINTURA / ADESIVOS: o que esta no caminhao agora (cor, quantos adesivos). T-340: LUZES saiu (modo na ficha da peca).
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
				box.add_child(paint_chip("Swatch_" + String(k), Color(hex), 20.0))
				stat(box, "package" if k == "body" else "car_front", Tr.t("garage.paint_part." + String(k)), nm)
			stat(box, "trophy", Tr.t("garage.destaque"), "+%d" % StyleCatalog.paint_points(gs.paint_of("body")), GarageStyle.PINK.lightened(0.3))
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
	note(box, Tr.t("garage.preview_tag"), GaragePreviewUi.PREVIEW_COLOR)
	box.add_child(paint_chip("PreviewSwatch", Color(scr.preview.paint_hex), 40.0))
	box.add_child(GarageStyle.heading(Tr.t("paint." + pid) if pid != "" else scr.preview.paint_hex, 18))
	reason(box, Tr.t("garage.preview_paint_locked", [need]))
	var back: Button = secondary(box, Tr.t("garage.preview_back"), "rotate-ccw")
	back.name = "PreviewBack"
	back.pressed.connect(func() -> void: scr.end_preview())


## Amostra de tinta (lacre) com o nome do no (`Swatch_body`, `Swatch_cab`...): a cor de verdade, com brilho e bisel.
static func paint_chip(node_name: String, col: Color, h: float) -> Panel:
	var p := Panel.new()
	p.name = node_name
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.custom_minimum_size = Vector2(0, h)
	var s: GarageKitStyle = GarageKit.glass_box()
	s.paint = col
	p.add_theme_stylebox_override("panel", s)
	return p
