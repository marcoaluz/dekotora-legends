extends TestCase
## T-339 (pedido do Marco): placas/andons em pe no TETO DA CARGA, no inicio e no fim do bau (lugar `cargo_sign`), 5 placas
## novas com letreiro, cor L/R, LED e neon; a peca "Andon painel grande" (Deque frontal que montava atras do bau) saiu com
## reembolso; e o padrao limpo das "imagens da carroceria" (tampas da graneleira sem escolha = cor lisa).

const IN_TREE := true
const IDS: Array[String] = ["csign_classic", "csign_neon", "csign_marquee", "csign_triple", "csign_arch"]
const CABS: Array[String] = ["chata", "jac", "curta", "americana", "flat_wide", "flat_quad"]
const BOX_BODIES: Array[String] = ["leve", "base", "longo", "alubox", "pinkbox"]
const NO_ROOF: Array[String] = ["graneleira", "tarp", "dump", "tanker"]


func _gs() -> Node:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.new_profile()
	gs.profile["money"] = 5000000
	gs.profile["fame"] = 900
	gs.profile["body"] = "base"
	gs.profile["cab"] = "chata"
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


func _signs(t: TruckNode, id: String) -> Array[Node3D]:
	var out: Array[Node3D] = []
	for n in t._acc_nodes.get(id, []):
		if is_instance_valid(n):
			out.append(n as Node3D)
	return out


func test_socket_on_every_box_and_none_on_open_cargo() -> void:
	var n: int = 0
	for cab in CABS:
		for body in BOX_BODIES:
			var d: Dictionary = DeckStack.truck_data(body, cab)
			var s: Dictionary = TruckSockets.socket(d, CargoSign.SLOT)
			check(not s.is_empty(), "%s/%s: encaixe das placas do teto" % [body, cab])
			if s.is_empty():
				continue
			n += 1
			var roof: Dictionary = TruckSockets.socket(d, "roof_paint")["rect"]
			check_near(float(s["roof_y"]), float(roof["c"][1]), 0.001, "%s/%s: no teto da carga" % [body, cab])
			check(float(s["front"][2]) < float(s["rear"][2]) - 3.0, "%s/%s: frente antes de tras" % [body, cab])
			var rk: Dictionary = TruckSockets.socket(d, "rocket_r")
			if rk.has("box"):
				check(float(s["half_w"]) < float(rk["box"][0][0]), "%s/%s: entre os foguetes" % [body, cab])
			check(PartFit.design_problems(d).is_empty(), "%s/%s: encaixes nao se cruzam" % [body, cab])
		for body in NO_ROOF:
			check(TruckSockets.socket(DeckStack.truck_data(body, cab), CargoSign.SLOT).is_empty(), "%s/%s: sem teto de bau" % [body, cab])
	check(not TruckSockets.socket(DeckStack.truck_data("canter", ""), CargoSign.SLOT).is_empty(), "Canter tem o encaixe")
	check_eq(n, BOX_BODIES.size() * CABS.size(), "todos os baus fechados")


func test_every_sign_fits_front_and_back_of_every_box() -> void:
	var c := AccessoryCatalog.get_instance()
	var checked: int = 0
	var stems: Array[String] = []
	for body in BOX_BODIES:
		for cab in CABS:
			stems.append("%s|%s" % [body, cab])
	stems.append("canter|canter")
	for st in stems:
		var body: String = st.get_slice("|", 0)
		var cab: String = st.get_slice("|", 1)
		var path: String = TruckNode.model_path(body, cab)
		var data: Dictionary = TruckSockets.for_model(path)
		var model: Node3D = PartFit.load_model(path, body, cab)
		for id in IDS:
			var probs: Array[String] = PartFit.check_part(model, data, c, id)
			check(probs.is_empty(), "%s em %s/%s: %s" % [id, body, cab, "; ".join(probs)])
			checked += 1
		model.free()
	check_eq(checked, IDS.size() * stems.size(), "combinacoes conferidas")


func test_catalog_and_rules() -> void:
	var c := AccessoryCatalog.get_instance()
	for id in IDS:
		var e: Dictionary = c.entry(id)
		check(CargoSign.handles(e) and DecoStyle.is_deco(e) and bool(e.get("has_sign", false)), "%s: placa da oficina com letreiro" % id)
		check(int(e.get("triangles", 99999)) <= 4500, "%s: orcamento de triangulos" % id)
		var used: Array = e.get("materials_used", [])
		check("deco_led" in used or "deco_neon" in used, "%s: tem luz (LED ou neon)" % id)
		var d: PartDef = TruckConfig.part_def(id)
		check(d != null and String(d.slot) == CargoSign.SLOT and d.price > 0 and d.weight_kg > 0.0, "%s: PartDef no lugar novo" % id)
		check_eq(PartRules.reason_key(d, "base", "chata"), "", "%s cabe no bau medio" % id)
		check_eq(PartRules.reason_key(d, "canter", ""), "", "%s cabe no Canter" % id)
		for body in NO_ROOF:
			check_eq(PartRules.reason_key(d, body, "chata"), "reason.unfit_box", "%s em %s: so para bau fechado" % [id, body])
	check_eq(GarageDecoNav.area_of(CargoSign.SLOT), "roof", "lugar novo no TETO da decoracao")
	check_eq(ProfileBuilds.kind_of_slot(CargoSign.SLOT), "body", "vai com a CARGA")


func test_mount_both_front_or_rear() -> void:
	var t: TruckNode = _truck("base", "chata", ["csign_neon"])
	var s: Dictionary = TruckSockets.socket(t.sockets_data(), CargoSign.SLOT)
	var both: Array[Node3D] = _signs(t, "csign_neon")
	check_eq(both.size(), 2, "padrao: uma placa no inicio e outra no fim do bau")
	if both.size() == 2:
		var f: Node3D = both[0]
		var b: Node3D = both[1]
		check_eq(String(f.get_meta("cargo_sign_spot", "")), "front", "1a na frente")
		check_eq(String(b.get_meta("cargo_sign_spot", "")), "rear", "2a atras")
		var fb: AABB = PartFit.aabb_in(f, t.model)
		var bb: AABB = PartFit.aabb_in(b, t.model)
		check_near(fb.get_center().z, float(s["front"][2]), 0.05, "frente no ponto medido")
		check_near(bb.get_center().z, float(s["rear"][2]), 0.05, "tras no ponto medido")
		check_near(fb.position.y, float(s["roof_y"]), 0.015, "pes no teto")
		check(b.transform.basis.z.dot(f.transform.basis.z) < -0.99, "a de tras virada para tras")
	t.queue_free()
	for pos in ["front", "rear"]:
		var t2: TruckNode = _truck("longo", "jac", ["csign_classic"], {"csign_classic": {"pos": pos}})
		var one: Array[Node3D] = _signs(t2, "csign_classic")
		check_eq(one.size(), 1, "%s: uma placa so" % pos)
		if one.size() == 1:
			check_eq(String(one[0].get_meta("cargo_sign_spot", "")), pos, "%s: no lugar escolhido" % pos)
		t2.queue_free()
	var t3: TruckNode = _truck("canter", "canter", ["csign_triple"])
	var sc: Array[Node3D] = _signs(t3, "csign_triple")
	check(sc.size() == 2 and sc[0].transform.basis.get_scale().x < 0.99, "Canter: placa larga encolhe para caber")
	t3.queue_free()
	var t4: TruckNode = _truck("dump", "chata", ["csign_neon"])
	check(_signs(t4, "csign_neon").is_empty(), "cacamba: nao monta (sem teto de bau)")
	t4.queue_free()


func test_profile_position_choice_and_network_action() -> void:
	var gs: Node = _gs()
	check(not gs.set_part_pos("csign_arch", "front"), "sem comprar: nao escolhe")
	check(gs.buy(gs.part("csign_arch")) and gs.install("csign_arch"), "comprou e instalou")
	check_eq(gs.installed_id(CargoSign.SLOT), "csign_arch", "no lugar novo")
	check_eq(CargoSign.pos_of(gs.part_style("csign_arch")), "both", "padrao: as duas pontas")
	check(gs.set_part_pos("csign_arch", "rear"), "so atras")
	check_eq(String(gs.part_styles().get("csign_arch", {}).get("pos", "")), "rear", "vai no estilo (descritor)")
	check(not gs.set_part_pos("csign_arch", "under"), "posicao do teto da cabine nao vale aqui")
	check(gs.apply_action("set_part_pos", "csign_arch:front"), "acao de rede")
	check_eq(CargoSign.pos_of(gs.part_style("csign_arch")), "front", "frente pela acao")
	check(gs.set_part_pos("csign_arch", "both"), "volta ao padrao")
	check(not gs.part_style("csign_arch").has("pos"), "padrao nao fica gravado")
	check(gs.set_part_sign("csign_arch", 4), "letreiro trocavel como nos deques")
	gs.profile["body"] = "graneleira"
	check(gs.can_install("csign_arch") != "", "graneleira recusa instalar (%s)" % gs.can_install("csign_arch"))
	gs.new_profile()


func test_andon_big_panel_retired_with_refund() -> void:
	var gs: Node = _gs()
	check(RetiredParts.has("andon_big_panel"), "Andon painel grande retirado")
	check(not gs.all_parts().any(func(d: PartDef) -> bool: return String(d.id) == "andon_big_panel"), "fora da loja")
	gs.profile["money"] = 1000
	var d: PartDef = gs.part("andon_big_panel")
	gs.add_owned(d)
	gs.profile["installed"]["andon"] = "andon_big_panel"
	check(gs.migrate_profile(), "migracao mexeu no perfil")
	check_eq(int(gs.profile["money"]), 1000 + d.price, "reembolso do preco cheio")
	check(not gs.owns("andon_big_panel") and not (gs.profile["installed"] as Dictionary).has("andon"), "saiu do perfil e do caminhao")
	check(not gs.migrate_profile(), "nao paga de novo")
	gs.new_profile()


func test_cargo_illustrations_clean_by_default() -> void:
	check_eq(GateFit.image_of({}, "graneleira"), "color", "tampa da graneleira sem escolha: cor lisa")
	check_eq(GateFit.image_of({"img": "factory"}, "graneleira"), "factory", "mural de fabrica continua escolhivel")
	var t: TruckNode = _truck("graneleira", "chata", ["gate_paint_r", "gate_paint_l", "gate_paint_rear"])
	for id in ["gate_paint_r", "gate_paint_l", "gate_paint_rear"]:
		var ns: Array[Node3D] = _signs(t, id)
		check(ns.size() == 1 and String(ns[0].get_meta("gate_img", "")) == "color", "%s: limpa no padrao" % id)
	t.queue_free()
	check(_mural_art("base", true) > 0, "conferencia: a decoracao antiga (so para comparar) tem o desenho")
	for body in ["leve", "base", "longo", "canter", "alubox", "tarp", "tanker", "dump", "graneleira", "pinkbox"]:
		check_eq(_mural_art(body, false), 0, "%s de fabrica: mural sem desenho (so a cor da pintura)" % body)


## Superficies de mural com textura (desenho) no caminhao de fabrica sem pecas.
func _mural_art(body: String, old_deco: bool) -> int:
	var bt := TruckNode.new()
	bt.body_kind = body
	bt.cab_kind = "chata"
	bt.factory_deco = old_deco
	Engine.get_main_loop().root.add_child(bt)
	bt.set_paint_color(Color(0.8, 0.1, 0.1))
	var art: int = 0
	for mi in bt.model.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		for si in (m.mesh.get_surface_count() if m.mesh != null else 0):
			var mat: Material = m.get_active_material(si)
			if mat is StandardMaterial3D and (mat as StandardMaterial3D).albedo_texture != null \
					and String((mat as StandardMaterial3D).albedo_texture.resource_path).contains("mural"):
				art += 1
	bt.queue_free()
	return art
