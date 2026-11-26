extends TestCase
## T-382 (tetos raros: torii, leque e pagode; docs/AUDITORIA_PECAS.md "Tetos raros (T-382)"):
##  - recurso: carrega, raridade "rara", sem preco/ganho/Fama (economia congelada), fora da loja (shop_hidden + flag);
##  - loja: nunca aparece na lista nem se compra (nem com o modo de teste); so o editor de rivais liga a flag;
##  - triangulos dentro do orcamento (<= 4.500) e geometria limpa (sem triangulo virado, degenerado ou z-fighting);
##  - encaixe nas 7 cabines (PartFit + PartOverlap do teste T-373: encosta sem entrar, nenhuma zona protegida coberta);
##  - animacao propria: cada elemento (lanterna, painel, andar) tem a sua fase e elas sao diferentes;
##  - exclusiva do rival: rotulo e os avisos de colisao (outro rival usando, duas no mesmo encaixe, rival inexistente).

const IN_TREE := true
const IDS: Array[String] = ["deck_torii", "deck_sensu", "deck_pagoda"]
const ANIM: Dictionary = {"deck_torii": "wave", "deck_sensu": "sequence", "deck_pagoda": "tiers"}
## Quantos elementos com fase propria cada peca tem (7 lanternas, 9 paineis, 3 andares).
const ELEMENTS: Dictionary = {"deck_torii": 7, "deck_sensu": 9, "deck_pagoda": 3}
const MAX_TRIS: int = 4500
const OV := preload("res://tests/test_part_overlap_scene_t373.gd")
const PF := preload("res://tests/test_part_fit.gd")


func _gs() -> Node:
	return Engine.get_main_loop().root.get_node("GameState")


func _cat() -> AccessoryCatalog:
	return AccessoryCatalog.get_instance()


func test_resources_load_rare_and_hidden() -> void:
	var gs: Node = _gs()
	for id in IDS:
		var d: PartDef = gs.part(id)
		check(d != null, "%s carrega" % id)
		if d == null:
			continue
		check_eq(String(d.slot), "andon", "%s no deque frontal" % id)
		check_eq(String(d.rarity), "rara", "%s raridade" % id)
		check(d.shop_hidden, "%s fora da loja" % id)
		check_eq(String(d.unlock_flag), "rare_roofs_t382", "%s flag do editor" % id)
		check(String(d.unlock_flag) in PartUnlocks.EDITOR_FLAGS, "%s: a flag e uma das do editor de rivais" % id)
		check(d.price == 0 and d.fame == 30 and d.fame_required == 0 and d.fame_min == 0, "%s sem preco/ganho (Fama 30 so visual)" % id)
		check(d.reward_of == "" and d.factory_of == "", "%s sem forma de obter (nem premio, nem fabrica)" % id)
		check_eq(d.rival_exclusive, "", "%s ainda sem dono (decisao do Marco)" % id)
		var e: Dictionary = _cat().entry(d.accessory_id)
		check(not e.is_empty(), "%s no catalogo" % id)
		check_eq(String(e.get("socket", "")), "andon", "%s encaixe" % id)
		check_eq(String(e.get("style", "")), "deco", "%s peca da oficina (cor L/R, dano igual)" % id)
		check(e.get("stack", null) == null, "%s nao empilha" % id)
		check_eq(String(e.get("light_anim", "")), String(ANIM[id]), "%s animacao" % id)
		check(ResourceLoader.exists(String(e.get("model", ""))), "%s modelo existe" % id)
		for lang in ["pt-BR", "en"]:
			var tx: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/%s.json" % lang))
			for k in ["part." + id, "part.%s.desc" % id]:
				check(tx.has(k) and String(tx[k]) != "", "%s: texto %s" % [lang, k])
				check(not String(tx.get(k, "")).contains("!"), "%s: %s sem exclamacao" % [lang, k])


func test_never_in_shop_nor_buyable() -> void:
	var gs: Node = _gs()
	var st: Node = Engine.get_main_loop().root.get_node("Settings")
	PartUnlocks.leave_editor()
	var shop: Array = gs.all_parts().map(func(d: PartDef) -> String: return String(d.id))
	var andon: Array = gs.parts_for_slot("andon").map(func(d: PartDef) -> String: return String(d.id))
	var old_money: Variant = gs.profile.get("money", 0)
	var old_dev: bool = st.dev_unlock
	gs.profile["money"] = 999999999
	for id in IDS:
		check(not id in shop, "%s nao aparece na loja" % id)
		check(not id in andon, "%s nao aparece no deque frontal da loja" % id)
		check(gs.can_buy(gs.part(id)) != "", "%s nao se compra" % id)
		st.dev_unlock = true
		check(gs.can_buy(gs.part(id)) != "", "%s nao se compra nem no modo de teste" % id)
		st.dev_unlock = old_dev
		check(not gs.owns(id), "%s nao esta no perfil" % id)
	gs.profile["money"] = old_money
	PartUnlocks.enter_editor()                          # editor de rivais: aparecem (ainda sem compra)
	var ed: Array = gs.all_parts().map(func(d: PartDef) -> String: return String(d.id))
	for id in IDS:
		check(id in ed, "%s aparece com a flag do editor" % id)
		check(gs.can_buy(gs.part(id)) != "", "%s nao se compra nem no editor" % id)
	PartUnlocks.leave_editor()
	check(not gs.all_parts().any(func(d: PartDef) -> bool: return String(d.id) in IDS), "flag desligada: somem de novo")


func test_rival_sandbox_turns_the_flag_on_and_off() -> void:
	var gs: Node = _gs()
	var prof: Dictionary = gs.profile
	var path: String = gs.save_path
	RivalSandbox.enter(gs, "rival_coast", 1)
	var owned: Dictionary = gs.profile.get("owned", {})
	for id in IDS:
		check(PartUnlocks.listed(gs.part(id)), "%s liberada no editor de rivais" % id)
		check(owned.has(id), "%s disponivel no caminhao do rival (perfil-sandbox)" % id)
	RivalSandbox.leave(gs)
	check(gs.profile == prof and gs.save_path == path, "perfil do jogador de volta")
	for id in IDS:
		check(not PartUnlocks.listed(gs.part(id)), "%s some ao sair do editor" % id)


func test_triangle_budget_and_clean_geometry() -> void:
	var deck_max: int = 0
	for e in _cat().data.get("accessories", []):
		if String(e.get("socket", "")) == "andon" and not String(e["id"]) in IDS and not e.has("roofbox"):
			deck_max = maxi(deck_max, int(e.get("triangles", 0)))
	for id in IDS:
		var n: Node3D = _cat().instantiate(id)
		var tris: Array = []
		for mi in n.find_children("*", "MeshInstance3D", true, false):
			var m: MeshInstance3D = mi as MeshInstance3D
			tris.append_array(MeshAudit.tris(m.mesh, PartFit.rel_xform(m, n)))
		check(tris.size() <= MAX_TRIS, "%s: %d triangulos (<= %d; deque mais pesado %d)" % [id, tris.size(), MAX_TRIS, deck_max])
		check_eq(tris.size(), int(_cat().entry(id).get("triangles", -1)), "%s: triangulos do catalogo = do modelo" % id)
		var w: Dictionary = MeshAudit.winding(tris)
		check_eq(int(w["flipped"]), 0, "%s sem triangulo virado" % id)
		check_eq(int(w["degenerate"]), 0, "%s sem triangulo degenerado" % id)
		var cp: Dictionary = MeshAudit.coplanar(tris)
		check_eq(int(cp["mixed"]), 0, "%s sem z-fighting (faces no mesmo plano com materiais diferentes)" % id)
		n.free()


## Encaixe medido (caixa do encaixe, zonas protegidas, assento por raios: PartFit.check_part) em TODOS os modelos
## (cabine x carga + Canter), como os deques do lote 1 em tests/test_part_fit.gd.
func test_fit_every_model() -> void:
	var c := AccessoryCatalog.new()
	c.reload()
	var deck: Array[String] = PartFit.socket_parts(c, ["andon"])
	var rare: Array[String] = PartFit.socket_parts(c, ["andon", "rare"])
	for id in IDS:
		check(not id in deck and id in rare, "%s: familia propria (fora das tabelas do deque)" % id)
	var checked: int = 0
	for m in PF.models():
		if m["body"] == "carreta":
			continue
		var model: Node3D = PartFit.load_model(m["path"], m["body"], m["cab"])
		for id in IDS:
			var probs: Array[String] = PartFit.check_part(model, m["data"], c, id)
			check(probs.is_empty(), "%s em %s: %s" % [id, m["stem"], "; ".join(probs)])
			checked += 1
		model.free()
	check(checked >= 17 * 3, "%d combinacoes conferidas" % checked)


## Montado pelo jogo (TruckNode, com assento e PartNudge) nas 7 cabines e medido com PartOverlap (regra do prompt 17).
func test_fit_all_seven_cabs() -> void:
	var gs: Node = _gs()
	for cb in OV.CABS:
		var cab: String = String(cb[0])
		var body: String = "canter" if String(cb[1]) == "canter" else "base"
		for id in IDS:
			check(PartRules.fits(gs.part(id), body, cab), "%s cabe pela regra em %s" % [id, cab])
		var t: TruckNode = OV.make_truck(body, cab)
		var solid: PartOverlap.Solid = null
		for id in IDS:
			var d: PartDef = gs.part(id)
			var defs: Array[PartDef] = [d]
			var f: PackedVector3Array = OV.mount(t, defs)[id]
			check(not f.is_empty(), "%s montou em %s" % [id, cab])
			if solid == null:
				solid = OV.truck_solid(t)
			var r: Dictionary = PartOverlap.against(f, solid)
			var zones: Array = PartOverlap.zone_hits(t.sockets_data(), String(d.slot), f)
			var why: String = OV.judge(d, r, zones)
			check(why == "", "%s em %s: %s" % [id, cab, why])
			OV.unmount(t, defs)
		OV.drop_truck(t)


## Fases (UV.x) das luzes animadas de uma peca montada: {fase arredondada: true}.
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
				var uv: PackedVector2Array = m.mesh.surface_get_arrays(s)[Mesh.ARRAY_TEX_UV]
				for p in uv:
					out[snappedf(p.x, 0.001)] = true
	return out


func test_each_animation_has_distinct_phases() -> void:
	check(LightPatterns.shader_code().contains("signature_k"), "o shader das lampadas tem as animacoes proprias")
	var gs: Node = _gs()
	var t: TruckNode = OV.make_truck("base", "chata")
	for id in IDS:
		var d: PartDef = gs.part(id)
		var e: Dictionary = _cat().entry(d.accessory_id)
		var idx: int = LightPatterns.signature_index(String(ANIM[id]))
		check(idx >= 4, "%s: indice proprio no shader (%d)" % [id, idx])
		check(not PartLights.has_lights(e), "%s: sem escolha de modo (a animacao e da peca)" % id)
		var defs: Array[PartDef] = [d]
		t.apply_loadout(defs, {})
		t.set_light_pattern("alternate")                # o padrao do caminhao nao mexe na animacao da peca
		check_eq(t.part_light_mode(id), idx, "%s montada usa a animacao propria" % id)
		var ph: Array = _phases(t, id, idx).keys()
		ph.sort()
		check(ph.size() >= int(ELEMENTS[id]), "%s: %d fases diferentes (>= %d elementos): %s" % [id, ph.size(), ELEMENTS[id], ph])
		# o instante de maior brilho (ou em que acende) de cada fase e diferente: a luz anda de um elemento para o outro
		var peaks: Dictionary = {}
		for p in ph:
			var best_t: float = 0.0
			var best: float = -1.0
			var lit_at: float = -1.0
			for k in 400:
				var tt: float = k * 0.025
				var v: float = LightPatterns.signature_k(idx, float(p), tt)
				if v > best + 1e-4:
					best = v
					best_t = tt
				if lit_at < 0.0 and v > 0.5:
					lit_at = tt
			peaks[snappedf(lit_at if idx == 5 else best_t, 0.025)] = true
			var lo: float = 9.0
			var hi: float = -9.0
			for k in 200:
				var v2: float = LightPatterns.signature_k(idx, float(p), k * 0.05)
				lo = minf(lo, v2)
				hi = maxf(hi, v2)
			check(hi - lo > 0.5, "%s fase %.3f acende e apaga (%.2f..%.2f)" % [id, float(p), lo, hi])
		check(peaks.size() >= mini(ph.size(), int(ELEMENTS[id])), "%s: cada fase acende num instante diferente (%d de %d)" % [id, peaks.size(), ph.size()])
		t.set_light_pattern("steady")
	OV.drop_truck(t)


func test_damage_like_other_workshop_parts() -> void:
	var gs: Node = _gs()
	var t: TruckNode = OV.make_truck("base", "chata")
	for id in IDS:
		var defs: Array[PartDef] = [gs.part(id)]
		t.apply_loadout(defs, {})
		t.set_part_state(id, "broken")
		var n: Node3D = t.part_nodes(id)[0]
		check(n.visible, "%s quebrada continua no lugar (dano sem buraco)" % id)
		var lit: int = 0
		for mi in n.find_children("*", "MeshInstance3D", true, false):
			var m: MeshInstance3D = mi as MeshInstance3D
			for s in (m.mesh.get_surface_count() if m.mesh != null else 0):
				var am: Material = m.get_active_material(s)
				if am is ShaderMaterial and (am as ShaderMaterial).get_shader_parameter("pattern") != null:   # lampada animada
					lit += 1
		check_eq(lit, 0, "%s quebrada: luzes apagadas" % id)
	OV.drop_truck(t)


func test_rival_exclusive_label_and_collisions() -> void:
	check(RivalExclusive.current().is_empty(), "dados de hoje sem colisao de exclusivas")
	var a := PartDef.new()
	a.id = &"x_a"
	a.slot = &"andon"
	a.rival_exclusive = "boss_kanto_02"
	var b := PartDef.new()
	b.id = &"x_b"
	b.slot = &"andon"
	b.rival_exclusive = "boss_kanto_02"
	var c := PartDef.new()
	c.id = &"x_c"
	c.slot = &"visor"
	c.rival_exclusive = "ninguem_t382"
	var lv := RivalLevelDef.new()
	lv.level = 2
	lv.body = "base"
	lv.installed = {"andon": "x_a", "front_bumper": "fb_basic"}
	var mine := RivalLevelDef.new()
	mine.level = 1
	mine.body = "base"
	mine.installed = {"andon": "x_b"}
	var ws: Array[Dictionary] = RivalExclusive.collisions([a, b, c], {"rival_coast": [null, lv], "boss_kanto_02": [mine]},
			["boss_kanto_02", "rival_coast"])
	var codes: Array = ws.map(func(w: Dictionary) -> String: return String(w["code"]))
	check("same_slot" in codes, "duas exclusivas do mesmo rival no mesmo encaixe: aviso")
	check("unknown" in codes, "rival que nao existe: aviso")
	check("other" in codes, "outro rival usando a exclusiva: aviso")
	check_eq(codes.count("other"), 1, "o dono usando a propria peca nao avisa")
	for w in ws:
		var tx: String = RivalExclusive.text(w)
		check(tx != "" and not tx.begins_with("creator."), "texto do aviso %s: %s" % [w["code"], tx])
		if String(w["code"]) == "other":
			check_eq(int(w["level"]), 2, "aviso diz o nivel")
			check_eq(String(w["rival"]), "rival_coast", "aviso diz quem usa")
	check_eq(RivalExclusive.for_rival(ws, "rival_coast").size(), 1, "filtro por rival (quem usa)")
	check(RivalExclusive.for_rival(ws, "boss_kanto_02").size() >= 2, "filtro por rival (dono)")
	var rv: RivalDef = RivalCatalog.find("boss_kanto_02")
	check(RivalExclusive.label(a).contains(RivalDef.shown_name(rv)), "rotulo: Exclusiva de <rival> (%s)" % RivalExclusive.label(a))
	check_eq(RivalExclusive.label(PartDef.new()), "", "peca comum sem rotulo")
