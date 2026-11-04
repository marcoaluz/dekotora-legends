class_name GarageDecoStyle
extends RefCounted
## Garagem (T-211): o que as pecas da oficina tem a mais no cartao da loja: raridade (so etiqueta), "Classica" para as
## pecas antigas, troca de cor L/R com preco (DecoColorDef) e letreiro de nomes prontos; e o botao De dia/De noite
## no topo do encaixe (como nas capturas: ver as luzes acesas).

const DAY_NIGHT_SLOTS: Array[String] = ["andon", "visor", "front_bumper", "mirror_stay", "ladder", "side_skirts", "rear_bumper", "rocket", "box_light_r", "box_light_l", "box_light_top",
		"box_light_rear", "plate_front", "plate", "underglow"]   # T-272 e6; T-291
const RARITY_COLOR: Dictionary = {"comum": Color("#c9d2e3"), "incomum": Color("#3dff7a"), "rara": Color("#21e6ff"),
		"lendaria": Color("#f0b83a")}


## Linha "Raridade: Rara · Fama sugerida 60" (nova) ou "Classica" (peca de antes da T-211).
static func rarity_line(d: PartDef) -> Label:
	if String(d.rarity) == "":
		return GarageShop.wl(Tr.t("garage.classic"), 13, UiTheme.TEXT_DIM)
	var txt: String = "%s: %s" % [Tr.t("garage.rarity"), Tr.t("rarity." + String(d.rarity))]
	if d.fame_min > 0:
		txt += " · " + Tr.t("garage.fame_hint", [d.fame_min])
	return GarageShop.wl(txt, 13, RARITY_COLOR.get(String(d.rarity), UiTheme.TEXT))


## Botao "De dia / De noite" no topo dos encaixes com luz (deque e viseira).
static func day_night_button(box: VBoxContainer, is_day: bool, toggle: Callable) -> void:
	var b: Button = GarageShop.small_button(Tr.t("garage.see_night") if is_day else Tr.t("garage.see_day"))
	b.name = "DayNight"
	b.pressed.connect(func() -> void:
		AudioBus.play_ui("ui_select")
		toggle.call())
	box.add_child(b)


## Cores L/R (grade com preco) e letreiro (lista pronta) de uma peca da oficina que o jogador tem.
static func build(v: VBoxContainer, gs: Node, d: PartDef, flash: Callable) -> void:
	var id: String = String(d.id)
	var entry: Dictionary = AccessoryCatalog.get_instance().entry(d.accessory_id)
	if not DecoStyle.is_deco(entry) or not gs.owns(id):
		return
	var cur: String = gs.part_color(id)
	v.add_child(GarageShop.wl("%s: %s" % [Tr.t("garage.color_lr"), Tr.t("deco_color." + cur)], 14, UiTheme.GOLD))
	var grid := GridContainer.new()
	grid.name = "Colors_" + id
	grid.columns = 4                               # T-272 e3: 5 x 54 px alargava a ficha (286 px > painel da direita)
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	v.add_child(grid)
	for cd in DecoColorDef.all():
		var cid: String = String(cd.id)
		var price: int = gs.color_price(id, cid)
		var b := Button.new()
		b.name = "Color_" + cid
		b.custom_minimum_size = Vector2(44, 38)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.text = "✔" if cid == cur else ("0" if price == 0 else "%dk" % int(price / 1000))
		b.tooltip_text = "%s · %s" % [Tr.t("deco_color." + cid), Tr.yen(price)]
		b.add_theme_font_size_override("font_size", 13)
		var sel: bool = cid == cur
		b.add_theme_stylebox_override("normal", _swatch(cd, UiTheme.GOLD if sel else Color(1, 1, 1, 0.25), 3 if sel else 1))
		b.add_theme_stylebox_override("hover", _swatch(cd, UiTheme.PINK, 2))
		b.add_theme_color_override("font_color", Color.WHITE)
		b.disabled = sel or gs.money() < price
		b.pressed.connect(func() -> void:
			if gs.set_part_color(id, cid):
				AudioBus.play_ui("ui_buy" if price > 0 else "ui_select")
				flash.call(Tr.t("garage.color_paid", [Tr.t("deco_color." + cid), Tr.yen(price)]))
			else:
				AudioBus.play_ui("ui_error"))
		grid.add_child(b)
	var used: Array = entry.get("materials_used", [])
	for role in DecoLightDef.ROLES:                   # T-214: cor das luzes separada da estrutura
		if "deco_" + role in used or (role == "led" and MirrorLed.is_on(gs.part_style(id)) and MirrorLed.has_option(entry)):
			_light_grid(v, gs, id, role, flash)
	_lot5_options(v, gs, id, entry)
	if not bool(entry.get("has_sign", false)):
		return
	var cell: int = int(gs.part_style(id).get("sign", DecoStyle.default_sign(entry)))
	v.add_child(GarageShop.wl(Tr.t("garage.sign_pick"), 14, UiTheme.GOLD))
	var sg := GridContainer.new()
	sg.name = "Signs_" + id
	sg.columns = 4
	sg.add_theme_constant_override("h_separation", 4)
	sg.add_theme_constant_override("v_separation", 4)
	v.add_child(sg)
	for k in DecoStyle.SIGN_NAMES.size():
		var sb: Button = GarageShop.small_button(DecoStyle.SIGN_NAMES[k] + (" ✔" if k == cell else ""), 70)
		sb.disabled = k == cell
		sb.pressed.connect(func() -> void:
			if gs.set_part_sign(id, k):
				AudioBus.play_ui("ui_select"))
		sg.add_child(sb)


## Grade de cores de luz (LED ou neon) com preco; a luz de fabrica da cor da peca e de graca.
static func _light_grid(v: VBoxContainer, gs: Node, id: String, role: String, flash: Callable) -> void:
	var cur: String = gs.part_light(id, role)
	var cur_name: String = Tr.t("deco_light." + cur) if cur != "" else "-"
	v.add_child(GarageShop.wl("%s: %s" % [Tr.t("garage.light_" + role), cur_name], 14, UiTheme.GOLD))
	var grid := GridContainer.new()
	grid.name = "Lights_%s_%s" % [role, id]
	grid.columns = 5                               # T-272 e3: 6 x 44 px alargava a ficha
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	v.add_child(grid)
	for ld in DecoLightDef.all():
		var lid: String = String(ld.id)
		var price: int = gs.light_price(id, role, lid)
		var sel: bool = lid == cur
		var b := Button.new()
		b.name = "Light_" + lid
		b.custom_minimum_size = Vector2(36, 34)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.text = "✔" if sel else ("0" if price == 0 else "%dk" % int(price / 1000))
		b.tooltip_text = "%s · %s" % [Tr.t("deco_light." + lid), Tr.yen(price)]
		b.add_theme_font_size_override("font_size", 12)
		var sb: StyleBoxFlat = UiTheme.box(Color(0.05, 0.05, 0.07), UiTheme.GOLD if sel else ld.swatch, 3 if sel else 2, 6, 4)
		sb.shadow_color = ld.swatch
		sb.shadow_size = 3
		b.add_theme_stylebox_override("normal", sb)
		b.add_theme_color_override("font_color", ld.swatch.lightened(0.3))
		b.disabled = sel or gs.money() < price
		b.pressed.connect(func() -> void:
			if gs.set_part_light(id, role, lid):
				AudioBus.play_ui("ui_buy" if price > 0 else "ui_select")
				flash.call(Tr.t("garage.light_paid", [Tr.t("deco_light." + lid), Tr.yen(price)]))
			else:
				AudioBus.play_ui("ui_error"))
		grid.add_child(b)


static func _swatch(cd: DecoColorDef, border: Color, bw: int) -> StyleBoxFlat:
	var sb: StyleBoxFlat = UiTheme.box(cd.swatch_a, border, bw, 6, 4)
	sb.border_color = border
	sb.shadow_color = cd.swatch_b                     # a cor da luz aparece como brilho em volta da amostra
	sb.shadow_size = 3
	return sb


## T-256: opcoes de graca do lote 5: disposicao das cornetas (buzina) e arte na lata da cabine (grade).
static func _lot5_options(v: VBoxContainer, gs: Node, id: String, entry: Dictionary) -> void:
	var fit: String = String(entry.get("fit", ""))
	var opts: Array = []
	var cur: String = ""
	if fit == "horn":
		cur = String(gs.part_style(id).get("side", "both"))
		v.add_child(GarageShop.wl(Tr.t("garage.horn_side"), 14, UiTheme.GOLD))
		for sd in Lot5Fit.HORN_SIDES:
			opts.append([sd, Tr.t("garage.horn_side." + sd)])
	elif fit == "stay" and MirrorLed.has_option(entry):  # T-272 e4a (P13 a): LED na propria haste do retrovisor
		_led_option(v, gs, id)
		return
	elif fit == "grille" and String(entry.get("family", "")) != "":
		return                                         # (grade larga/radiador: o adesivo da lataria nao combina)
	elif fit == "grille":
		cur = str(int(gs.part_style(id).get("art", -1)))
		v.add_child(GarageShop.wl(Tr.t("garage.cab_art"), 14, UiTheme.GOLD))
		opts.append(["-1", Tr.t("garage.cab_art.none")])
		for c in Lot5Grille.ART_CELLS:
			opts.append([str(c), Tr.t("garage.cab_art.%d" % c)])
	else:
		return
	var row := HBoxContainer.new()
	row.name = "Lot5_" + id
	row.add_theme_constant_override("separation", 4)
	v.add_child(row)
	for o in opts:
		var key: String = String(o[0])
		var b: Button = GarageShop.small_button(String(o[1]) + (" ✔" if key == cur else ""), 74)
		b.disabled = key == cur
		b.pressed.connect(func() -> void:
			var ok: bool = gs.set_part_side(id, key) if fit == "horn" else gs.set_part_art(id, int(key))
			if ok:
				AudioBus.play_ui("ui_select"))
		row.add_child(b)


## T-272 etapa 4a: "Sem LED" / "Com LED (preco)" na haste do retrovisor comprada. Pagar so na primeira vez.
static func _led_option(v: VBoxContainer, gs: Node, id: String) -> void:
	v.add_child(GarageShop.wl(Tr.t("garage.mirror_led"), 14, UiTheme.GOLD))
	var on: bool = MirrorLed.is_on(gs.part_style(id))
	var price: int = gs.ledopt_price(id)
	var row := HBoxContainer.new()
	row.name = "MirrorLed_" + id
	row.add_theme_constant_override("separation", 4)
	v.add_child(row)
	var off_b: Button = GarageShop.small_button(Tr.t("garage.mirror_led.off") + ("" if on else " ✔"), 90)
	off_b.name = "LedOff"
	off_b.disabled = not on
	off_b.pressed.connect(func() -> void:
		if gs.set_part_ledopt(id, false):
			AudioBus.play_ui("ui_select"))
	row.add_child(off_b)
	var txt: String = Tr.t("garage.mirror_led.on") + " ✔" if on else (Tr.t("garage.mirror_led.buy", [Tr.yen(price)]) if price > 0 else Tr.t("garage.mirror_led.on"))
	var on_b: Button = GarageShop.small_button(txt, 120)
	on_b.name = "LedOn"
	on_b.disabled = on or gs.money() < price
	on_b.pressed.connect(func() -> void:
		if gs.set_part_ledopt(id, true):
			AudioBus.play_ui("ui_buy" if price > 0 else "ui_select")
		else:
			AudioBus.play_ui("ui_error"))
	row.add_child(on_b)
