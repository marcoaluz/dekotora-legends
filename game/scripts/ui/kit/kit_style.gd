class_name KitStyle
extends StyleBox
## T-328: the MATERIALS of docs/DIRECAO_UI.md (section 5) as one StyleBox, drawn with a few RenderingServer calls
## (no image, no shader): it works as the panel of a PanelContainer (MetalPlate, PaperSlip, GoldFrame, TitleBand,
## EngravedTag) and as the normal/hover/pressed boxes of a Button (Keycap, NeonButton), so the Button still draws its
## own text on top. Light always comes from above (bevel light on top, shade at the bottom), like the menu banners.
## Redrawn only when the owner redraws (resize, hover, value change), never every frame.

enum Kind { PLATE, GLASS, PAPER, TAG, GOLD_FRAME, BAND, KEYCAP, NEON, LACQUER }

@export var kind: Kind = Kind.PLATE:
	set(v):
		kind = v
		_margins()
		emit_changed()
@export var tint: Color = KitPalette.STEEL_DARK:
	set(v):
		tint = v
		emit_changed()
@export var accent: Color = KitPalette.GOLD:
	set(v):
		accent = v
		emit_changed()
## 0..1: hover/lit (keycap lighter, neon tube on), drives the glow.
@export var lit: float = 0.0:
	set(v):
		lit = v
		emit_changed()
@export var pressed: bool = false:
	set(v):
		pressed = v
		_margins()
		emit_changed()
@export var focus_ring: bool = false:
	set(v):
		focus_ring = v
		emit_changed()
@export var rivets: int = 4                  # PLATE: 4 = corners, 8 = corners + middles
@export var chamfer: float = 9.0
@export var shadow: float = 5.0
@export var seed_i: int = 1                    # PAPER/TAG: deterministic irregularities

const KEY_DEPTH: float = 5.0


static func make(k: Kind, tint_: Color = KitPalette.STEEL_DARK, accent_: Color = KitPalette.GOLD) -> KitStyle:
	var s := KitStyle.new()
	s.tint = tint_
	s.accent = accent_
	s.kind = k
	return s


func _init() -> void:
	_margins()


func _margins() -> void:
	var m: Vector4 = Vector4(14, 12, 14, 12)     # left, top, right, bottom
	match kind:
		Kind.PLATE:
			m = Vector4(18, 16, 18, 16)
		Kind.GLASS:
			m = Vector4(10, 7, 10, 7)
		Kind.PAPER:
			m = Vector4(14, 16, 14, 16)
		Kind.TAG:
			m = Vector4(16, 3, 16, 3)
		Kind.GOLD_FRAME:
			m = Vector4(9, 9, 9, 9)
		Kind.BAND:
			m = Vector4(26, 4, 26, 6)
		Kind.KEYCAP:
			m = Vector4(16, 6 + (KEY_DEPTH - 1.0 if pressed else 0.0), 16, 6 + KEY_DEPTH - (KEY_DEPTH - 1.0 if pressed else 0.0))
		Kind.NEON:
			m = Vector4(22, 8, 22, 8)
		Kind.LACQUER:
			m = Vector4(10, 6, 10, 6)
	content_margin_left = m.x
	content_margin_top = m.y
	content_margin_right = m.z
	content_margin_bottom = m.w


# ------------------------------------------------------------------ helpers (all deterministic)

static func _h(i: int, s: int) -> float:
	return fposmod(sin(float(i) * 12.9898 + float(s) * 78.233) * 43758.5453, 1.0)


static func _chamfer_poly(r: Rect2, c: float) -> PackedVector2Array:
	var p := r.position
	var e := r.end
	return PackedVector2Array([Vector2(p.x + c, p.y), Vector2(e.x - c, p.y), Vector2(e.x, p.y + c), Vector2(e.x, e.y - c),
		Vector2(e.x - c, e.y), Vector2(p.x + c, e.y), Vector2(p.x, e.y - c), Vector2(p.x, p.y + c)])


static func _vgrad(ci: RID, poly: PackedVector2Array, top: Color, bottom: Color, r: Rect2) -> void:
	var cols := PackedColorArray()
	for v in poly:
		cols.append(top.lerp(bottom, clampf((v.y - r.position.y) / maxf(r.size.y, 1.0), 0.0, 1.0)))
	RenderingServer.canvas_item_add_polygon(ci, poly, cols)


static func _outline(ci: RID, poly: PackedVector2Array, col: Color, w: float) -> void:
	var closed := poly.duplicate()
	closed.append(poly[0])
	RenderingServer.canvas_item_add_polyline(ci, closed, PackedColorArray([col]), w, true)


## Bevel: light on the upper edges, shade on the lower ones (edges of a convex polygon).
static func _bevel(ci: RID, poly: PackedVector2Array, light: Color, shade: Color, w: float) -> void:
	var n: int = poly.size()
	var cy: float = 0.0
	for v in poly:
		cy += v.y
	cy /= float(n)
	for i in n:
		var a: Vector2 = poly[i]
		var b: Vector2 = poly[(i + 1) % n]
		var mid_y: float = (a.y + b.y) * 0.5
		var col: Color = light if mid_y < cy - 0.5 else (shade if mid_y > cy + 0.5 else light.lerp(shade, 0.5))
		RenderingServer.canvas_item_add_line(ci, a, b, col, w, true)


static func rivet(ci: RID, p: Vector2, r: float, metal: Color) -> void:
	RenderingServer.canvas_item_add_circle(ci, p + Vector2(0.6, 1.2), r + 0.8, Color(0, 0, 0, 0.55), true)
	RenderingServer.canvas_item_add_circle(ci, p, r, metal.darkened(0.35), true)
	RenderingServer.canvas_item_add_circle(ci, p + Vector2(-0.3, -0.4), r * 0.78, metal, true)
	RenderingServer.canvas_item_add_circle(ci, p + Vector2(-r * 0.32, -r * 0.36), r * 0.3, metal.lerp(Color.WHITE, 0.75), true)


static func screw(ci: RID, p: Vector2, r: float, metal: Color, ang: float) -> void:
	rivet(ci, p, r, metal)
	var d := Vector2.from_angle(ang) * r * 0.7
	RenderingServer.canvas_item_add_line(ci, p - d, p + d, metal.darkened(0.6), maxf(r * 0.28, 1.0), true)


# ------------------------------------------------------------------ draw

func _draw(ci: RID, rect: Rect2) -> void:
	if rect.size.x < 4.0 or rect.size.y < 4.0:
		return
	match kind:
		Kind.PLATE:
			_plate(ci, rect)
		Kind.GLASS:
			_glass(ci, rect)
		Kind.PAPER:
			_paper(ci, rect)
		Kind.TAG:
			_tag(ci, rect)
		Kind.GOLD_FRAME:
			_gold_frame(ci, rect)
		Kind.BAND:
			_band(ci, rect)
		Kind.KEYCAP:
			_keycap(ci, rect)
		Kind.NEON:
			_neon(ci, rect)
		Kind.LACQUER:
			_lacquer(ci, rect)


## Brushed steel plate: chamfered corners, horizontal brush lines, bevel, inner groove and brass rivets.
func _plate(ci: RID, r: Rect2) -> void:
	var c: float = minf(chamfer, minf(r.size.x, r.size.y) * 0.25)
	if shadow > 0.0:
		var sh: PackedVector2Array = _chamfer_poly(Rect2(r.position + Vector2(2, shadow), r.size), c)
		RenderingServer.canvas_item_add_polygon(ci, sh, PackedColorArray([Color(0, 0, 0, 0.45)]))
	var poly: PackedVector2Array = _chamfer_poly(r, c)
	_vgrad(ci, poly, tint.lightened(0.16), tint.darkened(0.22), r)
	var lines := PackedVector2Array()
	var cols := PackedColorArray()
	var y: float = r.position.y + c * 0.5
	var i: int = 0
	while y < r.end.y - c * 0.5:                          # brush marks: short dashes on rows of 2 px
		var h: float = _h(i, seed_i)
		var x0: float = r.position.x + 3.0 + h * r.size.x * 0.3
		var x1: float = minf(x0 + r.size.x * (0.35 + 0.6 * _h(i + 91, seed_i)), r.end.x - 3.0)
		lines.append(Vector2(x0, y))
		lines.append(Vector2(x1, y))
		cols.append(Color(1, 1, 1, 0.025 + 0.035 * _h(i + 7, seed_i)) if i % 2 == 0 else Color(0, 0, 0, 0.06 * h))
		y += 2.0
		i += 1
	if lines.size() >= 2:
		RenderingServer.canvas_item_add_multiline(ci, lines, cols, 1.0)
	_bevel(ci, poly, Color(1, 1, 1, 0.32), Color(0, 0, 0, 0.6), 1.6)
	var inner: PackedVector2Array = _chamfer_poly(r.grow(-6.0), maxf(c - 4.0, 1.0))
	_outline(ci, inner, Color(0, 0, 0, 0.35), 1.0)
	var inner2: PackedVector2Array = _chamfer_poly(Rect2(r.position + Vector2(6, 7), r.size - Vector2(12, 12)), maxf(c - 4.0, 1.0))
	_outline(ci, inner2, Color(1, 1, 1, 0.07), 1.0)
	var m: float = c * 0.55 + 6.0
	var pts: Array[Vector2] = [r.position + Vector2(m, m), Vector2(r.end.x - m, r.position.y + m),
		Vector2(r.position.x + m, r.end.y - m), r.end - Vector2(m, m)]
	if rivets >= 8:
		pts.append_array([Vector2(r.get_center().x, r.position.y + m), Vector2(r.get_center().x, r.end.y - m),
			Vector2(r.position.x + m, r.get_center().y), Vector2(r.end.x - m, r.get_center().y)])
	for p in pts:
		rivet(ci, p, 3.4, KitPalette.GOLD.darkened(0.15))


## Dark LCD/glass window sunk into the plate: inner shadow on top, thin reflection line, faint scanlines.
func _glass(ci: RID, r: Rect2) -> void:
	var poly: PackedVector2Array = _chamfer_poly(r, 3.0)
	_vgrad(ci, poly, tint.darkened(0.35), tint, r)
	RenderingServer.canvas_item_add_rect(ci, Rect2(r.position + Vector2(2, 1), Vector2(r.size.x - 4, 3)), Color(0, 0, 0, 0.45))
	RenderingServer.canvas_item_add_line(ci, r.position + Vector2(6, r.size.y * 0.22), Vector2(r.end.x - r.size.x * 0.4, r.position.y + r.size.y * 0.22), Color(1, 1, 1, 0.05), 1.0)
	_bevel(ci, poly, Color(0, 0, 0, 0.7), Color(1, 1, 1, 0.16), 1.2)


## Receipt / tag paper: cream sheet with a perforated (zig-zag) top and bottom, a faint print line pattern.
func _paper(ci: RID, r: Rect2) -> void:
	var tooth: float = 6.0
	var n: int = maxi(int(r.size.x / tooth), 2)
	var step: float = r.size.x / float(n)
	var pts := PackedVector2Array()
	for i in n + 1:                                       # top edge: teeth
		pts.append(Vector2(r.position.x + step * i, r.position.y + (0.0 if i % 2 == 0 else 3.0)))
	for i in range(n, -1, -1):                            # bottom edge: teeth
		pts.append(Vector2(r.position.x + step * i, r.end.y - (0.0 if i % 2 == 0 else 3.0)))
	var sh := PackedVector2Array()
	for p in pts:
		sh.append(p + Vector2(2.0, 4.0))
	RenderingServer.canvas_item_add_polygon(ci, sh, PackedColorArray([Color(0, 0, 0, 0.4)]))
	var cols := PackedColorArray()
	for p in pts:
		cols.append(tint.lerp(tint.darkened(0.12), clampf((p.y - r.position.y) / r.size.y, 0.0, 1.0)))
	RenderingServer.canvas_item_add_polygon(ci, pts, cols)
	var y: float = r.position.y + 10.0
	var i2: int = 0
	while y < r.end.y - 8.0:                              # paper fibres (very faint)
		RenderingServer.canvas_item_add_line(ci, Vector2(r.position.x + 4.0, y), Vector2(r.end.x - 4.0, y), Color(0.35, 0.28, 0.15, 0.03 + 0.03 * _h(i2, seed_i)), 1.0)
		y += 3.0 + 2.0 * _h(i2 + 3, seed_i)
		i2 += 1


## Small engraved tag: brass/steel strip with a bevel and a screw at each end.
func _tag(ci: RID, r: Rect2) -> void:
	var poly: PackedVector2Array = _chamfer_poly(r, 3.0)
	RenderingServer.canvas_item_add_polygon(ci, _chamfer_poly(Rect2(r.position + Vector2(1, 2), r.size), 3.0), PackedColorArray([Color(0, 0, 0, 0.45)]))
	_vgrad(ci, poly, tint.lightened(0.22), tint.darkened(0.2), r)
	_bevel(ci, poly, Color(1, 1, 1, 0.45), Color(0, 0, 0, 0.55), 1.0)
	var sr: float = clampf(r.size.y * 0.16, 1.8, 3.2)
	screw(ci, Vector2(r.position.x + 7.0, r.get_center().y), sr, tint.lightened(0.35), 0.6 + float(seed_i))
	screw(ci, Vector2(r.end.x - 7.0, r.get_center().y), sr, tint.lightened(0.35), 2.1 + float(seed_i))


## Gold frame: thick bevelled gold border in bands (light, base, dark, light) around a dark centre.
func _gold_frame(ci: RID, r: Rect2) -> void:
	var c: float = minf(chamfer, minf(r.size.x, r.size.y) * 0.3)
	if shadow > 0.0:
		RenderingServer.canvas_item_add_polygon(ci, _chamfer_poly(Rect2(r.position + Vector2(1, shadow), r.size), c), PackedColorArray([Color(0, 0, 0, 0.5)]))
	var outer: PackedVector2Array = _chamfer_poly(r, c)
	_vgrad(ci, outer, KitPalette.GOLD_LIGHT, KitPalette.GOLD_DARK, r)
	var mid: PackedVector2Array = _chamfer_poly(r.grow(-2.0), maxf(c - 1.0, 1.0))
	_vgrad(ci, mid, accent, accent.darkened(0.45), r)
	var lip: PackedVector2Array = _chamfer_poly(r.grow(-5.0), maxf(c - 3.0, 1.0))
	_vgrad(ci, lip, KitPalette.GOLD_DARK, KitPalette.GOLD_LIGHT, r)
	var centre: PackedVector2Array = _chamfer_poly(r.grow(-6.5), maxf(c - 4.0, 1.0))
	_vgrad(ci, centre, tint.lightened(0.06), tint.darkened(0.3), r)
	_bevel(ci, outer, Color(1, 1, 1, 0.55), Color(0, 0, 0, 0.5), 1.0)
	if lit > 0.0:
		RenderingServer.canvas_item_add_polyline(ci, outer + PackedVector2Array([outer[0]]), PackedColorArray([Color(accent, 0.35 * lit)]), 4.0, true)


## Title band: lacquer band with a double gold rim and folded tabs at both ends.
func _band(ci: RID, r: Rect2) -> void:
	var tab: float = minf(16.0, r.size.x * 0.1)
	var tl := PackedVector2Array([r.position + Vector2(-2, 6), r.position + Vector2(tab + 2, 6), Vector2(r.position.x + tab + 2, r.end.y + 3), Vector2(r.position.x - 2, r.end.y + 3), Vector2(r.position.x + 6, r.position.y + r.size.y * 0.5 + 4.5)])
	var tr2 := PackedVector2Array()
	for p in tl:
		tr2.append(Vector2(r.position.x + r.end.x - p.x, p.y))
	tr2.reverse()
	for t in [tl, tr2]:
		RenderingServer.canvas_item_add_polygon(ci, t, PackedColorArray([tint.darkened(0.45)]))
	var body := PackedVector2Array([r.position + Vector2(tab * 0.5, 0), Vector2(r.end.x - tab * 0.5, r.position.y), Vector2(r.end.x - tab * 0.5, r.end.y), Vector2(r.position.x + tab * 0.5, r.end.y)])
	RenderingServer.canvas_item_add_polygon(ci, PackedVector2Array([body[0] + Vector2(2, 4), body[1] + Vector2(2, 4), body[2] + Vector2(2, 4), body[3] + Vector2(2, 4)]), PackedColorArray([Color(0, 0, 0, 0.45)]))
	_vgrad(ci, body, tint.lightened(0.12), tint.darkened(0.3), r)
	RenderingServer.canvas_item_add_rect(ci, Rect2(body[0] + Vector2(0, 2), Vector2(body[1].x - body[0].x, 2)), accent)
	RenderingServer.canvas_item_add_rect(ci, Rect2(body[3] - Vector2(0, 4), Vector2(body[1].x - body[0].x, 2)), accent.darkened(0.25))
	RenderingServer.canvas_item_add_rect(ci, Rect2(body[0] + Vector2(0, 5), Vector2(body[1].x - body[0].x, 1)), Color(accent, 0.45))
	RenderingServer.canvas_item_add_rect(ci, Rect2(body[3] - Vector2(0, 7), Vector2(body[1].x - body[0].x, 1)), Color(accent, 0.35))
	RenderingServer.canvas_item_add_rect(ci, Rect2(body[0] + Vector2(0, 7), Vector2(body[1].x - body[0].x, r.size.y * 0.22)), Color(1, 1, 1, 0.06))   # lacquer gloss


## Chunky panel key: a top face over a darker skirt; pressed = the face sinks; focus = gold ring; lit = lighter.
func _keycap(ci: RID, r: Rect2) -> void:
	var sink: float = KEY_DEPTH - 1.0 if pressed else 0.0
	var skirt := Rect2(r.position + Vector2(0, 2), r.size - Vector2(0, 2))
	RenderingServer.canvas_item_add_polygon(ci, _chamfer_poly(Rect2(skirt.position + Vector2(1, 3), skirt.size), 6.0), PackedColorArray([Color(0, 0, 0, 0.5)]))
	_vgrad(ci, _chamfer_poly(skirt, 6.0), tint.darkened(0.45), tint.darkened(0.65), skirt)
	var face := Rect2(r.position + Vector2(2, sink), Vector2(r.size.x - 4, r.size.y - KEY_DEPTH - 2))
	var fpoly: PackedVector2Array = _chamfer_poly(face, 5.0)
	var top: Color = tint.lightened(0.18 + 0.12 * lit)
	_vgrad(ci, fpoly, top, tint.lerp(top, 0.2 * lit), face)
	_bevel(ci, fpoly, Color(1, 1, 1, 0.28 + 0.15 * lit), Color(0, 0, 0, 0.45), 1.2)
	RenderingServer.canvas_item_add_rect(ci, Rect2(face.position + Vector2(5, 2), Vector2(face.size.x - 10, 2)), Color(1, 1, 1, 0.08))
	if focus_ring:
		_outline(ci, _chamfer_poly(r.grow(2.0), 7.0), accent, 2.0)


## Neon tube outline on a dark backing: halo layers grow with `lit`; unlit = grey dead tube.
func _neon(ci: RID, r: Rect2) -> void:
	var rr: Rect2 = r.grow(-3.0)
	var back: PackedVector2Array = _chamfer_poly(r, 8.0)
	RenderingServer.canvas_item_add_polygon(ci, back, PackedColorArray([Color(0.05, 0.02, 0.06, 0.88)]))
	_bevel(ci, back, Color(1, 1, 1, 0.08), Color(0, 0, 0, 0.6), 1.0)
	var tube: PackedVector2Array = _chamfer_poly(rr.grow(-3.0), 6.0)
	tube.append(tube[0])
	var k: float = clampf(lit, 0.0, 1.0)
	if k > 0.0:
		for layer in [[11.0, 0.08], [7.0, 0.16], [4.0, 0.4]]:
			RenderingServer.canvas_item_add_polyline(ci, tube, PackedColorArray([Color(accent, float(layer[1]) * k)]), float(layer[0]), true)
	var dead: Color = Color(0.32, 0.25, 0.3)
	RenderingServer.canvas_item_add_polyline(ci, tube, PackedColorArray([dead.lerp(accent, k)]), 2.4, true)
	RenderingServer.canvas_item_add_polyline(ci, tube, PackedColorArray([Color(KitPalette.NEON_CORE, 0.9 * k)]), 1.0, true)
	if focus_ring:
		_outline(ci, _chamfer_poly(r.grow(1.0), 9.0), KitPalette.GOLD, 1.6)


## Lacquered wood (like the menu plates): dark gloss, faint grain, gold frame.
func _lacquer(ci: RID, r: Rect2) -> void:
	RenderingServer.canvas_item_add_rect(ci, Rect2(r.position + Vector2(1, 3), r.size), Color(0, 0, 0, 0.45))
	var poly: PackedVector2Array = _chamfer_poly(r, 3.0)
	_vgrad(ci, poly, tint.lightened(0.1), tint.darkened(0.25), r)
	var y: float = r.position.y + 3.0
	var i: int = 0
	while y < r.end.y - 2.0:
		RenderingServer.canvas_item_add_line(ci, Vector2(r.position.x + 3, y), Vector2(r.end.x - 3, y + 1.5 * sin(float(i) + float(seed_i))), Color(KitPalette.WOOD_LIGHT, 0.12), 1.0)
		y += 4.0
		i += 1
	RenderingServer.canvas_item_add_rect(ci, Rect2(r.position + Vector2(3, 2), Vector2(r.size.x - 6, r.size.y * 0.3)), Color(1, 1, 1, 0.05))
	_outline(ci, poly, accent, 2.0)
