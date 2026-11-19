extends RefCounted
## T-479: ornaments C — the big pieces: dragon around the window (irezumi style, our own drawing), oni mask, Daichi's own
## crest (wheel + wave, not any real group's emblem), art-deco sunburst and steps, wind trails, and the kanji glyph
## outline taken from the bundled NotoSansJP (TextServer contours -> SVG path).

const A := preload("res://tools_dev/boss_frames/orn_a.gd")
const B := preload("res://tools_dev/boss_frames/orn_b.gd")


static func _c(p: Vector2) -> String:
	return "%s %s" % [String.num(p.x, 1), String.num(p.y, 1)]


## Dragon body along the outline from t_head to t_tail (clockwise) at offset d: scales, dorsal fins on the outside, a
## head at t_head looking back (counter-clockwise), claws at `claws` (t values).
static func dragon(doc, sh, t_head: float, t_tail: float, d: float, w: float, claws: Array) -> void:
	var span: float = t_tail - t_head if t_tail > t_head else t_tail + 1.0 - t_head
	# dorsal fins first (under the body), on the outer side
	var nf: int = int(sh.perimeter(d) * span / 13.0)
	for i in range(2, nf):
		var u: float = float(i) / nf
		var dd: float = d + 5.0 * sin(u * 7.0 * TAU)
		var sm: Dictionary = sh.sample(t_head + span * u, dd)
		var ww: float = lerpf(w, w * 0.35, u)
		var base: Vector2 = sm["p"] + sm["n"] * ww * 0.4
		var tip: Vector2 = base + sm["n"] * ww * 0.55 + sm["tan"] * ww * 0.4
		doc.poly(PackedVector2Array([base - sm["tan"] * ww * 0.35, tip, base + sm["tan"] * ww * 0.3]), A.STAMP, 'stroke="%s" stroke-width="1"' % A.NIGHT)
	var body: PackedVector2Array = sh.strip(t_head, t_head + span, d, w, w * 0.35, 5.0, 7.0)
	doc.poly(body, A.NIGHT, 'stroke="%s" stroke-width="5" stroke-linejoin="round"' % A.NIGHT)
	var yr: Vector2 = sh.y_range(d)
	doc.poly(body, doc.lin(Vector2(0, yr.x), Vector2(0, yr.y), [[0.0, A.CHROME, 1.0], [0.5, A.STEEL, 1.0], [1.0, A.CHROME, 1.0]]),
		'stroke="%s" stroke-width="2" stroke-linejoin="round"' % A.NIGHT)
	# tail fin
	var te: Dictionary = sh.sample(t_head + span, d + 5.0 * sin(7.0 * TAU))
	B.flame(doc, te["p"], te["tan"], w * 1.1, w * 0.7, [A.STAMP, A.WINE_L], 0.35)
	# belly line on the inner side
	var belly := PackedVector2Array()
	for i in 120:
		var u2: float = float(i) / 119.0
		var sm2: Dictionary = sh.sample(t_head + span * u2, d + 5.0 * sin(u2 * 7.0 * TAU))
		belly.append(sm2["p"] - sm2["n"] * lerpf(w, w * 0.35, u2) * 0.3)
	doc.stroke(doc.poly_d(belly, false), A.GOLD_D, 2.0, 0.9)
	# scales: small arcs in rows
	var ns: int = int(sh.perimeter(d) * span / 6.0)
	for i in range(3, ns - 2):
		var u3: float = float(i) / ns
		var dd3: float = d + 5.0 * sin(u3 * 7.0 * TAU)
		var sm3: Dictionary = sh.sample(t_head + span * u3, dd3)
		var ww3: float = lerpf(w, w * 0.35, u3)
		for row in [-0.2, 0.05, 0.28]:
			var c: Vector2 = sm3["p"] + sm3["n"] * ww3 * row + sm3["tan"] * (2.5 if row == 0.05 else 0.0)
			var a0: Vector2 = c - sm3["n"] * ww3 * 0.12
			var a1: Vector2 = c + sm3["n"] * ww3 * 0.12
			doc.stroke("M%s Q%s %s" % [_c(a0), _c(c - sm3["tan"] * ww3 * 0.2), _c(a1)], A.STEEL_D, 1.3, 0.9)
	for t in claws:
		var u4: float = wrapf(float(t) - t_head, 0.0, 1.0) / span
		var sm4: Dictionary = sh.sample(float(t), d + 5.0 * sin(u4 * 7.0 * TAU))
		claw(doc, sm4["p"] - sm4["n"] * w * 0.35, -sm4["n"], sm4["tan"], w * 0.75)
	head(doc, sh.sample(t_head, d), w)


static func claw(doc, p: Vector2, out: Vector2, tan: Vector2, s: float) -> void:
	doc.stroke("M%s L%s" % [_c(p), _c(p + out * s * 0.35)], A.CHROME, s * 0.3)
	for k in [-1, 0, 1]:
		var base: Vector2 = p + out * s * 0.35 + tan * k * s * 0.18
		var tip: Vector2 = base + (out + tan * k * 0.6).normalized() * s * 0.45
		doc.path("M%s Q%s %s L%s Z" % [_c(base - tan * 2.0), _c(base + out * s * 0.3 + tan * k * 4.0), _c(tip), _c(base + tan * 2.0)], A.PAPER,
			'stroke="%s" stroke-width="1"' % A.NIGHT)


## Dragon head at the start of the body, facing counter-clockwise (against the tangent).
static func head(doc, sm: Dictionary, w: float) -> void:
	var f: Vector2 = -sm["tan"]                   # forward
	var n: Vector2 = sm["n"]                      # outward = top of the head
	var p: Vector2 = sm["p"]
	var s: float = w * 1.35
	var skull := PackedVector2Array([p - f * s * 0.2 + n * s * 0.5, p + f * s * 0.35 + n * s * 0.55, p + f * s * 0.95 + n * s * 0.3,
		p + f * s * 1.25 + n * s * 0.1, p + f * s * 1.2 - n * s * 0.05, p + f * s * 0.7 - n * s * 0.08, p + f * s * 0.2 - n * s * 0.35,
		p - f * s * 0.25 - n * s * 0.3])
	var jaw := PackedVector2Array([p + f * s * 0.15 - n * s * 0.2, p + f * s * 1.05 - n * s * 0.2, p + f * s * 1.1 - n * s * 0.42,
		p + f * s * 0.3 - n * s * 0.5])
	# mane behind the head
	for k in 5:
		var base: Vector2 = p - f * s * 0.15 + n * s * (0.45 - k * 0.2)
		B.flame(doc, base, (-f + n * (0.6 - k * 0.3)).normalized(), s * 0.75, s * 0.28, [A.STAMP, A.WINE_L], 0.3)
	doc.poly(jaw, A.CHROME, 'stroke="%s" stroke-width="2"' % A.NIGHT)
	for k in 4:
		var tb: Vector2 = p + f * s * (0.45 + k * 0.17) - n * s * 0.22
		doc.poly(PackedVector2Array([tb, tb + f * s * 0.06 + n * s * 0.12, tb + f * s * 0.12]), A.PAPER)
	doc.poly(skull, A.CHROME, 'stroke="%s" stroke-width="2.2" stroke-linejoin="round"' % A.NIGHT)
	doc.stroke("M%s Q%s %s" % [_c(p + f * s * 0.3 + n * s * 0.4), _c(p + f * s * 0.7 + n * s * 0.35), _c(p + f * s * 1.0 + n * s * 0.15)], A.STEEL, 1.4)
	# horn and eye
	doc.path("M%s Q%s %s L%s Z" % [_c(p + f * s * 0.1 + n * s * 0.5), _c(p - f * s * 0.3 + n * s * 1.0), _c(p - f * s * 0.65 + n * s * 0.95),
		_c(p + f * s * 0.3 + n * s * 0.52)], A.GOLD, 'stroke="%s" stroke-width="1.2"' % A.NIGHT)
	doc.ellipse(p + f * s * 0.55 + n * s * 0.3, s * 0.13, s * 0.08, rad_to_deg(f.angle()), A.GOLD, 'stroke="%s" stroke-width="1.2"' % A.NIGHT)
	doc.circle(p + f * s * 0.58 + n * s * 0.3, s * 0.04, A.NIGHT)
	# whiskers
	for k in [1, -1]:
		var w0: Vector2 = p + f * s * 1.15 + n * s * 0.05 * k
		doc.stroke("M%s C%s %s %s" % [_c(w0), _c(w0 + f * s * 0.5 + n * s * 0.4 * k), _c(w0 + f * s * 0.2 + n * s * 0.9 * k),
			_c(w0 - f * s * 0.4 + n * s * 1.0 * k)], A.CHROME, 1.6, 0.95)


## Oni mask centred at c (size s): red face, steel horns, gold eyes (eyes also drawn alone for the glow layer).
static func oni(doc, c: Vector2, s: float, eyes_only: bool = false) -> void:
	var eye_l: Vector2 = c + Vector2(-s * 0.22, -s * 0.05)
	var eye_r: Vector2 = c + Vector2(s * 0.22, -s * 0.05)
	if eyes_only:
		for e in [eye_l, eye_r]:
			doc.ellipse(e, s * 0.16, s * 0.1, 0.0, A.AMBER, 'opacity="0.45"')
			doc.ellipse(e, s * 0.09, s * 0.05, 0.0, A.GOLD_L)
		return
	for k in [-1, 1]:
		doc.path("M%s Q%s %s Q%s %s Z" % [_c(c + Vector2(k * s * 0.22, -s * 0.38)), _c(c + Vector2(k * s * 0.55, -s * 0.6)), _c(c + Vector2(k * s * 0.48, -s * 0.98)),
			_c(c + Vector2(k * s * 0.2, -s * 0.62)), _c(c + Vector2(k * s * 0.08, -s * 0.36))], A.CHROME, 'stroke="%s" stroke-width="1.6"' % A.NIGHT)
	var face := PackedVector2Array()
	for i in 40:
		var a: float = TAU * i / 40.0
		var r: float = s * (0.5 + 0.06 * cos(a * 2.0)) * (1.0 + 0.12 * maxf(0.0, sin(a)))
		face.append(c + Vector2(cos(a) * r * 0.92, sin(a) * r))
	doc.poly(face, A.STAMP, 'stroke="%s" stroke-width="2"' % A.NIGHT)
	doc.poly(PackedVector2Array([c + Vector2(-s * 0.42, -s * 0.18), c + Vector2(-s * 0.08, -s * 0.12), c + Vector2(-s * 0.12, -s * 0.24)]), A.NIGHT)
	doc.poly(PackedVector2Array([c + Vector2(s * 0.42, -s * 0.18), c + Vector2(s * 0.08, -s * 0.12), c + Vector2(s * 0.12, -s * 0.24)]), A.NIGHT)
	for e in [eye_l, eye_r]:
		doc.ellipse(e, s * 0.12, s * 0.075, 0.0, A.GOLD, 'stroke="%s" stroke-width="1.2"' % A.NIGHT)
		doc.circle(e, s * 0.035, A.NIGHT)
	doc.ellipse(c + Vector2(0, s * 0.08), s * 0.07, s * 0.05, 0.0, A.WINE)
	doc.path("M%s Q%s %s Z" % [_c(c + Vector2(-s * 0.3, s * 0.22)), _c(c + Vector2(0, s * 0.5)), _c(c + Vector2(s * 0.3, s * 0.22))], A.NIGHT)
	for k in [-1, 1]:
		doc.poly(PackedVector2Array([c + Vector2(k * s * 0.22, s * 0.24), c + Vector2(k * s * 0.15, s * 0.42), c + Vector2(k * s * 0.1, s * 0.25)]), A.PAPER)
	doc.stroke("M%s Q%s %s" % [_c(c + Vector2(-s * 0.38, s * 0.05)), _c(c + Vector2(-s * 0.3, s * 0.2)), _c(c + Vector2(-s * 0.36, s * 0.32))], A.GOLD_D, 1.4)
	doc.stroke("M%s Q%s %s" % [_c(c + Vector2(s * 0.38, s * 0.05)), _c(c + Vector2(s * 0.3, s * 0.2)), _c(c + Vector2(s * 0.36, s * 0.32))], A.GOLD_D, 1.4)


## Daichi's own crest: ring, six-spoke truck wheel, a wave crossing the lower half.
static func kamon_daichi(doc, c: Vector2, r: float, metal: String, plate: String) -> void:
	doc.circle(c, r, plate, 'stroke="%s" stroke-width="%s"' % [metal, String.num(r * 0.14, 1)])
	doc.ring(c, r * 0.58, metal, r * 0.1)
	for i in 6:
		var a: float = TAU * i / 6.0
		doc.stroke("M%s L%s" % [_c(c + Vector2.from_angle(a) * r * 0.18), _c(c + Vector2.from_angle(a) * r * 0.55)], metal, r * 0.09)
	doc.circle(c, r * 0.16, metal)
	doc.path("M%s Q%s %s Q%s %s L%s Q%s %s Z" % [_c(c + Vector2(-r * 0.78, r * 0.32)), _c(c + Vector2(-r * 0.35, r * 0.05)), _c(c + Vector2(0, r * 0.32)),
		_c(c + Vector2(r * 0.35, r * 0.6)), _c(c + Vector2(r * 0.78, r * 0.32)), _c(c + Vector2(r * 0.7, r * 0.5)), _c(c + Vector2(0, r * 0.82)),
		_c(c + Vector2(-r * 0.7, r * 0.5))], metal)


## Art-deco sunburst (rays in a half circle) opening along dir from p.
static func sunburst(doc, p: Vector2, dir: Vector2, r: float, n: int, col: String, dark: String) -> void:
	var a0: float = dir.angle()
	for i in n:
		var a: float = a0 - PI * 0.45 + PI * 0.9 * i / (n - 1)
		var tip: Vector2 = p + Vector2.from_angle(a) * r * (1.0 if i % 2 == 0 else 0.72)
		var s: Vector2 = Vector2.from_angle(a + PI * 0.5) * r * 0.06
		doc.poly(PackedVector2Array([p - s, tip, p + s]), col if i % 2 == 0 else dark, 'stroke="%s" stroke-width="0.6"' % A.NIGHT)
	doc.circle(p, r * 0.18, col, 'stroke="%s" stroke-width="1"' % A.NIGHT)


## Stepped art-deco chevron (three steps) pointing along dir.
static func steps(doc, p: Vector2, dir: Vector2, s: float, col: String) -> void:
	var n: Vector2 = Vector2(-dir.y, dir.x)
	for k in 3:
		var q: Vector2 = p + dir * k * s * 0.32
		var hw: float = s * (1.0 - k * 0.28)
		doc.poly(PackedVector2Array([q - n * hw, q - n * hw + dir * s * 0.18, q + dir * s * 0.18 + n * hw, q + n * hw]), col,
			'stroke="%s" stroke-width="0.6"' % A.NIGHT)


## Arrow chevron (">") pointing along dir, size s.
static func chevron(doc, p: Vector2, dir: Vector2, s: float, col: String, rim: String) -> void:
	var n: Vector2 = Vector2(-dir.y, dir.x)
	doc.poly(PackedVector2Array([p - dir * s * 0.5 + n * s * 0.55, p - dir * s * 0.15 + n * s * 0.55, p + dir * s * 0.45,
		p - dir * s * 0.15 - n * s * 0.55, p - dir * s * 0.5 - n * s * 0.55, p - dir * s * 0.05]), col,
		'stroke="%s" stroke-width="1.3" stroke-linejoin="round"' % rim)


## Wind trail: tapered streak along the outline from t0 to t1, outside the band.
static func wind(doc, sh, t0: float, t1: float, d: float, w: float, col: String, opacity: float) -> void:
	doc.poly(sh.strip(t0, t1, d, w, 0.0, 3.0, 1.0), col, 'opacity="%s"' % String.num(opacity, 2))


## SVG path of one kanji (NotoSansJP outline) fitted in a square box (centre c, side s).
static func kanji_d(ch: String, c: Vector2, s: float) -> String:
	var font: FontFile = load("res://assets/fonts/NotoSansJP.ttf") as FontFile
	var ts: TextServer = TextServerManager.get_primary_interface()
	var rid: RID = font.get_rids()[0]
	var gi: int = ts.font_get_glyph_index(rid, 256, ch.unicode_at(0), 0)
	var cont: Dictionary = ts.font_get_glyph_contours(rid, 256, gi)
	var pts: PackedVector3Array = cont.get("points", PackedVector3Array())
	var ends: PackedInt32Array = cont.get("contours", PackedInt32Array())
	if pts.is_empty():
		return ""
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for q in pts:
		lo = lo.min(Vector2(q.x, q.y))
		hi = hi.max(Vector2(q.x, q.y))
	var k: float = s / maxf(hi.x - lo.x, hi.y - lo.y)
	var mid: Vector2 = (lo + hi) * 0.5
	var map := func(q: Vector3) -> Vector2: return c + (Vector2(q.x, q.y) - mid) * k
	var out: PackedStringArray = []
	var start: int = 0
	for e in ends:
		out.append(_contour(pts, start, e, map))
		start = e + 1
	return " ".join(out)


## One closed TrueType contour (on-curve = 1, quadratic control = 0) to SVG commands.
static func _contour(pts: PackedVector3Array, a: int, b: int, map: Callable) -> String:
	var n: int = b - a + 1
	var first: int = -1
	for i in n:
		if int(pts[a + i].z) == 1:
			first = i
			break
	var p0: Vector2 = map.call(pts[a + first]) if first >= 0 else (map.call(pts[a]) as Vector2).lerp(map.call(pts[a + 1]), 0.5)
	var s: String = "M" + _c(p0)
	var ctrl: Variant = null
	for j in range(1, n + 1):
		var q: Vector3 = pts[a + (maxi(first, 0) + j) % n]
		var v: Vector2 = map.call(q)
		if int(q.z) == 1:
			s += (" Q%s %s" % [_c(ctrl), _c(v)]) if ctrl != null else (" L" + _c(v))
			ctrl = null
		else:
			if ctrl != null:
				var m: Vector2 = (ctrl as Vector2).lerp(v, 0.5)
				s += " Q%s %s" % [_c(ctrl), _c(m)]
			ctrl = v
	if ctrl != null:
		s += " Q%s %s" % [_c(ctrl), _c(p0)]
	return s + " Z"
