extends TestCase
## T-272 etapa 2 (decisao do Marco, 2026-10-30, P5/P6/P8): todo caminhao Dekotora vem LIMPO de fabrica.
## - nenhuma luzinha de decoracao, marcador lateral, andon (painel, kanji, luzinhas, moldura) nem neon de baixo sobra em
##   nenhuma das 55 combinacoes jogaveis (LODs inclusive);
## - farois, setas da frente (lanterna ambar da quina) e lanternas de tras continuam (as setas acham a lampada certa);
## - o mural de fabrica vira a cor da pintura (a malha fica: adesivos usam ela) e nao ha placa;
## - o mural da gueixa e peca de fabrica do baú rosa: vem de graca e instalada na compra, so cabe nele, sai se quiser;
## - `factory_deco = true` volta a decoracao antiga (so para comparar nas capturas).

const IN_TREE := true
const BODIES: Array[String] = ["base", "leve", "longo", "graneleira", "alubox", "tarp", "pinkbox", "tanker", "dump"]
const GEISHA := "mural_geisha_pinkbox"


func _combos() -> Array:
	var out: Array = []
	for b in BODIES:
		for c in CabCatalog.IDS:
			out.append([b, c])
	out.append(["canter", "canter"])
	return out


## Modelo + LODs do kit (como o TruckNode monta), sem as pecas.
func _model(body: String, cab: String) -> Node3D:
	var m: Node3D = TruckNode.instantiate_model(body, cab)
	if m != null and TruckKit.uses_kit(body, CabCatalog.normalize(cab)):
		for k in 2:
			var lod: Node3D = TruckKit.lod(body, CabCatalog.normalize(cab), k + 1)
			if lod != null:
				lod.name = "LOD%d" % (k + 1)
				for mi in lod.find_children("*", "MeshInstance3D", true, false):
					mi.set_meta("lod", k + 1)
				m.add_child(lod)
	return m


## Pecas (nao degeneradas) de lampada/andon por material, no modelo inteiro (LODs inclusive).
func _count(m: Node3D, names: Array[String]) -> int:
	var n: int = 0
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		var mm: MeshInstance3D = mi as MeshInstance3D
		if mm.mesh == null:
			continue
		for s in mm.mesh.get_surface_count():
			var mat: Material = mm.mesh.surface_get_material(s)
			if mat != null and mat.resource_name in names:
				for p in LampMesh.pieces(mm, s, m):
					if p.box.size.length() > 0.001:
						n += 1
	return n


func _truck(body: String, cab: String, deco: bool = false) -> TruckNode:
	var t := TruckNode.new()
	t.body_kind = body
	t.cab_kind = cab
	t.factory_deco = deco
	Engine.get_main_loop().root.add_child(t)
	return t


func test_every_truck_clean_lods_too() -> void:
	for c in _combos():
		var tag: String = "%s:%s" % c
		var m: Node3D = _model(c[0], c[1])
		check(m != null, "abre " + tag)
		if m == null:
			continue
		var data: Dictionary = TruckSockets.for_model(TruckNode.model_path(c[0], c[1]))
		var white0: int = _count(m, ["lamp_white"])
		var cut: Dictionary = StockClean.strip(m, data)
		check(int(cut["lamps"]) >= 10, "%s: tirou as luzinhas de fabrica (%d; o baú de aluminio tem poucas)" % [tag, int(cut["lamps"])])
		check(int(cut["underglow"]) == 2, "%s: tirou os 2 neons de baixo (%d)" % [tag, int(cut["underglow"])])
		var left: Dictionary = StockClean.left(m, data)
		for k in ["lamps", "markers", "andon", "underglow", "lod"]:
			check(int(left[k]) == 0, "%s: nao sobra %s (%d)" % [tag, k, int(left[k])])
		check(_count(m, ["andon_panel", "lamp_pink", "lamp_cyan", "lamp_yellow"]) == 0,
				"%s: nenhum andon, luzinha rosa/amarela ou neon ciano (LODs inclusive)" % tag)
		check(_count(m, ["lamp_white"]) == white0, "%s: farois/luz de re intactos (%d)" % [tag, white0])
		m.free()


func test_functional_lights_stay_and_signals_find_them() -> void:
	for c in [["base", "chata"], ["leve", "flat_wide"], ["longo", "jac"], ["graneleira", "curta"], ["canter", "canter"],
			["alubox", "americana"], ["tarp", "flat_quad"], ["pinkbox", "flat_wide"], ["tanker", "americana"], ["dump", "jac"]]:
		var tag: String = "%s:%s" % c
		var t: TruckNode = _truck(c[0], c[1])
		t._place_blinkers()
		check(t.signals.spots[0] == "cab" and t.signals.spots[1] == "cab", "%s: seta da frente na lanterna da quina (%s)" % [tag, str(t.signals.spots)])
		check(t.signals.spots[2] != "box" and t.signals.spots[3] != "box", "%s: seta de tras numa lanterna (%s)" % [tag, str(t.signals.spots)])
		var data: Dictionary = TruckSockets.for_model(TruckNode.model_path(c[0], c[1]))
		var front: int = 0
		for p in LampMesh.lamp_pieces(t.model, t.model, ["lamp_white"], true):
			if p.box.get_center().z < float((data["measure"]["cab"] as Dictionary).get("front_z", -11.0)) + 0.6:
				front += 1
		check(front >= 2, "%s: farois da frente continuam (%d pecas)" % [tag, front])
		var red: int = 0
		for p in LampMesh.lamp_pieces(t.model, t.model, ["lamp_red", "lamp_tail"], false):
			if p.box.get_center().z > -1.0:
				red += 1
		check(red >= 2, "%s: lanterna vermelha atras (%d)" % [tag, red])
		t.queue_free()


func test_clean_mural_is_paint_and_mesh_stays() -> void:
	for b in ["base", "graneleira", "canter", "pinkbox"]:
		var t: TruckNode = _truck(b, "chata")
		t.set_paint_color(Color(0.2, 0.4, 0.8))
		var n: int = 0
		for mi in t.model.find_children("*", "MeshInstance3D", true, false):
			var m: MeshInstance3D = mi as MeshInstance3D
			for s in m.mesh.get_surface_count():
				var src: Material = m.mesh.surface_get_material(s)
				if src != null and src.resource_name == "mural":
					var mat: StandardMaterial3D = m.get_surface_override_material(s) as StandardMaterial3D
					n += 1
					check(mat != null and mat.albedo_texture == null, "%s: mural de fabrica sem desenho" % b)
					check(mat != null and mat.albedo_color.is_equal_approx(Color(0.2, 0.4, 0.8)), "%s: mural na cor da pintura" % b)
					check(mat != null and not mat.emission_enabled, "%s: sem a luz falsa das luzinhas" % b)
		check(n >= 1, "%s: a malha do mural continua (adesivos se posicionam por ela)" % b)
		t.set_mural_glow(0.8)                         # nao quebra sem emissao
		t.queue_free()
	var bt: TruckNode = _truck("base", "chata")
	var bx: AABB = DecalPlacer.bau_box(bt, bt.model)
	check(bx.size.x > 2.0 and bx.size.z > 5.0, "adesivos ainda acham o bau pelo mural (%s)" % str(bx.size))
	bt.queue_free()


func test_no_license_plates_on_dekotora_trucks() -> void:
	var t: TruckNode = _truck("base", "chata")
	t._place_plates()
	check(t.plates == null, "caminhao Dekotora sem placa (nenhuma camada de placas criada)")
	t.queue_free()
	var old: TruckNode = _truck("base", "chata", true)
	old._place_plates()
	check(old.plates != null, "decoracao antiga (comparacao) ainda poe a placa")
	old.queue_free()


func test_factory_deco_keeps_old_look_for_comparison() -> void:
	var t: TruckNode = _truck("base", "chata", true)
	var data: Dictionary = TruckSockets.for_model(TruckNode.model_path("base", "chata"))
	check(int(StockClean.left(t.model, data)["andon"]) > 0, "factory_deco: andon de fabrica continua")
	check(int(StockClean.left(t.model, data)["lamps"]) > 40, "factory_deco: luzinhas continuam")
	t.queue_free()


func test_geisha_is_free_factory_part_of_pinkbox() -> void:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.new_profile()
	var d: PartDef = gs.part(GEISHA)
	check(d != null and d.factory_of == "pinkbox" and d.price == 0 and d.weight_kg == 0.0 and d.fame == 0,
			"gueixa: peca de fabrica do baú rosa, de graca, sem peso nem Fama")
	check(gs.can_buy(d) != "", "sem o baú rosa nao da para pegar a gueixa")
	check(not gs.part_fits_truck(d), "gueixa nao cabe no baú medio")
	gs.profile["money"] = 999999
	gs.profile["fame"] = 9999
	check(gs.buy_body("pinkbox"), "compra o baú rosa")
	check(gs.owns(GEISHA) and gs.installed_id("mural") == GEISHA, "gueixa vem de graca e instalada")
	check(gs.part_fits_truck(d), "gueixa cabe no baú rosa")
	var ids: Array[String] = []
	for x in gs.installed_part_defs():
		ids.append(String(x.id))
	check(GEISHA in ids, "gueixa vai para o caminhao (e para o descritor)")
	gs.profile["body"] = "base"
	ids.clear()
	for x in gs.installed_part_defs():
		ids.append(String(x.id))
	check(not GEISHA in ids, "no baú medio a gueixa fica guardada")
	gs.profile["body"] = "pinkbox"
	gs.uninstall("mural")
	check(gs.installed_id("mural") == "" and gs.owns(GEISHA), "gueixa sai e continua sua")
	check(not gs.migrate_profile() or gs.installed_id("mural") == "", "carregar de novo nao reinstala")
	gs.sell(GEISHA)
	gs.migrate_profile()
	check(not gs.owns(GEISHA), "vendida nao volta sozinha")
	check(gs.can_buy(d) == "" and gs.buy(d), "dono do baú rosa pega de novo de graca")
	gs.new_profile()


func test_old_pinkbox_owner_gets_geisha_once() -> void:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.new_profile()
	gs.profile["owned_bodies"] = {"pinkbox": true}
	gs.profile["body"] = "pinkbox"
	check(gs.migrate_profile(), "perfil antigo com baú rosa muda na migracao")
	check(gs.owns(GEISHA) and gs.installed_id("mural") == GEISHA, "ganha a gueixa instalada (mural vazio, em uso)")
	check(not gs.migrate_profile(), "migracao de novo nao muda nada")
	gs.new_profile()
	gs.profile["owned_bodies"] = {"pinkbox": true}
	gs.profile["installed"]["mural"] = "mural_koi"
	gs.profile["owned"]["mural_koi"] = {"dur": 0.0, "broken": false, "scratch": 0.0}
	gs.migrate_profile()
	check(gs.owns(GEISHA) and gs.installed_id("mural") == "mural_koi", "com outro mural instalado a gueixa so vai para a garagem")
	gs.new_profile()


func test_truck_node_shows_geisha_only_on_pinkbox() -> void:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	var defs: Array[PartDef] = [gs.part(GEISHA)]
	var t: TruckNode = _truck("pinkbox", "flat_wide")
	t.apply_loadout(defs)
	var nodes: Array = t._acc_nodes.get(GEISHA, [])
	check(nodes.size() == 2, "baú rosa: gueixa nos 2 lados (%d)" % nodes.size())
	for n in nodes:
		var mat: StandardMaterial3D = (n as Node3D).get_meta("paint_mat", null)
		check(mat != null and mat.albedo_texture != null and mat.albedo_texture.resource_path.ends_with("mural_geisha.png"),
				"gueixa com a arte de sempre")
		check(mat != null and mat.emission_texture != null and mat.emission_texture.resource_path.ends_with("mural_geisha_emit.png"),
				"gueixa com os neons a noite")
	t.queue_free()
	var b: TruckNode = _truck("base", "chata")
	b.apply_loadout(defs)                             # descritor de outro jogador com a peca num bau medio
	check((b._acc_nodes.get(GEISHA, []) as Array).is_empty(), "baú medio nao monta a gueixa")
	b.queue_free()


func test_bots_and_rival_keep_the_geisha() -> void:
	var ids: Array[String] = ["fb_basic", "rb_basic"]
	check(GEISHA in TruckConfig.with_factory_parts(ids, "pinkbox"), "bot de baú rosa sem mural ganha a gueixa")
	check(TruckConfig.with_factory_parts(ids, "base") == ids, "outros modelos nao mudam")
	var with_mural: Array[String] = ["fb_basic", "mural_koi"]
	check(not GEISHA in TruckConfig.with_factory_parts(with_mural, "pinkbox"), "bot com mural sorteado fica com o dele")
	var rc: RivalDef = load("res://data/rivals/rival_coast.tres") as RivalDef
	check(rc.body == "pinkbox" and GEISHA in rc.part_ids, "Trovao Rosa continua com a gueixa")
