extends TestCase
## T-334: mercado de fretes refeito com o kit de UI (T-328 fase 2, tela 2). Confere: placas de aco, etiquetas de carga
## de papel com o carimbo, UM neon por tela (ACEITAR, apagado quando nao pode), escolher sem aceitar (toque/clique) e
## aceitar com Enter na etiqueta ou no neon, a logica intacta (o mesmo contrato do quadro chega ao sinal), lista com
## rolagem por toque, so as fontes do kit sem caractere faltando nas 2 linguas, cabe em 960x540 e "Reduzir efeitos".
## T-518: a lista e das 10 ROTAS (escolha livre); as etiquetas de carga sao as do trecho da rota aberta, ja com a rota.

const IN_TREE := true


func _gs() -> Node:
	return Engine.get_main_loop().root.get_node("GameState")


func _root() -> Window:
	return Engine.get_main_loop().root


func _settle(n: Node) -> void:
	for pass_i in 4:
		_sort(n)


func _sort(n: Node) -> void:
	if n is Control:
		(n as Control).update_minimum_size()
		(n as Control).minimum_size_changed.emit()
	if n is Container:
		(n as Container).notification(Container.NOTIFICATION_SORT_CHILDREN)
	for c in n.get_children():
		_sort(c)


## Perfil de teste: Fama `fame` (0 = trechos com cadeado; 30 = o rival do trecho 2 recusa) e um contrato pesado
## demais no quadro (motivo "BAU PEQUENO") para sempre haver uma etiqueta bloqueada.
func _open(fame: int = 30, heavy: bool = true, done: bool = false, screen: Vector2 = Vector2(960, 540)) -> FreightMarket:
	var gs: Node = _gs()
	gs.new_profile()
	gs.profile["fame"] = fame
	var board: Array = gs.contract_board()
	if heavy and not board.is_empty():
		var c: Dictionary = (board[0] as Dictionary).duplicate()
		c["weight_t"] = 99.0
		board.append(c)
	if done:
		(gs.contracts_state()["done"] as Array).append({"route": "kanto_1_coast", "origin": "Chigasaki", "destination": "Atami", "paid": 18700})
	var holder := Control.new()                          # a tela base do jogo (a janela sem tela dos testes e 960x960)
	holder.size = screen
	_root().add_child(holder)
	var fm := FreightMarket.new()
	holder.add_child(fm)
	_settle(fm)
	return fm


func _close(fm: FreightMarket) -> void:
	var holder: Node = fm.get_parent()
	_root().remove_child(holder)
	holder.free()
	_gs().new_profile()


func _row_where(fm: FreightMarket, blocked: bool) -> HBoxContainer:
	for r in fm._rows:
		if (String((r.get_meta("info") as Dictionary)["reason"]) != "") == blocked:
			return r
	return null


func test_plates_labels_and_one_neon() -> void:
	var fm: FreightMarket = _open(500)
	for k in ["left_panel", "right_panel"]:
		var sb: StyleBox = (fm.ui[k] as Control).get_theme_stylebox("panel")
		check(sb is KitStyle and (sb as KitStyle).kind == KitStyle.Kind.PLATE, "%s = placa de aco rebitada" % k)
	var title: GoldText = fm.find_child("TitleText", true, false) as GoldText
	check(title != null and title.text == Tr.t("market.title").to_upper(), "titulo em ouro na faixa")
	for id in ["truck", "money", "fame"]:
		check((fm.ui["chips"] as Node).get_node_or_null("Chip_" + id) != null, "placa de madeira: " + id)
	var neons: Array = fm.find_children("*", "NeonButton", true, false)
	check_eq(neons.size(), 1, "um neon por tela (ACEITAR)")
	var buttons: Array = fm.find_children("*", "Button", true, false)
	# T-513: + a tecla de ouvir a musica da rota na folha (10 s de previa); T-518: + OUVIR em cada cartao de rota
	check_eq(buttons.size(), 4 + fm.cards.size(), "VOLTAR, ATUALIZAR, o neon, OUVIR da folha e OUVIR de cada rota (etiquetas nao sao botoes)")
	check(fm.find_child("Listen", true, false) is Button, "folha com a tecla de ouvir a musica da rota (T-513)")
	var row: HBoxContainer = fm._rows[0]
	var slip: PanelContainer = row.get_meta("slip")
	var sb2: StyleBox = slip.get_theme_stylebox("panel")
	check(sb2 is KitStyle and (sb2 as KitStyle).kind == KitStyle.Kind.PAPER, "contrato = etiqueta de papel")
	var sheet: PaperSlip = fm.find_child("Sheet", true, false) as PaperSlip
	check(sheet != null and (sheet.style as GarageKitStyle).clip, "folha de frete presa pelo clipe")
	check(fm.find_child("BossPlate", true, false) is RivalPortrait, "placa do chefe continua no rodape (T-301)")
	_close(fm)


func test_board_lists_contracts_and_locked_routes() -> void:
	var fm: FreightMarket = _open(0, false)
	var gs: Node = _gs()
	var board: Array = gs.contract_board()
	var mine: Array = []                                  # T-518: as cargas do trecho da rota aberta
	var fr: FreightRouteDef = FreightRouteCatalog.find(fm.open_route)
	check(fr != null, "uma rota aberta")
	for c in board:
		if fr != null and String((c as Dictionary)["route"]) == String(fr.route_id):
			mine.append(c)
	check_eq(fm._rows.size(), mine.size(), "uma etiqueta por carga do trecho da rota aberta")
	check_eq((fm.ui["count"] as Label).text, Tr.t("market.routes_count", [0, fm.cards.size()]), "contagem de rotas feitas")
	for i in mine.size():
		var c: Dictionary = mine[i]
		var row: HBoxContainer = fm._rows[i]
		check(row.get_meta("contract") == Contracts.with_route(c, fm.open_route), "etiqueta %d = o mesmo contrato do quadro, com a rota" % i)
		var rw: Label = row.find_child("Reward", true, false) as Label
		check(rw != null and rw.text == Tr.yen(int(c["reward"])), "valor em numero de painel")
		var inf: Dictionary = row.get_meta("info")
		check((row.find_child("Stamp", true, false) != null) == (String(inf["stamp"]) != ""), "carimbo so com tipo de carga")
	var locked: int = 0
	for r in FreightMarket.all_routes():
		if not gs.route_unlocked(r):
			locked += 1
	var rows: Array = (fm.ui["list"] as Node).get_children().filter(func(n: Node) -> bool: return n.has_meta("locked_route"))
	check(locked > 0, "perfil novo tem trecho com cadeado")
	check_eq(rows.size(), locked, "trechos bloqueados em vidro escuro")
	var glass: int = 0
	for id in fm.cards:
		if bool((fm.cards[id] as Node).get_meta("locked")):
			glass += 1
	check(glass >= locked * 3, "rotas dos trechos bloqueados em vidro (%d)" % glass)
	for f in DirAccess.get_files_at("res://data/cargo/"):   # toda carga especial tem o texto "SO ..." (faltava o tanque)
		var cd: CargoDef = load("res://data/cargo/" + f.trim_suffix(".remap")) as CargoDef
		if cd != null and cd.needs != &"any":
			for lang in ["pt-BR", "en"]:
				Settings.language = lang
				check(Tr.t("market.needs." + String(cd.needs)) != "market.needs." + String(cd.needs), "%s: texto de %s" % [lang, cd.needs])
	Settings.language = "pt-BR"
	_close(fm)


func test_choose_without_accepting_and_accept() -> void:
	var fm: FreightMarket = _open()
	var got: Array = []
	fm.contract_chosen.connect(func(c: Dictionary) -> void: got.append(c))
	var ok: HBoxContainer = _row_where(fm, false)
	var bad: HBoxContainer = _row_where(fm, true)
	check(ok != null and bad != null, "quadro com etiqueta livre e bloqueada")
	if ok == null or bad == null:
		_close(fm)
		return
	check(fm.selected == ok.get_meta("contract"), "comeca com o primeiro contrato que pode ser aceito")
	var slip: Control = bad.get_meta("slip")              # toque/clique (soltar no mesmo lugar) so escolhe
	for pressed in [true, false]:
		var mb := InputEventMouseButton.new()
		mb.button_index = MOUSE_BUTTON_LEFT
		mb.pressed = pressed
		mb.global_position = slip.get_global_rect().get_center()
		slip.gui_input.emit(mb)
	check(fm.selected == bad.get_meta("contract"), "toque escolhe a etiqueta")
	check(got.is_empty(), "toque nao aceita")
	check(bool(bad.get_meta("kit_on")) and not bool(ok.get_meta("kit_on")), "so a escolhida com a lampada acesa")
	var neon: NeonButton = fm.ui["accept"]
	check(neon.disabled, "bloqueado: neon apagado")
	check(bad.find_child("Reason", true, false) is Label, "o motivo impresso na etiqueta")
	neon.pressed.emit()
	fm._accept(bad.get_meta("contract"))
	check(got.is_empty(), "contrato bloqueado nao e aceito")
	fm._select(ok, true)
	neon = fm.ui["accept"]
	var val: Label = fm.find_child("Sheet", true, false).find_child("Value", true, false) as Label
	check(val != null and val.text == Tr.yen(int((ok.get_meta("contract") as Dictionary)["reward"])), "folha mostra o valor do escolhido")
	check(not neon.disabled, "livre: neon aceso")
	neon.pressed.emit()
	check(got.size() == 1 and got[0] == ok.get_meta("contract"), "ACEITAR manda o contrato escolhido (logica igual)")
	_close(fm)


func test_enter_on_a_label_accepts() -> void:
	var fm: FreightMarket = _open()
	var got: Array = []
	fm.contract_chosen.connect(func(c: Dictionary) -> void: got.append(c))
	var ok: HBoxContainer = _row_where(fm, false)
	var slip: Control = ok.get_meta("slip")
	slip.grab_focus()
	var ev := InputEventKey.new()
	ev.keycode = KEY_ENTER
	ev.physical_keycode = KEY_ENTER
	ev.pressed = true
	_root().push_input(ev, true)
	check(got.size() == 1 and got[0] == ok.get_meta("contract"), "Enter/A na etiqueta aceita (atalho do ACEITAR antigo)")
	_close(fm)


func test_touch_list() -> void:
	var fm: FreightMarket = _open()
	check(fm.ui["scroll"] is TouchScroll, "quadro numa lista TouchScroll (T-165)")
	var slip: Control = (fm._rows[0] as Node).get_meta("slip")
	check(TouchScroll.of(slip) == fm.ui["scroll"], "etiqueta dentro da lista")
	check(slip.mouse_filter == Control.MOUSE_FILTER_PASS, "etiqueta deixa o arraste passar (rola por toque)")
	var card: Control = (fm.cards[fm.open_route] as Node).get_meta("slip")   # T-518: o cartao da rota tambem
	check(card.mouse_filter == Control.MOUSE_FILTER_PASS, "cartao de rota deixa o arraste passar")
	_close(fm)


func test_refresh_new_board() -> void:
	var fm: FreightMarket = _open(500, false)
	var gs: Node = _gs()
	var seed0: int = int(gs.contracts_state()["seed"])
	(fm.ui["refresh"] as Button).pressed.emit()
	_settle(fm)
	check(int(gs.contracts_state()["seed"]) != seed0, "ATUALIZAR sorteia outro quadro")
	var fr: FreightRouteDef = FreightRouteCatalog.find(fm.open_route)
	var n: int = (gs.contract_board() as Array).filter(func(c: Dictionary) -> bool: return String(c["route"]) == String(fr.route_id)).size()
	check_eq(fm._rows.size(), n, "quadro novo nas etiquetas da rota aberta")
	check(not fm.selected.is_empty() and fm.find_child("Sheet", true, false) != null, "folha do quadro novo")
	check_eq(fm.find_children("*", "NeonButton", true, false).size(), 1, "continua um neon")
	_close(fm)


func _kit_fonts() -> Dictionary:
	var out: Dictionary = {}
	for f in [KitPalette.display(), KitPalette.display(true), KitPalette.text(), KitPalette.text(true), KitPalette.mono()]:
		out[f.resource_path] = true
		if f is FontVariation and (f as FontVariation).base_font != null:
			out[(f as FontVariation).base_font.resource_path] = true
	return out


func test_kit_fonts_every_glyph_no_japanese() -> void:
	var kit: Dictionary = _kit_fonts()
	var bad: PackedStringArray = []
	var seen: int = 0
	for lang in ["pt-BR", "en"]:
		Settings.language = lang
		for fame in [0, 30]:
			var fm: FreightMarket = _open(fame, true, true)
			var boss: Node = fm.find_child("BossPlate", true, false)
			var nodes: Array = fm.find_children("*", "Label", true, false) + fm.find_children("*", "Button", true, false)
			for n in nodes:
				if boss != null and boss.is_ancestor_of(n):       # foto do chefe: componente da T-301 (menu e Campanha)
					continue
				var txt: String = String(n.get("text"))
				if txt.strip_edges() == "" or not (n as Control).is_visible_in_tree():
					continue
				var f: Font = (n as Control).get_theme_font("font")
				var base: Font = (f as FontVariation).base_font if f is FontVariation and (f as FontVariation).base_font != null else f
				if f == null or not (kit.has(f.resource_path) or kit.has(base.resource_path)):
					bad.append("%s fonte fora do kit: %s" % [lang, txt.left(24)])
					continue
				seen += 1
				for i in txt.length():
					var code: int = txt.unicode_at(i)
					if code >= 0x3000 and code <= 0x9fff:
						bad.append("%s japones: %s" % [lang, txt.left(24)])
					elif code > 32 and not f.has_char(code):
						bad.append("%s '%s' sem desenho em \"%s\"" % [lang, txt.substr(i, 1), txt.left(24)])
			_close(fm)
	Settings.language = "pt-BR"
	check(seen > 60, "textos conferidos (%d)" % seen)
	check(bad.is_empty(), "so fontes do kit, todos os caracteres com desenho: %s" % ", ".join(bad.slice(0, 6)))


func test_fits_960x540_and_phone_both_languages() -> void:
	for lang in ["pt-BR", "en"]:
		Settings.language = lang
		for fs in [[0, Vector2(960, 540)], [30, Vector2(960, 540)], [500, Vector2(960, 540)], [30, Vector2(1200, 540)]]:
			var fame: int = int(fs[0])
			var fm: FreightMarket = _open(fame, true, true, fs[1])
			var col: Control = (fm.ui["left_panel"] as Control).get_parent().get_parent()   # VBox: titulo, placas, rodape
			var need: Vector2 = col.get_combined_minimum_size() + Vector2(36, 24)
			check(need.y <= 540.0, "%s Fama %d: altura minima %.0f cabe em 540" % [lang, fame, need.y])
			check(need.x <= 960.0, "%s Fama %d: largura minima %.0f cabe em 960" % [lang, fame, need.x])
			var vp := Rect2(Vector2.ZERO, fs[1])
			for row in fm._rows:                         # cada folha (com a fala do rival que recusa, motivo...)
				fm._select(row, false)
				_settle(fm)
				var inf: Dictionary = row.get_meta("info")
				var where: String = "%s Fama %d %s" % [lang, fame, String(inf["cargo"])]
				check(vp.grow(1.0).encloses((fm.ui["back"] as Control).get_parent().get_global_rect()), "%s: rodape dentro da tela" % where)
				var scroll: Control = fm.ui["sheet_scroll"]
				var content: float = (fm.ui["sheet"] as Control).get_combined_minimum_size().y
				check(content <= scroll.size.y + 1.0, "%s: folha inteira sem rolar (%.0f de %.0f)" % [where, content, scroll.size.y])
			_close(fm)
	Settings.language = "pt-BR"


func test_reduced_effects() -> void:
	var was: bool = bool(Settings.fx_ui_reduce)
	Settings.fx_ui_reduce = true
	var fm: FreightMarket = _open()
	fm._select(fm._rows[fm._rows.size() - 1], true)
	var stamp: Hanko = fm.find_child("Sheet", true, false).find_child("Stamp", true, false) as Hanko
	check(stamp == null or stamp.k >= 1.0, "carimbo ja impresso (sem pancada) com Reduzir efeitos")
	check(NeonButton.flicker(0.25, true) == 0.25, "neon so acende em rampa (sem piscar)")
	Settings.fx_ui_reduce = was
	_close(fm)
