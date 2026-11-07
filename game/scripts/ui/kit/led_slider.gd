class_name LedSlider
extends HSlider
## T-336 kit: a volume / size control drawn as the LED bar of the dashboard (the glass and segments of LedBar.paint):
## amber segments lit up to the value and a chrome knob on the end of the lit part. It is a real HSlider underneath
## (drag with mouse or finger, arrows of the keyboard/controller, `value_changed`), so an option that used a slider
## behaves exactly as before; only the look changed. Gold ring on keyboard/controller focus. Redraws only on change.

const SEGS: int = 16
const KNOB := Vector2(10, 26)                  # also the "grabber" size the HSlider uses to map the mouse to the value

var col: Color = KitPalette.LED_AMBER
var _hover: bool = false


static func make(lo: float, hi: float, step_: float, v: float) -> LedSlider:
	var s := LedSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = step_
	s.value = v
	return s


func _init() -> void:
	focus_mode = Control.FOCUS_ALL
	custom_minimum_size = Vector2(110, 34)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for st in ["slider", "grabber_area", "grabber_area_highlight"]:
		add_theme_stylebox_override(st, StyleBoxEmpty.new())
	# a clear texture of the knob size: the HSlider uses it to map the mouse; the knob itself is drawn below
	# (a PlaceholderTexture2D leaves a magenta dot)
	var knob: ImageTexture = ImageTexture.create_from_image(Image.create(int(KNOB.x), int(KNOB.y), false, Image.FORMAT_RGBA8))
	for ic in ["grabber", "grabber_highlight", "grabber_disabled", "tick"]:
		add_theme_icon_override(ic, knob)
	value_changed.connect(func(_v: float) -> void: queue_redraw())
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	mouse_entered.connect(func() -> void:
		_hover = true
		queue_redraw())
	mouse_exited.connect(func() -> void:
		_hover = false
		queue_redraw())


## Fraction of the range (0..1).
func ratio_now() -> float:
	return clampf(float((value - min_value) / maxf(max_value - min_value, 0.0001)), 0.0, 1.0)


## Segments lit for the current value (tests).
func lit_segments() -> int:
	return roundi(ratio_now() * float(SEGS))


## The groove: the travel of the knob centre, like the HSlider maps the mouse (half a knob in from each side).
func groove() -> Rect2:
	var h: float = 14.0
	return Rect2(Vector2(KNOB.x * 0.5, (size.y - h) * 0.5), Vector2(maxf(size.x - KNOB.x, 4.0), h))


func _draw() -> void:
	var g: Rect2 = groove()
	LedBar.paint(self, g, SEGS, lit_segments(), col)
	if has_focus():
		draw_rect(g.grow(3.0), KitPalette.GOLD, false, 1.5)
	var x: float = g.position.x + g.size.x * ratio_now()
	var k := Rect2(Vector2(x - KNOB.x * 0.5, (size.y - KNOB.y) * 0.5), KNOB)
	draw_rect(Rect2(k.position + Vector2(1, 2), k.size), Color(0, 0, 0, 0.5))          # shadow
	draw_rect(k, KitPalette.STEEL.darkened(0.15))
	draw_rect(k.grow(-1.5), KitPalette.CHROME if _hover or has_focus() else KitPalette.STEEL.lightened(0.25))
	draw_line(k.position + Vector2(2, 2), Vector2(k.end.x - 2, k.position.y + 2), Color.WHITE, 1.0)
	for i in 3:                                   # grip lines of the knob
		var y: float = k.get_center().y - 4.0 + float(i) * 4.0
		draw_line(Vector2(k.position.x + 2.5, y), Vector2(k.end.x - 2.5, y), Color(0, 0, 0, 0.45), 1.0)
