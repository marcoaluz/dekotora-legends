extends TestCase
## T-373 parte 2: teste que REPROVA sobreposicao invalida. Cada peca a venda e montada pelo jogo de verdade
## (TruckNode.apply_loadout) numa cabine (rodizio pelas 7; os para-choques sem abas tambem na HAYATE quad, onde ficavam
## soltos) e medida com PartOverlap: reprova "enterrada grave" (mais de 5 cm em 10+ pontos), "solta" (mais de 2 cm sem
## encostar em nada) e zona protegida coberta. Mais 20 montagens aleatorias (semente 373): par de pecas enterrado grave.
## KNOWN = defeitos conhecidos que ainda dependem de decisao do Marco ou de remodelagem (docs/AUDITORIA_PECAS.md, secao
## 6): o teste fica verde hoje e cada item tirado da lista passa a ser cobrado. Peca nova nunca entra na lista.
## Auditoria completa (todas as cabines, ~30 min): tools_dev/audit_parts_t373.gd.

const IN_TREE := true
const CABS: Array = [["chata", ""], ["jac", ""], ["curta", ""], ["americana", ""], ["flat_wide", ""], ["flat_quad", ""],
	["canter", "canter"]]
const BODY_PREF: Array = ["base", "graneleira", "tarp", "dump", "tanker", "alubox", "leve", "longo", "pinkbox"]
## id -> motivo. Pecas classicas (ponto fixo, tamanho de uma cabine so: decisao 1 do Marco), rodas (por cima da roda de
## fabrica, por projeto), neon de chao T-291 (decisao 2), e o que sobrou da parte 2 (AUDITORIA_PECAS 5.A, pendencias).
const KNOWN: Dictionary = {
	"fb_basic": "classica (decisao 1)", "kw_bumper": "classica (decisao 1)", "kw_grille": "classica (decisao 1)",
	"grille_frame_chrome": "classica (decisao 1)", "kw_steps": "classica (decisao 1)", "kw_steps_led": "classica (decisao 1)",
	"step_lit_dx": "classica (decisao 1)", "step_metal": "classica (decisao 1)", "step_metal_led": "classica (decisao 1)",
	"skirt_chrome": "classica (decisao 1)", "skirt_light_bar": "classica (decisao 1)", "side_bumper_dx": "classica (decisao 1)",
	"underglow_neon_dx": "classica (decisao 1)", "kw_exhaust_stacks": "classica (decisao 1)", "kw_visor": "classica (decisao 1)",
	"visor_basic": "classica (decisao 1)", "visor_gold_lights": "classica (decisao 1)",
	"hub_chrome": "roda por cima da de fabrica", "hub_chrome_pink": "roda por cima da de fabrica",
	"hub_gold": "roda por cima da de fabrica", "hub_steel_cyan": "roda por cima da de fabrica",
	"fumi_sport_rims": "roda por cima da de fabrica", "jac_steel_rims": "roda por cima da de fabrica",
	"underglow_dash": "neon de chao solto (decisao 2)", "underglow_led": "neon de chao solto (decisao 2)",
	"underglow_tube": "neon de chao solto (decisao 2)", "underglow_twin": "neon de chao solto (decisao 2)",
	"stack_j_amber": "escapamento ao lado da quina da carga na curta (3-4 cm; encaixe a medir de novo)",
	"stack_neon_twin": "escapamento ao lado da quina da carga na curta (3-4 cm; encaixe a medir de novo)",
	"stack_side_triple": "escapamento ao lado da quina da carga na curta (3-4 cm; encaixe a medir de novo)",
	"skirt_chrome_rails": "saia de trilhos solta 6 cm no Canter (SkirtFit; a medir de novo)",
	"grille_rad_chrome": "fundo da grade dentro do capo da americana (escondido; conferir no olho)",
}


static func _body_for(d: PartDef, cab: String, fixed: String) -> String:
	if fixed != "":
		return fixed if PartRules.fits(d, fixed, cab) else ""
	for b in BODY_PREF:
		if PartRules.fits(d, String(b), cab):
			return String(b)
	return ""


## [{part, body, cab}] do rodizio (deterministico).
static func plan() -> Array:
	var out: Array = []
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	var c := AccessoryCatalog.get_instance()
	var ids: Array = []
	for f in DirAccess.get_files_at("res://data/parts/"):
		if String(f).ends_with(".tres"):
			ids.append(String(f).get_basename())
	ids.sort()
	var i: int = 0
	for id in ids:
		var d: PartDef = gs.part(id)
		if d == null or RetiredParts.has(id) or d.factory_of != "":
			continue
		var cabs: Array = [CABS[i % CABS.size()]]
		i += 1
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
				out.append({"part": id, "body": body, "cab": String(cb[0]), "def": d})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["body"] + a["cab"] + a["part"] < b["body"] + b["cab"] + b["part"])
	return out


static func _is_part(n: Node) -> bool:
	return String(n.name).begins_with("acc_")


## Monta `defs` em `t` (TruckNode na arvore), devolve {id: faces} e solta os nos (free) depois de quem chamou medir.
static func mount(t: TruckNode, defs: Array[PartDef]) -> Dictionary:
	t.apply_loadout(defs, {})
	var out: Dictionary = {}
	for d in defs:
		out[String(d.id)] = PartOverlap.faces_of(t.part_nodes(String(d.id)), t.model)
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


func test_every_part_without_grave_overlap_or_floating() -> void:
	var key: String = ""
	var t: TruckNode = null
	var solid: PartOverlap.Solid = null
	var checked: int = 0
	var known_seen: Dictionary = {}
	for job in plan():
		var k: String = "%s:%s" % [job["body"], job["cab"]]
		if k != key:
			if t != null:
				drop_truck(t)
			t = make_truck(String(job["body"]), String(job["cab"]))
			key = k
		var defs: Array[PartDef] = [job["def"]]
		var faces: Dictionary = mount(t, defs)
		var f: PackedVector3Array = faces[job["part"]]
		var where: String = "%s em %s/%s" % [job["part"], job["cab"], job["body"]]
		if f.is_empty():
			check(false, "%s: nao montou" % where)
			unmount(t, defs)
			continue
		# lataria sem pecas (refeita quando o jogo esconde algo de fabrica: retrovisor, para-lama, para-choque de tras)
		var sk: String = "%s|%s|%s" % [k, t.get("_mirror_sides"), t.get("_fender_on")]
		if solid == null or not solid.has_meta("k") or String(solid.get_meta("k")) != sk or String(job["part"]).begins_with("rb_") \
				or String(job["part"]).begins_with("plate"):
			solid = PartOverlap.make_solid(PartOverlap.faces_of([t.model], t.model, _is_part))
			solid.set_meta("k", sk)
		var r: Dictionary = PartOverlap.against(f, solid)
		var wheel: bool = TruckWheels.is_wheel_part(AccessoryCatalog.get_instance().entry((job["def"] as PartDef).accessory_id))
		var zones: Array = PartOverlap.zone_hits(t.sockets_data(), String((job["def"] as PartDef).slot), f, wheel)
		var bad: bool = (r["verdict"] == "enterrada" and r["severity"] == "grave") or r["verdict"] == "solta" or not zones.is_empty()
		if KNOWN.has(job["part"]):
			known_seen[job["part"]] = true
		elif bad:
			check(false, "%s: %s %s (entra %.3f m em %d pontos, folga %.3f m, zonas %s)" % [where, r["verdict"], r["severity"],
					r["depth_max"], r["inside"], r["gap"], zones])
		unmount(t, defs)
		checked += 1
	if t != null:
		drop_truck(t)
	check(checked >= 250, "%d pecas conferidas" % checked)


func test_known_list_only_has_real_parts() -> void:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	for id in KNOWN:
		check(gs.part(id) != null and not RetiredParts.has(id), "%s da lista de excecoes existe e esta a venda" % id)


func test_hayate_low_bumpers_touch_the_nose() -> void:
	var t: TruckNode = make_truck("base", "flat_quad")
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	var solid: PartOverlap.Solid = PartOverlap.make_solid(PartOverlap.faces_of([t.model], t.model, _is_part))
	for id in ["fb_fan_plate", "fb_box_amber", "fb_deck_checker", "fb_smooth_chrome"]:
		var defs: Array[PartDef] = [gs.part(id)]
		var f: PackedVector3Array = mount(t, defs)[id]
		var r: Dictionary = PartOverlap.against(f, solid)
		check(float(r["gap"]) <= PartOverlap.GAP and r["verdict"] != "solta", "%s na HAYATE quad encosta (folga %.3f)" % [id, r["gap"]])
		check(float(t.part_nodes(id)[0].get_meta("part_snap", 0.0)) > 0.03, "%s recuou ate o nariz" % id)
		unmount(t, defs)
	drop_truck(t)


func test_random_loadouts_no_grave_pairs() -> void:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	var rng := RandomNumberGenerator.new()
	rng.seed = 373
	var by_slot: Dictionary = {}
	for f in DirAccess.get_files_at("res://data/parts/"):
		var d: PartDef = gs.part(String(f).get_basename()) if String(f).ends_with(".tres") else null
		if d == null or RetiredParts.has(String(d.id)) or KNOWN.has(String(d.id)):
			continue
		if not by_slot.has(String(d.slot)):
			by_slot[String(d.slot)] = []
		(by_slot[String(d.slot)] as Array).append(d)
	var slots: Array = by_slot.keys()
	slots.sort()
	for slot in slots:
		(by_slot[slot] as Array).sort_custom(func(a: PartDef, b: PartDef) -> bool: return String(a.id) < String(b.id))
	for i in 20:
		var cb: Array = CABS[rng.randi_range(0, CABS.size() - 1)]
		var body: String = "canter" if cb[1] == "canter" else String(["base", "leve", "longo", "pinkbox"][rng.randi_range(0, 3)])
		var installed: Dictionary = {}
		for slot in slots:
			var cands: Array = (by_slot[slot] as Array).filter(func(d: PartDef) -> bool: return PartRules.fits(d, body, String(cb[0]), installed))
			if cands.is_empty() or rng.randf() > 0.8:
				continue
			installed[slot] = String((cands[rng.randi_range(0, cands.size() - 1)] as PartDef).id)
			PartRules.drop_conflicts(installed, String(slot))
		PartRules.drop_dependents(installed, body, String(cb[0]))
		var defs: Array[PartDef] = []
		for s in installed:
			defs.append(gs.part(installed[s]))
		var t: TruckNode = make_truck(body, String(cb[0]))
		var faces: Dictionary = mount(t, defs)
		var ids: Array = faces.keys()
		for a in ids.size():
			for b in range(a + 1, ids.size()):
				var r: Dictionary = PartOverlap.pair(faces[ids[a]], faces[ids[b]])
				check(not (r["verdict"] == "enterrada" and r["severity"] == "grave"), "montagem %d (%s/%s): %s x %s entram %.3f m" % [
						i, cb[0], body, ids[a], ids[b], maxf(float(r["depth_max"]), float(r["cross_depth"]))])
		unmount(t, defs)
		drop_truck(t)
