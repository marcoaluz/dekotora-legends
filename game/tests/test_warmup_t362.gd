extends TestCase
## T-362 fase 6: pre-aquecimento. Shaders: um exemplar de cada TIPO de malha da cena (mesma malha + mesmos materiais +
## mesmo jeito de instanciar), tambem os escondidos, desenhado por uma COPIA (o original nunca muda). Sons: os efeitos
## da corrida e as falas dos rivais sao lidos em segundo plano na montagem da corrida, nao no 1o uso.

const IN_TREE := true


func _root() -> Window:
	return Engine.get_main_loop().root


func test_one_kind_per_mesh_and_materials() -> void:
	var holder := Node3D.new()
	_root().add_child(holder)
	var box := BoxMesh.new()
	var ball := SphereMesh.new()
	var red := StandardMaterial3D.new()
	var a := MeshInstance3D.new()
	a.mesh = box
	var b := MeshInstance3D.new()                  # same mesh, same materials: same kind
	b.mesh = box
	var c := MeshInstance3D.new()                  # same mesh, another surface material: another kind
	c.mesh = box
	c.set_surface_override_material(0, red)
	var d := MeshInstance3D.new()                  # hidden things count too (signal halos, smoke meshes)
	d.mesh = ball
	d.visible = false
	var e := MeshInstance3D.new()                  # no mesh: nothing to warm
	var mm := MultiMesh.new()
	mm.mesh = box
	var f := MultiMeshInstance3D.new()             # instanced drawing of the same mesh: another kind
	f.multimesh = mm
	for n in [a, b, c, d, e, f]:
		holder.add_child(n)
	var kinds: Array[GeometryInstance3D] = ShaderWarmup.pick_kinds(holder)
	check_eq(kinds.size(), 4, "4 tipos: caixa, caixa com outro material, esfera escondida, caixa instanciada")
	check(kinds.has(d), "o escondido entra (o pisca e a fumaca nascem escondidos)")
	check(not kinds.has(e), "sem malha nao entra")
	check(not (kinds.has(a) and kinds.has(b)), "malha e materiais iguais = um exemplar so")
	holder.free()


func test_copy_draws_the_same_and_leaves_the_original_alone() -> void:
	var box := BoxMesh.new()
	var red := StandardMaterial3D.new()
	var over := StandardMaterial3D.new()
	var src := MeshInstance3D.new()
	src.mesh = box
	src.set_surface_override_material(0, red)
	src.material_override = over
	src.visible = false
	src.visibility_range_end = 140.0
	var cp: MeshInstance3D = ShaderWarmup.copy_of(src) as MeshInstance3D
	check(cp != null and cp.mesh == box, "copia com a mesma malha")
	check(cp != null and cp.get_surface_override_material(0) == red and cp.material_override == over, "e os mesmos materiais")
	check(cp != null and cp.visible and cp.visibility_range_end == 0.0, "a copia e visivel e sem distancia limite")
	check(cp != null and cp.extra_cull_margin >= 10000.0, "e e desenhada onde estiver")
	check(not src.visible and src.visibility_range_end == 140.0 and src.extra_cull_margin == 0.0, "o original fica como estava")
	var mm := MultiMesh.new()
	mm.mesh = box
	mm.use_colors = true
	var msrc := MultiMeshInstance3D.new()
	msrc.multimesh = mm
	var mcp: MultiMeshInstance3D = ShaderWarmup.copy_of(msrc) as MultiMeshInstance3D
	check(mcp != null and mcp.multimesh != mm and mcp.multimesh.mesh == box and mcp.multimesh.instance_count == 1,
			"instanciado: uma copia de 1 exemplar (nao as milhares do original)")
	check(mcp != null and mcp.multimesh.use_colors, "com as mesmas opcoes de instancia")
	for n in [src, cp, msrc, mcp]:
		if n != null:
			n.free()


func test_no_warmup_without_a_window() -> void:
	check(not ShaderWarmup.enabled(), "na suite (sem janela) nao ha o que aquecer")
	var holder := Node3D.new()
	check(ShaderWarmup.start(holder) == null, "e a corrida segue sem o no")
	holder.free()
	check(ShaderWarmup.HOLD_MAX_S <= 6.0, "a contagem espera o aquecimento no maximo 6 s")


func test_race_sounds_load_in_the_background() -> void:
	var bus: Node = _root().get_node("AudioBus")
	var before: bool = bus._streams.has("gear_shift_1")
	var n: int = bus.warm(["sfx/truck/"] as Array[String])
	check(before or n > 0, "os sons da corrida entram na fila de leitura (%d)" % n)
	var s: AudioStream = bus.stream("gear_shift_1")
	check(s != null, "o som da troca de marcha esta pronto quando e pedido")
	check(not bus._warming.has("gear_shift_1"), "e sai da fila")
	check_eq(bus.warm(["sfx/truck/"] as Array[String]) + bus._warming.size(), bus._warming.size(), "nada e pedido duas vezes")
	for name in bus._warming.keys():               # collect everything: nothing pending when the suite closes
		bus.stream(name)
	check(bus._warming.is_empty(), "fila vazia")


func test_voice_lines_load_in_the_background() -> void:
	var vp := VoicePlayer.new()
	_root().add_child(vp)
	var vid: String = VoiceBank.PLAYER_DEFAULT
	var have: int = 0
	for lid in VoiceBank.line_ids():
		if VoiceBank.audio_path(vid, lid) != "":
			have += 1
	var n: int = vp.warm([vid, vid, ""] as Array[String])
	check_eq(n, have, "uma leitura por fala que existe (voz repetida e vazia nao contam)")
	check_eq(vp.warm([vid] as Array[String]), 0, "nada e pedido duas vezes")
	for path in vp._warming.keys():
		ResourceLoader.load_threaded_get(String(path))
	vp._warming.clear()
	vp.free()


func test_back_presses_the_back_button_on_top() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	check(not bool(ProjectSettings.get_setting("application/config/quit_on_go_back", true)),
			"o Voltar do Android nao fecha mais o jogo sozinho")
	check(BackNav.target(tree) == null, "sem tela com VOLTAR: nada a apertar")
	check_eq(BackNav.go_back(tree, false), "", "Esc sem ter para onde voltar: nada")
	var got: Array[String] = []
	var under := Button.new()
	under.add_to_group(BackNav.GROUP)
	under.pressed.connect(func() -> void: got.append("baixo"))
	_root().add_child(under)
	var top := Button.new()
	top.add_to_group(BackNav.GROUP)
	top.pressed.connect(func() -> void: got.append("cima"))
	_root().add_child(top)
	check_eq(BackNav.go_back(tree, false), "button", "Esc aperta o VOLTAR")
	check_eq(got, ["cima"] as Array[String], "o da tela de cima (o ultimo da arvore)")
	top.visible = false
	check_eq(BackNav.go_back(tree, true), "button", "Voltar do Android tambem")
	check_eq(got, ["cima", "baixo"] as Array[String], "botao escondido nao conta: vale o de baixo")
	under.disabled = true
	check(BackNav.target(tree) == null, "botao desligado nao conta")
	under.free()
	top.free()
	var op := OptionsPanel.new()
	_root().add_child(op)
	var b: Button = BackNav.target(tree)
	check(b != null and op.is_ancestor_of(b), "o VOLTAR das Opcoes esta no grupo")
	op.free()


func test_esc_pauses_once_and_back_resumes() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var gs: Node = _root().get_node("GameState")
	gs.new_profile()
	gs.last_duel_key = ""
	gs.pending_route = load("res://data/routes/kanto_1_coast.tres") as RouteDef
	gs.pending_contract = {}
	var race: Node = (load("res://scenes/race/race3d.tscn") as PackedScene).instantiate()
	_root().add_child(race)
	var old_scene: Node = tree.current_scene
	tree.current_scene = race
	var esc := InputEventAction.new()
	esc.action = "pause"
	esc.pressed = true
	race._unhandled_input(esc)
	check(tree.paused, "Esc pausa a corrida")
	check(race.get_viewport().is_input_handled(), "e o evento para ali (o BackNav nao despausa no mesmo aperto)")
	check_eq(BackNav.go_back(tree, false), "pause", "na pausa, Esc de novo (ou o Voltar) volta para a pista")
	check(not tree.paused, "despausou")
	check_eq(BackNav.go_back(tree, true), "pause", "correndo, o Voltar do Android pausa")
	check(tree.paused, "pausou")
	tree.paused = false
	tree.current_scene = old_scene
	race.free()
	gs.pending_route = null
	gs.new_profile()
