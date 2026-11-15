extends TestCase
## T-419 (4 pecas da Meshy do lote 2 da T-415; modelos em blender/scripts/build_t419_parts.py, dados em tools/gen_t419_data.py):
##  - exclusivas (fora da loja como as da T-399/T-416, flag do editor, lendarias, sem preco, ALTERNATIVA declarada da peca
##    da T-399 do mesmo encaixe): para-choque samurai e traseiro das escamas do Daichi, grade de neon azul do Renji;
##  - LOJA: para-choque bull-bar de LED (incomum, com preco), em TODAS as cabines;
##  - LOD0 <= 10 mil, LOD1 <= 4.500 triangulos, LOD1 filho part_lod1 tambem nos para-choques da frente (o FrameFit estica
##    as faixas TOP/MID/BOT do LOD1 igual e o deixa separado);
##  - materiais: cromo de verdade (chrome), ouro do jogo (paint_gold), luz (lamp_amber, lamp_tail) e neon (deco_neon),
##    parte com a textura da Meshy (t419_*);
##  - encaixe medido (PartFit) em todas as cabines/cargas que a peca aceita; caminhao inteiro do Daichi e do Renji com as
##    pecas novas nas 7 cabines sem entrar na lataria nem uma na outra; setas da frente nos pontos SIGNAL, a de tras na
##    lanterna do traseiro;
##  - peso no APK (ETC2 + cenas importadas + miniaturas) dentro do limite.

const IN_TREE := true
const OV := preload("res://tests/test_part_overlap_scene_t373.gd")
const PF := preload("res://tests/test_part_fit.gd")
const T399 := preload("res://tests/test_boss_parts_t399.gd")
const BOSS: Dictionary = {"fb_samurai_daichi": "boss_oyabun", "rb_uroko_daichi": "boss_oyabun", "grille_neon_renji": "boss_suit"}
const ALT: Dictionary = {"fb_samurai_daichi": "fb_ryu_daichi", "rb_uroko_daichi": "rb_ryu_daichi", "grille_neon_renji": "grille_deco_renji"}
const SHOP: String = "fb_bullbar_led"
const ALL: Array[String] = ["fb_bullbar_led", "fb_samurai_daichi", "rb_uroko_daichi", "grille_neon_renji"]
const MAX_LOD0: int = 10000
const MAX_LOD1: int = 4500
const LIGHTS: Dictionary = {"fb_bullbar_led": ["chrome", "lamp_amber"], "fb_samurai_daichi": ["paint_gold", "chrome"],
	"rb_uroko_daichi": ["chrome", "lamp_tail"], "grille_neon_renji": ["paint_gold", "chrome", "deco_neon"]}
const DIR := "res://assets/vehicles/dekotora/accessories/meshy_t419/"
const APK_BUDGET: int = int(2.5 * 1024 * 1024)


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


# ------------------------------------------------------------------------------------------------ dados

func test_boss_parts_exclusive_and_alternative() -> void:
	var gs: Node = _gs()
	var tx: Dictionary = {}
	for lang in ["pt-BR", "en"]:
		tx[lang] = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/%s.json" % lang))
	for id in ALL:
		var d: PartDef = gs.part(id)
		check(d != null, "%s carrega" % id)
		if d == null:
			continue
		var e: Dictionary = _cat().entry(d.accessory_id)
		check(ResourceLoader.exists(String(e.get("model", ""))) and ResourceLoader.exists(String(e.get("model_lod", ""))),
				"%s: modelo e LOD1 existem" % id)
		check((e.get("fit_warnings", []) as Array).is_empty(), "%s sem aviso" % id)
		for lang in ["pt-BR", "en"]:
			for k in ["part." + id, "part.%s.desc" % id]:
				check(String((tx[lang] as Dictionary).get(k, "")) != "", "%s: texto %s" % [lang, k])
		if id == SHOP:
			continue
		var owner: String = String(BOSS[id])
		check_eq(String(e.get("boss_t419", "")), owner, "%s: catalogo marca o dono" % id)
		check_eq(d.rival_exclusive, owner, "%s exclusiva de %s" % [id, owner])
		check_eq(String(d.rarity), "lendaria", "%s lendaria" % id)
		check(d.shop_hidden and String(d.unlock_flag) == "boss_parts_t399", "%s fora da loja (flag do editor)" % id)
		check(d.price == 0 and d.reward_of == "" and d.factory_of == "", "%s sem preco nem premio" % id)
		check(d.fame > 0 and d.fame <= 50 and d.weight_kg > 0.0 and d.durability > 0.0, "%s destaque/peso/durabilidade" % id)
		check_eq(d.alt_of, String(ALT[id]), "%s: alternativa da peca da T-399" % id)
		var old: PartDef = gs.part(String(ALT[id]))
		check(old != null and old.slot == d.slot and old.rival_exclusive == d.rival_exclusive, "%s: a antiga continua (mesmo encaixe)" % id)
		check_eq(String(e.get("alt_of", "")), String(ALT[id]), "%s: catalogo diz qual e a antiga" % id)
		check(bool(e.get("rare", false)) and String(e.get("style", "")) == "deco", "%s: familia propria, cor L/R" % id)
		if String(d.slot) == "grille":
			check_eq(Array(d.fit_cabs), ["chata", "jac", "curta", "canter"], "%s: grade da familia japonesa" % id)
	check_eq(String(_cat().entry("grille_neon_renji").get("default_color", "")), "azul_cromo", "grade do Renji: neon azul de fabrica")
	check(RivalExclusive.current().is_empty(), "nenhum aviso de exclusiva: %s" % [RivalExclusive.current()])


func test_bullbar_in_the_shop_all_cabs() -> void:
	var gs: Node = _gs()
	PartUnlocks.leave_editor()
	var d: PartDef = gs.part(SHOP)
	var shop: Array = gs.all_parts().map(func(x: PartDef) -> String: return String(x.id))
	check(SHOP in shop, "bull-bar aparece na loja")
	check(not d.shop_hidden and String(d.unlock_flag) == "" and d.rival_exclusive == "", "bull-bar: peca da loja, de todos")
	check_eq(String(d.rarity), "incomum", "bull-bar incomum")
	check(d.price >= 26000 and d.price <= 40000, "bull-bar: preco na faixa (%d)" % d.price)
	check(d.fame >= 16 and d.fame <= 24 and d.fame_min <= 20, "bull-bar: destaque/fama na faixa")
	check(d.fit_cabs.is_empty(), "bull-bar: sem lista de cabines (vale em todas)")
	var e: Dictionary = _cat().entry(SHOP)
	check(not bool(e.get("rare", true)), "bull-bar entra nas tabelas da loja")
	for cb in OV.CABS:
		var body: String = "canter" if String(cb[1]) == "canter" else "longo"
		check(PartRules.fits(d, body, String(cb[0])), "bull-bar cabe em %s" % cb[0])
	var old_money: Variant = gs.profile.get("money", 0)
	gs.profile["money"] = 999999999
	if not gs.owns(SHOP):
		check(gs.can_buy(d) == "", "bull-bar se compra: %s" % gs.can_buy(d))
	gs.profile["money"] = old_money


func test_boss_never_in_shop_only_editor() -> void:
	var gs: Node = _gs()
	var st: Node = Engine.get_main_loop().root.get_node("Settings")
	PartUnlocks.leave_editor()
	var shop: Array = gs.all_parts().map(func(d: PartDef) -> String: return String(d.id))
	var old_money: Variant = gs.profile.get("money", 0)
	var old_dev: bool = st.dev_unlock
	gs.profile["money"] = 999999999
	for id in BOSS:
		check(not id in shop, "%s nao aparece na loja" % id)
		check(gs.can_buy(gs.part(id)) != "", "%s nao se compra" % id)
		st.dev_unlock = true
		check(gs.can_buy(gs.part(id)) != "", "%s nao se compra nem no modo de teste" % id)
		st.dev_unlock = old_dev
	gs.profile["money"] = old_money
	PartUnlocks.enter_editor()
	var ed: Array = gs.all_parts().map(func(d: PartDef) -> String: return String(d.id))
	for id in BOSS:
		check(id in ed, "%s aparece no editor de rivais" % id)
		var who: String = "Daichi" if String(BOSS[id]) == "boss_oyabun" else "Renji"
		check(RivalExclusive.label(gs.part(id)).contains(who), "%s: rotulo Exclusiva de %s" % [id, who])
	PartUnlocks.leave_editor()


# ------------------------------------------------------------------------------------------------ malha, LOD e luz

func test_triangles_lod_and_materials() -> void:
	for id in ALL:
		var e: Dictionary = _cat().entry(id)
		var n: Node3D = _cat().instantiate(id)
		var lod: Node3D = (load(String(e["model_lod"])) as PackedScene).instantiate() as Node3D
		var t0: Array = _tris(n)
		var t1: Array = _tris(lod)
		check(t0.size() > 4000 and t0.size() <= MAX_LOD0, "%s: LOD0 %d triangulos (<= %d)" % [id, t0.size(), MAX_LOD0])
		check(t1.size() <= MAX_LOD1 and t1.size() * 2 < t0.size(), "%s: LOD1 %d triangulos (<= %d)" % [id, t1.size(), MAX_LOD1])
		check(absi(int(e["triangles"]) - t0.size()) <= t0.size() / 200 + 3, "%s: catalogo = LOD0 (%d x %d)" % [id, int(e["triangles"]), t0.size()])
		check(absi(int(e["triangles_lod"]) - t1.size()) <= t1.size() / 200 + 3, "%s: catalogo = LOD1" % id)
		check(float(e.get("lod_m", 0.0)) >= 10.0, "%s: troca de LOD a %.0f m" % [id, float(e.get("lod_m", 0.0))])
		for pair in [["LOD0", t0, n], ["LOD1", t1, lod]]:
			check_eq(int(MeshAudit.winding(pair[1])["degenerate"]), 0, "%s %s sem triangulo degenerado" % [id, pair[0]])
			var names: Dictionary = _mat_names(pair[2])
			for want in LIGHTS[id]:
				check(names.has(want), "%s %s: tem %s" % [id, pair[0], want])
			var tex: bool = false
			for k in names:
				tex = tex or String(k).begins_with("t419_")
			check(tex, "%s %s: parte com a textura da Meshy" % [id, pair[0]])
		if String(e.get("fit", "")) == "bumper":            # faixas do FrameFit nos dois LODs
			for root in [n, lod]:
				var groups: Dictionary = {}
				for mi in root.find_children("*", "MeshInstance3D", true, false):
					for g in ["TOP_", "MID_", "BOT_"]:
						if String(mi.name).contains(g):
							groups[g] = true
				check_eq(groups.size(), 3, "%s: faixas TOP/MID/BOT (%s)" % [id, root.name])
			check(n.find_child("SIGNAL_L*", true, false) != null and n.find_child("SIGNAL_R*", true, false) != null,
					"%s: pontos da seta" % id)
		n.free()
		lod.free()


## Para-choque da frente montado (FrameFit "bumper"): o LOD1 fica no part_lod1, esticado igual ao LOD0; distancias certas;
## luzes viraram luz do jogo.
func test_mounted_lod_bands_and_lights() -> void:
	var gs: Node = _gs()
	for cab in ["chata", "flat_wide"]:
		var t: TruckNode = OV.make_truck("longo", cab)
		var defs: Array[PartDef] = [gs.part("fb_bullbar_led"), gs.part("rb_uroko_daichi"), gs.part("grille_neon_renji")]
		if cab != "chata":
			defs.resize(2)
		t.apply_loadout(defs, {})
		for d in defs:
			var id: String = String(d.id)
			var nodes: Array = t.part_nodes(id)
			check_eq(nodes.size(), 1, "%s montada em %s" % [id, cab])
			if nodes.is_empty():
				continue
			var n: Node3D = nodes[0]
			var lod: Node3D = n.get_node_or_null("part_lod1") as Node3D
			check(lod != null, "%s: LOD1 como filho (part_lod1)" % id)
			var lm: float = float(_cat().entry(id)["lod_m"])
			var b0 := AABB()
			var b1 := AABB()
			var n0: int = 0
			var n1: int = 0
			for mi in n.find_children("*", "MeshInstance3D", true, false):
				var m: MeshInstance3D = mi as MeshInstance3D
				if m.get_parent() is MeshInstance3D or String(m.name).begins_with("signal"):
					continue                                   # (copia acesa da seta, filha da lanterna)
				var box: AABB = PartFit.rel_xform(m, n) * m.mesh.get_aabb()
				if lod != null and lod.is_ancestor_of(m):
					check(m.has_meta("part_lod") and is_equal_approx(m.visibility_range_begin, lm), "%s: LOD1 a partir de %.0f m" % [id, lm])
					b1 = box if n1 == 0 else b1.merge(box)
					n1 += 1
				elif m.get_parent() == n or n.is_ancestor_of(m):
					if m.mesh is BoxMesh:
						continue
					check(is_equal_approx(m.visibility_range_end, lm), "%s: LOD0 ate %.0f m (%s)" % [id, lm, m.name])
					b0 = box if n0 == 0 else b0.merge(box)
					n0 += 1
			check(n0 > 0 and n1 > 0, "%s: malhas dos dois LODs (%d, %d)" % [id, n0, n1])
			check(absf(b0.size.y - b1.size.y) < 0.03 and absf(b0.size.x - b1.size.x) < 0.03,
					"%s em %s: LOD1 do mesmo tamanho do LOD0 (%s x %s)" % [id, cab, b0.size, b1.size])
			var lit: int = 0
			for mi in n.find_children("*", "MeshInstance3D", true, false):
				var m: MeshInstance3D = mi as MeshInstance3D
				for s in m.mesh.get_surface_count():
					var mat: Material = m.get_active_material(s)
					if mat is ShaderMaterial and (mat as ShaderMaterial).get_shader_parameter("base_color") != null:
						lit += 1
			check(lit >= 2, "%s: %d superficies de luz acesas pelo jogo" % [id, lit])
		# setas: frente nos pontos SIGNAL do bull-bar, tras na lanterna do traseiro das escamas
		check(t.signals.spots[0] == "bumper" and t.signals.spots[1] == "bumper", "%s: seta da frente no bull-bar (%s)" % [cab, t.signals.spots])
		check(t.signals.spots[2] == "part" and t.signals.spots[3] == "part", "%s: seta de tras na lanterna do traseiro" % cab)
		OV.drop_truck(t)


func test_fit_bodies() -> void:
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
		for id in ALL:
			if not PartRules.fits(gs.part(id), body, cab):
				continue
			var probs: Array[String] = PartFit.check_part(model, m["data"], c, id)
			check(probs.is_empty(), "%s em %s: %s" % [id, m["stem"], "; ".join(probs)])
			checked += 1
		model.free()
	check(checked >= 30, "%d combinacoes conferidas" % checked)


## Caminhao inteiro de cada chefe (as pecas da T-399/T-416 do chefe, com as NOVAS no lugar das antigas) nas 7 cabines.
func test_full_boss_kits_seven_cabs() -> void:
	var gs: Node = _gs()
	for owner in ["boss_oyabun", "boss_suit"]:
		var kit: Array[PartDef] = []
		var new_ids: Array = BOSS.keys().filter(func(k: String) -> bool: return String(BOSS[k]) == owner)
		var replaced: Array = new_ids.map(func(k: String) -> String: return String(ALT[k]))
		for id in T399.ids():
			var d: PartDef = gs.part(id)
			if d.rival_exclusive == owner and not (id in replaced):
				kit.append(d)
		if owner == "boss_oyabun":
			kit.append(gs.part("grille_ryujin_daichi"))
			kit.append(gs.part("roofbox_shrine_daichi"))
			kit = kit.filter(func(d: PartDef) -> bool: return not (String(d.id) in ["grille_ryu_daichi", "roofbox_ryu_daichi"]))
		for id in new_ids:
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
			for id in new_ids:
				if PartRules.fits(gs.part(id), body, cab):
					check(installed.values().has(id), "%s montada no kit em %s" % [id, cab])
			for a in keys.size():
				var da: PartDef = gs.part(keys[a])
				var fa: PackedVector3Array = faces[keys[a]]
				if fa.is_empty():
					check(false, "%s montou em %s/%s" % [keys[a], cab, body])
					continue
				if not (String(keys[a]) in new_ids):
					continue
				var r0: Dictionary = PartOverlap.against(fa, solid)
				var zones: Array = PartOverlap.zone_hits(data, String(da.slot), fa, false)
				zones = zones.filter(func(z: String) -> bool: return not (z.begins_with("rear_lamp") or z.begins_with("blinker_rear")))
				var why: String = OV.judge(da, r0, zones)
				if why != "":
					print("T419_OVERLAP ", keys[a], " ", cab, " ", r0)
				check(why == "", "%s (%s/%s): %s" % [keys[a], cab, body, why])
				for b in keys.size():
					if b == a:
						continue
					var r: Dictionary = PartOverlap.pair(fa, faces[keys[b]])
					check(String(r["verdict"]) != "enterrada", "%s x %s em %s/%s entram %.3f m" % [keys[a], keys[b], cab, body,
						maxf(float(r["depth_max"]), float(r["cross_depth"]))])
			OV.unmount(t, defs)
			OV.drop_truck(t)


# ------------------------------------------------------------------------------------------------ peso no APK

func test_apk_weight_budget() -> void:
	var total: int = 0
	var n_tex: int = 0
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
				n_tex += 1
				check(int(cfg.get_value("params", "compress/mode", 0)) == 2 and bool(cfg.get_value("params", "mipmaps/generate", false)),
						"%s: VRAM + mipmaps" % f)
				p = String(cfg.get_value("remap", "path.etc2", ""))
			if p != "" and FileAccess.file_exists(p):
				total += FileAccess.open(p, FileAccess.READ).get_length()
	for id in ALL:
		var th: String = "res://assets/ui/thumbs/parts/%s.png" % id
		if FileAccess.file_exists(th):
			total += FileAccess.get_file_as_bytes(th).size()
	check_eq(n_tex, 8, "texturas: a cor de cada peca (512/1024) e a do LOD1 (256)")
	print("T419_APK bytes=%d" % total)
	check(total > 0 and total <= APK_BUDGET, "peso no APK: %.2f MB (<= %.1f MB)" % [total / 1048576.0, APK_BUDGET / 1048576.0])
