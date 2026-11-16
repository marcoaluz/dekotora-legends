extends TestCase
## T-273: montagem por cabine e por carga, cor da cabine x carga e modelos salvos (ProfileBuilds/BuildOps/GameState).
## Inclui a migracao de um perfil antigo (tests/fixtures/profile_v1_t273.json = copia da estrutura do perfil real do
## Marco, com outro codigo de jogador) e o espelho cliente -> servidor das acoes novas.

const IN_TREE := true                            # os testes da pintura montam o TruckNode (_ready precisa da arvore)
const FIXTURE := "res://tests/fixtures/profile_v1_t273.json"
const DIR := "user://test_profiles_t273/"
const CAB_PARTS: Array[String] = ["visor_single_line", "fb_box_steps"]


func _gs() -> Node:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.new_profile()
	gs.profile["money"] = 5000000
	gs.profile["fame"] = 900
	return gs


func _buy(gs: Node, id: String) -> void:
	var d: PartDef = gs.part(id)
	if d != null and not gs.owns(id):
		gs.buy(d)
	gs.install(id)


func _fixture() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(FIXTURE)) as Dictionary


func _new_state(path: String) -> Node:
	var gs: Node = load("res://scripts/autoload/game_state.gd").new()
	gs.save_path = path
	return gs


# ---------------------------------------------------------------- migracao (requisito 1: nunca perder o save)

func test_old_profile_fixture_migrates_without_losing_anything() -> void:
	var old: Dictionary = _fixture()
	var path: String = "user://test_t273_fixture.json"
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(old, "\t"))
	f.close()
	var before: Node = _new_state("user://test_t273_unused.json")
	before.profile = _fixture()                       # o mesmo perfil, sem migrar (como o jogo antigo via)
	var dest_before: int = before.destaque()
	var mass_before: float = before.total_mass()
	var ids_before: Array = []
	for d in before.installed_part_defs():
		ids_before.append(String(d.id))
	before.free()
	var gs: Node = _new_state(path)
	gs.load_profile()
	var p: Dictionary = gs.profile
	# T-283: a fixture esta na graneleira e a migracao da as 3 tampas de fabrica (gratis, novas; test_open_t283): fora daqui
	for gid in ["gate_paint_r", "gate_paint_l", "gate_paint_rear"]:
		(p["owned"] as Dictionary).erase(gid)
	for gs_slot in ["gate_r", "gate_l", "gate_rear"]:
		(p["installed"] as Dictionary).erase(gs_slot)
	check_eq(String(p.get("player_code", "")), "FIXT2730", "perfil antigo carregou (nao virou perfil novo)")
	check_eq(int(p["version"]), GameState.SAVE_VERSION, "SAVE_VERSION nao mudou")
	check_eq(int(p["rev"]), 425, "migrar nao muda rev (sincronizacao)")
	# T-389: a grade com moldura (classica, guardada: nao cabe na HAYATE) vira a de barras com LED, tambem guardada
	var inst_want: Dictionary = (old["installed"] as Dictionary).duplicate()
	inst_want["grille"] = "grille_bars_led"
	check_eq(JSON.stringify(p["installed"]), JSON.stringify(inst_want), "campo installed intacto (fora a grade classica)")
	for k in ["fame", "owned_bodies", "owned_mech", "routes_done", "decals",
			"paint", "engine", "turbo", "exhaust", "horn", "body", "cab"]:
		check_eq(JSON.stringify(p[k]), JSON.stringify(old[k]), "campo %s intacto" % k)
	# T-340: o padrao geral das luzes ("breathing") passou para cada peca com luz; o resto do estilo fica igual
	check_eq(String(p["light_pattern"]), "steady", "padrao do caminhao volta a fixas (T-340)")
	for pid in (old["part_style"] as Dictionary):
		var want: Dictionary = (old["part_style"][pid] as Dictionary).duplicate()
		var got: Dictionary = (p["part_style"] as Dictionary).get(pid, {}).duplicate()
		check_eq(String(got.get("pattern", "")), "breathing", "%s (com luz) ficou respirando (T-340)" % pid)
		got.erase("pattern")
		check_eq(JSON.stringify(got), JSON.stringify(want), "estilo de %s intacto (fora o modo)" % pid)
	# T-272 etapa 3: caixa de ferramentas e frisos laterais sairam do jogo (reembolso do preco cheio; test_retired_t272)
	var kept: Dictionary = (old["owned"] as Dictionary).duplicate(true)
	var refund: int = 0
	for rid in kept.keys():
		if RetiredParts.has(String(rid)):
			refund += gs.part(String(rid)).price
			kept.erase(rid)
	kept["grille_bars_led"] = {"dur": gs.part("grille_bars_led").durability, "broken": false, "scratch": 0.0}   # T-389: substituta
	check_eq(JSON.stringify(p["owned"]), JSON.stringify(kept), "pecas intactas (menos as que sairam do jogo, mais a substituta)")
	check_eq(int(p["money"]), int(old["money"]) + refund, "dinheiro + reembolso das pecas que sairam")
	check_eq(String(p["cab_paint"]), String(old["paint"]), "a cabine fica com a cor de antes")
	check(p["builds"] is Dictionary and (p["builds"]["cab"] as Dictionary).is_empty() and (p["builds"]["body"] as Dictionary).is_empty(),
		"outras cabines/cargas comecam no padrao (sem montagem guardada)")
	check(p["presets"] is Dictionary and (p["presets"]["cab"] as Array).is_empty(), "sem modelos salvos")
	check_eq(gs.destaque(), dest_before, "destaque igual ao de antes")
	check_near(gs.total_mass(), mass_before, 0.01, "massa igual a de antes")
	var ids_after: Array = []
	for d2 in gs.installed_part_defs():
		ids_after.append(String(d2.id))
	check_eq(ids_after, ids_before, "mesmas pecas montadas")
	check_eq(String(gs.truck_descriptor()["cab_paint"]), String(old["paint"]), "descritor leva a cor da cabine")
	# a montagem atual vira a da cabine e da carga em uso: trocar a cabine e voltar devolve tudo
	check(gs.select_cab("chata"), "troca de cabine")
	check(not (gs.profile["installed"] as Dictionary).has("visor"), "cabine nova sem a viseira da outra")
	check_eq(String(gs.profile["installed"].get("side_skirts", "")), "skirt_neon_diamond", "a carga nao muda")
	check(gs.select_cab("flat_wide"), "volta a cabine")
	check_eq(JSON.stringify(gs.profile["installed"]), JSON.stringify(inst_want), "voltou exatamente como estava")
	check_eq(JSON.stringify(gs.profile["decals"]), JSON.stringify(old["decals"]), "adesivos voltaram")
	gs.free()
	# migrar de novo nao muda nada (idempotente)
	var gs2: Node = _new_state(path)
	gs2.load_profile()
	check(not gs2.migrate_profile(), "migracao idempotente")
	gs2.free()


func test_save_version_rule_still_protects_profile() -> void:
	# perfil com versao desconhecida continua virando perfil novo (regra antiga): por isso a T-273 NAO subiu SAVE_VERSION.
	# T-434 subiu para 2 com migracao: o v1 carrega e migra (test_economy_game_t434); versao maior que a do jogo = perfil novo.
	check_eq(GameState.SAVE_VERSION, 2, "SAVE_VERSION 2 (T-434, o 1 migra)")


# ---------------------------------------------------------------- troca de cabine / carga

func test_cab_switch_keeps_each_cab_in_its_own_build() -> void:
	var gs: Node = _gs()
	gs.select_body("base")
	gs.select_cab("chata")
	for id in CAB_PARTS:
		_buy(gs, id)
	_buy(gs, "mural_koi")
	check(gs.set_paint("cab", "#2b2f3a"), "cor da cabine")
	check(gs.set_paint("body", "#c8202f"), "cor da carga")
	var chata: String = JSON.stringify(gs.profile["installed"])
	check(gs.select_cab("jac"), "troca para a JAC")
	var inst: Dictionary = gs.profile["installed"]
	check(not inst.has("visor") and inst.get("front_bumper", "") != "fb_box_steps", "JAC no padrao: sem as pecas da chata")
	check_eq(String(inst.get("mural", "")), "mural_koi", "a carga continua com o mural")
	check_eq(gs.paint_of("cab"), "#e9eef5", "JAC na cor de fabrica")
	check_eq(gs.paint_of("body"), "#c8202f", "a carga mantem a cor")
	_buy(gs, "visor_lamp_row")
	check(gs.select_cab("chata"), "volta para a chata")
	check_eq(JSON.stringify(gs.profile["installed"]), chata, "chata exatamente como estava")
	check_eq(gs.paint_of("cab"), "#2b2f3a", "chata com a cor dela")
	check(gs.select_cab("jac"), "JAC de novo")
	check_eq(String(gs.profile["installed"].get("visor", "")), "visor_lamp_row", "JAC guardou a viseira dela")
	check(gs.owns("visor_single_line"), "a peca da chata continua do jogador")


func test_body_switch_keeps_each_cargo_in_its_own_build() -> void:
	var gs: Node = _gs()
	gs.select_body("base")
	_buy(gs, "visor_single_line")
	_buy(gs, "mural_koi")
	_buy(gs, "rb_chrome")
	gs.set_decals([DecalCatalog.make("raio", "side_l"), DecalCatalog.make("sol", "cab")])
	check(gs.select_body("leve"), "troca para o baú leve")
	var inst: Dictionary = gs.profile["installed"]
	check_eq(String(inst.get("visor", "")), "visor_single_line", "a cabine nao muda")
	check(not inst.has("mural") and not inst.has("rear_bumper"), "baú leve no padrao (sem o mural e o para-choque do medio)")
	var slots: Array = []
	for d in gs.profile["decals"]:
		slots.append(String(d["slot"]))
	check_eq(slots, ["cab"], "so o adesivo da cabine fica")
	check(gs.select_body("base"), "volta ao baú medio")
	check_eq(String(gs.profile["installed"].get("mural", "")), "mural_koi", "mural voltou")
	check_eq(String(gs.profile["installed"].get("rear_bumper", "")), "rb_chrome", "para-choque voltou")
	check_eq((gs.profile["decals"] as Array).size(), 2, "adesivos da carga voltaram")
	check(not gs.select_body("pinkbox"), "modelo nao comprado nao entra")


func test_canter_has_its_own_cab_build() -> void:
	var gs: Node = _gs()
	gs.select_cab("chata")
	_buy(gs, "visor_single_line")
	check(gs.select_body("canter"), "Canter")
	check_eq(BuildOps.cab_key(gs), "canter", "cabine fixa do Canter e a chave")
	check(not (gs.profile["installed"] as Dictionary).has("visor"), "o Canter nao leva a viseira da chata")
	check(gs.select_body("base"), "volta ao baú")
	check_eq(String(gs.profile["installed"].get("visor", "")), "visor_single_line", "a chata com a viseira")


func test_buy_body_starts_at_factory_and_keeps_old_cargo() -> void:
	var gs: Node = _gs()
	gs.select_body("base")
	_buy(gs, "mural_koi")
	_buy(gs, "visor_single_line")
	check(gs.buy_body("pinkbox"), "compra o baú rosa")
	var inst: Dictionary = gs.profile["installed"]
	check_eq(String(inst.get("mural", "")), "mural_geisha_pinkbox", "baú rosa vem com a gueixa")
	check_eq(gs.paint_of("body"), "#f06aa8", "cor de fabrica na carga")
	check_eq(String(gs.profile["cab"]), "flat_wide", "cabine de fabrica")
	check(not inst.has("visor"), "cabine de fabrica sem as pecas da chata")
	check_eq(gs.paint_of("cab"), "#f06aa8", "cabine de fabrica na cor de fabrica do modelo")
	gs.select_body("base")
	check_eq(String(gs.profile["installed"].get("mural", "")), "mural_koi", "baú medio guardou o mural dele")
	gs.select_cab("chata")
	check_eq(String(gs.profile["installed"].get("visor", "")), "visor_single_line", "chata guardou a viseira")


func test_unowned_body_on_load_is_stored_not_lost() -> void:
	var gs: Node = _gs()
	gs.profile["body"] = "tanker"                  # perfil adulterado / modo de teste desligado com modelo pago
	gs.profile["installed"]["mural"] = "mural_koi"
	gs.add_owned(gs.part("mural_koi"))
	gs.migrate_profile()
	check_eq(String(gs.profile["body"]), "base", "volta ao baú medio")
	check(not (gs.profile["installed"] as Dictionary).has("mural"), "o mural nao vai para o baú medio")
	var st: Variant = ProfileBuilds.stored(gs.profile, "body", "tanker")
	check(st is Dictionary and String((st as Dictionary)["installed"].get("mural", "")) == "mural_koi", "montagem do tanque guardada")


func test_dev_unlock_still_works() -> void:
	var gs: Node = _gs()
	var settings: Node = Engine.get_main_loop().root.get_node("Settings")
	settings.dev_unlock = true                     # so na memoria (o settings.cfg do Marco nao muda)
	check(gs.select_body("dump"), "modo de teste: usa modelo pago sem comprar")
	check(gs.set_paint("cab", "#f0b83a"), "modo de teste: cor rara liberada")
	check_eq(gs.money(), GameState.DEV_CASH, "dinheiro infinito")
	settings.dev_unlock = false
	check(not gs.set_paint("cab", "#f0b83a") or gs.fame() >= 60, "sem o modo, cor rara pede Fama")


# ---------------------------------------------------------------- modelos salvos

func test_presets_save_load_missing_and_limit() -> void:
	var gs: Node = _gs()
	gs.select_body("base")
	gs.select_cab("chata")
	_buy(gs, "visor_single_line")
	_buy(gs, "fb_box_steps")
	gs.set_paint("cab", "#1d3f8a")
	check_eq(gs.save_preset("cab", "  Exposição  "), "", "salva o modelo de cabine")
	check_eq(gs.presets("cab").size(), 1, "1 modelo de cabine")
	check_eq(String(gs.presets("cab")[0]["name"]), "Exposição", "nome limpo")
	check_eq(String(gs.presets("cab")[0]["from"]), "chata", "de onde saiu")
	gs.select_cab("jac")
	var res: Dictionary = gs.load_preset("cab", "exposição")
	check(bool(res.get("ok", false)), "carrega pelo nome (sem diferenca de maiusculas)")
	check_eq(String(gs.profile["installed"].get("visor", "")), "visor_single_line", "viseira entrou na JAC")
	check_eq(gs.paint_of("cab"), "#1d3f8a", "cor do modelo")
	gs.sell("visor_single_line")
	gs.uninstall("front_bumper")
	res = gs.load_preset("cab", "Exposição")
	var miss: Array = res["missing"]
	check_eq(miss.size(), 1, "falta 1 peca")
	check_eq(String(miss[0]["why"]), "not_owned", "porque foi vendida")
	check_eq(String(gs.profile["installed"].get("front_bumper", "")), "fb_box_steps", "o resto entrou")
	# mesmo nome substitui; limite de 10
	check_eq(gs.save_preset("cab", "EXPOSIÇÃO"), "", "mesmo nome substitui")
	check_eq(gs.presets("cab").size(), 1, "continua 1")
	for i in 9:
		check_eq(gs.save_preset("cab", "M%d" % i), "", "salva %d" % i)
	check_eq(gs.save_preset("cab", "Mais um"), "full", "limite de 10")
	check_eq(gs.save_preset("body", "Carga 1"), "", "o limite e por parte")
	check_eq(gs.save_preset("cab", ""), "name", "sem nome nao salva")
	check(gs.delete_preset("cab", "M0"), "apaga")
	check_eq(gs.presets("cab").size(), 9, "9 depois de apagar")
	check(not gs.delete_preset("cab", "nao existe"), "apagar o que nao existe")


func test_preset_part_that_does_not_fit_is_listed() -> void:
	var gs: Node = _gs()
	gs.select_body("base")
	_buy(gs, "mural_koi")
	var rocket: String = ""
	for d in gs.parts_for_slot("rocket"):
		rocket = String(d.id)
		break
	if rocket != "":
		_buy(gs, rocket)
	check_eq(gs.save_preset("body", "Show"), "", "salva a carga")
	gs.select_body("graneleira")
	var res: Dictionary = gs.load_preset("body", "Show")
	var whys: Dictionary = {}
	for m in res["missing"]:
		whys[String(m["id"])] = String(m["why"])
	if rocket != "":
		check_eq(String(whys.get(rocket, "")), "unfit", "foguete nao cabe na graneleira (fica listado)")
		check(not (gs.profile["installed"] as Dictionary).has("rocket"), "e nao entra")
		check(gs.owns(rocket), "continua do jogador")


func test_actions_mirror_on_server_profile() -> void:
	var d := DirAccess.open("user://")
	if d != null and d.dir_exists("test_profiles_t273"):
		var sub := DirAccess.open(DIR)
		for fl in sub.get_files():
			sub.remove(fl)
	var client: Node = _new_state("user://test_t273_client.json")
	client.new_profile()
	client.profile["money"] = 5000000
	client.profile["fame"] = 900
	var store := ProfileStore.new(DIR)
	var server: Node = store.get_profile("MIRR2730")
	server.profile = client.profile.duplicate(true)
	server.profile["player_code"] = "MIRR2730"
	var log: Array = []
	client.action_performed.connect(func(a: String, arg: String) -> void: log.append([a, arg]))
	_buy(client, "visor_single_line")
	_buy(client, "mural_koi")
	client.set_paint("cab", "#2b2f3a")
	client.set_decals([DecalCatalog.make("raio", "side_r")])
	client.set_light_pattern("sequential")
	client.save_preset("cab", "Noite: azul")
	client.select_cab("americana")
	client.select_body("leve")
	client.load_preset("cab", "Noite: azul")
	client.save_preset("body", "Leve 1")
	client.delete_preset("body", "Leve 1")
	for e in log:
		check(server.apply_action(String(e[0]), String(e[1])), "servidor aceita %s %s" % [e[0], e[1]])
	for k in ["installed", "paint", "cab_paint", "decals", "light_pattern", "body", "cab", "builds", "presets", "money"]:
		check_eq(JSON.stringify(server.profile.get(k)), JSON.stringify(client.profile.get(k)), "servidor igual ao cliente: %s" % k)
	check(not server.apply_action("set_paint", "cab:#123456"), "cor fora da loja recusada no servidor")
	check(not server.apply_action("select_body", "pinkbox"), "modelo nao comprado recusado no servidor")
	check(not server.apply_action("set_decals", "[{\"id\":\"../x\",\"slot\":\"cab\"}]"), "adesivo com caminho recusado")
	store.release_all()
	client.free()


func test_descriptor_and_server_loadout_carry_cab_paint() -> void:
	var gs: Node = _gs()
	gs.set_paint("cab", "#1d3f8a")
	var desc: Dictionary = gs.truck_descriptor()
	check_eq(String(desc["cab_paint"]), "#1d3f8a", "descritor com a cor da cabine")
	check(not TruckConfig.basic_descriptor().has("cab_paint"), "bots sem cor de cabine (= a da carga)")
	check(Protocol.VERSION >= 24, "protocolo 24 ou mais novo (acoes novas)")


# ---------------------------------------------------------------- pintura em duas cores (visual)

func _paint_colors(t: TruckNode) -> Dictionary:
	var out: Dictionary = {"cab": {}, "body": {}}
	for mi in t.model.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		if not String(m.name).contains("paint_white") or m.has_meta("lod"):
			continue
		var parts: PackedStringArray = PaintSplit.parts_of(m)
		for s in m.mesh.get_surface_count():
			var mat: StandardMaterial3D = m.get_active_material(s) as StandardMaterial3D
			if mat != null:
				(out[parts[s] if s < parts.size() else "body"] as Dictionary)[mat.albedo_color.to_html(false)] = true
	return out


func test_two_paints_split_cab_and_cargo() -> void:
	var root: Node = Engine.get_main_loop().root
	for bc in [["base", "chata"], ["leve", "jac"], ["graneleira", "flat_wide"], ["canter", "canter"], ["pinkbox", "americana"]]:
		var t := TruckNode.new()
		t.body_kind = String(bc[0])
		t.cab_kind = String(bc[1])
		root.add_child(t)
		var tag: String = "%s:%s" % bc
		if t.model == null:
			check(false, "%s: modelo nao montou" % tag)
			root.remove_child(t)
			t.free()
			continue
		t.set_paint_colors(Color("#c8202f"), Color("#1d3f8a"))
		var cols: Dictionary = _paint_colors(t)
		check_eq((cols["cab"] as Dictionary).keys(), ["1d3f8a"], "%s: cabine so azul" % tag)
		check(not (cols["body"] as Dictionary).has("1d3f8a"), "%s: carga sem o azul da cabine" % tag)
		t.set_paint_color(Color("#2b2f3a"))          # uma cor so (bots, rivais): tudo igual de novo
		cols = _paint_colors(t)
		check_eq((cols["cab"] as Dictionary).keys(), ["2b2f3a"], "%s: cor unica na cabine" % tag)
		root.remove_child(t)
		t.free()


func test_split_keeps_every_triangle() -> void:
	for bc in [["base", "curta"], ["leve", "chata"], ["longo", "americana"], ["graneleira", "jac"]]:
		var m: Node3D = TruckNode.instantiate_model(String(bc[0]), String(bc[1]))
		var data: Dictionary = TruckSockets.for_model(TruckNode.model_path(String(bc[0]), String(bc[1])))
		var cut: float = PaintSplit.cut_z(data)
		var before: Dictionary = {}
		for mi in m.find_children("*", "MeshInstance3D", true, false):
			if String(mi.name).contains("paint_white"):
				before[mi.name] = PaintSplit.count((mi as MeshInstance3D).mesh, PartFit.rel_xform(mi, m), cut)
		PaintSplit.apply(m, data)
		for mi2 in m.find_children("*", "MeshInstance3D", true, false):
			if not before.has(mi2.name):
				continue
			var mm: MeshInstance3D = mi2 as MeshInstance3D
			var parts: PackedStringArray = PaintSplit.parts_of(mm)
			var tris: Vector2i = Vector2i.ZERO
			for s in mm.mesh.get_surface_count():
				var arr: Array = mm.mesh.surface_get_arrays(s)
				var n: int = ((arr[Mesh.ARRAY_INDEX] as PackedInt32Array).size() if arr[Mesh.ARRAY_INDEX] != null
						else (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
				if parts[s] == PaintSplit.CAB:
					tris.x += n
				else:
					tris.y += n
			var b: Vector2i = before[mi2.name]
			check(tris.x >= b.x and tris.y >= b.y and tris.x + tris.y <= b.x + b.y + mm.mesh.get_surface_count(),
				"%s:%s %s: triangulos conservados (%s -> %s)" % [bc[0], bc[1], mi2.name, b, tris])
		m.free()
