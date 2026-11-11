extends TestCase
## T-328 etapa 0 (audit of the result screen and the Diary, no economy change):
##  - the Financeiro lines ADD UP to the payment of RaceRules.build_result (the T-310 card had no Fame bonus line);
##  - race_clock rounds to hundredths first (no "2:60,00");
##  - best times: m:ss,cc everywhere, impossible debug times (`--start=` near the finish: 0:07-0:12) ignored when read,
##    replaced by a real one, never written; a lost race leaves no best_time and the Fretes row does not crash.

const IN_TREE := true


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


## A real result: TruckSim with cargo damage, style points and a combo bonus like StyleCombo.apply_result.
func _real_result(pos: int, freight: int, cargo_sys: float, penalty: float, style_pts: int, overtakes: int, combo: int) -> Dictionary:
	var t := TruckSim.new()
	t.systems["cargo"] = cargo_sys
	t.cargo_penalty = penalty
	t.style_points = style_pts
	t.overtakes = overtakes
	t.finish_position = pos
	var res: Dictionary = RaceRules.build_result(t, pos, freight, 150.0 + float(pos), 240.0)
	if combo > 0 and String(res["outcome"]) == "win":
		res["style_best"] = combo
		res["style_bonus"] = mini(combo * 120, 6000)
		res["pay"] = int(res["pay"]) + int(res["style_bonus"])
	return res


func test_payment_lines_add_up_to_the_payment() -> void:
	var n: int = 0
	for pos in [1, 2, 3, 4]:
		for freight in [0, 18000, 25000, 48000, 77777]:
			for cargo in [100.0, 91.3, 64.0]:
				for pen in [0.0, 0.013, 0.071]:
					for combo in [0, 7, 80]:
						var res: Dictionary = _real_result(pos, freight, cargo, pen, 37, 3, combo)
						var lines: Array = ResultText.pay_breakdown(res)
						if String(res["outcome"]) == "win":
							check_eq(ResultText.breakdown_total(lines), int(res["pay"]), "soma = pagamento (%d %d %.1f)" % [pos, freight, cargo])
							var cargo_line: int = -int((lines[1] as Array)[1])
							check(absi(cargo_line - int(res["cargo_loss_yen"])) <= 1, "perda de carga = a do resultado (+-1 de arredondamento)")
							if int(res["fame"]) > 0:
								check(_has_key(lines, "result.fame_bonus"), "linha do bonus de Fama")
						else:
							check_eq(int(res["pay"]), 0, "derrota nao paga")
						n += 1
	check(n > 100, "casos testados")


func _has_key(lines: Array, key: String) -> bool:
	for l in lines:
		if String((l as Array)[0]) == key:
			return true
	return false


func test_financeiro_on_screen_shows_every_line() -> void:
	var res: Dictionary = _real_result(1, 48000, 90.0, 0.02, 60, 4, 12)
	var s := ResultScreen.new()
	s.quiet = true
	_root().add_child(s)
	s.show_result(res)
	s.skip()
	s._process(0.0)
	var texts: PackedStringArray = _texts(s, PackedStringArray())
	for l in ResultText.pay_breakdown(res):
		check(texts.has(Tr.t(String(l[0]), l[2] as Array)), "rotulo %s na tela" % String(l[0]))
		var yen: int = int(l[1])
		if String(l[0]) != "result.freight" and yen != 0:
			check(texts.has(("+" if yen > 0 else "-") + Tr.yen(absi(yen))), "valor %d na tela" % yen)
	check(texts.has(Tr.yen(int(res["pay"]))), "pagamento recebido")
	s.get_parent().remove_child(s)
	s.free()


func _texts(n: Node, out: PackedStringArray) -> PackedStringArray:
	if n is Label:
		out.append((n as Label).text)
	for c in n.get_children():
		_texts(c, out)
	return out


func test_race_clock_rounds_first() -> void:
	check_eq(ResultText.race_clock(179.996), "3:00,00", "sem 2:60,00")
	check_eq(ResultText.race_clock(184.37), "3:04,37", "tempo normal")
	check_eq(ResultText.race_clock(59.994), "0:59,99", "abaixo de 1 min")
	check_eq(ResultText.race_clock(0.0), "0:00,00", "zero")


func test_records_ignore_impossible_debug_times() -> void:
	var coast: String = "kanto_1_coast"
	check(RaceRecord.min_time(coast) > 30.0, "tempo minimo do trecho (%.1f s)" % RaceRecord.min_time(coast))
	check(not RaceRecord.plausible(coast, 11.47), "0:11 e impossivel")
	check(RaceRecord.plausible(coast, 131.0), "2:11 vale")
	check_eq(RaceRecord.best_time({"best_position": 2}, coast), -1.0, "derrota nao tem tempo")
	check_eq(RaceRecord.shown({"best_time": 11.47, "won": true}, coast, "-"), "-", "debug nao aparece")
	check_eq(RaceRecord.shown({"best_time": 131.25, "won": true, RaceRecord.LEN_KEY: RaceRecord.route_length(coast)}, coast, "-"), "2:11,25", "m:ss,cc no diario")   # T-354: + comprimento


func test_diary_and_apply_race_result_use_real_records() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	var coast: String = "kanto_1_coast"
	gs.profile["routes_done"][coast] = {"best_position": 1.0, "best_time": 11.4666, "won": true}   # perfil real do Marco
	var row: Array = _diary_row(gs, coast)
	check_eq(String(row[1]), Tr.t("diary.none"), "diario sem o tempo impossivel")
	var t := TruckSim.new()
	t.finish_position = 1
	var res: Dictionary = RaceRules.build_result(t, 1, 20000, 141.234, 240.0)
	gs.apply_race_result(res, coast, t)
	check_near(float(gs.profile["routes_done"][coast]["best_time"]), 141.234, 0.001, "tempo real substitui o impossivel")
	check_eq(String(_diary_row(gs, coast)[1]), "2:21,23", "diario com centesimos (antes arredondava para 2:21)")
	var dbg: Dictionary = RaceRules.build_result(t, 1, 20000, 120.0, 240.0)
	dbg["debug_start"] = true
	gs.apply_race_result(dbg, coast, t)
	check_near(float(gs.profile["routes_done"][coast]["best_time"]), 141.234, 0.001, "corrida com --start= nao vira recorde")
	var fast := RaceRules.build_result(t, 1, 20000, 9.0, 240.0)
	gs.apply_race_result(fast, coast, t)
	check_near(float(gs.profile["routes_done"][coast]["best_time"]), 141.234, 0.001, "tempo impossivel nunca e gravado")
	var lose_t := TruckSim.new()
	lose_t.finish_position = 2
	gs.apply_race_result(RaceRules.build_result(lose_t, 2, 20000, 150.0, 240.0), "kanto_2_viaduct", lose_t)
	check(not (gs.profile["routes_done"]["kanto_2_viaduct"] as Dictionary).has("best_time"), "derrota nao grava tempo")
	check_eq(String(_diary_row(gs, "kanto_2_viaduct")[1]), Tr.t("diary.none"), "diario: derrota = sem tempo")
	gs.new_profile()


func test_highlight_never_compares_with_a_debug_time() -> void:
	var p: Dictionary = {"routes_done": {"kanto_1_coast": {"won": true, "best_time": 11.47, "best_position": 1}}}
	var hl: Array = RaceHighlights.apply(p, {"outcome": "win", "position": 1, "time": 150.0, "destaque": 0}, "kanto_1_coast")
	for h in hl:
		check(String((h as Dictionary)["kind"]) != "record_time", "sem NOVO RECORDE falso contra 0:11")


func test_freight_row_with_a_lost_race_does_not_crash() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	gs.profile["fame"] = 0
	for r in FreightMarket.all_routes():                # trechos bloqueados aparecem na lista (_row)
		if not gs.route_unlocked(r):
			gs.profile["routes_done"][String(r.id)] = {"best_position": 3}
	var fm := FreightMarket.new()
	_root().add_child(fm)
	check(fm.get_child_count() > 0, "mercado montado com recorde sem tempo")
	_root().remove_child(fm)
	fm.free()
	gs.new_profile()


func _diary_row(gs: Node, route_id: String) -> Array:
	var routes: Array = FreightMarket.all_routes()
	var rows: Array = DrivingDiary.rows(gs)
	for i in routes.size():
		if String((routes[i] as RouteDef).id) == route_id:
			return rows[i]
	return []
