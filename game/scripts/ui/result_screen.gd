class_name ResultScreen
extends Control
## Tela de resultado da corrida (P33, T-138; refeita na T-310 pelo roteiro do Marco, com a cerimonia da T-308).
## A corrida continua ao fundo (camera "result" da RaceCinema com o caminhao do jogador a esquerda); por cima, uma
## camada escura que so escurece o lado do painel, e o painel do resultado a direita na identidade do menu T-300
## (azul-marinho, dourado metalico, vermelho, toque de rosa neon, padrao seigaiha discreto):
##   cabecalho = VITORIA (dourado) / DERROTA ou TEMPO ESGOTADO (vermelho) + posicao, faixa NOVO RECORDE e o selo da
##   NOTA (S/A/B/C); embaixo a frase curta do motivo; grupos A Desempenho, B Financeiro, C Condicao (barras), D Danos
##   (icones), E Resumo (etiquetas); botao CONTINUAR (o mesmo de sempre, com um brilho).
## Todos os numeros vem do Dictionary de RaceRules.build_result (+ grade/highlights do GameState); nada e recalculado.
## Nao existe empate no jogo (as posicoes sao sempre diferentes). Sem escrita japonesa (T-309).
## Cerimonia (ResultCeremony): o primeiro toque/tecla/botao pula a animacao; o seguinte e o CONTINUAR.
## Use num CanvasLayer SEM escala. Emite `continue_pressed`. Depuracao: `-- --result-at=S` congela em S segundos.

signal continue_pressed

const PANEL_W: float = 600.0
const SKIP_GUARD_S: float = 0.3              # depois de pular, o mesmo toque (mouse emulado/soltar) nao continua
const SFX_COIN := "coin_tick"
const SFX_FAME := "fame_up"
const SFX_STAMP := "vs_taiko_hit"
const SFX_RECORD := "record_sparkle"
const SFX_DAMAGE := "menu_relay"
const NAVY := Color("#0b1222")
const RED := Color("#e03a3a")

var _res: Dictionary = {}
var continue_button: Button
var ceremony: ResultCeremony
var plate: ResultGradePlate
var highlight: ResultHighlight
var anim: Dictionary = {}
var _panel_holder: PopHolder
var _title_holder: PopHolder
var _pos_holder: PopHolder
var _pay_label: Label
var _fame_label: Label
var _glint: ShineSweep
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
	anim = {"rows": [], "bars": [], "damages": []}
	add_child(_shade())
	var margin: MarginContainer = UiKit.screen_margin(14, 12)
	add_child(margin)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(row)
	row.add_child(UiKit.spacer())                     # o caminhao do jogador aparece aqui (camera "result")
	var panel: PanelContainer = _panel(res)
	_panel_holder = PopHolder.wrap(panel, "slide_r")
	_panel_holder.custom_minimum_size.x = PANEL_W
	_panel_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_child(_panel_holder)
	_pay_label = anim.get("pay_label") as Label
	_fame_label = anim.get("fame_label") as Label
	continue_button.grab_focus.call_deferred()
	ceremony = ResultCeremony.from_result(res, (anim["rows"] as Array).size(), (anim["damages"] as Array).size())
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--result-at="):
			_frozen = true
			ceremony.step(float(a.substr(12)))
	_apply_look()
	visible = true


## Camada escura: quase nada sobre o caminhao (esquerda), mais escura atras do painel (direita) e embaixo.
func _shade() -> TextureRect:
	var g := Gradient.new()
	g.set_color(0, Color(0.01, 0.02, 0.05, 0.12))
	g.set_color(1, Color(0.01, 0.02, 0.05, 0.62))
	g.add_point(0.45, Color(0.01, 0.02, 0.05, 0.28))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.width = 256
	gt.height = 4
	var tr := TextureRect.new()
	tr.texture = gt
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return tr


func _panel(res: Dictionary) -> PanelContainer:
	var won: bool = String(res.get("outcome", "win")) == "win"
	var accent: Color = UiTheme.GOLD if won else RED
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb: StyleBoxFlat = UiTheme.box(Color(NAVY, 0.9), Color(UiTheme.GOLD, 0.55), 2, 10, 12)
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 12
	p.add_theme_stylebox_override("panel", sb)
	p.add_child(JpPattern.rect(JpPattern.Kind.SEIGAIHA, Color(0, 0, 0, 0), Color(0.55, 0.65, 0.95, 0.045), UiTheme.GOLD, 46.0))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)
	var stripe := ColorRect.new()                       # faixa de cor no topo: dourado na vitoria, vermelho na derrota
	stripe.color = accent
	stripe.custom_minimum_size = Vector2(0, 3)
	v.add_child(stripe)
	v.add_child(_header(res, won, accent))
	var why: Label = UiTheme.label(ResultText.lines(res)[0], 13, UiTheme.TEXT)
	why.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	why.custom_minimum_size = Vector2(200, 0)
	v.add_child(why)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 8)
	v.add_child(cols)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 6)
	left.add_child(ResultCards.performance(res, anim))
	left.add_child(ResultCards.finance(res, anim))
	cols.add_child(left)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 6)
	right.add_child(ResultCards.condition(res, anim))
	right.add_child(ResultCards.damage(res, anim))
	right.add_child(ResultCards.summary(res))
	cols.add_child(right)
	v.add_child(UiKit.spacer(true))
	continue_button = UiKit.primary_button(Tr.t("result.continue"), "play", Vector2(240, 42))
	continue_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	continue_button.pressed.connect(_on_continue)
	_glint = ShineSweep.new()
	_glint.every = 2.8
	_glint.alpha = 0.22
	continue_button.add_child(_glint)
	continue_button.resized.connect(func() -> void: _glint.size = continue_button.size)
	v.add_child(continue_button)
	return p


func _header(res: Dictionary, won: bool, accent: Color) -> HBoxContainer:
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", -6)
	tv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var title: Label = UiKit.heading(ResultText.headline(res), 40 if won else 36, accent)
	title.add_theme_font_override("font", UiTheme.heading_font(true, 0.18))
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	title.add_theme_constant_override("shadow_offset_y", 3)
	_title_holder = PopHolder.wrap(title, "impact")
	tv.add_child(_title_holder)
	var pos: Label = UiKit.heading(ResultText.position_text(res), 20, UiTheme.TEXT)
	_pos_holder = PopHolder.wrap(pos, "slide")
	tv.add_child(_pos_holder)
	head.add_child(tv)
	var mid := CenterContainer.new()
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	highlight = ResultHighlight.new()
	highlight.setup(res.get("highlights", []) as Array)
	mid.add_child(highlight)
	head.add_child(mid)
	plate = ResultGradePlate.new()
	plate.setup(int(res.get("grade", RaceGrade.of(res))))
	plate.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(plate)
	return head


func _on_continue() -> void:
	if ceremony != null and not ceremony.done():
		skip()
		return
	if _guard > 0.0:
		return
	continue_pressed.emit()


## Mostra tudo pronto (numeros finais, selo e faixa no lugar), sem sons.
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
	if not _frozen:
		if not ceremony.done():
			var evs: Array[String] = ceremony.step(delta)
			if not quiet:
				_play(evs)
		else:
			ceremony.t += delta                          # (o brilho do botao e da faixa continua depois do fim)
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
			"damage":
				if bus != null:
					bus.play_sfx(SFX_DAMAGE, -8.0, 0.8)
			"highlight":
				if bus != null:
					bus.play_sfx(SFX_RECORD, -4.0)
	if coin and bus != null:
		bus.play_sfx(SFX_COIN, -9.0, 1.0 + 0.45 * ceremony.pay_progress())


func _apply_look() -> void:
	if ceremony == null:
		return
	if _panel_holder != null:
		_panel_holder.set_k(ceremony.panel())
	if _title_holder != null:
		_title_holder.set_k(ceremony.title())
		_pos_holder.set_k(ceremony.title())
	var rows: Array = anim.get("rows", [])
	for i in rows.size():
		(rows[i] as Control).modulate.a = ceremony.row(i)
	for b in anim.get("bars", []):
		(b as ResultBar).set_fill(ceremony.bars())
	var dmg: Array = anim.get("damages", [])
	for i in dmg.size():
		(dmg[i] as ResultDamageRow).set_k(ceremony.damage(i), ceremony.damage_flash(i))
	if _pay_label != null and int(_res.get("pay", 0)) > 0:
		_pay_label.text = Tr.yen(ceremony.pay_shown())
	if _fame_label != null:
		_fame_label.text = "+%d" % ceremony.fame_shown()
	if plate != null:
		plate.set_stamp(ceremony.stamp())
		plate.set_glint(ceremony.t - ResultCeremony.STAMP_AT - ResultCeremony.STAMP_S if ceremony.stamp() >= 1.0 else -1.0)
	if highlight != null:
		highlight.set_reveal(ceremony.highlight())
		highlight.set_shine(ceremony.since_highlight())
	if _glint != null:
		_glint.set_time(ceremony.button_glint())


## Resultado de mentira para capturas/depuracao (`--demo=result|result_first|result_lose|result_timeout|result_zero|
## result_wreck|result_long`). Nao toca no perfil.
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
		"result_zero":                           # T-310: tudo zerado (sem pecas, sem ultrapassagem, sem Fama)
			res.merge({"position": 1, "fame": 0, "overtakes": 0, "destaque": 0, "freight": 0, "position_bonus": 0, "pay": 0,
				"cargo_loss": 0.0, "cargo_loss_yen": 0, "cargo_hits": 0, "cargo_touches": 0, "parts": [], "highlights": [],
				"time_left": 0.0, "systems": {"engine": 100.0, "steering": 100.0, "cargo": 100.0}}, true)
		"result_wreck":                          # T-310: muitas pecas danificadas, sistemas baixos, nota B
			var many: Array = []
			for id in ["fb_wrap_chrome", "rb_chrome", "hub_chrome", "deck_painted_wings", "visor_v_chevron", "rocket_led"]:
				many.append({"id": id, "state": "broken" if many.size() % 2 == 0 else "dent", "dur": 10.0 * many.size(), "max": 60.0})
			res.merge({"parts": many, "cargo_loss": 0.22, "cargo_loss_yen": 26400, "cargo_hits": 7, "cargo_touches": 4,
				"systems": {"engine": 43.0, "steering": 58.0, "cargo": 45.0}, "highlights": [], "time_left": 12.0,
				"pay": 31200, "fame": 64, "overtakes": 2}, true)
		"result_long":                           # T-312: os nomes de peca mais compridos + 2 destaques (nada cortado)
			var long: Array = []
			for id in ["boxlight_bulb_rear", "plate_bulbs_front", "boxlight_neon_rear", "rb_chrome"]:
				long.append({"id": id, "state": "broken" if long.size() % 2 == 0 else "dent", "dur": 20.0, "max": 60.0})
			res.merge({"parts": long, "highlights": [{"kind": "record_time", "old": 191.12, "new": 184.37},
				{"kind": "destaque", "old": 136, "new": 142}]}, true)
	return _demo_money(res)


## T-328: the demo money follows the real rule (RaceRules), so the Financeiro lines add up like in a real race.
static func _demo_money(res: Dictionary) -> Dictionary:
	if String(res.get("outcome", "win")) != "win" or int(res.get("freight", 0)) <= 0:
		return res
	var freight: int = int(res["freight"])
	var loss: float = float(res.get("cargo_loss", 0.0))
	res["cargo_loss_yen"] = roundi(float(freight) * loss)
	res["position_bonus"] = RaceRules.position_bonus(freight, int(res["position"]))
	res["pay"] = RaceRules.payment(freight, 1.0 - loss / TruckSim.MAX_CARGO_LOSS, int(res["position"]), int(res["fame"]))
	return res
