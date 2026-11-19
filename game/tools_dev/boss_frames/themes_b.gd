extends RefCounted
## T-479: frames of bosses 5-7 (Miyuki, Renji, Daichi) and the generic kit frame. Same contract as themes_a.gd.

const A := preload("res://tools_dev/boss_frames/orn_a.gd")
const B := preload("res://tools_dev/boss_frames/orn_b.gd")
const C := preload("res://tools_dev/boss_frames/orn_c.gd")
const TA := preload("res://tools_dev/boss_frames/themes_a.gd")


## Closed thread winding around the band (sine on the offset); returns the points.
static func _thread(sh, d: float, amp: float, waves: float, phase: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var n: int = int(sh.perimeter(d) / 2.5)
	for i in n + 1:
		var u: float = float(i) / n
		pts.append(sh.at(u, d + amp * sin(u * waves * TAU + phase)))
	return pts


static func _thread_draw(doc, pts: PackedVector2Array, from: int, to: int, w: float) -> void:
	var seg := pts.slice(from, to + 1)
	doc.stroke(doc.poly_d(seg, false), A.WINE, w + 1.6)
	doc.stroke(doc.poly_d(seg, false), A.STAMP, w)
	doc.stroke(doc.poly_d(seg, false), A.RED, w * 0.3, 0.6)


## 5 Miyuki Kanzaki (紅の恋路 / 花よ、もう一度): N1 black lacquer, the red thread and camellias; N2 rose gold, two red
## threads interlaced (over/under), camellias + sakura, kanji seal, falling petals.
static func miyuki(doc, g, sh, lvl: int) -> void:
	var k: float = TA._k(sh)
	if lvl == 1:
		A.band(doc, sh, 0, 40, "lacquer")
		A.edge(doc, sh, 40, 1.4, true, A.GOLD, A.GOLD_D)
		doc.stroke(sh.outline_d(1.5), A.GOLD, 1.2)
		var th: PackedVector2Array = _thread(sh, 20, 11, 9.0, 0.0)
		_thread_draw(doc, th, 0, th.size() - 1, 2.4)
		B.camellia(doc, sh.at(0, 42), 22 * k, 0.0, A.STAMP, A.WINE, A.GOLD)
		for t in [0.25, 0.75]:
			B.camellia(doc, sh.at(t, 40), 15 * k, t * 3.0, A.STAMP, A.WINE, A.GOLD)
		B.camellia(doc, sh.at(0.5, 40), 18 * k, 0.6, A.STAMP, A.WINE, A.GOLD)
		return
	A.band(doc, sh, 0, 44, "rose_gold")
	A.lines(doc, sh, 14, 42, 8, A.GOLD_L, 0.6, 0.14, A.WINE)
	A.band(doc, sh, 0, 12, "lacquer", false)
	doc.stroke(sh.outline_d(12), A.GOLD, 1.2)
	doc.stroke(sh.outline_d(44), A.GOLD_L, 1.4)
	# two threads, crossing 2*waves times; segments alternate who is on top
	var waves: float = 8.0
	var ta: PackedVector2Array = _thread(sh, 28, 10, waves, 0.0)
	var tb: PackedVector2Array = _thread(sh, 28, 10, waves, PI)
	var cut: Array[int] = []
	var n: int = ta.size() - 1
	for c in int(waves * 2.0) + 1:
		cut.append(clampi(int(round(float(c) / (waves * 2.0) * n)), 0, n))
	for c in cut.size() - 1:
		_thread_draw(doc, tb if c % 2 == 0 else ta, cut[c], cut[c + 1], 2.4)
	for c in cut.size() - 1:
		_thread_draw(doc, ta if c % 2 == 0 else tb, cut[c], cut[c + 1], 2.4)
	g.stroke(doc.poly_d(ta, false), A.GOLD_L, 1.2, 0.45)
	g.stroke(doc.poly_d(tb, false), A.GOLD_L, 1.2, 0.45)
	var top: Vector2 = sh.at(0, 44)
	for s in [-1.0, 1.0]:
		B.sakura(doc, sh.at(0.045 * s, 50), 12 * k, 0.3 * s, A.NEON_C, A.NEON, A.GOLD)
	B.camellia(doc, top, 26 * k, 0.0, A.STAMP, A.WINE, A.GOLD)
	g.circle(top, 10 * k, A.GOLD_L, 'opacity="0.5"')
	for t in [0.25, 0.75]:
		B.camellia(doc, sh.at(t, 44), 16 * k, t * 4.0, A.STAMP, A.WINE, A.GOLD)
		B.sakura(doc, sh.at(t + 0.035, 52), 9 * k, t, A.NEON_C, A.NEON, A.GOLD)
	for t in [0.38, 0.62]:
		B.camellia(doc, sh.at(t, 44), 15 * k, t * 5.0, A.STAMP, A.WINE, A.GOLD)
		B.sakura(doc, sh.at(t + (0.04 if t > 0.5 else -0.04), 50), 9 * k, t, A.NEON_C, A.NEON, A.GOLD)
	A.seal(doc, TA._seal_c(sh), BossFrames.SEAL_R, A.STAMP, A.GOLD, A.GOLD_L)


## 6 Renji Kuroda (帰らぬ季節, single frame): art deco black and gold, pinstripes, sunbursts, the stopped clock, maple
## leaves, kanji seal, falling leaves.
static func renji(doc, g, sh, _lvl: int) -> void:
	var k: float = TA._k(sh)
	for t in [0.25, 0.75]:
		var sm: Dictionary = sh.sample(t, 44)
		C.sunburst(doc, sm["p"], sm["n"], 56 * k, 11, A.GOLD, A.GOLD_D)
	for t in [0.375, 0.625]:
		var sm2: Dictionary = sh.sample(t, 46)
		C.steps(doc, sm2["p"], sm2["n"], 16 * k, A.GOLD)
	A.band(doc, sh, 0, 44, "lacquer")
	A.lines(doc, sh, 4, 41, 8, A.GOLD, 0.7, 0.32)
	A.band(doc, sh, -2, 3, "gold")
	A.band(doc, sh, 41, 46, "gold")
	doc.stroke(sh.outline_d(51), A.GOLD, 1.3)
	doc.stroke(sh.outline_d(55), A.GOLD_D, 1.0)
	A.rivets(doc, sh, 22, 8, 3.6, "brass", 0.125)
	var leaf: Array = [[0.14, A.STAMP, 0.3], [0.32, A.AMBER, -0.6], [0.68, A.BRONZE, 0.9], [0.86, A.STAMP, -0.2]]
	for l in leaf:
		B.momiji(doc, sh.at(float(l[0]), 22), 12 * k, float(l[2]), String(l[1]), A.GOLD_D)
	var cc: Vector2 = sh.at(0, 30)
	B.clock(doc, cc, 30 * k, A.NIGHT, A.GOLD, A.GOLD_L)
	g.circle(cc, 26 * k, A.GOLD_L, 'opacity="0.18"')
	g.stroke(sh.outline_d(43.5), A.GOLD_L, 2.4, 0.5)
	A.seal(doc, TA._seal_c(sh), BossFrames.SEAL_R, A.NIGHT, A.GOLD, A.GOLD_D)


## 7 Daichi Shirogane (黒い旅路, single frame, the richest): black lacquer and silver, a dragon (irezumi style, drawn by
## us) around the window, the oni mask on top, his own crest (wheel + wave) twice, kanji seal, silver sparks.
static func daichi(doc, g, sh, _lvl: int) -> void:
	var k: float = TA._k(sh)
	var dd: float = 54.0 if sh.is_round else 50.0
	var dw: float = 30.0 if sh.is_round else 26.0
	A.band(doc, sh, 0, 44, "lacquer")
	A.lines(doc, sh, 9, 38, 4, A.STEEL, 0.7, 0.28)
	doc.stroke(sh.outline_d(30), A.CHROME, 8.0, 0.06)
	A.band(doc, sh, -2, 3, "chrome")
	A.band(doc, sh, 41, 46, "chrome")
	doc.stroke(sh.outline_d(5.5), A.STAMP, 1.6)
	doc.stroke(sh.outline_d(39), A.STAMP, 1.0, 0.8)
	A.rivets(doc, sh, 22, 24, 3.2, "steel", 0.0, [0.0, 0.375, 0.5, 0.625])
	for t in [0.375, 0.625]:
		C.kamon_daichi(doc, sh.at(t, 22), 16.0, A.CHROME, A.NIGHT)
	C.dragon(doc, sh, 0.15, 0.87, dd, dw, [0.31, 0.69])     # over the band: it wraps the portrait
	var hp: Dictionary = sh.sample(0.15, dd)
	var oc: Vector2 = sh.at(0, 26)
	C.oni(doc, oc, 58 * k)
	C.oni(g, oc, 58 * k, true)
	var hs: float = dw * 1.35
	g.circle(hp["p"] - hp["tan"] * hs * 0.55 + hp["n"] * hs * 0.3, hs * 0.2, A.GOLD_L, 'opacity="0.55"')
	g.stroke(sh.outline_d(5.5), A.STAMP, 5.0, 0.4)
	A.seal(doc, TA._seal_c(sh), BossFrames.SEAL_R, A.NIGHT, A.CHROME, A.STAMP)


## Generic kit frame (boss without a frame ready): steel band, gold rims, 8 brass rivets. No theme, no animation.
static func generic(doc, _g, sh, _lvl: int) -> void:
	A.band(doc, sh, 0, 40, "steel")
	A.lines(doc, sh, 4, 36, 6, A.STEEL, 0.6, 0.15)
	A.band(doc, sh, -2, 3, "gold")
	A.band(doc, sh, 38, 44, "gold")
	A.rivets(doc, sh, 20, 8, 4.0, "brass", 0.0625)
