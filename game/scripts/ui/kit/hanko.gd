class_name Hanko
extends Control
## T-328 kit: an ink stamp (PAGO, NÃO PAGO, ENTREGUE, initials "CD"), WITHOUT Japanese script (T-309): a double ring
## (round) or a double frame (rect) in red ink with dry gaps, one or two words across it, turned a few degrees.
## `set_stamp(k)` = the stamp hitting the paper: comes from big and transparent, lands with a small squash; the ink
## stays a bit uneven (deterministic by `seed_i`). Drawn in _draw; texts come already translated (i18n).

enum Shape { ROUND, RECT }

var words: PackedStringArray = PackedStringArray()
var shape: Shape = Shape.ROUND
var ink: Color = KitPalette.STAMP
var turn_deg: float = -10.0
var seed_i: int = 3
var k: float = 1.0
var _font: Font


static func make(lines: PackedStringArray, diameter: float = 84.0, shape_: Shape = Shape.ROUND, ink_: Color = KitPalette.STAMP) -> Hanko:
	var h := Hanko.new()
	h.words = lines
	h.shape = shape_
	h.ink = ink_
	h.custom_minimum_size = Vector2(diameter, diameter if shape_ == Shape.ROUND else diameter * 0.56)
	return h


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = KitPalette.display(true)


func set_stamp(v: float) -> void:
	v = clampf(v, 0.0, 1.0)
	if absf(v - k) > 0.0005:
		k = v
		queue_redraw()


## Text of the stamp (tests): the words joined by a space.
func text() -> String:
	return " ".join(words)


func _draw() -> void:
	if k <= 0.0:
		return
	var s: float = lerpf(1.7, 0.94, k / 0.75) if k < 0.75 else lerpf(0.94, 1.0, (k - 0.75) / 0.25)
	if KitPalette.reduced_fx():                    # "Reduzir efeitos": the ink only appears (no hit, no squash)
		s = 1.0
	var a: float = clampf(k / 0.4, 0.0, 1.0)
	var c: Vector2 = size * 0.5
	draw_set_transform(c, deg_to_rad(turn_deg), Vector2(s, s * (0.96 if k > 0.7 and k < 0.9 and s != 1.0 else 1.0)))
	var col := Color(ink, ink.a * 0.88 * a)
	var half: Vector2 = size * 0.5 - Vector2(3, 3)
	if shape == Shape.ROUND:
		var r: float = minf(half.x, half.y)
		_ring(r, 3.2, col)
		_ring(r - 6.0, 1.4, col)
	else:
		_frame(half, 3.0, col)
		_frame(half - Vector2(5, 5), 1.2, col)
	var n: int = words.size()
	var px: int = int(clampf(minf(half.x, half.y) * (0.62 if n <= 1 else 0.42), 9.0, 40.0))
	var line_h: float = float(px) * 0.95
	for i in n:
		var w: String = words[i]
		var fpx: int = px
		var tw: float = _font.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx).x
		var max_w: float = half.x * (1.55 if shape == Shape.ROUND else 1.8)
		while tw > max_w and fpx > 8:
			fpx -= 1
			tw = _font.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx).x
		var y: float = (float(i) - float(n - 1) * 0.5) * line_h + _font.get_ascent(fpx) * 0.36
		draw_string(_font, Vector2(-tw * 0.5, y), w, HORIZONTAL_ALIGNMENT_LEFT, -1, fpx, col)
	_dry_spots(minf(half.x, half.y))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _ring(r: float, w: float, col: Color) -> void:
	var segs: int = 28
	for i in segs:                                 # dry gaps: some arcs lighter, a couple missing
		var h: float = KitStyle._h(i, seed_i)
		if h < 0.07:
			continue
		var a0: float = TAU * float(i) / float(segs)
		draw_arc(Vector2.ZERO, r, a0, a0 + TAU / float(segs) + 0.01, 3, Color(col, col.a * (0.6 + 0.4 * h)), w, true)


func _frame(half: Vector2, w: float, col: Color) -> void:
	var pts := PackedVector2Array([Vector2(-half.x, -half.y), Vector2(half.x, -half.y), Vector2(half.x, half.y), Vector2(-half.x, half.y), Vector2(-half.x, -half.y)])
	for i in 4:
		var h: float = KitStyle._h(i + 11, seed_i)
		draw_line(pts[i], pts[i + 1], Color(col, col.a * (0.65 + 0.35 * h)), w, true)


## A few paper-coloured specks over the ink (where the stamp did not touch).
func _dry_spots(r: float) -> void:
	var paper := Color(KitPalette.PAPER, 0.55)
	for i in 9:
		var ang: float = TAU * KitStyle._h(i + 31, seed_i)
		var d: float = r * (0.2 + 0.75 * KitStyle._h(i + 47, seed_i))
		draw_circle(Vector2.from_angle(ang) * d, 0.8 + 1.4 * KitStyle._h(i + 59, seed_i), paper, true, -1.0, true)
