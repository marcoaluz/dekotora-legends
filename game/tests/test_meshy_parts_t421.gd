extends TestCase
## T-421 (12 pecas exclusivas novas dos chefes; modelos em blender/scripts/build_t421_parts.py (10 da Meshy) e
## build_t421_rockets.py (2 barras feitas a mao), dados em tools/gen_t421_data.py):
##  - todas fora da loja (flag do editor), lendarias, sem preco, exclusivas do Daichi (boss_oyabun) ou do Renji (boss_suit),
##    com a ALTERNATIVA declarada (alt_of) da peca do mesmo rival e encaixe; nenhum aviso de exclusiva;
##  - Meshy: LOD0 <= 12 mil, LOD1 <= 4.500 triangulos, LOD1 filho part_lod1 (tambem no foguete esticado e no para-choque);
##  - barras do Foguete: modulos HEAD/MID/TAIL, MID repetido pelo comprimento da carga (varias cabines e cargas);
##  - T-425: o foguete da Meshy tambem (bico = TAIL, corpo = MID repetido, aletas = HEAD), nos 2 LODs, cobrindo a faixa
##    inteira do teto da carga; triangulos do catalogo = pior caso (2 lados, bau de 10,6 m);
##  - materiais: ouro (paint_gold), cromo (chrome), neon (deco_neon), luz (lamp_tail/lamp_ruby) e a textura t421_*;
##  - encaixe medido (PartFit) em todas as cabines/cargas; caminhao inteiro do Daichi e do Renji com as pecas novas
##    (2 montagens por chefe: barra + viseira placa; foguete + viseira oculos) nas 7 cabines sem entrar na lataria nem
##    uma na outra;
##  - peso no APK (ETC2 + cenas importadas + miniaturas) dentro do limite.

const IN_TREE := true
const OV := preload("res://tests/test_part_overlap_scene_t373.gd")
const PF := preload("res://tests/test_part_fit.gd")
const T399 := preload("res://tests/test_boss_parts_t399.gd")
const D := "boss_oyabun"
const R := "boss_suit"
const BOSS: Dictionary = {
	"rocket_ryu_daichi": D, "rocket_ryu_missile_daichi": D, "visor_ryu_megane_daichi": D, "visor_ryu_uroko_daichi": D,
	"deck_torii_daichi": D, "rocket_deco_renji": R, "rocket_deco_ship_renji": R, "visor_deco_specs_renji": R,
	"visor_deco_sky_renji": R, "deck_fan_renji": R, "fb_deco_sky_renji": R, "rb_deco_sky_renji": R}
const ALT: Dictionary = {
	"rocket_ryu_daichi": "", "rocket_ryu_missile_daichi": "rocket_ryu_daichi", "visor_ryu_megane_daichi": "visor_ryu_daichi",
	"visor_ryu_uroko_daichi": "visor_ryu_daichi", "deck_torii_daichi": "deck_oyabun_daichi", "rocket_deco_renji": "",
	"rocket_deco_ship_renji": "rocket_deco_renji", "visor_deco_specs_renji": "visor_deco_renji",
	"visor_deco_sky_renji": "visor_deco_renji", "deck_fan_renji": "deck_crown_renji", "fb_deco_sky_renji": "fb_deco_renji",
	"rb_deco_sky_renji": "rb_deco_renji"}
const BARS: Array[String] = ["rocket_ryu_daichi", "rocket_deco_renji"]
const MAX_LOD0: int = 12000
const MAX_LOD1: int = 4500
## T-425: foguete da Meshy em modulos, pior caso (2 lados, bau de 10,6 m; antes 9 mil / 2,8 mil com o foguete so na ponta)
const MAX_STRETCH_LOD0: int = 16000
const MAX_STRETCH_LOD1: int = 7500
const MESHY_ROCKETS: Array[String] = ["rocket_ryu_missile_daichi", "rocket_deco_ship_renji"]
const LIGHTS: Dictionary = {
	"rocket_ryu_daichi": ["paint_gold", "deco_neon", "lamp_tail"], "rocket_deco_renji": ["chrome", "deco_neon"],
	"rocket_ryu_missile_daichi": ["paint_gold", "deco_neon", "lamp_tail"], "rocket_deco_ship_renji": ["chrome", "deco_neon"],
	"visor_ryu_megane_daichi": ["paint_gold", "deco_neon"], "visor_ryu_uroko_daichi": ["paint_gold", "deco_neon"],
	"visor_deco_specs_renji": ["chrome", "deco_neon"], "visor_deco_sky_renji": ["chrome", "deco_neon"],
	"deck_torii_daichi": ["paint_gold", "lamp_ruby", "deco_neon"], "deck_fan_renji": ["chrome", "deco_neon"],
	"fb_deco_sky_renji": ["chrome", "deco_neon"], "rb_deco_sky_renji": ["chrome", "deco_neon", "lamp_tail"]}
const DIRS: Array[String] = ["res://assets/vehicles/dekotora/accessories/meshy_t421/",
	"res://assets/vehicles/dekotora/accessories/meshy_t421/lod/", "res://assets/vehicles/dekotora/accessories/rocket_t421/"]
const APK_BUDGET: int = int(4.5 * 1024 * 1024)
## Montagens do caminhao inteiro de cada chefe: as pecas novas que entram (uma por encaixe).
const KITS: Array = [
	["boss_oyabun", ["rocket_ryu_daichi", "visor_ryu_uroko_daichi", "deck_torii_daichi"]],
	["boss_oyabun", ["rocket_ryu_missile_daichi", "visor_ryu_megane_daichi"]],
	["boss_suit", ["rocket_deco_renji", "visor_deco_sky_renji", "deck_fan_renji", "fb_deco_sky_renji", "rb_deco_sky_renji"]],
	["boss_suit", ["rocket_deco_ship_renji", "visor_deco_specs_renji"]]]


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

func test_exclusive_legendary_and_alternatives() -> void:
	var gs: Node = _gs()
	var tx: Dictionary = {}
	for lang in ["pt-BR", "en"]:
		tx[lang] = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/%s.json" % lang))
	for id in BOSS:
		var d: PartDef = gs.part(id)
		check(d != null, "%s carrega" % id)
		if d == null:
			continue
		var e: Dictionary = _cat().entry(d.accessory_id)
		check(ResourceLoader.exists(String(e.get("model", ""))), "%s: modelo existe" % id)
		if not id in BARS:
			check(ResourceLoader.exists(String(e.get("model_lod", ""))), "%s: LOD1 existe" % id)
		check((e.get("fit_warnings", []) as Array).is_empty(), "%s sem aviso" % id)
		for lang in ["pt-BR", "en"]:
			for k in ["part." + id, "part.%s.desc" % id]:
				check(String((tx[lang] as Dictionary).get(k, "")) != "", "%s: texto %s" % [lang, k])
		var owner: String = String(BOSS[id])
		check_eq(String(e.get("boss_t421", "")), owner, "%s: catalogo marca o dono" % id)
		check_eq(d.rival_exclusive, owner, "%s exclusiva de %s" % [id, owner])
		check_eq(String(d.rarity), "lendaria", "%s lendaria" % id)
		check(d.shop_hidden and String(d.unlock_flag) == "boss_parts_t399", "%s fora da loja (flag do editor)" % id)
		check(d.price == 0 and d.reward_of == "" and d.factory_of == "", "%s sem preco nem premio" % id)
		check(d.fame > 0 and d.fame <= 50 and d.weight_kg > 0.0 and d.durability > 0.0, "%s destaque/peso/durabilidade" % id)
		check_eq(d.alt_of, String(ALT[id]), "%s: alternativa declarada" % id)
		check_eq(String(e.get("alt_of", "")), String(ALT[id]), "%s: catalogo diz qual e a alternativa" % id)
		if String(ALT[id]) != "":
			var old: PartDef = gs.part(String(ALT[id]))
			check(old != null and old.slot == d.slot and old.rival_exclusive == d.rival_exclusive, "%s: a outra continua (mesmo encaixe)" % id)
		check(bool(e.get("rare", false)) and String(e.get("style", "")) == "deco", "%s: familia propria, cor L/R" % id)
	check(RivalExclusive.current().is_empty(), "nenhum aviso de exclusiva: %s" % [RivalExclusive.current()])


func test_never_in_shop_only_editor() -> void:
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
		var who: String = "Daichi" if String(BOSS[id]) == D else "Renji"
		check(RivalExclusive.label(gs.part(id)).contains(who), "%s: rotulo Exclusiva de %s" % [id, who])
	PartUnlocks.leave_editor()


# ------------------------------------------------------------------------------------------------ malha, LOD e luz

func test_triangles_lod_and_materials() -> void:
	for id in BOSS:
		var e: Dictionary = _cat().entry(id)
		var n: Node3D = _cat().instantiate(id)
		var names0: Dictionary = _mat_names(n)
		for want in LIGHTS[id]:
			check(names0.has(want), "%s: tem %s" % [id, want])
		check_eq(int(MeshAudit.winding(_tris(n))["degenerate"]), 0, "%s sem triangulo degenerado" % id)
		if id in BARS:                                         # barra: modulos e conta do pior caso (2 lados, 10,6 m)
			var groups: Dictionary = {}
			for mi in n.find_children("*", "MeshInstance3D", true, false):
				for g in ["HEAD_", "MID_", "TAIL_"]:
					if String(mi.name).contains(g):
						groups[g] = true
			check_eq(groups.size(), 3, "%s: modulos HEAD/MID/TAIL" % id)
			check(int(e["triangles"]) <= 9000, "%s: pior caso %d triangulos (<= 9000)" % [id, int(e["triangles"])])
			n.free()
			continue
		var lod: Node3D = (load(String(e["model_lod"])) as PackedScene).instantiate() as Node3D
		var t0: Array = _tris(n)
		var t1: Array = _tris(lod)
		check(t0.size() > 3000 and t0.size() <= MAX_LOD0, "%s: LOD0 %d triangulos (<= %d)" % [id, t0.size(), MAX_LOD0])
		check(t1.size() <= MAX_LOD1 and t1.size() * 2 < t0.size(), "%s: LOD1 %d triangulos (<= %d)" % [id, t1.size(), MAX_LOD1])
		if String(e.get("fit", "")) == "stretch":                # T-425: catalogo = pior caso; os modulos somam o modelo
			var m0: Dictionary = e.get("module_tris", {})
			var m1: Dictionary = e.get("module_tris_lod", {})
			var s0: int = int(m0.get("HEAD", 0)) + int(m0.get("MID", 0)) + int(m0.get("TAIL", 0))
			var s1: int = int(m1.get("HEAD", 0)) + int(m1.get("MID", 0)) + int(m1.get("TAIL", 0))
			check(absi(s0 - t0.size()) <= t0.size() / 200 + 3, "%s: modulos = LOD0 (%d x %d)" % [id, s0, t0.size()])
			check(absi(s1 - t1.size()) <= t1.size() * 5 / 100 + 3, "%s: modulos = LOD1 (%d x %d)" % [id, s1, t1.size()])
			check(int(e["triangles"]) > t0.size() and int(e["triangles"]) <= MAX_STRETCH_LOD0,
					"%s: pior caso LOD0 %d triangulos (<= %d)" % [id, int(e["triangles"]), MAX_STRETCH_LOD0])
			check(int(e["triangles_lod"]) <= MAX_STRETCH_LOD1 and int(e["triangles_lod"]) * 2 < int(e["triangles"]),
					"%s: pior caso LOD1 %d triangulos (<= %d)" % [id, int(e["triangles_lod"]), MAX_STRETCH_LOD1])
		else:
			check(absi(int(e["triangles"]) - t0.size()) <= t0.size() / 200 + 3, "%s: catalogo = LOD0 (%d x %d)" % [id, int(e["triangles"]), t0.size()])
			check(absi(int(e["triangles_lod"]) - t1.size()) <= t1.size() * 5 / 100 + 3,    # (o importador solta ate ~5% do LOD1 reduzido do torii)
					 "%s: catalogo = LOD1 (%d x %d)" % [id, int(e["triangles_lod"]), t1.size()])
		check(float(e.get("lod_m", 0.0)) >= 10.0, "%s: troca de LOD a %.0f m" % [id, float(e.get("lod_m", 0.0))])
		check_eq(int(MeshAudit.winding(t1)["degenerate"]), 0, "%s LOD1 sem triangulo degenerado" % id)
		for pair in [["LOD0", n], ["LOD1", lod]]:
			var tex: bool = false
			for k in _mat_names(pair[1]):
				tex = tex or String(k).begins_with("t421_")
			check(tex, "%s %s: parte com a textura da Meshy" % [id, pair[0]])
		if String(e.get("fit", "")) == "bumper":
			for root in [n, lod]:
				var groups: Dictionary = {}
				for mi in root.find_children("*", "MeshInstance3D", true, false):
					for g in ["TOP_", "MID_", "BOT_"]:
						if String(mi.name).contains(g):
							groups[g] = true
				check_eq(groups.size(), 3, "%s: faixas TOP/MID/BOT (%s)" % [id, root.name])
			check(n.find_child("SIGNAL_L*", true, false) != null and n.find_child("SIGNAL_R*", true, false) != null,
					"%s: pontos da seta" % id)
		if String(e.get("fit", "")) == "stretch":                # T-425: bico/corpo/aletas (antes: tudo no TAIL, so na ponta)
			for root in [n, lod]:
				var groups: Dictionary = {}
				for mi in root.find_children("*", "MeshInstance3D", true, false):
					for g in ["HEAD_", "MID_", "TAIL_"]:
						if String(mi.name).contains(g):
							groups[g] = true
				check_eq(groups.size(), 3, "%s: modulos HEAD/MID/TAIL (%s)" % [id, root.name])
			var st: Dictionary = e.get("stretch", {})
			check(float(st.get("mid", 0.0)) > 1.0 and float(st.get("head", 0.0)) > 0.2 and float(st.get("tail", 0.0)) > 0.5,
					"%s: cabeca, modulo do meio e bico com medida (%s)" % [id, st])
		n.free()
		lod.free()


## Montadas: LOD1 no part_lod1 (no foguete esticado e no para-choque tambem), do tamanho do LOD0; luzes acesas pelo jogo;
## foguete/barra nos dois lados; setas no para-choque da frente e na lanterna do traseiro.
func test_mounted_lod_and_lights() -> void:
	var gs: Node = _gs()
	for cab in ["chata", "canter"]:
		var body: String = "canter" if cab == "canter" else "longo"
		for ids in [["rocket_ryu_missile_daichi", "fb_deco_sky_renji", "rb_deco_sky_renji", "deck_fan_renji", "visor_deco_sky_renji"],
				["rocket_deco_ship_renji", "deck_torii_daichi", "visor_ryu_megane_daichi"], ["rocket_ryu_daichi"], ["rocket_deco_renji"]]:
			var t: TruckNode = OV.make_truck(body, cab)
			var defs: Array[PartDef] = []
			for id in ids:
				defs.append(gs.part(id))
			t.apply_loadout(defs, {})
			for d in defs:
				var id: String = String(d.id)
				var nodes: Array = t.part_nodes(id)
				var want: int = 2 if String(d.slot) == "rocket" else 1
				check_eq(nodes.size(), want, "%s montada em %s (%d)" % [id, cab, want])
				for n0 in nodes:
					var n: Node3D = n0
					var lit: int = 0
					for mi in n.find_children("*", "MeshInstance3D", true, false):
						var m: MeshInstance3D = mi as MeshInstance3D
						for s in m.mesh.get_surface_count():
							var mat: Material = m.get_active_material(s)
							if mat is ShaderMaterial and (mat as ShaderMaterial).get_shader_parameter("base_color") != null:
								lit += 1
					check(lit >= 1, "%s: %d superficies de luz acesas pelo jogo" % [id, lit])
					if id in BARS:
						continue
					var lod: Node3D = n.get_node_or_null("part_lod1") as Node3D
					check(lod != null, "%s: LOD1 como filho (part_lod1)" % id)
					if lod == null:
						continue
					var lm: float = float(_cat().entry(id)["lod_m"])
					var b0 := AABB()
					var b1 := AABB()
					var n0c: int = 0
					var n1c: int = 0
					for mi in n.find_children("*", "MeshInstance3D", true, false):
						var m: MeshInstance3D = mi as MeshInstance3D
						if m.get_parent() is MeshInstance3D or String(m.name).begins_with("signal") or m.mesh is BoxMesh \
								or String(m.name).begins_with(SocketSeat.SEAT_PREFIX):
							continue                           # (seta acesa; assento/enchimento do jogo vale para os 2 LODs)
						var box: AABB = PartFit.rel_xform(m, n) * m.mesh.get_aabb()
						if lod.is_ancestor_of(m):
							check(m.has_meta("part_lod") and is_equal_approx(m.visibility_range_begin, lm), "%s: LOD1 a partir de %.0f m" % [id, lm])
							b1 = box if n1c == 0 else b1.merge(box)
							n1c += 1
						else:
							check(is_equal_approx(m.visibility_range_end, lm), "%s: LOD0 ate %.0f m (%s)" % [id, lm, m.name])
							b0 = box if n0c == 0 else b0.merge(box)
							n0c += 1
					check(n0c > 0 and n1c > 0, "%s: malhas dos dois LODs (%d, %d)" % [id, n0c, n1c])
					check(absf(b0.size.y - b1.size.y) < 0.03 and absf(b0.size.x - b1.size.x) < 0.03 and absf(b0.size.z - b1.size.z) < 0.03,
							"%s em %s: LOD1 do mesmo tamanho do LOD0 (%s x %s)" % [id, cab, b0.size, b1.size])
			if "fb_deco_sky_renji" in ids:
				check(t.signals.spots[0] == "bumper" and t.signals.spots[1] == "bumper", "%s: seta da frente no para-choque (%s)" % [cab, t.signals.spots])
				check(t.signals.spots[2] == "part" and t.signals.spots[3] == "part", "%s: seta de tras na lanterna do traseiro" % cab)
			OV.drop_truck(t)


## Barra do Foguete e (T-425) foguete da Meshy: o modulo do meio repete pelo comprimento da carga (curta, longa, Canter,
## leve, baus alubox/pinkbox), a peca cobre a faixa inteira do teto (o LOD1 tambem) e os modulos nao esticam demais.
func test_bars_stretch_with_the_cargo() -> void:
	var gs: Node = _gs()
	for id in BARS + MESHY_ROCKETS:
		var lens: Array = []
		var st: Dictionary = _cat().entry(id).get("stretch", {})
		for bc in [["longo", "chata"], ["longo", "curta"], ["canter", "canter"], ["base", "jac"], ["leve", "chata"],
				["alubox", "jac"], ["pinkbox", "curta"]]:
			if not PartRules.fits(gs.part(id), String(bc[0]), String(bc[1])):
				continue
			var t: TruckNode = OV.make_truck(String(bc[0]), String(bc[1]))
			var defs: Array[PartDef] = [gs.part(id)]
			t.apply_loadout(defs, {})
			var nodes: Array = t.part_nodes(id)
			check_eq(nodes.size(), 2, "%s: dois lados em %s/%s" % [id, bc[0], bc[1]])
			if not nodes.is_empty():
				var faces: PackedVector3Array = PartOverlap.faces_of([nodes[0]], t.model)
				var lo: float = INF
				var hi: float = -INF
				for v in faces:
					lo = minf(lo, v.z)
					hi = maxf(hi, v.z)
				var want: float = float(TruckSockets.socket(t.sockets_data(), "rocket_r").get("length", 0.0))
				check_near(hi - lo, want, 0.08, "%s em %s/%s: comprimento da faixa (%.2f x %.2f)" % [id, bc[0], bc[1], hi - lo, want])
				lens.append(hi - lo)
				if id in MESHY_ROCKETS:
					var body: float = want - float(st["head"]) - float(st["tail"])
					var nm: int = maxi(1, roundi(body / float(st["mid"])))
					var k: float = body / (nm * float(st["mid"]))
					check(k > 0.7 and k < 1.35, "%s em %s/%s: %d modulos do meio, cada um x%.2f" % [id, bc[0], bc[1], nm, k])
					var lod: Node3D = (nodes[0] as Node3D).get_node_or_null("part_lod1") as Node3D
					var lz: Array = [INF, -INF]
					if lod != null:
						for mi in lod.find_children("*", "MeshInstance3D", true, false):
							var m: MeshInstance3D = mi as MeshInstance3D
							var tr: Transform3D = PartFit.rel_xform(m, t.model)
							for v in m.mesh.get_faces():
								var w: Vector3 = tr * v
								lz[0] = minf(lz[0], w.z)
								lz[1] = maxf(lz[1], w.z)
					check_near(lz[1] - lz[0], want, 0.08, "%s em %s/%s: LOD1 cobre a faixa (%.2f)" % [id, bc[0], bc[1], lz[1] - lz[0]])
			OV.drop_truck(t)
		check(lens.size() >= 3, "%s: medida em %d caminhoes" % [id, lens.size()])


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
		for id in BOSS:
			if not PartRules.fits(gs.part(id), body, cab):
				continue
			var probs: Array[String] = PartFit.check_part(model, m["data"], c, id)
			check(probs.is_empty(), "%s em %s: %s" % [id, m["stem"], "; ".join(probs)])
			checked += 1
		model.free()
	check(checked >= 100, "%d combinacoes conferidas" % checked)


## Caminhao inteiro de cada chefe (as pecas da T-399/T-416/T-419 do chefe, com as NOVAS no lugar das do mesmo encaixe)
## nas 7 cabines: as novas montam, nao entram na lataria nem em outra peca.
func test_full_boss_kits_seven_cabs() -> void:
	var gs: Node = _gs()
	for kit_def in KITS:
		var owner: String = String(kit_def[0])
		var new_ids: Array = kit_def[1]
		var by_slot: Dictionary = {}
		for id in T399.ids():
			var d: PartDef = gs.part(id)
			if d.rival_exclusive == owner:
				by_slot[String(d.slot)] = id
		var later: Array = ["grille_ryujin_daichi", "roofbox_shrine_daichi", "fb_samurai_daichi", "rb_uroko_daichi"] if owner == D \
				else ["grille_neon_renji"]
		for id in later + new_ids:
			by_slot[String(gs.part(id).slot)] = id
		# T-424: o torii/leque aceita o bau (vai em cima dele, encolhido): o kit fica com os dois
		var slots: Array = by_slot.keys()
		slots.sort_custom(func(a: String, b: String) -> bool: return (0 if a == "andon" else 1) < (0 if b == "andon" else 1))
		for cb in OV.CABS:
			var cab: String = String(cb[0])
			var body: String = "canter" if String(cb[1]) == "canter" else "longo"
			var installed: Dictionary = {}
			for s in slots:
				var d: PartDef = gs.part(String(by_slot[s]))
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
				if String(r0["verdict"]) == "solta" and installed.has("roof_box") and String(da.slot) == "andon":
					r0["verdict"] = "ok"                     # (T-424: topo em cima do bau: solto da lataria e normal)
				var zones: Array = PartOverlap.zone_hits(data, String(da.slot), fa, false)
				zones = zones.filter(func(z: String) -> bool: return not (z.begins_with("rear_lamp") or z.begins_with("blinker_rear")))
				var why: String = OV.judge(da, r0, zones)
				if why != "":
					print("T421_OVERLAP ", keys[a], " ", cab, " ", r0, " ", zones)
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
	for dir in DIRS:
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
	for id in BOSS:
		var th: String = "res://assets/ui/thumbs/parts/%s.png" % id
		if FileAccess.file_exists(th):
			total += FileAccess.get_file_as_bytes(th).size()
	check_eq(n_tex, 20, "texturas: a cor de cada peca da Meshy (256/512) e a do LOD1 (128)")
	print("T421_APK bytes=%d" % total)
	check(total > 0 and total <= APK_BUDGET, "peso no APK: %.2f MB (<= %.1f MB)" % [total / 1048576.0, APK_BUDGET / 1048576.0])
