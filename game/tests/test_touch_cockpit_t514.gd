extends TestCase
## T-514: camera de dentro da cabine (1a pessoa) tambem no celular. Botao do volante nos controles na tela, logo acima
## do botao da CAMERA (some com Opcoes > Controles > "Botao da visao de dentro"); um toque liga/desliga, aceso em ouro
## enquanto estiver dentro; segurar a CAMERA continua valendo. So visual local (nada na sim nem na rede).

const IN_TREE := true


func _touch_ev(idx: int, pos: Vector2, pressed: bool) -> InputEventScreenTouch:
	var e := InputEventScreenTouch.new()
	e.index = idx
	e.position = pos
	e.pressed = pressed
	return e


func _make() -> TouchControls:
	var tc := TouchControls.new()
	tc.target = LocalInput.new()
	tc.force = InputDevice.Overlay.ALWAYS
	Engine.get_main_loop().root.add_child(tc)
	return tc


func test_wheel_button_sits_right_above_camera() -> void:
	for hud in [Vector2(480, 270), Vector2(600, 270), Vector2(480, 360)]:
		for s in [0.7, 1.0, 1.3]:
			for lefty in [false, true]:
				var b: Dictionary = TouchLayout.build(hud, s, Rect2(), lefty)
				var tag: String = "%s x%.1f %s" % [hud, s, "canhoto" if lefty else "destro"]
				check(b.has("cockpit"), "%s: botao do volante existe" % tag)
				var cam: Vector2 = b["camera"]["center"]
				var ck: Vector2 = b["cockpit"]["center"]
				check_near(ck.x, cam.x, 0.01, "%s: mesma coluna da camera" % tag)
				check(ck.y < cam.y, "%s: acima da camera" % tag)
				check((ck.x > hud.x * 0.5) != lefty, "%s: do lado dos pedais" % tag)
	var b1: Dictionary = TouchLayout.build(Vector2(600, 270), 1.0)
	var dp: float = float(b1["cockpit"]["radius"]) * 2.0 * 1.6
	check(dp >= 44.0 and dp <= 52.5, "volante entre 44 e 52 dp (veio %.1f)" % dp)
	var off: Dictionary = TouchLayout.build(Vector2(600, 270), 1.0, Rect2(), false, false)
	check(not off.has("cockpit"), "opcao desligada: sem o botao")
	for id in off:
		check_eq(off[id]["center"], b1[id]["center"], "o botao do volante nao mexe nos outros (%s)" % id)
	check("cockpit" in TouchLayout.TAPS, "o volante e um toque (nao segura)")


func test_hud_stays_clear_of_the_wheel_button() -> void:
	for hud in [Vector2(480, 270), Vector2(600, 270)]:
		for s in [0.7, 1.0, 1.3]:
			for lefty in [false, true]:
				for ins in [Rect2(), Rect2(22, 0, 0, 10)]:
					var l := HudLayout.new()
					l.size = hud
					l.touch = true
					l.want_scale = 1.25
					l.lefty = lefty
					l.inset_l = ins.position.x
					l.inset_b = ins.size.y
					l.buttons = TouchLayout.build(hud, s, ins, lefty)
					l.compute()
					var tag: String = "%s x%.1f %s %s" % [hud, s, "canhoto" if lefty else "destro", ins]
					var wheel: Dictionary = l.buttons["cockpit"]
					for r in l.cluster_rects() + [l.clocks_rect(), l.combo_rect()]:
						check(not TouchLayout.blocks(wheel, r), "%s: HUD fora do botao do volante (%s)" % [tag, r])


func test_tap_toggles_light_and_slide_cancels() -> void:
	var tc: TouchControls = _make()
	var b: Dictionary = tc.buttons()
	check(b.has("cockpit"), "controles na tela com o volante (padrao)")
	var taps: Array[String] = []
	var holds: Array[String] = []
	tc.tapped.connect(func(id: String) -> void: taps.append(id))
	tc.held.connect(func(id: String) -> void: holds.append(id))
	var c: Vector2 = b["cockpit"]["center"]
	tc._input(_touch_ev(0, b["throttle"]["center"], true))
	tc._input(_touch_ev(1, c, true))
	check(taps.is_empty(), "so vale ao soltar")
	tc._process(TouchControls.HOLD_S + 0.1)
	tc._input(_touch_ev(1, c, false))
	check_eq(taps, ["cockpit"] as Array[String], "toque no volante (mesmo com o acelerador apertado)")
	check(holds.is_empty(), "segurar o volante nao e o 'segurar CAMERA'")
	check_eq(tc.target.touch_throttle, 1.0, "o acelerador continua apertado")
	tc._input(_touch_ev(2, c, true))
	tc._input(_touch_ev(2, c + Vector2(-90, 60), false))
	check_eq(taps.size(), 1, "soltar longe do botao cancela")
	check(not tc.is_lit("cockpit"), "apagado no comeco")
	tc.set_lit("cockpit", true)
	check(tc.is_lit("cockpit"), "aceso enquanto estiver dentro")
	tc._input(_touch_ev(0, b["throttle"]["center"], false))
	tc.free()


func test_option_hides_the_button_and_is_saved() -> void:
	var s: Node = Engine.get_main_loop().root.get_node("Settings")
	var was: bool = s.touch_cockpit
	var fresh: Node = (load("res://scripts/autoload/settings.gd") as GDScript).new()
	check(bool(fresh.touch_cockpit), "botao do volante ligado por padrao")
	fresh.free()
	s.touch_cockpit = true
	var key_on: String = TouchControls.layout_key()
	check(TouchControls.live_layout(Vector2(600, 270)).has("cockpit"), "ligado: aparece")
	s.touch_cockpit = false
	check(TouchControls.layout_key() != key_on, "trocar a opcao refaz o layout (HUD e controles)")
	check(not TouchControls.live_layout(Vector2(600, 270)).has("cockpit"), "desligado: some")
	s.save_settings("user://test_settings_t514.cfg")
	s.touch_cockpit = true
	s.load_settings("user://test_settings_t514.cfg")
	check(not s.touch_cockpit, "a escolha fica gravada")
	s.touch_cockpit = was
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_settings_t514.cfg"))


func test_race_scene_wheel_button() -> void:
	var saved: bool = Settings.cockpit_view
	Settings.cockpit_view = false
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.new_profile()
	gs.pending_route = null
	gs.pending_contract = {}
	var race: Node = (load("res://scenes/race/race3d.tscn") as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(race)
	var ck: CockpitGlue = race._cockpit
	check(ck != null and race._touch != null, "a corrida monta a cabine e os controles na tela")
	if ck == null or race._touch == null:
		race.free()
		Settings.cockpit_view = saved
		return
	ck._save = false
	race._camv._save = false
	race._countdown = 0.0
	race._autoplay = true
	if race._intro != null and race._intro.running():
		race._intro.skip()
		race._countdown = 0.0
	ck.wanted = false
	race._touch.set_lit("cockpit", false)
	for i in 5:
		race._process(1.0 / 60.0)
	check(not ck.used, "comeca por fora")
	race._on_touch_tap("cockpit")
	check(ck.wanted, "tocar no volante liga a visao de dentro")
	check(race._touch.is_lit("cockpit"), "o volante acende")
	for i in 20:
		race._process(1.0 / 60.0)
	check(ck.used, "dentro: a camera e a da cabine")
	race._on_touch_tap("cockpit")
	check(not ck.wanted and not race._touch.is_lit("cockpit"), "outro toque volta para fora e apaga")
	race._on_touch_hold("camera")
	check(ck.wanted and race._touch.is_lit("cockpit"), "segurar a CAMERA continua valendo (e acende o volante)")
	ck.toggle()                                       # F no teclado: o botao da tela acompanha
	check(not race._touch.is_lit("cockpit"), "a tecla F tambem apaga o volante da tela")
	race.free()
	Settings.cockpit_view = saved
