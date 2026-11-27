class_name FreightKit
extends RefCounted
## T-334: the pieces of the FREIGHT MARKET in the UI kit of the T-328 (docs/DIRECAO_UI.md), same language as the
## garage of the T-333 (GarageKit, GarageKeys, GarageKitBars are reused, not copied):
##  - every contract of the board is a CARGO LABEL (printed paper pinned to the steel plate with two brass tacks):
##    printed pictogram of the cargo, cargo and weight, origin > destination, the value in panel digits and the red ink
##    stamp of the kind of cargo (FRÁGIL / PESADA / PERECÍVEL). The chosen label is pulled out of the row, lighter
##    (on top of the others) and its lamp on the steel is lit (never colour only);
##  - routes still locked by Fame are dark glass windows with the lock and the Fame they ask for in red LED.
## Only how things look: the contracts, the reasons and the rules come from GameState/Contracts untouched.

const INK_DIM := PaperSlip.INK_DIM
const SCENERY_KAMON: Dictionary = {"coast": "wave", "city": "road", "mountain": "road"}
const LAMP_ON := KitPalette.LED_GREEN
const SLIP_SHIFT: float = 10.0                  # the chosen label is pulled this much out of the row


## Paper of a cargo label: the kit paper with a brass tack at each top corner.
class SlipStyle extends GarageKitStyle:
	func _draw(ci: RID, rect: Rect2) -> void:
		super._draw(ci, rect)
		if rect.size.x > 40.0:
			for x in [rect.position.x + 9.0, rect.end.x - 9.0]:
				KitStyle.rivet(ci, Vector2(x, rect.position.y + 8.0), 2.6, KitPalette.GOLD.darkened(0.12))


## Printed arrow between origin and destination (the kit text fonts have no "→", T-333).
class Arrow extends Control:
	var col: Color = KitPalette.INK

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(18, 12)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER

	func _draw() -> void:
		var y: float = size.y * 0.5 + 1.0
		draw_line(Vector2(2, y), Vector2(size.x - 3, y), col, 1.6, true)
		draw_polyline(PackedVector2Array([Vector2(size.x - 8, y - 4), Vector2(size.x - 3, y), Vector2(size.x - 8, y + 4)]), col, 1.6, true)


static func arrow(col: Color) -> Arrow:
	var a := Arrow.new()
	a.col = col
	return a


## Everything the label and the sheet print about one contract (read only; the texts already translated).
static func info(gs: Node, c: Dictionary) -> Dictionary:
	var r: RouteDef = load("res://data/routes/%s.tres" % c["route"]) as RouteDef
	var cargo: CargoDef = load("res://data/cargo/%s.tres" % c["cargo"]) as CargoDef
	var trait_kind: String = String(c.get("trait", "normal"))
	var stamp: String = ""
	if trait_kind in ["fragile", "heavy", "perishable"]:
		stamp = Tr.t("market." + trait_kind)
	elif float(c.get("fragility", 1.0)) >= 1.5:
		stamp = Tr.t("market.fragile")
		trait_kind = "fragile"
	elif not trait_kind in ["fragile", "heavy", "perishable"]:
		trait_kind = "normal"
	var need: StringName = Contracts.needs_of(c)                 # T-145: so bau / so graneleira
	var dl: int = int(Contracts.deadline_of(c) if c.has("deadline_s") else r.deadline())   # T-354: contrato antigo
	var fr: Dictionary = FreightRace.info(c)                    # T-513: a rota de frete (nome, musica, hora/clima)
	return {
		"froute": fr, "froute_def": Contracts.freight_route_of(c),
		"key": "%s|%s|%s|%s" % [c["route"], c["cargo"], str(c["weight_t"]), str(c["reward"])],
		"cargo": Tr.t("cargo." + String(c["cargo"])), "weight": FreightMarket._num(float(c["weight_t"])),
		"heavy": float(c["weight_t"]) > gs.capacity_t(), "icon": cargo.icon if cargo else "package",
		"stamp": stamp, "trait": trait_kind, "need": Tr.t("market.needs." + String(need)) if need != &"any" else "",
		"origin": String(c["origin"]), "destination": String(c["destination"]),
		"route": Tr.t("route." + String(c["route"])), "scenery": Tr.t("scenery." + String(r.scenery)),
		"kamon": String(SCENERY_KAMON.get(String(r.scenery), "road")), "reward": EcoGame.contract_value(gs, c),
		"fatigue": EcoGame.route_fatigue(gs, String(c["route"])),   # T-434: valor na economia nova (x0,3, cansaco)
		"km": String(fr["km"]) if not fr.is_empty() else FreightMarket._km(r), "deadline": "%d:%02d" % [dl / 60, dl % 60],
		"reason": gs.contract_block_reason(c), "refusal": gs.rival_refusal(String(c["route"])),
		"fame": int(gs.fame()), "destaque": int(gs.destaque()),
	}


## Label in the display font with the empty room of Saira cut (compact rows, GoldText.tight_font).
static func display(txt: String, px: int, col: Color, black: bool = false) -> Label:
	var l: Label = KitPalette.label(txt, GoldText.tight_font(px, black), px, col)
	return l


## origin > destination in one row (the printed arrow in between).
static func route_line(origin: String, destination: String, px: int, col: Color, font: Font) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 4)
	for i in 2:                                        # city names are short: whole names, never cut
		var l: Label = KitPalette.label(origin if i == 0 else destination, font, px, col)
		l.name = "Origin" if i == 0 else "Destination"
		h.add_child(l)
		if i == 0:
			h.add_child(arrow(col))
	return h


## Glass strip of the bottom bar: ÚLTIMO ENTREGUE + green lamp + origin > destination + "pago 18.700 ¥" in LED.
static func last_strip(foot: HBoxContainer, last: Dictionary) -> HBoxContainer:
	var strip: HBoxContainer = GarageKitBars.strip(foot, Tr.t("market.last_caption"))
	var glass: Control = strip.get_parent() as Control
	glass.name = "LastFreight"
	glass.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	glass.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	strip.add_theme_constant_override("separation", 6)
	var lamp: StatusLed = GarageKit.lamp(KitPalette.LED_GREEN, 3.5)
	lamp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	strip.add_child(lamp)
	var line: HBoxContainer = route_line(String(last["origin"]), String(last["destination"]), 13, KitPalette.TEXT, KitPalette.text(true))
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	strip.add_child(line)
	strip.add_child(KitPalette.label(Tr.t("market.paid", [Tr.yen(int(last["paid"]))]), KitPalette.mono(), 13, KitPalette.LED_GREEN))
	return strip


# ------------------------------------------------------------------ the board

## One contract of the board: [lamp on the steel] [cargo label]. Returns the row (HBox) with metas "slip", "lamp",
## "pad" (the MarginContainer that pulls the chosen label out) and "info".
static func slip_row(inf: Dictionary) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "Contract"
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 4)
	var lamp: StatusLed = GarageKit.lamp(LAMP_ON, 3.6)
	lamp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lamp.set_on(0.0)
	row.add_child(lamp)
	var pad := MarginContainer.new()
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(pad)
	var blocked: bool = String(inf["reason"]) != ""
	var p := PanelContainer.new()
	p.name = "Slip"
	var s := SlipStyle.new()
	s.kind = KitStyle.Kind.PAPER
	s.tint = KitPalette.PAPER
	s.seed_i = String(inf["key"]).length()
	p.add_theme_stylebox_override("panel", s.pad(14, 13, 12, 9))
	pad.add_child(p)
	var ink: Color = INK_DIM if blocked else KitPalette.INK
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 10)
	p.add_child(h)
	var pic := TextureRect.new()                       # printed pictogram of the cargo (like a real cargo label)
	pic.texture = UiKit.icon(String(inf["icon"]))
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.custom_minimum_size = Vector2(28, 28)
	pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pic.modulate = ink
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(pic)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 1)
	h.add_child(v)
	var t: Label = display("%s · %s t" % [inf["cargo"], inf["weight"]], 18, ink)
	t.name = "Cargo"
	t.clip_text = true
	t.custom_minimum_size = Vector2(40, 0)
	v.add_child(LabelFit.attach(t, 12))
	v.add_child(route_line(String(inf["origin"]), String(inf["destination"]), 14, ink, KitPalette.text(true)))
	var sub: String = "%s · %s" % [inf["route"], inf["scenery"]]
	var fri: Dictionary = inf.get("froute", {})
	if not fri.is_empty():                             # T-513: the freight route and its time/climate
		sub = "%s · %s" % [fri["name"], fri["climate"]]
	if String(inf["need"]) != "":
		sub += " · " + String(inf["need"])
	var sl: Label = KitPalette.label(sub, KitPalette.text() if not fri.is_empty() else KitPalette.mono(), 11, INK_DIM)   # T-513: names with ō
	sl.name = "Sub"
	sl.clip_text = true
	sl.custom_minimum_size = Vector2(40, 0)
	v.add_child(LabelFit.attach(sl, 9))
	if String(inf["stamp"]) != "":
		h.add_child(stamp(String(inf["stamp"]), 84.0, String(inf["key"]).length(), blocked))
	var m := VBoxContainer.new()
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_theme_constant_override("separation", 0)
	m.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(m)
	var val: Label = KitPalette.label(Tr.yen(int(inf["reward"])), KitPalette.mono(), 19, ink)
	val.name = "Reward"
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	m.add_child(val)
	var km: Label = KitPalette.label("%s km · %s" % [inf["km"], inf["deadline"]], KitPalette.mono(), 11, INK_DIM)
	km.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	m.add_child(km)
	if blocked:                                        # why it cannot be taken, printed in red ink
		var why: Label = display(String(inf["reason"]), 13, KitPalette.STAMP, true)
		why.name = "Reason"
		why.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		m.add_child(why)
	row.set_meta("slip", p)
	row.set_meta("lamp", lamp)
	row.set_meta("pad", pad)
	row.set_meta("style", s)
	row.set_meta("info", inf)
	mark(row, false)
	return row


## Touch/click = `on_tap` (choose), Enter/A = `on_tap` + `on_accept`, keyboard focus = `on_tap` (GaragePreviewUi);
## the focus ring is the thin cyan one of the keys.
static func tappable(slip: Control, on_tap: Callable, on_accept: Callable) -> void:
	GaragePreviewUi.make_tappable(slip, on_tap, on_accept)
	var ring := StyleBoxFlat.new()
	ring.draw_center = false
	ring.border_color = GarageKit.FOCUS
	ring.set_border_width_all(2)
	ring.set_corner_radius_all(3)
	ring.set_expand_margin_all(2)
	slip.add_theme_stylebox_override("focus", ring)


## Chosen look of a board row: lamp lit, the label pulled out of the row and catching more light (on top).
static func mark(row: Control, on: bool) -> void:
	(row.get_meta("lamp") as StatusLed).set_on(1.0 if on else 0.0)
	var pad: MarginContainer = row.get_meta("pad")
	pad.add_theme_constant_override("margin_left", int(SLIP_SHIFT) if on else 0)
	pad.add_theme_constant_override("margin_right", 0 if on else int(SLIP_SHIFT))
	var s: GarageKitStyle = row.get_meta("style")
	var blocked: bool = String((row.get_meta("info") as Dictionary)["reason"]) != ""
	s.tint = KitPalette.PAPER.lightened(0.05) if on else KitPalette.PAPER.darkened(0.12 if blocked else 0.05)
	row.set_meta("kit_on", on)


## Red ink stamp of the kind of cargo (rect, a few degrees turned). Blocked labels get it in dry, paler ink.
static func stamp(words: String, w: float, seed_i: int, pale: bool = false) -> Hanko:
	var hk: Hanko = Hanko.make(PackedStringArray([words.to_upper()]), w, Hanko.Shape.RECT, Color(KitPalette.STAMP, 0.55 if pale else 1.0))
	hk.name = "Stamp"
	hk.turn_deg = -7.0
	hk.seed_i = seed_i
	hk.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return hk


## A route still locked by Fame: dark glass window (crest of the scenery, name, rival, best time, value, the lock and
## the Fame it asks for in red LED). Not a button: there is nothing to do with it yet.
static func locked_row(gs: Node, r: RouteDef) -> PanelContainer:
	var p := PanelContainer.new()
	p.name = "Locked"
	p.set_meta("locked_route", String(r.id))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", GarageKit.glass_box(KitPalette.NAVY).pad(10, 6, 10, 6))
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 10)
	p.add_child(h)
	h.add_child(KamonIcon.make(String(SCENERY_KAMON.get(String(r.scenery), "road")), 26.0, Color(KitPalette.STEEL, 0.8)))
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 0)
	h.add_child(v)
	var n: Label = display(Tr.t("route." + String(r.id)), 16, KitPalette.TEXT_DIM)
	n.clip_text = true
	n.custom_minimum_size = Vector2(40, 0)
	v.add_child(LabelFit.attach(n, 11))
	var rival: RivalDef = RivalCatalog.find(String(r.rival_id))
	var sub: String = "%s · %s: %s" % [Tr.t("scenery." + String(r.scenery)), Tr.t("campaign.rival"), RivalDef.shown_name(rival) if rival else "-"]
	var sl: Label = KitPalette.label(sub, KitPalette.text(), 12, Color(KitPalette.TEXT_DIM, 0.85))
	sl.clip_text = true
	sl.custom_minimum_size = Vector2(40, 0)
	v.add_child(LabelFit.attach(sl, 10))
	var rec: Dictionary = (gs.profile["routes_done"] as Dictionary).get(String(r.id), {})
	if RaceRecord.best_time(rec, String(r.id)) >= 0.0:   # T-328: a lost race leaves no best_time (used to crash)
		v.add_child(KitPalette.label("%s %s" % [Tr.t("campaign.best").to_upper(), RaceRecord.shown(rec, String(r.id), "")], KitPalette.mono(), 12, KitPalette.LED_GREEN))
	var m := VBoxContainer.new()
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_theme_constant_override("separation", 0)
	m.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(m)
	var val: Label = KitPalette.label(Tr.yen(r.freight), KitPalette.mono(), 15, Color(KitPalette.LED_AMBER, 0.55))
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	m.add_child(val)
	var km: Label = KitPalette.label("%s km" % FreightMarket._km(r), KitPalette.mono(), 11, KitPalette.TEXT_DIM)
	km.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	m.add_child(km)
	var lock := HBoxContainer.new()                    # the lock + "120 FAMA" in red LED
	lock.name = "Lock"
	lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lock.add_theme_constant_override("separation", 4)
	lock.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lock.custom_minimum_size = Vector2(92, 0)
	lock.alignment = BoxContainer.ALIGNMENT_END
	var ic := TextureRect.new()
	ic.texture = UiKit.icon("lock")
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.custom_minimum_size = Vector2(15, 15)
	ic.modulate = KitPalette.LED_RED
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lock.add_child(ic)
	lock.add_child(KitPalette.label(Tr.t("market.locked", [r.fame_required]), KitPalette.mono(), 14, KitPalette.LED_RED))
	h.add_child(lock)
	return p
