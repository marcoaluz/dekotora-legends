extends Node
## T-300: draws the boot splash (game/assets/ui/splash.png) with the real logo: navy seigaiha background, a soft
## gold glow, CHROME DYNASTY / TRUCK DEKOTORA and the neon 爆走 seal. Needs a window (not --headless):
##   godot --path game res://scenes/tools/make_splash_t300.tscn -- [--out=res://assets/ui/splash.png] [--size=1920x1080]

var _vp: SubViewport
var _out: String = "res://assets/ui/splash.png"


func _ready() -> void:
	var w: int = 1920
	var h: int = 1080
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			_out = a.substr(6)
		elif a.begins_with("--size="):
			var p: PackedStringArray = a.substr(7).split("x")
			w = int(p[0])
			h = int(p[1])
	_vp = SubViewport.new()
	_vp.size = Vector2i(w, h)
	_vp.transparent_bg = false
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_vp)
	var k: float = float(h) / 540.0
	var bg: ColorRect = JpPattern.rect(JpPattern.Kind.SEIGAIHA, Color("#060914"), Color("#101a36"), Color("#f5cc5a"), 44.0 * k, 0.0)
	bg.size = Vector2(w, h)
	_vp.add_child(bg)
	var glow := TextureRect.new()
	var g := Gradient.new()
	g.set_color(0, Color(0.96, 0.62, 0.25, 0.22))
	g.set_color(1, Color(0.96, 0.62, 0.25, 0.0))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	glow.texture = gt
	glow.size = Vector2(w * 0.9, h * 0.9)
	glow.position = Vector2(w * 0.05, h * 0.05)
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.stretch_mode = TextureRect.STRETCH_SCALE
	_vp.add_child(glow)
	var logo := ChromeLogo.new(1.6 * k / 2.0 * 1.25)
	_vp.add_child(logo)
	logo.set_shine_offset(0.0)
	(logo.material as ShaderMaterial).set_shader_parameter("shine_still", 0.33)
	_place.call_deferred(logo, Vector2(w, h))
	_finish()


func _place(logo: ChromeLogo, sz: Vector2) -> void:
	logo.position = ((sz - logo.custom_minimum_size) * 0.5).round()


func _finish() -> void:
	for i in 12:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img: Image = _vp.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	var path: String = ProjectSettings.globalize_path(_out)
	img.save_png(path)
	print("SPLASH_T300: ", path, " ", img.get_size())
	get_tree().quit()
