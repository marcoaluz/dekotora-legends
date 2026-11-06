extends TestCase
## T-310: result screen redone by the Marco's script. Checks, for victory, defeat, time out, all zeros, many damages
## and the first win (S): every number on the screen is the one in the result (no recalculation), the headline and
## its colour, the grade seal is RaceGrade.of (A, S, B, C appear), clear "SEM PAGAMENTO" with the reason, damaged
## parts (icon + state, at most 3 + "na garagem"), condition bars with the old percentages and colours, the summary
## chips, no Japanese script anywhere, CONTINUE keeps its behaviour (first press skips, next continues), the
## ceremony order (title, seal, numbers, bars, damages, banner) and the result camera framing.
## T-328: the screen is now built with the UI kit (LED bars instead of ResultBar, metal headline, ink stamp after the
## payment, states in capitals); the checks are the same.

const IN_TREE := true
const KINDS: Array[String] = ["result", "result_first", "result_lose", "result_timeout", "result_zero", "result_wreck"]


func _screen(kind: String) -> ResultScreen:
	var s := ResultScreen.new()
	s.quiet = true
	(Engine.get_main_loop() as SceneTree).root.add_child(s)
	s.show_result(ResultScreen.demo_result(kind))
	s.skip()
	s._process(0.0)
	return s


func _free(s: ResultScreen) -> void:
	s.get_parent().remove_child(s)
	s.free()


func _texts(n: Node, out: PackedStringArray) -> PackedStringArray:
	if n is Label:
		out.append((n as Label).text)
	if n is Button:
		out.append((n as Button).text)
	for c in n.get_children():
		_texts(c, out)
	return out


func _bars(n: Node, out: Array) -> Array:
	if n is LedBar:
		out.append(n)
	for c in n.get_children():
		_bars(c, out)
	return out


func test_every_number_comes_from_the_result() -> void:
	for kind in KINDS:
		var res: Dictionary = ResultScreen.demo_result(kind)
		var s: ResultScreen = _screen(kind)
		var t: PackedStringArray = _texts(s, PackedStringArray())
		var won: bool = String(res["outcome"]) == "win"
		check(ResultText.race_clock(float(res["time"])) in t, "%s: tempo" % kind)
		check(t.has(str(int(res["overtakes"]))), "%s: ultrapassagens" % kind)
		check(t.has(str(int(res["destaque"]))), "%s: Destaque" % kind)
		check(t.has("+%d" % int(res["fame"])), "%s: Fama" % kind)
		check(t.has(Tr.yen(int(res["freight"]))), "%s: frete" % kind)
		check(t.has(Tr.yen(int(res["pay"]))), "%s: pagamento %s" % [kind, Tr.yen(int(res["pay"]))])
		if won:
			var pb: int = int(res["position_bonus"])                  # T-328: zero = "0 ¥" (no "+0 ¥")
			check(t.has(("+" + Tr.yen(pb)) if pb > 0 else Tr.yen(0)), "%s: bonus de posicao" % kind)
			if int(res["cargo_loss_yen"]) > 0:
				check(t.has("-" + Tr.yen(int(res["cargo_loss_yen"]))), "%s: perda de carga" % kind)
		var bars: Array = _bars(s, [])
		check_eq(bars.size(), 3, "%s: 3 barras" % kind)
		var sys: Dictionary = res["systems"]
		for i in 3:
			var want: int = roundi(float(sys[["engine", "steering", "cargo"][i]]))
			check_eq((bars[i] as LedBar).pct, want, "%s: barra %d" % [kind, i])
			check_eq((bars[i] as LedBar).shown_pct(), want, "%s: barra %d cheia depois de pular" % [kind, i])
		check_eq(s.plate.letter_text(), RaceGrade.letter(RaceGrade.of(res)), "%s: nota" % kind)
		check_eq(s.plate.letter_text(), RaceGrade.letter(int(res.get("grade", RaceGrade.of(res)))), "%s: nota (grade do resultado)" % kind)
		for txt in t:
			check(not _has_japanese(txt), "%s: sem escrita japonesa (%s)" % [kind, txt])
		_free(s)


func test_headline_colours_and_grades_cover_all_letters() -> void:
	var letters: Dictionary = {}
	for kind in KINDS:
		letters[RaceGrade.letter(RaceGrade.of(ResultScreen.demo_result(kind)))] = true
	check_eq(letters.keys().size(), 4, "os demos mostram S, A, B e C (%s)" % str(letters.keys()))
	check_eq(ResultText.headline(ResultScreen.demo_result("result")), "VITÓRIA", "vitoria")
	check_eq(ResultText.headline(ResultScreen.demo_result("result_lose")), "DERROTA", "derrota")
	check_eq(ResultText.headline(ResultScreen.demo_result("result_timeout")), "TEMPO ESGOTADO", "tempo")
	check_eq(ResultText.position_text(ResultScreen.demo_result("result_lose")), "2º LUGAR", "posicao")
	var win: ResultScreen = _screen("result")
	var lose: ResultScreen = _screen("result_lose")
	check_eq(win.header.title_text.metal, GoldText.Metal.GOLD, "vitoria em ouro")
	check_eq(lose.header.title_text.metal, GoldText.Metal.RED, "derrota em laca vermelha")
	check_eq(lose.header.title_text.metal_colour(), ResultScreen.RED, "derrota vermelha")
	check_eq(win.header.title_text.text, "VITÓRIA", "titulo da vitoria")
	_free(win)
	_free(lose)


func test_no_payment_is_clear() -> void:
	for kind in ["result_lose", "result_timeout", "result_zero"]:
		var s: ResultScreen = _screen(kind)
		var t: PackedStringArray = _texts(s, PackedStringArray())
		check(t.has(Tr.t("result.no_pay").to_upper()), "%s: SEM PAGAMENTO" % kind)
		check(t.has(ResultText.no_pay_reason(ResultScreen.demo_result(kind))), "%s: motivo" % kind)
		check(not t.has(Tr.t("result.pay_received").to_upper()), "%s: nao diz recebido" % kind)
		_free(s)
	var w: ResultScreen = _screen("result")
	check(_texts(w, PackedStringArray()).has(Tr.t("result.pay_received").to_upper()), "vitoria: PAGAMENTO RECEBIDO")
	_free(w)


func test_damages_icons_states_and_garage_overflow() -> void:
	var s: ResultScreen = _screen("result_wreck")
	var rows: Array = s.anim["damages"]
	check_eq(rows.size(), ResultCards.MAX_DAMAGES, "no maximo 3 pecas na tela")
	check_eq((rows[0] as ResultDamageRow).state, "broken", "1a quebrada")
	check_eq((rows[1] as ResultDamageRow).state, "dent", "2a amassada")
	check((rows[0] as ResultDamageRow).get_child(0) is TextureRect, "icone, nao so texto")
	check_eq((rows[0] as ResultDamageRow).integrity, 0.0, "quebrada = 0%")
	var t: PackedStringArray = _texts(s, PackedStringArray())
	check(t.has(Tr.t("result.more_in_garage", [3])), "+3 na garagem")
	check(t.has(ResultText.state_name("broken").to_upper()) and t.has(ResultText.state_name("dent").to_upper()), "estados escritos")
	_free(s)
	var ok: ResultScreen = _screen("result_zero")
	check(_texts(ok, PackedStringArray()).has(Tr.t("result.no_damage")), "sem dano: aviso verde")
	check((ok.anim["damages"] as Array).is_empty(), "sem linhas de dano")
	_free(ok)


## Runs the container layout without frames (sort every container, a few passes: min sizes settle top-down).
func _layout(n: Node) -> void:
	if n is Container:
		n.notification(Container.NOTIFICATION_SORT_CHILDREN)
	for c in n.get_children():
		_layout(c)


func _fitted(n: Node, out: Array) -> Array:
	if n is Label and n.has_meta("fit_base_px"):
		out.append(n)
	for c in n.get_children():
		_fitted(c, out)
	return out


## T-312: the record banner (2 highlights) and long part names in DANOS show their whole text (no "…").
func test_long_texts_are_not_cut() -> void:
	var names: Array[String] = []
	for kind in ["result", "result_wreck", "result_long"]:
		var s: ResultScreen = _screen(kind)
		for i in 6:
			_layout(s)
		var labels: Array = _fitted(s, [])
		check(labels.size() >= 3, "%s: textos com ajuste (%d)" % [kind, labels.size()])
		for l in labels:
			var lb: Label = l
			check(lb.size.x > 20.0, "%s: '%s' recebeu largura (%.0f)" % [kind, lb.text, lb.size.x])
			check(LabelFit.fits(lb), "%s: '%s' inteiro (%d px, largura %.0f)" % [kind, lb.text, lb.get_theme_font_size("font_size"), lb.size.x])
			names.append(lb.text)
		if kind == "result":
			var second: Node = s.highlight.find_child("Second", true, false)
			check(second != null and (second as Label).text.begins_with(ResultHighlight.title_of({"kind": "destaque"})),
					"2o destaque numa linha propria")
		_free(s)
	check(Tr.t("part.rb_chrome") in names, "nome comprido da peca medido (%s)" % Tr.t("part.rb_chrome"))
	check(Tr.t("part.boxlight_bulb_rear") in names, "o nome mais comprido que pode quebrar (44 letras) medido")
	var f: Font = UiTheme.heading_font(true)
	check_eq(LabelFit.size_for("abc", f, 13, 10, 500.0), 13, "cabe: tamanho base")
	check(LabelFit.size_for("Para-choque traseiro cromado", f, 13, 10, 120.0) < 13, "nao cabe: fonte menor")


func test_continue_keeps_its_behaviour() -> void:
	var s := ResultScreen.new()
	s.quiet = true
	(Engine.get_main_loop() as SceneTree).root.add_child(s)
	s.show_result(ResultScreen.demo_result("result_lose"))
	var n: Array[int] = [0]
	s.continue_pressed.connect(func() -> void: n[0] += 1)
	s._on_continue()
	check_eq(n[0], 0, "1o aperto pula")
	s._process(0.5)
	s._on_continue()
	check_eq(n[0], 1, "depois continua")
	var buttons: Array = s.find_children("*", "Button", true, false)
	check_eq(buttons.size(), 1, "so o CONTINUAR (navegacao igual)")
	_free(s)


func test_ceremony_order_and_rows() -> void:
	var c := ResultCeremony.new(66520, 118, true, 8, 2)
	var evs: Array[String] = []
	while not c.done():
		for e in c.step(1.0 / 60.0):
			if e != "coin" and (evs.is_empty() or evs[evs.size() - 1] != e):
				evs.append(e)
	check_eq(evs, ["title", "stamp", "fame_done", "pay_done", "hanko", "damage", "highlight", "done"], "ordem")
	var c2 := ResultCeremony.new(1000, 10, false, 8, 0)
	c2.step(ResultCeremony.ROWS_AT + 0.01)
	check(c2.row(0) > 0.0 and c2.row(7) == 0.0, "linhas aparecem em sequencia")
	check_eq(c2.bars(), 0.0, "barras ainda vazias")
	c2.step(1.5)
	check(c2.bars() > 0.5, "barras enchendo")
	check(c2.end_at < 3.5, "curta (%.2f s)" % c2.end_at)


func test_result_camera_frames_the_truck_on_the_left() -> void:
	var b := Basis()
	var p: Array[Vector3] = RaceCinema.result_pose(Vector3.ZERO, b, -1.0, 0.0)
	var cam_pos: Vector3 = p[0]
	var look: Vector3 = p[1]
	check(cam_pos.dot(-b.z) > 10.0, "camera na frente do caminhao")
	var dir: Vector3 = (look - cam_pos).normalized()
	var right: Vector3 = dir.cross(Vector3.UP).normalized()
	var to_truck: Vector3 = (Vector3(0, 1.6, 0) + (-b.z) * 5.0 - cam_pos).normalized()
	check(to_truck.dot(right) < 0.0, "caminhao a esquerda do centro da tela (painel a direita)")


static func _has_japanese(text: String) -> bool:
	for ch in text:
		var c: int = ch.unicode_at(0)
		if (c >= 0x3040 and c <= 0x30ff) or (c >= 0x4e00 and c <= 0x9fff):
			return true
	return false
