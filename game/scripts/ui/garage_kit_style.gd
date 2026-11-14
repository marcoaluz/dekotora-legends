class_name GarageKitStyle
extends KitStyle
## T-333: the kit materials (KitStyle) with the extras the GARAGE needs, drawn on top of the base material:
##  - `led`: a small panel lamp in the corner of a KEYCAP (lit = this key is the chosen one: tab, camera view, light
##    pattern, horn...) or of a GLASS card (green = installed on the truck);
##  - `ring`: a chamfered outline around a GLASS card / KEYCAP (gold = the item shown on the sheet);
##  - `paint`: a paint chip (sample of lacquer) instead of the base material: the colour with a gloss band and a bevel,
##    `paint2` = a stripe of the second colour (L/R decoration colours), `glow` = a lamp lens glowing in that colour
##    (LED/neon colours of a part);
##  - `clip`: a steel binder clip holding a PAPER tag to the plate (the price tag of the sheet).
## Nothing is redrawn every frame: the owner redraws only on resize/hover/state change (like every KitStyle).

var led: Color = Color(0, 0, 0, 0)      # alpha 0 = no lamp
var led_on: bool = false
var ring: Color = Color(0, 0, 0, 0)     # alpha 0 = no ring
var paint: Color = Color(0, 0, 0, 0)    # alpha 0 = base material
var paint2: Color = Color(0, 0, 0, 0)
var glow: Color = Color(0, 0, 0, 0)
var clip: bool = false
var neon: Color = Color(0, 0, 0, 0)     # T-382: neon frame of a RARE part card (alpha 0 = none): halo + bright tube


static func of(k: KitStyle.Kind, tint_: Color = KitPalette.STEEL_DARK, accent_: Color = KitPalette.GOLD) -> GarageKitStyle:
	var s := GarageKitStyle.new()
	s.tint = tint_
	s.accent = accent_
	s.kind = k
	return s


## Same box with its own margins (KitStyle margins are made for big panels; the garage keys are compact).
func pad(l: float, t: float, r: float, b: float) -> GarageKitStyle:
	content_margin_left = l
	content_margin_top = t
	content_margin_right = r
	content_margin_bottom = b
	return self


func _draw(ci: RID, rect: Rect2) -> void:
	if rect.size.x < 4.0 or rect.size.y < 4.0:
		return
	if paint.a > 0.0 or glow.a > 0.0:
		_chip(ci, rect)
	else:
		super._draw(ci, rect)
	if clip and kind == Kind.PAPER:
		_clip(ci, rect)
	if neon.a > 0.0:                                  # T-382: rare part: neon tube around the card (under the gold ring)
		_outline(ci, _chamfer_poly(rect.grow(2.0), 6.0), Color(neon, 0.22), 5.0)
		_outline(ci, _chamfer_poly(rect.grow(1.0), 5.0), Color(neon, 0.55), 2.5)
		_outline(ci, _chamfer_poly(rect.grow(1.0), 5.0), neon.lerp(Color.WHITE, 0.55), 1.0)
	if ring.a > 0.0:
		_outline(ci, _chamfer_poly(rect.grow(1.0), 5.0), ring, 2.0)
		_outline(ci, _chamfer_poly(rect.grow(-2.0), 3.0), Color(ring, 0.25), 1.0)
	if led.a > 0.0:
		_led(ci, _led_pos(rect))


## Where the lamp sits: top-right corner of the key face (it sinks with the face) or of the card.
func _led_pos(r: Rect2) -> Vector2:
	if kind == Kind.KEYCAP:
		var sink: float = KEY_DEPTH - 1.0 if pressed else 0.0
		return Vector2(r.end.x - 8.0, r.position.y + sink + 7.0)
	return Vector2(r.end.x - 8.0, r.position.y + 8.0)


func _led(ci: RID, c: Vector2) -> void:
	var rad: float = 2.6
	RenderingServer.canvas_item_add_circle(ci, c, rad + 1.4, Color(0, 0, 0, 0.6), true)
	if led_on:
		RenderingServer.canvas_item_add_circle(ci, c, rad + 3.5, Color(led, 0.22), true)
		RenderingServer.canvas_item_add_circle(ci, c, rad, led, true)
		RenderingServer.canvas_item_add_circle(ci, c - Vector2(0.8, 0.9), rad * 0.4, Color(1, 1, 1, 0.75), true)
	else:                                             # apagada: lente escura (so um reflexo), sem cor
		RenderingServer.canvas_item_add_circle(ci, c, rad, KitPalette.NIGHT.lerp(led, 0.12), true)
		RenderingServer.canvas_item_add_circle(ci, c - Vector2(0.8, 0.9), rad * 0.35, Color(1, 1, 1, 0.12), true)


## Paint chip / lamp lens: rounded-off sample with a lacquer gloss band, a bevel and a dark rim.
func _chip(ci: RID, r: Rect2) -> void:
	var poly: PackedVector2Array = _chamfer_poly(r, 4.0)
	RenderingServer.canvas_item_add_polygon(ci, _chamfer_poly(Rect2(r.position + Vector2(1, 2), r.size), 4.0), PackedColorArray([Color(0, 0, 0, 0.5)]))
	if glow.a > 0.0:                                  # lamp: dark housing, coloured lens with a halo
		_vgrad(ci, poly, KitPalette.NIGHT.lightened(0.08), KitPalette.NIGHT, r)
		var c: Vector2 = r.get_center()
		var rad: float = minf(r.size.x, r.size.y) * 0.3
		RenderingServer.canvas_item_add_circle(ci, c, rad + 5.0, Color(glow, 0.18 if lit > 0.0 else 0.12), true)
		RenderingServer.canvas_item_add_circle(ci, c, rad + 2.0, Color(glow, 0.35), true)
		RenderingServer.canvas_item_add_circle(ci, c, rad, glow, true)
		RenderingServer.canvas_item_add_circle(ci, c - Vector2(rad * 0.35, rad * 0.4), rad * 0.32, Color(1, 1, 1, 0.55), true)
	else:
		_vgrad(ci, poly, paint.lightened(0.12 + 0.1 * lit), paint.darkened(0.18), r)
		if paint2.a > 0.0:                            # second colour as a stripe at the bottom (L/R decoration colours)
			RenderingServer.canvas_item_add_rect(ci, Rect2(r.position.x + 3.0, r.end.y - 9.0, r.size.x - 6.0, 6.0), paint2)
		RenderingServer.canvas_item_add_rect(ci, Rect2(r.position + Vector2(4, 3), Vector2(r.size.x - 8, maxf(r.size.y * 0.22, 2.0))), Color(1, 1, 1, 0.16))
	_bevel(ci, poly, Color(1, 1, 1, 0.35), Color(0, 0, 0, 0.55), 1.0)
	_outline(ci, poly, Color(0, 0, 0, 0.55), 1.0)


## Steel binder clip at the top centre of a paper tag (the jaws over the paper, the wire handles above it).
func _clip(ci: RID, r: Rect2) -> void:
	var cx: float = r.get_center().x
	var w: float = clampf(r.size.x * 0.22, 34.0, 56.0)
	var top: float = r.position.y - 7.0
	var jaw := PackedVector2Array([Vector2(cx - w * 0.5, top), Vector2(cx + w * 0.5, top),
		Vector2(cx + w * 0.42, top + 15.0), Vector2(cx - w * 0.42, top + 15.0)])
	RenderingServer.canvas_item_add_polygon(ci, _shift(jaw, Vector2(1.5, 3.0)), PackedColorArray([Color(0, 0, 0, 0.45)]))
	var loop := PackedVector2Array()                  # wire handle: one chrome loop folded back over the jaws
	for i in 13:
		var t: float = PI + PI * float(i) / 12.0
		loop.append(Vector2(cx + cos(t) * w * 0.3, top + 1.0 + sin(t) * 8.0))
	RenderingServer.canvas_item_add_polyline(ci, loop, PackedColorArray([KitPalette.STEEL.darkened(0.45)]), 2.6, true)
	RenderingServer.canvas_item_add_polyline(ci, loop, PackedColorArray([KitPalette.CHROME]), 1.1, true)
	_vgrad(ci, jaw, KitPalette.STEEL.lightened(0.15), KitPalette.STEEL_DARK, Rect2(Vector2(cx - w * 0.5, top), Vector2(w, 15.0)))
	_bevel(ci, jaw, Color(1, 1, 1, 0.55), Color(0, 0, 0, 0.6), 1.0)
	RenderingServer.canvas_item_add_line(ci, Vector2(cx - w * 0.38, top + 4.0), Vector2(cx + w * 0.38, top + 4.0), Color(1, 1, 1, 0.3), 1.0)


static func _shift(poly: PackedVector2Array, d: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in poly:
		out.append(p + d)
	return out
