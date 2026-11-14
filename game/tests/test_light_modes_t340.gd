extends TestCase
## T-340 (pedido do Marco): o modo das luzes (fixas, sequencial, alternado, respirando) e uma funcao de CADA PECA com luz,
## escolhido na ficha da peca (junto da cor dos LEDs/neon), e nao mais na secao LUZES da decoracao (saiu). O neon de
## chao (as 5 pecas) troca de cor e de modo; no sequencial a mancha no asfalto corre junto com o tubo. Save antigo: o
## padrao geral vai para as pecas que tinham luz. Rede: estilo `pattern` + acao set_part_pattern (protocolo 32).

const IN_TREE := true
## T-389: o neon de chao classico (underglow_neon_dx) saiu da loja; ficam os 4 da oficina.
const UNDERGLOW: Array[String] = ["underglow_tube", "underglow_dash", "underglow_twin", "underglow_led"]


func _gs() -> Node:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.new_profile()
	gs.profile["money"] = 5000000
	gs.profile["fame"] = 900
	gs.profile["body"] = "base"
	gs.profile["cab"] = "chata"
	return gs


func _entry(gs: Node, id: String) -> Dictionary:
	return AccessoryCatalog.get_instance().entry(gs.part(id).accessory_id)


func _own(gs: Node, id: String, install: bool = true) -> bool:
	var ok: bool = gs.owns(id) or gs.buy(gs.part(id))
	return ok and (not install or gs.install(id))


func _truck(ids: Array[String], styles: Dictionary = {}) -> TruckNode:
	var t := TruckNode.new()
	t.body_kind = "base"
	t.cab_kind = "chata"
	Engine.get_main_loop().root.add_child(t)
	var defs: Array[PartDef] = []
	for id in ids:
		defs.append(TruckConfig.part_def(id))
	t.apply_loadout(defs, styles)
	return t


func _floor_mat(n: Node3D) -> ShaderMaterial:
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		for s in (m.mesh.get_surface_count() if m.mesh != null else 0):
			var mat: Material = m.get_active_material(s)
			if mat is ShaderMaterial and mat.resource_name == "glow_floor":
				return mat as ShaderMaterial
	return null


func test_which_parts_have_lights() -> void:
	var gs: Node = _gs()
	for id in UNDERGLOW + ["deck_led_box", "visor_lamp_row", "skirt_neon_twin"]:   # T-389: sem as classicas que sairam/mudaram
		check(PartLights.has_lights(_entry(gs, id)), "%s tem luz (modo na ficha)" % id)
	for id in ["mural_koi", "rb_basic"]:
		if gs.part(id) != null:
			check(not PartLights.has_lights(_entry(gs, id)), "%s sem luz (sem modo)" % id)
	check_eq(PartLights.mode_of({}), "steady", "sem escolha = fixas")
	check_eq(PartLights.mode_of({"pattern": "xyz"}), "steady", "invalido = fixas")
	check_eq(PartLights.mode_index({}), -1, "sem escolha no descritor = segue o caminhao (rivais/bots)")
	check_eq(PartLights.mode_index({"pattern": "sequential"}), 1, "sequencial = 1 no shader")
	gs.new_profile()


## Cada neon de chao: troca de cor (grade de luzes, da oficina ou a do neon original) e tem modo.
func test_every_underglow_has_colour_and_mode() -> void:
	var gs: Node = _gs()
	for id in UNDERGLOW:
		var e: Dictionary = _entry(gs, id)
		var role: String = "led" if "deco_led" in (e.get("materials_used", []) as Array) else "neon"
		check(DecoStyle.is_deco(e) or PartLights.recolor_role(e) == role, "%s troca a cor da luz" % id)
		check(_own(gs, id), "%s comprado e instalado" % id)
		check(gs.set_part_light(id, role, "rosa"), "%s: luz rosa" % id)
		check_eq(gs.part_light(id, role), "rosa", "%s: guardou a cor" % id)
		check(gs.set_part_pattern(id, "sequential"), "%s: modo sequencial" % id)
		check_eq(gs.part_light_mode(id), "sequential", "%s: guardou o modo" % id)
	gs.new_profile()


func test_mode_rules_and_network_action() -> void:
	var gs: Node = _gs()
	check(not gs.set_part_pattern("deck_led_box", "sequential"), "sem comprar: nao escolhe")
	check(_own(gs, "deck_led_box"), "deque instalado")
	var money: int = gs.money()
	check(gs.set_part_pattern("deck_led_box", "alternate"), "escolhe alternado")
	check_eq(gs.money(), money, "de graca")
	check_eq(String(gs.part_style("deck_led_box").get("pattern", "")), "alternate", "fica no estilo da peca")
	check(not gs.set_part_pattern("deck_led_box", "disco"), "modo que nao existe recusado")
	check(gs.set_part_pattern("deck_led_box", "steady"), "volta para fixas")
	check(not gs.part_style("deck_led_box").has("pattern"), "fixas = sem a chave (descritor menor)")
	if gs.part("mural_koi") != null and _own(gs, "mural_koi"):
		check(not gs.set_part_pattern("mural_koi", "sequential"), "peca sem luz nao tem modo")
	check(gs.apply_action("set_part_pattern", "deck_led_box:breathing"), "acao de rede")
	check_eq(gs.part_light_mode("deck_led_box"), "breathing", "servidor guarda o modo")
	check(not gs.apply_action("set_part_pattern", "deck_led_box"), "argumento torto recusado")
	var found: bool = false
	for p in gs.truck_descriptor()["parts"]:
		if String(p["id"]) == "deck_led_box":
			found = String((p.get("style", {}) as Dictionary).get("pattern", "")) == "breathing"
	check(found, "o modo vai no descritor (os outros jogadores veem)")
	check(Protocol.VERSION >= 32, "protocolo 32 = T-340 (33 = T-354)")
	gs.new_profile()


## O neon de chao original (peca classica) troca de cor pela mesma grade, com o mesmo preco; voltar ao ciano e de graca.
func test_original_underglow_colour() -> void:
	var gs: Node = _gs()
	gs.add_owned(gs.part("underglow_neon_dx"))        # T-389: saiu da loja; a cor continua para quem ainda tem (save sem migrar, rede)
	check(gs.owns("underglow_neon_dx"), "neon de chao original na garagem")
	check_eq(gs.part_light("underglow_neon_dx", "neon"), "ciano", "de fabrica: ciano")
	var pink: DecoLightDef = DecoLightDef.find("rosa")
	check_eq(gs.light_price("underglow_neon_dx", "neon", "rosa"), pink.price, "preco igual ao das outras pecas de neon")
	var money: int = gs.money()
	check(gs.set_part_light("underglow_neon_dx", "neon", "rosa"), "rosa")
	check_eq(gs.money(), money - pink.price, "pagou a troca")
	check_eq(gs.light_price("underglow_neon_dx", "neon", "ciano"), 0, "voltar ao de fabrica e de graca")
	check(not gs.set_part_light("underglow_neon_dx", "led", "rosa"), "papel errado recusado")
	check(not gs.set_part_light("rb_basic", "neon", "rosa"), "outra peca classica nao troca de cor por aqui")   # T-389: fb_basic virou modelo da oficina
	var t: TruckNode = _truck(["underglow_neon_dx"], gs.part_styles())
	var nodes: Array = t._acc_nodes.get("underglow_neon_dx", [])
	check(not nodes.is_empty(), "montou")
	var want: Color = (AccessoryMaterials.make(pink.lamp) as StandardMaterial3D).emission
	for n in nodes:
		var fm: ShaderMaterial = _floor_mat(n as Node3D)
		check(fm != null and (fm.get_shader_parameter("color") as Color).is_equal_approx(want), "chao rosa")
	t.queue_free()
	gs.new_profile()


## No caminhao: cada peca com o seu modo; o padrao do caminhao so mexe nas pecas sem modo proprio; a mancha no chao do
## neon segue o modo da peca; freio deixa tudo fixo e vermelho.
func test_truck_uses_each_part_mode() -> void:
	var styles: Dictionary = {"underglow_twin": {"pattern": "sequential", "neon": "verde"}, "deck_led_box": {"pattern": "breathing"}}
	var t: TruckNode = _truck(["underglow_twin", "deck_led_box", "visor_lamp_row"], styles)
	check_eq(t.part_light_mode("underglow_twin"), 1, "neon de chao sequencial")
	check_eq(t.part_light_mode("deck_led_box"), 3, "deque respirando")
	check_eq(t.part_light_mode("visor_lamp_row"), 0, "viseira sem modo = padrao do caminhao (fixas)")
	t.set_light_pattern("alternate")
	check_eq(t.part_light_mode("underglow_twin"), 1, "padrao do caminhao nao mexe no modo da peca")
	check_eq(t.part_light_mode("deck_led_box"), 3, "nem no do deque")
	check_eq(t.part_light_mode("visor_lamp_row"), 2, "a peca sem modo segue o caminhao")
	for n in t._acc_nodes.get("underglow_twin", []):
		check_eq(AccessoryGlow.floor_mode(n as Node3D), 1, "a mancha no asfalto tambem corre (sequencial)")
	t.set_brake(true, 1.0)
	for n in t._acc_nodes.get("underglow_twin", []):
		var fm: ShaderMaterial = _floor_mat(n as Node3D)
		check(fm != null and is_equal_approx(float(fm.get_shader_parameter("brake")), 1.0), "freando: chao fixo e vermelho")
	t.queue_free()


func test_shader_has_the_wave_on_floor_and_lamps() -> void:
	check(LightPatterns.shader_code().contains("pattern_k("), "lampadas usam a funcao do padrao")
	check(AccessoryGlow.floor_code().contains("pattern_k("), "o chao usa a mesma funcao (onda alinhada com o tubo)")
	var sh := Shader.new()
	sh.code = AccessoryGlow.floor_code()
	check(sh.get_shader_uniform_list().any(func(u: Dictionary) -> bool: return String(u["name"]) == "pattern"), "chao tem o uniforme do modo")


## Save antigo: o padrao geral (aqui "respirando") vai para cada peca com luz; peca sem luz nao ganha; o padrao do
## caminhao volta a fixas; rodar de novo nao muda nada.
func test_old_profile_moves_pattern_to_parts() -> void:
	var gs: Node = _gs()
	for id in ["deck_led_box", "underglow_tube", "skirt_neon_twin"]:   # T-389: era o neon classico e o fb_basic com lampadas
		check(_own(gs, id), "%s" % id)
	check(_own(gs, "visor_lamp_row", false), "viseira so comprada (guardada)")
	if gs.part("mural_koi") != null:
		_own(gs, "mural_koi")
	check(gs.set_part_pattern("deck_led_box", "alternate") and gs.set_part_sign("deck_led_box", 2), "deque com modo e letreiro")
	gs.profile["light_pattern"] = "breathing"
	check(gs.migrate_profile(), "migrou")
	check_eq(String(gs.profile["light_pattern"]), "steady", "padrao do caminhao volta a fixas")
	check_eq(gs.part_light_mode("underglow_tube"), "breathing", "neon de chao ficou respirando")
	check_eq(gs.part_light_mode("skirt_neon_twin"), "breathing", "saia com neon tambem")
	check_eq(gs.part_light_mode("visor_lamp_row"), "breathing", "peca guardada com luz tambem")
	check_eq(gs.part_light_mode("deck_led_box"), "alternate", "peca que ja tinha modo fica com o dela")
	check_eq(int(gs.part_style("deck_led_box").get("sign", -1)), 2, "resto do estilo intacto")
	if gs.owns("mural_koi"):
		check(not gs.part_style("mural_koi").has("pattern"), "peca sem luz nao ganha modo")
	var snap: String = JSON.stringify(gs.profile["part_style"])
	check(not gs.migrate_profile() or JSON.stringify(gs.profile["part_style"]) == snap, "rodar de novo nao muda")
	check_eq(JSON.stringify(gs.profile["part_style"]), snap, "idempotente")
	gs.new_profile()
	gs.migrate_profile()
	check(not (gs.profile.get("part_style", {}) as Dictionary).values().any(func(v: Variant) -> bool: return (v as Dictionary).has("pattern")),
		"perfil novo: nenhuma peca ganha modo")


## Garagem: a secao LUZES saiu; a ficha da peca com luz tem o modo; a sem luz nao.
func test_garage_mode_in_part_sheet() -> void:
	for s in GarageCategories.SUBS["parts"]:
		check(String(s[0]) != "lights", "DECORACAO sem a secao LUZES")
	var gs: Node = _gs()
	check(_own(gs, "underglow_tube"), "neon de chao")   # T-389: era o classico (saiu da loja)
	var scene: Node = (load("res://scenes/garage/garage.tscn") as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(scene)
	scene._set_tab("parts")
	scene._pick_slot("underglow", true)
	check_eq(String(scene._sel), "underglow_tube", "ficha do neon de chao instalado")
	check(scene._right.find_child("Lights_neon_underglow_tube", true, false) != null, "grade de cor do neon na ficha")
	var grid: Node = scene._right.find_child("LightMode_underglow_tube", true, false)
	check(grid != null and grid.get_child_count() == LightPatterns.IDS.size(), "4 modos na ficha da peca")
	var seq: Button = scene._right.find_child("Mode_sequential", true, false) as Button
	check(seq != null and not seq.disabled, "tecla SEQUENCIAL")
	var cur: Button = scene._right.find_child("Mode_steady", true, false) as Button
	check(cur != null and cur.disabled, "FIXAS e a atual (acesa)")
	if seq != null:
		seq.pressed.emit()
	check_eq(gs.part_light_mode("underglow_tube"), "sequential", "tocar muda o modo da peca")
	var seq2: Button = scene._right.find_child("Mode_sequential", true, false) as Button
	check(seq2 != null and seq2.disabled, "a ficha redesenhada mostra SEQUENCIAL aceso")
	scene._pick_slot("rear_bumper", true)
	if String(scene._sel) == "rb_basic":
		check(scene._right.find_child("Mode_steady", true, false) == null, "para-choque traseiro basico (sem luz) sem modo")
	scene.queue_free()
	gs.new_profile()
