extends TestCase
## T-493 in the real garage: MODELO > VAGAS only with `vagas_caminhao`; the 3 slot states (blocked with tarp/chains and
## the gem price or the VIP seal -> free, empty platform -> the truck); tapping a truck shows it on the platform with SET
## AS MAIN; CHOOSE TRUCK puts a model on a free slot; after the VIP ended the garage asks which truck stays locked.
## Run: godot --headless --path game -s res://tests/run_tests.gd -- --only=garage_fleet_t493

const IN_TREE := true


func _gs() -> Node:
	return Engine.get_main_loop().root.get_node("GameState")


func _sort(n: Node) -> void:
	if n is Container:
		(n as Container).notification(Container.NOTIFICATION_SORT_CHILDREN)
	for c in n.get_children():
		_sort(c)


func _flags(on: bool) -> void:
	ShopFlags.use_for_tests(ShopFlags.all_on() if on else ShopFlags.new())
	TimeProvider.fake_now = 1_800_000_000


func _open(slots_bought: int = 0) -> Node:
	var gs: Node = _gs()
	gs.new_profile()
	gs.profile["money"] = 3000000
	gs.profile["fame"] = 900
	for n in slots_bought:
		(Wallet.ensure(gs.profile)["items"] as Dictionary)["slot:truck:t%d" % (90 + n)] = "t%d" % (90 + n)
	GarageFleet.picking = -1
	Dialogos.fechar_todos()
	var scene: Node = (load("res://scenes/garage/garage.tscn") as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(scene)
	_sort(scene)
	return scene


func _close(scene: Node) -> void:
	Dialogos.fechar_todos()
	scene.free()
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


func test_switch_off_garage_as_today() -> void:
	_flags(false)
	var scene: Node = _open()
	scene.set_tab("model")
	_sort(scene)
	check_eq(scene._sub, "body", "MODELO abre em Carroceria, como hoje")
	check(scene._ui["subs"].find_child("Sub_slots", true, false) == null, "sem a subcategoria VAGAS")
	check_eq(scene._ui["subs"].get_child_count(), 3, "Carroceria, Cabine, Salvos")
	check(not _gs().profile.has(TruckFleet.KEY), "perfil sem frota")
	check(not (scene._ui["fleet_tag"] as Label).visible, "T-500: sem a placa EDITANDO")
	_close(scene)


func test_slots_view_shows_the_three_states() -> void:
	_flags(true)
	var scene: Node = _open(1)
	var gs: Node = _gs()
	gs.fleet_do("fleet_add", "1:graneleira")
	scene.set_tab("model")
	_sort(scene)
	check_eq(scene._sub, "slots", "com o interruptor, MODELO abre nas VAGAS")
	var grid: Node = scene._left.find_child("FleetSlots", true, false)
	check(grid != null and grid.get_child_count() == 4, "4 vagas (1 gratis, 2 de gema, 1 do VIP)")
	var want: Array = [TruckFleet.OCCUPIED, TruckFleet.OCCUPIED, TruckFleet.BLOCKED, TruckFleet.BLOCKED]
	for i in 4:
		var c: Control = scene._cards.get(GarageFleet.sel_slot(i))
		check(c != null and String(c.get_meta("fleet_state", "")) == String(want[i]), "estado da vaga %d" % (i + 1))
	check(_texts(grid).contains(Tr.t("fleet.state.gems", [Tr.num(1500)])), "vaga de gema com o preco")
	check(_texts(grid).contains(Tr.t("fleet.state.vip")), "vaga do VIP com o selo")
	check(_texts(grid).contains(Tr.t("fleet.state.main")), "o principal marcado")
	scene._select(GarageFleet.sel_slot(2))
	var ub: Button = _primary(scene)
	check(ub != null and ub.text == Tr.t("fleet.sheet.unlock") and ub.disabled, "DESTRAVAR sem gemas fica apagado")
	check(_texts(scene._right).contains(Tr.t("shop.reason.no_gems")), "diz por que (sem gemas)")
	check(scene.stage.fleet_view.is_empty(), "vaga sem caminhao: o palco mostra o principal")
	_close(scene)


func test_tap_truck_shows_it_and_set_as_main() -> void:
	_flags(true)
	var scene: Node = _open(1)
	var gs: Node = _gs()
	gs.fleet_do("fleet_add", "1:graneleira")
	scene.set_tab("model")
	scene._select(GarageFleet.sel_slot(1))
	_sort(scene)
	check_eq(String(scene.stage.fleet_view.get("body", "")), "graneleira", "tocar na vaga leva ao caminhao dela")
	check_eq(scene.stage.truck.body_kind, "graneleira", "o palco montou a graneleira")
	var b: Button = scene._right.find_child("SetMain", true, false) as Button
	check(b != null and b.text == Tr.t("fleet.sheet.set_main"), "botao Definir como principal")
	check(scene._right.find_child("RemoveTruck", true, false) != null, "e Tirar da vaga")
	check_eq(_primary(scene).text, Tr.t("fleet.sheet.edit"), "T-500: a acao principal e EDITAR (qualquer caminhao)")
	b.pressed.emit()
	check_eq(String(gs.truck_descriptor().get("body", "")), "graneleira", "virou o principal (o das corridas)")
	check_eq(String(gs.profile.get("body", "base")), "base", "T-500: so a corrida mudou; a edicao continua na vaga 1")
	check_eq(scene.stage.truck.body_kind, "graneleira", "continua na plataforma")
	check(scene._right.find_child("SetMain", true, false) == null, "no principal nao ha Definir como principal")
	var eb: Button = _primary(scene)
	check(eb != null and eb.text == Tr.t("fleet.sheet.edit"), "EDITAR ESTE CAMINHAO")
	eb.pressed.emit()
	check_eq(String(gs.profile.get("body", "")), "graneleira", "agora a garagem mexe na graneleira")
	check_eq(scene._tab, "parts", "foi para PECAS")
	check(scene.stage.fleet_view.is_empty(), "fora das vagas o palco mostra o caminhao em edicao")
	_close(scene)


func test_choose_truck_for_free_slot() -> void:
	_flags(true)
	var scene: Node = _open(1)
	var gs: Node = _gs()
	scene.set_tab("model")
	scene._select(GarageFleet.sel_slot(1))
	var pb: Button = _primary(scene)
	check(pb != null and pb.text == Tr.t("fleet.sheet.pick"), "vaga livre: ESCOLHER CAMINHAO")
	pb.pressed.emit()
	check_eq(GarageFleet.picking, 1, "escolhendo o caminhao da vaga 2")
	check(scene._left.find_child("FleetModels", true, false) != null, "lista de modelos")
	scene._select(GarageFleetPick.sel_body("base"))
	check(not _primary(scene).disabled, "T-500: baú gratis entra mesmo que outro caminhao tenha um")
	scene._select(GarageFleetPick.sel_body("alubox"))
	check_eq(_primary(scene).text, Tr.t("fleet.pick.buy_put"), "modelo novo: COMPRAR E POR NA VAGA")
	check_eq(String(scene.stage.fleet_view.get("body", "")), "alubox", "a plataforma mostra o modelo de fabrica")
	scene._select(GarageFleetPick.sel_body("leve"))
	var put: Button = _primary(scene)
	check(put.text == Tr.t("fleet.pick.put") and not put.disabled, "modelo que ja e seu: POR NA VAGA")
	put.pressed.emit()
	check_eq(GarageFleet.picking, -1, "voltou as vagas")
	check_eq(String(TruckFleet.truck_at(gs.profile, 1).get("body", "")), "leve", "o leve esta na vaga 2")
	check_eq(String(gs.profile.get("body", "base")), "base", "o principal nao mudou")
	_close(scene)


func test_vip_ended_asks_which_truck_stays_locked() -> void:
	_flags(true)
	var gs: Node = _gs()
	gs.new_profile()
	(Wallet.ensure(gs.profile)["items"] as Dictionary)["slot:truck:t91"] = "t91"
	(Wallet.ensure(gs.profile)["items"] as Dictionary)["slot:truck:t92"] = "t92"
	Wallet.set_entitlement(gs.profile, VipDef.ENTITLEMENT, "active", TimeProvider.now() + 100)
	for a in ["1:leve", "2:longo", "3:graneleira"]:
		check_eq(gs.fleet_do("fleet_add", a), "", "caminhao " + a)
	Wallet.set_entitlement(gs.profile, VipDef.ENTITLEMENT, "expired")
	Dialogos.fechar_todos()
	GarageFleet.picking = -1
	var scene: Node = (load("res://scenes/garage/garage.tscn") as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(scene)
	scene.set_tab("model")
	scene._refresh()
	var d: DialogoDekotora = Dialogos.atual()
	check(d != null and d.name == "FleetLockChoice", "a garagem pergunta qual caminhao fica trancado")
	check_eq(TruckFleet.trucks(gs.profile).size(), 4, "nenhum caminhao some")
	var locked: Array = TruckFleet.data(gs.profile)["locked"]
	check_eq(locked.size(), 1, "um trancado por padrao")
	if d != null:
		var other: int = 1 if not locked.has(1) else 2
		var who: String = String(TruckFleet.truck_at(gs.profile, other)["body"])
		check(d.buttons.has(str(other)), "opcao de trancar outro")
		(d.buttons[str(other)] as Button).pressed.emit()
		check_eq(String(TruckFleet.truck_at(gs.profile, int(TruckFleet.data(gs.profile)["locked"][0]))["body"]), who, "trancou o escolhido")
		check(not bool(TruckFleet.data(gs.profile)["pending"]), "escolha feita")
	var c: Control = scene._cards.get(GarageFleet.sel_slot(3))
	check(c != null and String(c.get_meta("fleet_state", "")) == TruckFleet.LOCKED_TRUCK, "trancado aparece na vaga do VIP")
	_close(scene)
