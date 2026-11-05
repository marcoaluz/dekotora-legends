class_name ResultScreen
extends Control
## Tela de resultado da corrida (P33, T-138): titulo (vitoria / derrota / tempo esgotado), frases simples do que
## aconteceu (ResultText), numeros do frete a esquerda e os danos a direita. Layout por containers, centralizado:
## cabe em 960x540 e em celular comprido (20:9). Recebe o Dictionary de RaceRules.build_result.
## Use num CanvasLayer SEM escala. Emite `continue_pressed` no botao.
## T-308 (B1/B2/B4): "cerimonia" (ResultCeremony): o pagamento e a Fama sobem contando com moedas, a placa laqueada da
## nota (ResultGradePlate, 極/優/良/可) cai com o taiko e a faixa NOVO RECORDE (ResultHighlight) brilha. O primeiro
## toque/tecla/botao pula a animacao (mostra tudo pronto); o seguinte e o CONTINUAR de sempre.
## Depuracao: `-- --result-at=S` congela a cerimonia em S segundos (capturas).

signal continue_pressed

const SKIP_GUARD_S: float = 0.3              # depois de pular, o mesmo toque (mouse emulado/soltar) nao continua
const SFX_COIN := "coin_tick"
const SFX_FAME := "fame_up"
const SFX_STAMP := "vs_taiko_hit"
const SFX_RECORD := "record_sparkle"

var _res: Dictionary = {}
var continue_button: Button
var ceremony: ResultCeremony
var plate: ResultGradePlate
var highlight: ResultHighlight
var _panel: Control
var _pay_label: Label
var _fame_label: Label
var _frozen: bool = false
var _guard: float = 0.0
var quiet: bool = false                     # testes: sem sons nem vibracao


func show_result(res: Dictionary) -> void:
	_res = res
	theme = UiTheme.make()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	for c in get_children():
		c.queue_free()
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.02, 0.07, 0.72)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	var margin: MarginContainer = UiKit.screen_margin(24, 14)
	add_child(margin)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(center)
	var panel: PanelContainer = UiKit.glass_panel(0.94)
	panel.custom_minimum_size = Vector2(820, 0)
	center.add_child(panel)
	_panel = panel
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	panel.add_child(v)
	var won: bool = String(res.get("outcome", "win")) == "win"
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	v.add_child(head)
	highlight = ResultHighlight.new()
	highlight.setup(res.get("highlights", []) as Array)
	highlight.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(highlight)
	var title: Label = UiKit.heading(ResultText.title(res), 40, UiTheme.GOLD if won else UiTheme.BAD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	var right := HBoxContainer.new()               # mesma largura da faixa: o titulo fica centralizado
	right.custom_minimum_size = Vector2(ResultHighlight.SIZE.x, 0)
	right.alignment = BoxContainer.ALIGNMENT_END
	head.add_child(right)
	plate = ResultGradePlate.new()
	plate.setup(int(res.get("grade", RaceGrade.of(res))))
	plate.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	right.add_child(plate)
	var lines: Array[String] = ResultText.lines(res)
	var why: Label = _wrap(lines[0], 17, UiTheme.TEXT)
	why.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(why)
	v.add_child(UiKit.divider())
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 22)
	v.add_child(cols)
	cols.add_child(_numbers(won))
	cols.add_child(_story(lines.slice(1)))
	continue_button = UiKit.primary_button(Tr.t("result.continue"), "play", Vector2(240, 42))
	continue_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	continue_button.pressed.connect(_on_continue)
	v.add_child(continue_button)
	continue_button.grab_focus.call_deferred()
	ceremony = ResultCeremony.from_result(res)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--result-at="):
			_frozen = true
			ceremony.step(float(a.substr(12)))
	_apply_look()
	visible = true


func _on_continue() -> void:
	if ceremony != null and not ceremony.done():
		skip()
		return
	if _guard > 0.0:
		return
	continue_pressed.emit()


## Mostra tudo pronto (numeros finais, placa e faixa no lugar), sem sons.
func skip() -> void:
	if ceremony == null or ceremony.done():
		return
	ceremony.skip()
	_guard = SKIP_GUARD_S
	_apply_look()


func _input(event: InputEvent) -> void:
	if ceremony == null or ceremony.done() or _frozen or not visible:
		return
	if _is_press(event):
		skip()
		get_viewport().set_input_as_handled()


static func _is_press(event: InputEvent) -> bool:
	if event is InputEventKey:
		return (event as InputEventKey).pressed and not (event as InputEventKey).echo
	if event is InputEventMouseButton:
		return (event as InputEventMouseButton).pressed
	if event is InputEventScreenTouch:
		return (event as InputEventScreenTouch).pressed
	if event is InputEventJoypadButton:
		return (event as InputEventJoypadButton).pressed
	return false


func _process(delta: float) -> void:
	_guard = maxf(_guard - delta, 0.0)
	if ceremony == null:
		return
	if not _frozen and not ceremony.done():
		var evs: Array[String] = ceremony.step(delta)
		if not quiet:
			_play(evs)
	_apply_look()


## Sons e vibracao dos eventos da cerimonia (no maximo uma moeda por quadro).
func _play(evs: Array[String]) -> void:
	var bus: Node = get_tree().root.get_node_or_null("AudioBus") if is_inside_tree() else null
	var coin: bool = false
	for e in evs:
		match e:
			"coin":
				coin = true
			"fame_done":
				if bus != null:
					bus.play_sfx(SFX_FAME, -6.0)
			"stamp":
				if bus != null:
					bus.play_sfx(SFX_STAMP, -2.0)
				Haptics.pulse(35.0)
			"highlight":
				if bus != null:
					bus.play_sfx(SFX_RECORD, -4.0)
	if coin and bus != null:
		bus.play_sfx(SFX_COIN, -9.0, 1.0 + 0.45 * ceremony.pay_progress())


func _apply_look() -> void:
	if ceremony == null:
		return
	if _panel != null:
		_panel.modulate.a = ceremony.fade()
	if _pay_label != null:
		_pay_label.text = Tr.yen(ceremony.pay_shown())
	if _fame_label != null:
		_fame_label.text = "+%d" % ceremony.fame_shown()
	if plate != null:
		plate.set_stamp(ceremony.stamp())
	if highlight != null:
		highlight.set_reveal(ceremony.highlight())
		highlight.set_shine(ceremony.since_highlight())


## Coluna da esquerda: tempo, prazo, frete, perdas, bonus e o PAGAMENTO em destaque.
func _numbers(won: bool) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(330, 0)
	col.add_theme_constant_override("separation", 2)
	var rows: Array = [
		[Tr.t("result.time"), ResultText.race_clock(float(_res.get("time", 0.0))), UiTheme.TEXT],
		[Tr.t("result.deadline"), ResultText.clock(float(_res.get("deadline", 0.0))), UiTheme.TEXT],
		[Tr.t("result.freight"), Tr.yen(int(_res.get("freight", 0))), UiTheme.TEXT if won else UiTheme.TEXT_DIM],
	]
	if won:
		rows.append([Tr.t("result.cargo_row"), "-" + Tr.yen(int(_res.get("cargo_loss_yen", 0))), UiTheme.BAD if int(_res.get("cargo_loss_yen", 0)) > 0 else UiTheme.TEXT])
		rows.append([Tr.t("result.position_bonus"), "+" + Tr.yen(int(_res.get("position_bonus", 0))), UiTheme.GOOD])
	rows.append([Tr.t("result.overtakes_row"), str(int(_res.get("overtakes", 0))), UiTheme.TEXT])
	rows.append([Tr.t("result.destaque"), str(int(_res.get("destaque", 0))), UiTheme.TEXT])
	rows.append([Tr.t("result.fame"), "+%d" % int(_res.get("fame", 0)), UiTheme.CYAN])
	for r in rows:
		var row: HBoxContainer = _row(String(r[0]), String(r[1]), 16, r[2])
		col.add_child(row)
		if String(r[0]) == Tr.t("result.fame"):
			_fame_label = row.get_child(1) as Label
	col.add_child(UiKit.divider())
	var pay_row: HBoxContainer = _row(Tr.t("result.pay"), Tr.yen(int(_res.get("pay", 0))), 22, UiTheme.GOLD if won else UiTheme.TEXT_DIM, UiTheme.PINK)
	col.add_child(pay_row)
	_pay_label = pay_row.get_child(1) as Label
	return col


## Coluna da direita: frases (carga, pecas, fama) e a lista das pecas danificadas + sistemas.
func _story(lines: Array) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 4)
	col.add_child(UiKit.heading(Tr.t("result.summary"), 16, UiTheme.PINK))
	for l in lines:
		col.add_child(_wrap("• " + String(l), 15, UiTheme.TEXT))
	col.add_child(UiKit.heading(Tr.t("result.damage"), 16, UiTheme.PINK))
	var damaged: Array = (_res.get("parts", []) as Array).filter(func(p: Dictionary) -> bool: return String(p.get("state", "ok")) != "ok")
	var shown: int = 0
	for p in damaged:
		if shown >= 3:                       # o resto fica na garagem (aba REPARO); a tela nao cresce sem fim
			col.add_child(UiTheme.label("+%d…" % (damaged.size() - shown), 14, UiTheme.TEXT_DIM))
			break
		var st: String = String(p["state"])
		col.add_child(_row(Tr.t("part." + String(p["id"])), ResultText.state_name(st), 14, ResultText.state_color(st)))
		shown += 1
	var sys: Dictionary = _res.get("systems", {}) as Dictionary
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	for k in ["engine", "steering", "cargo"]:
		var pct: int = roundi(float(sys.get(k, 100.0)))
		var c: Color = UiTheme.GOOD if pct >= 80 else (UiTheme.WARN if pct >= 50 else UiTheme.BAD)
		h.add_child(UiTheme.label("%s %d%%" % [Tr.t("result.sys_" + k), pct], 14, c))
	col.add_child(h)
	return col


func _row(left: String, right: String, size: int, right_color: Color, left_color: Color = UiTheme.TEXT_DIM) -> HBoxContainer:
	var h := HBoxContainer.new()
	var l: Label = UiTheme.label(left, size, left_color)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.clip_text = true
	h.add_child(l)
	var r: Label = UiTheme.label(right, size, right_color)
	r.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	h.add_child(r)
	return h


func _wrap(text: String, size: int, color: Color) -> Label:
	var l: Label = UiTheme.label(text, size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(200, 0)
	return l


## Resultado de mentira para capturas/depuracao (`--demo=result|result_lose|result_timeout|result_first`). Nao toca no perfil.
static func demo_result(kind: String) -> Dictionary:
	var parts: Array = [{"id": "fb_wrap_chrome", "state": "dent", "dur": 30.0, "max": 60.0},
			{"id": "rb_chrome", "state": "broken", "dur": 0.0, "max": 50.0},
			{"id": "hub_chrome", "state": "ok", "dur": 40.0, "max": 40.0}]
	var hl: Array = [{"kind": "record_time", "old": 191.12, "new": 184.37}, {"kind": "destaque", "old": 36, "new": 42}]
	var res: Dictionary = {"position": 1, "time": 184.37, "outcome": "win", "deadline": 240.0, "time_left": 55.63,
		"cargo": 0.85, "cargo_loss": 0.06, "cargo_loss_yen": 2880, "cargo_trait": "fragile", "cargo_hits": 2,
		"cargo_touches": 3, "cargo_from_damage": 0.0, "destaque": 42, "freight": 48000, "position_bonus": 9600,
		"fame": 118, "pay": 66520, "overtakes": 5, "parts": parts, "systems": {"engine": 92.0, "steering": 71.0, "cargo": 85.0},
		"highlights": hl}
	match kind:
		"result_lose":
			res.merge({"position": 2, "outcome": "lose_rival", "time_left": 40.0, "fame": 0, "pay": 0, "position_bonus": 0,
				"cargo_trait": "normal", "highlights": []}, true)
		"result_timeout":
			res.merge({"position": 4, "outcome": "timeout", "time": 240.0, "time_left": 0.0, "fame": 0, "pay": 0,
				"position_bonus": 0, "cargo_loss": 0.0, "cargo_hits": 0, "cargo_touches": 0, "parts": [], "highlights": []}, true)
		"result_first":                          # T-308: primeira vitoria no trecho, carga inteira (nota S)
			res.merge({"highlights": [{"kind": "first_win", "new": 184.37}], "cargo_loss": 0.0, "cargo_loss_yen": 0,
				"cargo_hits": 0, "cargo_touches": 0, "parts": [], "overtakes": 6, "cargo_trait": "normal"}, true)
	return res
