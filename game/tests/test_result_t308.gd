extends TestCase
## T-308 etapa 1 (B1+B2+B4): end-of-race ceremony. Grade S/A/B/C (letters, T-309) from the result only; highlights
## (first win, new record time, better grade, higher Destaque) written in the profile without fake records on old
## saves; the ceremony timeline (coins while the yen counts, fame, stamp, highlight, done) and skip; the screen:
## first press skips (numbers final), the next one continues; no Japanese script in the new UI; money/Fame paid are
## exactly the same as before (the ceremony is only visual).

const IN_TREE := true


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _win(extra: Dictionary = {}) -> Dictionary:
	var res: Dictionary = ResultScreen.demo_result("result")
	res.erase("highlights")
	res.merge(extra, true)
	return res


func test_grade_table() -> void:
	var perfect: Dictionary = _win({"cargo_loss": 0.0, "parts": [], "overtakes": 6, "time_left": 80.0})
	check_eq(RaceGrade.of(perfect), RaceGrade.S, "corrida perfeita = S")
	check_near(RaceGrade.score(perfect), 100.0, 0.01, "nota maxima 100")
	check_eq(RaceGrade.of(_win()), RaceGrade.A, "demo (2 batidas, 1 quebrada) = A")
	check_eq(RaceGrade.of(_win({"cargo_loss": 0.4, "time_left": 2.0, "overtakes": 0})), RaceGrade.C, "carga toda perdida, no limite = C")
	check_eq(RaceGrade.of(ResultScreen.demo_result("result_lose")), RaceGrade.C, "derrota = C")
	check_eq(RaceGrade.of(ResultScreen.demo_result("result_timeout")), RaceGrade.C, "tempo esgotado = C")
	check_eq("".join(RaceGrade.LETTER), "SABC", "letras das notas")
	var quick: Dictionary = _win({"deadline": 0.0, "time_left": 0.0})
	check(RaceGrade.score(quick) > 0.0, "corrida rapida (sem prazo) tambem tem nota")


func test_highlights_first_win_then_record_then_nothing() -> void:
	var p: Dictionary = {"routes_done": {}}
	var h1: Array = RaceHighlights.apply(p, _win({"time": 190.0}), "kanto_1_coast")
	check_eq(String(h1[0]["kind"]), "first_win", "1a vitoria no trecho")
	check(p.has("best_destaque"), "guarda o maior Destaque")
	(p["routes_done"]["kanto_1_coast"] as Dictionary).merge({"won": true, "best_time": 190.0, RaceRecord.LEN_KEY: RaceRecord.route_length("kanto_1_coast")})   # (apply_race_result; T-354: + comprimento)
	var h2: Array = RaceHighlights.apply(p, _win({"time": 185.0}), "kanto_1_coast")
	check_eq(h2.map(func(h: Dictionary) -> String: return String(h["kind"])), ["record_time"], "tempo melhor = recorde (nota igual)")
	check_near(float(h2[0]["old"]), 190.0, 0.001, "recorde antigo")
	var h3: Array = RaceHighlights.apply(p, _win({"time": 195.0}), "kanto_1_coast")
	check(h3.is_empty(), "tempo pior e nota igual: nada")
	var h4: Array = RaceHighlights.apply(p, _win({"time": 195.0, "cargo_loss": 0.0, "parts": [], "overtakes": 6, "time_left": 80.0}), "kanto_1_coast")
	check_eq(h4.map(func(h: Dictionary) -> String: return String(h["kind"])), ["grade"], "nota melhor (A -> S)")
	check_eq(RaceHighlights.best_grade(p, "kanto_1_coast"), RaceGrade.S, "melhor nota guardada")
	var h5: Array = RaceHighlights.apply(p, _win({"destaque": 99}), "kanto_1_coast")
	check(h5.any(func(h: Dictionary) -> bool: return String(h["kind"]) == "destaque"), "Destaque maior que o de sempre")


func test_old_save_gets_no_fake_record() -> void:
	# A profile from before T-308: route won with a time, no best_grade / best_destaque.
	var p: Dictionary = {"routes_done": {"kanto_1_coast": {"won": true, "best_time": 150.0, "best_position": 1}}}
	var h: Array = RaceHighlights.apply(p, _win({"time": 160.0}), "kanto_1_coast")
	check(h.is_empty(), "perfil antigo: so preenche as chaves novas, sem faixa")
	check_eq(int(p["routes_done"]["kanto_1_coast"]["best_grade"]), RaceGrade.A, "best_grade preenchida")
	check_eq(float(p["routes_done"]["kanto_1_coast"]["best_time"]), 150.0, "recorde antigo intacto")
	var lose: Array = RaceHighlights.apply(p, ResultScreen.demo_result("result_lose"), "kanto_1_coast")
	check(lose.is_empty(), "derrota nao gera faixa")


func test_apply_race_result_pays_the_same_and_fills_result() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	var money0: int = int(gs.money())
	var fame0: int = int(gs.fame())
	var res: Dictionary = _win()
	var t := TruckSim.new()
	gs.apply_race_result(res, "kanto_1_coast", t)
	check_eq(int(gs.money()), money0 + int(res["pay"]), "pagamento igual ao de antes (o do resultado)")
	check_eq(int(gs.fame()), fame0 + 118, "Fama igual a de antes")
	check_eq(int(res["grade"]), RaceGrade.A, "nota vai no resultado (o servidor manda ao cliente)")
	check_eq(String((res["highlights"] as Array)[0]["kind"]), "first_win", "faixa vai no resultado")
	check(bool(gs.profile["routes_done"]["kanto_1_coast"]["won"]), "trecho vencido")


func test_ceremony_timeline_and_skip() -> void:
	var c := ResultCeremony.new(66520, 118, true)
	var evs: Array[String] = []
	var coins: int = 0
	var steps: int = 0
	while not c.done() and steps < 1000:
		for e in c.step(1.0 / 60.0):
			if e == "coin":
				coins += 1
			elif not e in evs:
				evs.append(e)
		steps += 1
	check_eq(evs, ["title", "stamp", "fame_done", "pay_done", "hanko", "highlight", "done"], "ordem (T-310; T-328 carimbo depois do dinheiro): titulo, nota, fama, dinheiro, carimbo, faixa, fim")
	check(coins >= 14 and coins <= 20, "moedas enquanto o dinheiro sobe (%d)" % coins)
	check_eq(c.pay_shown(), 66520, "valor final do pagamento")
	check(c.end_at < 4.5, "cerimonia curta (%.2f s)" % c.end_at)
	var mid := ResultCeremony.new(66520, 118, false)
	mid.step(0.5)
	check_eq(mid.pay_shown(), 0, "o dinheiro ainda nao comecou")
	mid.step(0.9)
	check(mid.pay_shown() > 0 and mid.pay_shown() < 66520, "no meio o dinheiro esta subindo")
	check(mid.fame_shown() > 0 and mid.fame_shown() < 118, "a Fama tambem")
	mid.skip()
	check(mid.done(), "pular termina")
	check_eq(mid.pay_shown(), 66520, "pular mostra o valor final")
	check_eq(mid.stamp(), 1.0, "pular poe a placa no lugar")
	check(mid.step(0.1).is_empty(), "depois de pular nao toca nada")
	var lose := ResultCeremony.new(0, 0, false)
	check(lose.end_at < 2.5, "derrota: curta (%.2f s)" % lose.end_at)


func test_screen_first_press_skips_then_continues() -> void:
	var root: Window = (Engine.get_main_loop() as SceneTree).root
	var s := ResultScreen.new()
	root.add_child(s)
	s.quiet = true
	s.show_result(ResultScreen.demo_result("result"))
	var continued: Array[int] = [0]
	s.continue_pressed.connect(func() -> void: continued[0] += 1)
	s._process(0.8)
	var pay: int = int(ResultScreen.demo_result("result")["pay"])   # T-328: demo money follows RaceRules
	check(s._pay_label.text != Tr.yen(pay), "contando no inicio")
	s._on_continue()
	check_eq(continued[0], 0, "1o aperto pula, nao continua")
	check_eq(s._pay_label.text, Tr.yen(pay), "pagamento final na tela")
	check_eq(s._fame_label.text, "+118", "Fama final na tela")
	check_eq(s.plate.letter_text(), "A", "placa com a nota A")
	s._on_continue()
	check_eq(continued[0], 0, "o mesmo toque (logo depois) nao continua")
	s._process(0.5)
	s._on_continue()
	check_eq(continued[0], 1, "depois CONTINUAR funciona")
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_SPACE
	check(ResultScreen._is_press(key), "tecla pula")
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	check(ResultScreen._is_press(touch), "toque pula")
	var pad := InputEventJoypadButton.new()
	pad.pressed = true
	check(ResultScreen._is_press(pad), "botao do controle pula")
	root.remove_child(s)
	s.free()
	var bus: Node = root.get_node_or_null("AudioBus")      # nothing left playing at exit (leak warnings)
	if bus != null:
		for p in bus.get_children():
			if p is AudioStreamPlayer:
				(p as AudioStreamPlayer).stop()
				(p as AudioStreamPlayer).stream = null


func test_highlight_texts_and_font() -> void:
	check_eq(ResultHighlight.title_of({"kind": "record_time"}), "NOVO RECORDE", "titulo do recorde")
	check(ResultHighlight.detail_of({"kind": "record_time", "old": 191.12, "new": 184.37}).contains("antes 3:11,12"), "detalhe do recorde")
	check_eq(ResultHighlight.detail_of({"kind": "grade", "old": 1, "new": 0}), "A → S", "detalhe da nota")
	for k in ["result.grade", "result.hl_first_win", "result.hl_record_time", "result.hl_grade", "result.hl_destaque"]:
		check(not _has_japanese(Tr.t(k)), "sem escrita japonesa na interface (%s)" % k)
	for n in ["coin_tick", "record_sparkle"]:
		check(ResourceLoader.exists("res://assets/audio/sfx/ui/%s.wav" % n), "som %s" % n)


## T-309: kana / kanji ranges.
static func _has_japanese(text: String) -> bool:
	for ch in text:
		var c: int = ch.unicode_at(0)
		if (c >= 0x3040 and c <= 0x30ff) or (c >= 0x4e00 and c <= 0x9fff):
			return true
	return false
