class_name RibbonBanner
extends Control
## T-328 kit: a cloth ribbon with V-cut tails and folds behind them, the text in the display font across it (prize
## ribbons, the VITÓRIA / DERROTA ribbon of the result seal). Drawn in _draw (a few polygons + one string).
## `set_reveal(k)` unfurls it from the centre (0 hidden .. 1 open).

var text: String = ""
var px: int = 16
var cloth: Color = KitPalette.WINE
var ink: Color = KitPalette.GOLD_LIGHT
var reveal: float = 1.0
var _font: Font


static func make(txt: String, px_: int = 16, cloth_: Color = KitPalette.WINE, ink_: Color = KitPalette.GOLD_LIGHT) -> RibbonBanner:
	var r := RibbonBanner.new()
	r.text = txt.to_upper()
	r.px = px_
	r.cloth = cloth_
	r.ink = ink_
	r._measure()
	return r


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = KitPalette.display(true)


func _ready() -> void:
	if custom_minimum_size == Vector2.ZERO:
		_measure()


func _measure() -> void:
	var w: float = _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	custom_minimum_size = Vector2(w + px * 2.6 + 24.0, px * 1.75)


func set_reveal(k: float) -> void:
	k = clampf(k, 0.0, 1.0)
	if absf(k - reveal) > 0.001:
		reveal = k
		queue_redraw()


func _draw() -> void:
	if reveal <= 0.0:
		return
	var w: float = size.x
	var h: float = size.y
	var tail: float = px * 1.1
	var c: Vector2 = size * 0.5
	draw_set_transform(Vector2(c.x * (1.0 - reveal), 0.0), 0.0, Vector2(reveal, 1.0))
	var dark: Color = cloth.darkened(0.45)
	var y0: float = h * 0.22
	# tails (behind), each with a V notch, and the small dark fold where they meet the body
	draw_colored_polygon(PackedVector2Array([Vector2(0, y0), Vector2(tail + 6, y0), Vector2(tail + 6, h), Vector2(0, h), Vector2(tail * 0.45, (y0 + h) * 0.5)]), dark)
	draw_colored_polygon(PackedVector2Array([Vector2(w, y0), Vector2(w - tail - 6, y0), Vector2(w - tail - 6, h), Vector2(w, h), Vector2(w - tail * 0.45, (y0 + h) * 0.5)]), dark)
	draw_colored_polygon(PackedVector2Array([Vector2(tail, h * 0.78), Vector2(tail + 8, h), Vector2(tail + 8, h * 0.78)]), dark.darkened(0.5))
	draw_colored_polygon(PackedVector2Array([Vector2(w - tail, h * 0.78), Vector2(w - tail - 8, h), Vector2(w - tail - 8, h * 0.78)]), dark.darkened(0.5))
	var body := Rect2(tail, 0, w - tail * 2.0, h * 0.78)
	draw_rect(Rect2(body.position + Vector2(2, 3), body.size), Color(0, 0, 0, 0.4))
	draw_rect(body, cloth)
	draw_rect(Rect2(body.position, Vector2(body.size.x, body.size.y * 0.35)), Color(1, 1, 1, 0.08))
	draw_rect(Rect2(body.position + Vector2(0, 2), Vector2(body.size.x, 1.5)), Color(ink, 0.7))
	draw_rect(Rect2(Vector2(body.position.x, body.end.y - 3.5), Vector2(body.size.x, 1.5)), Color(ink, 0.55))
	var tw: float = _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var base := Vector2(body.position.x + (body.size.x - tw) * 0.5, body.position.y + body.size.y * 0.5 + _font.get_ascent(px) * 0.36)
	draw_string_outline(_font, base + Vector2(0, 1), text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 4, Color(0, 0, 0, 0.45))
	draw_string(_font, base, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, ink)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
