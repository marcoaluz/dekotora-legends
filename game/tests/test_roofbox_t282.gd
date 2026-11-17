extends TestCase
## T-282 (pedido do Marco): "segunda parte do teto" com bau ou cilindro, POR CIMA ou POR BAIXO do deque, vista antes de
## comprar (previa) e com miniatura no cartao.

const IN_TREE := true
const IDS: Array[String] = ["roofbox_chrome", "roofbox_led", "roofcyl_chrome", "roofcyl_twin_led"]
const STEMS: Array[String] = ["base_chata", "base_jac", "base_curta", "base_americana", "base_flat_wide", "base_flat_quad", "canter"]


func _gs() -> Node:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.new_profile()
	gs.profile["money"] = 5000000
	gs.profile["fame"] = 900
	return gs


static func _body_cab(stem: String) -> Array[String]:
	if stem == "canter":
		return ["canter", "canter"]
	return [stem.get_slice("_", 0), stem.substr(stem.find("_") + 1)]


func _truck(stem: String, ids: Array[String], styles: Dictionary = {}) -> TruckNode:
	var bc: Array[String] = _body_cab(stem)
	var t := TruckNode.new()
	t.body_kind = bc[0]
	t.cab_kind = bc[1]
	Engine.get_main_loop().root.add_child(t)
	var defs: Array[PartDef] = []
	for id in ids:
		defs.append(TruckConfig.part_def(id))
	t.apply_loadout(defs, styles)
	return t


func _node(t: TruckNode, acc: String) -> Node3D:
	for n in t.model.find_children("acc_%s*" % acc, "Node3D", true, false):
		if not n.is_queued_for_deletion():
			return n as Node3D
	return null


func test_data_slot_thumbs_and_garage() -> void:
	var c := AccessoryCatalog.get_instance()
	for id in IDS:
		var d: PartDef = TruckConfig.part_def(id)
		check(d != null and String(d.slot) == RoofBox.SLOT, "%s no lugar Segunda parte do teto" % id)
		check(RoofBox.is_roofbox(c.entry(id)), "%s marcada como peca do teto no catalogo" % id)
		check(ResourceLoader.exists("res://assets/ui/thumbs/parts/%s.png" % id), "%s tem miniatura" % id)
		check(Tr.t("part." + id) != "part." + id, "%s tem nome em pt-BR" % id)
		check(d.price > 0 and d.weight_kg > 0.0, "%s tem preco e peso" % id)
	check(RoofBox.SLOT in ProfileBuilds.CAB_SLOTS, "vai com a cabine")
	check_eq(GarageDecoNav.area_of(RoofBox.SLOT), "roof", "garagem: TETO")
	check(Tr.t("slot.roof_box") != "slot.roof_box", "nome do lugar")


func test_alone_on_the_roof_of_every_cab() -> void:
	var c := AccessoryCatalog.get_instance()
	for stem in STEMS:
		var data: Dictionary = TruckSockets.for_model("dekotora_truck_" + stem + ".glb")
		var m: Node3D = PartFit.load_model(TruckNode.MODEL_DIR + "dekotora_truck_" + stem + ".glb", String(data["body"]), String(data["cab"]))
		for id in IDS:
			var p: Array[String] = PartFit.check_part(m, data, c, id)
			check(p.is_empty(), "%s em %s: %s" % [id, stem, "; ".join(p)])
		m.free()


func test_top_and_under_the_deck() -> void:
	for stem in STEMS:
		var t: TruckNode = _truck(stem, ["deck_led_box", "roofbox_chrome"])
		var deck: Node3D = _node(t, "deck_led_box")
		var box: Node3D = _node(t, "roofbox_chrome")
		check(deck != null and box != null, "%s: deque e bau montados" % stem)
		if deck != null and box != null:
			check(deck.is_ancestor_of(box), "%s POR CIMA: o bau em cima do deque" % stem)
			check(PartFit.aabb_in(box, t).position.y > PartFit.aabb_in(deck, t).position.y + 0.3, "%s: bau acima" % stem)
		t.free()
		t = _truck(stem, ["deck_led_box", "roofbox_chrome"], {"roofbox_chrome": {"pos": "under"}})
		deck = _node(t, "deck_led_box")
		box = _node(t, "roofbox_chrome")
		if deck != null and box != null:
			check(box.is_ancestor_of(deck), "%s POR BAIXO: o deque em cima do bau" % stem)
			var data: Dictionary = TruckSockets.for_model(TruckNode.model_path(t.body_kind, t.cab_kind))
			var top: float = PartFit.aabb_in(deck, t).end.y
			check(top <= float(TruckSockets.socket(data, "andon")["stack_max_y"]) + 0.05, "%s: pilha abaixo do limite (%.2f)" % [stem, top])
		else:
			check(false, "%s: POR BAIXO montou" % stem)
		t.free()


func test_deck_without_top_takes_it_under_and_rules() -> void:
	var data: Dictionary = TruckSockets.for_model("dekotora_truck_base_chata.glb")
	# T-450: a capa de 3 luzes passou a levar a peca POR CIMA (em pes, RoofPerch); o torii do Daichi continua sem aceitar
	var a: Dictionary = RoofBox.arrange(data, "deck_torii_daichi", "roofcyl_chrome", RoofBox.POS_TOP)
	check_eq(String(a.get("pos", "")), RoofBox.POS_UNDER, "deque que nao aceita nada em cima: a peca vai por baixo")
	check_eq(String(RoofBox.arrange(data, "", "roofbox_led", RoofBox.POS_UNDER)["lower"]), "roofbox_led", "sem deque: no teto")
	var gs: Node = _gs()
	gs.profile["cab"] = "chata"
	for id in ["deck_pods_round", "deck_led_box", "roofbox_led"]:
		check(gs.buy(gs.part(id)), "compra " + id)
	gs.install("deck_pods_round")
	check(gs.install_top("deck_led_box"), "2o nivel do deque")
	check(gs.install("roofbox_led"), "instala a segunda parte do teto")
	check_eq(gs.top_id(), "", "o 2o nivel do deque saiu (um so)")
	check(gs.install_top("deck_led_box"), "e o 2o nivel volta")
	check_eq(gs.installed_id(RoofBox.SLOT), "", "tirando a peca do teto (continua comprada)")
	check(gs.owns("roofbox_led"), "comprada")
	gs.install("roofbox_led")
	check(gs.set_part_pos("roofbox_led", "under") and RoofBox.pos_of(gs.part_style("roofbox_led")) == "under", "POR BAIXO salvo")
	check(gs.apply_action("set_part_pos", "roofbox_led:top") and RoofBox.pos_of(gs.part_style("roofbox_led")) == "top", "acao de rede")
	check(not gs.apply_action("set_part_pos", "deck_led_box:under"), "so peca do teto")
	check(not gs.set_part_pos("roofcyl_chrome", "under"), "so peca comprada")
	gs.new_profile()


func test_preview_before_buying_shows_the_position() -> void:
	var gs: Node = _gs()
	gs.profile["cab"] = "jac"
	check(gs.buy(gs.part("deck_led_box")) and gs.install("deck_led_box"), "deque")
	var money: int = gs.money()
	var pv := GaragePreview.new()
	pv.set_part("roofcyl_twin_led")
	pv.pos_override = RoofBox.POS_UNDER
	check_eq(RoofBox.pos_of(pv.styles(gs).get("roofcyl_twin_led", {})), "under", "previa POR BAIXO sem comprar")
	var t := TruckNode.new()
	t.body_kind = "base"
	t.cab_kind = "jac"
	Engine.get_main_loop().root.add_child(t)
	t.apply_loadout(pv.loadout(gs), pv.styles(gs))
	var deck: Node3D = _node(t, "deck_led_box")
	var cyl: Node3D = _node(t, "roofcyl_twin_led")
	check(deck != null and cyl != null and cyl.is_ancestor_of(deck), "o caminhao da previa mostra o deque em cima dos cilindros")
	check_eq(gs.money(), money, "previa nao gasta")
	check(not gs.owns("roofcyl_twin_led"), "nem compra")
	pv.set_part("roofbox_chrome")
	check_eq(pv.pos_override, "", "outra peca: volta POR CIMA")
	t.free()
	gs.new_profile()


func test_garage_sheet_has_the_position_buttons() -> void:
	var gs: Node = _gs()
	gs.profile["cab"] = "chata"
	gs.buy(gs.part("deck_led_box"))
	gs.install("deck_led_box")
	var scene: Node = (load("res://scenes/garage/garage.tscn") as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(scene)
	scene._set_tab("parts")
	scene._slot = RoofBox.SLOT
	scene._refresh()
	scene.preview_part("roofbox_chrome")
	var row: Node = scene._right.find_child("RoofPos", true, false)
	check(row != null, "ficha com POR CIMA / POR BAIXO antes de comprar")
	GarageRoofBox.pick(scene, "roofbox_chrome", RoofBox.POS_UNDER)
	check_eq(scene.preview.pos_override, "under", "POR BAIXO em previa")
	var t: TruckNode = scene.stage.truck
	var deck: Node3D = _node(t, "deck_led_box")
	var box: Node3D = _node(t, "roofbox_chrome")
	check(deck != null and box != null and box.is_ancestor_of(deck), "o palco mostra o deque em cima do bau (previa)")
	check(not gs.owns("roofbox_chrome"), "sem comprar")
	scene.buy_install()
	check(gs.owns("roofbox_chrome") and gs.installed_id(RoofBox.SLOT) == "roofbox_chrome", "comprou e instalou")
	check_eq(RoofBox.pos_of(gs.part_style("roofbox_chrome")), "under", "com a posicao que viu na previa")
	scene.queue_free()
	gs.new_profile()
