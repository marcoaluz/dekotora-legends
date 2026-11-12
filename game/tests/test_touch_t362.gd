extends TestCase
## T-362 fase 1: controles na tela novos. Regras puras (InputDevice, TouchLayout, SafeArea) e o TouchControls de
## verdade recebendo InputEventScreenTouch / ScreenDrag: 4 dedos ao mesmo tempo, soltar um nao solta os outros,
## deslizar do acelerador para o freio troca de pedal, acelerador progressivo, overlay so quando o ultimo
## dispositivo foi toque, canhoto espelhado.

const IN_TREE := true
const DP_PER_UNIT: float = 1.6             # celular de 6,5": 270 unidades = 432 dp


func _touch_ev(idx: int, pos: Vector2, pressed: bool, device: int = 0) -> InputEventScreenTouch:
	var e := InputEventScreenTouch.new()
	e.index = idx
	e.position = pos
	e.pressed = pressed
	e.device = device
	return e


func _touch(tc: TouchControls, idx: int, pos: Vector2, pressed: bool) -> void:
	tc._input(_touch_ev(idx, pos, pressed))


func _drag(tc: TouchControls, idx: int, pos: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = idx
	e.position = pos
	tc._input(e)


func _make(input: LocalInput) -> TouchControls:
	var tc := TouchControls.new()
	tc.target = input
	tc.force = InputDevice.Overlay.ALWAYS
	Engine.get_main_loop().root.add_child(tc)
	return tc


func test_device_classify() -> void:
	check_eq(InputDevice.classify(_touch_ev(0, Vector2.ZERO, true)), InputDevice.Kind.TOUCH, "dedo de verdade = toque")
	check_eq(InputDevice.classify(_touch_ev(0, Vector2.ZERO, true, InputEvent.DEVICE_ID_EMULATION)), -1,
			"toque emulado pelo mouse no PC nao conta")
	var k := InputEventKey.new()
	k.keycode = KEY_W
	k.pressed = true
	check_eq(InputDevice.classify(k), InputDevice.Kind.KEYBOARD, "tecla = teclado")
	k.echo = true
	check_eq(InputDevice.classify(k), -1, "repeticao da tecla nao conta")
	var back := InputEventKey.new()
	back.keycode = KEY_BACK
	back.pressed = true
	check_eq(InputDevice.classify(back), -1, "botao Voltar do celular nao e teclado")
	var mb := InputEventMouseButton.new()
	mb.pressed = true
	check_eq(InputDevice.classify(mb), InputDevice.Kind.KEYBOARD, "clique do mouse = PC")
	mb.device = InputEvent.DEVICE_ID_EMULATION
	check_eq(InputDevice.classify(mb), -1, "mouse emulado pelo dedo nao conta")
	check_eq(InputDevice.classify(InputEventMouseMotion.new()), -1, "mexer o mouse nao conta")
	var jb := InputEventJoypadButton.new()
	jb.pressed = true
	check_eq(InputDevice.classify(jb), InputDevice.Kind.GAMEPAD, "botao do controle")
	var jm := InputEventJoypadMotion.new()
	jm.axis_value = 0.2
	check_eq(InputDevice.classify(jm), -1, "analogico parado (folga) nao conta")
	jm.axis_value = -0.8
	check_eq(InputDevice.classify(jm), InputDevice.Kind.GAMEPAD, "analogico empurrado")


func test_overlay_rule() -> void:
	var o := InputDevice.Overlay
	var k := InputDevice.Kind
	check(not InputDevice.overlay_wanted(o.AUTO, k.KEYBOARD), "Auto + teclado: nenhum botao na tela")
	check(not InputDevice.overlay_wanted(o.AUTO, k.GAMEPAD), "Auto + controle: nenhum botao na tela")
	check(InputDevice.overlay_wanted(o.AUTO, k.TOUCH), "Auto + toque: botoes")
	check(InputDevice.overlay_wanted(o.ALWAYS, k.KEYBOARD), "Sempre")
	check(not InputDevice.overlay_wanted(o.NEVER, k.TOUCH), "Nunca")


func test_layout_sizes_and_clearances() -> void:
	var b1: Dictionary = TouchLayout.build(Vector2(600, 270), 1.0)
	var thr: Rect2 = b1["throttle"]["rect"]
	var brk: Rect2 = b1["brake"]["rect"]
	check(thr.size.y / 270.0 > 0.13 and thr.size.y / 270.0 < 0.18, "acelerador ~15%% da altura (veio %.3f)" % (thr.size.y / 270.0))
	check(brk.size.x < thr.size.x and brk.size.y < thr.size.y, "freio menor que o acelerador")
	check(brk.end.x < thr.position.x, "freio a esquerda do acelerador")
	check(thr.end.x > 600.0 - 20.0 and thr.end.y > 270.0 - 16.0, "acelerador no canto inferior direito")
	check((b1["throttle"]["hit"] as Rect2).get_area() > thr.get_area() * 1.6, "folga de toque invisivel bem maior que o pedal")
	check_near(float(b1["left"]["radius"]) * 2.0 * DP_PER_UNIT, 64.0, 1.0, "setas de 64 dp")
	for id in ["horn", "voice", "look", "camera", "passing", "pause"]:
		var dp: float = float(b1[id]["radius"]) * 2.0 * DP_PER_UNIT
		check(dp >= 44.0 and dp <= 52.5, "%s entre 44 e 52 dp (veio %.1f)" % [id, dp])
	for hud in [Vector2(480, 270), Vector2(600, 270), Vector2(480, 360)]:
		for s in [0.7, 1.0, 1.3]:
			for lefty in [false, true]:
				for ins in [Rect2(), Rect2(22, 0, 0, 10), Rect2(0, 0, 22, 10)]:
					_check_layout(hud, s, lefty, ins)


func _check_layout(hud: Vector2, s: float, lefty: bool, ins: Rect2) -> void:
	var tag: String = "%s x%.1f %s %s" % [hud, s, "canhoto" if lefty else "destro", ins]
	var b: Dictionary = TouchLayout.build(hud, s, ins, lefty)
	var safe := Rect2(ins.position.x, ins.position.y, hud.x - ins.position.x - ins.size.x, hud.y - ins.position.y - ins.size.y)
	var column := Rect2(hud.x * 0.5 - HudLayout.TRUCK_HALF_W, 0.0, HudLayout.TRUCK_HALF_W * 2.0, hud.y)
	var ids: Array = b.keys()
	for i in ids.size():
		var a: Dictionary = b[ids[i]]
		check(safe.grow(0.01).encloses(a["rect"]), "%s: %s dentro da area segura" % [tag, ids[i]])
		check(not TouchLayout.blocks(a, column), "%s: %s fora do campo de visao do caminhao" % [tag, ids[i]])
		for j in range(i + 1, ids.size()):
			var c: Dictionary = b[ids[j]]
			var clash: bool
			if String(a["shape"]) == "pedal" and String(c["shape"]) == "pedal":
				clash = (a["hit"] as Rect2).grow(-0.05).intersects(c["hit"])   # the two pedals share an edge on purpose
			elif String(a["shape"]) == "pedal":
				clash = TouchLayout.blocks(c, a["hit"])
			elif String(c["shape"]) == "pedal":
				clash = TouchLayout.blocks(a, c["hit"])
			else:
				clash = (a["center"] as Vector2).distance_to(c["center"]) < (float(a["radius"]) + float(c["radius"])) * TouchLayout.HIT_MUL
			check(not clash, "%s: areas de toque de %s e %s nao se cobrem" % [tag, ids[i], ids[j]])
	var pedals_right: bool = (b["throttle"]["center"] as Vector2).x > hud.x * 0.5
	check(pedals_right != lefty, "%s: pedais do lado certo" % tag)
	check(((b["left"]["center"] as Vector2).x < hud.x * 0.5) != lefty, "%s: setas do lado certo" % tag)
	check((b["left"]["center"] as Vector2).x < (b["right"]["center"] as Vector2).x, "%s: seta esquerda a esquerda" % tag)


func test_lefty_mirrors_sides_not_arrows() -> void:
	var b: Dictionary = TouchLayout.build(Vector2(600, 270), 1.0, Rect2(), true)
	check((b["left"]["center"] as Vector2).x < (b["right"]["center"] as Vector2).x, "canhoto: a seta < continua a esquerda da >")
	check((b["left"]["center"] as Vector2).x > 300.0, "canhoto: setas na direita")
	check((b["throttle"]["rect"] as Rect2).position.x < 20.0, "canhoto: acelerador no canto inferior esquerdo")
	check((b["brake"]["center"] as Vector2).x > (b["throttle"]["center"] as Vector2).x, "canhoto: freio ao lado, para dentro")


func test_progressive_amount() -> void:
	var b: Dictionary = TouchLayout.build(Vector2(600, 270), 1.0)["throttle"]
	var r: Rect2 = b["rect"]
	var cx: float = r.get_center().x
	check_near(TouchLayout.throttle_amount(b, Vector2(cx, r.end.y), false), 1.0, 0.0001, "desligado: sempre 100%")
	check_near(TouchLayout.throttle_amount(b, Vector2(cx, r.end.y + 20.0), true), 0.5, 0.0001, "progressivo: embaixo = 50%")
	check_near(TouchLayout.throttle_amount(b, Vector2(cx, r.get_center().y), true), 0.75, 0.0001, "progressivo: meio = 75%")
	check_near(TouchLayout.throttle_amount(b, Vector2(cx, r.position.y - 9.0), true), 1.0, 0.0001, "progressivo: topo = 100%")


func test_dp_scale_and_safe_area() -> void:
	check_near(TouchLayout.dp_scale(false, 1080.0, 96.0), 1.0, 0.0001, "PC: 1")
	check_near(TouchLayout.dp_scale(true, 1080.0, 400.0), 1.0, 0.0001, "celular de 6,5 pol: 1")
	check_near(TouchLayout.dp_scale(true, 1600.0, 320.0), 0.6, 0.0001, "tablet de 10 pol: controles menores (minimo 0,6)")
	check(TouchLayout.dp_scale(true, 720.0, 320.0) <= 1.1, "celular pequeno: no maximo 1,1")
	var ins: Rect2 = SafeArea.from_rects(Vector2(600, 270), Rect2i(88, 0, 2312, 1040), Vector2i(2400, 1080))
	check_near(ins.position.x, 22.0, 0.01, "entalhe de 88 px a esquerda = 22 unidades")
	check_near(ins.size.y, 10.0, 0.01, "barra de gestos de 40 px embaixo = 10 unidades")
	check_eq(SafeArea.from_rects(Vector2(600, 270), Rect2i(), Vector2i(2400, 1080)), Rect2(), "sem dado = sem margem")


func test_four_fingers_at_once() -> void:
	var input := LocalInput.new()
	var tc: TouchControls = _make(input)
	var b: Dictionary = tc.buttons()
	var taps: Array[String] = []
	tc.tapped.connect(func(id: String) -> void: taps.append(id))
	_touch(tc, 0, b["throttle"]["center"], true)
	_touch(tc, 1, b["right"]["center"], true)
	_touch(tc, 2, b["camera"]["center"], true)
	_touch(tc, 3, b["horn"]["center"], true)
	check_eq(input.touch_throttle, 1.0, "4 dedos: acelera")
	check_eq(input.touch_steer, 1.0, "4 dedos: vira")
	check(input.touch_horn, "4 dedos: buzina")
	_touch(tc, 2, b["camera"]["center"], false)
	check_eq(taps, ["camera"] as Array[String], "4 dedos: trocou de camera (toque curto)")
	check_eq(input.touch_throttle, 1.0, "soltar a camera nao solta o acelerador")
	check_eq(input.touch_steer, 1.0, "soltar a camera nao solta a seta")
	check(input.touch_horn, "soltar a camera nao solta a buzina")
	_touch(tc, 1, b["right"]["center"], false)
	check_eq(input.touch_steer, 0.0, "soltou a seta")
	check_eq(input.touch_throttle, 1.0, "o acelerador continua")
	check(input.touch_horn, "a buzina continua")
	_touch(tc, 0, b["throttle"]["center"], false)             # o dedo 0 (o primeiro) sai e o 3 fica
	check_eq(input.touch_throttle, 0.0, "soltou o acelerador")
	check(input.touch_horn, "a buzina continua sem o primeiro dedo")
	_touch(tc, 3, b["horn"]["center"], false)
	check(not input.touch_horn, "soltou a buzina")
	var cmd: Commands = input.poll()
	check_eq(cmd.throttle, 0.0, "nada preso no fim")
	tc.free()


func test_slide_between_pedals_and_arrows() -> void:
	var input := LocalInput.new()
	var tc: TouchControls = _make(input)
	var b: Dictionary = tc.buttons()
	var thr: Vector2 = b["throttle"]["center"]
	var brk: Vector2 = b["brake"]["center"]
	_touch(tc, 5, thr, true)
	check_eq(input.touch_throttle, 1.0, "pisou no acelerador")
	_drag(tc, 5, thr.lerp(brk, 0.5))
	check(input.touch_throttle + input.touch_brake == 1.0, "no meio do caminho ainda ha um pedal apertado")
	_drag(tc, 5, brk)
	check_eq(input.touch_throttle, 0.0, "deslizou: solta o acelerador")
	check_eq(input.touch_brake, 1.0, "deslizou: freia sem levantar o dedo")
	_drag(tc, 5, thr)
	check_eq(input.touch_throttle, 1.0, "voltou para o acelerador")
	check_eq(input.touch_brake, 0.0, "e soltou o freio")
	_drag(tc, 5, thr + Vector2(-20, -120))
	check_eq(input.touch_throttle, 0.0, "dedo longe do pedal: solta")
	_drag(tc, 5, thr)
	check_eq(input.touch_throttle, 1.0, "voltou ao pedal: aperta de novo")
	_touch(tc, 5, thr, false)
	# a finger resting on the glass can slide onto a pedal, never onto a small button
	_touch(tc, 6, thr + Vector2(-30, -130), true)
	_drag(tc, 6, b["passing"]["center"])
	check(not input.touch_passing, "dedo que veio do vidro nao aperta botao pequeno")
	_drag(tc, 6, brk)
	check_eq(input.touch_brake, 1.0, "dedo que veio do vidro pega o pedal")
	_touch(tc, 6, brk, false)
	check_eq(input.touch_brake, 0.0, "soltou")
	# arrows: slide from one to the other
	_touch(tc, 7, b["left"]["center"], true)
	check_eq(input.touch_steer, -1.0, "seta esquerda")
	_drag(tc, 7, b["right"]["center"])
	check_eq(input.touch_steer, 1.0, "deslizou para a seta direita")
	_drag(tc, 7, b["horn"]["center"])
	check(not input.touch_horn, "dedo da seta nao vira buzina")
	_touch(tc, 7, b["horn"]["center"], false)
	check_eq(input.touch_steer, 0.0, "tudo solto")
	tc.free()


func test_progressive_throttle_from_finger_height() -> void:
	var s: Node = Engine.get_main_loop().root.get_node("Settings")
	var was: bool = s.throttle_progressive
	var input := LocalInput.new()
	var tc: TouchControls = _make(input)
	var r: Rect2 = tc.buttons()["throttle"]["rect"]
	s.throttle_progressive = true
	_touch(tc, 0, Vector2(r.get_center().x, r.end.y - 0.5), true)
	check_near(input.touch_throttle, 0.5, 0.02, "progressivo: base do pedal = 50%")
	_drag(tc, 0, Vector2(r.get_center().x, r.position.y + 0.5))
	check_near(input.touch_throttle, 1.0, 0.02, "progressivo: topo do pedal = 100%")
	check_near(input.poll().throttle, 1.0, 0.02, "chega ao comando")
	s.throttle_progressive = false
	_drag(tc, 0, Vector2(r.get_center().x, r.end.y - 0.5))
	check_eq(input.touch_throttle, 1.0, "desligado (padrao): 100% em qualquer altura")
	_touch(tc, 0, r.get_center(), false)
	s.throttle_progressive = was
	var fresh: Node = (load("res://scripts/autoload/settings.gd") as GDScript).new()
	check(not bool(fresh.throttle_progressive), "Acelerador progressivo desligado por padrao")
	check_eq(int(fresh.touch_overlay), InputDevice.Overlay.AUTO, "Controles na tela = Auto por padrao")
	fresh.free()
	tc.free()


func test_overlay_follows_last_device() -> void:
	var s: Node = Engine.get_main_loop().root.get_node("Settings")
	var mode_was: int = s.touch_overlay
	var last_was: int = InputDevice.last
	var input := LocalInput.new()
	var tc: TouchControls = _make(input)
	tc.force = -1
	s.touch_overlay = InputDevice.Overlay.AUTO
	InputDevice.force(InputDevice.Kind.KEYBOARD)
	tc._process(0.016)
	check(not tc.active and not tc.visible, "PC (teclado): nenhum botao na tela")
	_touch(tc, 0, tc.buttons()["throttle"]["center"], true)
	check_eq(input.touch_throttle, 0.0, "escondido nao recebe toque")
	InputDevice.note(_touch_ev(0, Vector2.ZERO, true, InputEvent.DEVICE_ID_EMULATION))
	tc._process(0.016)
	check(not tc.active, "clique do mouse (toque emulado) nao traz os botoes")
	check(InputDevice.note(_touch_ev(0, Vector2.ZERO, true)), "um dedo de verdade muda o dispositivo")
	tc._process(0.016)
	check(tc.active and tc.visible, "tocou na tela: os botoes aparecem")
	_touch(tc, 0, tc.buttons()["throttle"]["center"], true)
	check_eq(input.touch_throttle, 1.0, "e funcionam")
	var jb := InputEventJoypadButton.new()
	jb.pressed = true
	InputDevice.note(jb)
	tc._process(0.016)
	check(not tc.active, "apertou o controle: os botoes somem")
	check_eq(input.touch_throttle, 0.0, "e nada fica apertado")
	s.touch_overlay = InputDevice.Overlay.ALWAYS
	tc._process(0.016)
	check(tc.active, "Sempre: aparece mesmo com controle")
	s.touch_overlay = InputDevice.Overlay.NEVER
	InputDevice.force(InputDevice.Kind.TOUCH)
	tc._process(0.016)
	check(not tc.active, "Nunca: some mesmo com toque")
	s.touch_overlay = mode_was
	InputDevice.force(last_was)
	tc.free()


func test_camera_hold_and_pause_tap() -> void:
	var input := LocalInput.new()
	var tc: TouchControls = _make(input)
	var b: Dictionary = tc.buttons()
	var taps: Array[String] = []
	var holds: Array[String] = []
	tc.tapped.connect(func(id: String) -> void: taps.append(id))
	tc.held.connect(func(id: String) -> void: holds.append(id))
	_touch(tc, 0, b["camera"]["center"], true)
	tc._process(TouchControls.HOLD_S + 0.05)
	_touch(tc, 0, b["camera"]["center"], false)
	check_eq(holds, ["camera"] as Array[String], "segurar a camera = visao de dentro")
	check(taps.is_empty(), "segurar nao troca de camera")
	_touch(tc, 1, b["pause"]["center"], true)
	check(taps.is_empty(), "a pausa so vale ao soltar")
	_touch(tc, 1, b["pause"]["center"], false)
	check_eq(taps, ["pause"] as Array[String], "toque na pausa")
	_touch(tc, 2, b["pause"]["center"], true)
	_touch(tc, 2, b["pause"]["center"] + Vector2(90, 60), false)
	check_eq(taps.size(), 1, "soltar longe do botao cancela a pausa")
	tc.free()


func test_tilt_direction() -> void:
	check_eq(LocalInput.tilt_dir(0.2, 0), 0, "inclinacao pequena: nada")
	check_eq(LocalInput.tilt_dir(0.6, 0), 1, "inclinou para a direita")
	check_eq(LocalInput.tilt_dir(0.4, 1), 1, "segura ate voltar (histerese)")
	check_eq(LocalInput.tilt_dir(0.2, 1), 0, "voltou ao centro: solta")
	check_eq(LocalInput.tilt_dir(-0.7, 0), -1, "inclinou para a esquerda")
	check_eq(LocalInput.tilt_dir(-0.7, 1), -1, "troca de lado direto")
