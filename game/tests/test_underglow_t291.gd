extends TestCase
## T-291 (auditoria T-272 etapa 6, imagem 3; 4 modelos da T-288 aprovados pelo Marco, que ACRESCENTAM): neon de chao
## ENTRE AS RODAS em todos os caminhoes jogaveis (55 combinacoes), nunca no pneu, rente ao fundo da carroceria/chassi
## (T-386; antes: topo abaixo do eixo), sem entrar no que esta embaixo da carga (tabela medida), sem cruzar saias/para-lamas/degraus/escadas/escapamentos/
## para-choque traseiro instalados; cor da luz e padrao como as outras luzes; regra do servidor; a peca de hoje fica.

const IN_TREE := true
const IDS: Array[String] = ["underglow_tube", "underglow_dash", "underglow_twin", "underglow_led"]
## Lugares que ficam no baixo da lateral (o neon nao pode cruzar nenhuma peca deles).
const NEIGHBOURS: Array[String] = ["side_skirts", "fenders", "steps", "ladder", "exhaust_stacks", "rear_bumper"]
## 1, 2 e 3 eixos atras, Canter, tanque, cacamba, lona (postes) e as duas HAYATE.
const SAMPLE: Array[String] = ["leve_chata", "base_jac", "longo_curta", "canter", "tanker_flat_wide", "dump_americana",
	"tarp_curta", "pinkbox_flat_quad"]


static func _models() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var files: Array = Array(DirAccess.get_files_at(TruckSockets.DIR))
	files.sort()
	for f in files:
		if not String(f).ends_with(".json") or String(f).ends_with(".surf.json"):
			continue
		var stem: String = String(f).get_basename()
		var data: Dictionary = TruckSockets.for_model(stem + ".glb")
		if String(data.get("body", "")) == "carreta":
			continue
		out.append({"stem": stem, "data": data, "body": String(data.get("body", "")), "cab": String(data.get("cab", ""))})
	return out


func test_data_names_and_the_old_part_stays() -> void:
	var c := AccessoryCatalog.get_instance()
	for id in IDS:
		var d: PartDef = TruckConfig.part_def(id)
		check(d != null, "%s.tres existe" % id)
		if d == null:
			continue
		check_eq(String(d.slot), "underglow", "%s no lugar do neon de chao" % id)
		check(d.price >= 15000 and d.price < 30000 and d.fame_required == 20, "%s: preco na faixa incomum (%d)" % [id, d.price])
		check(d.weight_kg > 0.0 and d.weight_kg <= 30.0, "%s: peso de luz (%.0f kg)" % [id, d.weight_kg])
		var e: Dictionary = c.entry(id)
		check(UnderglowFit.handles(e) and DecoStyle.is_deco(e), "%s: fit underglow com cor da oficina" % id)
		check(String((e.get("underglow", {}) as Dictionary).get("kind", "")) in UnderglowFit.KINDS, "%s: modelo conhecido" % id)
		check(Tr.t("part." + id) != "part." + id, "%s: nome em pt-BR" % id)
		check(ResourceLoader.exists("res://assets/ui/thumbs/parts/%s.png" % id), "%s: miniatura" % id)
		check(not RetiredParts.has(id), "%s a venda" % id)
	# T-389 (decisao 1 do Marco, opcao a): o neon de chao classico saiu da loja; o .tres fica (reembolso, saves antigos) e
	# o perfil troca pelo neon continuo (RetiredParts.T389 / LegacyParts)
	var old: PartDef = TruckConfig.part_def("underglow_neon_dx")
	check(old != null and String(old.slot) == "underglow" and old.price == 24000 and RetiredParts.has_substitute("underglow_neon_dx"),
			"o classico continua nos dados (preco do reembolso) e saiu da loja com substituta")
	check_eq(String(RetiredParts.T389["underglow_neon_dx"][0]), "underglow_tube", "substituta: neon continuo")


func test_pure_cut_and_tyre() -> void:
	var pieces: Array = UnderglowFit.cut(0.0, 3.0, [Vector2(0.5, 1.0), Vector2(2.0, 2.9)])
	check_eq(pieces.size(), 2, "corta nos 2 buracos e tira o pedaco curto do fim (%s)" % str(pieces))
	check(pieces.size() == 2 and pieces[0] == Vector2(0.0, 0.5) and pieces[1] == Vector2(1.0, 2.0), "pedacos certos")
	check_near(UnderglowFit.tyre_half([0.0, 0.5, 0.5], 0.0, 0.3, 0.0), 0.458, 0.001, "linha 0,2 m abaixo do eixo: corda do pneu")
	check_near(UnderglowFit.tyre_half([0.0, 0.5, 0.5], 0.2, 0.6, 0.04), 0.54, 0.001, "linha que passa no eixo: raio + folga")
	check_eq(UnderglowFit.tyre_half([0.0, 0.5, 0.3], 0.0, 0.1, 0.0), 0.0, "pneu que nao chega na altura")


func test_line_between_the_wheels_on_every_truck() -> void:
	var n: int = 0
	for m in _models():
		var data: Dictionary = m["data"]
		check(UnderglowFit.has_room(data), "%s: tem lugar" % m["stem"])
		for side in ["R", "L"]:
			var lay: Dictionary = UnderglowFit.layout(data, side)
			var sx: float = float(lay["sx"])
			var y: float = float(lay["y"])
			var s: Dictionary = TruckSockets.socket(data, "side_skirts_" + side.to_lower())
			# T-386 (decisao 2 do Marco): a linha sobe ate rente ao fundo medido da carroceria/chassi (antes: topo abaixo do
			# eixo); nunca fica mais baixa que a linha de antes
			var ceil_y: float = UnderglowFit.ceil_of(String(data["model"]))
			check(bool(lay.get("lifted", false)), "%s %s: linha subida ate o fundo de cima" % [m["stem"], side])
			check_near(y + UnderglowFit.Y_HI, ceil_y - UnderglowFit.TOP_GAP, 0.0005, "%s %s: topo rente ao fundo medido" % [m["stem"], side])
			check(y >= float(UnderglowFit.layout(data, side, true, UnderglowFit.NO_LIFT)["y"]) - 0.0005, "%s %s: nunca abaixo da linha de antes" % [m["stem"], side])
			for w in UnderglowFit.wheels(data, sx):
				for v in lay["spans"]:
					var sp: Vector2 = v
					var room: float = UnderglowFit.tyre_half(w, y + UnderglowFit.Y_LO, y + UnderglowFit.Y_HI, 0.04)   # zona (pneu + 3 cm) + 4 cm
					check(sp.y <= float(w[0]) - room + 0.001 or sp.x >= float(w[0]) + room - 0.001,
							"%s %s: trecho %s longe do pneu em z=%.2f" % [m["stem"], side, str(sp), float(w[0])])
			for v in lay["spans"]:
				var sp2: Vector2 = v
				var inside: bool = false
				for r in s.get("runs", []):
					inside = inside or (sp2.x >= minf(float(r[0]), float(r[1])) - 0.001 and sp2.y <= maxf(float(r[0]), float(r[1])) + 0.001)
				check(inside, "%s %s: trecho %s dentro de um trecho livre medido" % [m["stem"], side, str(sp2)])
				for b in UnderglowFit.blocks(String(data["model"]), side):
					check(sp2.y <= float(b[0]) + 0.001 or sp2.x >= float(b[1]) - 0.001, "%s %s: fora do bloqueio %s" % [m["stem"], side, str(b)])
		n += 1
	check_eq(n, 55, "55 combinacoes jogaveis")


## T-386: cada desenho sobe ate o topo dele ficar rente ao fundo medido (TOP_GAP abaixo), e o neon/LED continua por baixo
## ou do lado de fora do canal (o fio de luz visto de baixo); a mancha de luz continua no asfalto.
func test_every_kind_touches_the_floor_above() -> void:
	var c := AccessoryCatalog.get_instance()
	for stem in ["base_chata", "canter", "tanker_flat_wide", "dump_americana"]:
		var data: Dictionary = TruckSockets.for_model("dekotora_truck_%s.glb" % stem)
		var model: Node3D = PartFit.load_model(TruckNode.MODEL_DIR + "dekotora_truck_%s.glb" % stem, String(data["body"]), String(data["cab"]))
		var want: float = UnderglowFit.ceil_of(String(data["model"])) - UnderglowFit.TOP_GAP
		for id in IDS:
			var un: Node3D = c.attach(model, id, "R")
			check(un != null and int(un.get_meta("underglow_spans", 0)) > 0, "%s em %s: montou" % [id, stem])
			if un == null:
				continue
			var top: float = -INF
			var light_low: float = INF
			var body_low: float = INF
			var floor_y: float = INF
			for mi in StripFit._meshes(un):
				var t: Transform3D = PartFit.rel_xform(mi, model)
				var mat: Material = mi.get_active_material(0)
				var nm: String = mat.resource_name if mat != null else ""
				for v in mi.mesh.get_faces():
					var w: Vector3 = t * v
					if UnderglowFit.is_floor_glow(mi):
						floor_y = minf(floor_y, w.y)
						continue
					top = maxf(top, w.y)
					if nm.begins_with("deco_neon") or nm.begins_with("deco_led") or nm.begins_with("lamp_"):
						light_low = minf(light_low, w.y)
					else:
						body_low = minf(body_low, w.y)
			check_near(top, want, 0.001, "%s em %s: topo rente ao fundo de cima (%.3f, fundo %.3f)" % [id, stem, top, want])
			check(light_low < INF and (light_low < body_low - 0.005 or id == "underglow_led"), "%s em %s: luz por baixo do canal (luz %.3f, canal %.3f)" % [id, stem, light_low, body_low])
			check(floor_y < 0.05, "%s em %s: mancha de luz no asfalto" % [id, stem])
			un.get_parent().remove_child(un)
			un.free()
		model.free()


## A tabela do que esta na linha do neon continua igual a medida (amostra; tudo: measure_underglow_t291.gd -- --check).
func test_measured_table_is_current() -> void:
	var p: Dictionary = UnderglowFit.params()
	var t: Variant = JSON.parse_string(FileAccess.get_file_as_string(UnderglowFit.TABLE))
	check(t is Dictionary, "tabela %s existe" % UnderglowFit.TABLE)
	if not t is Dictionary:
		return
	check_eq(JSON.stringify((t as Dictionary).get("params", {})), JSON.stringify(p), "tabela medida com a linha de hoje")
	for stem in SAMPLE:
		var data: Dictionary = TruckSockets.for_model("dekotora_truck_%s.glb" % stem)
		var model: Node3D = PartFit.load_model(TruckNode.MODEL_DIR + "dekotora_truck_%s.glb" % stem, String(data["body"]), String(data["cab"]))
		var got: Dictionary = UnderglowCheck.measure(model, data)
		var want: Dictionary = ((t as Dictionary)["models"] as Dictionary).get("dekotora_truck_" + stem, {})
		check_eq(JSON.stringify(got), JSON.stringify(want), "%s: tabela igual a medida (rode measure_underglow_t291.gd)" % stem)
		model.free()


## Encaixe nas 55 combinacoes: os 4 modelos, os 2 lados (PartFit.check_part -> UnderglowCheck.problems) + a regra da loja.
func test_fits_all_55_trucks() -> void:
	var c := AccessoryCatalog.get_instance()
	var ok: int = 0
	for m in _models():
		var model: Node3D = PartFit.load_model(TruckNode.MODEL_DIR + String(m["stem"]) + ".glb", String(m["body"]), String(m["cab"]))
		for id in IDS:
			check_eq(PartRules.reason_key(TruckConfig.part_def(id), String(m["body"]), String(m["cab"])), "", "%s cabe em %s (loja/servidor)" % [id, m["stem"]])
			var probs: Array[String] = PartFit.check_part(model, m["data"], c, id)
			check(probs.is_empty(), "%s em %s: %s" % [id, m["stem"], "; ".join(probs)])
			if probs.is_empty():
				ok += 1
		model.free()
	check_eq(ok, 55 * IDS.size(), "220 encaixes")


## Junto com as pecas do baixo da lateral que cabem no caminhao: nenhum elemento do neon cruza a peca.
func test_never_crosses_skirts_fenders_steps_ladders() -> void:
	var c := AccessoryCatalog.get_instance()
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	var near: Array[PartDef] = []
	for d in gs.all_parts():
		if String(d.slot) in NEIGHBOURS:
			near.append(d)
	check(near.size() >= 30, "%d pecas vizinhas" % near.size())
	for stem in SAMPLE:
		var data: Dictionary = TruckSockets.for_model("dekotora_truck_%s.glb" % stem)
		var body: String = String(data["body"])
		var cab: String = String(data["cab"])
		var model: Node3D = PartFit.load_model(TruckNode.MODEL_DIR + "dekotora_truck_%s.glb" % stem, body, cab)
		var boxes: Array[AABB] = []
		var reach := AABB()
		for id in IDS:
			for side in ["R", "L"]:
				var un: Node3D = c.attach(model, id, side)
				for mi in StripFit._meshes(un):
					if not UnderglowFit.is_floor_glow(mi):
						for b in UnderglowCheck.element_boxes(mi.mesh.get_faces(), PartFit.rel_xform(mi, model)):
							boxes.append(b)
							reach = b if reach.size == Vector3.ZERO else reach.merge(b)
				un.get_parent().remove_child(un)
				un.free()
		for d in near:
			if not PartRules.fits(d, body, cab):
				continue
			for side in (["R", "L"] if bool(c.entry(d.accessory_id).get("mirror_for_left", false)) else ["R"]):
				var pn: Node3D = c.attach(model, d.accessory_id, side)
				if pn == null:
					continue
				var tris: Array = []
				if PartFit.aabb_in(pn, model).intersects(reach):
					for mi in StripFit._meshes(pn):
						var t: Transform3D = PartFit.rel_xform(mi, model)
						var f: PackedVector3Array = mi.mesh.get_faces()
						for i in range(0, f.size(), 3):
							tris.append([t * f[i], t * f[i + 1], t * f[i + 2]])
				var n: int = UnderglowCheck.hits(tris, boxes)
				check(n == 0, "%s: %s (%s) cruza %d elementos do neon" % [stem, d.id, side, n])
				pn.get_parent().remove_child(pn)
				pn.free()
		model.free()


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


func _floor_mat(n: Node3D) -> ShaderMaterial:
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		if UnderglowFit.is_floor_glow(mi):
			return (mi as MeshInstance3D).get_active_material(0) as ShaderMaterial
	return null


## No caminhao de verdade: os 2 lados, luz no chao na cor da luz escolhida (neon e LED), padrao de pisca, quebrado apaga.
func test_light_colour_pattern_and_damage_in_the_truck() -> void:
	var pink: DecoLightDef = DecoLightDef.find("rosa")
	check(pink != null, "luz rosa existe")
	var t: TruckNode = _truck("base", "chata", ["underglow_tube", "skirt_neon_twin"], {"underglow_tube": {"neon": "rosa"}})
	var nodes: Array = t._acc_nodes.get("underglow_tube", [])
	check_eq(nodes.size(), 2, "um de cada lado")
	for n in nodes:
		var fm: ShaderMaterial = _floor_mat(n as Node3D)
		check(fm != null, "mancha de luz no chao (AccessoryGlow)")
		if fm != null and pink != null:
			var want: Color = (AccessoryMaterials.make(pink.lamp) as StandardMaterial3D).emission
			check((fm.get_shader_parameter("color") as Color).is_equal_approx(want), "chao na cor da luz rosa")
		var lit: bool = false
		for mi in (n as Node3D).find_children("*", "MeshInstance3D", true, false):
			var mat: Material = (mi as MeshInstance3D).get_active_material(0)
			lit = lit or (mat is ShaderMaterial and t._lamp_mats.values().has(mat))
		check(lit, "neon usa o material animado das luzes (padrao de pisca)")
	t.set_light_pattern("sequential")
	t.set_part_state("underglow_tube", "dent")
	for n in nodes:
		check(is_zero_approx((n as Node3D).rotation.x), "amassado nao gira a peca comprida rente ao chao")
	t.set_part_state("underglow_tube", "broken")
	for n in nodes:
		var fm2: ShaderMaterial = _floor_mat(n as Node3D)
		var vis: bool = false
		for mi in (n as Node3D).find_children("*", "MeshInstance3D", true, false):
			if UnderglowFit.is_floor_glow(mi):
				vis = (mi as MeshInstance3D).visible
		check(fm2 != null and not vis, "quebrado: o chao apaga")
	t.queue_free()
	var t2: TruckNode = _truck("canter", "canter", ["underglow_led"], {"underglow_led": {"led": "rosa"}})
	var n2: Array = t2._acc_nodes.get("underglow_led", [])
	check(n2.size() == 2, "LED nos 2 lados do Canter")
	if not n2.is_empty():
		var fm3: ShaderMaterial = _floor_mat(n2[0] as Node3D)
		check(fm3 != null and (fm3.get_shader_parameter("color") as Color).is_equal_approx(
				(AccessoryMaterials.make(pink.lamp) as StandardMaterial3D).emission), "LED com lente tambem pinta o chao")
	t2.queue_free()


## Loja e servidor: compra/instalacao no Canter e na cacamba; ocupa o lugar da peca de hoje (um neon de chao por vez).
func test_shop_and_server_rules() -> void:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.new_profile()
	gs.profile["money"] = 5000000
	gs.profile["fame"] = 900
	check(gs.buy(gs.part("underglow_tube")) and gs.install("underglow_tube"), "um neon instala")   # T-389: era o classico
	check(gs.buy(gs.part("underglow_twin")), "compra o neon de 2 linhas")
	check(gs.install("underglow_twin"), "instala")
	check_eq(gs.installed_id("underglow"), "underglow_twin", "um neon de chao por vez (o outro vai para a garagem)")
	check(gs.owns("underglow_tube"), "o outro continua comprado")
	check(not gs.buy(gs.part("underglow_neon_dx")), "o classico nao se compra mais (T-389)")
	check_eq(gs.refusal_reason("install", "underglow_twin"), "", "servidor aceita")
	check(gs.set_part_light("underglow_twin", "neon", "rosa"), "troca a cor da luz")
	check_eq(String(gs.part_style("underglow_twin").get("neon", "")), "rosa", "cor da luz guardada no estilo")
	var desc: Dictionary = gs.truck_descriptor()
	check(JSON.stringify(desc.get("parts", [])).contains("underglow_twin"), "vai no descritor (rede)")
	var no_room: Dictionary = {"model": "x", "sockets": {"side_skirts_r": {"anchor": [1.3, 1.0, 0.0], "runs": [[-1.0, -0.9]]}}}
	check(not UnderglowFit.has_room(no_room), "sem trecho livre = nao cabe")
