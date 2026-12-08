class_name ResultScreen
extends Control
## Tela de resultado da corrida (P33, T-138; T-310 pelo roteiro do Marco, cerimonia da T-308; T-328 refeita com o kit
## de UI, docs/DIRECAO_UI.md). A corrida continua ao fundo (camera "result" da RaceCinema, caminhao do jogador a
## esquerda); por cima, uma camada que so escurece o lado do painel, a marca curta CD no canto e, a direita, a PLACA
## DE ACO rebitada (MetalPlate) que cai e balanca:
##   cabecalho (ResultHeader) = faixa laqueada com VITORIA em ouro / DERROTA ou TEMPO ESGOTADO em laca vermelha, o
##   letreiro neon NOVO RECORDE, o selo animado (medalha + fita com a posicao) e a nota S/A/B/C na moldura dourada;
##   a frase curta do motivo; Desempenho (vidro de LCD, numeros de painel que contam) e Condicao (barras de LED) a
##   esquerda; o RECIBO DE FRETE de papel com o carimbo PAGO / NAO PAGO e os Danos (etiquetas de oficina) a direita;
##   Resumo (plaquinhas com LED) e o CONTINUAR em neon embaixo.
## Todos os numeros vem do Dictionary de RaceRules.build_result (+ grade/highlights do GameState); nada e recalculado.
## Sem escrita japonesa (T-309). Cerimonia (ResultCeremony): o primeiro toque/tecla/botao pula; o seguinte continua.
## "Reduzir efeitos da interface" (Settings.fx_ui_reduce): sem quique, tremor, piscar nem brilho; so aparece em ordem.
## Economia ainda nao feita (estrelas de nivel, anuncio de recuperar carga): espaco pronto, escondido por
## `economy_slots` (falso). Use num CanvasLayer SEM escala. Emite `continue_pressed`. `-- --result-at=S` congela.

signal continue_pressed
signal recover_ad_pressed                       # economy slot (hidden): watch an ad to recover the lost cargo

const PANEL_W: float = 600.0
const SKIP_GUARD_S: float = 0.3              # depois de pular, o mesmo toque (mouse emulado/soltar) nao continua
const SFX_COIN := "coin_tick"
const SFX_FAME := "fame_up"
const SFX_STAMP := "vs_taiko_hit"
const SFX_RECORD := "record_sparkle"
const SFX_DAMAGE := "menu_relay"
const NAVY := Color("#0b1222")
const RED := ResultHeader.RED

## T-328: show the spaces of the economy that is not made yet (level stars, recover-cargo ad). Off in the game.
static var economy_slots: bool = false

var _res: Dictionary = {}
var continue_button: NeonButton
var ceremony: ResultCeremony
var header: ResultHeader
var plate: ResultGradePlate
var highlight: ResultHighlight
var seal: ResultSeal
var brand: BrandMark
var anim: Dictionary = {}
var recover_slot: Control
var _panel_holder: PopHolder
var _title_holder: PopHolder
var _pay_label: Label
var _fame_label: Label
var _frozen: bool = false
var _guard: float = 0.0
var quiet: bool = false                     # testes: sem sons nem vibracao
var finance_card: Control                    # T-630: o tutorial aponta o recibo, os danos e o CONTINUAR
var damage_card: Control
var reaction: ReactionBox                    # T-369: o rosto do chefe reagindo (so em etapa da Campanha)
const REACTION_DELAY_S: float = 1.4          # depois que a placa assenta
const REACTION_W: float = 400.0


func show_result(res: Dictionary) -> void:
	_res = res
	theme = KitPalette.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	for c in get_children():
		c.queue_free()
	anim = {"rows": [], "bars": [], "damages": [], "counters": []}
	add_child(_shade())
	var margin: MarginContainer = UiKit.screen_margin(14, 12)
	add_child(margin)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(row)
	var corner := VBoxContainer.new()                   # o caminhao do jogador aparece aqui (camera "result")
	corner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	corner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brand = BrandMark.make(44.0)
	brand.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	corner.add_child(brand)
	row.add_child(corner)
	var panel: MetalPlate = _panel(res)
	_panel_holder = PopHolder.wrap(panel, "fade" if KitPalette.reduced_fx() else "drop")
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
	for a in OS.get_cmdline_user_args():           # prints: --result-boss=ID_DA_ETAPA[:lose] mostra a reacao do chefe
		if a.begins_with("--result-boss="):
			var spec: PackedStringArray = a.substr(14).split(":")
			var st: CampaignStageDef = load("res://data/campaign/%s.tres" % spec[0]) as CampaignStageDef
			add_reaction(st, not (spec.size() > 1 and spec[1] == "lose"), 0.3)


## T-369: o chefe da etapa reage ao fim da corrida (embaixo, a esquerda): ganhou = BRAVO e depois SERIO ("nos vemos de novo");
## perdeu = ele debocha. `lines` = CampaignStageDef.reaction_win / reaction_lose.
func add_reaction(stage: CampaignStageDef, won: bool, delay: float = REACTION_DELAY_S) -> void:
	if stage == null:
		return
	var rv: RivalDef = stage.rival()
	var lines: Array[Dictionary] = stage.reaction_win if won else stage.reaction_lose
	if rv == null or lines.is_empty():
		return
	reaction = ReactionBox.make(rv, lines, "reaction_win" if won else "reaction_lose")   # T-461: voz do momento
	reaction.quiet = quiet
	reaction.anchor_left = 0.0
	reaction.anchor_right = 0.0
	reaction.anchor_top = 1.0
	reaction.anchor_bottom = 1.0
	reaction.offset_left = 28.0
	reaction.offset_right = 28.0 + REACTION_W                  # largura fixa: o texto quebra em linhas e o painel nunca invade a placa
	reaction.offset_bottom = -28.0
	reaction.offset_top = -28.0
	reaction.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(reaction)
	if is_inside_tree():
		get_tree().create_timer(delay).timeout.connect(reaction.start)
	else:
		reaction.start()


## Camada escura: quase nada sobre o caminhao (esquerda), mais escura atras do painel (direita) e embaixo.
func _shade() -> TextureRect:
	var g := Gradient.new()
	g.set_color(0, Color(0.01, 0.02, 0.05, 0.1))
	g.set_color(1, Color(0.01, 0.02, 0.05, 0.66))
	g.add_point(0.45, Color(0.01, 0.02, 0.05, 0.26))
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


func _panel(res: Dictionary) -> MetalPlate:
	var p: MetalPlate = MetalPlate.make(KitPalette.STEEL_DARK, 8)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 5)
	p.add_child(v)
	header = ResultHeader.make(res, economy_slots)
	plate = header.plate
	highlight = header.highlight
	seal = header.seal
	_title_holder = header.title_holder
	v.add_child(header)
	var cols := HBoxContainer.new()
	cols.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cols.add_theme_constant_override("separation", 10)
	v.add_child(cols)
	var left := VBoxContainer.new()
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 0.92
	left.add_theme_constant_override("separation", 6)
	left.add_child(ResultKitCards.performance(res, anim))
	left.add_child(ResultKitCards.condition(res, anim))
	cols.add_child(left)
	var right := VBoxContainer.new()
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 6)
	finance_card = ResultKitCards.finance(res, anim)
	right.add_child(finance_card)
	recover_slot = _recover_slot(res)
	right.add_child(recover_slot)
	damage_card = ResultKitCards.damage(res, anim)
	right.add_child(damage_card)
	cols.add_child(right)
	var rule: HudTrim = HudTrim.make("rule", 0.0)            # T-410: replaces the spacer: gold rule with a diamond and LEDs in the free
	rule.size_flags_vertical = Control.SIZE_EXPAND_FILL     # space above the summary (nothing drawn, and no height taken, when it is full)
	v.add_child(rule)
	var bottom := HBoxContainer.new()
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.add_theme_constant_override("separation", 10)
	var chips: HFlowContainer = ResultKitCards.summary(res)
	chips.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chips.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bottom.add_child(chips)
	continue_button = NeonButton.make(Tr.t("result.continue"), Vector2(220, 50))
	continue_button.name = "Continue"
	continue_button.size_flags_vertical = Control.SIZE_SHRINK_END
	continue_button.pressed.connect(_on_continue)
	bottom.add_child(continue_button)
	v.add_child(bottom)
	return p


## Economy slot (hidden): "recover the lost cargo with an ad", under the receipt, only when cargo was lost on a win.
func _recover_slot(res: Dictionary) -> Control:
	var holder := VBoxContainer.new()
	holder.name = "RecoverCargoSlot"
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lost: bool = String(res.get("outcome", "win")) == "win" and int(res.get("cargo_loss_yen", 0)) > 0
	holder.visible = economy_slots and lost
	if holder.visible:                                   # a Button only when shown (the screen keeps one button)
		var k: Keycap = Keycap.make(Tr.t("result.recover_cargo"), "cargo", Vector2(150, 40))
		k.pressed.connect(func() -> void: recover_ad_pressed.emit())
		holder.add_child(k)
		return holder
	var eco_lost: int = int(res.get("eco_lost_yen", 0))   # T-434: hook "recover the lost payment" (spoiled cargo, defeat)
	if eco_lost > 0:
		for src in ["ad", "gems"]:                       # AdProvider / GemProvider are stubs: "coming soon", disabled
			var b: Button = EcoUi.soon_button(src, "eco.recover_" + src, [Tr.yen(eco_lost)])
			if b != null:
				holder.add_child(b)
		holder.visible = holder.get_child_count() > 0
	return holder


func _on_continue() -> void:
	if ceremony != null and not ceremony.done():
		skip()
		return
	if _guard > 0.0:
		return
	continue_pressed.emit()


## Mostra tudo pronto (numeros finais, selo, carimbo e neon no lugar), sem sons.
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
			ceremony.t += delta                          # (os brilhos continuam depois do fim)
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
			"stamp", "hanko":
				if bus != null:
					bus.play_sfx(SFX_STAMP, -2.0 if e == "stamp" else -5.0, 1.0 if e == "stamp" else 1.25)
				Haptics.pulse(80.0 if e == "stamp" else 45.0)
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
	var reduced: bool = KitPalette.reduced_fx()
	if _panel_holder != null:
		_panel_holder.set_k(ceremony.panel())
	if _title_holder != null:
		_title_holder.set_k(ceremony.title())
	var rows: Array = anim.get("rows", [])
	for i in rows.size():
		(rows[i] as Control).modulate.a = ceremony.row(i)
	var counters: Array = anim.get("counters", [])
	for i in counters.size():
		if counters[i] != _fame_label:
			(counters[i] as CountUpLabel).set_k(ceremony.count_k(i))
	for b in anim.get("bars", []):
		(b as LedBar).set_fill(ceremony.bars())
	var dmg: Array = anim.get("damages", [])
	for i in dmg.size():
		(dmg[i] as ResultDamageRow).set_k(ceremony.damage(i), 0.0 if reduced else ceremony.damage_flash(i))
	if _pay_label != null and int(_res.get("pay", 0)) > 0:
		_pay_label.text = Tr.yen(ceremony.pay_shown())
	if _fame_label != null:
		_fame_label.text = "+%d" % ceremony.fame_shown()
	var hk: Hanko = anim.get("hanko") as Hanko
	if hk != null:
		hk.set_stamp(ceremony.hanko())
	if seal != null:
		seal.set_k(ceremony.seal())
		seal.set_glint(ceremony.t - ResultCeremony.TITLE_AT - ResultCeremony.SEAL_S if ceremony.seal() >= 1.0 else -1.0)
	if plate != null:
		plate.set_stamp(ceremony.stamp())
		plate.set_glint(ceremony.t - ResultCeremony.STAMP_AT - ResultCeremony.STAMP_S if ceremony.stamp() >= 1.0 else -1.0)
	if highlight != null:
		highlight.set_reveal(ceremony.highlight())
		highlight.set_shine(ceremony.since_highlight())
	if continue_button != null:
		continue_button.set_power(maxf(0.18, NeonButton.flicker(ceremony.neon(), reduced)))


## Resultado de mentira para capturas/depuracao (ResultDemo). Nao toca no perfil.
static func demo_result(kind: String) -> Dictionary:
	return ResultDemo.make(kind)
