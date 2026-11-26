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
## T-340: + o MODO das luzes da peca (fixas/sequencial/alternado/respirando, de graca) em toda peca com luz, logo abaixo
## da cor dos LEDs/neon; e a cor da luz do neon de chao original (peca classica, PartLights.recolor_role).
static func build(v: VBoxContainer, gs: Node, d: PartDef, flash: Callable) -> void:
	var id: String = String(d.id)
	var entry: Dictionary = AccessoryCatalog.get_instance().entry(d.accessory_id)
	if not gs.owns(id):
		return
	if not DecoStyle.is_deco(entry):
		var role: String = PartLights.recolor_role(entry)
		if role != "":
			_light_grid(v, gs, id, role, flash)
		if PartLights.has_lights(entry, gs.part_style(id)):
			mode_row(v, gs, id)
		return
	var cur: String = gs.part_color(id)
	var style: Dictionary = gs.part_style(id)
	_color_grid(v, gs, id, entry, cur, style, flash)
	for role in DecoLightDef.ROLES:                   # T-214: cor das luzes separada da estrutura
		# T-509: so com o papel montado de verdade (antes a grade aparecia pela lista do catalogo e nao mudava nada)
		if PartColorRoles.has_role(entry, "deco_" + role) or (role == "led" and MirrorLed.is_on(style) and MirrorLed.has_option(entry)):
			_light_grid(v, gs, id, role, flash)
	if PartLights.has_lights(entry, style):
		mode_row(v, gs, id)
	_lot5_options(v, gs, id, entry)
	if not bool(entry.get("has_sign", false)):
		return
	var cell: int = int(gs.part_style(id).get("sign", DecoStyle.default_sign(entry)))
	v.add_child(GarageKit.engraved(Tr.t("garage.sign_pick"), "", 11))
	var sg := GridContainer.new()
	sg.name = "Signs_" + id
	sg.columns = 4
	sg.add_theme_constant_override("h_separation", 4)
	sg.add_theme_constant_override("v_separation", 4)
	v.add_child(sg)
	for k in DecoStyle.SIGN_NAMES.size():
		var sb: Button = GarageKeys.choice(DecoStyle.SIGN_NAMES[k], k == cell, 70)
		sb.disabled = k == cell
		sb.pressed.connect(func() -> void:
			if gs.set_part_sign(id, k):
				AudioBus.play_ui("ui_select"))
		sg.add_child(sb)


## Grade da cor L/R. T-509: so as cores que mudam algo nesta peca (PartColorRoles.offered), amostra com a cor que
## aparece de verdade; peca sem nada pintavel = aviso "cor fixa" no lugar da grade.
static func _color_grid(v: VBoxContainer, gs: Node, id: String, entry: Dictionary, cur: String, style: Dictionary,
		flash: Callable) -> void:
	if not PartColorRoles.paintable(entry):
		var fixed: Control = GarageKit.engraved(Tr.t("garage.color_fixed"), "", 11)
		fixed.name = "ColorFixed_" + id
		v.add_child(fixed)
		return
	v.add_child(GarageKit.engraved("%s: %s" % [Tr.t("garage.color_lr"), Tr.t("deco_color." + cur)], "", 11))
	var grid := GridContainer.new()
	grid.name = "Colors_" + id
	grid.columns = 4                               # T-272 e3: 5 x 54 px alargava a ficha (286 px > painel da direita)
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	v.add_child(grid)
	for cd in PartColorRoles.offered(entry, cur, style):
		var cid: String = String(cd.id)
		var price: int = gs.color_price(id, cid)
		var sel: bool = cid == cur
		var sw: Array[Color] = PartColorRoles.swatch(entry, cd, style)
		var b: Button = GarageKeys.swatch(sw[0], sel, Vector2(44, 40), sw[1])   # amostra = cor que a peca mostra (faixa = 2a cor)
		b.name = "Color_" + cid
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.text = "" if sel else ("0" if price == 0 else "%dk" % int(price / 1000))
		b.tooltip_text = "%s · %s" % [Tr.t("deco_color." + cid), Tr.yen(price)]
		b.disabled = sel or gs.money() < price
		b.pressed.connect(func() -> void:
			if gs.set_part_color(id, cid):
				AudioBus.play_ui("ui_buy" if price > 0 else "ui_select")
				flash.call(Tr.t("garage.color_paid", [Tr.t("deco_color." + cid), Tr.yen(price)]))
			else:
				AudioBus.play_ui("ui_error"))
		grid.add_child(b)


## Grade de cores de luz (LED ou neon) com preco; a luz de fabrica da cor da peca e de graca.
static func _light_grid(v: VBoxContainer, gs: Node, id: String, role: String, flash: Callable) -> void:
	var cur: String = gs.part_light(id, role)
	var cur_name: String = Tr.t("deco_light." + cur) if cur != "" else "-"
	v.add_child(GarageKit.engraved("%s: %s" % [Tr.t("garage.light_" + role), cur_name], "", 11))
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
		var b: Button = GarageKeys.swatch(ld.swatch, sel, Vector2(36, 36), Color(0, 0, 0, 0), true)   # lente acesa na cor
		b.name = "Light_" + lid
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.text = "" if sel else ("0" if price == 0 else "%dk" % int(price / 1000))
		b.tooltip_text = "%s · %s" % [Tr.t("deco_light." + lid), Tr.yen(price)]
		b.disabled = sel or gs.money() < price
		b.pressed.connect(func() -> void:
			if gs.set_part_light(id, role, lid):
				AudioBus.play_ui("ui_buy" if price > 0 else "ui_select")
				flash.call(Tr.t("garage.light_paid", [Tr.t("deco_light." + lid), Tr.yen(price)]))
			else:
				AudioBus.play_ui("ui_error"))
		grid.add_child(b)


## T-340: "Modo das luzes" da peca: 4 teclas (lampada acesa = o modo atual), de graca; vale so para esta peca.
static func mode_row(v: VBoxContainer, gs: Node, id: String) -> void:
	var cur: String = gs.part_light_mode(id)
	var title: Control = GarageKit.engraved("%s: %s" % [Tr.t("garage.light_mode"), Tr.t(LightPatterns.label_key(cur))], "", 11)
	title.name = "LightModeTitle"
	v.add_child(title)
	var grid := GridContainer.new()
	grid.name = "LightMode_" + id
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	v.add_child(grid)
	for pid in LightPatterns.IDS:
		var key: String = String(pid)
		var b: Button = GarageKeys.choice(Tr.t(LightPatterns.label_key(key)).to_upper(), key == cur, 0.0, 32)
		b.name = "Mode_" + key
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.disabled = key == cur
		b.pressed.connect(func() -> void:
			if gs.set_part_pattern(id, key):             # acao de rede (o servidor guarda tambem)
				AudioBus.play_ui("ui_select"))
		grid.add_child(b)
	v.add_child(GarageShop.wl(Tr.t("garage.light_mode_hint"), 11, GarageStyle.DIM))


## T-256: opcoes de graca do lote 5: disposicao das cornetas (buzina) e arte na lata da cabine (grade).
static func _lot5_options(v: VBoxContainer, gs: Node, id: String, entry: Dictionary) -> void:
	var fit: String = String(entry.get("fit", ""))
	var opts: Array = []
	var cur: String = ""
	if fit == "horn":
		cur = String(gs.part_style(id).get("side", "both"))
		v.add_child(GarageKit.engraved(Tr.t("garage.horn_side"), "", 11))
		for sd in Lot5Fit.HORN_SIDES:
			opts.append([sd, Tr.t("garage.horn_side." + sd)])
	elif fit == "stay" and MirrorLed.has_option(entry):  # T-272 e4a (P13 a): LED na propria haste do retrovisor
		_led_option(v, gs, id)
		return
	elif fit == "grille" and String(entry.get("family", "")) != "":
		return                                         # (grade larga/radiador: o adesivo da lataria nao combina)
	elif fit == "grille":
		cur = str(int(gs.part_style(id).get("art", -1)))
		v.add_child(GarageKit.engraved(Tr.t("garage.cab_art"), "", 11))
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
		var b: Button = GarageKeys.choice(String(o[1]), key == cur, 74)
		b.disabled = key == cur
		b.pressed.connect(func() -> void:
			var ok: bool = gs.set_part_side(id, key) if fit == "horn" else gs.set_part_art(id, int(key))
			if ok:
				AudioBus.play_ui("ui_select"))
		row.add_child(b)


## T-272 etapa 4a: "Sem LED" / "Com LED (preco)" na haste do retrovisor comprada. Pagar so na primeira vez.
static func _led_option(v: VBoxContainer, gs: Node, id: String) -> void:
	v.add_child(GarageKit.engraved(Tr.t("garage.mirror_led"), "", 11))
	var on: bool = MirrorLed.is_on(gs.part_style(id))
	var price: int = gs.ledopt_price(id)
	var row := HBoxContainer.new()
	row.name = "MirrorLed_" + id
	row.add_theme_constant_override("separation", 4)
	v.add_child(row)
	var off_b: Button = GarageKeys.choice(Tr.t("garage.mirror_led.off"), not on, 90)
	off_b.name = "LedOff"
	off_b.disabled = not on
	off_b.pressed.connect(func() -> void:
		if gs.set_part_ledopt(id, false):
			AudioBus.play_ui("ui_select"))
	row.add_child(off_b)
	var txt: String = Tr.t("garage.mirror_led.on") if on else (Tr.t("garage.mirror_led.buy", [Tr.yen(price)]) if price > 0 else Tr.t("garage.mirror_led.on"))
	var on_b: Button = GarageKeys.choice(txt, on, 120)
	on_b.name = "LedOn"
	on_b.disabled = on or gs.money() < price
	on_b.pressed.connect(func() -> void:
		if gs.set_part_ledopt(id, true):
			AudioBus.play_ui("ui_buy" if price > 0 else "ui_select")
		else:
			AudioBus.play_ui("ui_error"))
	row.add_child(on_b)
