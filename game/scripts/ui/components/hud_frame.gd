class_name HudFrame
extends RefCounted
## T-410: the in-game visual language, in ONE place (race HUD, pause, results). It is the language of the main menu and of the
## UI kit (docs/DIRECAO_UI.md): navy lacquer glass with a CHAMFERED outline (two diagonal cut corners, like a plate cut
## from sheet steel), a gold hairline inside it, brass bolts in the square corners, a neon/LED accent bar, gold lettering
## (Saira display font of the kit), and Dekotora details: seigaiha wave band, hazard (warning) diagonal stripes, andon
## lamp, start-light lamps, LED dots. Everything is drawn with a few polygons/lines in `_draw` (no textures, no shaders,
## no nodes): the cost is the same as the flat panels it replaces. Static helpers; the caller passes its CanvasItem.
##
## Detail tier (HudFrame.tier, set by `sync()` from Settings.quality): 0 = plain plate (low profile), 1 = + gold hairline,
## bolts and LED glow, 2 = + wave band and the extra ornaments. `calm` (Reduce UI effects / Reduce flashes) stops every
## moving shine / pulse. Colours only from KitPalette (HudStyle keeps the HUD signal colours).

const CUT: float = 3.0
const TL: int = 1
const TR: int = 2
const BR: int = 4
const BL: int = 8
const DEFAULT_CUT: int = TL | BR                  # the signature: top-left and bottom-right corners are cut

static var tier: int = 2
static var calm: bool = false
static var _wave: Dictionary = {}                 # "n|cell|row" -> PackedVector2Array (scallop path, built once)


## Reads the detail tier / calm flag from the Settings autoload (absent in some tests = full detail).
static func sync() -> void:
	var loop: SceneTree = Engine.get_main_loop() as SceneTree
	var st: Node = loop.root.get_node_or_null("Settings") if loop != null else null
	if st == null:
		return
	tier = clampi(int(st.get("quality")), 0, 2)
	calm = bool(st.get("fx_ui_reduce")) or bool(st.get("fx_reduce_flash"))


static func display(black: bool = false) -> Font:
	return KitPalette.display(black)


static func text_font() -> Font:
	return KitPalette.text(true)


static func mono() -> Font:
	return KitPalette.mono()


## Outline of `r` with the corners in `mask` cut by `c` (clockwise from the top left).
static func cut_poly(r: Rect2, c: float = CUT, mask: int = DEFAULT_CUT) -> PackedVector2Array:
	var p := PackedVector2Array()
	var x0: float = r.position.x
	var y0: float = r.position.y
	var x1: float = r.end.x
	var y1: float = r.end.y
	if mask & TL:
		p.append(Vector2(x0, y0 + c))
		p.append(Vector2(x0 + c, y0))
	else:
		p.append(Vector2(x0, y0))
	if mask & TR:
		p.append(Vector2(x1 - c, y0))
		p.append(Vector2(x1, y0 + c))
	else:
		p.append(Vector2(x1, y0))
	if mask & BR:
		p.append(Vector2(x1, y1 - c))
		p.append(Vector2(x1 - c, y1))
	else:
		p.append(Vector2(x1, y1))
	if mask & BL:
		p.append(Vector2(x0 + c, y1))
		p.append(Vector2(x0, y1 - c))
	else:
		p.append(Vector2(x0, y1))
	return p


## Plate: dark navy glass with a steel outline, gold hairline, brass bolts and an optional accent LED bar on the left.
## `lit` = how bright the accent is (0..1).
static func plate(ci: CanvasItem, r: Rect2, accent: Color = Color(0, 0, 0, 0), c: float = CUT, mask: int = DEFAULT_CUT,
		alpha: float = 0.80, lit: float = 1.0) -> void:
	if tier < 1:                                         # low profile: flat rects only (the renderer batches them; polygons are 1 call each)
		ci.draw_rect(r, Color(KitPalette.NIGHT, alpha))
		ci.draw_rect(r, Color(KitPalette.STEEL, 0.5), false, 1.0)
		if accent.a > 0.0:
			ci.draw_rect(Rect2(r.position.x, r.position.y + 3.0, 2.0, maxf(r.size.y - 6.0, 2.0)), accent)
		return
	var pts: PackedVector2Array = cut_poly(r, c, mask)
	var top: Color = Color(KitPalette.NAVY_LIGHT.lerp(KitPalette.NAVY, 0.35), alpha)
	var bot: Color = Color(KitPalette.NIGHT, alpha)
	var cols := PackedColorArray()
	for p in pts:
		cols.append(top.lerp(bot, clampf((p.y - r.position.y) / maxf(r.size.y, 1.0), 0.0, 1.0)))
	ci.draw_polygon(pts, cols)
	var ring: PackedVector2Array = pts.duplicate()
	ring.append(pts[0])
	ci.draw_polyline(ring, Color(KitPalette.STEEL, 0.62), 1.0)
	ci.draw_line(Vector2(r.position.x + c + 1.0, r.position.y + 1.0), Vector2(r.end.x - 2.0, r.position.y + 1.0), Color(1, 1, 1, 0.13), 1.0)
	if tier >= 1 and r.size.x > 24.0 and r.size.y > 12.0:
		var inner: PackedVector2Array = cut_poly(r.grow(-2.0), maxf(c - 1.0, 1.0), mask)
		inner.append(inner[0])
		ci.draw_polyline(inner, Color(KitPalette.GOLD, 0.20), 1.0)
		if r.size.x > 40.0:
			if not (mask & TR):
				bolt(ci, r.position + Vector2(r.size.x - 3.6, 3.6))
			if not (mask & BL):
				bolt(ci, r.position + Vector2(3.6, r.size.y - 3.6))
	if accent.a > 0.0:
		var bar := Rect2(r.position.x + 1.5, r.position.y + c + 1.0, 2.0, maxf(r.size.y - 2.0 * c - 2.0, 2.0))
		if tier >= 1 and lit > 0.05:
			ci.draw_rect(bar.grow(1.6), Color(accent, 0.16 * lit))
		ci.draw_rect(bar, Color(accent, accent.a * (0.55 + 0.45 * lit)))


## Brass bolt (a dot with a light pixel).
## Drawn with rects (the canvas renderer batches rects; every circle / polygon is a draw call of its own).
static func bolt(ci: CanvasItem, p: Vector2, r: float = 1.0) -> void:
	ci.draw_rect(Rect2(p - Vector2(r + 0.4, r + 0.4), Vector2(r + 0.4, r + 0.4) * 2.0), Color(0, 0, 0, 0.5))
	ci.draw_rect(Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), KitPalette.GOLD_DARK.lerp(KitPalette.GOLD, 0.55))
	ci.draw_rect(Rect2(p - Vector2(r, r), Vector2(r, r) * 0.8), Color(KitPalette.GOLD_LIGHT, 0.9))


## Small cell (icon boxes, status cells): a cut-corner glass tile; `on` lights the bottom LED line with `col`.
static func cell(ci: CanvasItem, r: Rect2, col: Color = Color(0, 0, 0, 0), on: bool = false) -> void:
	if tier < 1:
		ci.draw_rect(r, Color(KitPalette.NIGHT, 0.78))
		ci.draw_rect(r, Color(KitPalette.STEEL, 0.55 if not on else 0.8), false, 1.0)
		if on and col.a > 0.0:
			ci.draw_line(Vector2(r.position.x + 3.0, r.end.y - 1.2), Vector2(r.end.x - 3.0, r.end.y - 1.2), Color(col, 0.9), 1.2)
		return
	var pts: PackedVector2Array = cut_poly(r, 2.0, TL | BR)
	ci.draw_colored_polygon(pts, Color(KitPalette.NIGHT, 0.78))
	var ring: PackedVector2Array = pts.duplicate()
	ring.append(pts[0])
	ci.draw_polyline(ring, Color(KitPalette.STEEL, 0.55 if not on else 0.8), 1.0)
	if on and col.a > 0.0:
		ci.draw_line(Vector2(r.position.x + 3.0, r.end.y - 1.2), Vector2(r.end.x - 3.0, r.end.y - 1.2), Color(col, 0.9), 1.2)
		if tier >= 1:
			ci.draw_line(Vector2(r.position.x + 3.0, r.end.y - 2.4), Vector2(r.end.x - 3.0, r.end.y - 2.4), Color(col, 0.22), 2.0)


## Engraved label (Barlow bold) with a shadow.
static func label(ci: CanvasItem, pos: Vector2, txt: String, px: int = 7, col: Color = KitPalette.TEXT_DIM,
		align: int = HORIZONTAL_ALIGNMENT_LEFT, width: float = -1.0) -> void:
	var f: Font = text_font()
	ci.draw_string(f, pos + Vector2(0.5, 0.7), txt, align, width, px, Color(0, 0, 0, 0.7 * col.a))
	ci.draw_string(f, pos, txt, align, width, px, col)


## Gold lettering: dark shadow, dark-gold underlay, light-gold face (3 strings; 2 on the low tier).
static func gold_text(ci: CanvasItem, pos: Vector2, txt: String, px: int, align: int = HORIZONTAL_ALIGNMENT_LEFT,
		width: float = -1.0, face: Color = KitPalette.GOLD, black: bool = true, alpha: float = 1.0) -> void:
	var f: Font = display(black)
	ci.draw_string(f, pos + Vector2(0.0, 1.3), txt, align, width, px, Color(0, 0, 0, 0.75 * alpha))
	if tier >= 1:
		ci.draw_string(f, pos + Vector2(0.0, 0.7), txt, align, width, px, Color(KitPalette.GOLD_DARK, alpha))
	ci.draw_string(f, pos, txt, align, width, px, Color(face, alpha))


## Wave band (seigaiha): rows of scallops along the bottom of `r`. Cached paths, one polyline per row.
static func waves(ci: CanvasItem, r: Rect2, col: Color, cell_w: float = 7.0, rows: int = 2) -> void:
	if tier < 1:
		return
	var n: int = maxi(int(r.size.x / cell_w), 1)
	var cw: float = r.size.x / float(n)
	for row in mini(rows, 2 if tier >= 2 else 1):
		var key: String = "%d|%.2f|%d" % [n, cw, row]
		var path: PackedVector2Array = _wave.get(key, PackedVector2Array())
		if path.is_empty():
			var off: float = 0.0 if row == 0 else cw * 0.5
			for i in n + 1:
				var cx: float = float(i) * cw + off
				for k in 7:
					var a: float = PI + PI * float(k) / 6.0
					path.append(Vector2(cx + cos(a) * cw * 0.5, sin(a) * cw * 0.42))
			_wave[key] = path
		var y: float = r.end.y - (1.0 + float(row) * cw * 0.30)
		ci.draw_set_transform(Vector2(r.position.x, y), 0.0, Vector2.ONE)
		ci.draw_polyline(path, Color(col, col.a * (1.0 - 0.35 * float(row))), 0.8)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Seigaiha as a faint background fabric inside `r` (tier 2 only): `rows` staggered rows of scallops, one cached polyline
## each, clipped by hand (rows that would leave `r` are not drawn). Draw it right after the plate, under the content.
static func wave_field(ci: CanvasItem, r: Rect2, col: Color, cell_w: float = 9.0) -> void:
	if tier < 2:
		return
	var n: int = maxi(int(r.size.x / cell_w) - 1, 1)
	var cw: float = (r.size.x - 4.0) / float(n)
	var row_h: float = cw * 0.45
	var rows: int = int((r.size.y - 4.0) / row_h)
	var base: float = r.end.y - 2.0
	for row in rows:
		var key: String = "f%d|%.2f|%d" % [n, cw, row % 2]
		var path: PackedVector2Array = _wave.get(key, PackedVector2Array())
		if path.is_empty():
			var odd: bool = row % 2 == 1
			for i in (n - 1 if odd else n):
				var cx: float = (float(i) + 0.5 + (0.5 if odd else 0.0)) * cw
				for k in 7:
					var a: float = PI + PI * float(k) / 6.0
					path.append(Vector2(cx + cos(a) * cw * 0.5, sin(a) * cw * 0.42))
			_wave[key] = path
		ci.draw_set_transform(Vector2(r.position.x + 2.0, base - float(row) * row_h), 0.0, Vector2.ONE)
		ci.draw_polyline(path, col, 0.8)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Hazard stripes (diagonal bars) inside `r`: the warning tape of the workshop. `w` = bar width.
static func hazard(ci: CanvasItem, r: Rect2, col_a: Color, col_b: Color, w: float = 3.0) -> void:
	ci.draw_rect(r, col_b)
	var slant: float = minf(r.size.y, r.size.x * 0.55)          # horizontal run of each bar (steeper in narrow caps)
	var x: float = r.position.x
	while x + w + slant <= r.end.x + 0.01:
		ci.draw_colored_polygon(PackedVector2Array([Vector2(x, r.end.y), Vector2(x + w, r.end.y), Vector2(x + w + slant, r.position.y),
				Vector2(x + slant, r.position.y)]), col_a)
		x += w * 2.0
	ci.draw_rect(r, Color(0, 0, 0, 0.35), false, 1.0)


## Row of LED dots (n lamps, the first `lit` lit).
static func led_row(ci: CanvasItem, p: Vector2, n: int, step: float, lit: int, col: Color, rad: float = 1.1) -> void:
	for i in n:
		var c: Vector2 = p + Vector2(step * float(i), 0)
		if i < lit:
			if tier >= 1:
				ci.draw_circle(c, rad * 2.0, Color(col, 0.18))
			ci.draw_circle(c, rad, col)
		else:
			ci.draw_circle(c, rad, Color(1, 1, 1, 0.12))


## Andon (paper lantern window): a lit window with metal caps; the number / icon goes over it.
static func andon(ci: CanvasItem, r: Rect2, glow: Color = KitPalette.LED_AMBER) -> void:
	var cap: float = 2.2
	ci.draw_rect(r, Color(KitPalette.NIGHT, 0.9))
	var win := Rect2(r.position.x + 1.5, r.position.y + cap, r.size.x - 3.0, r.size.y - cap * 2.0)
	var top: Color = Color(glow, 0.30)
	var mid: Color = Color(glow, 0.12)
	var pts := PackedVector2Array([win.position, Vector2(win.end.x, win.position.y), win.end, Vector2(win.position.x, win.end.y)])
	ci.draw_polygon(pts, PackedColorArray([top, top, mid, mid]))
	ci.draw_line(win.position + Vector2(win.size.x * 0.5, 0), win.position + Vector2(win.size.x * 0.5, win.size.y), Color(glow, 0.10), 1.0)
	ci.draw_rect(Rect2(r.position, Vector2(r.size.x, cap)), KitPalette.STEEL.darkened(0.2))
	ci.draw_rect(Rect2(r.position.x, r.end.y - cap, r.size.x, cap), KitPalette.STEEL.darkened(0.2))
	ci.draw_rect(r, Color(KitPalette.GOLD, 0.45), false, 1.0)


## Banner plaque of the race (start, overtake, finish, time out): wine lacquer band between two hazard-striped caps,
## double gold line, wave band, the text in gold. `k` 0..1 = entrance (the band opens from the centre; 1 = open).
static func banner(ci: CanvasItem, cx: float, y: float, w: float, h: float, txt: String, px: int, accent: Color, k: float = 1.0) -> void:
	k = clampf(k, 0.0, 1.0)
	var hw: float = w * 0.5 * k
	if hw < 4.0:
		return
	var r := Rect2(cx - hw, y, hw * 2.0, h)
	var cap: float = minf(22.0, r.size.x * 0.2)
	var band := Rect2(r.position.x + cap, r.position.y, r.size.x - cap * 2.0, h)
	var lac_hi := Color(KitPalette.WINE_LIGHT.lerp(KitPalette.WINE, 0.4), 0.94)
	var lac_lo := Color(KitPalette.WINE.darkened(0.35), 0.94)
	ci.draw_polygon(PackedVector2Array([band.position, Vector2(band.end.x, band.position.y), band.end, Vector2(band.position.x, band.end.y)]),
			PackedColorArray([lac_hi, lac_hi, lac_lo, lac_lo]))
	var tape := Color(0.05, 0.05, 0.08, 0.95)
	hazard(ci, Rect2(r.position.x, r.position.y, cap, h), Color(accent, 0.95), tape, 3.0)
	hazard(ci, Rect2(r.end.x - cap, r.position.y, cap, h), Color(accent, 0.95), tape, 3.0)
	ci.draw_line(Vector2(band.position.x, band.position.y + 2.0), Vector2(band.end.x, band.position.y + 2.0), Color(KitPalette.GOLD, 0.9), 1.0)
	ci.draw_line(Vector2(band.position.x, band.position.y + 4.0), Vector2(band.end.x, band.position.y + 4.0), Color(KitPalette.GOLD, 0.35), 1.0)
	ci.draw_line(Vector2(band.position.x, band.end.y - 2.0), Vector2(band.end.x, band.end.y - 2.0), Color(KitPalette.GOLD, 0.9), 1.0)
	ci.draw_line(Vector2(band.position.x, band.end.y - 4.0), Vector2(band.end.x, band.end.y - 4.0), Color(KitPalette.GOLD, 0.35), 1.0)
	if tier >= 2:
		waves(ci, Rect2(band.position.x, band.end.y - 14.0, band.size.x, 11.0), Color(KitPalette.GOLD, 0.16), 9.0, 2)
	if k >= 0.97:
		gold_text(ci, Vector2(band.position.x, band.position.y + h * 0.5 + px * 0.34), txt, px, HORIZONTAL_ALIGNMENT_CENTER, band.size.x,
				KitPalette.GOLD_LIGHT)


## The three start lamps above the countdown: `lit` of 3 are on (red; all three on = amber).
static func start_lamps(ci: CanvasItem, cx: float, y: float, lit: int) -> void:
	for i in 3:
		var c := Vector2(cx + (i - 1) * 15.0, y)
		var on: bool = i < lit
		var col: Color = KitPalette.LED_RED if lit < 3 else KitPalette.LED_AMBER
		ci.draw_circle(c, 6.0, Color(0, 0, 0, 0.7))
		ci.draw_arc(c, 6.0, 0.0, TAU, 18, KitPalette.STEEL, 1.2)
		ci.draw_circle(c, 4.4, Color(col, 0.95) if on else Color(col.darkened(0.75), 0.9))
		if on:
			if tier >= 1:
				ci.draw_circle(c, 8.6, Color(col, 0.16))
			ci.draw_circle(c + Vector2(-1.2, -1.4), 1.2, Color(1, 1, 1, 0.8))


## Diamond (a "rivet" mark) used between words / as a bullet.
static func diamond(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0)]), col)
