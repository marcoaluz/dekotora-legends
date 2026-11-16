extends TestCase
## T-434: the screens with the economy switches on (no crash, the pieces appear) and off (nothing new appears):
## fuel chip and empty-tank dialog (market, Campaign), REPARO sheet with the free shop, result screen with the
## "recover the lost payment" hook buttons (stubs, disabled), main menu plates.

const IN_TREE := true
const T0: int = 1_800_000_000


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func _flags(names: Array) -> void:
	var f := EconomyFlags.new()
	for n in names:
		f.set(String(n), true)
	EconomyFlags.use_for_tests(f)
	TimeProvider.fake_now = T0
	TimeProvider.fake_ticks = 0
	ClockGuard.reset_session()


func _done() -> void:
	EconomyFlags.reset_cache()
	TimeProvider.reset_fakes()
	ClockGuard.reset_session()


func _empty_tank(gs: Node) -> void:
	for i in 6:
		EcoGame.before_race(gs, "freight")


func _free(n: Node) -> void:
	if n.get_parent() != null:
		n.get_parent().remove_child(n)
	n.free()


func test_switches_off_show_nothing_new() -> void:
	var gs: Node = _gs()
	gs.new_profile()
	var mp := MenuPlates.new()
	mp.build(gs)
	check(mp.fuel_label == null, "menu sem combustivel")
	mp.free()
	check(EcoUi.fuel_plate(gs) == null and EcoUi.level_plate(gs) == null, "sem placas novas")
	check(EcoUi.soon_button("ad", "eco.refuel_ad") == null, "sem botao de anuncio")
	var fm := FreightMarket.new()
	_root().add_child(fm)
	check(fm.find_child("Chip_fuel", true, false) == null, "mercado sem combustivel")
	_free(fm)


func test_market_empty_tank_offers_wait_or_free_quick_race() -> void:
	var gs: Node = _gs()
	_flags(["combustivel", "ganchos_anuncio", "ganchos_gemas"])
	gs.new_profile()
	_empty_tank(gs)
	var mp := MenuPlates.new()
	mp.build(gs)
	check(mp.fuel_label != null and mp.fuel_label.text.begins_with("0/6"), "menu: 0/6")
	mp.free()
	var fm := FreightMarket.new()
	_root().add_child(fm)
	check(fm.find_child("Chip_fuel", true, false) != null, "mercado mostra o combustivel")
	var quick: Array[bool] = [false]
	fm.quick_pressed.connect(func() -> void: quick[0] = true)
	var chosen: Array[bool] = [false]
	fm.contract_chosen.connect(func(_c: Dictionary) -> void: chosen[0] = true)
	var ok_c: Dictionary = {}
	for c in gs.contract_board():
		if gs.contract_block_reason(c) == "":
			ok_c = c
			break
	check(not ok_c.is_empty(), "um frete aceitavel")
	fm._accept(ok_c)
	check(not chosen[0], "tanque vazio: o frete nao comeca")
	var dlg: Node = fm.find_child("FuelNotice", true, false)
	check(dlg != null, "aviso de tanque vazio")
	if dlg != null:
		var txt: String = ""
		for l in dlg.find_children("*", "Label", true, false):
			txt += (l as Label).text + "|"
		check(txt.contains("1 h") or txt.contains("60 min"), "diz quando volta: " + txt)
		check(dlg.find_child("Soon_ad", true, false) != null and (dlg.find_child("Soon_ad", true, false) as Button).disabled,
			"anuncio aparece desligado (em breve)")
		check(dlg.find_child("Soon_gems", true, false) != null, "gemas em breve")
		(dlg.find_child("Quick", true, false) as Button).pressed.emit()
		check(quick[0], "corrida rapida gratis")
	_free(fm)
	_done()
	gs.new_profile()


func test_campaign_shows_fuel_and_blocks_empty_tank() -> void:
	var gs: Node = _gs()
	_flags(["combustivel", "curva_preco"])
	gs.new_profile()
	_empty_tank(gs)
	var b := CampaignBriefing.new()
	b.quiet = true
	b.build(gs)
	_root().add_child(b)
	check(b.find_child("Chip_fuel", true, false) != null, "Campanha mostra o combustivel")
	var raced: Array[bool] = [false]
	b.race_pressed.connect(func() -> void: raced[0] = true)
	b.press_race()
	check(not raced[0] and b.dialogue == null, "tanque vazio nao abre o dialogo nem a corrida")
	check(_root().find_child("FuelNotice", true, false) != null, "aviso de tanque vazio")
	var n: Node = _root().find_child("FuelNotice", true, false)
	if n != null:
		_free(n)
	_free(b)
	_done()
	gs.new_profile()


func test_repair_sheet_free_shop_and_level_chip() -> void:
	var gs: Node = _gs()
	_flags(["reparo_tempo", "estrelas", "combustivel", "ganchos_anuncio"])
	gs.new_profile()
	gs.profile["money"] = 0
	(gs.profile["owned"]["fb_basic"] as Dictionary)["broken"] = true
	var scene: Node = (load("res://scenes/garage/garage.tscn") as PackedScene).instantiate()
	_root().add_child(scene)
	scene._set_tab("repair")
	check(scene.find_child("Chip_level", true, false) != null, "nivel do caminhao na garagem")
	check(scene.find_child("Chip_fuel", true, false) != null, "combustivel na garagem")
	var box := VBoxContainer.new()
	scene.add_child(box)
	EcoRepairSheet.item(box, scene, "part", "fb_basic")
	var free_b: Button = box.find_child("RepairFree", true, false) as Button
	var pay_b: Button = box.find_child("RepairPay", true, false) as Button
	check(free_b != null and not free_b.disabled, "OFICINA GRATIS liberada sem dinheiro")
	check(pay_b != null and pay_b.disabled, "PAGAR AGORA sem dinheiro: desligado")
	free_b.pressed.emit()
	check(EcoGame.in_shop(gs, "fb_basic"), "foi para a oficina")
	var box2 := VBoxContainer.new()
	scene.add_child(box2)
	EcoRepairSheet.summary(box2, scene)
	check(box2.find_children("*", "EcoCountdown", true, false).size() == 1, "cronometro da peca na oficina")
	check(box2.find_child("Soon_ad", true, false) != null, "terminar agora com anuncio: em breve")
	_free(scene)
	_done()
	gs.new_profile()


func test_result_recover_hook_buttons() -> void:
	var gs: Node = _gs()
	_flags(["curva_preco", "ganchos_anuncio"])
	gs.new_profile()
	var t := TruckSim.new()
	t.systems["cargo"] = 60.0
	t.finish_position = 1
	var res: Dictionary = RaceRules.build_result(t, 1, 45000, 150.0, 240.0)
	EcoGame.settle(gs, res, EcoGame.race_ctx(gs, "freight", "kanto_2_viaduct", 45000))
	check(int(res["eco_lost_yen"]) > 0, "carga estragada custou dinheiro")
	var s := ResultScreen.new()
	s.quiet = true
	_root().add_child(s)
	s.show_result(res)
	var b: Button = s.find_child("Soon_ad", true, false) as Button
	check(b != null and b.disabled, "RECUPERAR com anuncio: em breve, desligado")
	check(b != null and b.text.contains(Tr.yen(int(res["eco_lost_yen"]))), "mostra quanto se perdeu")
	check(s.find_child("Soon_gems", true, false) == null, "gemas desligadas: sem botao")
	_free(s)
	_done()
	gs.new_profile()
