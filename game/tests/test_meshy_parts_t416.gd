extends TestCase
## T-416 (pecas da Meshy aprovadas pelo Marco; docs/DECISOES.md e docs/CONFERENCIA_MARCO.md, secao T-416):
##  Daichi (exclusivas, fora da loja como as da T-399):
##   - grade da cabeca de dragao e bau do santuario: carregam, lendarias, exclusivas do boss_oyabun, fora da loja (flag do
##     editor), sem preco, ALTERNATIVA declarada da peca da T-399 do mesmo encaixe (nenhum aviso de exclusiva);
##   - LOD: LOD0 dentro do teto do modelo da Meshy, LOD1 dentro do orcamento de uma peca (4.500), o LOD1 montado como filho;
##   - LUZ: olhos/brasas (lamp_tail), neon de contorno (deco_neon), ouro (paint_gold); bau com a onda (light_anim wave);
##   - encaixe medido (PartFit) nas cargas do Daichi x 6 cabines + Canter e o caminhao inteiro do Daichi (as pecas da T-399
##     com a grade e o bau novos) nas 7 cabines sem entrar na lataria nem uma na outra; o bau vai em cima do deque;
##  Interior (LOJA): banco de veludo, lustre de borlas, cambio de dragao: na loja, com preco, materiais = chaves do
##   CockpitLook (com as luzes), cabem nas 7 cabines sem atravessar kit/volante, o lustre acende a luz da cabine;
##  Peso no APK (ETC2 + cenas importadas) dentro do limite.

const IN_TREE := true
const OV := preload("res://tests/test_part_overlap_scene_t373.gd")
const PF := preload("res://tests/test_part_fit.gd")
const T391 := preload("res://tests/test_interior_t391.gd")
const T399 := preload("res://tests/test_boss_parts_t399.gd")
const DAICHI: Array[String] = ["grille_ryujin_daichi", "roofbox_shrine_daichi"]
const ALT: Dictionary = {"grille_ryujin_daichi": "grille_ryu_daichi", "roofbox_shrine_daichi": "roofbox_ryu_daichi"}
## Teto de triangulos do LOD0 (pedido do coordenador: grade <= 12 mil, santuario <= 18 mil); LOD1 = orcamento de uma peca.
const MAX_LOD0: Dictionary = {"grille_ryujin_daichi": 12000, "roofbox_shrine_daichi": 18000}
const MAX_LOD1: int = 4500
const LIGHTS: Dictionary = {"grille_ryujin_daichi": ["lamp_tail", "deco_neon", "deco_led", "paint_gold"],
	"roofbox_shrine_daichi": ["lamp_ruby", "deco_neon", "paint_gold"]}
const INTERIOR: Array[String] = ["int_seat_velvet_t416", "int_chandelier_t416", "int_shift_dragon_t416"]
const INT_SLOT: Dictionary = {"int_seat_velvet_t416": "int_seat", "int_chandelier_t416": "int_hang", "int_shift_dragon_t416": "int_shift"}
const INT_GLOW: Dictionary = {"int_seat_velvet_t416": ["neon", "gold", "velvet_purple"], "int_chandelier_t416": ["lantern", "crystal", "gold"],
	"int_shift_dragon_t416": ["eye_red", "gold", "lacquer"]}
const INT_MAX_TRIS: int = 6000
const CABS: Array[String] = ["chata", "jac", "curta", "americana", "flat_wide", "flat_quad", "canter"]
const APK_BUDGET: int = int(3.2 * 1024 * 1024)


func _gs() -> Node:
	return Engine.get_main_loop().root.get_node("GameState")


func _cat() -> AccessoryCatalog:
	return AccessoryCatalog.get_instance()


static func _mat_names(n: Node) -> Dictionary:
	var out: Dictionary = {}
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		for s in (m.mesh.get_surface_count() if m.mesh != null else 0):
			var mat: Material = m.mesh.surface_get_material(s)
			if mat != null:
				out[mat.resource_name] = true
	return out


static func _tris(n: Node) -> Array:
	var tris: Array = []
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		tris.append_array(MeshAudit.tris(m.mesh, PartFit.rel_xform(m, n)))
	return tris


# ------------------------------------------------------------------------------------------------ Daichi

func test_daichi_parts_exclusive_and_alternative() -> void:
	var gs: Node = _gs()
	var tx: Dictionary = {}
	for lang in ["pt-BR", "en"]:
		tx[lang] = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/%s.json" % lang))
	for id in DAICHI:
		var d: PartDef = gs.part(id)
		check(d != null, "%s carrega" % id)
		if d == null:
			continue
		var e: Dictionary = _cat().entry(d.accessory_id)
		check_eq(String(e.get("boss_t416", "")), "boss_oyabun", "%s: catalogo marca o Daichi" % id)
		check_eq(d.rival_exclusive, "boss_oyabun", "%s exclusiva do Daichi" % id)
		check_eq(String(d.rarity), "lendaria", "%s lendaria" % id)
		check(d.shop_hidden and String(d.unlock_flag) == "boss_parts_t399", "%s fora da loja (flag do editor)" % id)
		check(d.price == 0 and d.reward_of == "" and d.factory_of == "", "%s sem preco nem premio" % id)
		check(d.fame > 0 and d.fame <= 50 and d.weight_kg > 0.0 and d.durability > 0.0, "%s destaque/peso/durabilidade" % id)
		check_eq(d.alt_of, String(ALT[id]), "%s: alternativa da peca da T-399" % id)
		var old: PartDef = gs.part(String(ALT[id]))
		check(old != null and old.slot == d.slot and old.rival_exclusive == d.rival_exclusive, "%s: a antiga continua (mesmo encaixe)" % id)
		check_eq(String(e.get("alt_of", "")), String(ALT[id]), "%s: catalogo diz qual e a antiga" % id)
		check(bool(e.get("rare", false)) and String(e.get("style", "")) == "deco", "%s: familia propria, cor L/R" % id)
		check(ResourceLoader.exists(String(e.get("model", ""))) and ResourceLoader.exists(String(e.get("model_lod", ""))),
				"%s: modelo e LOD1 existem" % id)
		check((e.get("fit_warnings", []) as Array).is_empty(), "%s sem aviso" % id)
		for lang in ["pt-BR", "en"]:
			for k in ["part." + id, "part.%s.desc" % id]:
				check(String((tx[lang] as Dictionary).get(k, "")) != "", "%s: texto %s" % [lang, k])
		if String(d.slot) == "grille":
			check_eq(Array(d.fit_cabs), ["chata", "jac", "curta", "canter"], "%s: grade da familia japonesa" % id)
	check(RivalExclusive.current().is_empty(), "nenhum aviso de exclusiva: %s" % [RivalExclusive.current()])
	# o aviso continua valendo para duas exclusivas SEM a marca de alternativa
	var a := PartDef.new()
	a.id = &"xa"
	a.slot = &"grille"
	a.rival_exclusive = "boss_oyabun"
	var b := PartDef.new()
	b.id = &"xb"
	b.slot = &"grille"
	b.rival_exclusive = "boss_oyabun"
	var w: Array = RivalExclusive.collisions([a, b], {}, ["boss_oyabun"])
	check(w.size() == 1 and String(w[0]["code"]) == "same_slot", "sem alt_of: avisa duas no mesmo encaixe")
	b.alt_of = "xa"
	check(RivalExclusive.collisions([a, b], {}, ["boss_oyabun"]).is_empty(), "com alt_of: nao avisa")


func test_daichi_never_in_shop_only_editor() -> void:
	var gs: Node = _gs()
	var st: Node = Engine.get_main_loop().root.get_node("Settings")
	PartUnlocks.leave_editor()
	var shop: Array = gs.all_parts().map(func(d: PartDef) -> String: return String(d.id))
	var old_money: Variant = gs.profile.get("money", 0)
	var old_dev: bool = st.dev_unlock
	gs.profile["money"] = 999999999
	for id in DAICHI:
		check(not id in shop, "%s nao aparece na loja" % id)
		check(gs.can_buy(gs.part(id)) != "", "%s nao se compra" % id)
		st.dev_unlock = true
		check(gs.can_buy(gs.part(id)) != "", "%s nao se compra nem no modo de teste" % id)
		st.dev_unlock = old_dev
	gs.profile["money"] = old_money
	PartUnlocks.enter_editor()
	var ed: Array = gs.all_parts().map(func(d: PartDef) -> String: return String(d.id))
	for id in DAICHI:
		check(id in ed, "%s aparece no editor de rivais" % id)
		check(RivalExclusive.label(gs.part(id)).contains("Daichi"), "%s: rotulo Exclusiva de Daichi" % id)
	PartUnlocks.leave_editor()


func test_daichi_triangles_lod_and_lights() -> void:
	for id in DAICHI:
		var e: Dictionary = _cat().entry(id)
		var n: Node3D = _cat().instantiate(id)
		var lod: Node3D = (load(String(e["model_lod"])) as PackedScene).instantiate() as Node3D
		var t0: Array = _tris(n)
		var t1: Array = _tris(lod)
		check(t0.size() > 4000 and t0.size() <= int(MAX_LOD0[id]), "%s: LOD0 %d triangulos (<= %d)" % [id, t0.size(), MAX_LOD0[id]])
		check(t1.size() <= MAX_LOD1 and t1.size() * 2 < t0.size(), "%s: LOD1 %d triangulos (<= %d)" % [id, t1.size(), MAX_LOD1])
		check(absi(int(e["triangles"]) - t0.size()) <= t0.size() / 200 + 3, "%s: catalogo = LOD0 (%d x %d)" % [id, int(e["triangles"]), t0.size()])
		check(absi(int(e["triangles_lod"]) - t1.size()) <= t1.size() / 200 + 3, "%s: catalogo = LOD1" % id)
		check(float(e.get("lod_m", 0.0)) >= 10.0, "%s: troca de LOD a %.0f m" % [id, float(e.get("lod_m", 0.0))])
		for pair in [["LOD0", t0, n], ["LOD1", t1, lod]]:
			check_eq(int(MeshAudit.winding(pair[1])["degenerate"]), 0, "%s %s sem triangulo degenerado" % [id, pair[0]])
			for tri in pair[1]:
				if ((tri[1] as Vector3) - (tri[0] as Vector3)).cross((tri[2] as Vector3) - (tri[0] as Vector3)).length() * 0.5 < MeshAudit.AREA_EPS:
					print("T416_DEG ", id, " ", pair[0], " ", tri[0], tri[1], tri[2])
			var names: Dictionary = _mat_names(pair[2])
			for want in LIGHTS[id]:
				check(names.has(want), "%s %s: tem %s (luz/ouro)" % [id, pair[0], want])
			var tex: bool = false
			for k in names:
				tex = tex or String(k).begins_with("t416_")
			check(tex, "%s %s: parte com a textura da Meshy" % [id, pair[0]])
		n.free()
		lod.free()
	check_eq(String(_cat().entry("roofbox_shrine_daichi").get("light_anim", "")), "wave", "bau do santuario: onda")


func test_daichi_mounted_lod_and_wave() -> void:
	var gs: Node = _gs()
	var t: TruckNode = OV.make_truck("longo", "chata")
	var defs: Array[PartDef] = [gs.part("deck_oyabun_daichi"), gs.part("roofbox_shrine_daichi"), gs.part("grille_ryujin_daichi")]
	t.apply_loadout(defs, {})
	for id in DAICHI:
		var nodes: Array = t.part_nodes(id)
		check_eq(nodes.size(), 1, "%s montada" % id)
		if nodes.is_empty():
			continue
		var n: Node = nodes[0]
		var lod: Node = n.get_node_or_null("part_lod1")
		check(lod != null, "%s: LOD1 como filho (part_lod1)" % id)
		var lm: float = float(_cat().entry(id)["lod_m"])
		for mi in n.find_children(id + "*", "MeshInstance3D", true, false):    # (as malhas do modelo; o colar e do jogo)
			var m: MeshInstance3D = mi as MeshInstance3D
			if m.has_meta("part_lod"):
				check(is_equal_approx(m.visibility_range_begin, lm), "%s: LOD1 a partir de %.0f m" % [id, lm])
			else:
				check(is_equal_approx(m.visibility_range_end, lm), "%s: LOD0 ate %.0f m (%s)" % [id, lm, m.name])
		# luzes viraram luz do jogo (LightPatterns): neon com padrao, olhos fixos que acendem a noite
		var lit: int = 0
		var steady: int = 0
		for mi in n.find_children("*", "MeshInstance3D", true, false):
			var m: MeshInstance3D = mi as MeshInstance3D
			for s in m.mesh.get_surface_count():
				var mat: Material = m.get_active_material(s)
				if mat is ShaderMaterial and (mat as ShaderMaterial).get_shader_parameter("base_color") != null:
					lit += 1
					var fl: Variant = (mat as ShaderMaterial).get_shader_parameter("floor_level")
					if fl != null and is_equal_approx(float(fl), LightPatterns.STEADY_FLOOR):
						steady += 1
		check(lit >= 2, "%s: %d superficies de luz acesas pelo jogo" % [id, lit])
		if id == "grille_ryujin_daichi":
			check(steady >= 1, "grade: olhos/brasas fixos que acendem a noite (%d)" % steady)
	var idx: int = LightPatterns.signature_index("wave")
	check_eq(t.part_light_mode("roofbox_shrine_daichi"), idx, "bau do santuario usa a onda")
	var ph: Array = T399._phases(t, "roofbox_shrine_daichi", idx).keys()
	check(ph.size() >= 8, "bau: %d fases diferentes (a luz anda em onda)" % ph.size())
	OV.drop_truck(t)


func test_daichi_fit_bodies() -> void:
	var gs: Node = _gs()
	var c := AccessoryCatalog.new()
	c.reload()
	var checked: int = 0
	for m in PF.models():
		if not (String(m["body"]) in ["base", "longo"] or String(m["stem"]) == "dekotora_truck_canter"):
			continue
		var model: Node3D = PartFit.load_model(m["path"], m["body"], m["cab"])
		var body: String = "canter" if String(m["stem"]) == "dekotora_truck_canter" else String(m["body"])
		var cab: String = "canter" if body == "canter" else String(m["cab"])
		for id in DAICHI:
			if not PartRules.fits(gs.part(id), body, cab):
				continue
			var probs: Array[String] = PartFit.check_part(model, m["data"], c, id)
			check(probs.is_empty(), "%s em %s: %s" % [id, m["stem"], "; ".join(probs)])
			checked += 1
		model.free()
	check(checked >= 10, "%d combinacoes conferidas" % checked)


## O caminhao inteiro do Daichi (as pecas da T-399 com a grade e o bau NOVOS no lugar dos antigos) nas 7 cabines.
func test_daichi_full_kit_seven_cabs() -> void:
	var gs: Node = _gs()
	var kit: Array[PartDef] = []
	for id in T399.ids():
		var d: PartDef = gs.part(id)
		if d.rival_exclusive == "boss_oyabun" and not (id in ALT.values()):
			kit.append(d)
	for id in DAICHI:
		kit.append(gs.part(id))
	for cb in OV.CABS:
		var cab: String = String(cb[0])
		var body: String = "canter" if String(cb[1]) == "canter" else "longo"
		var installed: Dictionary = {}
		for d in kit:
			if PartRules.fits(d, body, cab, installed):
				installed[String(d.slot)] = String(d.id)
		var defs: Array[PartDef] = []
		for s in installed:
			defs.append(gs.part(installed[s]))
		var t: TruckNode = OV.make_truck(body, cab)
		var faces: Dictionary = OV.mount(t, defs)
		var solid: PartOverlap.Solid = OV.truck_solid(t)
		var data: Dictionary = t.sockets_data()
		var keys: Array = faces.keys()
		check(installed.get("roof_box", "") == "roofbox_shrine_daichi", "bau do santuario montado em %s" % cab)
		for a in keys.size():
			var da: PartDef = gs.part(keys[a])
			var fa: PackedVector3Array = faces[keys[a]]
			if fa.is_empty():
				check(false, "%s montou em %s/%s" % [keys[a], cab, body])
				continue
			if not (String(keys[a]) in DAICHI):
				continue
			var r0: Dictionary = PartOverlap.against(fa, solid)
			if String(r0["verdict"]) == "solta" and String(da.slot) == "roof_box":
				r0["verdict"] = "ok"                         # (em cima do deque: solta da lataria e normal)
			var zones: Array = PartOverlap.zone_hits(data, String(da.slot), fa, false)
			zones = zones.filter(func(z: String) -> bool: return not (z.begins_with("rear_lamp") or z.begins_with("blinker_rear")))
			var why: String = OV.judge(da, r0, zones)
			if why != "":
				print("T416_OVERLAP ", keys[a], " ", cab, " ", r0)
			check(why == "", "%s (%s/%s): %s" % [keys[a], cab, body, why])
			for b in keys.size():
				if b == a:
					continue
				var r: Dictionary = PartOverlap.pair(fa, faces[keys[b]])
				check(String(r["verdict"]) != "enterrada", "%s x %s em %s/%s entram %.3f m" % [keys[a], keys[b], cab, body,
					maxf(float(r["depth_max"]), float(r["cross_depth"]))])
		OV.unmount(t, defs)
		OV.drop_truck(t)
		var data2: Dictionary = DeckStack.truck_data(body, cab)
		var arr: Dictionary = RoofBox.arrange(data2, "deck_oyabun_daichi", "roofbox_shrine_daichi", RoofBox.POS_TOP)
		check(not arr.is_empty() and String(arr["pos"]) == RoofBox.POS_TOP, "santuario em cima do deque do Daichi em %s" % cab)


# ------------------------------------------------------------------------------------------------ interior (loja)

func test_interior_in_the_shop() -> void:
	var gs: Node = _gs()
	PartUnlocks.leave_editor()
	var shop: Array = gs.all_parts().map(func(d: PartDef) -> String: return String(d.id))
	var old_money: Variant = gs.profile.get("money", 0)
	gs.profile["money"] = 999999999
	for id in INTERIOR:
		var d: PartDef = gs.part(id)
		check(d != null, "%s carrega" % id)
		if d == null:
			continue
		check(InteriorParts.is_interior(d) and InteriorParts.has_model(id), "%s: peca de interior com modelo" % id)
		check_eq(String(d.slot), String(INT_SLOT[id]), "%s: encaixe" % id)
		check_eq(InteriorParts.slot_of(id), String(INT_SLOT[id]), "%s: encaixe pelo tipo do modelo" % id)
		check(not d.shop_hidden and String(d.unlock_flag) == "" and d.rival_exclusive == "", "%s: peca da loja, de todos" % id)
		check(d.price >= 9000 and d.price <= 24000, "%s: preco na faixa do interior da loja (%d)" % [id, d.price])
		check(d.fame >= 8 and d.fame <= 16, "%s: destaque na faixa (%d)" % [id, d.fame])
		check(String(d.rarity) in ["comum", "incomum"], "%s: raridade na faixa" % id)
		check(id in shop, "%s aparece na loja" % id)
		if not gs.owns(id):
			check(gs.can_buy(d) == "", "%s se compra (com dinheiro): %s" % [id, gs.can_buy(d)])
		check(d.accessory_id == "", "%s: nada por fora do caminhao" % id)
		check(Tr.t("part." + id) != "part." + id and Tr.t("part.%s.desc" % id) != "part.%s.desc" % id, "%s: nome e descricao" % id)
		check(Tr.t("slot." + String(d.slot)) != "slot." + String(d.slot), "%s: nome do encaixe" % id)
	gs.profile["money"] = old_money
	check(InteriorParts.SHIFT in gs.slots(), "encaixe Cambio na garagem")
	var order: Array = gs.SLOT_ORDER
	check(order.find("int_shift") > order.find("int_hang") and order.find("int_shift") < order.find("visor"), "Cambio depois do enfeite")
	check_eq(GarageCategories.sub_of_slot("int_shift"), "interior", "Cambio na subcategoria INTERIOR")
	check_eq(ProfileBuilds.kind_of_slot("int_shift"), ProfileBuilds.CAB, "Cambio vai com a cabine")
	check_eq(String(GarageStage.SLOT_FOCUS.get("int_shift", "")), "inside", "Cambio abre a vista por dentro")


func test_interior_models_materials_and_lights() -> void:
	var look := CockpitLook.new("jp", "", 2)
	for id in INTERIOR:
		var info: Dictionary = InteriorParts.info(id)
		check(bool(info.get("look_keys", false)), "%s: materiais = chaves do CockpitLook" % id)
		for q in [2, 0]:
			var md: Array = CockpitParts.load_model(id, q)
			check(not md.is_empty(), "%s: modelo carrega (q %d)" % [id, q])
			if md.is_empty():
				continue
			var mesh: Mesh = md[0]
			var keys: Array = []
			for s in mesh.get_surface_count():
				var mt: Material = mesh.surface_get_material(s)
				keys.append(mt.resource_name if mt != null else "")
			for k in keys:
				check(look.mats.has(String(k)), "%s: material %s existe na cabine" % [id, k])
			for want in INT_GLOW[id]:
				check(String(want) in keys, "%s (q %d): tem %s" % [id, q, want])
			var t: int = CockpitParts.mesh_tris(mesh)
			if q == 2:
				check(t <= INT_MAX_TRIS and t >= int(int(info["tris"]) * 0.97), "%s: %d triangulos (<= %d)" % [id, t, INT_MAX_TRIS])
			else:
				check(t * 2 < int(info["tris"]), "%s: LOD1 com menos da metade (%d)" % [id, t])
	# a noite as luzes acendem mais (mesmo sistema das luzes da cabine)
	look.set_fill(0.0, false)
	var day: Dictionary = {}
	for k in ["neon", "lantern", "eye_red", "crystal"]:
		day[k] = (look.mats[k] as StandardMaterial3D).emission_energy_multiplier
	look.set_fill(0.09, true, Vector3(0, 2, -10))
	for k in day:
		check((look.mats[k] as StandardMaterial3D).emission_energy_multiplier > float(day[k]), "%s acende mais a noite" % k)
	check(float(day["lantern"]) > 0.5 and float(day["eye_red"]) > 0.5, "lanterna e olhos acesos tambem de dia")


func _verts_cab(mi: MeshInstance3D, v: CockpitView) -> PackedVector3Array:
	var xf: Transform3D = mi.transform
	var p: Node = mi.get_parent()
	while p != null and p != v:
		xf = (p as Node3D).transform * xf
		p = p.get_parent()
	return T391._verts(mi, xf)


func test_interior_fits_seven_cabs() -> void:
	var fit: Dictionary = {"int_seat": "int_seat_velvet_t416", "int_hang": "int_chandelier_t416", "int_shift": "int_shift_dragon_t416",
		"int_wheel": "int_steer_t390"}
	for cab in CABS:
		var t := TruckNode.new()
		t.body_kind = "canter" if cab == "canter" else "base"
		t.cab_kind = cab
		Engine.get_main_loop().root.add_child(t)
		var v := CockpitView.new()
		v.setup(t, "", 2, null, 2400.0, fit)
		var lay: Dictionary = v.lay
		var box: AABB = v.interior_box().grow(0.03)
		var pts: Dictionary = {}
		for slot in v.parts.placed:
			var k: int = 0
			for mi in v.parts.placed[slot]:
				pts["%s#%d" % [slot, k]] = _verts_cab(mi as MeshInstance3D, v)
				k += 1
		check(pts.has("int_seat#0") and pts.has("int_seat#1") and pts.has("int_hang#0") and pts.has("int_shift#0"),
				"%s: as 3 pecas montadas (%s)" % [cab, pts.keys()])
		var solids: Array = []
		for e in v.placed_xf:
			solids.append(["kit:" + String(e[0]), e[1], T391._module_box(v.kit, String(e[0]))])
		var winv: Transform3D = v.driver.wheel.transform.affine_inverse()
		for nm in pts:
			var p: PackedVector3Array = pts[nm]
			var out_n: int = 0
			var hit: int = 0
			for q in p:
				if not box.has_point(q):
					out_n += 1
				var l: Vector3 = winv * q
				if Vector2(l.x, l.y).length() < float(lay["wheel_r"]) + 0.02 and absf(l.z) < 0.03:
					hit += 1
			check(float(out_n) / maxf(p.size(), 1.0) < 0.01, "%s: %s dentro da cabine (%d de %d fora)" % [cab, nm, out_n, p.size()])
			check(hit <= int(0.01 * p.size()), "%s: %s nao corta o volante (%d)" % [cab, nm, hit])
			for s in solids:
				var f: float = T391._inside_frac(p, s[1], s[2])
				check(f <= T391.OVERLAP_MAX, "%s: %s entra em %s (%.1f%%)" % [cab, nm, s[0], f * 100.0])
			for other in pts:
				if other == nm or String(other).get_slice("#", 0) == String(nm).get_slice("#", 0):
					continue
				var mi2: MeshInstance3D = (v.parts.placed[String(other).get_slice("#", 0)] as Array)[int(String(other).get_slice("#", 1))]
				var xf2: Transform3D = mi2.transform
				if mi2.get_parent() != v.parts:
					xf2 = (mi2.get_parent() as Node3D).transform * xf2
				var f2: float = T391._inside_frac(p, xf2, mi2.mesh.get_aabb())
				check(f2 <= T391.OVERLAP_MAX, "%s: %s entra em %s (%.1f%%)" % [cab, nm, other, f2 * 100.0])
		# lustre: pendurado no teto, embaixo acima da linha dos olhos (nao tapa a estrada); cambio no alto da alavanca
		var ylo: float = INF
		var yhi: float = -INF
		for q in pts["int_hang#0"]:
			ylo = minf(ylo, q.y)
			yhi = maxf(yhi, q.y)
		var eye: Vector3 = lay["eye"]
		check(ylo > float(eye.y) + 0.08, "%s: lustre acima dos olhos (fundo %.3f, olho %.3f)" % [cab, ylo, eye.y])
		check(yhi <= float(lay["ceil_y"]) + 0.005, "%s: lustre preso no teto" % cab)
		var lo_s: float = INF
		for q in pts["int_shift#0"]:
			lo_s = minf(lo_s, q.y)
		check(absf(lo_s - ((lay["lever"] as Vector3).y + 0.01)) < 0.02, "%s: cambio no alto da alavanca" % cab)
		check(v.chandelier == v.parts.chandelier and v.chandelier != null, "%s: o lustre balanca (pivo)" % cab)
		check(v.lamp_pos.distance_to(v.parts.lamp) < 0.001 and v.parts.lamp.y < float(lay["ceil_y"]), "%s: luz da cabine no lustre" % cab)
		check(not ("cb" in CockpitFit.kit_skip(v.fit)), "%s: o radio PX de fabrica fica (o lustre nao e radio)" % cab)
		v.set_active(true)
		v.update(0.016, {"lights": true, "speed": 0.0, "rpm": 650.0, "gear": 0})
		check(is_equal_approx(v.look.lamp_gain, CockpitLook.LAMP_CHANDELIER), "%s: lustre acende a cabine a noite" % cab)
		var mat: ShaderMaterial = v.look.mat("dash") as ShaderMaterial
		var la: Vector4 = mat.get_shader_parameter("lamp_a")
		check(la.w > 0.3, "%s: luz da cabine forte com o lustre (%.2f)" % [cab, la.w])
		v.set_active(false)
		t.free()


# ------------------------------------------------------------------------------------------------ peso no APK

func test_apk_weight_budget() -> void:
	var total: int = 0
	var n_tex: int = 0
	for dir in ["res://assets/vehicles/dekotora/accessories/boss_t416/", "res://assets/vehicles/dekotora/accessories/boss_t416/lod/",
			"res://assets/vehicles/dekotora/interior/meshy_t416/", "res://assets/vehicles/dekotora/interior/meshy_t416/lod/"]:
		for f in DirAccess.get_files_at(dir):
			if not f.ends_with(".import"):
				continue
			var cfg := ConfigFile.new()
			cfg.load(dir + f)
			var p: String = ""
			if f.ends_with(".glb.import"):
				p = String(cfg.get_value("remap", "path", ""))
			else:
				n_tex += 1
				check(int(cfg.get_value("params", "compress/mode", 0)) == 2 and bool(cfg.get_value("params", "mipmaps/generate", false)),
						"%s: VRAM + mipmaps" % f)
				if f.contains("_nrm"):
					check(int(cfg.get_value("params", "compress/normal_map", 0)) == 1, "%s: mapa de normais" % f)
				p = String(cfg.get_value("remap", "path.etc2", ""))
			if p != "" and FileAccess.file_exists(p):
				total += FileAccess.open(p, FileAccess.READ).get_length()
	for id in DAICHI + INTERIOR:
		var th: String = "res://assets/ui/thumbs/parts/%s.png" % id
		if FileAccess.file_exists(th):
			total += FileAccess.get_file_as_bytes(th).size()
	check_eq(n_tex, 6, "texturas: cor 1024 + normal 512 de cada peca do Daichi e a cor 256 de cada LOD1")
	print("T416_APK bytes=%d" % total)
	check(total > 0 and total <= APK_BUDGET, "peso no APK: %.2f MB (<= %.1f MB)" % [total / 1048576.0, APK_BUDGET / 1048576.0])
