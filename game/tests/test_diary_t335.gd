extends TestCase
## T-335: Diario de direcao refeito com o kit de UI (T-328 fase 2, tela 3). Confere: placa de aco com a pagina pautada
## do caderno, faixa e placas de madeira, sem neon (so VOLTAR e a tecla com tampa NOVA CARREIRA), as entradas iguais a
## DrivingDiary.rows (tempos m:ss,cc da T-328, recorde impossivel ignorado), o perfil nao muda, a tampa abre e fecha,
## a confirmacao no kit (cancelar/confirmar), rolagem por toque, so fontes do kit sem caractere faltando nas 2 linguas,
## cabe em 960x540 e 1200x540 (nomes longos tambem) e "Reduzir efeitos".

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


## Perfil de teste: Fama `fame`; `records` = trecho 1 vencido (3:04,37, 1o) e trecho 2 perdido (3o, sem tempo).
func _open(fame: int = 30, records: bool = true, screen: Vector2 = Vector2(960, 540)) -> DrivingDiary:
	var gs: Node = _gs()
	gs.new_profile()
	gs.profile["fame"] = fame
	if records:
		var routes: Array[RouteDef] = FreightMarket.all_routes()
		gs.profile["routes_done"][String(routes[0].id)] = {"won": true, "best_time": 184.37, "best_position": 1, RaceRecord.LEN_KEY: RaceRecord.route_length(String(routes[0].id))}   # T-354
		gs.profile["routes_done"][String(routes[1].id)] = {"best_position": 3}
	var holder := Control.new()                          # a tela base do jogo (a janela sem tela dos testes e 960x960)
	holder.size = screen
	_root().add_child(holder)
	var d := DrivingDiary.new()
	d.build(gs)
	holder.add_child(d)
	_settle(d)
	return d


func _close(d: Control) -> void:
	var holder: Node = d.get_parent()
	_root().remove_child(holder)
	holder.free()
	_gs().new_profile()


func _entry(d: DrivingDiary, i: int) -> HBoxContainer:
	return (d.ui["page"].get_meta("rows") as Array)[i] as HBoxContainer


func test_plate_page_and_no_neon() -> void:
	var d: DrivingDiary = _open()
	var sb: StyleBox = (d.ui["left_panel"] as Control).get_theme_stylebox("panel")
	check(sb is KitStyle and (sb as KitStyle).kind == KitStyle.Kind.PLATE, "placa de aco rebitada")
	var pg: StyleBox = (d.ui["page"] as Control).get_theme_stylebox("panel")
	check(pg is DiaryKit.PageStyle and (pg as KitStyle).kind == KitStyle.Kind.PAPER, "pagina de caderno (papel) dentro da placa")
	var title: GoldText = d.find_child("TitleText", true, false) as GoldText
	check(title != null and title.text == Tr.t("menu.diary").to_upper(), "titulo em ouro na faixa")
	var chips: Node = d.ui["chips"]
	check_eq((chips.get_node("Chip_won").find_child("Value", true, false) as Label).text, "1/%d" % FreightMarket.all_routes().size(), "placa TRECHOS VENCIDOS")
	check_eq((chips.get_node("Chip_money").find_child("Value", true, false) as Label).text, Tr.yen(int(_gs().money())), "placa DINHEIRO")
	check_eq((chips.get_node("Chip_fame").find_child("Value", true, false) as Label).text, "30", "placa FAMA")
	check_eq(d.find_children("*", "NeonButton", true, false).size(), 0, "sem neon (nada aqui e a acao que a tela convida)")
	check_eq(d.find_children("*", "Button", true, false).size(), 2, "so 2 botoes: VOLTAR e NOVA CARREIRA")
	check(d.ui["career"] is SafetyKey, "NOVA CARREIRA = tecla com tampa de seguranca")
	check(d.first_button == d.ui["back"], "foco comeca no VOLTAR")
	_close(d)


func test_entries_match_rows() -> void:
	var d: DrivingDiary = _open()
	var rows: Array = DrivingDiary.rows(_gs())
	var bosses: int = DiaryBosses.entries(_gs()).size()   # T-621: chefes_personalidade ON = the bosses' page under the stretches
	var n: int = (d.ui["page"].get_meta("rows") as Array).size() - bosses
	check_eq(n, rows.size(), "uma entrada por trecho")
	for i in n:
		var e: HBoxContainer = _entry(d, i)
		check_eq((e.find_child("RouteName", true, false) as Label).text, String(rows[i][0]), "nome do trecho %d" % i)
		check_eq((e.find_child("BestTime", true, false) as Label).text, String(rows[i][1]), "melhor tempo %d" % i)
		check_eq((e.find_child("BestPos", true, false) as Label).text, String(rows[i][2]), "melhor posicao %d" % i)
	check_eq(String(rows[0][1]), "3:04,37", "tempo m:ss,cc (T-328, nao arredonda)")
	var won: Hanko = _entry(d, 0).find_child("Stamp", true, false) as Hanko
	check(won != null and won.text() == Tr.t("diary.status_won").to_upper() and won.ink == KitPalette.STAMP, "carimbo VENCIDO em tinta vermelha")
	var open: Hanko = _entry(d, 1).find_child("OpenStamp", true, false) as Hanko
	check(open != null and open.text() == Tr.t("diary.status_open").to_upper(), "carimbo ABERTO em tinta escura")
	var r2: RouteDef = FreightMarket.all_routes()[2]
	var fame: Label = _entry(d, 2).find_child("FameNeeded", true, false) as Label
	check(fame != null and fame.text == Tr.t("market.locked", [r2.fame_required]), "bloqueado: cadeado + a Fama que falta")
	_close(d)
	var gs: Node = _gs()                                 # recorde impossivel (corrida de depuracao) continua ignorado
	gs.profile["routes_done"][String(FreightMarket.all_routes()[0].id)] = {"won": true, "best_time": 7.0, "best_position": 1}
	check_eq(String(DrivingDiary.entries(gs)[0]["time"]), Tr.t("diary.none"), "tempo impossivel nao aparece (T-328)")
	gs.new_profile()


func test_profile_untouched() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	gs.profile["fame"] = 30
	gs.profile["routes_done"][String(FreightMarket.all_routes()[0].id)] = {"won": true, "best_time": 184.37, "best_position": 1, RaceRecord.LEN_KEY: RaceRecord.route_length(String(FreightMarket.all_routes()[0].id))}   # T-354
	var before: String = JSON.stringify(gs.profile, "", true)
	var holder := Control.new()
	holder.size = Vector2(960, 540)
	_root().add_child(holder)
	var d := DrivingDiary.new()
	d.build(gs)
	holder.add_child(d)
	_settle(d)
	check_eq(JSON.stringify(gs.profile, "", true), before, "o diario so le o perfil (nada muda no save)")
	_root().remove_child(holder)
	holder.free()
	gs.new_profile()


func test_safety_key_and_confirm() -> void:
	var d: DrivingDiary = _open()
	var asked: Array = []
	d.new_career_pressed.connect(func() -> void: asked.append(1))
	var key: SafetyKey = d.ui["career"]
	check_eq(key.cover, 0.0, "tampa fechada")
	key.pressed.emit()
	check(key.cover >= 1.0 and asked.size() == 1, "um aperto: a tampa abre e pede a confirmacao (mesmo numero de toques)")
	d.career_closed()
	check_eq(key.cover, 0.0, "cancelou: a tampa fecha")
	_close(d)
	Dialogos.fechar_todos()
	var got: Array = []
	for want in [CareerConfirm.NO, CareerConfirm.YES]:   # T-466: DialogoDekotora (Dialogos.confirmar com perigo)
		var dlg: DialogoDekotora = CareerConfirm.ask(_root())
		dlg.answered.connect(func(id: String) -> void: got.append(id))
		check(dlg.plate.get_theme_stylebox("panel") is KitStyle, "confirmacao numa placa de aco")
		check_eq(dlg.find_children("*", "NeonButton", true, false).size(), 0, "confirmacao sem neon")
		check_eq(dlg.title_label.text, Tr.t("menu.new_career_q").to_upper(), "pergunta")
		check_eq(dlg.focus_id, CareerConfirm.NO, "foco comeca no CANCELAR")
		(dlg.buttons[want] as Button).pressed.emit()
	check(got == [CareerConfirm.NO, CareerConfirm.YES], "CANCELAR e SIM, RECOMECAR respondem (o menu faz o resto, igual)")
	check(not Dialogos.aberto(), "fechou")


func test_touch_list() -> void:
	var d: DrivingDiary = _open()
	check(d.ui["scroll"] is TouchScroll, "pagina numa lista TouchScroll (T-165)")
	var e: Control = _entry(d, 0)
	check(TouchScroll.of(e) == d.ui["scroll"], "entradas dentro da lista")
	check(e.mouse_filter != Control.MOUSE_FILTER_STOP, "entrada deixa o arraste chegar na lista (rola por toque)")
	_close(d)


func _kit_fonts() -> Dictionary:
	var out: Dictionary = {}
	for f in [KitPalette.display(), KitPalette.display(true), KitPalette.text(), KitPalette.text(true), KitPalette.mono()]:
		out[f.resource_path] = true
		if f is FontVariation and (f as FontVariation).base_font != null:
			out[(f as FontVariation).base_font.resource_path] = true
	return out


func _check_glyphs(root: Node, lang: String, kit: Dictionary, bad: PackedStringArray) -> int:
	var seen: int = 0
	for n in root.find_children("*", "Label", true, false) + root.find_children("*", "Button", true, false):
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
	return seen


func test_kit_fonts_every_glyph_no_japanese() -> void:
	var kit: Dictionary = _kit_fonts()
	var bad: PackedStringArray = []
	var seen: int = 0
	for lang in ["pt-BR", "en"]:
		Settings.language = lang
		for fame in [0, 500]:
			var d: DrivingDiary = _open(fame)
			seen += _check_glyphs(d, lang, kit, bad)
			for h in d.find_children("*", "Hanko", true, false):   # carimbos desenham o texto com a fonte deles
				for i in (h as Hanko).text().length():
					var code: int = (h as Hanko).text().unicode_at(i)
					if code > 32 and not KitPalette.display(true).has_char(code):
						bad.append("%s carimbo sem desenho: %s" % [lang, (h as Hanko).text()])
			_close(d)
		Dialogos.fechar_todos()
		var dlg: DialogoDekotora = CareerConfirm.ask(_root())
		seen += _check_glyphs(dlg, lang, kit, bad)
		dlg.dismiss()
	Settings.language = "pt-BR"
	check(seen > 40, "textos conferidos (%d)" % seen)
	check(bad.is_empty(), "so fontes do kit, todos os caracteres com desenho: %s" % ", ".join(bad.slice(0, 6)))


func test_fits_960x540_and_phone_both_languages() -> void:
	for lang in ["pt-BR", "en"]:
		Settings.language = lang
		for screen in [Vector2(960, 540), Vector2(1200, 540)]:
			for fame in [0, 500]:
				var d: DrivingDiary = _open(fame, true, screen)
				var col: Control = d.find_child("Column", true, false) as Control
				var need: Vector2 = col.get_combined_minimum_size() + Vector2(36, 24)
				var where: String = "%s %dx%d Fama %d" % [lang, screen.x, screen.y, fame]
				check(need.y <= screen.y, "%s: altura minima %.0f cabe" % [where, need.y])
				check(need.x <= screen.x, "%s: largura minima %.0f cabe" % [where, need.x])
				var vp := Rect2(Vector2.ZERO, screen)
				check(vp.grow(1.0).encloses((d.ui["back"] as Control).get_parent().get_global_rect()), "%s: rodape dentro da tela" % where)
				var content: float = 0.0
				var all_rows: Array = d.ui["page"].get_meta("rows")
				for ri in DrivingDiary.rows(_gs()).size():         # T-621: the stretches fit; the bosses' page below scrolls
					content += (all_rows[ri] as Control).get_combined_minimum_size().y
				check(content <= (d.ui["scroll"] as Control).size.y + 1.0, "%s: as entradas cabem sem rolar (%.0f de %.0f)" % [where, content, (d.ui["scroll"] as Control).size.y])
				_close(d)
	Settings.language = "pt-BR"
	var d2: DrivingDiary = _open()                       # nome bem longo: encolhe a letra e nunca alarga a pagina
	var e: Dictionary = DrivingDiary.entries(_gs())[0].duplicate()
	e["name"] = "Trecho 12 · Rodovia costeira de Chigasaki até Atami pelo litoral (noite de chuva)"
	e["sub"] = "Litoral · 123,4 km · Rival: Naniwa Tatsu-maru, o Dragão de Aço da Montanha"
	var list: VBoxContainer = d2.ui["list"]
	var long_row: HBoxContainer = DiaryKit.entry(e)
	list.add_child(long_row)
	list.move_child(long_row, 0)
	_settle(d2)
	var col2: Control = d2.find_child("Column", true, false) as Control
	check(col2.get_combined_minimum_size().x + 36.0 <= 960.0, "nome longo nao alarga a tela (%.0f)" % col2.get_combined_minimum_size().x)
	var nm: Label = long_row.find_child("RouteName", true, false) as Label
	LabelFit.fit(nm, 12, false, 2)
	check(LabelFit.fits(nm), "nome longo inteiro (a letra encolhe se precisar): %d px em %.0f" % [nm.get_theme_font_size("font_size"), nm.size.x])
	var sub: Label = long_row.find_child("RouteSub", true, false) as Label
	LabelFit.fit(sub, 9, false, 2)
	check(LabelFit.fits(sub), "linha pequena longa inteira")
	_close(d2)


func test_reduced_effects() -> void:
	var was: bool = bool(Settings.fx_ui_reduce)
	Settings.fx_ui_reduce = true
	var d: DrivingDiary = _open()
	var key: SafetyKey = d.ui["career"]
	key.pressed.emit()
	check(key.cover >= 1.0, "Reduzir efeitos: a tampa so abre (sem animacao)")
	key.close_cover()
	check_eq(key.cover, 0.0, "e so fecha")
	for h in d.find_children("*", "Hanko", true, false):
		check((h as Hanko).k >= 1.0, "carimbos ja impressos (sem pancada)")
	check(DiaryKit.intro(d.ui["page"]).is_empty(), "sem janela: sem entrada animada (os testes medem o layout final)")
	Settings.fx_ui_reduce = was
	_close(d)
