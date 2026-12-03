class_name GarageSheetMore
extends RefCounted
## Ficha do painel direito para MODELO (carroceria e cabine), MECANICA e REPARO (T-271). Mesmo visual da
## GarageSheet; numeros so dos dados reais (BodyDef, Contracts, EngineDef/TurboDef/ExhaustDef, custos de reparo).


# ---------------------------------------------------------------- modelo

## Carroceria. A atual mostra a ficha tecnica completa do caminhao (GarageInfoPanel); as outras, capacidade, carga,
## preco e Fama, com COMPRAR ou USAR.
static func body(box: VBoxContainer, scr: Node, kind: String) -> void:
	var gs: Node = scr.gs
	var st: int = GarageLists.body_state(gs, kind)
	var bd: BodyDef = BodyDef.find(kind)
	if st == GarageCards.State.INSTALLED:          # o atual: miniatura + ficha tecnica completa (o nome vem nela)
		var th: PanelContainer = PartThumbs.frame("bodies", kind, "bodies", 88.0)
		th.name = "Showcase"
		box.add_child(th)
		GarageInfoPanel.build(box, gs, scr.stats({}), func() -> void: scr.set_tab("parts"))
		box.add_child(GarageStyle.text(Tr.t("body.desc." + kind), 11, GarageStyle.DIM))
		var cur: Button = GarageSheet.primary(GarageSheet.actions(box), Tr.t("garage.use_body"), "check")
		cur.disabled = true                           # T-592: como a cabine em uso: o tubo apagado mostra onde se troca
		return
	GarageSheet.header(box, "bodies", kind, "bodies", Tr.t("body." + kind), Tr.t("garage.cat.body"), null,
			st == GarageCards.State.LOCKED)
	box.add_child(GarageStyle.text(Tr.t("body.desc." + kind), 12, GarageStyle.DIM))
	GarageSheet.price(box, st, EcoGame.body_price(bd.price) if bd != null else 0, bd.fame_required if bd != null else 0)
	GarageSheet.section(box, "garage.sheet_data")
	GarageSheet.stat(box, "package", Tr.t("garage.capacity"), "%d t" % roundi(Contracts.capacity_t(kind)))
	GarageSheet.stat(box, "truck", Tr.t("garage.carries"), Tr.t("garage.carries." + String(Contracts.body_kind(kind))))
	if bd != null and bd.price > 0:
		GarageSheet.stat(box, "coins", Tr.t("garage.price"), Tr.yen(EcoGame.body_price(bd.price)), GarageStyle.GOLD)
		GarageSheet.stat(box, "star", Tr.t("garage.fame_needed"), str(bd.fame_required),
				GarageStyle.BAD if gs.fame() < bd.fame_required else GarageStyle.TEXT)
	fleet_users(box, gs, TruckUnits.BODY, kind)       # T-500: em que outros caminhoes esta este baú
	var ab: VBoxContainer = GarageSheet.actions(box)   # T-592: barra fixa embaixo (USAR/COMPRAR sempre a vista)
	var need: bool = FleetOps.needs_unit(gs, TruckUnits.BODY, kind)
	if gs.body_owned(kind) and not need:
		var b: Button = GarageSheet.primary(ab, Tr.t("garage.use_body"), "check")
		b.pressed.connect(func() -> void: scr.pick_body(kind))
	else:
		var why: String = gs.can_buy_body(kind)
		if need and gs.body_owned(kind):              # T-500: o seu esta em outro caminhao: comprar mais um (a cabine fica)
			GarageSheet.note(box, Tr.t("fleet.need_unit_body"), KitPalette.LED_AMBER)
		var bb: Button = GarageSheet.primary(ab, Tr.t("fleet.buy_another" if need and gs.body_owned(kind) else "garage.buy"), "coins")
		bb.disabled = why != ""
		bb.pressed.connect(func() -> void: scr.pick_body(kind))
		GarageSheet.reason(ab, why)


static func cab(box: VBoxContainer, scr: Node, kind: String) -> void:
	var gs: Node = scr.gs
	var cur: String = CabCatalog.normalize(gs.profile.get("cab", ""))
	GarageSheet.header(box, "cabs", kind, "cabs", Tr.t("cab." + kind), Tr.t("garage.cat.cab"))
	var desc: String = Tr.t("cab.desc." + kind)
	if desc != "cab.desc." + kind:
		box.add_child(GarageStyle.text(desc, 12, GarageStyle.DIM))
	var need: bool = FleetOps.needs_unit(gs, TruckUnits.CAB, kind)   # T-500: cabine paga em outro caminhao (hoje nenhuma)
	if need:
		GarageSheet.price(box, GarageCards.State.BUY, TruckUnits.price(TruckUnits.CAB, kind), 0)
	else:
		GarageSheet.price(box, GarageCards.State.INSTALLED if kind == cur else GarageCards.State.OWNED, 0, 0,
				Tr.t("garage.in_use") if kind == cur else Tr.t("garage.free"))
	fleet_users(box, gs, TruckUnits.CAB, kind)
	if need:
		GarageSheet.note(box, Tr.t("fleet.need_unit_cab"), KitPalette.LED_AMBER)
	var ab: VBoxContainer = GarageSheet.actions(box)   # T-592: barra fixa embaixo (USAR ESTA CABINE sempre a vista)
	var b: Button = GarageSheet.primary(ab, Tr.t("fleet.buy_another") if need else Tr.t("garage.use_cab"), "coins" if need else "check")
	var why: String = FleetOps.text(FleetOps.buy_block(gs, TruckUnits.CAB, kind)) if need else ""
	b.disabled = kind == cur or why != ""
	GarageSheet.reason(ab, why)
	b.pressed.connect(func() -> void: scr.pick_cab(kind))
	# T-506: a cabine nao muda mais o som do motor (o OUVIR da T-501 saiu; sons compraveis em MECANICA > SOM)


## T-500 (vagas ligadas): "Em outros caminhões: vaga 2, 3" para uma cabine/baú (grátis pode estar em vários; pago, em um).
static func fleet_users(box: VBoxContainer, gs: Node, kind: String, id: String) -> void:
	if not TruckFleet.on() or not TruckFleet.exists(gs.profile):
		return
	var who: String = FleetOps.users_text(gs, kind, id)
	if who != "":
		GarageSheet.stat(box, "truck", Tr.t("fleet.other_trucks"), Tr.t("fleet.slots_list", [who]))


# ---------------------------------------------------------------- mecanica

static func mech(box: VBoxContainer, scr: Node, kind: String, id: String) -> void:
	var gs: Node = scr.gs
	var def: Resource = gs.mech_def(id)
	var st: int = GarageLists.mech_state(gs, id)
	GarageSheet.header(box, "mech", id, kind, GarageLists.mech_name(kind, id), Tr.t("garage.cat." + kind))
	var status: String = ""
	if kind == "upgrade" and st == GarageCards.State.INSTALLED:
		status = Tr.t("garage.on")
	elif kind == "upgrade" and st == GarageCards.State.OWNED:
		status = Tr.t("garage.off")
	GarageSheet.price(box, st, EcoGame.mech_price(int(def.get("price"))), 0, status)
	var ab: VBoxContainer = GarageSheet.actions(box)   # T-592: barra fixa embaixo
	if not gs.owns_mech(id):
		var why: String = gs.can_buy_mech(id)
		var b: Button = GarageSheet.primary(ab, Tr.t("garage.buy"), "coins")
		b.disabled = why != ""
		b.pressed.connect(func() -> void:
			if gs.buy_mech(id):
				AudioBus.play_ui("ui_buy")
				scr.flash(Tr.t("garage.bought", [GarageLists.mech_name(kind, id)])))
		GarageSheet.reason(ab, why)
	elif kind == "upgrade":
		var t: Button = GarageSheet.primary(ab, Tr.t("garage.turn_off") if gs.mech_installed(id) else Tr.t("garage.turn_on"))
		t.pressed.connect(func() -> void: gs.install_mech(id))
	else:
		var bi: Button = GarageSheet.primary(ab, Tr.t("garage.installed") if st == GarageCards.State.INSTALLED else Tr.t("garage.install"), "check")
		bi.disabled = st == GarageCards.State.INSTALLED
		bi.pressed.connect(func() -> void:
			if gs.install_mech(id):
				GarageHorns.preview_engine(gs, {}))           # T-173: ouve o motor como ficou
	if kind != "upgrade":                                  # T-173: OUVIR = trecho do motor com este item
		var lb: Button = GarageSheet.secondary(box, Tr.t("garage.listen"), "volume-2")
		lb.name = "Listen"
		lb.pressed.connect(func() -> void: GarageHorns.preview_engine(gs, {kind: id}))
	GarageSheet.section(box, "garage.sheet_data")
	match kind:
		"engine":
			GarageSheet.stat(box, "zap", Tr.t("garage.torque"), "%d N·m" % int(def.get("max_torque_nm")))
			GarageSheet.stat(box, "gauge", Tr.t("garage.redline"), "%d rpm" % int(def.get("redline_rpm")))
			GarageSheet.stat(box, "weight", Tr.t("garage.weight"), "+%d kg" % int(def.get("weight_kg")))
		"turbo":
			GarageSheet.stat(box, "zap", Tr.t("garage.torque"), "+%d%%" % roundi(float(def.get("torque_gain")) * 100.0))
			GarageSheet.stat(box, "clock", Tr.t("garage.turbo_lag"), "%.1f s" % float(def.get("lag_s")))
		"exhaust":
			if PerfRules.on():                         # T-600: escape so visual e som (o torque dele foi para o nivel de Turbo)
				box.add_child(GarageStyle.text(Tr.t("garage.look_only_hint"), 11, GarageStyle.DIM))
			else:
				GarageSheet.stat(box, "zap", Tr.t("garage.torque"), "+%d%%" % roundi(float(def.get("torque_bonus")) * 100.0))
			GarageSheet.stat(box, "trophy", Tr.t("garage.destaque"), "+%d" % int(def.get("fame")), GarageStyle.PINK.lightened(0.3))
		"upgrade":
			box.add_child(GarageStyle.text(Tr.t("garage.mech_upgrade", [roundi(float(def.get("value")) * 100.0)]), 12, GarageStyle.TEXT))
	var ch: Dictionary = {}
	match kind:
		"engine", "turbo":
			ch = {kind: id}
		"exhaust":
			ch = {} if PerfRules.on() else {kind: id}
		"upgrade":
			if id == "jake_brake":
				ch = {"jake_brake": not gs.mech_installed(id)}
	if not ch.is_empty() and st != GarageCards.State.INSTALLED:
		GarageSheet.section(box, "garage.sheet_compare")
		var cur: String = GarageLists.installed_mech(gs, kind) if kind != "upgrade" else ""
		if cur != "":
			box.add_child(GarageStyle.text(Tr.t("garage.compare_with", [GarageLists.mech_name(kind, cur)]), 11, GarageStyle.DIM))
		var dd: Dictionary = GarageShop.delta(scr.stats(ch), scr.stats({}))
		GarageSheet.delta_line(box, "weight", Tr.t("garage.mass"), float(dd["mass"]), "%+.0f kg", true)
		GarageSheet.delta_line(box, "gauge", Tr.t("garage.zero100"), float(dd["zero100"]), "%+.1f s", true)
		GarageSheet.delta_line(box, "trophy", Tr.t("garage.destaque"), float(dd["rating"]), "%+.0f", false)


# ---------------------------------------------------------------- reparo

## Sem item escolhido: total, REPARAR TUDO e a formula.
static func repair_summary(box: VBoxContainer, scr: Node) -> void:
	if EcoGame.on("reparo_tempo"):                  # T-434: oficina gratis com fila ou pagar agora
		EcoRepairSheet.summary(box, scr)
		return
	var gs: Node = scr.gs
	var total: int = gs.total_repair_cost()
	box.add_child(GarageKit.engraved(Tr.t("garage.repair"), "wrench", 13))
	var w: VBoxContainer = GarageKit.well_box(box)
	var tl: Label = KitPalette.label(Tr.t("garage.repair_total", [Tr.yen(total)]), KitPalette.mono(), 16,
			KitPalette.LED_AMBER if total > 0 else GarageStyle.DIM)
	tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tl.custom_minimum_size = Vector2(40, 0)
	w.add_child(tl)
	var all: Button = GarageSheet.primary(GarageSheet.actions(box), Tr.t("garage.repair_all"), "wrench")   # T-592: barra fixa
	all.disabled = total <= 0 or gs.money() < 1
	all.pressed.connect(func() -> void:
		var spent: int = gs.repair_all()
		AudioBus.play_ui("ui_repair" if spent > 0 else "ui_error")
		scr.flash(Tr.t("garage.repairs_paid", [Tr.yen(spent)])))
	box.add_child(GarageStyle.text(Tr.t("garage.repair_formula"), 11, GarageStyle.DIM))


## Item danificado: estado, custo, REPARAR (ou REPINTAR) e COMPRAR NOVA (peca quebrada).
static func repair_item(box: VBoxContainer, scr: Node, kind: String, id: String) -> void:
	if EcoGame.on("reparo_tempo"):                  # T-434
		EcoRepairSheet.item(box, scr, kind, id)
		return
	var gs: Node = scr.gs
	var dt: Array = GarageLists.damage_text(gs, kind, id)
	if kind == "system":
		GarageSheet.header(box, "mech", "", "engine_sys" if id == "engine" else "steering", Tr.t("repair." + id), Tr.t("garage.repair"))
		var c2: int = gs.system_repair_cost(id)
		GarageSheet.stat(box, "shield", Tr.t("garage.state_label"), String(dt[0]), dt[1])
		GarageSheet.stat(box, "coins", Tr.t("garage.price"), Tr.yen(c2), GarageStyle.GOLD)
		var sb: Button = GarageSheet.primary(GarageSheet.actions(box), Tr.t("garage.repair_one"), "wrench")   # T-592: barra fixa
		sb.disabled = gs.money() < c2
		sb.pressed.connect(func() -> void:
			if gs.repair_system(id):
				AudioBus.play_ui("ui_repair"))
	else:
		var d: PartDef = gs.part(id)
		GarageSheet.header(box, "parts", id, GarageCategories.sub_of_slot(String(d.slot)), Tr.t("part." + id), Tr.t("slot." + String(d.slot)), String(d.rarity))
		var cost: int = gs.part_repair_cost(id)
		GarageSheet.stat(box, "shield", Tr.t("garage.state_label"), String(dt[0]), dt[1])
		GarageSheet.stat(box, "coins", Tr.t("garage.price"), Tr.yen(cost), GarageStyle.GOLD)
		var ab: VBoxContainer = GarageSheet.actions(box)   # T-592: barra fixa
		var rb: Button = GarageSheet.primary(ab, Tr.t("garage.repaint") if d.durability <= 0.0 else Tr.t("garage.repair_one"), "wrench")
		rb.disabled = gs.money() < cost
		rb.pressed.connect(func() -> void:
			if gs.repair_part(id):
				AudioBus.play_ui("ui_repair"))
		if bool(gs.profile["owned"][id]["broken"]):
			var nb: Button = GarageSheet.secondary(ab, "%s  %s" % [Tr.t("garage.buy_new"), Tr.yen(EcoGame.part_price(d))], "package")
			nb.disabled = gs.money() < EcoGame.part_price(d)
			nb.pressed.connect(func() -> void: gs.buy_new_replacement(id))
	box.add_child(GarageStyle.text(Tr.t("garage.repair_formula"), 11, GarageStyle.DIM))
