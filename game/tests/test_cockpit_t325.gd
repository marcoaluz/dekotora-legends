extends TestCase
## T-325: first-person camera inside the cab. Layout from the measured glass of every cab, the moving parts (wheel,
## needles, head, gear hand), the mesh builder, the interior parts in 3D, and the real race scene: toggling in and
## out, the cuts keep their own camera, the truck glass / inner planes are hidden only while inside, the engine goes
## through the cab bus, C leaves the cab, the settings are kept, and nothing of it reaches the simulation or the net.

const IN_TREE := true
const CABS: Array[String] = ["base_chata", "base_jac", "base_curta", "base_americana", "base_flat_wide", "base_flat_quad",
		"canter", "longo_chata", "leve_jac"]


func _sockets(model: String) -> Dictionary:
	var f := FileAccess.open("res://assets/vehicles/dekotora/truck/sockets/dekotora_truck_%s.json" % model, FileAccess.READ)
	if f == null:
		return {}
	var d: Variant = JSON.parse_string(f.get_as_text())
	return d if d is Dictionary else {}


func _cab_of(model: String) -> String:
	return "canter" if model == "canter" else model.get_slice("_", 1) + ("_" + model.get_slice("_", 2) if model.get_slice_count("_") > 2 else "")


func test_layout_of_every_cab_fits_inside_the_glass() -> void:
	for model in CABS:
		var sk: Dictionary = _sockets(model)
		check(not sk.is_empty(), "%s: medidas da cabine existem" % model)
		var m: Dictionary = (sk.get("measure", {}) as Dictionary).get("cab", {})
		var lay: Dictionary = CockpitLayout.compute(m, _cab_of(model))
		var eye: Vector3 = lay["eye"]
		var wb: Vector3 = lay["ws_bot"]
		var wt: Vector3 = lay["ws_top"]
		var wc: Vector3 = lay["wheel_c"]
		var cc: Vector3 = lay["cluster_c"]
		check(eye.x > 0.2, "%s: volante a direita (mao inglesa, Japao) x=%.2f" % [model, eye.x])
		check(eye.z > wb.z + 0.6 and eye.z < float(lay["back_z"]) - 0.3, "%s: olho entre o para-brisa e a parede de tras" % model)
		check(eye.y > wb.y + 0.2 and eye.y < wt.y, "%s: olho na altura do para-brisa (%.2f entre %.2f e %.2f)" % [model, eye.y, wb.y, wt.y])
		check(float(lay["ceil_y"]) > eye.y + 0.3, "%s: teto acima da cabeca" % model)
		check(wc.z < eye.z - 0.35 and wc.z > wb.z + float(lay["dash_depth"]), "%s: volante entre o motorista e o painel" % model)
		check(cc.z > wb.z and cc.z < wc.z, "%s: instrumentos atras do volante, em cima do painel" % model)
		check(absf(cc.x - eye.x) < 0.01 and absf(wc.x - eye.x) < 0.01, "%s: volante e relogios na frente do motorista" % model)
		check(float(lay["half_w"]) > absf(eye.x) + 0.3, "%s: cabe o motorista entre o centro e a porta" % model)


func test_mirror_glass_comes_from_the_factory_mirror() -> void:
	var g: Dictionary = CockpitLayout.mirror_glass(_sockets("base_chata"))
	check(g.has("l") and g.has("r"), "chata: os dois espelhos medidos")
	if g.has("r"):
		var c: Vector3 = g["r"][0]
		var sz: Vector2 = g["r"][1]
		check(c.x > 1.3 and c.x < 1.8, "espelho direito fora da cabine (x=%.2f)" % c.x)
		check(sz.y > sz.x, "espelho de caminhao e alto (%.2f x %.2f)" % [sz.x, sz.y])
	var lay: Dictionary = CockpitLayout.compute({}, "chata")
	var fb: Array = CockpitLayout.fallback_mirror(lay, "l")
	check((fb[0] as Vector3).x < -1.0, "sem medida: espelho esquerdo do lado de fora")


func test_wheel_follows_curve_lane_change_and_stick() -> void:
	check(CockpitMotion.wheel_target(0.01, 0.0, 0.0) < -0.1, "curva para a esquerda gira o volante para a esquerda")
	check(CockpitMotion.wheel_target(-0.01, 0.0, 0.0) > 0.1, "curva para a direita gira para a direita")
	check(CockpitMotion.wheel_target(0.0, 1.0, 0.0) > 0.5, "troca de faixa para a direita")
	check(CockpitMotion.wheel_target(0.0, 0.0, -1.0) < 0.0, "o direcional aparece na hora")
	check_near(CockpitMotion.wheel_target(-1.0, 1.0, 1.0), CockpitMotion.WHEEL_MAX_RAD, 0.001, "limite (as maos ficam no aro)")
	var m := CockpitMotion.new()
	for i in 60:
		m.step(1.0 / 60.0, 1.0, 0.0, 0.0, 20.0, 0.5, 0.0, 1.0, 0, 4, false)
	check(m.wheel > 0.9, "o volante chega ao angulo pedido (%.2f)" % m.wheel)


func test_needles_cover_the_dials() -> void:
	var half: float = CockpitMotion.SWEEP_RAD * 0.5
	check_near(CockpitMotion.needle(0.0, 0.0, 140.0), -half, 0.001, "0 km/h no comeco da escala")
	check_near(CockpitMotion.needle(140.0, 0.0, 140.0), half, 0.001, "140 km/h no fim")
	check_near(CockpitMotion.needle(999.0, 0.0, 140.0), half, 0.001, "nunca passa do fim")
	check_eq(CockpitMotion.tacho_max(2400.0), 3000.0, "conta-giros vai alem do corte")
	check(CockpitMotion.fuel(0.0) > CockpitMotion.fuel(1.0), "o combustivel desce com a rota")
	check(CockpitMotion.temp(30.0, 0.5) > CockpitMotion.temp(100.0, 0.5), "motor batido esquenta")
	var n: PackedFloat32Array = CockpitMotion.needles(90.0, 1800.0, 2400.0, 0.5, 0.8, 0.5, 0.7)
	check_eq(n.size(), 6, "seis ponteiros")
	check_near(n[0], CockpitMotion.needle(90.0, 0.0, 140.0), 0.0001, "velocimetro = velocidade real")


func test_head_inertia_and_sway_settings() -> void:
	check_eq(CockpitMotion.sway_scale(0, false), 1.0, "normal")
	check_eq(CockpitMotion.sway_scale(1, false), 0.4, "suave")
	check_eq(CockpitMotion.sway_scale(2, false), 0.0, "parado")
	check_eq(CockpitMotion.sway_scale(0, true), 0.4, "Reduzir tremor deixa no maximo suave")
	var m := CockpitMotion.new()
	for i in 90:
		m.step(1.0 / 60.0, 0.0, 0.0, 2.0, 20.0, 0.5, 0.0, 1.0, 0, 3, false)
	check(m.head_pos.z > 0.005, "acelerando a cabeca vai para tras (%.3f)" % m.head_pos.z)
	var c := CockpitMotion.new()
	for i in 90:
		c.step(1.0 / 60.0, 0.0, -3.0, 0.0, 20.0, 0.5, 0.0, 1.0, 0, 3, false)
	check(c.head_pos.x > 0.005, "curva para a esquerda joga a cabeca para a direita (%.3f)" % c.head_pos.x)
	var still := CockpitMotion.new()
	for i in 90:
		still.step(1.0 / 60.0, 0.0, -3.0, 2.0, 20.0, 0.5, 1.0, 0.0, 0, 3, false)
	check(still.head_pos.length() < 0.0001, "parado: a cabeca nao balanca")
	check(still.vibration(25.0, 0.5, 0.0).length() < 0.00001, "parado: sem vibracao")
	check(m.vibration(25.0, 0.5, 1.0).length() < 0.06, "vibracao pequena")
	check(m.head_pos.length() <= CockpitMotion.HEAD_MAX_M + 0.02, "a cabeca nunca vai longe")


func test_look_and_gear_hand() -> void:
	var m := CockpitMotion.new()
	for i in 30:
		m.step(1.0 / 60.0, 0.0, 0.0, 0.0, 20.0, 0.5, 0.0, 1.0, RaceLook.Dir.LEFT, 3, false)
	check_near(m.head_yaw, CockpitMotion.LOOK_YAW_RAD, 0.01, "Q vira a cabeca para a esquerda")
	m.step(1.0 / 60.0, 0.0, 0.0, 0.0, 20.0, 0.5, 0.0, 1.0, 0, 4, false)
	check(m.shift_t >= 0.0, "troca de marcha: a mao esquerda vai ao cambio")
	var peak: float = 0.0
	for i in 60:
		m.step(1.0 / 60.0, 0.0, 0.0, 0.0, 20.0, 0.5, 0.0, 1.0, 0, 4, false)
		peak = maxf(peak, m.shift_weight())
	check_near(peak, 1.0, 0.01, "a mao chega no cambio")
	check_eq(m.shift_weight(), 0.0, "e volta ao volante")
	var hard := CockpitMotion.new()
	hard.step(1.0 / 60.0, 1.5, 0.0, 0.0, 20.0, 0.5, 0.0, 1.0, 0, 3, false)
	for i in 30:
		hard.step(1.0 / 60.0, 1.5, 0.0, 0.0, 20.0, 0.5, 0.0, 1.0, 0, 3, false)
	hard.step(1.0 / 60.0, 1.5, 0.0, 0.0, 20.0, 0.5, 0.0, 1.0, 0, 4, false)
	check(hard.shift_t < 0.0, "virando forte as duas maos ficam no volante")


func test_mesh_builder_winding_follows_the_normal() -> void:
	var mb := CockpitMesh.new()
	mb.quad("a", Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(1, 1, 0), Vector3(0, 1, 0))   # normal +z
	var res: Array = mb.commit()
	var mesh: ArrayMesh = res[0]
	var arr: Array = mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var face: Vector3 = (v[1] - v[0]).cross(v[2] - v[0])
	check(face.dot(n[0]) < 0.0, "Godot: frente no sentido horario visto da normal")
	var t := CockpitMesh.new()
	t.tube("b", PackedVector3Array([Vector3.ZERO, Vector3(0, 0, 1)]), PackedFloat32Array([0.1, 0.1]), 8, false, true)
	check(t.tris > 16, "tubo com tampas tem triangulos (%d)" % t.tris)
	var e := CockpitMesh.new()
	e.extrude("c", PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]), 0.0, 1.0)
	check_eq(e.tris, 12, "perfil de 4 lados extrudado = caixa fechada")


func _truck(cab: String) -> TruckNode:
	var t := TruckNode.new()
	t.body_kind = "base"
	t.cab_kind = cab
	Engine.get_main_loop().root.add_child(t)
	return t


func test_interior_parts_become_3d_and_stay_light() -> void:
	for it in ["", "interior_tufted", "interior_curtain", "interior_chandelier"]:
		var t: TruckNode = _truck("chata")
		var v := CockpitView.new()
		v.setup(t, it, 1, null, 2400.0)
		check(v.get_parent() == t.model, "%s: a cabine e filha do modelo (balanca junto)" % it)
		check(v.tris < 60000, "%s: triangulos no orcamento (%d; T-348 interior detalhado)" % [it, v.tris])
		check(v.surfaces <= 52, "%s: chamadas de desenho no orcamento (%d; T-348)" % [it, v.surfaces])
		var keys: Array = []
		for s in v.shell.mesh.get_surface_count():
			keys.append(v.shell.get_surface_override_material(s))
		match it:
			"interior_tufted":
				check(v.look.finish_of("dash_top") == "tufted" and keys.has(v.look.mat("dash_top")), "capitone: estofado no painel/teto/portas (T-348: por regiao)")
				check(keys.has(v.look.mat("neon")), "capitone: linhas de neon")
			"interior_curtain":
				check(keys.has(v.look.mat("curtain")), "cortina pregueada no para-brisa")
				check(keys.has(v.look.mat("gold")), "franja dourada")
			"interior_chandelier":
				check(v.chandelier != null, "lustre pendurado")
			"":
				check(v.look.finish_of("dash_top") != "tufted" and v.chandelier == null, "de fabrica: sem decoracao")
		check(v.mirrors != null and v.mirrors.glass.has("l") and v.mirrors.glass.has("r"), "%s: dois espelhos" % it)
		t.free()


func test_swing_and_mirror_toggle() -> void:
	var t: TruckNode = _truck("jac")
	var v := CockpitView.new()
	v.setup(t, "interior_chandelier", 2, null, 2400.0)
	v.set_active(true)
	for i in 30:
		v.update(1.0 / 60.0, {"speed": 20.0, "lat_acc": -4.0, "mirror": false})
	check(v.chandelier_angle().x > 0.01, "o lustre balanca para fora da curva (%.3f)" % v.chandelier_angle().x)
	check(not v.mirrors.enabled, "espelho desligado = reflexo falso")
	v.update(1.0 / 60.0, {"speed": 20.0, "mirror": true})
	check(v.mirrors.enabled, "liga junto com o retrovisor")
	var xf: Transform3D = v.camera_xf(20.0, 0.5)
	var local: Vector3 = t.model.global_transform.affine_inverse() * xf.origin
	check(v.interior_box().has_point(local), "o olho fica dentro da cabine")
	v.set_active(false)
	t.free()


func _race() -> Node:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.new_profile()
	gs.pending_route = null
	gs.pending_contract = {}
	var scene: Node = (load("res://scenes/race/race3d.tscn") as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(scene)
	return scene


func _frames(race: Node, n: int) -> void:
	for i in n:
		race._process(1.0 / 60.0)


func test_race_scene_inside_and_out() -> void:
	var race: Node = _race()
	var ck: CockpitGlue = race._cockpit
	check(ck != null, "a corrida monta a cabine")
	if ck == null:
		race.free()
		return
	ck._save = false
	race._camv._save = false
	race._countdown = 0.0
	race._autoplay = true
	if race._intro != null and race._intro.running():
		race._intro.skip()
		race._countdown = 0.0
	ck.wanted = false
	_frames(race, 5)
	check(not ck.used and (ck.view == null or not ck.view.visible), "de fora: cabine escondida (sem tela: nem montada)")
	var glass: Array[MeshInstance3D] = []
	_find_glass(race._trucks[race.player].model, glass)
	check(not glass.is_empty(), "o caminhao tem vidro")
	ck.toggle()
	check(ck.wanted, "F liga a visao de dentro")
	_frames(race, 20)
	var cam: Camera3D = race._cam
	check(ck.used and ck.view.visible, "dentro: a camera e a da cabine")
	var local: Vector3 = race._trucks[race.player].model.global_transform.affine_inverse() * cam.global_position
	check(ck.view.interior_box().has_point(local), "a camera esta no banco do motorista")
	check_near(cam.near, CockpitView.NEAR_M, 0.001, "plano perto curto (volante e maos nao somem)")
	check(not race._camv.mirror.allowed, "retrovisor do HUD some (os espelhos sao os da cabine)")
	check(race._audio.player_engine.interior, "motor pelo barramento da cabine")
	for g in glass:
		check(not g.visible, "vidro escuro do caminhao escondido por dentro (%s)" % g.name)
	var t: TruckSim = race.sim.trucks[race.player]
	var cm: ShaderMaterial = ck.view.look.mat("cluster") as ShaderMaterial
	var ang: Vector4 = cm.get_shader_parameter("ang_a")
	check_near(ang.x, CockpitMotion.needle(t.speed * 3.6, 0.0, CockpitMotion.SPEEDO_MAX_KMH), 0.05, "velocimetro do painel = velocidade da corrida")
	race._cinema.start_cut("finish", 2.0, 1)
	_frames(race, 3)
	check(not ck.used, "corte de chegada usa a camera dele")
	_frames(race, 150)
	check(not race._cinema.active() and ck.used, "depois do corte volta para dentro")
	var mode: int = race._camv.rig.mode
	race._camv.cycle()
	check(not ck.wanted, "C dentro da cabine volta para a camera de fora")
	check_eq(race._camv.rig.mode, mode, "... sem pular a camera de fora")
	_frames(race, 3)
	check(not ck.view.visible and not race._audio.player_engine.interior, "fora de novo: cabine escondida, som de fora")
	check_near(cam.near, 0.2, 0.001, "plano perto de volta")
	for g in glass:
		check(g.visible, "vidro de volta (%s)" % g.name)
	race.free()


func _find_glass(n: Node, out: Array[MeshInstance3D]) -> void:
	var mi: MeshInstance3D = n as MeshInstance3D
	if mi != null and mi.mesh != null and mi.mesh.get_surface_count() == 1 and CockpitView.is_glass(mi.get_active_material(0)):
		out.append(mi)
	for c in n.get_children():
		_find_glass(c, out)


func test_settings_round_trip() -> void:
	var s: Node = Engine.get_main_loop().root.get_node("Settings")
	var old_v: bool = s.cockpit_view
	var old_s: int = s.cockpit_sway
	s.cockpit_view = true
	s.cockpit_sway = 2
	s.save_settings("user://test_settings_t325.cfg")
	s.cockpit_view = false
	s.cockpit_sway = 0
	s.load_settings("user://test_settings_t325.cfg")
	check(s.cockpit_view, "a escolha de dentro fica gravada")
	check_eq(s.cockpit_sway, 2, "o balanco fica gravado")
	s.cockpit_view = old_v
	s.cockpit_sway = old_s
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_settings_t325.cfg"))


func test_simulation_and_network_never_see_the_cab() -> void:
	for dir in ["res://scripts/sim/", "res://scripts/net/"]:
		for f in DirAccess.get_files_at(dir):
			if not f.ends_with(".gd"):
				continue
			var txt: String = FileAccess.get_file_as_string(dir + f)
			check(not txt.contains("Cockpit"), "%s%s nao conhece a cabine (so visual local)" % [dir, f])
	check(Protocol.VERSION >= 33, "protocolo de rede igual (nada novo vai para o servidor; 33 = T-354, 34 = T-436)")
	check(InputMap.has_action("cockpit_view"), "acao cockpit_view (F / direcional para cima)")


func test_planes_inside_the_cab_are_cut_only_from_a_copy() -> void:
	var mb := CockpitMesh.new()
	mb.quad("a", Vector3(-0.1, 0, 0), Vector3(0.1, 0, 0), Vector3(0.1, 0.2, 0), Vector3(-0.1, 0.2, 0))             # inside
	mb.quad("a", Vector3(5, 0, 0), Vector3(5.2, 0, 0), Vector3(5.2, 0.2, 0), Vector3(5, 0.2, 0))                 # outside
	var mesh: ArrayMesh = mb.commit()[0]
	var box := AABB(Vector3(-1, -1, -1), Vector3(2, 2, 2))
	var cut: ArrayMesh = CockpitView.cull_mesh(mesh, Transform3D.IDENTITY, box)
	check(cut != null, "corta o que esta dentro")
	if cut != null:
		var idx: PackedInt32Array = cut.surface_get_arrays(0)[Mesh.ARRAY_INDEX]
		check_eq(idx.size(), 6, "sobra so o quadrado de fora (2 triangulos)")
	check_eq(mesh.surface_get_array_len(0), 12, "a malha original fica intacta")
	check(CockpitView.cull_mesh(mesh, Transform3D(Basis.IDENTITY, Vector3(0, 50, 0)), box) == null, "nada dentro = nada a fazer")
