extends TestCase
## T-423: as pecas externas da Meshy da T-390 viram pecas da LOJA (modelos em blender/scripts/build_t423_parts.py,
## dados em tools/gen_t423_data.py):
##  - aro cromado de ponteira (calotas/rodas, pipeline da T-407), chamine com protecao furada (escapamento, fit "stack"),
##    grade do brasao cromado (grade, fit "grille", relevo de 9 cm), para-choque de neblina cromado (fit "bumper");
##  - loja: raridade incomum, preco/Destaque/fama minima na faixa "incomum" do mesmo encaixe (economia congelada:
##    PROPOSTA para o Marco), textos pt-BR/en sem exclamacao;
##  - malha: LOD0 <= 4.500 triangulos de verdade por peca (por roda no aro), LOD1 menor, sem triangulo degenerado,
##    texturas <= 1024, materiais do jogo (cromo, luz ambar) e a textura da Meshy (t407_/t423_);
##  - encaixe medido (regra do prompt 17) nas 7 cabines: PartFit sem problema, encosta sem entrar nem ficar solta
##    (PartOverlap) e nenhuma zona protegida coberta; o escapamento tambem em todas as cargas da chata;
##  - montagens aleatorias proprias (semente 423): cada peca com as outras pecas da loja sorteadas, par nunca enterrado;
##  - peso no APK dentro do limite.

const IN_TREE := true
const OV := preload("res://tests/test_part_overlap_scene_t373.gd")
const IDS: Array[String] = ["wheel_spike_chrome", "stack_shield_chrome", "grille_crest_chrome", "fb_fog_chrome"]
## faixa "incomum" de cada encaixe na loja (hub_star_gold/hub_led_ring, stack_j_amber/stack_neon_twin,
## grille_honey_sun/grille_panel_*, fb_fan_*/fb_bullbar_led)
const PRICE: Dictionary = {"hubcaps": [24000, 26000], "exhaust_stacks": [30000, 30000], "grille": [20000, 22000],
	"front_bumper": [26000, 32000]}
const MAX_TRIS: int = 4500
const MAX_TEX: int = 1024
const WANT_MATS: Dictionary = {"wheel_spike_chrome": ["chrome", "t407_wheel_spike_chrome"],
	"stack_shield_chrome": ["chrome", "t423_stack_shield_chrome"], "grille_crest_chrome": ["chrome", "t423_grille_crest_chrome"],
	"fb_fog_chrome": ["chrome", "lamp_amber", "t423_fb_fog_chrome"]}
const DIR := "res://assets/vehicles/dekotora/accessories/meshy_t423/"
const APK_BUDGET: int = int(3.0 * 1024 * 1024)


func _gs() -> Node:
	return Engine.get_main_loop().root.get_node("GameState")


func _cat() -> AccessoryCatalog:
	return AccessoryCatalog.get_instance()


static func _tris(n: Node) -> Array:
	var tris: Array = []
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		if m.mesh != null:
			tris.append_array(MeshAudit.tris(m.mesh, PartFit.rel_xform(m, n)))
	return tris


static func _mats(n: Node) -> Array[Material]:
	var out: Array[Material] = []
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		for s in (m.mesh.get_surface_count() if m.mesh != null else 0):
			out.append(m.mesh.surface_get_material(s))
	return out


# ------------------------------------------------------------------------------------------------ loja e dados

func test_shop_parts_data() -> void:
	var gs: Node = _gs()
	PartUnlocks.leave_editor()
	var shop: Array = gs.all_parts().map(func(x: PartDef) -> String: return String(x.id))
	var tx: Dictionary = {}
	for lang in ["pt-BR", "en"]:
		tx[lang] = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/%s.json" % lang))
	var old_money: Variant = gs.profile.get("money", 0)
	gs.profile["money"] = 999999999
	for id in IDS:
		var d: PartDef = gs.part(id)
		check(d != null, "%s carrega" % id)
		if d == null:
			continue
		check(id in shop, "%s aparece na loja" % id)
		check(not d.shop_hidden and String(d.unlock_flag) == "" and d.rival_exclusive == "", "%s: peca da loja, de todos" % id)
		check(d.reward_of == "" and d.factory_of == "" and d.alt_of == "", "%s: sem premio, fabrica nem alternativa" % id)
		check_eq(String(d.rarity), "incomum", "%s incomum" % id)
		var pr: Array = PRICE[String(d.slot)]
		check(d.price >= int(pr[0]) and d.price <= int(pr[1]), "%s: preco %d na faixa incomum do encaixe %s" % [id, d.price, d.slot])
		check(d.fame >= 14 and d.fame <= 20 and d.fame_min == 20, "%s: Destaque/fama minima da faixa" % id)
		check(d.weight_kg > 0.0 and d.durability > 0.0, "%s: peso e durabilidade" % id)
		if not gs.owns(id):
			check(gs.can_buy(d) == "", "%s se compra: %s" % [id, gs.can_buy(d)])
		var e: Dictionary = _cat().entry(d.accessory_id)
		check(not e.is_empty() and String(e.get("t423", "")) == "meshy", "%s no catalogo (t423)" % id)
		check(not bool(e.get("rare", true)), "%s entra nas tabelas da loja" % id)
		check(ResourceLoader.exists(String(e.get("model", ""))), "%s: modelo existe" % id)
		if e.has("model_lod"):
			check(ResourceLoader.exists(String(e["model_lod"])) and float(e.get("lod_m", 0.0)) >= 10.0, "%s: LOD1 e distancia" % id)
		check(String(e.get("license", "")).contains("Meshy"), "%s: licenca registrada" % id)
		check((e.get("fit_warnings", []) as Array).is_empty(), "%s sem aviso" % id)
		for lang in ["pt-BR", "en"]:
			for k in ["part." + id, "part.%s.desc" % id]:
				var t: String = String((tx[lang] as Dictionary).get(k, ""))
				check(t != "" and not t.contains("!"), "%s: texto %s" % [lang, k])
	gs.profile["money"] = old_money
	check(TruckWheels.is_wheel_part(_cat().entry("wheel_spike_chrome")), "aro: peca de roda (filha do pneu)")
	check_eq(Array(gs.part("grille_crest_chrome").fit_cabs), ["chata", "jac", "curta", "canter"], "grade da familia japonesa (como a colmeia)")


# ------------------------------------------------------------------------------------------------ malha

func test_triangles_lod_textures_materials() -> void:
	for id in IDS:
		var e: Dictionary = _cat().entry(id)
		var n: Node3D = _cat().instantiate(id)
		var t0: Array = _tris(n)
		var per: int = 6 if id == "wheel_spike_chrome" else 1
		check(t0.size() > 1000 and t0.size() <= MAX_TRIS, "%s: LOD0 %d triangulos (<= %d de verdade)" % [id, t0.size(), MAX_TRIS])
		check(absi(int(e["triangles"]) - t0.size() * per) <= t0.size() * per / 200 + 3, "%s: catalogo = LOD0 (%d)" % [id, int(e["triangles"])])
		check_eq(int(MeshAudit.winding(t0)["degenerate"]), 0, "%s LOD0 sem triangulo degenerado" % id)
		var names: Dictionary = {}
		var all_mats: Array[Material] = _mats(n)
		var lod: Node3D = null
		if e.has("model_lod"):
			lod = (load(String(e["model_lod"])) as PackedScene).instantiate() as Node3D
			var t1: Array = _tris(lod)
			check(t1.size() > 100 and t1.size() * 2 <= t0.size() + 200, "%s: LOD1 %d triangulos (metade do LOD0)" % [id, t1.size()])
			check_eq(int(MeshAudit.winding(t1)["degenerate"]), 0, "%s LOD1 sem triangulo degenerado" % id)
			all_mats.append_array(_mats(lod))
		for m in all_mats:
			check(m != null, "%s: material" % id)
			if m == null:
				continue
			names[m.resource_name] = true
			check(m.resource_name in e.get("materials_used", []), "%s: material %s no catalogo" % [id, m.resource_name])
			if m is StandardMaterial3D:
				var sm: StandardMaterial3D = m as StandardMaterial3D
				for tex in [sm.albedo_texture, sm.orm_texture, sm.normal_texture, sm.metallic_texture, sm.roughness_texture,
						sm.emission_texture]:
					if tex != null:
						check((tex as Texture2D).get_width() <= MAX_TEX and (tex as Texture2D).get_height() <= MAX_TEX,
							"%s: textura %s <= %d" % [id, (tex as Texture2D).get_size(), MAX_TEX])
				check(sm.emission_texture == null, "%s: emissao da Meshy descartada" % id)
		for want in WANT_MATS[id]:
			check(names.has(want), "%s: tem %s" % [id, want])
		check(PartLights.has_lights(e) == (id == "fb_fog_chrome"), "%s: luz so no para-choque (farois de neblina)" % id)
		n.free()
		if lod != null:
			lod.free()
	var fb: Node3D = _cat().instantiate("fb_fog_chrome")
	check(fb.find_child("SIGNAL_L*", true, false) != null and fb.find_child("SIGNAL_R*", true, false) != null, "para-choque: pontos da seta")
	var groups: Dictionary = {}
	for mi in fb.find_children("*", "MeshInstance3D", true, false):
		for g in ["TOP_", "MID_", "BOT_"]:
			if String(mi.name).contains(g):
				groups[g] = true
	check_eq(groups.size(), 3, "para-choque: faixas TOP/MID/BOT")
	fb.free()


# ------------------------------------------------------------------------------------------------ encaixe (prompt 17)

static func _body_for(d: PartDef, cab: String, fixed: String) -> String:
	if fixed != "":
		return fixed if PartRules.fits(d, fixed, cab) else ""
	for b in OV.BODY_PREF:
		if PartRules.fits(d, String(b), cab):
			return String(b)
	return ""


func _judge_on(t: TruckNode, d: PartDef, c: AccessoryCatalog, where: String) -> void:
	var id: String = String(d.id)
	var probs: Array[String] = PartFit.check_part(t.model, t.sockets_data(), c, id)
	check(probs.is_empty(), "%s: %s" % [where, "; ".join(probs)])
	var defs: Array[PartDef] = [d]
	var faces: Dictionary = OV.mount(t, defs)
	var f: PackedVector3Array = faces[id]
	check(not f.is_empty(), "%s: montou" % where)
	if not f.is_empty():
		var r: Dictionary = PartOverlap.against(f, OV.truck_solid(t))
		var wheel: bool = TruckWheels.is_wheel_part(_cat().entry(d.accessory_id))
		var zones: Array = PartOverlap.zone_hits(t.sockets_data(), String(d.slot), f, wheel)
		var why: String = OV.judge(d, r, zones)
		if why != "":
			print("T423_FIT ", where, " ", r, " ", zones)
		check(why == "", "%s: %s" % [where, why])
	OV.unmount(t, defs)


func test_fit_seven_cabs() -> void:
	var gs: Node = _gs()
	var c := AccessoryCatalog.new()
	c.reload()
	var checked: int = 0
	for cb in OV.CABS:
		var cab: String = String(cb[0])
		for id in IDS:
			var d: PartDef = gs.part(id)
			var body: String = _body_for(d, cab, String(cb[1]))
			if body == "":
				check(id == "grille_crest_chrome", "%s cabe em %s" % [id, cab])
				continue
			var t: TruckNode = OV.make_truck(body, cab)
			_judge_on(t, d, c, "%s em %s/%s" % [id, cab, body])
			OV.drop_truck(t)
			checked += 1
	check(checked >= 25, "%d montagens nas 7 cabines" % checked)


## Escapamento: fica entre a cabine e a carga, que muda de carga para carga (como o rodizio do test_part_overlap).
func test_stack_every_cargo() -> void:
	var gs: Node = _gs()
	var c := AccessoryCatalog.new()
	c.reload()
	var d: PartDef = gs.part("stack_shield_chrome")
	var n: int = 0
	for b in OV.CARGOS:
		if not PartRules.fits(d, String(b), "chata") or OV.KNOWN_SLOT_BODY.has("exhaust_stacks@%s" % b):
			continue
		var t: TruckNode = OV.make_truck(String(b), "chata")
		_judge_on(t, d, c, "stack_shield_chrome em chata/%s" % b)
		OV.drop_truck(t)
		n += 1
	check(n >= 8, "%d cargas" % n)


## Montagens aleatorias proprias (semente 423, nao mexe no sorteio do test_part_overlap): cada peca nova com as outras
## pecas da loja sorteadas por encaixe; peca nova x caminhao e x cada outra peca (nunca enterrada).
func test_random_loadouts_with_shop_parts() -> void:
	var gs: Node = _gs()
	var rng := RandomNumberGenerator.new()
	rng.seed = 423
	var by_slot: Dictionary = {}
	for id in OV._ids():
		var d: PartDef = gs.part(id)
		if d == null or RetiredParts.has(id) or OV.KNOWN.has(id) or d.factory_of != "" or d.shop_hidden or id in IDS:
			continue
		if InteriorParts.is_interior(d):
			continue
		if not by_slot.has(String(d.slot)):
			by_slot[String(d.slot)] = []
		(by_slot[String(d.slot)] as Array).append(d)
	var slots: Array = by_slot.keys()
	slots.sort()
	var k: int = 0
	for nd in IDS:
		var hd: PartDef = gs.part(nd)
		for rep in 3:
			var cb: Array = OV.CABS[k % OV.CABS.size()]
			k += 1
			var body: String = "canter" if cb[1] == "canter" else String(OV.CARGOS[rng.randi_range(0, OV.CARGOS.size() - 1)])
			if not PartRules.fits(hd, body, String(cb[0])) or OV.KNOWN_SLOT_BODY.has("%s@%s" % [hd.slot, body]):
				continue
			var installed: Dictionary = {String(hd.slot): nd}
			var skip_slots: Array = (PartRules.EXCLUSIVE.get(String(hd.slot), []) as Array)
			for slot in slots:
				if slot == String(hd.slot) or slot in skip_slots:
					continue
				var cands: Array = (by_slot[slot] as Array).filter(func(d: PartDef) -> bool: return PartRules.fits(d, body, String(cb[0]), installed))
				if cands.is_empty() or rng.randf() > 0.8:
					continue
				installed[slot] = String((cands[rng.randi_range(0, cands.size() - 1)] as PartDef).id)
				PartRules.drop_conflicts(installed, String(slot))
			PartRules.drop_dependents(installed, body, String(cb[0]))
			if installed.get(String(hd.slot), "") != nd:
				check(false, "%s saiu da montagem em %s/%s" % [nd, cb[0], body])
				continue
			var defs: Array[PartDef] = []
			for s in installed:
				defs.append(gs.part(installed[s]))
			var t: TruckNode = OV.make_truck(body, String(cb[0]))
			var faces: Dictionary = OV.mount(t, defs)
			var where: String = "%s em %s/%s (montagem %d)" % [nd, cb[0], body, k]
			var r0: Dictionary = PartOverlap.against(faces[nd], OV.truck_solid(t))
			if String(r0["verdict"]) == "solta":
				r0["verdict"] = "ok"                 # (em cima de outra peca: a folga sozinha e medida acima)
			var whl: bool = TruckWheels.is_wheel_part(_cat().entry(nd))
			var zones: Array = PartOverlap.zone_hits(t.sockets_data(), String(hd.slot), faces[nd], whl)
			if installed.has("rear_bumper"):
				zones = zones.filter(func(z: String) -> bool: return not (z.begins_with("rear_lamp") or z.begins_with("blinker_rear")))
			var why: String = OV.judge(hd, r0, zones)
			check(why == "", "%s: %s" % [where, why])
			for other in faces:
				if String(other) == nd or (faces[other] as PackedVector3Array).is_empty():
					continue
				var r: Dictionary = PartOverlap.pair(faces[nd], faces[other])
				var leve_aux: bool = String(other).begins_with("aux_") and String(r["severity"]) == "leve" \
						and maxf(float(r["depth_max"]), float(r["cross_depth"])) <= OV.PAIR_LEVE
				check(String(r["verdict"]) != "enterrada" or leve_aux, "%s x %s entram %.3f m (%s)" % [where, other,
						maxf(float(r["depth_max"]), float(r["cross_depth"])), r["severity"]])
			OV.unmount(t, defs)
			OV.drop_truck(t)
	check(k >= 12, "%d montagens" % k)


## Placa da frente comprada (PlateFit.front_clear) na frente do para-choque novo, nas 7 cabines: nunca enterrada.
func test_front_plates_on_the_bumper() -> void:
	var gs: Node = _gs()
	var plates: Array[String] = ["plate_bulbs_front", "plate_chrome_front", "plate_led_front", "plate_wing_front"]
	for cb in OV.CABS:
		var cab: String = String(cb[0])
		var body: String = "canter" if String(cb[1]) == "canter" else "base"
		var t: TruckNode = OV.make_truck(body, cab)
		for pl in plates:
			if gs.part(pl) == null or not PartRules.fits(gs.part(pl), body, cab):
				continue
			var defs: Array[PartDef] = [gs.part("fb_fog_chrome"), gs.part(pl)]
			var faces: Dictionary = OV.mount(t, defs)
			var r: Dictionary = PartOverlap.pair(faces["fb_fog_chrome"], faces[pl])
			check(String(r["verdict"]) != "enterrada", "fb_fog_chrome x %s em %s: entram %.3f m (%s)" % [pl, cab,
					maxf(float(r["depth_max"]), float(r["cross_depth"])), r["severity"]])
			OV.unmount(t, defs)
		OV.drop_truck(t)


# ------------------------------------------------------------------------------------------------ peso no APK

func test_apk_weight_budget() -> void:
	var total: int = 0
	for dir in [DIR, DIR + "lod/"]:
		for f in DirAccess.get_files_at(dir):
			if not f.ends_with(".import"):
				continue
			var cfg := ConfigFile.new()
			cfg.load(dir + f)
			var p: String = ""
			if f.ends_with(".glb.import"):
				p = String(cfg.get_value("remap", "path", ""))
			else:
				check(int(cfg.get_value("params", "compress/mode", 0)) == 2 and bool(cfg.get_value("params", "mipmaps/generate", false)),
						"%s: VRAM + mipmaps" % f)
				p = String(cfg.get_value("remap", "path.etc2", ""))
			if p != "" and FileAccess.file_exists(p):
				total += FileAccess.open(p, FileAccess.READ).get_length()
	for id in IDS:
		var th: String = "res://assets/ui/thumbs/parts/%s.png" % id
		check(FileAccess.file_exists(th), "%s: miniatura" % id)
		if FileAccess.file_exists(th):
			total += FileAccess.get_file_as_bytes(th).size()
	print("T423_APK bytes=%d" % total)
	check(total > 0 and total <= APK_BUDGET, "peso no APK: %.2f MB (<= %.1f MB)" % [total / 1048576.0, APK_BUDGET / 1048576.0])
