class_name GarageLists
extends RefCounted
## Cartoes da garagem fora das pecas (T-271): MODELO (carrocerias e cabines), MECANICA (motor, turbo, escape, extras)
## e REPARO (pecas danificadas e sistemas). So dados reais: BodyDef, CabCatalog, GameState.MECH_KINDS e os custos de
## reparo do GameState. As acoes ficam na ficha (GarageSheet).

const BODIES: Array = ["canter", "leve", "base", "longo", "graneleira", "alubox", "tarp", "pinkbox", "tanker", "dump"]   # T-218: +5


static func _grid(box: VBoxContainer) -> GridContainer:
	var g: GridContainer = GarageCards.grid()
	box.add_child(g)
	return g


# ---------------------------------------------------------------- modelo

static func body_state(gs: Node, kind: String) -> int:
	if String(gs.profile.get("body", "base")) == kind:
		return GarageCards.State.INSTALLED
	if gs.body_owned(kind) and not FleetOps.needs_unit(gs, TruckUnits.BODY, kind):   # T-500: baú pago em outro caminhao = comprar
		return GarageCards.State.OWNED
	var bd: BodyDef = BodyDef.find(kind)
	if bd != null and gs.fame() < bd.fame_required:
		return GarageCards.State.LOCKED
	if bd != null and gs.money() < EcoGame.body_price(bd.price):
		return GarageCards.State.NO_MONEY
	return GarageCards.State.BUY


static func build_bodies(box: VBoxContainer, gs: Node, sel: String, on_tap: Callable, on_accept: Callable, out: Dictionary) -> void:
	out.clear()
	var g: GridContainer = _grid(box)
	for k in BODIES:
		var bd: BodyDef = BodyDef.find(String(k))
		var st: int = body_state(gs, String(k))
		var info: Dictionary = {"id": String(k), "name": Tr.t("body." + String(k)), "kind": "bodies", "fallback": "bodies",
			"state": st, "price": EcoGame.body_price(bd.price) if bd != null else 0, "fame": bd.fame_required if bd != null else 0, "selected": String(k) == sel}
		if st == GarageCards.State.INSTALLED:
			info["status"] = Tr.t("garage.in_use")
		else:
			unit_status(gs, TruckUnits.BODY, String(k), info)   # T-500: peca paga em outro caminhao / unidades livres
		var c: PanelContainer = GarageCards.card(info, on_tap, on_accept)
		g.add_child(c)
		out[String(k)] = c


static func build_cabs(box: VBoxContainer, gs: Node, sel: String, on_tap: Callable, on_accept: Callable, out: Dictionary) -> void:
	out.clear()
	var body: String = String(gs.profile.get("body", "base"))
	if TruckNode.FIXED_CAB.has(body):              # o Canter so tem a cabine dele (a escolha do perfil fica guardada)
		box.add_child(GarageStyle.text(Tr.t("garage.cab_fixed"), 13, GarageStyle.DIM))
		return
	var cur: String = CabCatalog.normalize(gs.profile.get("cab", ""))
	var g: GridContainer = _grid(box)
	for k in TruckNode.CABS:
		var on: bool = String(k) == cur
		var info: Dictionary = {"id": String(k), "name": Tr.t("cab." + String(k)), "kind": "cabs", "fallback": "cabs",
			"state": GarageCards.State.INSTALLED if on else GarageCards.State.OWNED, "selected": String(k) == sel,
			"status": Tr.t("garage.in_use") if on else Tr.t("garage.free")}
		if not on and TruckFleet.on() and TruckUnits.is_paid(TruckUnits.CAB, String(k)):   # T-500: cabine paga (hoje nenhuma)
			info["price"] = TruckUnits.price(TruckUnits.CAB, String(k))
			info.erase("status")
			if FleetOps.needs_unit(gs, TruckUnits.CAB, String(k)):
				info["state"] = GarageCards.State.BUY if gs.money() >= int(info["price"]) else GarageCards.State.NO_MONEY
			unit_status(gs, TruckUnits.CAB, String(k), info)
		var c: PanelContainer = GarageCards.card(info, on_tap, on_accept)
		g.add_child(c)
		out[String(k)] = c


## T-500 (vagas ligadas): linha de estado de uma cabine/baú PAGO que nao esta no caminhao em edicao: "EM USO NA VAGA 2"
## (todas as unidades em outros caminhoes: comprar outra) ou "LIVRE (1)" (unidades suas sem caminhao).
static func unit_status(gs: Node, kind: String, id: String, info: Dictionary) -> void:
	if not TruckFleet.on() or not TruckUnits.is_paid(kind, id):
		return
	if FleetOps.needs_unit(gs, kind, id):
		var who: String = FleetOps.users_text(gs, kind, id)
		if who != "":
			info["status"] = Tr.t("fleet.used_in", [who])
	elif kind == TruckUnits.CAB or gs.body_owned(id):
		info["status"] = Tr.t("fleet.units_spare", [FleetOps.spare(gs, kind, id, TruckFleet.edit_slot(gs.profile))])


# ---------------------------------------------------------------- mecanica

static func mech_name(kind: String, id: String) -> String:
	return Tr.t("%s.%s" % ["upgrade" if kind == "upgrade" else kind, id])


static func mech_state(gs: Node, id: String) -> int:
	if gs.mech_installed(id):
		return GarageCards.State.INSTALLED
	if gs.owns_mech(id):
		return GarageCards.State.OWNED
	if gs.can_buy_mech(id) != "":
		return GarageCards.State.NO_MONEY
	return GarageCards.State.BUY


## Item mecanico instalado de um tipo (motor/turbo/escape) ou o primeiro extra.
static func installed_mech(gs: Node, kind: String) -> String:
	for id in gs.MECH_KINDS[kind]["ids"]:
		if gs.mech_installed(String(id)):
			return String(id)
	return String(gs.MECH_KINDS[kind]["ids"][0])


static func build_mech(box: VBoxContainer, gs: Node, kind: String, sel: String, on_tap: Callable, on_accept: Callable, out: Dictionary) -> void:
	out.clear()
	var g: GridContainer = _grid(box)
	for id in gs.MECH_KINDS[kind]["ids"]:
		var def: Resource = gs.mech_def(String(id))
		var st: int = mech_state(gs, String(id))
		var info: Dictionary = {"id": String(id), "name": mech_name(kind, String(id)), "kind": "mech", "fallback": kind,
			"state": st, "price": EcoGame.mech_price(int(def.get("price"))) if def != null else 0, "selected": String(id) == sel}
		if kind == "upgrade" and st == GarageCards.State.INSTALLED:
			info["status"] = Tr.t("garage.on")
		elif kind == "upgrade" and st == GarageCards.State.OWNED:
			info["status"] = Tr.t("garage.off")
		var c: PanelContainer = GarageCards.card(info, on_tap, on_accept)
		g.add_child(c)
		out[String(id)] = c


# ---------------------------------------------------------------- reparo

## Itens com reparo pendente: [["part" | "system", id, custo], ...] (pecas compradas e motor/direcao).
static func repair_items(gs: Node) -> Array:
	var out: Array = []
	for id in gs.profile["owned"]:
		var cost: int = gs.part_repair_cost(String(id))
		if cost > 0:
			out.append(["part", String(id), cost])
	for sys in gs.SYSTEM_REPAIR_PRICE:
		var c2: int = gs.system_repair_cost(String(sys))
		if c2 > 0:
			out.append(["system", String(sys), c2])
	return out


## Estado de dano em texto ("QUEBRADA", "dano 40%", "riscado 20%", "saude 55%") e a cor dele.
static func damage_text(gs: Node, kind: String, id: String) -> Array:
	if kind == "system":
		return [Tr.t("garage.state_health", [roundi(float(gs.profile["systems"][id]))]), UiTheme.WARN]
	var d: PartDef = gs.part(id)
	var own: Dictionary = gs.profile["owned"][id]
	if d.durability <= 0.0:
		return [Tr.t("garage.state_scratched", [roundi(float(own["scratch"]) * 100.0)]), UiTheme.WARN]
	if bool(own["broken"]):
		return [Tr.t("part_state.broken").to_upper(), GarageStyle.BAD]
	return [Tr.t("garage.state_damage", [roundi((1.0 - float(own["dur"]) / d.durability) * 100.0)]), UiTheme.WARN]


static func build_repair(box: VBoxContainer, gs: Node, sel: String, on_tap: Callable, on_accept: Callable, out: Dictionary) -> void:
	out.clear()
	var items: Array = repair_items(gs)
	if items.is_empty():
		box.add_child(GarageStyle.text(Tr.t("garage.nothing_to_repair"), 15, UiTheme.GOOD))
		return
	var g: GridContainer = _grid(box)
	for it in items:
		var kind: String = String(it[0])
		var id: String = String(it[1])
		var dt: Array = damage_text(gs, kind, id)
		var info: Dictionary = {"id": id, "name": Tr.t(("part." if kind == "part" else "repair.") + id),
			"kind": "parts" if kind == "part" else "mech", "thumb": id if kind == "part" else "",
			"fallback": GarageCategories.sub_of_slot(String(gs.part(id).slot)) if kind == "part" else ("engine_sys" if id == "engine" else "steering"),
			"state": GarageCards.State.OWNED, "selected": id == sel, "status": String(dt[0]), "status_color": dt[1]}
		var c: PanelContainer = GarageCards.card(info, on_tap, on_accept)
		c.set_meta("repair_kind", kind)
		g.add_child(c)
		out[id] = c
