class_name ResultKitCards
extends RefCounted
## T-328: the groups of the result screen built with the UI kit (docs/DIRECAO_UI.md), replacing the flat cards of
## the T-310 (ResultCards stays for its pure helpers and MAX_DAMAGES). Same data, nothing recalculated: every value is
## read from the result Dictionary of RaceRules.build_result (+ grade/highlights) and formatted by ResultText / Tr.
##   Desempenho = dark LCD well with engraved names and amber panel numbers; Condição = segmented LED bars;
##   Financeiro = the freight RECEIPT (paper) whose lines add up to the payment + the ink stamp PAGO / NÃO PAGO;
##   Danos = workshop rows (icon, name, state, small LED gauge); Resumo = small metal tags with a status LED.
## Builders push what the ceremony animates into `anim` ("rows", "bars", "damages", "receipt", "hanko", labels).

const ROW_PX: int = 13
const GROUP_OVERLAP: int = -6                     # the group tag sits on the top edge of its window


## Group title: an engraved brass tag with the crest of the subject.
static func group_title(key: String, kamon: String, tint: Color = EngravedTag.BRASS) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 5)
	h.add_child(KamonIcon.make(kamon, 18, KitPalette.GOLD))
	h.add_child(EngravedTag.make(Tr.t(key), 12, tint))
	h.z_index = 1                                  # riveted over the top edge of the window under it (box separation < 0)
	return h


static func _well(v_sep: int = 0) -> Array:
	var w: PanelContainer = MetalPlate.well(KitPalette.NAVY)
	(w.get_theme_stylebox("panel") as StyleBox).content_margin_top = 4 - GROUP_OVERLAP   # room under the tag (10 px)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", v_sep)
	w.add_child(v)
	return [w, v]


## A: tempo, prazo (+ folga), ultrapassagens, Destaque, Fama, in panel numbers.
static func performance(res: Dictionary, anim: Dictionary) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", GROUP_OVERLAP)
	box.add_child(group_title("result.card_perf", "gauge"))
	var wv: Array = _well()
	box.add_child(wv[0])
	var won: bool = String(res.get("outcome", "win")) == "win"
	var deadline: String = ResultText.clock(float(res.get("deadline", 0.0)))
	if won and float(res.get("deadline", 0.0)) > 0.0:
		deadline += " · " + Tr.t("result.spare_short", [ResultText.clock(float(res.get("time_left", 0.0)))])
	var rows: Array = [
		[Tr.t("result.time"), float(res.get("time", 0.0)), CountUpLabel.Fmt.CLOCK, KitPalette.LED_AMBER, ""],
		[Tr.t("result.deadline"), 0.0, CountUpLabel.Fmt.INT, KitPalette.LED_AMBER if won else KitPalette.LED_RED, deadline],
		[Tr.t("result.overtakes_row"), float(int(res.get("overtakes", 0))), CountUpLabel.Fmt.INT, KitPalette.LED_AMBER, ""],
		[Tr.t("result.destaque"), float(int(res.get("destaque", 0))), CountUpLabel.Fmt.INT, KitPalette.LED_AMBER, ""],
		[Tr.t("result.fame"), float(int(res.get("fame", 0))), CountUpLabel.Fmt.PLUS_INT, KitPalette.CYAN, ""],
	]
	for i in rows.size():
		var h := HBoxContainer.new()
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var l: Label = KitPalette.label(String(rows[i][0]), KitPalette.text(), ROW_PX, KitPalette.TEXT_DIM)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.custom_minimum_size = Vector2(20, 0)
		h.add_child(LabelFit.attach(l, 10))
		var val: Label
		if String(rows[i][4]) != "":
			val = KitPalette.label(String(rows[i][4]), KitPalette.mono(), ROW_PX + 2, rows[i][3])
			val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		else:
			val = CountUpLabel.make(float(rows[i][1]), rows[i][2], ROW_PX + 2, rows[i][3])
			anim["counters"] = (anim.get("counters", []) as Array) + [val]
		h.add_child(val)
		(wv[1] as VBoxContainer).add_child(h)
		(anim["rows"] as Array).append(h)
		if i == rows.size() - 1:
			anim["fame_label"] = val
	return box


## C: motor, direção, carga as segmented LED bars (same % as always: the system value rounded).
static func condition(res: Dictionary, anim: Dictionary) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", GROUP_OVERLAP)
	box.add_child(group_title("result.card_truck", "wheel"))
	var wv: Array = _well(2)
	box.add_child(wv[0])
	var sys: Dictionary = res.get("systems", {}) as Dictionary
	for k in ["engine", "steering", "cargo"]:
		var b: LedBar = LedBar.make(Tr.t("result.sys_" + k).capitalize(), roundi(float(sys.get(k, 100.0))), 14)
		(wv[1] as VBoxContainer).add_child(b)
		(anim["bars"] as Array).append(b)
	return box


## B: the freight receipt. Lines of ResultText.pay_breakdown (they add up to the payment), the total and the stamp.
static func finance(res: Dictionary, anim: Dictionary) -> Control:
	var won: bool = String(res.get("outcome", "win")) == "win"
	var paid: bool = int(res.get("pay", 0)) > 0
	var paper: PaperSlip = PaperSlip.make()
	paper.add_title(Tr.t("result.receipt_title"))
	for line in ResultText.pay_breakdown(res):
		var key: String = String(line[0])
		var yen: int = int(line[1])
		var txt: String = Tr.yen(yen) if key == "result.freight" or yen == 0 else (("+" if yen > 0 else "-") + Tr.yen(absi(yen)))
		var col: Color = KitPalette.INK
		if key != "result.freight" and yen < 0:
			col = KitPalette.STAMP
		elif not won:
			col = PaperSlip.INK_DIM
		paper.add_line(Tr.t(key, line[2] as Array), txt, col, 12)
		(anim["rows"] as Array).append(paper.rows[paper.rows.size() - 1])
	paper.add_rule()
	var cap: String = Tr.t("result.pay_received" if paid else "result.no_pay").to_upper()
	var total: Label = paper.add_total(cap, Tr.yen(int(res.get("pay", 0))), KitPalette.INK if paid else PaperSlip.INK_DIM)
	(paper.rows[paper.rows.size() - 1].get_child(0) as Label).add_theme_color_override("font_color", KitPalette.INK if paid else KitPalette.STAMP)
	anim["pay_label"] = total
	if not paid:
		var why: Label = KitPalette.label(ResultText.no_pay_reason(res), KitPalette.text(true), 12, KitPalette.STAMP)
		why.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		why.custom_minimum_size = Vector2(120, 0)
		paper.box.add_child(why)
	var words: PackedStringArray = Tr.t("result.stamp_paid" if paid else "result.stamp_unpaid").split("|")
	var hanko: Hanko = Hanko.make(words, 54.0, Hanko.Shape.ROUND)
	hanko.turn_deg = -12.0 if paid else 9.0
	hanko.seed_i = 5 if paid else 8
	anim["hanko"] = hanko
	anim["receipt"] = paper
	return _overlay(paper, hanko, Vector2(0.87, -0.04))       # top right, beside the title, over the torn top edge: no number under it


## Puts `top` over `base` (no Container would let it overlap): `at` = where its centre goes, in fractions of the base.
static func _overlay(base: Control, top: Control, at: Vector2) -> Control:
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(base)
	holder.add_child(top)
	var fit := func() -> void:
		holder.custom_minimum_size = base.get_combined_minimum_size()
	var place := func() -> void:
		base.position = Vector2.ZERO
		base.size = holder.size
		var ts: Vector2 = top.get_combined_minimum_size()
		top.size = ts
		top.position = Vector2(holder.size.x * at.x - ts.x * 0.5, holder.size.y * at.y - ts.y * 0.2).round()
	base.minimum_size_changed.connect(fit)
	holder.resized.connect(place)
	fit.call()
	return holder


## D: damaged parts (icon, name, state, small LED gauge); the rest goes to the garage (REPARO).
static func damage(res: Dictionary, anim: Dictionary) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", GROUP_OVERLAP)
	var head: HBoxContainer = group_title("result.card_damage", "wrench")
	box.add_child(head)
	var wv: Array = _well(1)
	box.add_child(wv[0])
	var v: VBoxContainer = wv[1]
	var crash: String = ResultText.crash_line(res)       # T-436: only with the new economy (reparo_tempo) on
	if crash != "":
		var cl: Label = KitPalette.label(crash, KitPalette.text(), 11, KitPalette.TEXT_DIM)
		cl.name = "CrashCost"
		cl.custom_minimum_size = Vector2(20, 0)
		v.add_child(LabelFit.attach(cl, 9, true))
	var damaged: Array = (res.get("parts", []) as Array).filter(func(p: Dictionary) -> bool: return String(p.get("state", "ok")) != "ok")
	if damaged.is_empty():
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 6)
		h.add_child(StatusLed.make(StatusLed.State.OK, 4.0))
		h.add_child(KitPalette.label(Tr.t("result.no_damage"), KitPalette.text(true), ROW_PX, KitPalette.LED_GREEN))
		v.add_child(h)
		return box
	for i in mini(damaged.size(), ResultCards.MAX_DAMAGES):
		var r := ResultDamageRow.new()
		r.setup(damaged[i] as Dictionary)
		v.add_child(r)
		(anim["damages"] as Array).append(r)
	if damaged.size() > ResultCards.MAX_DAMAGES:
		var more: Label = KitPalette.label(Tr.t("result.more_in_garage", [damaged.size() - ResultCards.MAX_DAMAGES]), KitPalette.text(), 11, KitPalette.TEXT_DIM)
		more.name = "MoreInGarage"
		more.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		more.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		more.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		more.custom_minimum_size = Vector2(20, 0)
		head.add_child(LabelFit.attach(more, 9))
	return box


## E: short summary chips as small metal tags with a status LED (one per subject, no block of text).
static func summary(res: Dictionary) -> HFlowContainer:
	var f := HFlowContainer.new()
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.add_theme_constant_override("h_separation", 5)
	f.add_theme_constant_override("v_separation", 3)
	for ch in ResultText.chips(res):
		var p := PanelContainer.new()
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var st: KitStyle = KitStyle.make(KitStyle.Kind.GLASS, KitPalette.STEEL_DARK)
		st.content_margin_left = 7
		st.content_margin_right = 8
		st.content_margin_top = 2
		st.content_margin_bottom = 2
		p.add_theme_stylebox_override("panel", st)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 5)
		var col: Color = ch[2]
		var state: StatusLed.State = StatusLed.State.OK
		if col == UiTheme.WARN:
			state = StatusLed.State.WARN
		elif col == UiTheme.BAD:
			state = StatusLed.State.BAD
		elif col == UiTheme.TEXT_DIM:
			state = StatusLed.State.OFF
		h.add_child(StatusLed.make(state, 3.5))
		h.add_child(KitPalette.label(String(ch[1]), KitPalette.text(), 11, KitPalette.TEXT))
		p.add_child(h)
		f.add_child(p)
	return f
