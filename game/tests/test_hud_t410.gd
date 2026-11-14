extends TestCase
## T-410: a linguagem visual do jogo (HudFrame / HudIcons / HudTrim) no HUD, na pausa e nos resultados: os componentes
## carregam, o HUD monta nos 3 perfis (baixo, medio, alto) e no modo celular sem erro, os textos vem do i18n (pt-BR e en),
## os alvos de toque nao encolheram e nenhum texto das caixas fixas passa da caixa nas frases mais compridas dos dois idiomas.

const IN_TREE := true

const HUD_KEYS: Array[String] = ["hud.position", "hud.clock.run", "hud.clock.left", "hud.rival", "hud.seg.front", "hud.seg.left",
		"hud.seg.right", "hud.seg.rear", "hud.seg.cargo", "hud.lane_hint", "hud.go", "hud.timeout", "hud.overtake", "hud.finish",
		"race.paused", "race.resume", "race.rematch", "race.giveup", "race.review_controls", "menu.settings"]


func _root() -> Window:
	return Engine.get_main_loop().root


func _sim() -> RaceSim:
	var tr := Track.new()
	tr.add_section(6000.0, 0.0)
	var sim := RaceSim.new(tr)
	sim.add_truck(500.0, Lanes.X[Lanes.CENTER])
	sim.add_truck(560.0, Lanes.X[Lanes.CENTER] + 3.0)
	sim.finish_z = 5000.0
	sim.deadline = 245.0
	return sim


# --- components ---------------------------------------------------------------------------------------------------

func test_components_load() -> void:
	check(HudFrame.display() != null and HudFrame.display(true) != null, "fonte de titulo do kit (Saira)")
	check(HudFrame.text_font() != null and HudFrame.mono() != null, "fonte de texto e mono do kit")
	check_eq(HudStyle.heading(), KitPalette.display(false), "o HUD usa a fonte de titulos do menu")
	check(HudIcons.IDS.size() >= 15, "icones desenhados por codigo")
	for id in TouchDraw.HUD_ICON.values():
		check(id in HudIcons.IDS, "icone do toque existe em HudIcons: %s" % id)
	var trim: HudTrim = HudTrim.make("wave", 12.0)
	check_eq(trim.custom_minimum_size.y, 12.0, "HudTrim guarda a altura")
	check_eq(trim.mouse_filter, Control.MOUSE_FILTER_IGNORE, "HudTrim nao pega o mouse")
	trim.free()


func test_cut_poly_signature_corners() -> void:
	var r := Rect2(10, 20, 100, 40)
	var p: PackedVector2Array = HudFrame.cut_poly(r, 3.0)
	check_eq(p.size(), 6, "canto de cima a esquerda e de baixo a direita cortados (6 pontos)")
	check_eq(HudFrame.cut_poly(r, 3.0, 15).size(), 8, "4 cantos cortados = 8 pontos")
	check_eq(HudFrame.cut_poly(r, 3.0, 0).size(), 4, "sem corte = retangulo")
	for q in p:
		check(r.grow(0.01).has_point(q), "ponto dentro do retangulo")


func test_detail_tier_follows_quality_and_reduced_effects() -> void:
	var st: Node = _root().get_node("Settings")
	var q: int = int(st.quality)
	var red: bool = bool(st.fx_ui_reduce)
	var fl: bool = bool(st.fx_reduce_flash)
	st.fx_ui_reduce = false
	st.fx_reduce_flash = false
	for pair in [[0, 0], [1, 1], [2, 2], [3, 2]]:
		st.quality = int(pair[0])
		HudFrame.sync()
		check_eq(HudFrame.tier, int(pair[1]), "qualidade %d -> detalhe %d" % [pair[0], pair[1]])
		check(not HudFrame.calm, "sem opcao de reduzir = animado")
	st.fx_ui_reduce = true
	HudFrame.sync()
	check(HudFrame.calm, "reduzir efeitos da interface = calmo")
	st.fx_ui_reduce = false
	st.fx_reduce_flash = true
	HudFrame.sync()
	check(HudFrame.calm, "reduzir clarões = calmo")
	st.quality = q
	st.fx_ui_reduce = red
	st.fx_reduce_flash = fl
	HudFrame.sync()


# --- the HUD builds in the 3 profiles ----------------------------------------------------------------------------

func test_hud_mounts_in_three_profiles_and_phone() -> void:
	var st: Node = _root().get_node("Settings")
	var q: int = int(st.quality)
	for quality in [0, 1, 2]:
		for touch in [false, true]:
			st.quality = quality
			var hud := RaceHud.new()
			_root().add_child(hud)
			hud.bind(_sim(), 0)
			hud.touch_layout = touch
			check_eq(HudFrame.tier, quality, "bind sincroniza o detalhe (perfil %d)" % quality)
			hud.show_banner(Tr.t("hud.go"), 1.0)
			for i in 3:
				hud._process(1.0 / 60.0)
			check(hud.gauge != null and hud.clocks != null and hud.segments != null, "pecas do HUD (perfil %d, toque %s)" % [quality, touch])
			for r in hud.layout.cluster_rects():
				check(hud.layout._clear(r), "perfil %d toque %s: o painel nao fica sob um botao" % [quality, touch])
			hud.countdown = 2.0
			hud._process(1.0 / 60.0)
			hud.queue_free()
	st.quality = q
	HudFrame.sync()


func test_pieces_keep_their_size_and_hit_areas() -> void:
	check_eq(HudLayout.GAUGE, 84.0, "velocimetro com o mesmo tamanho")
	check_eq(HudLayout.POS, Vector2(74, 36), "placa de posicao com o mesmo tamanho")
	check_eq(HudLayout.CLOCKS, Vector2(124, 72), "relogios com o mesmo tamanho")
	check_eq(RaceCamButton.ICON_SIZE, Vector2(26, 17), "icone da camera com o mesmo alvo")
	var dmg := DamageSegments.new()
	dmg.size = HudLayout.SEG
	check_eq(dmg.index_at(Vector2(2, 3)), 0, "toque no 1o segmento")
	check_eq(dmg.index_at(Vector2(HudLayout.SEG.x - 2.0, 3)), 4, "toque no ultimo segmento")
	dmg.free()


# --- touch buttons: the targets did not shrink --------------------------------------------------------------------

func test_touch_targets_not_smaller_than_minimum() -> void:
	for s in [1.0, 1.25]:
		var lay: Dictionary = TouchControls.button_layout(Vector2(600, 270), s)
		for id in lay:
			var b: Dictionary = lay[id]
			var hit: Rect2 = b["hit"]
			check(hit.size.x >= 28.0 * s * 0.99 and hit.size.y >= 28.0 * s * 0.99, "alvo de toque de %s tem pelo menos 28 unidades (%s)" % [id, hit.size])
		for id in ["left", "right"]:
			check(float(lay[id]["radius"]) >= TouchLayout.ARROW_R * s - 0.01, "setas de direcao mantem o raio")
		check(float(lay["pause"]["radius"]) >= TouchLayout.PAUSE_R * 0.9 - 0.01, "pausa mantem o raio")


# --- texts ---------------------------------------------------------------------------------------------------------

func test_texts_come_from_i18n_in_both_languages() -> void:
	var st: Node = _root().get_node("Settings")
	var was: String = String(st.language)
	for lang in ["pt-BR", "en"]:
		st.language = lang
		for k in HUD_KEYS:
			var txt: String = Tr.t(k, [1] if k == "hud.finish" else [])
			check(txt != k and txt != "", "%s: %s tem texto" % [lang, k])
	st.language = was


func test_longest_texts_fit_their_boxes_in_both_languages() -> void:
	var st: Node = _root().get_node("Settings")
	var was: String = String(st.language)
	var seg_w: float = (HudLayout.SEG.x - DamageSegments.SEG_GAP * 4.0) / 5.0 + DamageSegments.SEG_GAP
	for lang in ["pt-BR", "en"]:
		st.language = lang
		for seg in HudStatus.SEGMENTS:
			var txt: String = Tr.t("hud.seg." + seg)
			var w: float = HudStyle.text_width(txt, 6, false)
			check(w <= seg_w, "%s: rotulo do segmento '%s' cabe (%.1f <= %.1f)" % [lang, txt, w, seg_w])
		var clocks_label_w: float = HudLayout.CLOCKS.x - 21.0 - 7.0 - 46.0       # icon + LED digits on the right
		for k in ["hud.clock.run", "hud.clock.left"]:
			var w2: float = HudFrame.text_font().get_string_size(Tr.t(k), HORIZONTAL_ALIGNMENT_LEFT, -1, 7).x
			check(w2 <= clocks_label_w, "%s: %s cabe na linha do relogio (%.1f <= %.1f)" % [lang, k, w2, clocks_label_w])
		var pos_w: float = HudFrame.text_font().get_string_size(Tr.t("hud.position"), HORIZONTAL_ALIGNMENT_LEFT, -1, 7).x
		check(pos_w <= HudLayout.POS.x - 39.0 - 3.0, "%s: POSICAO cabe na placa (%.1f)" % [lang, pos_w])
		for k in ["hud.go", "hud.timeout", "hud.overtake"]:             # the banner plaque grows with the text (RaceHud._draw_banner)
			var bw: float = HudFrame.display(true).get_string_size(Tr.t(k), HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x + 96.0
			check(bw <= 480.0 - 24.0, "%s: banner '%s' cabe na tela de 480 unidades (%.0f)" % [lang, Tr.t(k), bw])
		var fin: float = HudFrame.display(true).get_string_size(Tr.t("hud.finish", [1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x + 96.0
		check(fin <= 480.0 - 24.0, "%s: banner de chegada cabe (%.0f)" % [lang, fin])
		var hint: float = HudStyle.text_width(Tr.t("hud.lane_hint"), 11) + 20.0
		check(hint <= 480.0 - 24.0, "%s: dica de faixa cabe (%.0f)" % [lang, hint])
	st.language = was


func test_pause_gets_the_trims_and_keeps_one_neon() -> void:
	var pm := PauseMenu.new()
	_root().add_child(pm)
	var trims: Array = pm.find_children("*", "HudTrim", true, false)
	check_eq(trims.size(), 2, "pausa: fita de alerta + faixa de ondas")
	check_eq(pm.find_children("*", "NeonButton", true, false).size(), 1, "pausa: um neon so (CONTINUAR)")
	pm.free()
