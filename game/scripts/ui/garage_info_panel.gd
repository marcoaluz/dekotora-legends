class_name GarageInfoPanel
extends RefCounted
## Ficha tecnica da garagem: SO dados reais do jogo (GameState + EngineDef/TurboDef/ExhaustDef).
## Capacidade de carga vem de BodyDef (data/bodies/, via Contracts.capacity_t); torque x BodyDef.torque_mult. Potencia e tanque NAO existem nos dados e nao sao inventados (aviso na dica do titulo).
## T-155: linhas compactas (rotulo e valor na mesma linha) para a ficha inteira caber na tela de 540 de altura
## (16:9 e 20:9); antes a ultima linha visivel aparecia cortada ao meio (a rolagem continua de reserva).


## T-333: a ficha tecnica e um DOCUMENTO impresso (papel do kit, preso pelo clipe): nome do modelo, FICHA TECNICA,
## a cabine e as linhas em numeros de impressora; PERSONALIZAR e o neon da tela (acao principal desta ficha).
static func build(parent: VBoxContainer, gs: Node, pv: Dictionary, on_customize: Callable) -> void:
	var body: String = String(gs.profile.get("body", "base"))
	var cab: String = CabCatalog.normalize(gs.profile.get("cab", ""))
	if TruckNode.FIXED_CAB.has(body):
		cab = "curta" if body == "canter" else String(TruckNode.FIXED_CAB[body])     # T-218: cabine de homenagem
	var doc: PaperSlip = GarageKitBars.tag(Tr.t("body." + body).to_upper(), "")
	doc.name = "SpecSheet"
	parent.add_child(doc)
	var tag: Label = KitPalette.label(Tr.t("garage.spec_title"), KitPalette.display(), 13, GarageKitBars.TAG_INK_DIM)
	tag.mouse_filter = Control.MOUSE_FILTER_PASS
	tag.tooltip_text = Tr.t("garage.not_impl")          # "potencia e tanque nao existem": dica, nao cabe na tela
	doc.box.add_child(tag)
	doc.box.move_child(tag, 0)
	var name_l: Label = doc.find_child("SheetName", false, false) as Label
	if name_l != null:
		name_l.tooltip_text = tag.tooltip_text
		name_l.mouse_filter = Control.MOUSE_FILTER_PASS
	_line(doc, Tr.t("garage.cab"), Tr.t("cab." + cab))
	doc.add_rule()
	var eng_id: String = gs.effective_mech("engine")            # T-600: com a Oficina, o motor/turbo do nivel
	var eng: EngineDef = load("res://data/engines/%s.tres" % eng_id) as EngineDef if ResourceLoader.exists("res://data/engines/%s.tres" % eng_id) else null
	var tur_id: String = gs.effective_mech("turbo")
	var turbo: TurboDef = load("res://data/engines/%s.tres" % tur_id) as TurboDef if ResourceLoader.exists("res://data/engines/%s.tres" % tur_id) else null
	var exh: ExhaustDef = gs.mech_def(String(gs.profile["exhaust"])) as ExhaustDef
	if PerfRules.on():
		exh = null                                              # T-600 (P3): escape so visual e som
	var gain: float = (turbo.torque_gain if turbo else 0.0) + (exh.torque_bonus if exh else 0.0)
	var bdef: BodyDef = BodyDef.find(body)
	var tq_mult: float = bdef.torque_mult if bdef != null else 1.0      # Canter: motor menor
	var torque: String = "%s N·m" % _thousands(roundi(eng.max_torque_nm * tq_mult)) if eng else "—"
	if gain > 0.0:
		torque += " (+%d%%)" % roundi(gain * 100.0)
	_line(doc, Tr.t("garage.torque"), torque)
	var engine_name: String = Tr.t("engine.canter_note") if body == "canter" else Tr.t("engine." + eng_id)
	_line(doc, Tr.t("garage.engine"), engine_name)
	_line(doc, Tr.t("garage.redline"), "%s rpm" % _thousands(roundi(eng.redline_rpm) if eng else 0))
	_line(doc, Tr.t("garage.capacity"), "%d t" % roundi(Contracts.capacity_t(body)))
	_line(doc, Tr.t("garage.carries"), Tr.t("garage.carries." + String(Contracts.body_kind(body))))
	_line(doc, Tr.t("garage.mass"), "%s kg" % _thousands(roundi(float(pv["mass"]))))
	_line(doc, Tr.t("garage.zero100"), "%.1f s" % float(pv["zero100"]))
	_line(doc, Tr.t("garage.rating"), "%d" % int(pv["rating"]))
	var sys: Dictionary = gs.profile["systems"]
	var health: String = "%d%% / %d%%" % [roundi(float(sys["engine"])), roundi(float(sys["steering"]))]
	var bad: bool = minf(float(sys["engine"]), float(sys["steering"])) <= 66.0
	_line(doc, Tr.t("garage.state"), health, KitPalette.STAMP if bad else KitPalette.INK)
	var rep: int = gs.total_repair_cost()
	_line(doc, Tr.t("garage.repairs_pending"), Tr.yen(rep) if rep > 0 else "—", KitPalette.STAMP if rep > 0 else KitPalette.INK)
	var b: Button = GarageKeys.neon(parent, Tr.t("garage.customize"), "spec:" + body)
	b.pressed.connect(on_customize)


## Linha impressa: nome e valor na mesma linha; valor comprido (nome do motor, o que leva) na linha de baixo.
static func _line(doc: PaperSlip, label: String, value: String, col: Color = KitPalette.INK) -> void:
	if label.length() + value.length() <= 21:          # ~23 letras da impressora cabem na largura da ficha
		doc.add_line(label, value, col, 13)
		return
	var l: Label = KitPalette.label(label, KitPalette.mono(), 13, KitPalette.INK)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(30, 0)
	doc.box.add_child(l)
	var v: Label = KitPalette.label(value, KitPalette.mono(), 13, col)
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.custom_minimum_size = Vector2(30, 0)
	doc.box.add_child(v)


## 12220 -> "12.220" (separador de milhar brasileiro).
static func _thousands(n: int) -> String:
	var s: String = str(absi(n))
	var out: String = ""
	while s.length() > 3:
		out = "." + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if n < 0 else "") + s + out
