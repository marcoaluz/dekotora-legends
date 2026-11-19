extends RefCounted
## T-479: ornaments B — shapes placed by position + direction: flame, ghost flame, sakura petal, camellia, maple leaf,
## lightning bolt, festival lantern, folding fan, mountain, stopped clock, fang, lotus, spark, speed line, neon tube.
## All drawn by us (no copy of existing art).

const A := preload("res://tools_dev/boss_frames/orn_a.gd")


static func _perp(v: Vector2) -> Vector2:
	return Vector2(-v.y, v.x)


static func _c(p: Vector2) -> String:
	return "%s %s" % [String.num(p.x, 1), String.num(p.y, 1)]


## Flame tongue from base p towards dir (height h, width w), leaning sideways; layers outer/mid/core.
static func flame_d(p: Vector2, dir: Vector2, h: float, w: float, lean: float = 0.25) -> String:
	var s: Vector2 = _perp(dir)
	var tip: Vector2 = p + dir * h + s * lean * h
	var bl: Vector2 = p - s * w * 0.5
	var br: Vector2 = p + s * w * 0.5
	return "M%s C%s %s %s C%s %s %s Q%s %s Z" % [_c(bl), _c(bl + dir * h * 0.45 - s * w * 0.15), _c(tip - dir * h * 0.35 - s * w * 0.05),
		_c(tip), _c(tip - dir * h * 0.3 + s * w * 0.35), _c(br + dir * h * 0.5 + s * w * 0.2), _c(br), _c(p - dir * w * 0.35), _c(bl)]


static func flame(doc, p: Vector2, dir: Vector2, h: float, w: float, cols: Array, lean: float = 0.25) -> void:
	doc.path(flame_d(p, dir, h, w, lean), cols[0])
	doc.path(flame_d(p + dir * h * 0.05, dir, h * 0.68, w * 0.62, lean * 1.1), cols[1])
	if cols.size() > 2:
		doc.path(flame_d(p + dir * h * 0.08, dir, h * 0.38, w * 0.32, lean * 1.2), cols[2])


## Ghost flame (onibi): a ball with a flame tail going up.
static func onibi(doc, p: Vector2, s: float, cols: Array, lean: float = 0.3) -> void:
	var up := Vector2(lean * 0.4, -1.0).normalized()
	doc.circle(p, s * 0.95, cols[0], 'opacity="0.35"')
	flame(doc, p + Vector2(0, s * 0.35), up, s * 2.6, s * 1.5, cols, lean)
	doc.circle(p + Vector2(0, s * 0.1), s * 0.55, cols[0])
	doc.circle(p, s * 0.32, cols[cols.size() - 1])


## Sakura petal (notched tip) at p pointing at angle a (radians).
static func petal_d(p: Vector2, a: float, s: float) -> String:
	var d := Vector2.from_angle(a)
	var n: Vector2 = _perp(d)
	var tip: Vector2 = p + d * s
	return "M%s C%s %s %s L%s L%s C%s %s %s Z" % [_c(p), _c(p + d * s * 0.3 - n * s * 0.55), _c(tip - d * s * 0.2 - n * s * 0.45), _c(tip - n * s * 0.18),
		_c(tip - d * s * 0.16), _c(tip + n * s * 0.18), _c(tip - d * s * 0.2 + n * s * 0.45), _c(p + d * s * 0.3 + n * s * 0.55), _c(p)]


static func sakura(doc, c: Vector2, s: float, rot: float, fill: String, edge: String, centre: String) -> void:
	for i in 5:
		doc.path(petal_d(c, rot + TAU * i / 5.0, s), fill, 'stroke="%s" stroke-width="0.9"' % edge)
	doc.circle(c, s * 0.18, centre)


## Camellia: five round petals, an inner ring and the gold stamens.
static func camellia(doc, c: Vector2, s: float, rot: float, petal: String, shade: String, gold: String) -> void:
	for i in 5:
		var a: float = rot + TAU * i / 5.0
		doc.circle(c + Vector2.from_angle(a) * s * 0.48, s * 0.5, petal, 'stroke="%s" stroke-width="1.1"' % shade)
	for i in 5:
		var a2: float = rot + TAU * (i + 0.5) / 5.0
		doc.circle(c + Vector2.from_angle(a2) * s * 0.26, s * 0.3, shade, 'opacity="0.55"')
	doc.circle(c, s * 0.26, gold)
	for i in 8:
		doc.circle(c + Vector2.from_angle(TAU * i / 8.0) * s * 0.17, s * 0.06, A.GOLD_L)


## Maple leaf (momiji): five pointed lobes, veins, stem.
static func momiji(doc, c: Vector2, s: float, rot: float, fill: String, vein: String) -> void:
	var pts := PackedVector2Array()
	for i in 90:
		var th: float = TAU * i / 90.0
		var lobe: float = pow(absf(cos(2.5 * th)), 3.0)
		var saw: float = 0.06 * (1.0 if i % 3 == 0 else 0.0)
		var r: float = s * (0.32 + 0.68 * lobe + saw * lobe)
		pts.append(c + Vector2.from_angle(th + rot - PI * 0.5) * r)
	doc.poly(pts, fill, 'stroke="%s" stroke-width="0.7" stroke-opacity="0.8"' % vein)
	for i in 5:
		var a: float = rot - PI * 0.5 + TAU * i / 5.0
		doc.stroke("M%s L%s" % [_c(c), _c(c + Vector2.from_angle(a) * s * 0.8)], vein, 0.8, 0.8)
	doc.stroke("M%s L%s" % [_c(c), _c(c + Vector2.from_angle(rot + PI * 0.5) * s * 0.75)], vein, 1.2, 0.9)


## Lightning bolt from p along dir, length l.
static func bolt(doc, p: Vector2, dir: Vector2, l: float, w: float, fill: String, core: String) -> void:
	var s: Vector2 = _perp(dir)
	var pts := PackedVector2Array([p, p + dir * l * 0.42 + s * w, p + dir * l * 0.38 + s * w * 0.15, p + dir * l, p + dir * l * 0.55 - s * w * 0.9,
		p + dir * l * 0.6 - s * w * 0.1])
	doc.poly(pts, fill, 'stroke="%s" stroke-width="1" stroke-linejoin="round"' % A.NIGHT)
	doc.stroke("M%s L%s L%s" % [_c(p + dir * l * 0.08), _c(p + dir * l * 0.42 + s * w * 0.45), _c(p + dir * l * 0.9)], core, 1.2, 0.9)


## Festival paper lantern (chouchin): red body with ribs, black caps, cord. `lit_layer` = only the inner light (glow file).
static func lantern(doc, top: Vector2, s: float, body: String, lit_layer: bool = false) -> void:
	var c: Vector2 = top + Vector2(0, s * 0.95)
	if lit_layer:
		doc.ellipse(c, s * 0.62, s * 0.78, 0.0, A.AMBER, 'opacity="0.35"')
		doc.ellipse(c, s * 0.36, s * 0.52, 0.0, A.GOLD_L, 'opacity="0.75"')
		return
	doc.stroke("M%s L%s" % [_c(top - Vector2(0, s * 0.4)), _c(top)], A.NIGHT, 1.4)
	doc.ellipse(c, s * 0.46, s * 0.62, 0.0, body, 'stroke="%s" stroke-width="1"' % A.WINE)
	for k in 5:
		var y: float = -s * 0.44 + k * s * 0.22
		var half: float = s * 0.46 * sqrt(maxf(0.0, 1.0 - pow(y / (s * 0.62), 2.0)))
		doc.stroke("M%s L%s" % [_c(c + Vector2(-half, y)), _c(c + Vector2(half, y))], A.WINE, 0.9, 0.85)
	doc.ellipse(c + Vector2(-s * 0.12, -s * 0.15), s * 0.1, s * 0.3, 0.0, A.GOLD_L, 'opacity="0.35"')
	doc.path("M%s h%s v%s h%s Z" % [_c(c + Vector2(-s * 0.26, -s * 0.66)), String.num(s * 0.52, 1), String.num(s * 0.12, 1), String.num(-s * 0.52, 1)], A.NIGHT)
	doc.path("M%s h%s v%s h%s Z" % [_c(c + Vector2(-s * 0.26, s * 0.55)), String.num(s * 0.52, 1), String.num(s * 0.12, 1), String.num(-s * 0.52, 1)], A.NIGHT)
	doc.stroke("M%s l0 %s" % [_c(c + Vector2(0, s * 0.67)), String.num(s * 0.3, 1)], A.STAMP, 1.6)


## Folding fan (sensu) opening upwards from pivot p, radius r, half-angle span (radians).
static func fan(doc, p: Vector2, r: float, span: float, face: String, rib: String, edge: String) -> void:
	var pts := PackedVector2Array([p])
	for i in 25:
		var a: float = -PI * 0.5 - span + 2.0 * span * i / 24.0
		pts.append(p + Vector2.from_angle(a) * r)
	doc.poly(pts, face, 'stroke="%s" stroke-width="1.2"' % A.NIGHT)
	var band := PackedVector2Array()
	for i in 25:
		band.append(p + Vector2.from_angle(-PI * 0.5 - span + 2.0 * span * i / 24.0) * r)
	for i in range(24, -1, -1):
		band.append(p + Vector2.from_angle(-PI * 0.5 - span + 2.0 * span * i / 24.0) * r * 0.82)
	doc.poly(band, edge)
	for i in 11:
		var a2: float = -PI * 0.5 - span + 2.0 * span * i / 10.0
		doc.stroke("M%s L%s" % [_c(p + Vector2.from_angle(a2) * r * 0.18), _c(p + Vector2.from_angle(a2) * r * 0.98)], rib, 0.9, 0.9)
	A.rivet(doc, p, r * 0.08, "brass")


## Mountain silhouette (three peaks, the middle one tallest) standing on base y at centre x.
static func mountain(doc, c: Vector2, w: float, h: float, body: String, snow: String, rim: String = "") -> void:
	var pts := PackedVector2Array([c + Vector2(-w * 0.5, 0), c + Vector2(-w * 0.3, -h * 0.55), c + Vector2(-w * 0.2, -h * 0.45),
		c + Vector2(0, -h), c + Vector2(w * 0.2, -h * 0.5), c + Vector2(w * 0.3, -h * 0.6), c + Vector2(w * 0.5, 0)])
	doc.poly(pts, body, ('stroke="%s" stroke-width="1.6" stroke-linejoin="round"' % rim) if rim != "" else "")
	doc.poly(PackedVector2Array([c + Vector2(-w * 0.09, -h * 0.72), c + Vector2(0, -h), c + Vector2(w * 0.09, -h * 0.75),
		c + Vector2(w * 0.04, -h * 0.68), c + Vector2(0, -h * 0.76), c + Vector2(-w * 0.04, -h * 0.68)]), snow)


## Clock stopped at a fixed time (hands at 11:52), cracked glass.
static func clock(doc, c: Vector2, r: float, face: String, ring_col: String, hand: String) -> void:
	doc.circle(c + Vector2(0, 2), r + 4.0, A.NIGHT, 'opacity="0.6"')
	doc.circle(c, r + 3.0, ring_col)
	doc.circle(c, r, face)
	for i in 12:
		var a: float = TAU * i / 12.0
		var l: float = r * (0.2 if i % 3 == 0 else 0.11)
		doc.stroke("M%s L%s" % [_c(c + Vector2(sin(a), -cos(a)) * (r - 3.0)), _c(c + Vector2(sin(a), -cos(a)) * (r - 3.0 - l))], ring_col, 1.6 if i % 3 == 0 else 1.0)
	var hm: float = TAU * (11.0 + 52.0 / 60.0) / 12.0
	var mm: float = TAU * 52.0 / 60.0
	doc.stroke("M%s L%s" % [_c(c), _c(c + Vector2(sin(hm), -cos(hm)) * r * 0.5)], hand, 2.6)
	doc.stroke("M%s L%s" % [_c(c), _c(c + Vector2(sin(mm), -cos(mm)) * r * 0.78)], hand, 1.6)
	doc.circle(c, 2.4, hand)
	doc.stroke("M%s L%s L%s L%s" % [_c(c + Vector2(r * 0.15, -r * 0.85)), _c(c + Vector2(r * 0.32, -r * 0.35)), _c(c + Vector2(r * 0.18, r * 0.05)),
		_c(c + Vector2(r * 0.55, r * 0.5))], A.CHROME, 0.8, 0.7)


## Curved fang from base p pointing along dir.
static func fang(doc, p: Vector2, dir: Vector2, l: float, w: float, curl: float, fill: String, shade: String) -> void:
	var s: Vector2 = _perp(dir)
	var tip: Vector2 = p + dir * l + s * curl * l
	doc.path("M%s Q%s %s Q%s %s Z" % [_c(p - s * w * 0.5), _c(p + dir * l * 0.55 - s * w * 0.35), _c(tip), _c(p + dir * l * 0.5 + s * w * 0.55), _c(p + s * w * 0.5)],
		fill, 'stroke="%s" stroke-width="1"' % A.NIGHT)
	doc.path("M%s Q%s %s Z" % [_c(p + s * w * 0.1), _c(p + dir * l * 0.5 + s * w * 0.4), _c(tip)], shade, 'opacity="0.6"')


## Lotus of pointed petals fanned upwards from base p (crimson lotus: guren).
static func lotus(doc, p: Vector2, s: float, petal: String, edge: String, inner: String) -> void:
	for i in 7:
		var k: float = float(i - 3) / 3.0
		var a: float = -PI * 0.5 + k * 1.1
		var tip: Vector2 = p + Vector2.from_angle(a) * s * (1.0 - absf(k) * 0.25)
		var side: Vector2 = _perp(Vector2.from_angle(a)) * s * 0.22
		doc.path("M%s Q%s %s Q%s %s Z" % [_c(p), _c(p.lerp(tip, 0.5) - side), _c(tip), _c(p.lerp(tip, 0.5) + side), _c(p)],
			petal if absf(k) > 0.4 else inner, 'stroke="%s" stroke-width="1.1"' % edge)


## Four-point spark (also the fx sprite of sparks/embers).
static func spark(doc, c: Vector2, s: float, fill: String, core: String) -> void:
	var pts := PackedVector2Array()
	for i in 8:
		var r: float = s if i % 2 == 0 else s * 0.22
		pts.append(c + Vector2.from_angle(TAU * i / 8.0 - PI * 0.5) * r)
	doc.poly(pts, fill)
	doc.circle(c, s * 0.2, core)


## Tapered speed line from p along tangent dir.
static func speed_line(doc, p: Vector2, dir: Vector2, l: float, w: float, col: String, opacity: float = 1.0) -> void:
	var s: Vector2 = _perp(dir)
	doc.poly(PackedVector2Array([p - s * w * 0.5, p + dir * l, p + s * w * 0.5, p - dir * w * 0.4]), col, 'opacity="%s"' % String.num(opacity, 2))


## Neon tube on a path: halo layers (no blur) + tube + light core.
static func neon(doc, d: String, col: String, core: String, w: float) -> void:
	doc.stroke(d, col, w * 3.4, 0.12)
	doc.stroke(d, col, w * 2.0, 0.3)
	doc.stroke(d, col, w)
	doc.stroke(d, core, w * 0.38, 0.95)
