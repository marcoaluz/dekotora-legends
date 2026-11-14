extends TestCase
## T-281 (pedido do Marco: "os farois adicionais nao aparecem no para-choque dianteiro quando modificamos, e devem encaixar
## nessas estruturas"): os farois auxiliares montam ENCAIXADOS em QUALQUER para-choque da frente instalado, nas 7 cabines:
## na frente com folga (como na etapa 4a), pendurados embaixo do para-choque, na frente com folga minima ou em pe em cima
## dele; a extensao montada conta como frente; trocar o para-choque nao tira mais os farois.

const IN_TREE := true
const STEMS: Array[String] = ["base_chata", "base_jac", "base_curta", "base_americana", "base_flat_wide", "base_flat_quad", "canter"]
const AUXES: Array[String] = ["aux_round_lamps_pair", "aux_square_pair", "aux_twin_round", "aux_led_bar", "aux_cannon"]


static func _bumper_ids() -> Array[String]:
	var out: Array[String] = []
	for f in DirAccess.get_files_at("res://data/parts"):
		if not f.trim_suffix(".remap").ends_with(".tres"):
			continue
		var d: PartDef = load("res://data/parts/" + f.trim_suffix(".remap")) as PartDef
		# T-399: os para-choques exclusivos dos chefes (fora da loja) ainda nao tem lugar medido para farol auxiliar (aux_room)
		if d != null and String(d.slot) == "front_bumper" and not RetiredParts.has(String(d.id)) and not d.shop_hidden:
			out.append(String(d.id))
	return out


static func _body_cab(stem: String) -> Array[String]:
	if stem == "canter":
		return ["canter", "canter"]
	return [stem.get_slice("_", 0), stem.substr(stem.find("_") + 1)]


## Monta o caminhao como o jogo e devolve [TruckNode, no dos farois].
func _mount(stem: String, ids: Array[String]) -> Array:
	var bc: Array[String] = _body_cab(stem)
	var t := TruckNode.new()
	t.body_kind = bc[0]
	t.cab_kind = bc[1]
	Engine.get_main_loop().root.add_child(t)
	var defs: Array[PartDef] = []
	for id in ids:
		defs.append(TruckConfig.part_def(id))
	t.apply_loadout(defs, {})
	var node: Node3D = null
	var s: Node = t.model.find_child("SOCKET_aux_lights", true, false)
	if s != null:
		for c in s.get_children():
			if c is Node3D and not c.is_queued_for_deletion():
				node = c
	return [t, node]


func _problems(t: TruckNode, node: Node3D, aux: String) -> Array[String]:
	var data: Dictionary = TruckSockets.for_model(TruckNode.model_path(t.body_kind, t.cab_kind))
	return FrontFit.problems(t.model, data, AccessoryCatalog.get_instance().entry(aux), node)


func test_all_17_bumpers_have_room_in_the_7_cabs() -> void:
	var ids: Array[String] = _bumper_ids()
	check_eq(ids.size(), 17, "17 para-choques da frente na loja (T-389: o americano kw_bumper saiu)")
	var aux: PartDef = TruckConfig.part_def("aux_round_lamps_pair")
	for stem in STEMS:
		var bc: Array[String] = _body_cab(stem)
		check_eq(PartRules.reason_key(aux, bc[0], bc[1], {}), "", "%s: cabe no para-choque de fabrica" % stem)
		for b in ids:
			check_eq(PartRules.reason_key(aux, bc[0], bc[1], {"front_bumper": b}), "", "%s com %s: cabe" % [stem, b])


func test_every_bumper_mounts_the_lamps_touching_and_outside_protected_zones() -> void:
	var n: int = 0
	for stem in STEMS:
		for b in ["sem"] + _bumper_ids():
			var ids: Array[String] = ["aux_round_lamps_pair"]
			if b != "sem":
				ids.push_front(String(b))
			var r: Array = _mount(stem, ids)
			var node: Node3D = r[1]
			check(node != null and bool(node.get_meta("front_ok", false)) and node.visible, "%s/%s: farois montados" % [stem, b])
			if node != null and bool(node.get_meta("front_ok", false)):
				var p: Array[String] = _problems(r[0], node, "aux_round_lamps_pair")
				check(p.is_empty(), "%s/%s (%s): %s" % [stem, b, String(node.get_meta("aux_mode", "")), "; ".join(p)])
				n += 1
			(r[0] as Node).free()
	check_eq(n, 7 * 18, "126 combinacoes montadas")


func test_each_mode_on_the_hard_bumpers() -> void:
	# de fabrica na plana: pendurados embaixo; de deque na curta: em pe em cima; de torre na chata: frente apertada;
	# cromado liso: na frente (como na etapa 4a). T-389: o fb_basic usa o modelo do cromado liso (antes: classico alto,
	# pendurado embaixo na JAC) -> na frente.
	var cases: Array = [["base_jac", "fb_basic", "face"], ["base_flat_wide", "sem", "under"], ["base_curta", "fb_wrap_deck4", "top"],
		["base_chata", "fb_wrap_tower", "tight"], ["base_chata", "fb_smooth_chrome", "face"]]
	for c in cases:
		var ids: Array[String] = ["aux_cannon"]
		if c[1] != "sem":
			ids.push_front(String(c[1]))
		var r: Array = _mount(String(c[0]), ids)
		var node: Node3D = r[1]
		check(node != null and bool(node.get_meta("front_ok", false)), "%s/%s montou" % [c[0], c[1]])
		if node != null:
			check_eq(String(node.get_meta("aux_mode", "")), String(c[2]), "%s/%s: modo" % [c[0], c[1]])
			var spot: Dictionary = node.get_meta("aux_spot", {})
			if String(c[2]) == "under":
				check(float(spot["y"]) - float(spot["r"]) >= FrontShape.LIP_FLOOR - 1e-4, "pendurado acima do vao livre")
				check(not (node.get_meta("front_contacts_up", []) as Array).is_empty(), "alca ate o fundo")
			if String(c[2]) == "top":
				var data: Dictionary = TruckSockets.for_model(TruckNode.model_path((r[0] as TruckNode).body_kind, (r[0] as TruckNode).cab_kind))
				check(float(spot["x"]) + float(spot["r"]) <= FrontShape.aux_x_cap(data) + 1e-4, "em cima, por dentro dos farois da cabine")
			check(_problems(r[0], node, "aux_cannon").is_empty(), "%s/%s sem problema" % [c[0], c[1]])
		(r[0] as Node).free()


func test_all_lamp_models_on_the_big_bumpers() -> void:
	for stem in ["base_jac", "canter"]:
		for b in ["fb_wrap_tower", "fb_wrap_deck_wide", "fb_deck_neon", "fb_fan_plate"]:
			for a in AUXES:
				var r: Array = _mount(stem, [b, a])
				var node: Node3D = r[1]
				check(node != null and bool(node.get_meta("front_ok", false)), "%s em %s/%s" % [a, stem, b])
				if node != null and bool(node.get_meta("front_ok", false)):
					var p: Array[String] = _problems(r[0], node, a)
					check(p.is_empty(), "%s em %s/%s: %s" % [a, stem, b, "; ".join(p)])
				(r[0] as Node).free()


func test_extension_counts_as_front() -> void:
	# com a extensao montada os farois nao entram nela (a extensao e medida junto com o para-choque)
	for c in [["base_chata", "fb_smooth_chrome"], ["base_jac", "fb_basic"], ["base_flat_wide", "fb_basic"], ["canter", "sem"]]:
		for lip in (["lip_led_wing", "lip_gold_bar"] if c[1] == "sem" else ["bumper_extension_lip", "lip_led_wing"]):
			var ids: Array[String] = [lip, "aux_round_lamps_pair"]
			if c[1] != "sem":
				ids.push_front(String(c[1]))
			var r: Array = _mount(String(c[0]), ids)
			var node: Node3D = r[1]
			check(node != null and bool(node.get_meta("front_ok", false)), "%s/%s + %s montou" % [c[0], c[1], lip])
			if node != null and bool(node.get_meta("front_ok", false)):
				var p: Array[String] = _problems(r[0], node, "aux_round_lamps_pair")
				check(p.is_empty(), "%s/%s + %s: %s" % [c[0], c[1], lip, "; ".join(p)])
				check(BumperFace.installed_lip((r[0] as TruckNode).model) != null, "extensao montada")
			(r[0] as Node).free()


func test_extension_on_the_stock_bumper_of_the_flat_cabs_says_why() -> void:
	# o de fabrica das planas/Canter e baixo: com a extensao nao sobra lugar (nem embaixo) -> a loja diz o motivo
	var aux: PartDef = TruckConfig.part_def("aux_round_lamps_pair")
	check_eq(PartRules.reason_key(aux, "base", "flat_wide", {"front_lip": "bumper_extension_lip"}), "reason.unfit_bumper_lip", "plana + extensao")
	check_eq(PartRules.reason_key(aux, "base", "flat_wide", {"front_lip": "bumper_extension_lip", "front_bumper": "fb_basic"}), "",
			"com para-choque comprado cabe")
	check_eq(PartRules.reason_key(aux, "canter", "canter", {"front_lip": "lip_led_wing"}), "", "Canter + asa de LED cabe (embaixo)")
	check(Tr.t("reason.unfit_bumper_lip") != "reason.unfit_bumper_lip", "motivo em pt-BR")
	var r: Array = _mount("base_flat_wide", ["bumper_extension_lip", "aux_round_lamps_pair"])
	var node: Node3D = r[1]
	check(node == null or not bool(node.get_meta("front_ok", true)), "e o caminhao nao monta nada flutuando")
	(r[0] as Node).free()
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.new_profile()
	gs.profile["money"] = 5000000
	gs.profile["fame"] = 900
	gs.profile["cab"] = "flat_wide"
	(gs.profile["installed"] as Dictionary).erase("front_bumper")
	check(gs.buy(aux) and gs.install("aux_round_lamps_pair"), "farois no de fabrica da plana (pendurados)")
	check(gs.buy(gs.part("bumper_extension_lip")) and gs.install("bumper_extension_lip"), "instala a extensao")
	check_eq(gs.installed_id("aux_lights"), "", "os farois saem da montagem (continuam comprados)")
	check(gs.owns("aux_round_lamps_pair"), "e continuam comprados")
	gs.new_profile()


func test_changing_the_bumper_keeps_the_lamps() -> void:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.new_profile()
	gs.profile["money"] = 5000000
	gs.profile["fame"] = 900
	gs.profile["cab"] = "jac"
	var aux: PartDef = gs.part("aux_round_lamps_pair")
	check(gs.buy(aux) and gs.install("aux_round_lamps_pair"), "farois no para-choque simples da JAC (antes: nao cabia)")
	for b in ["fb_wrap_lamps", "fb_fan_plate", "fb_wrap_deck_wide", "fb_smooth_chrome"]:   # T-389: era kw_bumper
		check(gs.buy(gs.part(b)) and gs.install(b), "instala " + b)
		check_eq(gs.installed_id("aux_lights"), "aux_round_lamps_pair", "%s: os farois continuam montados" % b)
	check(gs.apply_action("install", "aux_round_lamps_pair"), "servidor aceita (mesma regra)")
	gs.new_profile()


func test_pure_place_without_room() -> void:
	check(FrontShape.aux_place({}, 0.1).is_empty(), "sem frente medida: sem lugar")
	# frente toda acesa, fundo no chao e sem topo medido: nenhum modo serve
	var nx: int = 40
	var ny: int = 20
	var z: Array = []
	var lit: Array = []
	for j in ny + 1:
		for i in nx + 1:
			z.append(-12.0)
			lit.append(1)
	var f: Dictionary = {"x": [-1.2, 1.2], "y": [0.14, 0.6], "nx": nx, "ny": ny, "z": z, "lit": lit}
	check(FrontShape.aux_place(f, 0.1).is_empty(), "tudo aceso, sem vao embaixo e sem topo: nao monta")
	for j in 3:
		for i in nx + 1:
			lit[j * (nx + 1) + i] = 0
	f["y"] = [0.40, 0.86]
	check_eq(String(FrontShape.aux_place(f, 0.1).get("mode", "")), "under", "fundo alto: pendurados embaixo")
