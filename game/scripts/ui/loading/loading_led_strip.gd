class_name LoadingLedStrip
extends Control
## T-473: the segmented LED bar of the loading screen (the LedBar look of the kit: dark glass, lit lenses with a
## highlight). The glass and the unlit lenses are drawn once; every lit lens is its own ColorRect switched with
## `modulate` only, and a soft light rides on the lit edge by `position`. Both are direct RenderingServer changes, so
## the bar also moves inside the long _ready of the race, drawn with force_draw (a queue_redraw would wait for the
## main loop: T-445 trap 2).

const GAP: float = 2.0

var segments: int = 32
var colour: Color = KitPalette.LED_AMBER
var _cells: Array[ColorRect] = []
var _head: TextureRect
var _lit: int = -1
var _frac: float = 0.0


func _init(segs: int = 32) -> void:
	segments = segs
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in segments:
		var c := ColorRect.new()
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.color = Color.WHITE
		var shine := ColorRect.new()                   # highlight on the top of the lens (multiplied by the modulate)
		shine.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shine.color = Color(1, 1, 1, 0.45)
		shine.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
		shine.offset_bottom = 1.5
		c.add_child(shine)
		add_child(c)
		_cells.append(c)
	_head = TextureRect.new()
	_head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_head.texture = LoadingArt.glow_texture()
	_head.stretch_mode = TextureRect.STRETCH_SCALE
	_head.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	add_child(_head)
	resized.connect(_layout)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.03, 0.05))
	draw_rect(Rect2(Vector2.ZERO, Vector2(size.x, 1.0)), Color(KitPalette.STEEL, 0.35))          # bevel light on top
	draw_rect(Rect2(Vector2(0.0, size.y - 1.0), Vector2(size.x, 1.0)), Color(0, 0, 0, 0.8))
	for r in _rects():
		draw_rect(r, Color(colour.darkened(0.82), 0.95))


func _rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	var sw: float = (size.x - GAP * float(segments + 1)) / float(segments)
	for i in segments:
		out.append(Rect2(Vector2(GAP + float(i) * (sw + GAP), 3.0), Vector2(maxf(sw, 1.0), maxf(size.y - 6.0, 1.0))))
	return out


func _layout() -> void:
	var rs: Array[Rect2] = _rects()
	for i in segments:
		_cells[i].position = rs[i].position
		_cells[i].size = rs[i].size
	_head.size = Vector2(size.y * 4.0, size.y * 3.0)
	_lit = -1
	set_fraction(_frac)
	queue_redraw()


## Lights the lenses up to `f` (0..1). Only modulate/position change (works during force_draw).
func set_fraction(f: float) -> void:
	_frac = clampf(f, 0.0, 1.0)
	var n: int = lit_for(_frac, segments)
	if n != _lit:
		_lit = n
		for i in segments:
			_cells[i].modulate = colour if i < n else Color(colour, 0.0)
	var x: float = GAP + (size.x - GAP * 2.0) * _frac
	_head.position = Vector2(x - _head.size.x * 0.5, (size.y - _head.size.y) * 0.5)
	_head.modulate = Color(colour, 0.0 if _frac <= 0.0 or _frac >= 1.0 else 0.55)


## The bar colour (amber while loading, green when ready). Changes the modulate of the lit lenses only.
func set_colour(c: Color) -> void:
	colour = c
	_lit = -1
	set_fraction(_frac)
	queue_redraw()                                     # unlit lenses take the new tint on the next normal frame


func lit_count() -> int:
	return maxi(_lit, 0)


static func lit_for(f: float, segs: int) -> int:
	return clampi(floori(clampf(f, 0.0, 1.0) * float(segs) + 0.0001), 0, segs)
