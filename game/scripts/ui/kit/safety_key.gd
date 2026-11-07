class_name SafetyKey
extends Button
## T-335 kit: a key that must not be pressed by accident (NOVA CARREIRA): a wine-red panel key under a hinged cover of
## translucent red plastic with a yellow/black hazard tab, like the guarded switches of a truck cabin. Pressing it
## flips the cover up (the red lamp of the key lights) and then emits `opened`; the screen does the action on `opened`
## (the number of presses does not change: one press + the confirmation of the screen). `close_cover()` puts the cover
## back (the confirmation was cancelled). "Reduzir efeitos da interface" / no window: the cover just jumps open.
## Keyboard, controller and touch work as on any Button.

signal opened

const COVER_S: float = 0.18

var cover: float = 0.0                       # 0 = closed .. 1 = flipped up
var _tw: Tween


static func make(txt: String, h: float = 46.0) -> SafetyKey:
	var k := SafetyKey.new()
	k.text = txt
	k.custom_minimum_size = Vector2(0, h)
	return k


func _init() -> void:
	focus_mode = Control.FOCUS_ALL
	add_theme_font_override("font", KitPalette.display())
	add_theme_font_size_override("font_size", 17)
	add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	add_theme_constant_override("shadow_offset_y", 1)
	for c in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		add_theme_color_override(c, KitPalette.TEXT)
	_styles()
	var ring := StyleBoxFlat.new()                   # keyboard/controller focus: the thin cyan ring of the keys
	ring.draw_center = false
	ring.border_color = GarageKit.FOCUS
	ring.set_border_width_all(2)
	ring.set_corner_radius_all(4)
	ring.set_expand_margin_all(2)
	add_theme_stylebox_override("focus", ring)
	pressed.connect(_on_pressed)


func _styles() -> void:
	for st in [["normal", false, 0.0], ["hover", false, 0.6], ["pressed", true, 0.3], ["hover_pressed", true, 0.5], ["disabled", false, 0.0]]:
		var s: GarageKitStyle = GarageKitStyle.of(KitStyle.Kind.KEYCAP, KitPalette.WINE)
		s.pressed = bool(st[1])
		s.lit = float(st[2])
		s.led = KitPalette.LED_RED
		s.led_on = cover > 0.5
		var sink: float = KitStyle.KEY_DEPTH - 1.0 if s.pressed else 0.0
		add_theme_stylebox_override(String(st[0]), s.pad(22.0, 4.0 + sink, 26.0, 4.0 + KitStyle.KEY_DEPTH - sink))


func _on_pressed() -> void:
	var headless: bool = DisplayServer.get_name() == "headless"
	if not headless:                                  # (no sound left playing when the tests quit)
		AudioBus.play_ui("ui_select")
	if headless or KitPalette.reduced_fx() or not is_inside_tree():
		_set_cover(1.0)
		opened.emit()
		return
	if _tw != null and _tw.is_valid():
		_tw.kill()
	_tw = create_tween()
	_tw.tween_method(_set_cover, cover, 1.0, COVER_S).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tw.tween_callback(func() -> void: opened.emit())


## The confirmation was cancelled: the cover comes down again.
func close_cover() -> void:
	if _tw != null and _tw.is_valid():
		_tw.kill()
	if DisplayServer.get_name() == "headless" or KitPalette.reduced_fx() or not is_inside_tree():
		_set_cover(0.0)
		return
	_tw = create_tween()
	_tw.tween_method(_set_cover, cover, 0.0, COVER_S)


func _set_cover(v: float) -> void:
	var was_on: bool = cover > 0.5
	cover = clampf(v, -0.2, 1.2)
	if was_on != (cover > 0.5):
		_styles()                                     # the red lamp of the key
	queue_redraw()


## The cover over the key (drawn on top of the Button's own face and text): closed = a red plastic lid over the whole
## face, open = the lid stands up above the hinge (seen from the front: a short strip above the key).
func _draw() -> void:
	var r := Rect2(Vector2(2, 1), size - Vector2(4, KitStyle.KEY_DEPTH + 1.0))
	var hinge_y: float = r.position.y + 2.0
	var k: float = clampf(cover, 0.0, 1.0)
	var lid_h: float = lerpf(r.size.y + 2.0, -10.0, k)   # closed: down over the face; open: above the hinge
	var top: float = minf(hinge_y, hinge_y + lid_h)
	var lid := Rect2(Vector2(r.position.x - 3.0, top), Vector2(r.size.x + 6.0, absf(lid_h)))
	if lid.size.y > 1.0:
		draw_rect(lid, Color(KitPalette.STAMP, 0.30 if k < 0.5 else 0.6), true)
		draw_rect(lid, Color(KitPalette.STAMP.lightened(0.35), 0.9), false, 1.6)
		if lid.size.y > 12.0:                             # gloss of the plastic: a slanted light band
			var gx: float = lid.position.x + lid.size.x * 0.12
			draw_colored_polygon(PackedVector2Array([Vector2(gx, lid.position.y + 2.0), Vector2(gx + 26.0, lid.position.y + 2.0),
				Vector2(gx + 12.0, lid.end.y - 2.0), Vector2(gx - 14.0, lid.end.y - 2.0)]), Color(1, 1, 1, 0.12))
		draw_line(lid.position + Vector2(5, 3), Vector2(lid.end.x - lid.size.x * 0.45, lid.position.y + 3), Color(1, 1, 1, 0.3), 1.2)
		if k < 0.5 and lid.size.y > 14.0:                 # the hazard tab where the finger lifts the lid
			var tab := Rect2(Vector2(lid.get_center().x - 22.0, lid.end.y - 3.0), Vector2(44.0, 7.0))
			draw_rect(tab, KitPalette.GOLD, true)
			var x: float = tab.position.x - 6.0
			while x < tab.end.x:
				var a := Vector2(maxf(x, tab.position.x), tab.end.y)
				var b := Vector2(minf(x + 6.0, tab.end.x), tab.position.y)
				draw_line(a, b, KitPalette.NIGHT, 2.4)
				x += 9.0
	draw_rect(Rect2(Vector2(r.position.x + 6.0, hinge_y - 2.0), Vector2(r.size.x - 12.0, 4.0)), KitPalette.STEEL.darkened(0.15), true)
	draw_line(Vector2(r.position.x + 6.0, hinge_y - 2.0), Vector2(r.end.x - 6.0, hinge_y - 2.0), KitPalette.CHROME, 1.0)
	for hx in [r.position.x + 10.0, r.end.x - 10.0]:      # hinge knuckles
		draw_circle(Vector2(hx, hinge_y), 3.4, KitPalette.STEEL.darkened(0.1), true, -1.0, true)
		draw_circle(Vector2(hx - 1.0, hinge_y - 1.0), 1.2, KitPalette.CHROME, true, -1.0, true)
