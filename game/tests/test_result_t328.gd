extends TestCase
## T-328: Vitória / Derrota redone with the UI kit (docs/DIRECAO_UI.md). Checks the kit pieces on the screen (steel
## plate, lacquer band with metal headline, seal, receipt with the ink stamp PAGO / NÃO PAGO, neon CONTINUE), that the
## whole plate fits in the 960x540 base for every demo, the new ceremony steps (seal, stamp after the payment, neon
## switching on), "Reduzir efeitos da interface", and that the economy slots (level stars, recover-cargo ad) exist but
## stay hidden by the flag.

const IN_TREE := true
const KINDS: Array[String] = ["result", "result_first", "result_lose", "result_timeout", "result_zero", "result_wreck", "result_long"]
const BASE_H: float = 540.0


func _screen(kind: String, skip: bool = true) -> ResultScreen:
	var s := ResultScreen.new()
	s.quiet = true
	(Engine.get_main_loop() as SceneTree).root.add_child(s)
	s.show_result(ResultScreen.demo_result(kind))
	if skip:
		s.skip()
	s._process(0.0)
	return s


func _free(s: ResultScreen) -> void:
	s.get_parent().remove_child(s)
	s.free()


func _settings() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node_or_null("Settings")


func _layout(n: Node) -> void:
	if n is Container:
		n.notification(Container.NOTIFICATION_SORT_CHILDREN)
	for c in n.get_children():
		_layout(c)


## Invalidates every minimum size (wrapped labels follow their new width) and sends the signal that holders listen
## to (PopHolder, the receipt overlay) right away; in the game this happens on the next frame.
func _refresh_min(n: Node) -> void:
	for c in n.get_children():
		_refresh_min(c)
	if n is Control:
		(n as Control).update_minimum_size()
		(n as Control).minimum_size_changed.emit()


func test_kit_pieces_on_the_screen() -> void:
	var w: ResultScreen = _screen("result")
	check(w._panel_holder.child is MetalPlate, "painel = placa de aco rebitada")
	check_eq((w._panel_holder.child as MetalPlate).style.rivets, 8, "8 rebites")
	check(w.continue_button is NeonButton, "CONTINUAR em neon")
	check_eq(w.continue_button.power, 1.0, "neon aceso depois de pular")
	check_eq(w.header.title_text.metal, GoldText.Metal.GOLD, "VITORIA em ouro")
	check_eq(w.header.band.style.tint, KitPalette.NAVY_LIGHT, "faixa azul na vitoria")
	check(w.seal.won, "selo de vitoria")
	check_eq(w.seal.crest.kamon, "laurel", "brasao do louro")
	var hk: Hanko = w.anim.get("hanko") as Hanko
	check(hk != null and hk.text() == Tr.t("result.stamp_paid"), "carimbo PAGO")
	check_eq(hk.k, 1.0, "carimbo batido depois de pular")
	check(w.anim.get("receipt") is PaperSlip, "recibo de papel")
	check(w.brand is BrandMark, "marca curta CD no canto")
	_free(w)
	var l: ResultScreen = _screen("result_lose")
	check_eq(l.header.title_text.metal, GoldText.Metal.RED, "DERROTA em laca vermelha")
	check_eq(l.header.band.style.tint, KitPalette.WINE, "faixa vinho na derrota")
	check(not l.seal.won, "selo de derrota")
	check_eq(l.seal.crest.kamon, "cracked", "anel rachado")
	check_eq((l.anim.get("hanko") as Hanko).text(), " ".join(Tr.t("result.stamp_unpaid").split("|")), "carimbo NAO PAGO")
	check(not l.highlight.visible, "sem destaque = sem moldura vazia")
	_free(l)
	var t: ResultScreen = _screen("result_timeout")
	check_eq((t.header.band.row.get_child(0) as KamonIcon).kamon, "clock", "tempo esgotado: relogio")
	check(t.header.title_text.get_theme_font_size("font_size") < 40, "titulo comprido em tamanho menor")
	_free(t)


func test_plate_fits_the_base_screen() -> void:
	var st: Node = _settings()
	var was: String = String(st.language) if st != null else "pt-BR"
	for kind in KINDS:
		for lang in ["pt-BR", "en"]:
			if st != null:
				st.language = lang
			var s: ResultScreen = _screen(kind)
			for i in 6:                                    # no frame runs in the tests: settle the layout by hand
				_layout(s)
				_refresh_min(s)
			var h: float = s._panel_holder.get_combined_minimum_size().y
			check(h <= BASE_H - 24.0, "%s/%s: placa cabe na altura (%.0f <= %.0f)" % [kind, lang, h, BASE_H - 24.0])
			_free(s)
	if st != null:
		st.language = was


func test_ceremony_seal_stamp_and_neon() -> void:
	var c := ResultCeremony.new(66520, 118, true, 9, 2)
	check_eq(c.seal(), 0.0, "selo escondido no inicio")
	check_eq(c.neon(), 0.0, "neon apagado no inicio")
	c.step(ResultCeremony.TITLE_AT + ResultCeremony.SEAL_S + 0.01)
	check_eq(c.seal(), 1.0, "selo pousado")
	var got: Array[String] = []
	while not c.done():
		got.append_array(c.step(1.0 / 60.0))
	check(got.has("hanko"), "evento do carimbo")
	check(c.hanko_at > ResultCeremony.PAY_AT + ResultCeremony.PAY_S, "carimbo depois do dinheiro")
	check_eq(c.hanko(), 1.0, "carimbo batido no fim")
	check_eq(c.neon(), 1.0, "neon aceso no fim")
	check(c.end_at < 3.5, "curta (%.2f s)" % c.end_at)
	var lose := ResultCeremony.new(0, 0, false, 6, 0)
	check_near(lose.hanko_at, ResultCeremony.PAY_AT + ResultCeremony.HANKO_NO_PAY, 0.001, "sem pagamento: carimbo depois do recibo")
	check(lose.hanko_at < lose.end_at, "carimbo antes do fim")
	var w: ResultScreen = _screen("result", false)
	check(w.continue_button.power < 0.5, "neon ainda apagado no comeco")
	check_eq((w.anim.get("hanko") as Hanko).k, 0.0, "carimbo ainda nao bateu")
	_free(w)


func test_numbers_count_up_and_land_exact() -> void:
	var s: ResultScreen = _screen("result", false)
	s.ceremony.step(ResultCeremony.ROWS_AT + 0.1)
	s._apply_look()
	var first: CountUpLabel = (s.anim["counters"] as Array)[0]
	check(first.text != ResultText.race_clock(184.37), "tempo ainda contando")
	s.skip()
	s._apply_look()
	check_eq(first.text, ResultText.race_clock(184.37), "tempo exato no fim")
	_free(s)


func test_reduced_effects() -> void:
	var st: Node = _settings()
	if st == null:
		check(true, "sem Settings (pulado)")
		return
	var old: bool = st.fx_ui_reduce
	st.fx_ui_reduce = true
	var s: ResultScreen = _screen("result", false)
	check_eq(s._panel_holder.mode, "fade", "placa so aparece (sem cair e balancar)")
	check_eq(s._title_holder.mode, "fade", "titulo sem impacto")
	s.ceremony.step(ResultCeremony.PANEL_S * 0.7)
	s._apply_look()
	check_eq(s._panel_holder.child.rotation, 0.0, "sem balanco")
	s.ceremony.step(0.1)                               # t = 0.45: the seal is mid-entry
	s._apply_look()
	check_eq(s.seal.medal.rotation, 0.0, "selo sem girar")
	check_eq(s.seal.medal.scale, Vector2.ONE, "selo sem zoom")
	check_eq(NeonButton.flicker(0.3, true), 0.3, "neon sem piscar")
	s.skip()
	s._apply_look()
	check(not s.seal.glint.visible, "sem brilho que passeia no selo")
	_free(s)
	st.fx_ui_reduce = old
	var n: ResultScreen = _screen("result", false)
	check_eq(n._panel_holder.mode, "drop", "normal: a placa cai e balanca")
	n.ceremony.step(ResultCeremony.PANEL_S * 0.8)
	n._apply_look()
	check(absf(n._panel_holder.child.rotation) > 0.0001, "balanca no meio da entrada")
	n.skip()
	n._apply_look()
	check_eq(n._panel_holder.child.rotation, 0.0, "para reta no fim")
	_free(n)


func test_economy_slots_hidden_by_flag() -> void:
	var s: ResultScreen = _screen("result")
	check(s.header.level_slot != null and not s.header.level_slot.visible, "estrelas de nivel prontas e escondidas")
	check(s.recover_slot != null and not s.recover_slot.visible, "anuncio de recuperar carga escondido")
	check_eq(s.find_children("*", "Button", true, false).size(), 1, "so o CONTINUAR")
	_free(s)
	ResultScreen.economy_slots = true
	var on: ResultScreen = _screen("result")
	check(on.header.level_slot.visible, "com a flag: estrelas aparecem")
	check(on.recover_slot.visible and on.recover_slot.get_child(0) is Keycap, "com a flag: tecla do anuncio")
	_free(on)
	var lose: ResultScreen = _screen("result_lose")
	check(not lose.recover_slot.visible, "derrota: sem anuncio (nao ha carga a recuperar)")
	_free(lose)
	ResultScreen.economy_slots = false


func test_tight_title_font_and_centred_mark() -> void:
	var g: GoldText = GoldText.make("VITÓRIA", 40)
	var full: float = KitPalette.display(true).get_height(40)
	check(g.get_minimum_size().y < full - 10.0, "titulo sem a sobra da fonte (%.0f < %.0f)" % [g.get_minimum_size().y, full])
	g.free()
	var b: BrandMark = BrandMark.make(96.0)
	var f: Font = b.letters.get_theme_font("font")
	var mid: float = b.letters.position.y + f.get_ascent(b.letters.px) - float(b.letters.px) * 0.35
	check_near(mid, 48.0, 1.5, "CD centrado no anel")
	b.free()
	var k: KamonIcon = KamonIcon.make("wheel", 64)
	check_eq(k.texture_filter, CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS, "brasao suave (nao serrilhado)")
	k.free()
