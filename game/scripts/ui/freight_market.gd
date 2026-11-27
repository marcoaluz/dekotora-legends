class_name FreightMarket
extends Control
## Mercado de fretes: contratos com dados REAIS do jogo (Contracts): origem -> destino (cidades do trecho),
## tipo e peso da carga, distancia da corrida (soma das secoes da pista), valor e estado (disponivel, bau
## pequeno ou trecho bloqueado por Fama). ACEITAR grava o contrato no GameState e inicia a corrida.
## ATUALIZAR sorteia um quadro novo; o quadro tambem muda sozinho ao concluir um frete.
## T-334 (kit de UI, docs/DIRECAO_UI.md): marca CD + faixa MERCADO DE FRETES, placas de madeira (caminhao, dinheiro,
## Fama); placa de aco da esquerda = QUADRO DE FRETES (cada contrato e uma etiqueta de carga presa com tachinhas,
## FreightKit; trechos bloqueados em vidro escuro com cadeado); placa da direita = FOLHA DE FRETE do contrato escolhido
## (FreightSheet) com ACEITAR em neon (o unico neon da tela). Tocar/clicar numa etiqueta escolhe; Enter/A numa etiqueta
## (foco do teclado/controle ja escolhe) aceita direto, como o ACEITAR da linha antiga; o neon aceita a escolhida.
## Barra de baixo: VOLTAR e ATUALIZAR em teclas, a placa do chefe (T-301) e o ultimo frete entregue num visor.
## T-513: cada contrato aponta para uma das 10 ROTAS DE FRETE (FreightRouteDef): a etiqueta mostra o nome e a hora/clima
## dela; a folha mostra o nome, a duracao (musica + 2 s) na placa de aco, hora/clima, transito e OUVIR (10 s de previa,
## MusicPreview; a musica do menu abaixa enquanto toca).

signal back_pressed
signal contract_chosen(contract: Dictionary)
signal quick_pressed                                       # T-434: empty tank -> the free quick race

const SCENERY_ICON: Dictionary = {"coast": "waves", "city": "building-2", "mountain": "mountain"}

var _gs: Node
## Pieces of the screen (tests, entrance, debug): root, left_panel, right_panel, chips, back, refresh, list, scroll,
## sheet, accept.
var ui: Dictionary = {}
## Contract shown on the sheet (a dictionary of the board) and its printed info (FreightKit.info).
var selected: Dictionary = {}
var _sel_info: Dictionary = {}
var _sel_row: HBoxContainer
var _rows: Array[HBoxContainer] = []
var preview: MusicPreview                                   # T-513: the 10 s preview of the route's music


func _ready() -> void:
	_gs = get_node("/root/GameState")
	preview = MusicPreview.new()
	preview.name = "MusicPreview"
	add_child(preview)
	preview.changed.connect(_on_preview_changed)        # the key turns OUVIR/PARAR (also when the 10 s end by themselves)
	FreightDebug.before(_gs)                           # --market-demo=... (so no perfil de demonstracao)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = GarageKit.theme()                          # fontes do kit (sem reserva japonesa, T-309)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in [["margin_left", 18], ["margin_right", 18], ["margin_top", 12], ["margin_bottom", 12]]:
		margin.add_theme_constant_override(String(side[0]), int(side[1]))
	add_child(margin)
	var root := VBoxContainer.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)
	ui = {"root": self}
	root.add_child(_header())
	var body := HBoxContainer.new()
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 12)
	root.add_child(body)
	body.add_child(_board_plate())
	body.add_child(_sheet_plate())
	root.add_child(_footer())
	_fill_board(false)
	GarageKitBars.intro.call_deferred(ui)
	FreightDebug.after(self)                           # --market-scroll=end


func _header() -> HBoxContainer:
	var head := HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(GarageKitBars.title(Tr.t("market.title").to_upper(), "coin"))
	head.add_child(UiKit.spacer())
	var chips := HBoxContainer.new()
	chips.name = "Chips"
	chips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chips.add_theme_constant_override("separation", 6)
	chips.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var body: String = Tr.t("body." + String(_gs.profile.get("body", "base")))
	chips.add_child(GarageKitBars.plate("truck", "cargo", Tr.t("market.truck"), "%s · %s %d t" % [body, Tr.t("market.capacity"), roundi(_gs.capacity_t())], KitPalette.CHROME))
	chips.add_child(GarageKitBars.plate("money", "coin", Tr.t("garage.money"), Tr.yen(_gs.money()), KitPalette.GOLD))
	chips.add_child(GarageKitBars.plate("fame", "star", Tr.t("garage.fame"), str(_gs.fame()), KitPalette.CHROME))
	var fuel: Control = EcoUi.fuel_plate(_gs)             # T-434: combustivel (so com o interruptor)
	if fuel != null:
		chips.add_child(fuel)
	head.add_child(chips)
	ui["chips"] = chips
	return head


## Left steel plate: QUADRO DE FRETES (engraved) + count, a groove, the labels in a touch list.
func _board_plate() -> PanelContainer:
	var plate: PanelContainer = GarageKit.plate(8)
	plate.name = "Board"
	plate.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	plate.size_flags_stretch_ratio = 1.9
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	plate.add_child(v)
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(GarageKit.engraved(Tr.t("market.board"), "cargo"))
	top.add_child(UiKit.spacer())
	var count: Label = KitPalette.label("", KitPalette.mono(), 12, KitPalette.TEXT_DIM)
	count.name = "Count"
	count.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(count)
	v.add_child(top)
	v.add_child(GarageKit.groove())
	var scroll := TouchScroll.new()                    # rola arrastando sobre as etiquetas (T-165/T-177)
	scroll.name = "BoardScroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	var list := VBoxContainer.new()
	list.name = "BoardList"
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 9)
	scroll.add_child(list)
	ui.merge({"left_panel": plate, "list": list, "scroll": scroll, "count": count})
	return plate


## Right steel plate: the freight sheet of the chosen contract (filled by FreightSheet on every choice).
func _sheet_plate() -> PanelContainer:
	var plate: PanelContainer = GarageKit.plate(8)
	plate.name = "SheetPlate"
	plate.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	plate.size_flags_stretch_ratio = 1.0
	plate.custom_minimum_size = Vector2(286, 0)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 8)
	plate.add_child(outer)
	var scroll := TouchScroll.new()                    # a long rival line scrolls here instead of pushing the screen
	scroll.name = "SheetScroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)
	var v := VBoxContainer.new()
	v.name = "SheetBox"
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 7)
	scroll.add_child(v)
	var foot := VBoxContainer.new()                    # ACEITAR at the bottom, where the thumb is
	foot.name = "SheetFoot"
	outer.add_child(foot)
	ui.merge({"right_panel": plate, "sheet": v, "sheet_scroll": scroll, "sheet_foot": foot})
	return plate


func _footer() -> HBoxContainer:
	var foot := HBoxContainer.new()
	foot.name = "Footer"
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	foot.add_theme_constant_override("separation", 10)
	var back: Button = GarageKeys.key(Tr.t("menu.back"), "chevron-left", false, 46.0, 17, false)
	back.name = "Back"
	back.custom_minimum_size.x = 132
	back.pressed.connect(func() -> void: back_pressed.emit())
	back.add_to_group(BackNav.GROUP)                  # T-362: Esc / Voltar do Android = este botao
	foot.add_child(back)
	_boss_board(foot)                         # T-301: a foto do chefe da regiao (Rival1) e se ele aceita o desafio
	var done: Array = _gs.contracts_state()["done"]
	if not done.is_empty():
		FreightKit.last_strip(foot, done[0])
	foot.add_child(UiKit.spacer())
	var refresh: Button = GarageKeys.key(Tr.t("market.refresh"), "rotate-ccw", false, 46.0, 17, false)
	refresh.name = "Refresh"
	refresh.custom_minimum_size.x = 150
	refresh.pressed.connect(func() -> void:
		_gs.refresh_contracts()
		_rebuild())
	foot.add_child(refresh)
	ui.merge({"back": back, "refresh": refresh})
	return foot


## T-301: o chefe da regiao em "foto" (placa do menu novo) e se ele aceita o desafio ou o que falta.
func _boss_board(parent: Control) -> void:
	var boss: RivalDef = CampaignBriefing.rival_for(null)
	if boss == null:
		return
	var route_id: String = ""
	for r in all_routes():
		if String(r.rival_id) == String(boss.id):
			route_id = String(r.id)
	var ok: bool = bool((_gs.rival_refusal(route_id) if route_id != "" else {"ok": true}).get("ok", true))
	var plate: RivalPortrait = RivalPortrait.make(boss, "%s · %s" % [Tr.t("briefing.boss"), Tr.t("market.boss_ready" if ok else "market.boss_refuses")], 0.0, true)
	plate.name = "BossPlate"
	parent.add_child(plate)


## Depois de ATUALIZAR: so o quadro muda (as etiquetas novas sao presas uma a uma); o foco fica no ATUALIZAR.
func _rebuild() -> void:
	_fill_board(true)


## (Re)builds the board: the contracts (labels) and then the routes still locked. Chooses the first contract that
## can be taken (or the first one) and gives it the keyboard focus on the first build.
func _fill_board(refreshed: bool) -> void:
	var list: VBoxContainer = ui["list"]
	for c in list.get_children():
		list.remove_child(c)
		c.queue_free()
	_rows.clear()
	selected = {}
	_sel_row = null
	var first: HBoxContainer = null
	var first_ok: HBoxContainer = null
	for c in _gs.contract_board():
		var row: HBoxContainer = _contract_row(list, c)
		if first == null:
			first = row
		if first_ok == null and String((row.get_meta("info") as Dictionary)["reason"]) == "":
			first_ok = row
	var locked: Array[RouteDef] = []
	for r in all_routes():                            # trechos ainda bloqueados aparecem no fim
		if not _gs.route_unlocked(r):
			locked.append(r)
	if not locked.is_empty():
		var cap: HBoxContainer = GarageKit.engraved(Tr.t("market.locked_routes"), "road")
		cap.name = "LockedCaption"
		list.add_child(cap)
		for r in locked:
			_row(list, r)
	(ui["count"] as Label).text = Tr.t("market.count", [_rows.size()])
	var pick: HBoxContainer = first_ok if first_ok != null else first
	if pick != null:
		_select(pick, false)
		if not refreshed:
			_focus.call_deferred(pick.get_meta("slip"))
	if refreshed and DisplayServer.get_name() != "headless":
		for i in list.get_child_count():               # the new labels are pinned one by one (a short fade)
			var n: Control = list.get_child(i) as Control
			n.modulate.a = 0.0
			n.create_tween().tween_property(n, "modulate:a", 1.0, 0.14).set_delay(0.04 * float(i))


func _contract_row(list: VBoxContainer, c: Dictionary) -> HBoxContainer:
	var row: HBoxContainer = FreightKit.slip_row(FreightKit.info(_gs, c))
	row.set_meta("contract", c)
	var slip: Control = row.get_meta("slip")
	# tappable BEFORE entering the list: the TouchScroll turns the STOP into PASS when the label enters (drag scrolls)
	FreightKit.tappable(slip, func() -> void: _select(row, true), func() -> void: _accept(c))
	list.add_child(row)
	_rows.append(row)
	return row


## Keyboard/controller focus on the first label (the board may have been redrawn before this runs).
func _focus(slip: Object) -> void:
	if is_instance_valid(slip) and (slip as Control).is_inside_tree():
		(slip as Control).grab_focus()


## Shows contract `row` on the sheet (lamp lit, label pulled out). `animate` = the player chose it.
func _select(row: HBoxContainer, animate: bool) -> void:
	if not is_instance_valid(row):
		return
	if row == _sel_row and is_instance_valid(ui.get("accept")):
		return
	_sel_row = row
	selected = row.get_meta("contract")
	_sel_info = row.get_meta("info")
	if preview != null:
		preview.stop()
	for r in _rows:
		FreightKit.mark(r, r == row)
	_show_sheet(animate)


## The sheet of the chosen contract (again after OUVIR/PARAR: same sheet, the key changes).
func _show_sheet(animate: bool) -> void:
	var fid: String = String((_sel_info.get("froute", {}) as Dictionary).get("id", ""))
	var listening: bool = preview != null and fid != "" and preview.playing_id == fid
	var neon: NeonButton = FreightSheet.build(ui["sheet"], ui["sheet_foot"], _sel_info, animate, listen, listening)
	neon.pressed.connect(func() -> void: _accept(selected))
	ui["accept"] = neon
	ui["listen"] = (ui["sheet"] as Node).find_child("Listen", true, false)


## T-513: OUVIR = 10 s of the chosen contract's route music (again = stop). Returns true if it started.
func listen() -> bool:
	var fr: FreightRouteDef = _sel_info.get("froute_def") as FreightRouteDef
	if fr == null or preview == null:
		return false
	return preview.toggle(String(fr.id), FreightRace.stream_of(fr))


func _on_preview_changed(_id: String) -> void:
	if is_instance_valid(_sel_row) and is_inside_tree():
		_show_sheet.call_deferred(false)


## Aceita o contrato (so se puder: o neon apagado e as etiquetas bloqueadas nao fazem nada).
func _accept(c: Dictionary) -> void:
	if c.is_empty() or _gs.contract_block_reason(c) != "":
		return
	if not bool(EcoGame.race_gate(_gs, "freight")["ok"]):   # T-434: tanque vazio -> esperar ou corrida rapida gratis
		EcoUi.fuel_notice(self, _gs, func() -> void: quick_pressed.emit())
		return
	contract_chosen.emit(c)


## 9.5 -> "9,5"; 12.0 -> "12".
static func _num(v: float) -> String:
	return (str(int(v)) if is_equal_approx(v, round(v)) else "%.1f" % v).replace(".", ",")


## Distancia em km com virgula (pt-BR): 3.04 -> "3,0".
static func _km(r: RouteDef) -> String:
	return ("%.1f" % route_km(r)).replace(".", ",")


## Rotas ordenadas pelo valor do frete (a ordem da progressao).
static func all_routes() -> Array[RouteDef]:
	var routes: Array[RouteDef] = []
	for f in DirAccess.get_files_at("res://data/routes/"):
		var name: String = f.trim_suffix(".remap")
		if name.ends_with(".tres"):
			routes.append(load("res://data/routes/" + name) as RouteDef)
	routes.sort_custom(func(a: RouteDef, b: RouteDef) -> bool: return a.freight < b.freight)
	return routes


## Distancia real do trecho em km (soma das secoes).
static func route_km(r: RouteDef) -> float:
	var m: float = 0.0
	for s in r.sections:
		m += float(s["length"])
	return m / 1000.0


## Trecho ainda bloqueado por Fama (vidro escuro com cadeado; nao e botao).
func _row(list: VBoxContainer, r: RouteDef) -> Control:
	var p: PanelContainer = FreightKit.locked_row(_gs, r)
	list.add_child(p)
	return p
