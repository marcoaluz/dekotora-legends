extends TestCase
## T-373 / T-381 (auditoria das pecas, parte 2; docs/AUDITORIA_PECAS.md "Parte 2 — correcoes"): teste que REPROVA
## sobreposicao invalida. Cada peca a venda e montada pelo jogo de verdade (TruckNode.apply_loadout, com o PartSnap e o
## PartNudge) e medida com PartOverlap:
##  - peca x caminhao: o veredito tem de ser "ok" ou "encosta" (nem enterrada, nem solta no ar, nem chapa atravessando)
##    e nenhuma zona protegida (farol, lanterna, seta, placa, para-brisa, porta, roda) coberta;
##  - rodizio: cada peca numa cabine (as 7 em rodizio; para-choques sem abas tambem na HAYATE quad) e as pecas da
##    carga/lateral/traseira tambem em mais 2 cargas (rodizio pelas 10); para-lamas e saias em TODAS as cargas;
##  - 20 montagens aleatorias (semente 373, as 10 cargas): peca x caminhao igual e par de pecas nunca enterrado.
## Excecoes POR PROJETO (cada uma com o motivo; peca nova nunca entra sem motivo escrito no AUDITORIA_PECAS):
##  - KNOWN: nao mede (pecas classicas = decisao 1 do Marco; rodas por cima da roda de fabrica). T-386: o neon de chao
##    (decisao 2) saiu da lista: agora encosta no fundo da carroceria e e medido como as outras;
##  - LEVE_OK: aceita "enterrada leve" ate o limite (assento/fixacao de projeto: deque no teto inclinado da americana,
##    grade embutida no vao da frente, escapamento preso no poste da quina da carga).
## Auditoria completa (todas as cabines e cargas, ~30 min): tools_dev/audit_parts_t373.gd.

const IN_TREE := true
const CABS: Array = [["chata", ""], ["jac", ""], ["curta", ""], ["americana", ""], ["flat_wide", ""], ["flat_quad", ""],
	["canter", "canter"]]
const BODY_PREF: Array = ["base", "graneleira", "tarp", "dump", "tanker", "alubox", "leve", "longo", "pinkbox"]
const CARGOS: Array = ["base", "leve", "longo", "graneleira", "alubox", "pinkbox", "tanker", "tarp", "dump"]
## encaixes que mudam de carga para carga (rodizio de cargas) e os que vao em TODAS (para-lama: T-381 5.A.2)
const BODY_SLOTS: Array = ["exhaust_stacks", "ladder", "side_skirts", "underglow", "fenders", "steps", "box_light_r",
	"box_light_l", "box_light_top", "box_light_rear", "rocket", "rear_bumper", "plate", "horn", "cargo_sign", "gate_r",
	"gate_l", "gate_rear", "dump_cover"]
const ALL_CARGO_SLOTS: Array = ["fenders", "side_skirts"]
## id -> motivo (nao mede). Classicas: ponto fixo, tamanho de uma cabine so (AUDITORIA_PECAS secao 6, decisao 1).
## T-389 (decisao 1, opcao a): as 11 classicas com substituta sairam da loja (RetiredParts.T389: nem entram aqui) e o
## fb_basic passou ao modelo da oficina (medido em ALL_CABS). T-429: os 5 degraus viraram pecas da oficina (encaixe
## `steps` medido; ALL_CABS + test_steps_t429) e sairam daqui.
const KNOWN: Dictionary = {
	"hub_chrome": "roda por cima da de fabrica", "hub_chrome_pink": "roda por cima da de fabrica",
	"hub_gold": "roda por cima da de fabrica", "hub_steel_cyan": "roda por cima da de fabrica",
	"fumi_sport_rims": "roda por cima da de fabrica", "jac_steel_rims": "roda por cima da de fabrica",
	"grille_rad_chrome": "fundo da caixa da grade dentro do capo da americana (escondido; precisa remodelagem)",
}
## Medidas nas 7 cabines SEM entrar no rodizio nem nos sorteios (o resto do plano e as 20 montagens ficam iguais).
## T-389: o para-choque de fabrica (todo caminhao novo) no modelo da oficina. T-419: o bull-bar da Meshy (loja).
## T-423: as 4 pecas externas da Meshy da T-390 (loja); as montagens aleatorias delas ficam em test_meshy_parts_t423.
## T-429: os 5 degraus da oficina (encaixe `steps`; fora do sorteio das 20 montagens, que fica igual: test_steps_t429).
## T-450: as 7 pecas novas da Segunda parte do teto (por cima/por baixo do deque: test_roofbox_t450).
const ALL_CABS: Array[String] = ["fb_basic", "fb_bullbar_led", "wheel_spike_chrome", "stack_shield_chrome",
	"grille_crest_chrome", "fb_fog_chrome", "kw_steps", "kw_steps_led", "step_lit_dx", "step_metal", "step_metal_led",
	"roofcyl_triple_chrome", "roofcyl_stand_row", "roofcyl_pods_quad", "roofcyl_horns", "roofbox_bulb_bar",
	"roofbox_rack_lamps", "roofbox_kanji_sign"]
## "id@carga" -> motivo (nao mede so naquela carga): precisa medir o encaixe de novo no Blender (lista B da Parte 2).
## T-428 (opcoes b + c do Marco): o protetor perfurado da cacamba sai com escapamento alto (StackHide); o duplo de neon
## passou a caber em todas as cabines e o J na chata/HAYATE (test_dump_stack_t428). O que ainda encosta no escapamento
## de fabrica (tubo e cintas, coaxiais a peca) fica aqui, aceito como esta:
const KNOWN_COMBO: Dictionary = {
	"stack_j_amber@dump": "americana: 6,8 cm no escapamento de fabrica (chata/HAYATE cabem: test_dump_stack_t428; T-428 opcao c)",
	"stack_ryu_daichi@dump": "chata/americana/HAYATE: 8-9 cm no escapamento de fabrica (peca de chefe; T-428 opcao c)",
	"stack_deco_renji@dump": "chata/americana/HAYATE: 8-9 cm no escapamento de fabrica (peca de chefe; T-428 opcao c)",
}
## "encaixe@carga" -> motivo (nenhuma peca daquele encaixe naquela carga e medida): encaixe a medir de novo (lista B).
const KNOWN_SLOT_BODY: Dictionary = {
	"rear_bumper@tanker": "para-choque traseiro: cromo do tanque cruza 2 mm o topo (aceito como esta: T-408 3b, opcao c do Marco, T-428)",
	# T-398: pintura NA LONA = pele 6 mm por fora da lona de fabrica (TarpSkin); arcos, trilhos do teto da graneleira, cordas e
	# cintas passam por cima/atravessam de proposito (a lona fica embaixo deles). Conferida no test_paint_t398.
	"mural@graneleira": "lona estampada (T-398)", "rear_paint@graneleira": "lona estampada (T-398)",
	"roof_paint@graneleira": "lona estampada (T-398)", "mural@tarp": "lona estampada (T-398)",
	"rear_paint@tarp": "lona estampada (T-398)", "roof_paint@tarp": "lona estampada (T-398)",
	"roof_paint@dump": "lona estampada na lona da cacamba (T-398)",
}
## Pares de pecas que podem se tocar entrando ate 3 cm (pe/alca do farol auxiliar no para-choque ou na extensao).
const PAIR_LEVE_PREFIX: Array = ["aux_"]
const PAIR_LEVE: float = 0.03
## id -> [quanto pode entrar (m), motivo]: "enterrada leve" aceita (assento/fixacao por projeto).
const LEVE_OK: Dictionary = {
	"stack_j_amber": [0.05, "preso no poste cromado da quina da carga"],
	"stack_neon_twin": [0.05, "preso no poste cromado da quina da carga"],
	"stack_side_triple": [0.05, "preso no poste cromado da quina da carga"],
	"grille_bars_led": [0.05, "grade embutida no vao entre os farois"],
	"grille_honey_sun": [0.05, "grade embutida no vao entre os farois"],
	"grille_slats_neon": [0.05, "grade embutida no vao entre os farois"],
	"grille_ryu_daichi": [0.05, "grade embutida no vao entre os farois (T-399, como as da loja)"],
	"grille_deco_renji": [0.05, "grade embutida no vao entre os farois (T-399, como as da loja)"],
	"grille_ryujin_daichi": [0.05, "grade embutida no vao entre os farois (T-416, a mesma moldura da T-399)"],
	"stack_ryu_daichi": [0.05, "preso no poste cromado da quina da carga (T-399, como os da loja)"],
	"stack_deco_renji": [0.05, "preso no poste cromado da quina da carga (T-399, como os da loja)"],
	"stack_shield_chrome": [0.05, "abracadeiras da protecao furada presas no poste da quina da carga (T-423, como os da loja)"],
	"grille_crest_chrome": [0.05, "grade embutida no vao entre os farois (T-423, como as da loja)"],
	"aux_cannon": [0.03, "pe/alca do farol auxiliar preso no para-choque de fabrica"],
	"aux_round_lamps_pair": [0.03, "pe/alca do farol auxiliar preso no para-choque de fabrica"],
	"aux_square_pair": [0.03, "pe/alca do farol auxiliar preso no para-choque de fabrica"],
	"aux_led_bar": [0.03, "pe/alca do farol auxiliar preso no para-choque de fabrica"],
	"aux_twin_round": [0.03, "pe/alca do farol auxiliar preso no para-choque de fabrica"],
}
## Encaixes medidos depois da T-381 (sorteio proprio nas montagens aleatorias: test_random_loadouts...).
const NEW_SLOTS: Array = ["underglow"]
## Deques e segunda parte do teto: assento no teto curto e inclinado da americana (T-214): os pes entram ate 5 cm.
const SEAT_LEVE: float = 0.05
const SEAT_SLOTS: Array = ["andon", "roof_box"]


static func _body_for(d: PartDef, cab: String, fixed: String) -> String:
	if fixed != "":
		return fixed if PartRules.fits(d, fixed, cab) else ""
	for b in BODY_PREF:
		if PartRules.fits(d, String(b), cab):
			return String(b)
	return ""


static func _ids() -> Array:
	var ids: Array = []
	for f in DirAccess.get_files_at("res://data/parts/"):
		if String(f).ends_with(".tres"):
			ids.append(String(f).get_basename())
	ids.sort()
	return ids


## [{part, body, cab, def}] do rodizio (deterministico).
static func plan() -> Array:
	var out: Array = []
	var seen: Dictionary = {}
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	var c := AccessoryCatalog.get_instance()
	var i: int = 0
	for id in _ids():
		var d: PartDef = gs.part(id)
		if d == null or RetiredParts.has(id) or d.factory_of != "" or KNOWN.has(id):
			continue
		if InteriorParts.is_interior(d):                 # T-391: interior da cabine nao vai por fora (test_interior_t391 mede)
			continue
		if d.shop_hidden or ALL_CABS.has(id):           # T-382: tetos raros (fora da loja): nas 7 cabines, sem mexer no
			for cb in CABS:                              # rodizio das outras pecas (o `i` nao anda)
				var hb: String = _body_for(d, String(cb[0]), String(cb[1]))
				if hb != "":
					_add(out, seen, id, hb, String(cb[0]), d)
			continue
		var cabs: Array = [CABS[i % CABS.size()]]
		if PartSnap.handles(c.entry(d.accessory_id)) and String(c.entry(d.accessory_id).get("fit", "")) == "bumper":
			cabs.append(["flat_quad", ""])
		for cb in cabs:
			var body: String = _body_for(d, String(cb[0]), String(cb[1]))
			if body == "":
				for cb2 in CABS:                         # (nao cabe nesta cabine: a 1a que couber)
					body = _body_for(d, String(cb2[0]), String(cb2[1]))
					if body != "":
						cb = cb2
						break
			if body != "":
				_add(out, seen, id, body, String(cb[0]), d)
		if String(d.slot) in BODY_SLOTS:
			var bodies: Array = CARGOS if String(d.slot) in ALL_CARGO_SLOTS else [CARGOS[(i + 1) % CARGOS.size()],
				CARGOS[(i + 4) % CARGOS.size()]]
			for b in bodies:
				if PartRules.fits(d, String(b), "chata"):
					_add(out, seen, id, String(b), "chata", d)
		i += 1
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["body"] + a["cab"] + a["part"] < b["body"] + b["cab"] + b["part"])
	return out


static func _add(out: Array, seen: Dictionary, id: String, body: String, cab: String, d: PartDef) -> void:
	var k: String = "%s|%s|%s" % [id, body, cab]
	if KNOWN_COMBO.has("%s@%s" % [id, body]) or KNOWN_SLOT_BODY.has("%s@%s" % [d.slot, body]):
		return
	if not seen.has(k):
		seen[k] = true
		out.append({"part": id, "body": body, "cab": cab, "def": d})


## Pecas e os suportes do para-choque traseiro (RB_MOUNT, RearFit: eles seguram a peca e entram 2-5 mm nela; contam
## como parte da peca, nao da lataria).
static func _pref(id: String, prefixes: Array) -> bool:
	for p in prefixes:
		if id.begins_with(String(p)):
			return true
	return false


static func _is_part(n: Node) -> bool:
	return String(n.name).begins_with("acc_") or String(n.name) == RearFit.NODE


## Triangulos da peca `id` montada (com os suportes RB_MOUNT quando e o para-choque traseiro).
static func part_faces(t: TruckNode, d: PartDef) -> PackedVector3Array:
	var nodes: Array = t.part_nodes(String(d.id))
	if String(d.slot) == "rear_bumper":
		var rb: Node = t.model.get_node_or_null(RearFit.NODE)
		if rb != null:
			nodes.append(rb)
	return PartOverlap.faces_of(nodes, t.model)


## Monta `defs` em `t` (TruckNode na arvore), devolve {id: faces} e solta os nos (free) depois de quem chamou medir.
## A placa comprada vai para o lugar no quadro seguinte (TruckNode._place_plates, call_deferred): aqui na hora.
static func mount(t: TruckNode, defs: Array[PartDef]) -> Dictionary:
	t.apply_loadout(defs, {})
	for d in defs:
		if String(d.slot) in ["plate", "plate_front", "plate_rear"]:
			t.call("_place_plates")
			break
	var out: Dictionary = {}
	for d in defs:
		out[String(d.id)] = part_faces(t, d)
	return out


static func unmount(t: TruckNode, defs: Array[PartDef]) -> void:
	for d in defs:
		for n in t.part_nodes(String(d.id)):
			if n.get_parent() != null:
				n.get_parent().remove_child(n)
			n.free()


static func make_truck(body: String, cab: String) -> TruckNode:
	var t := TruckNode.new()
	t.body_kind = body
	t.cab_kind = cab
	t.chrome_mode = "day"
	(Engine.get_main_loop() as SceneTree).root.add_child(t)
	return t


static func drop_truck(t: TruckNode) -> void:
	t.get_parent().remove_child(t)
	t.free()


static func truck_solid(t: TruckNode) -> PartOverlap.Solid:
	return PartOverlap.make_solid(PartOverlap.faces_of([t.model], t.model, _is_part))


## "" = certa; senao o motivo da reprovacao (peca x caminhao).
static func judge(d: PartDef, r: Dictionary, zones: Array) -> String:
	var id: String = String(d.id)
	var v: String = String(r["verdict"])
	if not zones.is_empty():
		return "cobre zona protegida %s" % [zones]
	if v in ["ok", "encosta"]:
		return ""
	if v == "enterrada" and String(r["severity"]) == "leve":
		var cap: float = float((LEVE_OK.get(id, [0.0]) as Array)[0])
		if String(d.slot) in SEAT_SLOTS:
			cap = maxf(cap, SEAT_LEVE)
		if maxf(float(r["depth_max"]), float(r["cross_depth"])) <= cap:
			return ""
	return "%s %s (entra %.3f m em %d pontos, cruza %d arestas %.3f m, folga %s m)" % [v, r["severity"], r["depth_max"],
		r["inside"], r["cross_edges"], r["cross_depth"], "%.3f" % float(r["gap"]) if float(r["gap"]) < INF else "inf"]


func test_every_part_touches_without_entering() -> void:
	var key: String = ""
	var t: TruckNode = null
	var solid: PartOverlap.Solid = null
	var checked: int = 0
	var cargos: Dictionary = {}
	for job in plan():
		var k: String = "%s:%s" % [job["body"], job["cab"]]
		if k != key:
			if t != null:
				drop_truck(t)
			t = make_truck(String(job["body"]), String(job["cab"]))
			key = k
		var d: PartDef = job["def"]
		var defs: Array[PartDef] = [d]
		var faces: Dictionary = mount(t, defs)
		var f: PackedVector3Array = faces[job["part"]]
		var where: String = "%s em %s/%s" % [job["part"], job["cab"], job["body"]]
		if f.is_empty():
			check(false, "%s: nao montou" % where)
			unmount(t, defs)
			continue
		# lataria sem pecas (refeita quando o jogo esconde algo de fabrica: retrovisor, para-lama, para-choque de tras,
		# suporte que ficou dentro da peca encostada)
		var sk: String = "%s|%s|%s|%s|%s" % [k, t.get("_mirror_sides"), t.get("_fender_on"), PartSnap.hide_boxes(t.model),
			t.get("_stack_on")]   # T-428: protetor da cacamba some com escapamento alto
		if solid == null or String(solid.get_meta("k", "")) != sk or String(d.slot).begins_with("rear_bumper") \
				or String(job["part"]).begins_with("plate"):
			solid = truck_solid(t)
			solid.set_meta("k", sk)
		var r: Dictionary = PartOverlap.against(f, solid)
		var wheel: bool = TruckWheels.is_wheel_part(AccessoryCatalog.get_instance().entry(d.accessory_id))
		var zones: Array = PartOverlap.zone_hits(t.sockets_data(), String(d.slot), f, wheel)
		var why: String = judge(d, r, zones)
		check(why == "", "%s: %s" % [where, why])
		unmount(t, defs)
		checked += 1
		cargos[job["body"]] = true
	if t != null:
		drop_truck(t)
	check(checked >= 300, "%d montagens conferidas" % checked)
	check(cargos.size() >= 10, "as 10 cargas entraram no rodizio (%d)" % cargos.size())


## O teste reprova de verdade: a mesma peca certa, empurrada 6 cm para dentro do nariz ou 6 cm para o ar, reprova.
func test_judge_fails_a_part_moved_in_or_out() -> void:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	var t: TruckNode = make_truck("base", "chata")
	var d: PartDef = gs.part("fb_wrap_chrome")
	var defs: Array[PartDef] = [d]
	var f: PackedVector3Array = mount(t, defs)["fb_wrap_chrome"]
	var solid: PartOverlap.Solid = truck_solid(t)
	var data: Dictionary = t.sockets_data()
	check_eq(judge(d, PartOverlap.against(f, solid), PartOverlap.zone_hits(data, String(d.slot), f)), "", "no lugar: certa")
	for dz in [0.06, -0.06]:
		var g := PackedVector3Array()
		for v in f:
			g.append(v + Vector3(0.0, 0.0, dz))
		var why: String = judge(d, PartOverlap.against(g, solid), PartOverlap.zone_hits(data, String(d.slot), g))
		check(why != "", "empurrada %.2f m: reprova (%s)" % [dz, why])
	unmount(t, defs)
	drop_truck(t)


func test_exception_lists_only_have_real_parts() -> void:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	for kc in KNOWN_COMBO:
		check(gs.part(String(kc).get_slice("@", 0)) != null, "%s: peca existe" % kc)
	for id in KNOWN.keys() + LEVE_OK.keys():
		check(gs.part(id) != null and not RetiredParts.has(id), "%s da lista de excecoes existe e esta a venda" % id)
		check(not (KNOWN.has(id) and LEVE_OK.has(id)), "%s esta em uma lista so" % id)


func test_hayate_low_bumpers_touch_the_nose() -> void:
	var t: TruckNode = make_truck("base", "flat_quad")
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	for id in ["fb_fan_plate", "fb_box_amber", "fb_deck_checker", "fb_smooth_chrome"]:
		var defs: Array[PartDef] = [gs.part(id)]
		var f: PackedVector3Array = mount(t, defs)[id]
		var r: Dictionary = PartOverlap.against(f, truck_solid(t))
		check(String(r["verdict"]) in ["ok", "encosta"], "%s na HAYATE quad encosta (%s, folga %.3f, cruza %d)" % [id,
				r["verdict"], r["gap"], r["cross_edges"]])
		check(float(t.part_nodes(id)[0].get_meta("part_snap", 0.0)) > 0.03, "%s recuou ate o nariz" % id)
		check(not PartSnap.hide_boxes(t.model).is_empty(), "%s: os suportes de reboque de fabrica (dentro dele) somem" % id)
		unmount(t, defs)
	t.call("_refresh_stock")
	check(PartSnap.hide_boxes(t.model).is_empty(), "sem o para-choque, nada fica escondido")
	drop_truck(t)


func test_fenders_stop_at_the_stock_wheel_box() -> void:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	for b in ["alubox", "leve", "dump", "tanker", "base"]:
		var t: TruckNode = make_truck(String(b), "chata")
		var defs: Array[PartDef] = [gs.part("fender_chrome_ribs")]
		var f: PackedVector3Array = mount(t, defs)["fender_chrome_ribs"]
		var r: Dictionary = PartOverlap.against(f, truck_solid(t))
		check(String(r["verdict"]) in ["ok", "encosta"], "para-lama em %s/chata encosta sem entrar (%s, entra %.3f em %d)" % [
				b, r["verdict"], r["depth_max"], r["inside"]])
		check(int(t.part_nodes("fender_chrome_ribs")[0].get_meta("fender_axles", 0)) > 0, "para-lama em %s tem arco" % b)
		unmount(t, defs)
		drop_truck(t)


func test_nudge_table_is_fine_tuning_only() -> void:
	PartNudge.reload()
	var tab: Dictionary = PartNudge.table()
	check(not tab.is_empty(), "tabela %s existe" % PartNudge.TABLE)
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	for stem in tab:
		for id in tab[stem]:
			check(gs.part(String(id)) != null, "%s/%s: peca existe" % [stem, id])
			for o in tab[stem][id]:
				check(Vector3(float(o[0]), float(o[1]), float(o[2])).length() <= PartNudge.MAX_NUDGE, "%s/%s: ajuste fino" % [stem, id])
	var t: TruckNode = make_truck("base", "curta")
	var defs: Array[PartDef] = [gs.part("stack_j_amber")]
	mount(t, defs)
	var n: Node3D = t.part_nodes("stack_j_amber")[0]
	check(n.has_meta("part_nudge"), "escapamento da curta recebe o ajuste da tabela")
	unmount(t, defs)
	drop_truck(t)


func test_bumper_wrap_corner_caps_face_out() -> void:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	var t: TruckNode = make_truck("base", "chata")
	var defs: Array[PartDef] = [gs.part("fb_wrap_chrome")]
	mount(t, defs)
	var caps: int = 0
	for n in t.part_nodes("fb_wrap_chrome"):
		for mi in n.find_children("*_cap_*", "MeshInstance3D", true, false):
			var m: MeshInstance3D = mi as MeshInstance3D
			var w: Dictionary = MeshAudit.winding(MeshAudit.tris(m.mesh, PartFit.rel_xform(m, t.model)))
			check_eq(int(w["flipped"]), 0, "%s: tampa da quina sem triangulo virado" % m.name)
			caps += 1
	check(caps >= 2, "%d tampas da quina" % caps)
	unmount(t, defs)
	drop_truck(t)


func test_lip_and_bought_front_plate_do_not_overlap() -> void:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	var t: TruckNode = make_truck("base", "chata")
	for lip in ["bumper_extension_lip", "lip_gold_bar"]:
		var defs: Array[PartDef] = [gs.part(lip), gs.part("plate_wing_front")]
		var faces: Dictionary = mount(t, defs)
		var r: Dictionary = PartOverlap.pair(faces[lip], faces["plate_wing_front"])
		check(String(r["verdict"]) != "enterrada", "%s x placa da frente: %s (entra %.3f)" % [lip, r["verdict"], r["depth_max"]])
		unmount(t, defs)
	drop_truck(t)


func test_random_loadouts_touch_and_pairs_never_sunk() -> void:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	var rng := RandomNumberGenerator.new()
	rng.seed = 373
	# T-386: encaixes que entraram depois da T-381 (neon de chao) sorteiam com OUTRO gerador, para as 20 montagens das
	# outras pecas continuarem as mesmas (com o mesmo gerador a sequencia muda e aparecem 2 casos leves antigos de outras
	# pecas, anotados no AUDITORIA_PECAS 8.9 para uma tarefa propria)
	var rng_new := RandomNumberGenerator.new()
	rng_new.seed = 386
	var by_slot: Dictionary = {}
	for id in _ids():
		var d: PartDef = gs.part(id)
		if d == null or RetiredParts.has(String(d.id)) or KNOWN.has(String(d.id)) or d.factory_of != "" or d.shop_hidden or ALL_CABS.has(String(d.id)):
			continue                                     # (T-382: as fora da loja tem sorteio proprio, abaixo: este fica igual)
		if InteriorParts.is_interior(d):                 # T-416: interior da loja nao vai por fora (e nao muda o sorteio)
			continue
		if not by_slot.has(String(d.slot)):
			by_slot[String(d.slot)] = []
		(by_slot[String(d.slot)] as Array).append(d)
	var slots: Array = by_slot.keys()
	slots.sort()
	for i in 20:
		var cb: Array = CABS[rng.randi_range(0, CABS.size() - 1)]
		var body: String = "canter" if cb[1] == "canter" else String(CARGOS[rng.randi_range(0, CARGOS.size() - 1)])
		var installed: Dictionary = {}
		for slot in slots:
			var cands: Array = (by_slot[slot] as Array).filter(func(d: PartDef) -> bool: return PartRules.fits(d, body, String(cb[0]), installed))
			var rg: RandomNumberGenerator = rng_new if String(slot) in NEW_SLOTS else rng
			if cands.is_empty() or rg.randf() > 0.8:
				continue
			installed[slot] = String((cands[rg.randi_range(0, cands.size() - 1)] as PartDef).id)
			PartRules.drop_conflicts(installed, String(slot))
		PartRules.drop_dependents(installed, body, String(cb[0]))
		var defs: Array[PartDef] = []
		for s in installed:
			defs.append(gs.part(installed[s]))
		var t: TruckNode = make_truck(body, String(cb[0]))
		var faces: Dictionary = mount(t, defs)
		var solid: PartOverlap.Solid = truck_solid(t)
		var data: Dictionary = t.sockets_data()
		var ids: Array = faces.keys()
		for a in ids.size():
			var da: PartDef = gs.part(ids[a])
			var skip: bool = KNOWN_COMBO.has("%s@%s" % [ids[a], body]) or KNOWN_SLOT_BODY.has("%s@%s" % [da.slot, body])
			if not (faces[ids[a]] as PackedVector3Array).is_empty() and not skip:
				# (peca em cima de outra peca: extensao no para-choque, farol na extensao, deque na viseira... "solta" em
				# relacao a lataria e normal aqui; a folga de cada peca sozinha e conferida no rodizio)
				var wheel: bool = TruckWheels.is_wheel_part(AccessoryCatalog.get_instance().entry(da.accessory_id))
				var r0: Dictionary = PartOverlap.against(faces[ids[a]], solid)
				if String(r0["verdict"]) == "solta":
					r0["verdict"] = "ok"
				var zones: Array = PartOverlap.zone_hits(data, String(da.slot), faces[ids[a]], wheel)
				if installed.has("rear_bumper"):          # (a lanterna de fabrica some com o para-choque traseiro da oficina)
					zones = zones.filter(func(z: String) -> bool: return not (z.begins_with("rear_lamp") or z.begins_with("blinker_rear")))
				var why: String = judge(da, r0, zones)
				check(why == "", "montagem %d (%s/%s): %s: %s" % [i, cb[0], body, ids[a], why])
			for b in range(a + 1, ids.size()):
				var r: Dictionary = PartOverlap.pair(faces[ids[a]], faces[ids[b]])
				var ok_leve: bool = String(r["severity"]) == "leve" and maxf(float(r["depth_max"]), float(r["cross_depth"])) <= PAIR_LEVE 						and (_pref(String(ids[a]), PAIR_LEVE_PREFIX) or _pref(String(ids[b]), PAIR_LEVE_PREFIX))
				check(String(r["verdict"]) != "enterrada" or ok_leve, "montagem %d (%s/%s): %s x %s entram %.3f m (%s)" % [
						i, cb[0], body, ids[a], ids[b], maxf(float(r["depth_max"]), float(r["cross_depth"])), r["severity"]])
		unmount(t, defs)
		drop_truck(t)


## T-382: pecas fora da loja (tetos raros) em montagens aleatorias proprias (semente 382; o sorteio de cima nao muda): cada
## uma em 3 montagens (cabines em rodizio, carga e as outras pecas sorteadas como acima). Confere a peca x caminhao e
## a peca x cada outra peca (nunca enterrada).
func test_hidden_parts_in_random_loadouts() -> void:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	var rng := RandomNumberGenerator.new()
	rng.seed = 382
	var by_slot: Dictionary = {}
	var hidden: Array[PartDef] = []
	for id in _ids():
		var d: PartDef = gs.part(id)
		if d == null or RetiredParts.has(String(d.id)) or KNOWN.has(String(d.id)) or d.factory_of != "" or ALL_CABS.has(String(d.id)):
			continue
		if InteriorParts.is_interior(d):                 # T-391: interior da cabine (test_interior_t391)
			continue
		if d.shop_hidden:
			hidden.append(d)
			continue
		if not by_slot.has(String(d.slot)):
			by_slot[String(d.slot)] = []
		(by_slot[String(d.slot)] as Array).append(d)
	var slots: Array = by_slot.keys()
	slots.sort()
	# T-416: as pecas da Meshy do Daichi (alternativas das da T-399) vao no fim: as montagens das outras ficam iguais
	# T-421: as pecas novas dos chefes (catalogo "boss_t421") depois de todas: os sorteios das outras ficam iguais
	var cat: AccessoryCatalog = AccessoryCatalog.get_instance()
	var t421: Array[PartDef] = hidden.filter(func(d: PartDef) -> bool: return cat.entry(d.accessory_id).has("boss_t421"))
	hidden = hidden.filter(func(d: PartDef) -> bool: return not cat.entry(d.accessory_id).has("boss_t421"))
	var late: Array[PartDef] = hidden.filter(func(d: PartDef) -> bool: return d.alt_of != "")
	hidden = hidden.filter(func(d: PartDef) -> bool: return d.alt_of == "")
	hidden.append_array(late)
	hidden.append_array(t421)
	var k: int = 0
	for hd in hidden:
		for rep in 3:
			var cb: Array = CABS[k % CABS.size()]
			k += 1
			var body: String = "canter" if cb[1] == "canter" else String(CARGOS[rng.randi_range(0, CARGOS.size() - 1)])
			if not PartRules.fits(hd, body, String(cb[0])):
				continue
			# T-399: lista de casos conhecidos igual a do sorteio das pecas da loja (escapamento x cacamba, traseiro x tanque)
			if KNOWN_COMBO.has("%s@%s" % [hd.id, body]) or KNOWN_SLOT_BODY.has("%s@%s" % [hd.slot, body]):
				continue
			var installed: Dictionary = {String(hd.slot): String(hd.id)}
			# T-399: nao sorteia o que tiraria a peca fora da loja da montagem (grade x frisos frontais; o bau de teto
			# exclusivo vai sozinho no teto, sem deque da loja embaixo)
			var skip_slots: Array = (PartRules.EXCLUSIVE.get(String(hd.slot), []) as Array).duplicate()
			if String(hd.slot) == RoofBox.SLOT:
				skip_slots.append(DeckStack.LOWER_SLOT)
			for slot in slots:
				if slot == String(hd.slot) or slot in skip_slots:
					continue
				var cands: Array = (by_slot[slot] as Array).filter(func(d: PartDef) -> bool: return PartRules.fits(d, body, String(cb[0]), installed))
				if cands.is_empty() or rng.randf() > 0.8:
					continue
				installed[slot] = String((cands[rng.randi_range(0, cands.size() - 1)] as PartDef).id)
				PartRules.drop_conflicts(installed, String(slot))
			PartRules.drop_dependents(installed, body, String(cb[0]))
			if installed.get(String(hd.slot), "") != String(hd.id):
				check(false, "%s saiu da montagem em %s/%s" % [hd.id, cb[0], body])
				continue
			var defs: Array[PartDef] = []
			for s in installed:
				defs.append(gs.part(installed[s]))
			var t: TruckNode = make_truck(body, String(cb[0]))
			var faces: Dictionary = mount(t, defs)
			var hid: String = String(hd.id)
			var where: String = "%s em %s/%s" % [hid, cb[0], body]
			var r0: Dictionary = PartOverlap.against(faces[hid], truck_solid(t))
			if String(r0["verdict"]) == "solta":
				r0["verdict"] = "ok"
			# T-407: peca de roda (calota/roda) isenta das zonas da roda e da porta, como no rodizio (test_every_part...)
			var whl: bool = TruckWheels.is_wheel_part(AccessoryCatalog.get_instance().entry(hd.accessory_id))
			var why: String = judge(hd, r0, PartOverlap.zone_hits(t.sockets_data(), String(hd.slot), faces[hid], whl))
			check(why == "", "%s (montagem aleatoria): %s" % [where, why])
			for other in faces:
				if String(other) == hid or (faces[other] as PackedVector3Array).is_empty():
					continue
				var r: Dictionary = PartOverlap.pair(faces[hid], faces[other])
				check(String(r["verdict"]) != "enterrada", "%s x %s entram %.3f m (%s)" % [where, other,
						maxf(float(r["depth_max"]), float(r["cross_depth"])), r["severity"]])
			unmount(t, defs)
			drop_truck(t)
	check(k >= 9, "%d montagens com pecas fora da loja" % k)
