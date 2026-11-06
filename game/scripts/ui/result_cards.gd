class_name ResultCards
extends RefCounted
## T-310: the five information groups of the result screen, built from the result Dictionary of
## RaceRules.build_result (no number is recalculated here: every value is read from it, formatted by ResultText/Tr):
##   A Desempenho (time, deadline, overtakes, truck Destaque, Fame), B Financeiro (freight, losses/bonuses, PAYMENT
##   RECEIVED or a clear "SEM PAGAMENTO"), C Condição do caminhão (engine/steering/cargo bars), D Danos (each damaged
##   part with icon, state and integrity), E Resumo (short chips).
## Builders return the card and push what the ceremony animates into `anim` ("rows", "bars", "damages", labels).

const CARD_BG := Color(0.05, 0.08, 0.15, 0.74)
const CARD_EDGE := Color(0.96, 0.8, 0.35, 0.22)
const ROW_PX: int = 13
const MAX_DAMAGES: int = 3


static func card(title_key: String, icon_name: String, accent: Color = UiTheme.GOLD) -> Array:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb: StyleBoxFlat = UiTheme.box(CARD_BG, CARD_EDGE, 1, 6, 8)
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	p.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -2)
	p.add_child(v)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 5)
	head.add_child(UiKit._icon_rect(icon_name, 13, accent))
	var l: Label = UiKit.heading(Tr.t(title_key).to_upper(), 12, accent)
	head.add_child(l)
	v.add_child(head)
	return [p, v]


static func row(left: String, right: String, right_color: Color, px: int = ROW_PX, left_color: Color = UiTheme.TEXT_DIM) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l: Label = UiTheme.label(left, px, left_color)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.clip_text = true
	l.custom_minimum_size = Vector2(20, 0)
	h.add_child(l)
	var r: Label = UiTheme.label(right, px + 1, right_color)
	r.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	r.add_theme_font_override("font", UiTheme.heading_font(true))
	h.add_child(r)
	return h


## A: tempo, prazo (+ folga), ultrapassagens, Destaque, Fama (counts up).
static func performance(res: Dictionary, anim: Dictionary) -> PanelContainer:
	var c: Array = card("result.card_perf", "gauge")
	var v: VBoxContainer = c[1]
	var won: bool = String(res.get("outcome", "win")) == "win"
	var deadline: String = ResultText.clock(float(res.get("deadline", 0.0)))
	if won and float(res.get("deadline", 0.0)) > 0.0:
		deadline += "  ·  " + Tr.t("result.spare_short", [ResultText.clock(float(res.get("time_left", 0.0)))])
	var rows: Array = [
		[Tr.t("result.time"), ResultText.race_clock(float(res.get("time", 0.0))), UiTheme.TEXT],
		[Tr.t("result.deadline"), deadline, UiTheme.TEXT if won else UiTheme.BAD],
		[Tr.t("result.overtakes_row"), str(int(res.get("overtakes", 0))), UiTheme.TEXT],
		[Tr.t("result.destaque"), str(int(res.get("destaque", 0))), UiTheme.TEXT],
		[Tr.t("result.fame"), "+%d" % int(res.get("fame", 0)), UiTheme.CYAN],
	]
	for i in rows.size():
		var r: HBoxContainer = row(String(rows[i][0]), String(rows[i][1]), rows[i][2])
		v.add_child(r)
		(anim["rows"] as Array).append(r)
		if i == rows.size() - 1:
			anim["fame_label"] = r.get_child(1)
	return c[0]


## B: frete, perda de carga, bonus de posicao (e de estilo, T-308 etapa 2), PAGAMENTO RECEBIDO ou SEM PAGAMENTO.
static func finance(res: Dictionary, anim: Dictionary) -> PanelContainer:
	var c: Array = card("result.card_money", "coins")
	var v: VBoxContainer = c[1]
	var won: bool = String(res.get("outcome", "win")) == "win"
	var rows: Array = [[Tr.t("result.freight"), Tr.yen(int(res.get("freight", 0))), UiTheme.TEXT if won else UiTheme.TEXT_DIM]]
	if won:
		var loss: int = int(res.get("cargo_loss_yen", 0))
		rows.append([Tr.t("result.cargo_row"), ("-" + Tr.yen(loss)) if loss > 0 else Tr.yen(0), UiTheme.BAD if loss > 0 else UiTheme.TEXT_DIM])
		rows.append([Tr.t("result.position_bonus"), "+" + Tr.yen(int(res.get("position_bonus", 0))), UiTheme.GOOD])
		if int(res.get("style_bonus", 0)) > 0:
			rows.append([Tr.t("result.style_bonus", [int(res.get("style_best", 0))]), "+" + Tr.yen(int(res["style_bonus"])), UiTheme.GOOD])
	for r0 in rows:
		var r: HBoxContainer = row(String(r0[0]), String(r0[1]), r0[2])
		v.add_child(r)
		(anim["rows"] as Array).append(r)
	var line := ColorRect.new()
	line.color = Color(UiTheme.GOLD, 0.25)
	line.custom_minimum_size = Vector2(0, 1)
	v.add_child(line)
	var paid: bool = int(res.get("pay", 0)) > 0
	var cap: Label = UiKit.heading(Tr.t("result.pay_received" if paid else "result.no_pay").to_upper(), 11, UiTheme.PINK if paid else UiTheme.BAD)
	v.add_child(cap)
	if paid:
		var pay: Label = UiKit.heading(Tr.yen(int(res.get("pay", 0))), 24, UiTheme.GOLD)
		pay.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		v.add_child(pay)
		anim["pay_label"] = pay
	else:
		var why: Label = UiTheme.label(ResultText.no_pay_reason(res), 12, UiTheme.TEXT_DIM)
		why.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		why.custom_minimum_size = Vector2(120, 0)
		v.add_child(why)
		var zero: Label = UiKit.heading(Tr.yen(0), 22, UiTheme.TEXT_DIM)
		zero.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		v.add_child(zero)
		anim["pay_label"] = zero
	return c[0]


## C: motor, direcao, carga em barras (mesma conta de sempre: % do sistema arredondado).
static func condition(res: Dictionary, anim: Dictionary) -> PanelContainer:
	var c: Array = card("result.card_truck", "truck")
	var v: VBoxContainer = c[1]
	var sys: Dictionary = res.get("systems", {}) as Dictionary
	for k in ["engine", "steering", "cargo"]:
		var b := ResultBar.new()
		b.label = Tr.t("result.sys_" + k).capitalize()
		b.pct = roundi(float(sys.get(k, 100.0)))
		v.add_child(b)
		(anim["bars"] as Array).append(b)
	return c[0]


## D: pecas danificadas (icone, nome, estado e integridade); o resto vai para a garagem (REPARO).
static func damage(res: Dictionary, anim: Dictionary) -> PanelContainer:
	var c: Array = card("result.card_damage", "wrench", UiTheme.PINK)
	var v: VBoxContainer = c[1]
	var damaged: Array = (res.get("parts", []) as Array).filter(func(p: Dictionary) -> bool: return String(p.get("state", "ok")) != "ok")
	if damaged.is_empty():
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 6)
		h.add_child(UiKit._icon_rect("circle-check", 14, UiTheme.GOOD))
		h.add_child(UiTheme.label(Tr.t("result.no_damage"), ROW_PX, UiTheme.GOOD))
		v.add_child(h)
		return c[0]
	for i in mini(damaged.size(), MAX_DAMAGES):
		var r := ResultDamageRow.new()
		r.setup(damaged[i] as Dictionary)
		v.add_child(r)
		(anim["damages"] as Array).append(r)
	if damaged.size() > MAX_DAMAGES:
		# T-312: on the title line (right side), not a line of its own: long part names may take 2 lines each and the
		# panel must still fit 540 units high with CONTINUE.
		var head: HBoxContainer = v.get_child(0) as HBoxContainer
		var more: Label = UiTheme.label(Tr.t("result.more_in_garage", [damaged.size() - MAX_DAMAGES]), 11, UiTheme.TEXT_DIM)
		more.name = "MoreInGarage"
		more.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		more.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		more.custom_minimum_size = Vector2(20, 0)
		head.add_child(LabelFit.attach(more, 9))
	return c[0]


## E: resumo em etiquetas curtas (uma por assunto, sem bloco de texto).
static func summary(res: Dictionary) -> PanelContainer:
	var c: Array = card("result.card_summary", "list")
	var f := HFlowContainer.new()
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.add_theme_constant_override("h_separation", 4)
	f.add_theme_constant_override("v_separation", 3)
	(c[1] as VBoxContainer).add_theme_constant_override("separation", 3)
	(c[1] as VBoxContainer).add_child(f)
	for ch in ResultText.chips(res):
		var p := PanelContainer.new()
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_theme_stylebox_override("panel", UiTheme.box(Color(0.03, 0.05, 0.1, 0.8), Color(ch[2], 0.45), 1, 10, 3))
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 4)
		h.add_child(UiKit._icon_rect(String(ch[0]), 12, ch[2]))
		h.add_child(UiTheme.label(String(ch[1]), 11, UiTheme.TEXT))
		p.add_child(h)
		f.add_child(p)
	return c[0]
