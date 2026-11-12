extends TestCase
## T-362 fase 2: dica de controles antes da corrida (ControlsHint) e a pausa nova com REVER CONTROLES.
## So o esquema do dispositivo em uso, os mesmos 5 rotulos, some na largada, qualquer tecla fecha, aparece nas
## 3 primeiras corridas e nunca conta em corrida de depuracao / sem janela.

const IN_TREE := true


func _root() -> Window:
	return Engine.get_main_loop().root


func _hint(kind: int, review: bool = false) -> ControlsHint:
	var layer := CanvasLayer.new()
	layer.scale = Vector2(2, 2)
	_root().add_child(layer)
	var h := ControlsHint.new()
	h.kind = kind
	h.review = review
	h.follow_device = false
	layer.add_child(h)
	h.size = Vector2(480, 270)
	h.buttons = TouchLayout.build(Vector2(480, 270), 1.0)
	return h


func _free(h: ControlsHint) -> void:
	h.get_parent().free()


func _legends(rows: Array, row: String) -> Array:
	for r in rows:
		if String(r[0]) == row:
			return r[1]
	return []


func test_schemes_come_from_the_input_map() -> void:
	var kb: Array = ControlsHint.scheme(InputDevice.Kind.KEYBOARD)
	check_eq(kb.size(), 5, "teclado: 5 linhas")
	check("W" in _legends(kb, "throttle") and "UP" in _legends(kb, "throttle"), "ACELERA = W e seta para cima")
	check("S" in _legends(kb, "brake") and "DOWN" in _legends(kb, "brake"), "FREIA = S e seta para baixo")
	check_eq(_legends(kb, "steer"), ["A", "D", "LEFT", "RIGHT"] as Array[String], "VIRA = A D e as setas, em pares")
	check_eq(_legends(kb, "horn"), ["H"] as Array[String], "BUZINA = H")
	check_eq(_legends(kb, "camera"), ["C"] as Array[String], "CAMERA = C")
	var pad: Array = ControlsHint.scheme(InputDevice.Kind.GAMEPAD)
	check_eq(_legends(pad, "throttle"), ["RT"], "controle: gatilho direito acelera")
	check_eq(_legends(pad, "brake"), ["LT"], "controle: gatilho esquerdo freia")
	check_eq(_legends(pad, "steer"), ["LS"], "controle: analogico esquerdo vira")
	check_eq(_legends(pad, "horn"), ["X"], "controle: X buzina")
	check_eq(_legends(pad, "camera"), ["Y"], "controle: Y camera")
	var layout: Dictionary = TouchLayout.build(Vector2(600, 270), 1.0)
	for r in ControlsHint.scheme(InputDevice.Kind.TOUCH):
		for id in (r[1] as Array):
			check(layout.has(id), "toque: %s aponta para um controle que existe (%s)" % [r[0], id])
	for row in ControlsHint.ROWS:
		check(ControlsHint.label(row) != "hint." + row and ControlsHint.label(row) != "", "rotulo de %s vem do i18n" % row)


func test_when_it_shows() -> void:
	check(ControlsHint.wanted(0, false, false, false), "1a corrida: mostra")
	check(ControlsHint.wanted(2, false, false, false), "3a corrida: mostra")
	check(not ControlsHint.wanted(3, false, false, false), "4a corrida: nao mostra mais")
	check(not ControlsHint.wanted(0, true, false, false), "corrida de depuracao: nao mostra")
	check(not ControlsHint.wanted(0, false, true, false), "sem janela (testes): nao mostra")
	check(ControlsHint.wanted(9, true, true, true), "--hint= (capturas) mostra sempre")
	check(not ControlsHint.wanted(0, false, false, true, true), "--no-hint ganha")
	check_eq(ControlsHint.SHOW_RACES, 3, "aparece nas 3 primeiras corridas")
	var layer := CanvasLayer.new()
	check(ControlsHint.for_race(layer, null, false) == null, "na suite (sem janela) a corrida nao cria a dica")
	layer.free()


func test_strip_fits_beside_the_hud() -> void:
	for kind in [InputDevice.Kind.KEYBOARD, InputDevice.Kind.GAMEPAD]:
		var h: ControlsHint = _hint(kind)
		var r: Rect2 = h.strip_rect(ControlsHint.scheme(kind), kind)
		var l := HudLayout.new()
		l.size = Vector2(480, 270)
		l.compute()
		check(Rect2(Vector2.ZERO, Vector2(480, 270)).encloses(r), "tira dentro da tela (%s)" % InputDevice.IDS[kind])
		check(r.size.y <= 26.0, "tira baixa e discreta (%.0f de 270)" % r.size.y)
		for c in l.cluster_rects():
			check(not r.intersects(c), "tira fora do velocimetro e das luzes (%s)" % InputDevice.IDS[kind])
		check(r.position.x > l.radar.end.x, "tira a direita do radar")
		_free(h)


func test_touch_tags_point_at_the_real_controls() -> void:
	for hud in [Vector2(480, 270), Vector2(600, 270)]:
		var h: ControlsHint = _hint(InputDevice.Kind.TOUCH)
		h.size = hud
		h.buttons = TouchLayout.build(hud, 1.0)
		for row in ControlsHint.ROWS:
			var t: Dictionary = h.touch_tag(row)
			check(not t.is_empty(), "etiqueta de %s" % row)
			if t.is_empty():
				continue
			var r: Rect2 = t["rect"]
			check(Rect2(Vector2.ZERO, hud).encloses(r), "%s dentro da tela %s" % [row, hud])
			if row == "steer":
				continue                               # sits between the two arrows on purpose
			var own: Array = _legends(ControlsHint.scheme(InputDevice.Kind.TOUCH), row)
			for id in h.buttons:
				if id in own:
					continue
				check(not r.intersects(h.buttons[id]["rect"]), "%s nao cobre o controle %s" % [row, id])
		_free(h)


func test_closes_at_the_start_and_on_any_press() -> void:
	var st: Node = _root().get_node("Settings")
	var seen: int = int(st.hint_races)
	var h: ControlsHint = _hint(InputDevice.Kind.KEYBOARD)
	h.count_on_close = false                           # never writes the options file in a test
	h.tick(2.5, true)
	check(h.visible and not h._closing, "na contagem: visivel")
	h.tick(2.0, false)
	check(not h.visible, "HUD escondido (abertura do duelo): escondida")
	h.tick(1.5, true)
	h._process(0.1)
	var k := InputEventKey.new()
	k.keycode = KEY_W
	k.pressed = true
	h._input(k)
	check(not h._closing, "tecla logo no comeco (ja apertada) nao fecha")
	h._process(ControlsHint.MIN_SHOWN_S)
	h._input(k)
	check(h._closing, "qualquer tecla fecha")
	_free(h)
	var h2: ControlsHint = _hint(InputDevice.Kind.TOUCH)
	h2.count_on_close = false
	h2.tick(1.0, true)
	h2._process(0.5)
	h2.tick(0.0, true)
	check(h2._closing, "some sozinha na largada")
	h2._process(1.0)
	check(h2.is_queued_for_deletion(), "e sai da arvore")
	_free(h2)
	var h3: ControlsHint = _hint(InputDevice.Kind.TOUCH)
	h3.count_on_close = false
	h3.tick(1.0, true)
	h3._process(0.6)
	var t := InputEventScreenTouch.new()
	t.pressed = true
	h3._input(t)
	check(h3._closing, "qualquer toque fecha")
	_free(h3)
	check_eq(int(st.hint_races), seen, "os testes nao gastam as 3 vezes do jogador")


func test_pause_menu_has_review_controls() -> void:
	var pm := PauseMenu.new()
	_root().add_child(pm)
	var got: Array[String] = []
	pm.controls_pressed.connect(func() -> void: got.append("controls"))
	pm.resume_pressed.connect(func() -> void: got.append("resume"))
	check(pm.keys.has("controls") and pm.keys.has("options") and pm.keys.has("rematch") and pm.keys.has("giveup"),
			"pausa: revanche, desistir, configuracoes e rever controles")
	check(pm.first_button == pm.keys["resume"], "CONTINUAR e o primeiro (foco)")
	var conns: Array = (pm.keys["controls"] as Button).pressed.get_connections()
	(conns[conns.size() - 1]["callable"] as Callable).call()
	check_eq(got, ["controls"] as Array[String], "REVER CONTROLES avisa a corrida")
	check(not pm.keys.has("freecam"), "camera livre so quando liberada")
	check_eq((pm.keys["controls"] as Button).text, Tr.t("race.review_controls").to_upper(), "texto do i18n")
	pm.free()
