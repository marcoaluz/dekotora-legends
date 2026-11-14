extends TestCase
## T-283 (T-272 etapa 8; decisao do Marco 2026-11-04, ★ D1–D4): cargas abertas. Cacamba tapada/aberta (lona preta, so
## visual), murais e pinturas da traseira na cacamba, tampas da graneleira e da Lona verde com imagem/cor independentes
## (mural de fabrica da graneleira = peca gratis removivel) e os contornos de LED do bau nas cargas abertas.

const IN_TREE := true
const CABS: Array[String] = ["chata", "jac", "curta", "americana", "flat_wide", "flat_quad"]
const LEDS: Array[String] = ["boxlight_dash_r", "boxlight_dash_l", "boxlight_neon_rear"]


func _gs() -> Node:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.new_profile()
	gs.profile["money"] = 5000000
	gs.profile["fame"] = 900
	return gs


func _truck(body: String, cab: String, ids: Array[String], styles: Dictionary = {}) -> TruckNode:
	var t := TruckNode.new()
	t.body_kind = body
	t.cab_kind = cab
	Engine.get_main_loop().root.add_child(t)
	var defs: Array[PartDef] = []
	for id in ids:
		defs.append(TruckConfig.part_def(id))
	t.apply_loadout(defs, styles)
	return t


func _node(t: TruckNode, id: String) -> Node3D:
	for n in t.model.find_children("acc_%s*" % id, "Node3D", true, false):
		if not n.is_queued_for_deletion():
			return n as Node3D
	return null


func test_sockets_measured_on_every_open_truck() -> void:
	for cab in CABS:
		var dump: Dictionary = DeckStack.truck_data("dump", cab)
		for k in ["mural_r", "mural_l", "rear_paint"]:
			var r: Dictionary = TruckSockets.socket(dump, k).get("rect", {})
			check(not r.is_empty() and float(r["h"]) > 0.8, "cacamba/%s: %s medido (%s)" % [cab, k, str(r.get("h", 0))])
		check(TruckSockets.socket(dump, "dump_cover").has("bed"), "cacamba/%s: caixa da lona" % cab)
		for body in ["graneleira", "tarp"]:
			var d: Dictionary = DeckStack.truck_data(body, cab)
			for k in ["gate_r", "gate_l", "gate_rear"]:
				check(not TruckSockets.socket(d, k).get("rect", {}).is_empty(), "%s/%s: tampa %s medida" % [body, cab, k])
			check(not TruckSockets.socket(d, "mural_r").has("rect"), "%s/%s: sem mural de bau (a imagem vai nas tampas)" % [body, cab])
		for body in ["dump", "graneleira", "tarp"]:
			var d2: Dictionary = DeckStack.truck_data(body, cab)
			for k in ["box_light_r", "box_light_l", "box_light_rear"]:
				check((TruckSockets.socket(d2, k).get("strips", []) as Array).size() == 2, "%s/%s: contorno %s" % [body, cab, k])
		check(TruckSockets.socket(DeckStack.truck_data("tanker", cab), "gate_r").is_empty(), "tanque continua sem tampas")


func test_rules_on_open_bodies() -> void:
	var mural: PartDef = TruckConfig.part_def("mural_ryu_kumo")
	var rear: PartDef = TruckConfig.part_def("rearpaint_hoo")
	check_eq(PartRules.reason_key(mural, "dump", "chata"), "", "mural cabe na cacamba (D2)")
	check_eq(PartRules.reason_key(rear, "dump", "jac"), "", "pintura da traseira cabe na cacamba")
	# T-398: na graneleira/Lona verde o mural agora vai NA LONA (antes: "a imagem vai nas tampas"; as tampas continuam)
	check_eq(PartRules.reason_key(mural, "graneleira", "chata"), "", "graneleira: o mural vai na lona (T-398)")
	check_eq(PartRules.reason_key(TruckConfig.part_def("rocket_round"), "dump", "chata"), "reason.unfit_box", "foguete continua so no bau")
	for id in LEDS:
		for body in ["dump", "graneleira", "tarp"]:
			check_eq(PartRules.reason_key(TruckConfig.part_def(id), body, "curta"), "", "%s cabe em %s (D4)" % [id, body])
	check_eq(PartRules.reason_key(TruckConfig.part_def("dump_tarp_roll"), "graneleira", "chata"), "reason.unfit", "lona so na cacamba")
	check_eq(PartRules.reason_key(TruckConfig.part_def("gate_paint_r"), "dump", "chata"), "reason.unfit", "tampa so na graneleira/lona")


func test_paint_leds_and_cover_mount_on_the_dump() -> void:
	var c := AccessoryCatalog.get_instance()
	for cab in ["chata", "flat_wide"]:
		var data: Dictionary = DeckStack.truck_data("dump", cab)
		var m: Node3D = PartFit.load_model(TruckNode.model_path("dump", cab), "dump", cab)
		for id in ["mural_ryu_kumo", "rearpaint_hoo"] + LEDS:
			var p: Array[String] = PartFit.check_part(m, data, c, id)
			check(p.is_empty(), "%s na cacamba/%s: %s" % [id, cab, "; ".join(p)])
		m.free()
	var t: TruckNode = _truck("dump", "jac", ["dump_tarp_roll"])
	var cov: Node3D = _node(t, "dump_tarp_roll")
	check(cov != null and cov.has_meta("dump_cover"), "cacamba tapada: lona montada")
	if cov != null:
		var bed: Dictionary = TruckSockets.socket(DeckStack.truck_data("dump", "jac"), "dump_cover")["bed"]
		var b: AABB = PartFit.aabb_in(cov, t)
		check(b.position.y > float(bed["top_y"]) - DumpCover.DROP - 0.05 and b.end.y < float(bed["top_y"]) + 0.4, "lona em cima da cacamba")
		check(b.size.x > 2.0 * float(bed["half_w"]), "cobre a largura")
	t.free()


func test_gates_image_color_and_factory() -> void:
	var t: TruckNode = _truck("graneleira", "chata", ["gate_paint_r", "gate_paint_l", "gate_paint_rear"],
			{"gate_paint_l": {"img": "mural_ryu_kumo"}, "gate_paint_rear": {"img": "color"}})
	check_eq(String(_node(t, "gate_paint_r").get_meta("gate_img", "")), "color", "sem escolha: cor lisa (T-339: padrao limpo)")
	check_eq(String(_node(t, "gate_paint_l").get_meta("gate_img", "")), "mural_ryu_kumo", "tampa esquerda com o mural escolhido")
	check_eq(String(_node(t, "gate_paint_rear").get_meta("gate_img", "")), "color", "tampa de tras com cor lisa")
	t.free()
	t = _truck("tarp", "curta", ["gate_paint_r"], {"gate_paint_r": {"img": "factory"}})
	check_eq(String(_node(t, "gate_paint_r").get_meta("gate_img", "")), "color", "lona verde nao tem mural de fabrica: cor lisa")
	t.free()


func test_factory_gates_and_choice_in_profile() -> void:
	var gs: Node = _gs()
	check(gs.buy_body("graneleira") or gs.body_owned("graneleira"), "tem a graneleira")
	gs.select_body("graneleira")
	for id in ["gate_paint_r", "gate_paint_l", "gate_paint_rear"]:
		check(gs.owns(id), "%s de fabrica (gratis)" % id)
	check_eq(gs.installed_id("gate_r"), "gate_paint_r", "instalada de fabrica")
	check(not gs.set_part_img("gate_paint_r", "mural_ryu_kumo"), "mural que nao tem: recusa")
	check(gs.buy(gs.part("mural_ryu_kumo")), "compra o mural (vale nas tampas)")
	check(gs.set_part_img("gate_paint_r", "mural_ryu_kumo"), "tampa direita com o mural")
	check(gs.set_part_img("gate_paint_l", "color"), "esquerda cor lisa")
	check(not gs.set_part_img("gate_paint_rear", "mural_ryu_kumo"), "tampa de tras so aceita pintura da traseira")
	check(gs.apply_action("set_part_img", "gate_paint_rear:factory"), "acao de rede")
	gs.uninstall("gate_r")
	check(gs.owns("gate_paint_r") and gs.installed_id("gate_r") == "", "removivel (continua sua)")
	gs.new_profile()


func test_migration_grants_factory_gates_once() -> void:
	var gs: Node = _gs()
	gs.profile["owned_bodies"] = {"base": true, "graneleira": true}
	gs.profile["factory_granted"] = {"base": true, "graneleira": true}
	gs.profile["body"] = "graneleira"
	gs.profile.erase("factory_granted_t283")
	check(gs._grant_factory_parts(), "migracao deu as tampas")
	check(gs.owns("gate_paint_rear") and gs.installed_id("gate_rear") == "gate_paint_rear", "e instalou no modelo em uso")
	gs.uninstall("gate_rear")
	check(not gs._grant_factory_parts(), "so uma vez")
	check_eq(gs.installed_id("gate_rear"), "", "tirada continua tirada")
	gs.new_profile()
