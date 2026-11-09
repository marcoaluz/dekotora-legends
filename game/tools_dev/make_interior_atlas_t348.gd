extends SceneTree
## T-348: draws the label atlas of the cab interior (radio, switch icons, papers, phone map, amulet, stickers...):
##   godot --path game -s res://tools_dev/make_interior_atlas_t348.gd      (needs a window, not --headless)
## Output res://assets/textures/interior/interior_atlas_t348.png (512x512, cells in interior_atlas_t348.json, which
## the Blender kit also reads). Japanese only on things INSIDE the world (amulet, freight slip, stickers), never UI.
## Deterministic (no random numbers without a fixed seed). Drawn 2x with 4x MSAA and reduced.

const DIR := "res://assets/textures/interior"
const SS: int = 2

var cells: Dictionary = {}
var jp: Font
var lat: Font
var mono: Font


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DIR + "/interior_atlas_t348.json"))
	cells = d["cells"]
	jp = load("res://assets/fonts/NotoSansJP.ttf")
	lat = load("res://assets/fonts/BarlowSemiCondensed-Bold.ttf")
	mono = load("res://assets/fonts/ShareTechMono-Regular.ttf")
	var vp := SubViewport.new()
	vp.size = Vector2i(512, 512) * SS
	vp.disable_3d = true
	vp.transparent_bg = false
	vp.msaa_2d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	var c := Control.new()
	c.size = Vector2(1024, 1024)
	c.draw.connect(_paint.bind(c))
	vp.add_child(c)
	get_root().add_child(vp)
	for i in 4:
		await process_frame
	var img: Image = vp.get_texture().get_image()
	img.convert(Image.FORMAT_RGBA8)
	img.resize(512, 512, Image.INTERPOLATE_LANCZOS)
	img.convert(Image.FORMAT_RGB8)
	var path: String = ProjectSettings.globalize_path(DIR + "/interior_atlas_t348.png")
	print("ATLAS_T348 ", path, " erro=", img.save_png(path))
	quit()


func _r(name: String) -> Rect2:
	var a: Array = cells[name]
	return Rect2(a[0], a[1], a[2], a[3])


func _text(ci: CanvasItem, f: Font, p: Vector2, s: String, px: int, col: Color, center: bool = true) -> void:
	var w: float = f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var x: float = p.x - w * 0.5 if center else p.x
	ci.draw_string(f, Vector2(x, p.y + px * 0.35), s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, col)


func _vtext(ci: CanvasItem, f: Font, p: Vector2, s: String, px: int, col: Color) -> void:
	for i in s.length():
		_text(ci, f, p + Vector2(0, i * px * 1.05), s.substr(i, 1), px, col)


func _paint(ci: Control) -> void:
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2(SS, SS))
	ci.draw_rect(Rect2(0, 0, 512, 512), Color("#2a2b2e"))
	_radio(ci, _r("radio"))
	_cb(ci, _r("cb"))
	_lcd(ci, _r("lcd"))
	_knob(ci, _r("knob_fan"), 0)
	_knob(ci, _r("knob_temp"), 1)
	_knob(ci, _r("knob_air"), 2)
	for i in 6:
		_rocker(ci, _r("sw_%d" % i), i)
	_hazard(ci, _r("hazard"))
	_speaker(ci, _r("speaker"))
	_omamori(ci, _r("omamori"))
	_paper(ci, _r("paper"))
	_phone(ci, _r("phone"))
	_inspect(ci, _r("inspect"))
	_safe(ci, _r("sticker_safe"))
	_can(ci, _r("can"))
	_tissue(ci, _r("tissue"))
	_card(ci, _r("card"))
	_shift(ci, _r("shift"))
	_visor_label(ci, _r("visor_label"))
	_grille(ci, _r("grille"))
	_company(ci, _r("company"))
	_doorsw(ci, _r("doorsw"))
	_screen(ci, _r("screen"))
	_wheel_btn(ci, _r("wheel_btn_l"), true)
	_wheel_btn(ci, _r("wheel_btn_r"), false)
	for k in {"plain_dark": "#141416", "c_white": "#f2f0ea", "c_board": "#8a6a43", "c_red": "#b3202c",
			"c_black": "#111113", "c_gold": "#d4a94a", "c_grey": "#b9bcc0"}:
		ci.draw_rect(_r(k), Color({"plain_dark": "#141416", "c_white": "#f2f0ea", "c_board": "#8a6a43",
				"c_red": "#b3202c", "c_black": "#111113", "c_gold": "#d4a94a", "c_grey": "#b9bcc0"}[k]))


func _radio(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, Color("#151517"))
	ci.draw_rect(r.grow(-2), Color("#1d1e21"))
	var lcd := Rect2(r.position + Vector2(62, 8), Vector2(132, 30))
	ci.draw_rect(lcd, Color("#2b1a08"))
	_text(ci, mono, lcd.position + Vector2(8, 15), "FM1", 13, Color("#ffb347"), false)
	_text(ci, mono, lcd.position + Vector2(48, 15), "82.5", 22, Color("#ffc46b"), false)
	_text(ci, mono, lcd.position + Vector2(110, 9), "ST", 9, Color("#ffb347"), false)
	for i in 6:
		var b := Rect2(r.position + Vector2(62 + i * 22.5, 44), Vector2(19, 13))
		ci.draw_rect(b, Color("#3a3c40"))
		_text(ci, lat, b.get_center() + Vector2(0, -1), str(i + 1), 10, Color("#d8d8d8"))
	for s in [Vector2(30, 32), Vector2(226, 32)]:
		ci.draw_circle(r.position + s, 20, Color("#2c2d31"))
		ci.draw_circle(r.position + s, 16, Color("#37393e"))
	_text(ci, lat, r.position + Vector2(30, 58), "VOL", 8, Color("#9a9a9a"))
	_text(ci, lat, r.position + Vector2(226, 58), "TUNE", 8, Color("#9a9a9a"))


func _cb(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, Color("#232528"))
	var lcd := Rect2(r.position + Vector2(44, 8), Vector2(46, 28))
	ci.draw_rect(lcd, Color("#2b1a08"))
	_text(ci, mono, lcd.get_center() + Vector2(0, -1), "19", 24, Color("#ffb347"))
	for i in 5:
		ci.draw_line(r.position + Vector2(8, 10 + i * 7), r.position + Vector2(36, 10 + i * 7), Color("#111"), 2.0)
	_text(ci, lat, r.position + Vector2(110, 14), "CB", 12, Color("#e0e0e0"))
	_text(ci, lat, r.position + Vector2(110, 30), "40CH", 9, Color("#a0a0a0"))
	ci.draw_circle(r.position + Vector2(66, 42), 2.0, Color("#ff3b30"))


func _lcd(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, Color("#1a1b1d"))
	var l := Rect2(r.position + Vector2(8, 6), Vector2(r.size.x - 16, 26))
	ci.draw_rect(l, Color("#7fa66a"))
	_text(ci, mono, l.get_center(), "12:45  80km/h", 13, Color("#1c2a17"))
	_text(ci, lat, r.position + Vector2(r.size.x * 0.5, 40), "DIGITAL TACHO", 8, Color("#9a9a9a"))


func _knob(ci: CanvasItem, r: Rect2, kind: int) -> void:
	var c: Vector2 = r.get_center()
	ci.draw_rect(r, Color("#1b1c1f"))
	ci.draw_circle(c, 30, Color("#26272b"))
	for i in 9:
		var a: float = deg_to_rad(-135.0 + i * 33.75)
		ci.draw_line(c + Vector2(sin(a), -cos(a)) * 25, c + Vector2(sin(a), -cos(a)) * 29, Color("#cfcfcf"), 1.5)
	ci.draw_line(c + Vector2(0, -9), c + Vector2(0, -22), Color("#ffffff"), 3.0)
	match kind:
		0:
			for i in 4:
				var a: float = TAU * i / 4.0 + 0.4
				ci.draw_circle(c + Vector2(cos(a), sin(a)) * 5, 4.2, Color("#e8e8e8"))
			ci.draw_circle(c, 2.0, Color("#26272b"))
		1:
			ci.draw_arc(c, 13, deg_to_rad(150), deg_to_rad(270), 12, Color("#3d8bff"), 3.0)
			ci.draw_arc(c, 13, deg_to_rad(270), deg_to_rad(390), 12, Color("#ff4a3a"), 3.0)
		2:
			ci.draw_circle(c + Vector2(-2, -6), 3, Color("#e8e8e8"))
			ci.draw_line(c + Vector2(-2, -3), c + Vector2(-2, 6), Color("#e8e8e8"), 2.5)
			ci.draw_line(c + Vector2(4, 0), c + Vector2(10, 0), Color("#e8e8e8"), 2.0)
			ci.draw_line(c + Vector2(4, 6), c + Vector2(10, 8), Color("#e8e8e8"), 2.0)


func _rocker(ci: CanvasItem, r: Rect2, i: int) -> void:
	ci.draw_rect(r, Color("#17181a"))
	ci.draw_rect(r.grow(-2), Color("#232427"))
	ci.draw_rect(Rect2(r.position + Vector2(r.size.x * 0.5 - 4, 5), Vector2(8, 3)), Color("#ffb020") if i % 2 == 0 else Color("#3a8f3a"))
	var c: Vector2 = r.get_center() + Vector2(0, 5)
	var w := Color("#e6e6e6")
	match i:
		0:
			ci.draw_arc(c + Vector2(-2, 0), 6, deg_to_rad(90), deg_to_rad(270), 10, w, 2.0)
			for k in 3:
				ci.draw_line(c + Vector2(2, -4 + k * 4), c + Vector2(8, -4 + k * 4), w, 1.5)
		1:
			ci.draw_arc(c + Vector2(-2, 0), 6, deg_to_rad(90), deg_to_rad(270), 10, w, 2.0)
			for k in 3:
				ci.draw_line(c + Vector2(2, -4 + k * 4), c + Vector2(8, -2 + k * 4), w, 1.5)
			ci.draw_line(c + Vector2(4, -7), c + Vector2(4, 7), w, 1.0)
		2:
			ci.draw_rect(Rect2(c + Vector2(-5, -3), Vector2(10, 8)), w)
			ci.draw_line(c + Vector2(-8, -7), c + Vector2(-5, -4), w, 1.5)
			ci.draw_line(c + Vector2(8, -7), c + Vector2(5, -4), w, 1.5)
		3:
			ci.draw_rect(Rect2(c + Vector2(-6, -5), Vector2(12, 8)), w, false, 1.5)
			ci.draw_line(c + Vector2(0, 3), c + Vector2(0, 8), w, 2.0)
		4:
			ci.draw_circle(c, 6, w)
			ci.draw_circle(c, 3, Color("#232427"))
		5:
			_text(ci, lat, c, "DIFF", 8, w)


func _hazard(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, Color("#8f1018"))
	var c: Vector2 = r.get_center()
	var tri := PackedVector2Array([c + Vector2(0, -20), c + Vector2(20, 14), c + Vector2(-20, 14)])
	ci.draw_polyline(tri + PackedVector2Array([tri[0]]), Color.WHITE, 4.0)
	var tri2 := PackedVector2Array([c + Vector2(0, -8), c + Vector2(9, 7), c + Vector2(-9, 7)])
	ci.draw_polyline(tri2 + PackedVector2Array([tri2[0]]), Color.WHITE, 2.5)


func _speaker(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, Color("#2c2d30"))
	for y in range(0, 64, 5):
		for x in range(0, 64, 5):
			var p: Vector2 = r.position + Vector2(x + (2.5 if (y / 5) % 2 == 1 else 0.0) + 2, y + 2)
			ci.draw_circle(p, 1.4, Color("#0d0d0e"))


func _omamori(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, Color("#b3202c"))
	for y in range(0, int(r.size.y), 8):
		for x in range(0, int(r.size.x), 8):
			ci.draw_circle(r.position + Vector2(x + 4 + ((y / 8) % 2) * 4, y + 4), 1.3, Color("#d9a441"))
	var band := Rect2(r.position + Vector2(18, 10), Vector2(28, 76))
	ci.draw_rect(band, Color("#9c1622"))
	ci.draw_rect(band, Color("#e3b65a"), false, 1.5)
	_vtext(ci, jp, band.position + Vector2(14, 10), "交通安全", 15, Color("#f2cf7a"))


func _paper(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, Color("#f1efe8"))
	_text(ci, jp, r.position + Vector2(r.size.x * 0.5, 14), "運送伝票", 14, Color("#203a6e"))
	for i in 9:
		var y: float = r.position.y + 32 + i * 15
		ci.draw_line(Vector2(r.position.x + 8, y), Vector2(r.end.x - 8, y), Color("#9fb0c8"), 1.0)
		var len_: float = 28 + (i * 37 % 60)
		ci.draw_line(Vector2(r.position.x + 12, y - 5), Vector2(r.position.x + 12 + len_, y - 5), Color("#3b3b40"), 1.6)
	ci.draw_line(Vector2(r.position.x + 64, r.position.y + 26), Vector2(r.position.x + 64, r.end.y - 18), Color("#9fb0c8"), 1.0)
	ci.draw_arc(r.end - Vector2(26, 26), 13, 0.0, TAU, 24, Color("#d12a2a"), 2.2)
	_text(ci, jp, r.end - Vector2(26, 27), "済", 13, Color("#d12a2a"))


func _phone(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, Color("#0c0c0e"))
	var s := r.grow(-4)
	ci.draw_rect(s, Color("#1d2a36"))
	for k in 7:
		ci.draw_line(s.position + Vector2(0, 18 + k * 21), s.position + Vector2(s.size.x, 8 + k * 23), Color("#33475a"), 3.0)
	ci.draw_line(s.position + Vector2(18, s.size.y), s.position + Vector2(48, 0), Color("#4b6178"), 5.0)
	var route := PackedVector2Array([s.position + Vector2(36, s.size.y - 20), s.position + Vector2(38, 80),
			s.position + Vector2(52, 52), s.position + Vector2(60, 18)])
	ci.draw_polyline(route, Color("#3ad16a"), 4.0)
	var a: Vector2 = s.position + Vector2(36, s.size.y - 28)
	ci.draw_colored_polygon(PackedVector2Array([a + Vector2(0, -9), a + Vector2(7, 6), a + Vector2(-7, 6)]), Color("#ffffff"))
	ci.draw_rect(Rect2(s.position, Vector2(s.size.x, 22)), Color("#1f6f3c"))
	_text(ci, lat, s.position + Vector2(s.size.x * 0.5, 11), "1.2 km", 13, Color.WHITE)
	_text(ci, lat, s.position + Vector2(14, s.size.y - 8), "80", 12, Color.WHITE)


func _inspect(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, Color("#ffffff"))
	ci.draw_rect(r.grow(-3), Color("#2f6db3"))
	ci.draw_circle(r.get_center() + Vector2(0, 3), 22, Color("#ffffff"))
	_text(ci, lat, r.get_center() + Vector2(0, 2), "8", 34, Color("#2f6db3"))
	_text(ci, lat, r.position + Vector2(12, 10), "7", 10, Color("#ffffff"))


func _safe(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, Color("#ffffff"))
	ci.draw_rect(r.grow(-2), Color("#1d8a3a"), false, 2.0)
	var c: Vector2 = r.position + Vector2(28, 28)
	ci.draw_rect(Rect2(c - Vector2(6, 18), Vector2(12, 36)), Color("#1d8a3a"))
	ci.draw_rect(Rect2(c - Vector2(18, 6), Vector2(36, 12)), Color("#1d8a3a"))
	_text(ci, jp, r.position + Vector2(108, 27), "安全運転", 26, Color("#1d8a3a"))


func _can(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, Color("#4a2a16"))
	ci.draw_rect(Rect2(r.position + Vector2(0, 8), Vector2(r.size.x, 6)), Color("#d4a94a"))
	ci.draw_rect(Rect2(r.position + Vector2(0, r.size.y - 14), Vector2(r.size.x, 6)), Color("#d4a94a"))
	for k in 2:
		var x: float = r.position.x + 60 + k * 120
		_text(ci, lat, Vector2(x, r.position.y + 30), "ROAD BLACK", 15, Color("#f2e3c4"))
		_text(ci, jp, Vector2(x, r.position.y + 45), "微糖コーヒー", 10, Color("#d4a94a"))


func _tissue(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, Color("#d9d4ca"))
	for k in 6:
		ci.draw_circle(r.position + Vector2(12 + k * 21, 10 + (k % 2) * 28), 6, Color("#a7c4b5"))
	ci.draw_rect(Rect2(r.position + Vector2(28, 16), Vector2(72, 16)), Color("#3a3a3a"))


func _card(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, Color("#f4f4f0"))
	ci.draw_rect(Rect2(r.position, Vector2(r.size.x, 16)), Color("#2a4f9a"))
	_text(ci, jp, r.position + Vector2(r.size.x * 0.5, 8), "通行許可証", 11, Color.WHITE)
	for i in 3:
		ci.draw_line(r.position + Vector2(8, 28 + i * 11), r.position + Vector2(r.size.x - 8, 28 + i * 11), Color("#8a8f99"), 1.0)


func _shift(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, Color("#111113"))
	var c: Vector2 = r.get_center()
	var w := Color("#e8e8e8")
	ci.draw_line(c + Vector2(-16, 0), c + Vector2(16, 0), w, 2.0)
	for x in [-16, 0, 16]:
		ci.draw_line(c + Vector2(x, -14), c + Vector2(x, 14), w, 2.0)
	var labels := ["1", "2", "3", "4", "5", "6"]
	var i: int = 0
	for x in [-16, 0, 16]:
		_text(ci, lat, c + Vector2(x, -21), labels[i], 9, w)
		_text(ci, lat, c + Vector2(x, 21), labels[i + 1], 9, w)
		i += 2


func _visor_label(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, Color("#f2d43a"))
	ci.draw_rect(r.grow(-3), Color("#1a1a1a"), false, 2.0)
	var c: Vector2 = r.get_center() + Vector2(0, -8)
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -12), c + Vector2(12, 9), c + Vector2(-12, 9)]), Color("#1a1a1a"))
	_text(ci, lat, c + Vector2(0, 2), "!", 14, Color("#f2d43a"))
	for i in 3:
		ci.draw_line(r.position + Vector2(10, 42 + i * 6), r.position + Vector2(54, 42 + i * 6), Color("#1a1a1a"), 1.5)


func _grille(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, Color("#1d1e21"))
	for i in 8:
		ci.draw_rect(Rect2(r.position + Vector2(4, 4 + i * 7.5), Vector2(56, 3.5)), Color("#08080a"))


func _company(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, Color("#ffffff"))
	var c: Vector2 = r.position + Vector2(30, 32)
	ci.draw_circle(c, 24, Color("#c4161c"))
	ci.draw_circle(c, 19, Color("#ffffff"))
	_text(ci, jp, c, "八", 22, Color("#c4161c"))
	_text(ci, jp, r.position + Vector2(94, 24), "丸八運輸", 15, Color("#1a1a1a"))
	_text(ci, lat, r.position + Vector2(92, 46), "MARUHACHI", 10, Color("#c4161c"))


func _doorsw(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, Color("#1b1c1f"))
	for k in 2:
		var c: Vector2 = r.position + Vector2(16 + k * 32, 16)
		ci.draw_rect(Rect2(c - Vector2(10, 10), Vector2(20, 20)), Color("#2c2d31"))
		ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -7), c + Vector2(5, -1), c + Vector2(-5, -1)]), Color("#d0d0d0"))
		ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, 7), c + Vector2(-5, 1), c + Vector2(5, 1)]), Color("#d0d0d0"))


func _screen(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, Color("#08090b"))
	var s := r.grow(-4)
	ci.draw_rect(s, Color("#16202b"))
	ci.draw_rect(Rect2(s.position, Vector2(s.size.x, 14)), Color("#0e1520"))
	var tabs := ["RADIO", "NAV", "PHONE", "SET"]
	for i in tabs.size():
		_text(ci, lat, s.position + Vector2(18 + i * 37, 7), tabs[i], 8, Color("#9fb4c8") if i != 1 else Color("#ffffff"))
	var m := Rect2(s.position + Vector2(4, 18), Vector2(s.size.x - 60, s.size.y - 22))
	ci.draw_rect(m, Color("#22303d"))
	for k in 5:
		ci.draw_line(m.position + Vector2(0, 10 + k * 14), m.position + Vector2(m.size.x, 4 + k * 15), Color("#3a4c5e"), 2.0)
	ci.draw_polyline(PackedVector2Array([m.position + Vector2(20, m.size.y), m.position + Vector2(30, 40),
			m.position + Vector2(60, 26), m.position + Vector2(m.size.x - 6, 10)]), Color("#3ad16a"), 3.0)
	var a: Vector2 = m.position + Vector2(24, m.size.y - 10)
	ci.draw_colored_polygon(PackedVector2Array([a + Vector2(0, -7), a + Vector2(5, 5), a + Vector2(-5, 5)]), Color.WHITE)
	var side := Rect2(Vector2(m.end.x + 4, m.position.y), Vector2(s.end.x - m.end.x - 4, m.size.y))
	ci.draw_rect(side, Color("#111821"))
	_text(ci, lat, side.position + Vector2(side.size.x * 0.5, 10), "82.5", 11, Color("#ffc46b"))
	_text(ci, lat, side.position + Vector2(side.size.x * 0.5, 26), "FM", 8, Color("#9fb4c8"))
	_text(ci, lat, side.position + Vector2(side.size.x * 0.5, 50), "1.2km", 9, Color.WHITE)
	_text(ci, lat, side.position + Vector2(side.size.x * 0.5, 64), "12:45", 9, Color("#9fb4c8"))


func _wheel_btn(ci: CanvasItem, r: Rect2, left: bool) -> void:
	ci.draw_rect(r, Color("#202124"))
	var w := Color("#e2e2e2")
	for i in 4:
		var b := Rect2(r.position + Vector2(4 + (i % 2) * 29, 4 + (i / 2) * 29), Vector2(27, 27))
		ci.draw_rect(b, Color("#2e2f33"))
		ci.draw_rect(b, Color("#17181a"), false, 1.5)
		var c: Vector2 = b.get_center()
		if left:
			match i:
				0: _text(ci, lat, c, "RES", 8, w)
				1: _text(ci, lat, c, "SET", 8, w)
				2: ci.draw_arc(c, 6, deg_to_rad(200), deg_to_rad(340), 8, Color("#3ad16a"), 2.5)
				3: ci.draw_arc(c, 6, deg_to_rad(200), deg_to_rad(340), 8, Color("#ff4a3a"), 2.5)
		else:
			match i:
				0: _text(ci, lat, c, "VOL+", 7, w)
				1: ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-4, -5), c + Vector2(5, 0), c + Vector2(-4, 5)]), w)
				2: _text(ci, lat, c, "VOL-", 7, w)
				3: _text(ci, lat, c, "MODE", 7, w)
