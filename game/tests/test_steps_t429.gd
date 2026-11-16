extends TestCase
## T-429 (decisao 5 da T-408): os 5 degraus classicos viraram pecas da oficina no encaixe `steps_r/l`, medido em cada
## caminhao (blender/scripts/lib/t429_steps.py; StepFit no jogo). Confere: encaixe nos 55 caminhoes jogaveis (a carreta
## guardada tambem tem), simetrico L/R e dentro dos limites; as 5 pecas com o modelo novo e a economia igual (preco,
## peso, durabilidade, destaque, fama); montadas nas 7 cabines (e em outras cargas) sem entrar na lataria, sem ficar no
## ar, sem cobrir zona protegida (roda, porta...) e sem cruzar as pecas vizinhas (escada, escapamento, saia, para-choque
## com abas, para-lama, neon de chao).

const IN_TREE := true
const T := preload("res://tests/test_part_overlap_scene_t373.gd")
const PF := preload("res://tests/test_part_fit.gd")
## peca -> [modelo novo, preco, peso, durabilidade, fama (destaque), fama exigida] (economia congelada: igual a antes)
const PARTS: Dictionary = {
	"kw_steps": ["step_t429_chrome", 14000, 60.0, 80.0, 10, 0],
	"kw_steps_led": ["step_t429_chrome_led", 18000, 63.0, 80.0, 12, 20],
	"step_lit_dx": ["step_t429_lit_dx", 16000, 40.0, 60.0, 12, 20],
	"step_metal": ["step_t429_metal", 4000, 35.0, 40.0, 4, 0],
	"step_metal_led": ["step_t429_metal_led", 7000, 38.0, 40.0, 6, 0],
}
## Caminhoes jogaveis sem degrau (motivo escrito). Nenhum: todos tem lugar.
const NO_STEPS: Dictionary = {}
const CABS: Array = [["base", "chata"], ["base", "jac"], ["base", "curta"], ["base", "americana"], ["base", "flat_wide"],
	["base", "flat_quad"], ["canter", "canter"]]
## outras cargas (o lugar muda com a saia/escapamento de cada carga)
const MORE: Array = [["dump", "curta"], ["tanker", "americana"], ["tarp", "jac"], ["leve", "flat_quad"], ["longo", "chata"],
	["pinkbox", "curta"], ["graneleira", "flat_wide"], ["alubox", "americana"]]
## vizinhas montadas junto (pares conferidos peca x peca)
const NEIGHBOURS: Array[String] = ["ladder_chrome", "stack_neon_twin", "skirt_chrome_rails", "fb_wrap_chrome", "fender_chrome_ribs",
	"underglow_tube"]


func _gs() -> Node:
	return Engine.get_main_loop().root.get_node("GameState")


func test_every_playable_truck_has_symmetric_steps() -> void:
	var n: int = 0
	for m in PF.models():
		var data: Dictionary = m["data"]
		var r: Dictionary = TruckSockets.socket(data, "steps_r")
		var l: Dictionary = TruckSockets.socket(data, "steps_l")
		if NO_STEPS.has(String(m["stem"])):
			check(r.is_empty(), "%s: sem degrau (%s)" % [m["stem"], NO_STEPS[m["stem"]]])
			continue
		check(not r.is_empty() and not l.is_empty(), "%s: degrau dos 2 lados" % m["stem"])
		if r.is_empty() or l.is_empty():
			continue
		n += 1
		check_eq(String(r.get("fit", "")), StepFit.FIT, "%s: fit step" % m["stem"])
		var ar: Array = r["anchor"]
		var al: Array = l["anchor"]
		check(absf(float(ar[0]) + float(al[0])) < 0.001 and absf(float(ar[1]) - float(al[1])) < 0.001
				and absf(float(ar[2]) - float(al[2])) < 0.001, "%s: L espelhado do R" % m["stem"])
		for k in ["len", "drop", "out"]:
			check(absf(float(r[k]) - float(l[k])) < 0.001, "%s: %s igual nos 2 lados" % [m["stem"], k])
		check(float(r["len"]) >= 0.199 and float(r["len"]) <= 0.70, "%s: comprimento %.2f" % [m["stem"], float(r["len"])])
		check(float(r["drop"]) >= 0.269 and float(r["drop"]) <= 0.361, "%s: altura %.2f" % [m["stem"], float(r["drop"])])
		var box: AABB = TruckSockets.aabb_of(r["box"])
		check(box.position.y >= 0.17, "%s: nada abaixo de 0,17 m (%.3f)" % [m["stem"], box.position.y])
		var cab: Dictionary = data["measure"]["cab"]
		check(box.end.x <= float(cab["half_w"]) + 0.25, "%s: sai no maximo 0,24 m da lateral" % m["stem"])
	check(n >= 55, "%d caminhoes com degrau (55 jogaveis + carreta)" % n)


func test_parts_use_new_models_and_keep_the_economy() -> void:
	var c: AccessoryCatalog = AccessoryCatalog.get_instance()
	for id in PARTS:
		var row: Array = PARTS[id]
		var d: PartDef = _gs().part(String(id))
		check(d != null, "%s existe" % id)
		if d == null:
			continue
		check_eq(d.accessory_id, String(row[0]), "%s: modelo da oficina" % id)
		check_eq([d.price, d.weight_kg, d.durability, d.fame, d.fame_required, String(d.slot)],
				[int(row[1]), float(row[2]), float(row[3]), int(row[4]), int(row[5]), "steps"], "%s: economia igual" % id)
		check(not RetiredParts.has(String(id)), "%s continua a venda" % id)
		var e: Dictionary = c.entry(d.accessory_id)
		check(StepFit.handles(e) and String(e.get("socket", "")) == "steps_r", "%s: encaixe medido" % id)
		check(int(e.get("triangles", 99999)) <= 4500 and (e["fit_warnings"] as Array).is_empty(), "%s: %d triangulos" % [id,
				int(e.get("triangles", 0))])
		check(ResourceLoader.exists(String(e.get("model", ""))), "%s: modelo existe" % id)
		check(ResourceLoader.exists("res://assets/ui/thumbs/parts/%s.png" % id), "%s: miniatura" % id)
	for led in [["step_metal_led", "step_metal"], ["kw_steps_led", "kw_steps"]]:
		var e: Dictionary = c.entry(_gs().part(String(led[0])).accessory_id)
		var base: Dictionary = c.entry(_gs().part(String(led[1])).accessory_id)
		check("deco_led" in (e.get("materials_used", []) as Array) and DecoStyle.is_deco(e), "%s: LED com cor da garagem" % led[0])
		check_eq(String(e.get("led_of", "")), String(base.get("id", "")), "%s: o aprovado + LED" % led[0])
	var dx: Dictionary = c.entry(_gs().part("step_lit_dx").accessory_id)
	check(String(dx.get("tier", "")) == "deluxe" and "lamp_cyan" in (dx.get("materials_used", []) as Array), "estribo deluxe iluminado")


## Mesma conta da garagem/loja: cabe em todo caminhao jogavel.
func test_parts_fit_every_playable_truck() -> void:
	for m in PF.models():
		if String(m["body"]) == "carreta":
			continue
		for id in PARTS:
			check(PartRules.fits(_gs().part(String(id)), String(m["body"]), String(m["cab"])), "%s cabe em %s" % [id, m["stem"]])


## Caixa, topo encostado e zonas (montagem por AABB, rapida) nos 56 caminhoes.
func test_steps_inside_their_box_everywhere() -> void:
	var c := AccessoryCatalog.new()
	c.reload()
	for m in PF.models():
		var model: Node3D = PartFit.load_model(m["path"], m["body"], m["cab"])
		for id in PARTS:
			var probs: Array[String] = PartFit.check_part(model, m["data"], c, String(PARTS[id][0]))
			check(probs.is_empty(), "%s em %s: %s" % [id, m["stem"], "; ".join(probs)])
		model.free()


func _check_on(body: String, cab: String) -> void:
	var t: TruckNode = T.make_truck(body, cab)
	var solid: PartOverlap.Solid = T.truck_solid(t)
	for id in PARTS:
		var d: PartDef = _gs().part(String(id))
		var defs: Array[PartDef] = [d]
		var f: PackedVector3Array = T.mount(t, defs)[String(id)]
		var where: String = "%s em %s/%s" % [id, cab, body]
		check(t.part_nodes(String(id)).size() == 2, "%s: os 2 lados" % where)
		var r: Dictionary = PartOverlap.against(f, solid)
		var why: String = T.judge(d, r, PartOverlap.zone_hits(t.sockets_data(), String(d.slot), f))
		check(why == "", "%s: %s" % [where, why])
		var boxes: Array = []
		for n in t.part_nodes(String(id)):
			boxes.append(PartFit.aabb_in(n as Node3D, t.model))
		if boxes.size() == 2:
			var a: AABB = boxes[0]
			var b: AABB = boxes[1]
			check(absf(a.get_center().x + b.get_center().x) < 0.01 and absf(a.size.z - b.size.z) < 0.005
					and absf(a.position.y - b.position.y) < 0.005, "%s: L e R simetricos" % where)
		T.unmount(t, defs)
	T.drop_truck(t)


func test_steps_touch_without_entering_7_cabs() -> void:
	for tc in CABS:
		_check_on(String(tc[0]), String(tc[1]))


func test_steps_on_other_cargos() -> void:
	for tc in MORE:
		_check_on(String(tc[0]), String(tc[1]))


## Degrau x pecas vizinhas (todas instaladas juntas: regra do T-211): nenhum par entra um no outro.
func test_steps_with_neighbours() -> void:
	for tc in CABS:
		var t: TruckNode = T.make_truck(String(tc[0]), String(tc[1]))
		var defs: Array[PartDef] = [_gs().part("kw_steps_led")]
		for nb in NEIGHBOURS:
			var nd: PartDef = _gs().part(nb)
			if nd != null and PartRules.fits(nd, String(tc[0]), String(tc[1])):
				defs.append(nd)
		var faces: Dictionary = T.mount(t, defs)
		var sf: PackedVector3Array = faces["kw_steps_led"]
		for nb in faces:
			if String(nb) == "kw_steps_led" or (faces[nb] as PackedVector3Array).is_empty():
				continue
			var p: Dictionary = PartOverlap.pair(sf, faces[nb])
			check(String(p.get("verdict", "")) != "enterrada", "degrau x %s em %s: %s" % [nb, tc[1], p.get("verdict", "")])
		T.unmount(t, defs)
		T.drop_truck(t)
