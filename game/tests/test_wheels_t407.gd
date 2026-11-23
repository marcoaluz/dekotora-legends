extends TestCase
## T-407 (lote 1 da parte 4 do 23F): 6 rodas novas geradas na Meshy (cromada de raios, prato fundo, estrela, turbina,
## neon, enferrujada de trabalho), pecas de roda como as da loja (filhas do pneu: giram e estercam).
##  - recurso e catalogo: carrega, raridade comum, fora da loja (shop_hidden + flag "wheels_t407" do editor de rivais),
##    SEM preco, SEM destaque/Fama, sem premio/fabrica/dono, textos pt-BR/en sem exclamacao, modelos e LOD existem;
##  - loja: nunca aparece nem se compra (nem no modo de teste); so o editor de rivais mostra;
##  - geometria: LOD0 <= 2.000 triangulos por roda (<= 4.500 por modelo), LOD1 <= 750 (6 rodas <= 4.500, o pior caso
##    do catalogo das pecas de roda), sem triangulo degenerado, texturas <= 1024, sem emissao da Meshy;
##  - LOD no jogo: LOD0 ate `lod_m`, LOD1 dali ate 60 m (as medidas ignoram o LOD1); qualidade Baixa = so o LOD1;
##  - materiais: cromo/dourado do jogo onde a textura e cromo/ouro; a roda neon tem a luz do jogo (lamp_cyan);
##  - encaixe medido nas 7 cabines (Lot5Fit.wheel_problems + PartOverlap: encosta sem entrar, nenhuma zona coberta),
##    uma em cada roda de fora, filha do pneu.

const IN_TREE := true
const OV := preload("res://tests/test_part_overlap_scene_t373.gd")
const FLAG := "wheels_t407"
const IDS: Array[String] = ["wheel_chrome_spokes", "wheel_deep_dish", "wheel_star", "wheel_turbine", "wheel_neon",
	"wheel_rusty_work"]
const MAX_LOD0: int = 2000          # por roda (o modelo da Meshy reduzido; pedido: <= 4.500 por modelo)
const MAX_LOD1: int = 750           # por roda: 6 rodas de fora = 4.500 (pior caso do catalogo)
const MAX_TEX: int = 1024
const CHROME: Array[String] = ["wheel_chrome_spokes", "wheel_deep_dish", "wheel_star", "wheel_turbine"]


func _gs() -> Node:
	return Engine.get_main_loop().root.get_node("GameState")


func _cat() -> AccessoryCatalog:
	return AccessoryCatalog.get_instance()


static func catalog_ids() -> Array[String]:
	var out: Array[String] = []
	for e in AccessoryCatalog.get_instance().data.get("accessories", []):
		if String((e as Dictionary).get("t407", "")) == "wheels":
			out.append(String(e["id"]))
	out.sort()
	return out


func test_resources_and_catalog() -> void:
	var want: Array[String] = IDS.duplicate()
	want.sort()
	check_eq(catalog_ids(), want, "as 6 rodas no catalogo (e so elas com t407)")
	var tx: Dictionary = {}
	for lang in ["pt-BR", "en"]:
		tx[lang] = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/%s.json" % lang))
	check(FLAG in PartUnlocks.EDITOR_FLAGS, "flag ligada pelo editor de rivais")
	for id in IDS:
		var d: PartDef = _gs().part(id)
		check(d != null, "%s carrega" % id)
		if d == null:
			continue
		check_eq(String(d.slot), "hubcaps", "%s: encaixe das rodas/calotas" % id)
		check_eq(String(d.rarity), "comum", "%s: raridade padrao" % id)
		check(d.shop_hidden and String(d.unlock_flag) == FLAG, "%s: fora da loja, flag %s" % [id, FLAG])
		check(d.price == 0 and d.fame == 16 and d.fame_required == 0 and d.fame_min == 0, "%s: sem preco, Fama so visual (16)" % id)
		check(d.reward_of == "" and d.factory_of == "" and d.rival_exclusive == "", "%s: sem forma de obter nem dono" % id)
		check(d.weight_kg > 0.0 and d.durability > 0.0 and "wheels" in d.zones, "%s: peso, durabilidade e zona" % id)
		var e: Dictionary = _cat().entry(d.accessory_id)
		check(not e.is_empty() and TruckWheels.is_wheel_part(e) and String(e.get("fit", "")) == "wheel", "%s: peca de roda" % id)
		check(bool(e.get("rare", false)), "%s: familia propria (fora das tabelas das familias)" % id)
		check(not DecoStyle.is_deco(e), "%s: material proprio (textura da Meshy), sem cor L/R" % id)
		check(ResourceLoader.exists(String(e.get("model", ""))), "%s: modelo existe" % id)
		check(ResourceLoader.exists(String(e.get("model_lod", ""))), "%s: LOD1 existe" % id)
		check(float(e.get("lod_m", 0.0)) > 0.0 and float(e.get("lod_m", 0.0)) < TruckWheels.PART_RANGE_M, "%s: distancia do LOD" % id)
		check(String(e.get("license", "")).contains("Meshy"), "%s: licenca registrada" % id)
		for lang in ["pt-BR", "en"]:
			for k in ["part." + id, "part.%s.desc" % id]:
				var t: String = String((tx[lang] as Dictionary).get(k, ""))
				check(t != "" and not t.contains("!"), "%s: texto %s" % [lang, k])


func test_never_in_shop_nor_buyable() -> void:
	var gs: Node = _gs()
	var st: Node = Engine.get_main_loop().root.get_node("Settings")
	PartUnlocks.leave_editor()
	var shop: Array = gs.all_parts().map(func(d: PartDef) -> String: return String(d.id))
	var old_money: Variant = gs.profile.get("money", 0)
	var old_dev: bool = st.dev_unlock
	gs.profile["money"] = 999999999
	for id in IDS:
		check(not id in shop, "%s nao aparece na loja" % id)
		check(gs.can_buy(gs.part(id)) != "", "%s nao se compra" % id)
		st.dev_unlock = true
		check(gs.can_buy(gs.part(id)) != "", "%s nao se compra nem no modo de teste" % id)
		st.dev_unlock = old_dev
		check(not gs.owns(id), "%s nao esta no perfil" % id)
		check(not id in TruckConfig.BOT_HUB, "%s: bots nao sorteiam" % id)
	gs.profile["money"] = old_money
	PartUnlocks.enter_editor()
	var ed: Array = gs.all_parts().map(func(d: PartDef) -> String: return String(d.id))
	for id in IDS:
		check(id in ed, "%s aparece com a flag do editor" % id)
		check(gs.can_buy(gs.part(id)) != "", "%s nao se compra nem no editor" % id)
	PartUnlocks.leave_editor()


func test_rival_editor_lists_them() -> void:
	var gs: Node = _gs()
	var prof: Dictionary = gs.profile
	var path: String = gs.save_path
	RivalSandbox.enter(gs, "boss_oyabun", 1)
	var owned: Dictionary = gs.profile.get("owned", {})
	for id in IDS:
		check(PartUnlocks.listed(gs.part(id)), "%s liberada no editor" % id)
		check(owned.has(id), "%s disponivel no caminhao do rival" % id)
	RivalSandbox.leave(gs)
	check(gs.profile == prof and gs.save_path == path, "perfil do jogador de volta")
	for id in IDS:
		check(not PartUnlocks.listed(gs.part(id)), "%s some ao sair do editor" % id)


static func _tris_of(root: Node3D) -> Array:
	var tris: Array = []
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		tris.append_array(MeshAudit.tris(m.mesh, PartFit.rel_xform(m, root)))
	return tris


static func _materials(root: Node3D) -> Array[Material]:
	var out: Array[Material] = []
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		for s in m.mesh.get_surface_count():
			out.append(m.mesh.surface_get_material(s))
	return out


func test_triangle_budget_lod_and_textures() -> void:
	for id in IDS:
		var e: Dictionary = _cat().entry(id)
		var n: Node3D = _cat().instantiate(id)
		var lod: Node3D = (load(String(e["model_lod"])) as PackedScene).instantiate() as Node3D
		var t0: Array = _tris_of(n)
		var t1: Array = _tris_of(lod)
		check(t0.size() > 800 and t0.size() <= MAX_LOD0, "%s: LOD0 %d triangulos (<= %d)" % [id, t0.size(), MAX_LOD0])
		check(t1.size() > 100 and t1.size() <= MAX_LOD1, "%s: LOD1 %d triangulos (<= %d)" % [id, t1.size(), MAX_LOD1])
		check(t1.size() * 6 <= 4500, "%s: 6 rodas no LOD1 = %d (<= 4.500)" % [id, t1.size() * 6])
		# (o importador do Godot ainda solta 0-3 triangulos do .glb que o Blender conta: tolerancia de 0,5%)
		var cat0: int = int(e.get("triangles", -1))
		check(absi(cat0 - t0.size() * 6) <= t0.size() * 6 / 200, "%s: catalogo %d = 6 rodas x LOD0 %d" % [id, cat0, t0.size() * 6])
		check(absi(int(e.get("triangles_lod", -1)) - t1.size() * 6) <= t1.size() * 6 / 200, "%s: catalogo = 6 rodas x LOD1" % id)
		for pair in [["LOD0", t0], ["LOD1", t1]]:
			var w: Dictionary = MeshAudit.winding(pair[1])
			check_eq(int(w["degenerate"]), 0, "%s %s sem triangulo degenerado" % [id, pair[0]])
		# medidas (eixo da roda em X, face para +X): raio das calotas da loja, costas na face do pneu
		var box: AABB = AABB()
		var first: bool = true
		for tri in t0:
			for k in 3:
				var p: Vector3 = (tri as Array)[k]
				box = AABB(p, Vector3.ZERO) if first else box.expand(p)
				first = false
		check(box.position.x >= -0.002 and box.end.x <= 0.14, "%s: fundo 0..0,14 m (%.3f..%.3f)" % [id, box.position.x, box.end.x])
		check(absf(box.size.y * 0.5 - 0.345) < 0.01 and absf(box.size.z * 0.5 - 0.345) < 0.01, "%s: raio 0,345 m" % id)
		for m in _materials(n) + _materials(lod):
			check(m != null, "%s: material" % id)
			if m is StandardMaterial3D:
				var sm: StandardMaterial3D = m as StandardMaterial3D
				for tex in [sm.albedo_texture, sm.orm_texture, sm.normal_texture, sm.metallic_texture, sm.roughness_texture,
						sm.emission_texture]:
					if tex != null:
						check((tex as Texture2D).get_width() <= MAX_TEX and (tex as Texture2D).get_height() <= MAX_TEX,
							"%s: textura %s <= %d" % [id, (tex as Texture2D).get_size(), MAX_TEX])
				check(sm.emission_texture == null, "%s: emissao da Meshy descartada (%s)" % [id, sm.resource_name])
		n.free()
		lod.free()


func test_materials_chrome_and_neon_light() -> void:
	for id in IDS:
		var names: Array = []
		var n: Node3D = _cat().instantiate(id)
		for m in _materials(n):
			names.append(m.resource_name)
		n.free()
		var e: Dictionary = _cat().entry(id)
		for nm in names:
			check(nm in e.get("materials_used", []), "%s: material %s no catalogo" % [id, nm])
		if id in CHROME:
			check("chrome" in names, "%s: cromo do jogo (matcap)" % id)
		if id == "wheel_star":
			check("paint_gold" in names, "estrela dourada (matcap dourado)")
		if id == "wheel_rusty_work":
			check(not "chrome" in names and not "paint_gold" in names, "enferrujada: so textura")
		if id == "wheel_neon":
			check("lamp_cyan" in names, "neon: luz do jogo (lamp_cyan)")
			check(PartLights.has_lights(e), "neon: a ficha mostra o modo das luzes")
		else:
			check(not PartLights.has_lights(e), "%s: sem luz" % id)


## No caminhao: uma em cada roda de fora, filha do pneu (gira/esterca), LOD por distancia; qualidade Baixa = so o LOD1.
func test_mounted_on_wheels_with_lod() -> void:
	var gs: Node = _gs()
	var st: Node = Engine.get_main_loop().root.get_node("Settings")
	var t: TruckNode = OV.make_truck("base", "chata")
	for id in IDS:
		var e: Dictionary = _cat().entry(id)
		var defs: Array[PartDef] = [gs.part(id)]
		t.apply_loadout(defs, {})
		var nodes: Array = t.part_nodes(id)
		check_eq(nodes.size(), t.wheels.outer_wheels().size(), "%s: uma por roda de fora" % id)
		for n in nodes:
			var p: Node = (n as Node).get_parent()
			check(p != null and String(p.name).begins_with("wheel_"), "%s: filha do pneu (%s)" % [id, p.name if p else "?"])
			var lod: Node = (n as Node).get_node_or_null("part_lod1")
			check(lod != null, "%s: LOD1 montado" % id)
			for mi in (n as Node).find_children("*", "MeshInstance3D", true, false):
				var m: MeshInstance3D = mi as MeshInstance3D
				if lod != null and lod.is_ancestor_of(m):
					check(m.has_meta("part_lod") and is_equal_approx(m.visibility_range_begin, float(e["lod_m"])) \
						and is_equal_approx(m.visibility_range_end, TruckWheels.PART_RANGE_M), "%s: LOD1 de lod_m a 60 m" % id)
				else:
					check(m.visible and is_equal_approx(m.visibility_range_end, float(e["lod_m"])), "%s: LOD0 ate lod_m" % id)
		if id == "wheel_neon":
			check(t.part_light_mode(id) >= 0, "neon montada usa o material de luz do jogo")
		var faces: PackedVector3Array = OV.part_faces(t, gs.part(id))
		var n0: int = 0
		for mi in (nodes[0] as Node).find_children("*", "MeshInstance3D", true, false):
			if not (mi as Node).has_meta("part_lod"):
				n0 += ((mi as MeshInstance3D).mesh.get_faces().size() / 3)
		check_eq(faces.size() / 3, n0 * nodes.size(), "%s: as medidas contam so o LOD0" % id)
	var old_q: int = int(st.quality)
	st.quality = 0
	var defs2: Array[PartDef] = [gs.part("wheel_turbine")]
	t.apply_loadout(defs2, {})
	for n in t.part_nodes("wheel_turbine"):
		for mi in (n as Node).find_children("*", "MeshInstance3D", true, false):
			var m: MeshInstance3D = mi as MeshInstance3D
			if m.has_meta("part_lod"):
				check(m.visible and m.visibility_range_begin == 0.0, "qualidade Baixa: LOD1 desde perto")
			else:
				check(not m.visible, "qualidade Baixa: LOD0 escondido")
	st.quality = old_q
	OV.drop_truck(t)


## Encaixe medido do jogo nas 7 cabines: dentro da roda e ate 0,85 do aro (Lot5Fit.wheel_problems), encosta na face do
## pneu sem entrar nem ficar solta (PartOverlap) e nenhuma zona protegida coberta (regra do prompt 17).
func test_fit_seven_cabs() -> void:
	var gs: Node = _gs()
	var c := AccessoryCatalog.new()
	c.reload()
	var checked: int = 0
	for cb in OV.CABS:
		var cab: String = String(cb[0])
		var body: String = "canter" if String(cb[1]) == "canter" else "base"
		var t: TruckNode = OV.make_truck(body, cab)
		var solid: PartOverlap.Solid = OV.truck_solid(t)
		for id in IDS:
			var d: PartDef = gs.part(id)
			check(PartRules.fits(d, body, cab), "%s cabe em %s/%s" % [id, cab, body])
			var probs: Array[String] = PartFit.check_part(t.model, t.sockets_data(), c, id)
			check(probs.is_empty(), "%s em %s/%s: %s" % [id, cab, body, "; ".join(probs)])
			var defs: Array[PartDef] = [d]
			var faces: Dictionary = OV.mount(t, defs)
			var f: PackedVector3Array = faces[id]
			check(not f.is_empty(), "%s montou em %s" % [id, cab])
			if not f.is_empty():
				var r: Dictionary = PartOverlap.against(f, solid)
				var zones: Array = PartOverlap.zone_hits(t.sockets_data(), String(d.slot), f, true)
				var why: String = OV.judge(d, r, zones)
				check(why == "", "%s em %s/%s: %s" % [id, cab, body, why])
			OV.unmount(t, defs)
			checked += 1
		OV.drop_truck(t)
	check_eq(checked, IDS.size() * OV.CABS.size(), "6 rodas x 7 cabines")
