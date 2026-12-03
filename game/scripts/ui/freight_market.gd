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
## T-513: cada frete corre numa das 10 ROTAS DE FRETE (FreightRouteDef): a folha mostra o nome, a duracao (musica + 2 s)
## na placa de aco, hora/clima, transito e OUVIR (10 s de previa, MusicPreview; a musica do menu abaixa enquanto toca).
## T-518: ESCOLHA LIVRE da rota (antes sorteada). A placa da esquerda lista as 10 rotas por trecho (FreightRouteCard:
## nome, hora/clima, transito, km, duracao, OUVIR e o carimbo FEITA xN com o melhor tempo; rotas de trecho bloqueado em
## vidro, so OUVIR). Tocar numa rota abre embaixo dela as cargas do trecho (as etiquetas de sempre, ja com a rota
## escolhida: Contracts.with_route); tocar numa carga mostra a folha; ACEITAR corre a carga na rota escolhida. As cargas,
## as regras de carroceria/peso/rival e os valores sao os mesmos (o quadro continua 2 contratos por trecho).

signal back_pressed
signal contract_chosen(contract: Dictionary)
signal quick_pressed                                       # T-434: empty tank -> the free quick race

const SCENERY_ICON: Dictionary = {"coast": "waves", "city": "building-2", "mountain": "mountain"}

var _gs: Node
## Pieces of the screen (tests, entrance, debug): root, left_panel, right_panel, chips, back, refresh, list, scroll,
## sheet, accept.
var ui: Dictionary = {}
## Contract shown on the sheet (a board contract with the chosen route: Contracts.with_route) and its printed info.
var selected: Dictionary = {}
var _sel_info: Dictionary = {}
var _sel_row: HBoxContainer
var _rows: Array[HBoxContainer] = []                        # cargo labels of the open route (under its card)
var cards: Dictionary = {}                                  # T-518: route id -> FreightRouteCard row
var open_route: String = ""                                 # T-518: the route the player chose (its loads are open)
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
	root.add_child(FreightMarketLayout.header(_gs, ui))
	var body := HBoxContainer.new()
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 12)
	root.add_child(body)
	body.add_child(FreightMarketLayout.board_plate(ui))
	body.add_child(FreightMarketLayout.sheet_plate(ui))
	root.add_child(_footer())
	_fill_board(false)
	GarageKitBars.intro.call_deferred(ui)
	FreightDebug.after(self)                           # --market-scroll=end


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


## Depois de ATUALIZAR: so as cargas mudam (as etiquetas novas sao presas uma a uma); a rota aberta continua aberta.
func _rebuild() -> void:
	_fill_board(true)


## (Re)builds the list: per stretch (in the order of the progression) its routes; a stretch still locked by Fame shows
## its dark glass window and its routes in glass. Opens a route: the one already open (after ATUALIZAR) or the first
## route not played yet that has a load, else the first open one; the keyboard focus goes to its first load.
func _fill_board(refreshed: bool) -> void:
	var list: VBoxContainer = ui["list"]
	for c in list.get_children():
		list.remove_child(c)
		c.queue_free()
	_rows.clear()
	cards.clear()
	selected = {}
	_sel_row = null
	_ensure_board()
	var ids: Array = []
	var first_new: String = ""
	var first_ok: String = ""
	for r in all_routes():
		var locked: bool = not _gs.route_unlocked(r)
		var frs: Array[FreightRouteDef] = FreightRouteCatalog.shown_of_stretch(String(r.id))   # T-584: demo = only with music
		if locked:
			_row(list, r)                                  # vidro com cadeado e a Fama que o trecho pede
		elif not frs.is_empty():
			var cap: HBoxContainer = GarageKit.engraved(Tr.t("route." + String(r.id)), String(FreightKit.SCENERY_KAMON.get(String(r.scenery), "road")))
			cap.name = "Stretch_" + String(r.id)
			list.add_child(cap)
		for fr in frs:
			var id: String = String(fr.id)
			ids.append(id)
			var card: HBoxContainer = FreightRouteCard.make(_gs, fr, locked, preview != null and preview.playing_id == id,
				func() -> void: _listen_route(id))
			if not locked:                                 # tappable BEFORE entering the list (TouchScroll, T-334)
				FreightKit.tappable(card.get_meta("slip"), func() -> void: _open(id, true), func() -> void: _open_and_focus(id))
			list.add_child(card)
			cards[id] = card
			if not locked and not _contracts_of(fr).is_empty():
				if first_ok == "":
					first_ok = id
				if first_new == "" and not FreightPlays.played(_gs.profile, id):
					first_new = id
	(ui["count"] as Label).text = Tr.t("market.routes_count", [FreightPlays.played_count(_gs.profile, ids), ids.size()])
	var want: String = ""
	if refreshed and cards.has(open_route) and not bool((cards[open_route] as Node).get_meta("locked")):
		want = open_route
	if want == "":
		want = first_new if first_new != "" else first_ok
	open_route = ""
	if want != "":
		_open(want, false)
		if not refreshed and _sel_row != null:
			_focus.call_deferred(_sel_row.get_meta("slip"))
		if not refreshed:
			_reveal(want)
	if refreshed and DisplayServer.get_name() != "headless":
		for i in list.get_child_count():               # the new labels are pinned one by one (a short fade)
			var n: Control = list.get_child(i) as Control
			n.modulate.a = 0.0
			n.create_tween().tween_property(n, "modulate:a", 1.0, 0.14).set_delay(0.03 * float(i))


## A board saved before a stretch was unlocked has no load there: draw a new board (as ATUALIZAR; same rules).
func _ensure_board() -> void:
	var have: Dictionary = {}
	for c in _gs.contract_board():
		have[String((c as Dictionary).get("route", ""))] = true
	for r in all_routes():
		if _gs.route_unlocked(r) and not have.has(String(r.id)) and not FreightRouteCatalog.shown_of_stretch(String(r.id)).is_empty():
			_gs.refresh_contracts(false)
			return


## The loads of the board for route `fr`: its stretch's contracts, each one with this route (and its deadline).
func _contracts_of(fr: FreightRouteDef) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for c in _gs.contract_board():
		if String((c as Dictionary).get("route", "")) == String(fr.route_id):
			out.append(Contracts.with_route(c, String(fr.id)))
	return out


## Opens route `id`: its card lit and pulled out, its loads pinned right under it (the loads of the route open before
## are taken away) and the first load that can be taken on the sheet. `animate` = the player chose it.
func _open(id: String, animate: bool) -> void:
	if not cards.has(id) or bool((cards[id] as Node).get_meta("locked")) or (id == open_route and _sel_row != null):
		return
	var fr: FreightRouteDef = FreightRouteCatalog.find(id)
	if fr == null:
		return
	if preview != null and preview.playing_id != "" and preview.playing_id != id:
		preview.stop()                                 # outra rota: a previa dela para (a desta continua)
	open_route = id
	var list: VBoxContainer = ui["list"]
	for r in _rows:
		list.remove_child(r)
		r.queue_free()
	_rows.clear()
	var old_cap: Node = list.get_node_or_null("LoadsCaption")
	if old_cap != null:
		list.remove_child(old_cap)
		old_cap.queue_free()
	_sel_row = null
	for k in cards:
		FreightRouteCard.mark(cards[k], k == id)
	var at: int = (cards[id] as Node).get_index() + 1
	var cap: HBoxContainer = GarageKit.engraved(Tr.t("market.loads_caption"), "", 10)
	var cap_pad := MarginContainer.new()               # same indent as the loads
	cap_pad.name = "LoadsCaption"
	cap_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cap_pad.add_theme_constant_override("margin_left", 26)
	cap_pad.add_child(cap)
	list.add_child(cap_pad)
	list.move_child(cap_pad, at)
	at += 1
	for c in _contracts_of(fr):
		var row: HBoxContainer = _contract_row(list, c)
		list.move_child(row, at)
		at += 1
	var pick: HBoxContainer = null
	for row in _rows:
		if pick == null and String((row.get_meta("info") as Dictionary)["reason"]) == "":
			pick = row
	if pick == null and not _rows.is_empty():
		pick = _rows[0]
	if pick != null:
		_select(pick, animate)


## The list scrolls so the open route card (and its loads) can be seen (the first route not played yet may be far down).
func _reveal(id: String) -> void:
	if not is_inside_tree() or DisplayServer.get_name() == "headless":
		return
	for i in 2:                                        # the list has its sizes after a frame
		await get_tree().process_frame
	if not is_instance_valid(self) or not cards.has(id) or not is_instance_valid(cards[id]):
		return
	var sc: ScrollContainer = ui.get("scroll") as ScrollContainer
	if sc == null:
		return
	var card: Control = cards[id]
	if card.position.y + card.size.y > float(sc.scroll_vertical) + sc.size.y or card.position.y < float(sc.scroll_vertical):
		sc.scroll_vertical = maxi(int(card.position.y) - 6, 0)   # the card on top, its loads under it


## Enter/A on a route card: open it and put the keyboard focus on its first load (Enter again = ACEITAR).
func _open_and_focus(id: String) -> void:
	_open(id, true)
	if _sel_row != null:
		_focus.call_deferred(_sel_row.get_meta("slip"))


func _contract_row(list: VBoxContainer, c: Dictionary) -> HBoxContainer:
	var row: HBoxContainer = FreightKit.slip_row(FreightKit.info(_gs, c))
	row.set_meta("contract", c)
	var indent := Control.new()                        # the loads hang under their route card
	indent.custom_minimum_size = Vector2(14, 0)
	indent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(indent)
	row.move_child(indent, 0)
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


## T-518: the play key of a route card (any route, also a locked one): 10 s of its music (again = stop).
func _listen_route(id: String) -> bool:
	var fr: FreightRouteDef = FreightRouteCatalog.find(id)
	if fr == null or preview == null:
		return false
	return preview.toggle(id, FreightRace.stream_of(fr))


func _on_preview_changed(_id: String) -> void:
	for k in cards:                                    # the play key of every card follows the preview
		if is_instance_valid(cards[k]):
			FreightRouteCard.set_listening(cards[k], preview.playing_id == String(k))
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
