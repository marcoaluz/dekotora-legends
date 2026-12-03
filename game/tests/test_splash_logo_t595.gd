extends TestCase
## T-595: company logo. The asset (exists, loads, small, transparent around the logo), the opening order (boot splash
## with the game name -> logo screen -> loading screen -> title / age and terms / welcome), the logo screen (once per
## opening, never headless or in captures, ~2 s, a long frame does not jump it, a tap / click / key skips it and is not
## passed to the title under it) and the small logo on the loading screen, the title, the age/terms and welcome screens
## and on top of Créditos e licenças. Run: -- --only=splash_logo_t595

const IN_TREE := true
const DIR := "user://test_splash_t595/"


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func _holder(view: Vector2) -> Control:
	var h := Control.new()
	h.size = view
	_root().add_child(h)
	return h


func test_asset_exists_loads_and_is_small() -> void:
	check(FileAccess.file_exists(BrandLogo.PATH), "gdm_logo.png in assets/ui/brand")
	var bytes: int = FileAccess.get_file_as_bytes(BrandLogo.PATH).size()
	check(bytes > 10000 and bytes < 1000000, "PNG under 1 MB (%d bytes)" % bytes)
	var tex: Texture2D = BrandLogo.texture()
	check(tex != null, "the texture loads")
	if tex == null:
		return
	check(tex.get_width() >= 400 and tex.get_width() > tex.get_height(), "wide logo, sharp enough for the splash")
	check_near(BrandLogo.aspect(), float(tex.get_width()) / float(tex.get_height()), 0.001, "aspect from the picture")
	var img: Image = tex.get_image()
	if img.is_compressed():
		img.decompress()
	check(img.get_pixel(0, 0).a < 0.05 and img.get_pixel(img.get_width() - 1, img.get_height() - 1).a < 0.05,
			"corners transparent (no black box on the blue screens)")
	var lit: int = 0
	for x in range(0, img.get_width(), 4):
		if img.get_pixel(x, img.get_height() / 2).a > 0.9:
			lit += 1
	check(lit > 10, "the logo itself is opaque (middle row: %d solid samples)" % lit)


func test_shows_once_per_opening_never_in_tests_or_captures() -> void:
	var none := PackedStringArray()
	check(CompanySplash.should_show(none, false, false), "app just opened: the logo shows")
	check(not CompanySplash.should_show(none, false, true), "never twice in the same opening")
	check(not CompanySplash.should_show(none, true, false), "never headless (tests, server)")
	for a in ["--shot=x.png", "--screen=options", "--no-logo", "--goto=res://x.tscn", "--loading-shot=x.png",
			"--onboarding", "--legal=age", "--server", "--creator"]:
		check(not CompanySplash.should_show(PackedStringArray([a]), false, false), "skipped by " + a)
	check(CompanySplash.should_show(PackedStringArray(["--logo"]), true, true), "--logo forces it (captures)")
	check(not CompanySplash.wanted(none), "this run is headless: main.gd opens no logo")
	CompanySplash.reset_session()
	var s: CompanySplash = CompanySplash.open(Engine.get_main_loop() as SceneTree)
	check(not CompanySplash.should_show(none, false, CompanySplash._shown), "opening it marks this app opening")
	s.free()
	CompanySplash.reset_session()


func test_opening_order() -> void:
	check_eq(String(ProjectSettings.get_setting("application/boot_splash/image", "")), "res://assets/ui/splash.png",
			"1st: the boot splash of the engine is the game name")
	var main_src: String = FileAccess.get_file_as_string("res://scripts/main.gd")
	var at_logo: int = main_src.find("CompanySplash.open(tree)")
	var at_load: int = main_src.find("SceneFader.go(tree, target)")
	check(at_logo > 0 and at_load > at_logo, "2nd: main.gd opens the logo, then starts loading the menu under it")
	var ls: LoadingScreen = (load(SceneFader.SCREEN_SCENE) as PackedScene).instantiate() as LoadingScreen
	check(CompanySplash.LAYER > ls.layer and ls.layer > 100, "3rd: the loading screen (fader 100, screen 101) is under the logo")
	ls.free()
	check(CompanySplash.LAYER > LegalFlow.LAYER, "and over the age/terms and the title layers")
	var s: CompanySplash = CompanySplash.new()
	check_near(s.total_s(), 2.1, 0.25, "about 2 s when nobody skips it")
	s.free()


func test_animation_in_hold_out_and_long_frames() -> void:
	CompanySplash.reset_session()
	var s: CompanySplash = CompanySplash.open(Engine.get_main_loop() as SceneTree)
	s.set_process(false)                                 # the test drives the time
	var got: Array = []
	s.finished.connect(func(sk: bool) -> void: got.append(sk))
	check_eq(s.phase, CompanySplash.Phase.IN, "starts fading in")
	check(s.logo.modulate.a < 0.05, "the logo comes from nothing")
	var r: Rect2 = Rect2(s.logo.position, s.logo.size)
	var view: Vector2 = s.get_viewport().get_visible_rect().size
	check(r.position.x >= 0.0 and r.end.x <= view.x and r.position.y >= 0.0 and r.end.y <= view.y, "logo inside the screen")
	s.advance(5.0)                                       # one long frame (the menu built under it)
	check_eq(s.phase, CompanySplash.Phase.IN, "a long frame moves it only MAX_STEP_S (no jump)")
	var phases: Array[int] = [s.phase]
	var t: float = 0.0
	while is_instance_valid(s) and s.phase != CompanySplash.Phase.DONE and t < 5.0:
		s.advance(1.0 / 60.0)
		t += 1.0 / 60.0
		if is_instance_valid(s) and phases[-1] != s.phase:
			phases.append(s.phase)
	check_eq(phases, [CompanySplash.Phase.IN, CompanySplash.Phase.HOLD, CompanySplash.Phase.OUT, CompanySplash.Phase.DONE],
			"fade in, hold, fade out, done")
	check(t > 1.8 and t < 2.4, "about 2 s on screen (%.2f s)" % t)
	check_eq(got, [false], "finished once, not skipped")
	CompanySplash.reset_session()


func test_tap_click_or_key_skips_and_is_swallowed() -> void:
	var presses: Array[InputEvent] = []
	var k := InputEventKey.new()
	k.keycode = KEY_ENTER
	k.pressed = true
	presses.append(k)
	var m := InputEventMouseButton.new()
	m.button_index = MOUSE_BUTTON_LEFT
	m.pressed = true
	m.position = Vector2(480, 270)
	presses.append(m)
	var tch := InputEventScreenTouch.new()
	tch.pressed = true
	tch.position = Vector2(480, 270)
	presses.append(tch)
	var j := InputEventJoypadButton.new()
	j.button_index = JOY_BUTTON_A
	j.pressed = true
	presses.append(j)
	for ev: InputEvent in presses:
		CompanySplash.reset_session()
		var s: CompanySplash = CompanySplash.open(Engine.get_main_loop() as SceneTree)
		s.set_process(false)
		s.advance(0.3)
		var under: Array[int] = [0]
		var catcher := _Catcher.new()
		catcher.hits = under
		_root().add_child(catcher)
		_root().push_input(ev)
		check_eq(s.phase, CompanySplash.Phase.OUT, ev.get_class() + ": skips the logo")
		check(s.skipped, ev.get_class() + ": marked as skipped")
		check_eq(under[0], 0, ev.get_class() + ": the press does not reach the screen under it (ENTRAR)")
		var t: float = 0.0
		while is_instance_valid(s) and s.phase != CompanySplash.Phase.DONE and t < 1.0:
			s.advance(1.0 / 60.0)
			t += 1.0 / 60.0
		check(t <= CompanySplash.SKIP_FADE_S + 0.05, ev.get_class() + ": gone quickly (%.2f s)" % t)
		catcher.free()
	CompanySplash.reset_session()


func test_small_logo_on_loading_title_and_credits() -> void:
	var ls: LoadingScreen = (load(SceneFader.SCREEN_SCENE) as PackedScene).instantiate() as LoadingScreen
	_root().add_child(ls)
	ls.setup({"kind": LoadPlan.Kind.MENU}, 3)
	var lb: TextureRect = ls.find_child("BrandLogo", true, false) as TextureRect
	check(lb != null and lb.texture != null and lb.visible, "loading screen: logo under the game name")
	if lb != null:
		check_near(lb.custom_minimum_size.y, LoadingScreen.BRAND_LOGO_H, 0.5, "loading screen: small logo")
	ls.free()
	for view: Vector2 in [Vector2(960, 540), Vector2(1200, 540), Vector2(923, 415)]:
		var h: Control = _holder(view)
		var t: TitleScreen = TitleScreen.make()
		h.add_child(t)
		t._layout()
		var tag: String = "title %dx%d" % [int(view.x), int(view.y)]
		check(t.brand != null and t.brand.visible and t.brand.texture != null, tag + ": logo shown")
		check(t.brand.get_parent() == t._left, tag + ": in the bottom-left column (above account and version)")
		var col: Rect2 = Rect2(t._left.position, t._left.size)
		check(col.position.y >= 0.0 and col.end.y <= view.y - TitleScreen.MARGIN + 0.5, tag + ": column inside the screen")
		check(col.end.x < t.enter_button.position.x, tag + ": does not touch ENTRAR")
		h.free()
	TitleScreen.reset_session()
	var list := VBoxContainer.new()
	_root().add_child(list)
	CreditsView.show_page(list, CreditsView.data(), "credits")
	var logo: Node = list.find_child("StudioLogo", true, false)
	var line: Label = list.find_child("StudioLine", true, false) as Label
	check(logo != null and list.get_child(0) == logo, "credits: the logo comes first")
	check(line != null and line.text == Tr.t("credits.studio") and line.text.contains("GDM"), "credits: the studio name")
	CreditsView.show_page(list, CreditsView.data(), "notices")
	check(list.find_child("StudioLogo", true, false) == null or list.find_child("StudioLogo", true, false).is_queued_for_deletion(),
			"licences page: no logo (it is the third-party texts)")
	list.free()


func test_corner_logo_on_age_terms_and_welcome() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	LegalLinks.testing = true
	LegalGate.use_for_tests(DIR + "legal.json", true)
	for view: Vector2 in [Vector2(960, 540), Vector2(923, 415)]:
		var h: Control = _holder(view)
		var f: LegalFlow = LegalFlow.make("lights", true)
		h.add_child(f)
		f.resized.emit()
		var tag: String = "age/terms %dx%d" % [int(view.x), int(view.y)]
		check(f.brand != null and f.brand.visible, tag + ": logo at the bottom left beside the plate")
		var b: Rect2 = Rect2(f.brand.position, f.brand.size)
		check(b.position.x >= BrandLogo.MARGIN - 0.5 and b.end.y <= view.y - BrandLogo.MARGIN + 0.5, tag + ": inside the border")
		f.show_step("guardian")                          # 860-unit plate: the logo would be under it
		f._fit()
		check(not f.brand.visible, tag + ": hidden when a wide plate covers the corner")
		h.queue_free()                                   # (its deferred focus calls run first)
	LegalGate.reset_tests()
	LegalLinks.testing = false
	var hw: Control = _holder(Vector2(923, 415))
	var w: WelcomeScreen = WelcomeScreen.make(false)
	hw.add_child(w)
	w.resized.emit()
	check(w.brand != null and w.brand.visible and w.brand.texture != null, "welcome (login): logo at the bottom left")
	check_near(w.brand.position.y + w.brand.size.y, 415.0 - BrandLogo.MARGIN, 1.0, "welcome: on the bottom margin")
	hw.free()


## Counts presses that reach the GUI / unhandled input (they must not, while the logo shows).
class _Catcher extends Control:
	var hits: Array[int]

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _gui_input(_e: InputEvent) -> void:
		hits[0] += 1

	func _unhandled_input(_e: InputEvent) -> void:
		hits[0] += 1
