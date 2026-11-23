class_name FleetPlatform
extends Control
## T-493: the drawing of one truck slot in the garage (the platform of the shed seen from the front). The 3 states the
## Marco asked for (docs/LOJA_PROPOSTA.md, "Estados da vaga"), never by colour alone:
##   BLOCKED       a tarp over the platform, two chains crossing it and a padlock (gem slot: a cyan gem mark; VIP slot:
##                 a gold VIP seal)
##   FREE          the platform EMPTY, hazard stripes on the rim and a "+" asking for a truck
##   OCCUPIED      the truck (its miniature) standing on the platform
##   LOCKED_TRUCK  the truck dimmed, with the chains and the padlock over it (the VIP slot ended)
## Colours only from KitPalette; a static drawing (nothing blinks: "Reduzir efeitos" has nothing to turn off).

var state: String = TruckFleet.BLOCKED
var kind: String = TruckFleet.KIND_GEM
var thumb: Texture2D = null


static func make(st: String, slot_kind: String, tex: Texture2D, h: float) -> FleetPlatform:
	var p := FleetPlatform.new()
	p.name = "Platform"
	p.state = st
	p.kind = slot_kind
	p.thumb = tex
	p.custom_minimum_size = Vector2(0, h)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 8.0 or h < 8.0:
		return
	var c := Vector2(w * 0.5, h * 0.80)
	var rx: float = w * 0.46
	var ry: float = maxf(4.0, h * 0.13)
	_platform(c, rx, ry)
	match state:
		TruckFleet.FREE:
			_free_mark(c, rx, ry, h)
		TruckFleet.OCCUPIED:
			_truck(w, h, false)
		TruckFleet.LOCKED_TRUCK:
			_truck(w, h, true)
			_chains(w, h)
			_padlock(Vector2(w * 0.5, h * 0.48), minf(w, h) * 0.13)
		_:
			_tarp(c, rx, ry, w, h)
			_chains(w, h)
			if kind == TruckFleet.KIND_VIP:
				_vip_seal(Vector2(w * 0.5, h * 0.44), minf(w, h) * 0.2)
				_padlock(Vector2(w * 0.5 + minf(w, h) * 0.24, h * 0.6), minf(w, h) * 0.09)
			else:
				_padlock(Vector2(w * 0.5, h * 0.46), minf(w, h) * 0.13)
				if kind == TruckFleet.KIND_GEM:
					_gem(Vector2(w * 0.14, h * 0.2), minf(w, h) * 0.08)


func _ellipse(c: Vector2, rx: float, ry: float, n: int = 28) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n:
		var a: float = TAU * float(i) / float(n)
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	return pts


## Turntable: dark rim band, steel top, a lighter edge line (chrome = dark + light side by side).
func _platform(c: Vector2, rx: float, ry: float) -> void:
	draw_colored_polygon(_ellipse(c + Vector2(0, ry * 0.55), rx, ry), KitPalette.NIGHT)
	draw_colored_polygon(_ellipse(c, rx, ry), KitPalette.STEEL_DARK.lightened(0.12))
	var rim: PackedVector2Array = _ellipse(c, rx, ry)
	rim.append(rim[0])
	draw_polyline(rim, KitPalette.STEEL, 1.0, true)
	draw_polyline(_ellipse(c, rx * 0.62, ry * 0.62) + PackedVector2Array([c + Vector2(rx * 0.62, 0)]),
			KitPalette.STEEL_DARK.lightened(0.3), 1.0, true)


## Free slot: hazard stripes around the rim and a "+" in amber LED.
func _free_mark(c: Vector2, rx: float, ry: float, h: float) -> void:
	var n: int = 24
	for i in n:
		if i % 2 == 1:
			continue
		var a0: float = TAU * float(i) / float(n)
		var a1: float = TAU * float(i + 1) / float(n)
		draw_line(c + Vector2(cos(a0) * rx, sin(a0) * ry), c + Vector2(cos(a1) * rx, sin(a1) * ry), KitPalette.GOLD, 2.0, true)
	var pc := Vector2(c.x, h * 0.42)
	var r: float = minf(rx, h) * 0.22
	draw_arc(pc, r, 0.0, TAU, 32, KitPalette.LED_AMBER, 1.5, true)
	draw_line(pc - Vector2(r * 0.55, 0), pc + Vector2(r * 0.55, 0), KitPalette.LED_AMBER, 2.0, true)
	draw_line(pc - Vector2(0, r * 0.55), pc + Vector2(0, r * 0.55), KitPalette.LED_AMBER, 2.0, true)


func _truck(w: float, h: float, dim: bool) -> void:
	if thumb == null:
		return
	var box := Rect2(Vector2(w * 0.04, 0.0), Vector2(w * 0.92, h * 0.86))
	var ts: Vector2 = thumb.get_size()
	var k: float = minf(box.size.x / ts.x, box.size.y / ts.y)
	var sz: Vector2 = ts * k
	var r := Rect2(Vector2(box.position.x + (box.size.x - sz.x) * 0.5, box.end.y - sz.y), sz)
	draw_texture_rect(thumb, r, false, Color(0.45, 0.47, 0.55, 0.85) if dim else Color.WHITE)


## Tarp over the platform: a lumpy canvas mound with folds (something blocking the space).
func _tarp(c: Vector2, rx: float, ry: float, w: float, h: float) -> void:
	var top: float = h * 0.16
	var pts := PackedVector2Array([
		c + Vector2(-rx * 1.02, ry * 0.2), Vector2(w * 0.1, h * 0.5), Vector2(w * 0.2, top + h * 0.06),
		Vector2(w * 0.38, top), Vector2(w * 0.55, top + h * 0.04), Vector2(w * 0.72, top - h * 0.01),
		Vector2(w * 0.86, top + h * 0.1), Vector2(w * 0.92, h * 0.52), c + Vector2(rx * 1.02, ry * 0.2),
		c + Vector2(rx * 0.6, ry * 1.1), c + Vector2(0, ry * 1.25), c + Vector2(-rx * 0.6, ry * 1.1)])
	draw_colored_polygon(pts, KitPalette.NAVY_LIGHT)
	var edge: PackedVector2Array = pts.duplicate()
	edge.append(pts[0])
	draw_polyline(edge, KitPalette.NIGHT, 1.0, true)
	var fold: Color = KitPalette.NAVY_LIGHT.lightened(0.25)
	draw_line(Vector2(w * 0.38, top + 2.0), Vector2(w * 0.3, h * 0.8), fold, 1.0, true)
	draw_line(Vector2(w * 0.55, top + h * 0.05), Vector2(w * 0.6, h * 0.86), fold, 1.0, true)
	draw_line(Vector2(w * 0.72, top + 2.0), Vector2(w * 0.8, h * 0.72), KitPalette.NIGHT.lightened(0.15), 1.0, true)


## Two chains crossing the platform (links = small rings, steel with a light side).
func _chains(w: float, h: float) -> void:
	_chain(Vector2(w * 0.08, h * 0.18), Vector2(w * 0.92, h * 0.86))
	_chain(Vector2(w * 0.92, h * 0.18), Vector2(w * 0.08, h * 0.86))


func _chain(a: Vector2, b: Vector2) -> void:
	var d: Vector2 = b - a
	var n: int = maxi(4, int(d.length() / 7.0))
	for i in n + 1:
		var p: Vector2 = a + d * (float(i) / float(n))
		var r: float = 3.0 if i % 2 == 0 else 2.2
		draw_arc(p, r, 0.0, TAU, 12, KitPalette.STEEL, 1.6, true)
		draw_arc(p, r, PI * 1.1, PI * 1.6, 6, KitPalette.CHROME, 1.0, true)


func _padlock(c: Vector2, s: float) -> void:
	draw_arc(c - Vector2(0, s * 0.55), s * 0.55, PI, TAU, 16, KitPalette.CHROME, maxf(1.5, s * 0.22), true)
	var body := Rect2(c - Vector2(s * 0.85, s * 0.5), Vector2(s * 1.7, s * 1.35))
	draw_rect(body, KitPalette.GOLD_DARK)
	draw_rect(body.grow(-1.0), KitPalette.GOLD)
	draw_rect(Rect2(body.position + Vector2(1, 1), Vector2(body.size.x - 2, maxf(1.0, s * 0.25))), KitPalette.GOLD_LIGHT)
	draw_circle(c + Vector2(0, s * 0.1), maxf(1.2, s * 0.2), KitPalette.NIGHT)
	draw_line(c + Vector2(0, s * 0.1), c + Vector2(0, s * 0.55), KitPalette.NIGHT, maxf(1.0, s * 0.14))


func _vip_seal(c: Vector2, r: float) -> void:
	draw_circle(c, r + 1.5, KitPalette.GOLD_DARK)
	draw_circle(c, r, KitPalette.GOLD)
	draw_arc(c, r * 0.82, 0.0, TAU, 28, KitPalette.GOLD_DARK, 1.0, true)
	var f: Font = KitPalette.display(true)
	var px: int = maxi(8, int(r * 0.85))
	var tw: float = f.get_string_size("VIP", HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	draw_string(f, c + Vector2(-tw * 0.5, px * 0.36), "VIP", HORIZONTAL_ALIGNMENT_LEFT, -1, px, KitPalette.LACQUER)


## Gem mark (the gem slots): a small cut diamond in cyan with a light facet.
func _gem(c: Vector2, s: float) -> void:
	var pts := PackedVector2Array([c + Vector2(-s, -s * 0.3), c + Vector2(-s * 0.5, -s * 0.8), c + Vector2(s * 0.5, -s * 0.8),
		c + Vector2(s, -s * 0.3), c + Vector2(0, s)])
	draw_colored_polygon(pts, KitPalette.CYAN)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-s * 0.5, -s * 0.8), c + Vector2(0, -s * 0.8), c + Vector2(-s * 0.3, -s * 0.3),
		c + Vector2(-s, -s * 0.3)]), KitPalette.CYAN.lightened(0.55))
	var e: PackedVector2Array = pts.duplicate()
	e.append(pts[0])
	draw_polyline(e, KitPalette.NIGHT, 1.0, true)
