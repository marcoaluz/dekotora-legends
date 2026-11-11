extends TestCase
## T-368: o mecanico (Oyassan) no jogo: falas (pt-BR e en), caixa de conversa com a foto, ator 3D (clipes, pacote de
## salgadinho so ao comer), caminhada na garagem (anda em volta do caminhao, sai do caminho da camera, nao anda no modo
## reduzido) e a mesa do mapa da Campanha.

const IN_TREE := true


func _root() -> Node:
	return Engine.get_main_loop().root


func _json(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path)) as Dictionary


func test_lines_have_text_in_both_languages() -> void:
	var pt: Dictionary = _json("res://data/i18n/pt-BR.json")
	var en: Dictionary = _json("res://data/i18n/en.json")
	for id in MechanicLines.all_ids():
		check(pt.has("mechanic." + id) and String(pt["mechanic." + id]) != "", "pt-BR: " + id)
		check(en.has("mechanic." + id) and String(en["mechanic." + id]) != "", "en: " + id)
		check(String(pt["mechanic." + id]) != String(en["mechanic." + id]), "en traduzido: " + id)
	for k in ["mechanic.name", "mechanic.talk_hint"]:
		check(pt.has(k) and en.has(k), "chave " + k)
	# sem kanji/kana na interface (T-309)
	for id in MechanicLines.all_ids():
		for d in [pt, en]:
			for c in String(d["mechanic." + id]):
				check(c.unicode_at(0) < 0x3000, "sem japones: " + id)


func test_lines_pick_in_turn_and_durations() -> void:
	MechanicLines.reset()
	for ctx in MechanicLines.contexts():
		var pool: Array = MechanicLines.POOLS[ctx] as Array
		var seen: Array[String] = []
		for i in pool.size():
			seen.append(MechanicLines.pick(ctx))
		check_eq(seen.size(), pool.size(), "uma fala por vez: " + ctx)
		check_eq(seen[0], String(pool[0]), "comeca pela 1a: " + ctx)
		check_eq(MechanicLines.pick(ctx), String(pool[0]), "volta ao comeco: " + ctx)
	check_eq(MechanicLines.pick("nao_existe"), "", "contexto desconhecido")
	for id in MechanicLines.all_ids():
		var d: float = MechanicLines.duration(id)
		check(d >= 2.6 and d <= 9.0, "duracao razoavel: %s = %.1f" % [id, d])
	for ctx in MechanicLines.GESTURE:
		var g: String = String(MechanicLines.GESTURE[ctx])
		check(g == "" or MechanicActor.STATE_CLIP.has(g), "gesto existe: " + g)


func test_actor_has_every_clip_and_snack_only_when_eating() -> void:
	if not MechanicActor.available():
		return
	var a := MechanicActor.new()
	_root().add_child(a)
	check(a.anim != null and a.skeleton != null, "modelo carregou com esqueleto e animacoes")
	check_eq(a.skeleton.get_bone_count(), 24, "24 ossos")
	for s in MechanicActor.STATE_CLIP:
		check(a.anim.has_animation(String(MechanicActor.STATE_CLIP[s])), "clipe do estado " + String(s))
	check(a.snack != null and not a.snack.visible, "salgadinho escondido parado")
	a.play("eat")
	check(a.snack.visible, "salgadinho na mao comendo")
	a.play("idle")
	a._process(0.5)
	check(not a.snack.visible, "salgadinho some ao parar de comer")
	a.play("wave", "idle", 2.0)
	check(a.is_gesture(), "acenar e gesto")
	a._process(2.1)
	check_eq(a.state, "idle", "gesto volta ao parado")
	a.start_cycle([["map", 1.0], ["eat", 1.0]])
	check_eq(a.state, "map", "ciclo comeca no mapa")
	a._process(1.1)
	check_eq(a.state, "eat", "ciclo passa para comer")
	a.interrupt("wave", 1.0)
	check_eq(a.state, "wave", "interrupcao acena")
	a._process(1.1)
	check(a.state == "eat" or a.state == "map", "volta ao ciclo depois do aceno")
	a.queue_free()


func _garage() -> GarageMechanic:
	var cam := Camera3D.new()
	_root().add_child(cam)
	var m := GarageMechanic.new()
	m.camera = cam
	_root().add_child(m)
	m.reduced = false
	return m


func _put_camera(m: GarageMechanic, th: float, dist: float = 18.0) -> void:
	m.camera.global_position = m.center + Vector3(sin(th) * GarageMechanic.RING_A, 0.0, cos(th) * m.ring_b).normalized() * dist + Vector3(0, 3, 0)


func test_garage_math() -> void:
	check_near(GarageMechanic.angle_diff(deg_to_rad(350.0), deg_to_rad(10.0)), deg_to_rad(-20.0), 0.001, "diferenca de angulo passa por 0")
	check_near(GarageMechanic.remaining(0.0, deg_to_rad(90.0), 1.0), deg_to_rad(90.0), 0.001, "restante para a frente")
	check_near(GarageMechanic.remaining(0.0, deg_to_rad(90.0), -1.0), deg_to_rad(270.0), 0.001, "restante dando a volta")


func test_garage_path_stays_off_truck_and_inside_stage() -> void:
	var m: GarageMechanic = _garage()
	for d in TruckNode.LENGTH_DELTA.values():          # todos os modelos: do Canter (-4,6 m) a carreta (+5,5 m)
		m.set_length_delta(float(d))
		var mid: float = GarageMechanic.TRUCK_MID_Z - float(d) * 0.5
		var half_len: float = 5.9 + float(d) * 0.5 + 0.3
		for i in 72:
			var p: Vector3 = m.ring_point(deg_to_rad(float(i) * 5.0))
			var dx: float = maxf(absf(p.x) - 1.45, 0.0)                 # meia largura 1,25 m + corpo dele
			var dz: float = maxf(absf(p.z - mid) - half_len, 0.0)
			check(sqrt(dx * dx + dz * dz) >= 1.2, "caminho a 1,2 m ou mais do caminhao (delta %.1f) em %d graus" % [float(d), i * 5])
			check(absf(p.x) <= 6.0, "caminho dentro do palco visivel em %d graus" % (i * 5))
	m.queue_free()
	m.camera.queue_free()


func test_garage_walks_away_from_camera_and_never_crosses_its_arc() -> void:
	var m: GarageMechanic = _garage()
	# camera do lado dele: ele sai do arco
	m.theta = deg_to_rad(20.0)
	_put_camera(m, m.theta)
	check(m.in_forbidden(m.theta), "camera do lado dele = arco proibido")
	for i in 400:
		m._process(0.1)
	check(not m.in_forbidden(m.theta), "saiu do arco da camera andando")
	# caminho que passaria pelo arco da camera: da a volta
	m.stop_speaking()
	m._goal = NAN
	m.theta = deg_to_rad(80.0)
	_put_camera(m, 0.0)
	var ok: bool = m.walk_to(deg_to_rad(-80.0))
	check(ok, "anda")
	check_eq(m._dir, 1.0, "o caminho curto passa pela camera: da a volta (sentido +)")
	var crossed: bool = false
	for i in 1500:
		m._process(0.1)
		if m.in_forbidden(m.theta) and m.state == "walk":
			crossed = true
	check(not crossed, "nunca andou dentro do arco da camera")
	m.queue_free()
	m.camera.queue_free()


func test_garage_reduced_mode_does_not_walk() -> void:
	var m: GarageMechanic = _garage()
	m.reduced = true
	check(not m.walk_to(1.0), "reduzido nao anda")
	var th: float = m.theta
	for i in 600:
		m._process(0.1)
		check(m.state != "walk", "reduzido nunca caminha")
	check_eq(m.theta, th, "reduzido fica no lugar")
	# camera do lado dele: some em vez de andar
	_put_camera(m, m.theta)
	m._process(0.1)
	check(not m.visible, "reduzido some enquanto a camera esta do lado dele")
	m.queue_free()
	m.camera.queue_free()


func test_garage_speaks_then_goes_back() -> void:
	var m: GarageMechanic = _garage()
	m.speak(2.0, "agree", true)
	check(m.is_speaking(), "falando")
	check_eq(m.state, "agree", "gesto primeiro")
	m._process(2.5)
	m._process(0.1)
	check(not m.is_speaking(), "terminou de falar")
	check_eq(m.state, "idle", "volta a ficar parado")
	m.queue_free()
	m.camera.queue_free()


func test_talk_box_shows_picture_and_ends() -> void:
	var box := MechanicTalkBox.new()
	box.quiet = true
	_root().add_child(box)
	var got: Array = []
	box.line_started.connect(func(d: float, c: String) -> void: got.append([d, c]))
	var ended: Array = [0]
	box.line_ended.connect(func() -> void: ended[0] += 1)
	check(not box.visible, "escondida ate falar")
	var id: String = box.say("install")
	check(id != "", "disse uma fala")
	check(box.visible and box.busy(), "visivel e falando")
	check_eq(got.size(), 1, "avisou que comecou")
	check(float(got[0][0]) > 2.0 and String(got[0][1]) == "install", "duracao e contexto")
	check_eq(box.say("chat"), "", "nao atropela a fala")
	check(box.say("chat", true) != "", "force troca de fala")
	box._process(100.0)
	check(not box.busy() and not box.visible, "acabou sozinha")
	check(ended[0] >= 1, "avisou que acabou")
	box.say("enter")
	box.skip()
	check(not box.busy(), "toque pula")
	box.queue_free()


func test_menu_yard_has_mechanic_at_the_map_table() -> void:
	if not MechanicActor.available():
		return
	var scene: PackedScene = load("res://scenes/menu/main_menu.tscn") as PackedScene
	if scene == null:
		return
	var menu: Node = scene.instantiate()
	_root().add_child(menu)
	var bg: Object = menu.get("backdrop") if menu.get("backdrop") != null else null
	var found: Array[Node] = menu.find_children("MechanicActor", "", true, false)
	check(not found.is_empty(), "Oyassan esta no patio do menu")
	if not found.is_empty():
		var a: MechanicActor = found[0] as MechanicActor
		check_eq(a.state, "map", "comeca olhando o mapa")
		check(a.global_position.x < -9.0 and a.global_position.x > -12.5, "do lado da loja, junto da mesa do mapa")
	menu.queue_free()
