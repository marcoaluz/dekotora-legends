extends TestCase
## T-399 lote 1 (pecas exclusivas dos 2 ultimos chefes; docs/DECISOES.md e docs/CONFERENCIA_MARCO.md, secao T-399):
##  - recurso e catalogo: carrega, lendaria, fora da loja (shop_hidden + flag do editor), preco 0, sem premio/fabrica,
##    exclusiva do rival certo (Daichi = boss_oyabun, Renji = boss_suit), textos pt-BR/en;
##  - uma peca por encaixe por chefe (os encaixes do lote 1) e nenhum aviso de exclusiva nos dados de hoje;
##  - loja: nunca aparece nem se compra (nem no modo de teste); so o editor de rivais mostra (perfil-sandbox, "possuidas");
##  - geometria: pior caso <= 4.500 triangulos, sem triangulo virado/degenerado e sem z-fighting;
##  - encaixe medido (PartFit.check_part) nas cargas dos chefes (base, longo, bau de aluminio) x 6 cabines + Canter;
##  - o caminhao inteiro de cada chefe montado pelo jogo nas 7 cabines: cada peca x caminhao (PartOverlap, zonas) e cada
##    peca x outra peca (nunca enterrada); o bau do dragao vai em cima do deque do Daichi;
##  - animacao propria (bau do dragao: onda; coroa: sequencia) e os desenhos novos do neon de chao;
##  - peso no APK (modelos .glb + previa + miniaturas) dentro do limite.

const IN_TREE := true
const OV := preload("res://tests/test_part_overlap_scene_t373.gd")
const PF := preload("res://tests/test_part_fit.gd")
const MAX_TRIS: int = 4500
const APK_BUDGET: int = 3 * 1024 * 1024        # bytes (glb + previas + miniaturas das 19 pecas)
const FLAG := "boss_parts_t399"
const BOSSES: Dictionary = {"boss_oyabun": "daichi", "boss_suit": "renji"}
## Encaixes do lote 1 (um por chefe); o bau de teto so do Daichi (a peca epica do Renji ocupa o deque frontal).
const SLOTS: Dictionary = {
	"boss_oyabun": ["hubcaps", "front_bumper", "rear_bumper", "grille", "visor", "side_skirts", "exhaust_stacks", "underglow",
		"andon", "roof_box"],
	"boss_suit": ["hubcaps", "front_bumper", "rear_bumper", "grille", "visor", "side_skirts", "exhaust_stacks", "underglow",
		"andon"],
}
const ANIM: Dictionary = {"roofbox_ryu_daichi": "wave", "deck_crown_renji": "sequence"}
const BODIES: Array[String] = ["base", "longo", "alubox"]
## Faces no mesmo plano que vem do kit compartilhado (caixa da placa t231_kit.plate_box e friso de cima do traseiro
## rear_t231._lip): iguais nas pecas da loja (rb_target, fb_box_steps); escondidas atras da moldura.
const KIT_COPLANAR: Dictionary = {"chrome x deco_trim": 4, "deco_trim x chrome": 4, "chrome x deco_body": 2, "deco_body x chrome": 2}


func _gs() -> Node:
	return Engine.get_main_loop().root.get_node("GameState")


func _cat() -> AccessoryCatalog:
	return AccessoryCatalog.get_instance()


## Ids das pecas da T-399 (pelo catalogo: "boss_t399" = dono).
static func ids() -> Array[String]:
	var out: Array[String] = []
	for e in AccessoryCatalog.get_instance().data.get("accessories", []):
		if (e as Dictionary).has("boss_t399"):
			out.append(String(e["id"]))
	out.sort()
	return out


func test_resources_and_catalog() -> void:
	var gs: Node = _gs()
	var all: Array[String] = ids()
	check_eq(all.size(), 19, "19 pecas no lote 1 (10 do Daichi, 9 do Renji)")
	var tx: Dictionary = {}
	for lang in ["pt-BR", "en"]:
		tx[lang] = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/%s.json" % lang))
	for id in all:
		var d: PartDef = gs.part(id)
		check(d != null, "%s carrega" % id)
		if d == null:
			continue
		var e: Dictionary = _cat().entry(d.accessory_id)
		var owner: String = String(e.get("boss_t399", ""))
		check_eq(d.rival_exclusive, owner, "%s exclusiva do rival certo" % id)
		check(owner in BOSSES, "%s: dono e um dos 2 chefes (%s)" % [id, owner])
		check(id.ends_with("_" + String(BOSSES.get(owner, "?"))), "%s: nome termina com o chefe" % id)
		var rv: RivalDef = RivalCatalog.find(owner)
		check(rv != null and rv.boss, "%s: o dono existe e e chefe" % id)
		check_eq(String(d.rarity), "lendaria", "%s raridade" % id)
		check(d.shop_hidden, "%s fora da loja" % id)
		check_eq(String(d.unlock_flag), FLAG, "%s flag" % id)
		check(FLAG in PartUnlocks.EDITOR_FLAGS, "flag ligada pelo editor de rivais")
		check(d.price == 0 and d.fame_required == 0 and d.fame_min == 0, "%s sem preco nem trava de Fama" % id)
		check(d.fame > 0 and d.fame <= 50, "%s destaque proposto na faixa do jogo (%d)" % [id, d.fame])
		check(d.weight_kg > 0.0 and d.durability > 0.0, "%s peso e durabilidade" % id)
		check(d.reward_of == "" and d.factory_of == "", "%s sem premio nem fabrica (premios adiados pelo Marco)" % id)
		check(not e.is_empty(), "%s no catalogo" % id)
		check_eq(String(e.get("style", "")), "deco", "%s peca da oficina (cor L/R, dano igual)" % id)
		check(bool(e.get("rare", false)), "%s familia propria (fora das tabelas das familias)" % id)
		check(ResourceLoader.exists(String(e.get("model", ""))), "%s modelo existe" % id)
		check((e.get("fit_warnings", []) as Array).is_empty(), "%s sem aviso de orcamento" % id)
		for lang in ["pt-BR", "en"]:
			for k in ["part." + id, "part.%s.desc" % id]:
				var t: String = String((tx[lang] as Dictionary).get(k, ""))
				check(t != "" and not t.contains("!"), "%s: texto %s" % [lang, k])
		if String(d.slot) == "grille":
			check_eq(Array(d.fit_cabs), ["chata", "jac", "curta", "canter"], "%s: grade da familia japonesa" % id)


func test_one_part_per_slot_per_boss() -> void:
	var gs: Node = _gs()
	var by: Dictionary = {}
	for id in ids():
		var d: PartDef = gs.part(id)
		var k: String = "%s|%s" % [d.rival_exclusive, d.slot]
		check(not by.has(k), "%s: so uma exclusiva por encaixe (%s ja tem %s)" % [id, k, by.get(k, "")])
		by[k] = id
	for owner in SLOTS:
		for slot in SLOTS[owner]:
			check(by.has("%s|%s" % [owner, slot]), "%s tem peca em %s" % [owner, slot])
	check(RivalExclusive.current().is_empty(), "dados de hoje sem aviso de exclusiva: %s" % [RivalExclusive.current()])


func test_never_in_shop_nor_buyable() -> void:
	var gs: Node = _gs()
	var st: Node = Engine.get_main_loop().root.get_node("Settings")
	PartUnlocks.leave_editor()
	var shop: Array = gs.all_parts().map(func(d: PartDef) -> String: return String(d.id))
	var old_money: Variant = gs.profile.get("money", 0)
	var old_dev: bool = st.dev_unlock
	gs.profile["money"] = 999999999
	for id in ids():
		check(not id in shop, "%s nao aparece na loja" % id)
		check(gs.can_buy(gs.part(id)) != "", "%s nao se compra" % id)
		st.dev_unlock = true
		check(gs.can_buy(gs.part(id)) != "", "%s nao se compra nem no modo de teste" % id)
		st.dev_unlock = old_dev
		check(not gs.owns(id), "%s nao esta no perfil" % id)
	gs.profile["money"] = old_money
	PartUnlocks.enter_editor()
	var ed: Array = gs.all_parts().map(func(d: PartDef) -> String: return String(d.id))
	for id in ids():
		check(id in ed, "%s aparece com a flag do editor" % id)
		check(gs.can_buy(gs.part(id)) != "", "%s nao se compra nem no editor" % id)
	PartUnlocks.leave_editor()


func test_rival_editor_shows_them_with_label() -> void:
	var gs: Node = _gs()
	var prof: Dictionary = gs.profile
	var path: String = gs.save_path
	for owner in BOSSES:
		RivalSandbox.enter(gs, owner, 1)
		var owned: Dictionary = gs.profile.get("owned", {})
		var rv: RivalDef = RivalCatalog.find(owner)
		for id in ids():
			var d: PartDef = gs.part(id)
			check(PartUnlocks.listed(d), "%s liberada no editor (%s)" % [id, owner])
			check(owned.has(id), "%s disponivel no caminhao do rival %s" % [id, owner])
			if d.rival_exclusive == owner:
				check(RivalExclusive.label(d).contains(RivalDef.shown_name(rv)), "%s: rotulo %s" % [id, RivalExclusive.label(d)])
		RivalSandbox.leave(gs)
	check(gs.profile == prof and gs.save_path == path, "perfil do jogador de volta")
	for id in ids():
		check(not PartUnlocks.listed(gs.part(id)), "%s some ao sair do editor" % id)


func test_triangle_budget_and_clean_geometry() -> void:
	for id in ids():
		var e: Dictionary = _cat().entry(id)
		check(int(e.get("triangles", 0)) <= MAX_TRIS, "%s: pior caso %d <= %d" % [id, int(e.get("triangles", 0)), MAX_TRIS])
		if String(e.get("fit", "")) in ["skirt", "underglow"]:
			continue                                     # (montadas pelo jogo: medidas no encaixe abaixo)
		var n: Node3D = _cat().instantiate(id)
		var tris: Array = []
		for mi in n.find_children("*", "MeshInstance3D", true, false):
			var m: MeshInstance3D = mi as MeshInstance3D
			tris.append_array(MeshAudit.tris(m.mesh, PartFit.rel_xform(m, n)))
		var mult: int = 6 if String(e.get("fit", "")) == "wheel" else 2 if String(e.get("fit", "")) == "stack" else 1
		check_eq(tris.size() * mult, int(e.get("triangles", -1)), "%s: triangulos do catalogo = do modelo" % id)
		var w: Dictionary = MeshAudit.winding(tris)
		check_eq(int(w["flipped"]), 0, "%s sem triangulo virado" % id)
		check_eq(int(w["degenerate"]), 0, "%s sem triangulo degenerado" % id)
		var cp: Dictionary = MeshAudit.coplanar(tris)
		var bad: Array = []
		for k in cp["by_mat"]:                           # (caixa da placa e friso do traseiro: as mesmas faces das pecas da
			var pair: Array = String(k).split(" x ")      #  loja, kit t231; ver rb_target e fb_box_steps)
			if pair[0] == pair[1] or (KIT_COPLANAR.has(k) and int(cp["by_mat"][k]) <= int(KIT_COPLANAR[k])):
				continue
			bad.append("%s: %d" % [k, cp["by_mat"][k]])
		check(bad.is_empty(), "%s sem z-fighting %s" % [id, bad])
		n.free()


## Encaixe medido do jogo (caixa do encaixe, zonas protegidas, assento por raios) nas cargas dos chefes x 6 cabines + Canter.
func test_fit_boss_bodies() -> void:
	var gs: Node = _gs()
	var c := AccessoryCatalog.new()
	c.reload()
	var checked: int = 0
	for m in PF.models():
		if not (String(m["body"]) in BODIES or String(m["stem"]) == "dekotora_truck_canter"):
			continue
		var model: Node3D = PartFit.load_model(m["path"], m["body"], m["cab"])
		var body: String = "canter" if String(m["stem"]) == "dekotora_truck_canter" else String(m["body"])
		var cab: String = "canter" if body == "canter" else String(m["cab"])
		for id in ids():
			if not PartRules.fits(gs.part(id), body, cab):
				continue
			var probs: Array[String] = PartFit.check_part(model, m["data"], c, id)
			check(probs.is_empty(), "%s em %s: %s" % [id, m["stem"], "; ".join(probs)])
			checked += 1
		model.free()
	check(checked >= 19 * 12, "%d combinacoes conferidas" % checked)


## Onde cada peca cabe pela regra (loja/servidor): grade so nas cabines japonesas; o resto em todas as cabines.
func test_rules_where_they_fit() -> void:
	var gs: Node = _gs()
	for cb in OV.CABS:
		var cab: String = String(cb[0])
		var body: String = "canter" if String(cb[1]) == "canter" else "base"
		for id in ids():
			var d: PartDef = gs.part(id)
			var want: bool = String(d.slot) != "grille" or cab in ["chata", "jac", "curta", "canter"]
			check_eq(PartRules.fits(d, body, cab), want, "%s cabe em %s/%s" % [id, body, cab])


## O caminhao inteiro de cada chefe (todas as pecas dele juntas), montado pelo jogo nas 7 cabines (carga do chefe; Canter):
## cada peca x caminhao (encosta sem entrar, nenhuma zona) e cada peca x outra peca (nunca enterrada).
func test_full_boss_kits_on_seven_cabs() -> void:
	var gs: Node = _gs()
	for owner in BOSSES:
		var kit: Array[PartDef] = []
		for id in ids():
			if gs.part(id).rival_exclusive == owner:
				kit.append(gs.part(id))
		for cb in OV.CABS:
			var cab: String = String(cb[0])
			var body: String = "canter" if String(cb[1]) == "canter" else ("longo" if owner == "boss_oyabun" else "alubox")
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
			for a in keys.size():
				var da: PartDef = gs.part(keys[a])
				var fa: PackedVector3Array = faces[keys[a]]
				check(not fa.is_empty(), "%s montou em %s/%s" % [keys[a], cab, body])
				if fa.is_empty():
					continue
				var wheel: bool = TruckWheels.is_wheel_part(_cat().entry(da.accessory_id))
				var r0: Dictionary = PartOverlap.against(fa, solid)
				if String(r0["verdict"]) == "solta" and String(da.slot) == "roof_box":
					r0["verdict"] = "ok"                     # (em cima do deque: solta da lataria e normal)
				var zones: Array = PartOverlap.zone_hits(data, String(da.slot), fa, wheel)
				zones = zones.filter(func(z: String) -> bool: return not (z.begins_with("rear_lamp") or z.begins_with("blinker_rear")))
				var why: String = OV.judge(da, r0, zones)
				check(why == "", "%s (%s/%s): %s" % [keys[a], cab, body, why])
				for b in range(a + 1, keys.size()):
					var r: Dictionary = PartOverlap.pair(fa, faces[keys[b]])
					check(String(r["verdict"]) != "enterrada", "%s x %s em %s/%s entram %.3f m" % [keys[a], keys[b], cab, body,
						maxf(float(r["depth_max"]), float(r["cross_depth"]))])
			OV.unmount(t, defs)
			OV.drop_truck(t)


func test_dragon_box_goes_on_daichi_deck() -> void:
	for cb in OV.CABS:
		var cab: String = String(cb[0])
		var body: String = "canter" if String(cb[1]) == "canter" else "longo"
		var data: Dictionary = DeckStack.truck_data(body, cab)
		var arr: Dictionary = RoofBox.arrange(data, "deck_oyabun_daichi", "roofbox_ryu_daichi", RoofBox.POS_TOP)
		check(not arr.is_empty() and String(arr["pos"]) == RoofBox.POS_TOP, "bau do dragao em cima do deque do Daichi em %s" % cab)
		check(RoofBox.arrange(data, "deck_oyabun_daichi", "roofbox_ryu_daichi", RoofBox.POS_UNDER).get("pos", "") == RoofBox.POS_TOP,
			"por baixo nao (o dragao fica por cima) em %s" % cab)
		check(RoofBox.arrange(data, "deck_crown_renji", "roofbox_ryu_daichi", RoofBox.POS_TOP).is_empty(),
			"a coroa (peca epica) nao leva nada junto em %s" % cab)


## Fases (UV.x) das luzes de uma peca montada com a animacao propria (como tests/test_rare_roofs_t382.gd).
static func _phases(t: TruckNode, id: String, want: int) -> Dictionary:
	var out: Dictionary = {}
	for n in t.part_nodes(id):
		for mi in (n as Node).find_children("*", "MeshInstance3D", true, false):
			var m: MeshInstance3D = mi as MeshInstance3D
			for s in (m.mesh.get_surface_count() if m.mesh != null else 0):
				var mat: Material = m.get_active_material(s)
				var pv: Variant = (mat as ShaderMaterial).get_shader_parameter("pattern") if mat is ShaderMaterial else null
				if pv == null or int(pv) != want:
					continue
				for p in m.mesh.surface_get_arrays(s)[Mesh.ARRAY_TEX_UV]:
					out[snappedf((p as Vector2).x, 0.001)] = true
	return out


func test_own_light_animation() -> void:
	var gs: Node = _gs()
	var t: TruckNode = OV.make_truck("base", "chata")
	for id in ANIM:
		var e: Dictionary = _cat().entry(id)
		check_eq(String(e.get("light_anim", "")), String(ANIM[id]), "%s animacao" % id)
		var idx: int = LightPatterns.signature_index(String(ANIM[id]))
		check(not PartLights.has_lights(e), "%s: sem escolha de modo (a animacao e da peca)" % id)
		var defs: Array[PartDef] = [gs.part(id)]
		t.apply_loadout(defs, {})
		check_eq(t.part_light_mode(id), idx, "%s montada usa a animacao propria" % id)
		var ph: Array = _phases(t, id, idx).keys()
		check(ph.size() >= 8, "%s: %d fases diferentes (a luz anda)" % [id, ph.size()])
	OV.drop_truck(t)


func test_underglow_designs() -> void:
	check("uroko" in UnderglowFit.KINDS and "deco" in UnderglowFit.KINDS, "desenhos novos do neon de chao")
	var gs: Node = _gs()
	for id in ["underglow_ryu_daichi", "underglow_deco_renji"]:
		var t: TruckNode = OV.make_truck("base", "chata")
		var defs: Array[PartDef] = [gs.part(id)]
		t.apply_loadout(defs, {})
		var nodes: Array = t.part_nodes(id)
		check_eq(nodes.size(), 2, "%s nos 2 lados" % id)
		for n in nodes:
			check(int((n as Node).get_meta("underglow_spans", 0)) > 0, "%s: trechos entre as rodas" % id)
			var tris: int = int((n as Node).get_meta("underglow_tris", 0))
			check(tris > 0 and tris * 2 <= int(_cat().entry(id).get("triangles", 0)), "%s: %d triangulos por lado" % [id, tris])
		OV.drop_truck(t)


func test_apk_weight_budget() -> void:
	var total: int = 0
	for id in ids():
		var e: Dictionary = _cat().entry(id)
		var files: Array[String] = []
		if String(e.get("model", "")).contains("/boss_t399/"):
			files.append(String(e["model"]))
		files.append("res://assets/ui/thumbs/parts/%s.png" % id)     # (as previas ficam fora do jogo: previews/.gdignore)
		for f in files:
			if FileAccess.file_exists(f):
				total += FileAccess.get_file_as_bytes(f).size()
	check(total > 0 and total <= APK_BUDGET, "peso no APK: %d bytes (<= %d)" % [total, APK_BUDGET])
