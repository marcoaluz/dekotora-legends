extends TestCase
## T-500 in the real garage (switch `vagas_caminhao` on): EDIT THIS TRUCK on any slot (the chip at the top says which
## truck is being edited), SET AS MAIN only for the race, leaving the garage puts the principal back in editing, a paid
## box in use on another truck shows "EM USO NA VAGA N" with BUY ONE MORE (the cab stays), MECHANICS of the truck in editing.
## Run: godot --headless --path game -s res://tests/run_tests.gd -- --only=garage_fleet_t500

const IN_TREE := true


func _gs() -> Node:
	return Engine.get_main_loop().root.get_node("GameState")


func _sort(n: Node) -> void:
	if n is Container:
		(n as Container).notification(Container.NOTIFICATION_SORT_CHILDREN)
	for c in n.get_children():
		_sort(c)


func _prep() -> Node:
	ShopFlags.use_for_tests(ShopFlags.all_on())
	TimeProvider.fake_now = 1_800_000_000
	var gs: Node = _gs()
	gs.new_profile()
	gs.profile["money"] = 5_000_000
	gs.profile["fame"] = 900
	(Wallet.ensure(gs.profile)["items"] as Dictionary)["slot:truck:t91"] = "t91"
	FleetOps.ensure(gs)
	GarageFleet.picking = -1
	Dialogos.fechar_todos()
	return gs


func _open() -> Node:
	var scene: Node = (load("res://scenes/garage/garage.tscn") as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(scene)
	_sort(scene)
	return scene


func _close(scene: Variant) -> void:
	Dialogos.fechar_todos()
	if is_instance_valid(scene):
		(scene as Node).free()
	_gs().new_profile()
	ShopFlags.use_for_tests(null)
	TimeProvider.reset_fakes()
	GarageFleet.picking = -1


func _texts(n: Node) -> String:
	var out: PackedStringArray = []
	for l in n.find_children("*", "Label", true, false):
		out.append((l as Label).text)
	for b in n.find_children("*", "Button", true, false):
		out.append((b as Button).text)
	return " | ".join(out)


func _primary(scene: Node) -> Button:
	return scene._right.find_child("Primary", true, false) as Button


func test_edit_other_truck_from_slots_and_chip() -> void:
	var gs: Node = _prep()
	gs.fleet_do("fleet_add", "1:graneleira")
	var scene: Node = _open()
	scene.set_tab("model")
	scene._select(GarageFleet.sel_slot(1))
	var tag: Label = scene._ui["fleet_tag"]
	check(tag != null and tag.visible, "placa do caminhao em edicao")
	check(tag.text.contains(Tr.t("fleet.chip.main", [1])), "comeca editando a vaga 1, o principal")
	_primary(scene).pressed.emit()
	_sort(scene)
	check_eq(TruckFleet.edit_slot(gs.profile), 1, "EDITAR: a vaga 2 em edicao")
	check_eq(TruckFleet.main_slot(gs.profile), 0, "o principal nao mudou")
	check_eq(scene._tab, "parts", "foi para PECAS")
	check_eq(scene.stage.truck.body_kind, "graneleira", "no palco, o caminhao em edicao")
	check_eq(tag.text, "%s · %s" % [Tr.t("fleet.chip.editing"), Tr.t("fleet.chip.slot", [2])], "placa: EDITANDO · VAGA 2")
	check(scene._ui["chips"].find_child("Chip_editing", true, false) == null, "a barra de cima nao ganhou placa (cheia em 960x540)")
	check_eq(String(gs.truck_descriptor()["body"]), "base", "a corrida continua com o principal")
	scene.set_tab("model")
	_sort(scene)
	var c: Control = scene._cards.get(GarageFleet.sel_slot(1))
	check(c != null and bool(c.get_meta("fleet_edit", false)), "cartao da vaga 2 marcado em edicao")
	check(_texts(scene._left).contains(Tr.t("fleet.state.editing")), "com o texto EDITANDO")
	scene.free()
	check_eq(TruckFleet.edit_slot(gs.profile), 0, "saiu da garagem: a edicao volta ao principal")
	check_eq(String(gs.profile.get("body", "base")), "base", "campos de sempre = o principal")
	_close(scene)


func test_paid_box_in_use_shows_slot_and_buys_another() -> void:
	var gs: Node = _prep()
	check(gs.buy_body("pinkbox"), "o principal com o baú rosa")
	gs.fleet_do("fleet_add", "1:base")
	gs.fleet_do("fleet_edit", "1")
	var cab: String = String(gs.profile["cab"])
	var scene: Node = _open()
	scene.set_tab("model")
	scene._set_sub("body", false)
	_sort(scene)
	var card: Control = scene._cards.get("pinkbox")
	check(card != null and _texts(card).contains(Tr.t("fleet.used_in", ["1"])), "cartao do rosa: EM USO NA VAGA 1")
	scene._select("pinkbox")
	check(_texts(scene._right).contains(Tr.t("fleet.need_unit_body")), "a ficha explica: um baú pago por caminhao")
	var money: int = gs.money()
	var b: Button = null
	for n in scene._right.find_children("*", "Button", true, false):
		if (n as Button).text == Tr.t("fleet.buy_another"):
			b = n
	check(b != null and not b.disabled, "COMPRAR MAIS UM")
	if b != null:
		b.pressed.emit()
	check_eq(String(gs.profile.get("body", "")), "pinkbox", "o caminhao em edicao levou o 2o rosa")
	check_eq(String(gs.profile["cab"]), cab, "a cabine ficou")
	check(gs.money() < money, "pagou")
	check_eq(TruckUnits.owned(gs.profile, TruckUnits.BODY, "pinkbox"), 2, "2 rosas")
	_close(scene)


func test_mechanics_tab_is_the_truck_in_editing() -> void:
	var eco: EconomyFlags = EconomyFlags.current().duplicate() as EconomyFlags
	eco.progressao_desempenho = false                 # T-600: MECANICA (motor por item) so existe sem a Oficina com niveis;
	EconomyFlags.use_for_tests(eco)                   # os niveis por caminhao: test_perf_profile_t600
	var gs: Node = _prep()
	check(gs.buy_mech("eng_v8") and gs.install_mech("eng_v8"), "V8 no principal")
	gs.fleet_do("fleet_add", "1:leve")
	gs.fleet_do("fleet_edit", "1")
	var scene: Node = _open()
	scene.set_tab("mech")
	_sort(scene)
	var c: Control = scene._cards.get("eng_i6_std")
	check(c != null and int(c.get_meta("state", -1)) == GarageCards.State.INSTALLED, "o 2o caminhao com o motor de fabrica")
	var v8: Control = scene._cards.get("eng_v8")
	check(v8 != null and int(v8.get_meta("state", -1)) == GarageCards.State.OWNED, "o V8 e seu, mas esta no outro")
	check_eq(String(gs.truck_descriptor()["engine"]), "eng_v8", "a corrida usa o V8 do principal")
	_close(scene)
	EconomyFlags.use_for_tests(null)
