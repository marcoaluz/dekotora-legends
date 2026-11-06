class_name MetalSwitch
extends Button
## T-328 kit: an ON/OFF option as a cabin toggle switch: a small steel plate with an engraved LIGA/DESL, a chrome lever
## (up = on, down = off, it moves when toggled) and a LED beside it (green on). A toggle Button underneath (keyboard,
## controller and touch work as usual; `toggled` is the signal); the option text is the Button's own text.

const SW := Vector2(58, 30)

var _lever: float = 0.0                       # 0 = down (off) .. 1 = up (on), animated


static func make(txt: String, on: bool = false) -> MetalSwitch:
	var s := MetalSwitch.new()
	s.text = txt
	s.set_pressed_no_signal(on)
	s._lever = 1.0 if on else 0.0
	return s


func _init() -> void:
	toggle_mode = true
	focus_mode = Control.FOCUS_ALL
	custom_minimum_size = Vector2(SW.x + 120.0, SW.y + 8.0)
	alignment = HORIZONTAL_ALIGNMENT_LEFT
	add_theme_font_override("font", KitPalette.text(true))
	add_theme_font_size_override("font_size", 15)
	for c in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		add_theme_color_override(c, KitPalette.TEXT)
	for st in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var e := StyleBoxEmpty.new()
		e.content_margin_left = SW.x + 12.0
		add_theme_stylebox_override(st, e)
	var ring := StyleBoxFlat.new()
	ring.draw_center = false
	ring.border_color = KitPalette.GOLD
	ring.set_border_width_all(2)
	ring.set_corner_radius_all(4)
	add_theme_stylebox_override("focus", ring)
	toggled.connect(func(_on: bool) -> void: set_process(true))


func _process(delta: float) -> void:
	var want: float = 1.0 if button_pressed else 0.0
	var spd: float = 1000.0 if KitPalette.reduced_fx() else 9.0
	_lever = move_toward(_lever, want, delta * spd)
	queue_redraw()
	if is_equal_approx(_lever, want):
		set_process(false)


func lever() -> float:
	return _lever


func _draw() -> void:
	var r := Rect2(Vector2(0, (size.y - SW.y) * 0.5), SW)
	var ci: RID = get_canvas_item()
	var st: KitStyle = KitStyle.make(KitStyle.Kind.TAG, KitPalette.STEEL_DARK.lightened(0.15))
	st.draw(ci, Rect2(r.position, Vector2(46.0, SW.y)))
	var f: Font = KitPalette.display()
	var on_txt: String = Tr.t("kit.on")
	var off_txt: String = Tr.t("kit.off")
	draw_string(f, r.position + Vector2(11, 11), on_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0, 0, 0, 0.7))
	draw_string(f, r.position + Vector2(11, 27), off_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0, 0, 0, 0.7))
	var pivot := Vector2(r.position.x + 34.0, r.get_center().y)
	draw_circle(pivot, 6.0, KitPalette.NIGHT, true, -1.0, true)
	var tip: Vector2 = pivot + Vector2(0, lerpf(11.0, -11.0, _lever))
	draw_line(pivot, tip, KitPalette.STEEL.darkened(0.2), 4.0, true)
	draw_line(pivot + Vector2(-0.8, 0), tip + Vector2(-0.8, 0), KitPalette.CHROME, 1.4, true)
	draw_circle(tip, 3.4, KitPalette.CHROME, true, -1.0, true)
	draw_circle(tip - Vector2(1, 1), 1.2, Color.WHITE, true, -1.0, true)
	var led_c := Vector2(r.position.x + 53.0, r.get_center().y)
	var col: Color = KitPalette.LED_GREEN if _lever > 0.5 else Color(0.18, 0.2, 0.22)
	if _lever > 0.5:
		draw_circle(led_c, 6.0, Color(col, 0.18), true, -1.0, true)
	draw_circle(led_c, 3.2, col, true, -1.0, true)
	draw_circle(led_c - Vector2(1, 1), 1.0, Color(1, 1, 1, 0.6), true, -1.0, true)
