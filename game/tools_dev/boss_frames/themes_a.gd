extends RefCounted
## T-479: frames of bosses 1-4 (Daigo Tanaka, Reika Nakamura, Takeshi Mori, Ren Kurogane). Each function draws the static frame in `doc` and, for N2,
## the pulsing part in `g` (glow layer). `sh` = FrameShape (round or rect): the same code draws both shapes.

const A := preload("res://tools_dev/boss_frames/orn_a.gd")
const B := preload("res://tools_dev/boss_frames/orn_b.gd")
const C := preload("res://tools_dev/boss_frames/orn_c.gd")


static func _k(sh) -> float:
	return 1.0 if sh.is_round else 0.8


static func _seal_c(sh) -> Vector2:
	return BossFrames.seal_center(BossFrames.Shape.ROUND if sh.is_round else BossFrames.Shape.RECT)


## 1 Daigo Tanaka (Hakone, 男の道 / 鋼の魂): N1 forged iron, straw shimenawa rope, mountain; N2 chrome with brass rivets,
## gold rope, red sun behind a chrome mountain, kanji seal, forge sparks. His colours: black, red, gold (T-313).
static func daigo(doc, g, sh, lvl: int) -> void:
	var k: float = _k(sh)
	var top: Dictionary = sh.sample(0.0, 12.0)
	if lvl == 1:
		A.band(doc, sh, 0, 40, "iron")
		A.dents(doc, sh, 0, 40, 80, 11)
		doc.stroke(sh.outline_d(1.5), A.STAMP, 2.2)
		for t in [0.125, 0.375, 0.625, 0.875]:
			A.rivet(doc, sh.at(t, 20), 6.0, "iron")
		A.rope(doc, sh, 47, 12, [A.GOLD_D, A.BRONZE, A.LACQ, A.GOLD])
		for t in [0.44, 0.5, 0.56]:
			A.shide(doc, sh.at(t, 51), 8.0 * k)
		B.mountain(doc, top["p"], 150 * k, 72 * k, A.STEEL_D, A.CHROME, A.STEEL)
		return
	A.band(doc, sh, 0, 44, "chrome")
	A.lines(doc, sh, 3, 42, 11, A.CHROME, 0.6, 0.16, A.NIGHT)
	A.band(doc, sh, 44, 50, "gold")
	A.band(doc, sh, -1, 3, "gold", false)
	A.rivets(doc, sh, 22, 16, 4.2, "brass", 1.0 / 32.0)
	A.rope(doc, sh, 57, 12, [A.GOLD_D, A.GOLD, A.GOLD_D, A.GOLD_L])
	for t in [0.36, 0.64]:
		A.shide(doc, sh.at(t, 61), 8.0 * k, A.GOLD_D)
	var sun: Vector2 = top["p"] + top["n"] * 30 * k
	doc.circle(sun, 30 * k, A.STAMP, 'stroke="%s" stroke-width="2"' % A.GOLD)
	B.mountain(doc, top["p"], 140 * k, 70 * k, doc.lin(top["p"] + top["n"] * 70 * k, top["p"], A.MATERIALS["chrome"]), A.CHROME, A.GOLD)
	A.seal(doc, _seal_c(sh), BossFrames.SEAL_R, A.STAMP, A.GOLD, A.GOLD_L)
	g.circle(sun, 36 * k, A.AMBER, 'opacity="0.3"')
	g.circle(sun, 22 * k, A.GOLD_L, 'opacity="0.45"')
	g.stroke(sh.outline_d(2), A.AMBER, 4.0, 0.5)
	g.stroke(sh.outline_d(47), A.GOLD_L, 2.0, 0.45)


## 2 Reika Nakamura (viaduct, 鬼火 / 紅蓮の牙): N1 black lace with studs and ghost flames; N2 dark gold, crimson lotus
## flames, fangs, kanji seal. Her ghost flames are PINK (her colour, the magenta of the hair), not blue-violet: the
## blue-violet is Ren's colour and two bosses would look alike (docs/MOLDURAS_CHEFES.md).
static func reika(doc, g, sh, lvl: int) -> void:
	var k: float = _k(sh)
	if lvl == 1:
		A.band(doc, sh, 0, 40, "lacquer")
		doc.evenodd(sh.band_d(14, 26), A.WINE, 'opacity="0.85"')
		var n: int = int(sh.perimeter(20) / 13.0)
		for i in n:
			doc.circle(sh.at(float(i) / n, 20), 4.2, A.NIGHT, 'stroke="%s" stroke-width="1.1" stroke-opacity="0.8"' % A.STEEL)
		doc.stroke(sh.outline_d(40), A.STEEL, 1.4, 0.9)
		A.rivets(doc, sh, 33, 28, 2.6, "steel", 0.0)
		A.rivets(doc, sh, 7, 28, 2.2, "steel", 0.5 / 28.0)
		A.lace(doc, sh, 43, 7, A.NIGHT, A.STEEL)
		doc.stroke(sh.outline_d(1.2), A.NEON, 1.4, 0.85)
		for t in [0.125, 0.375, 0.625, 0.875]:
			B.onibi(doc, sh.at(t, 60 * k), 10 * k, [A.NEON, A.NEON_C], 0.3 if t < 0.5 else -0.3)
		B.onibi(doc, sh.at(0, 58 * k), 12 * k, [A.NEON, A.NEON_C], 0.0)
		return
	var nf: int = 16
	for i in nf:
		var sm: Dictionary = sh.sample((float(i) + 0.5) / nf, 44)
		B.flame(doc, sm["p"], sm["n"], 30 * k, 18 * k, [A.STAMP, A.RED, A.NEON_C], 0.25 if i % 2 == 0 else -0.25)
		g.path(B.flame_d(sm["p"] + sm["n"] * 2.0, sm["n"], 20 * k, 10 * k, 0.25 if i % 2 == 0 else -0.25), A.AMBER, 'opacity="0.55"')
	A.band(doc, sh, 0, 44, "dark_gold")
	A.band(doc, sh, 0, 12, "lacquer", false)
	var n2: int = int(sh.perimeter(6) / 11.0)
	for i in n2:
		doc.ring(sh.at(float(i) / n2, 6), 3.0, A.GOLD_D, 1.0, 0.9)
	A.lines(doc, sh, 16, 42, 4, A.GOLD_L, 0.7, 0.25)
	A.rivets(doc, sh, 30, 20, 3.2, "brass", 0.025)
	doc.stroke(sh.outline_d(44), A.GOLD, 1.6)
	B.lotus(doc, _seal_c(sh) + Vector2(0, 6), 52 * k, A.STAMP, A.NIGHT, A.RED)
	for side in [-1.0, 1.0]:
		var smt: Dictionary = sh.sample(0.035 * side, 3)
		B.fang(doc, smt["p"], -smt["n"], 34 * k, 13 * k, -0.18 * side, A.PAPER, A.STEEL)
		var smb: Dictionary = sh.sample(0.5 - 0.1 * side, 3)
		B.fang(doc, smb["p"], -smb["n"], 24 * k, 11 * k, -0.18 * side, A.PAPER, A.STEEL)
	doc.stroke(sh.outline_d(1.2), A.NEON, 1.6, 0.9)
	A.seal(doc, _seal_c(sh), BossFrames.SEAL_R, A.NIGHT, A.STAMP, A.NEON)
	g.stroke(sh.outline_d(1.5), A.NEON, 5.0, 0.35)


## 3 Takeshi Mori (Shonan, あの日のように): N1 festival wood, straw rope, simple waves, rope bow; N2 navy with gold seigaiha,
## red lacquer rims, lit chouchin lanterns, a gold fan, kanji seal, festival sparks.
static func takeshi(doc, g, sh, lvl: int) -> void:
	var k: float = _k(sh)
	var top: Dictionary = sh.sample(0.0, 14.0)
	if lvl == 1:
		A.band(doc, sh, 0, 40, "wood")
		A.grain(doc, sh, 0, 40, 16, A.LACQ, 0.55, 31)
		doc.poly(sh.strip(0.3, 0.7, 20, 30, 30), A.NAVY_L, 'opacity="0.9"')
		for row in 3:
			var d: float = 10.0 + row * 10.0
			var n: int = int(sh.perimeter(d) * 0.38 / 14.0)
			for i in n:
				var sm: Dictionary = sh.sample(0.31 + 0.38 * (float(i) + (0.5 if row == 1 else 0.0)) / n, d)
				var p: Vector2 = sm["p"]
				doc.stroke("M%s Q%s %s" % [B._c(p - sm["tan"] * 6.0), B._c(p + sm["n"] * 7.0), B._c(p + sm["tan"] * 6.0)], A.PAPER, 1.5, 0.85)
		A.rope(doc, sh, 45, 10, [A.GOLD_D, A.BRONZE, A.LACQ, A.GOLD])
		var bow: Vector2 = sh.at(0, 45)
		for s in [-1.0, 1.0]:
			doc.ellipse(bow + Vector2(s * 14 * k, -4 * k), 14 * k, 7 * k, s * -25.0, A.BRONZE, 'stroke="%s" stroke-width="1.4"' % A.LACQ)
			doc.stroke("M%s l%s %s" % [B._c(bow), String.num(s * 9 * k, 1), String.num(24 * k, 1)], A.BRONZE, 4.0)
		doc.circle(bow, 6 * k, A.GOLD_D, 'stroke="%s" stroke-width="1.2"' % A.LACQ)
		return
	A.seigaiha(doc, sh, 3, 42, 24, A.NAVY, A.GOLD)
	A.band(doc, sh, -2, 4, "red_lacquer", false)
	A.band(doc, sh, 42, 50, "red_lacquer")
	doc.stroke(sh.outline_d(4), A.GOLD, 1.2)
	doc.stroke(sh.outline_d(42), A.GOLD, 1.2)
	A.rope(doc, sh, 56, 9, [A.STAMP, A.PAPER, A.WINE, A.CHROME])
	for t in [0.2, 0.8, 0.36, 0.64]:
		var p2: Vector2 = sh.at(t, 58)
		B.lantern(doc, p2, 30 * k, A.STAMP)
		B.lantern(g, p2, 30 * k, A.STAMP, true)
	B.fan(doc, top["p"], 66 * k, 0.95, A.GOLD, A.GOLD_D, A.STAMP)
	A.seal(doc, _seal_c(sh), BossFrames.SEAL_R, A.WINE, A.GOLD, A.GOLD_L)
	g.stroke(sh.outline_d(42), A.GOLD_L, 2.0, 0.4)


## 4 Ren Kurogane (限界を超えてゆけ / 風を追い越して): N1 black iron with speed lines and chevrons; N2 chrome, cyan neon
## tubes, lightning bolts, wind trails, kanji seal, wind streaks running around.
static func ren(doc, g, sh, lvl: int) -> void:
	var k: float = _k(sh)
	var top: Dictionary = sh.sample(0.0, 30.0)
	if lvl == 1:
		A.band(doc, sh, 0, 40, "iron")
		A.lines(doc, sh, 4, 36, 5, A.STEEL, 0.6, 0.18)
		var rng := RandomNumberGenerator.new()
		rng.seed = 44
		for i in 26:
			var sm: Dictionary = sh.sample(rng.randf(), rng.randf_range(6, 34))
			B.speed_line(doc, sm["p"], sm["tan"], rng.randf_range(18, 46), rng.randf_range(2.0, 3.6), A.CHROME if i % 3 == 0 else A.STEEL, 0.55)
		A.rivets(doc, sh, 20, 8, 3.4, "steel", 0.0625)
		for t0 in [0.06, 0.56]:
			C.wind(doc, sh, t0, t0 + 0.34, 47, 5, A.STEEL, 0.7)
		for i in 2:
			C.chevron(doc, top["p"] + top["tan"] * (i * 20 - 10) * k + top["n"] * 4 * k, top["tan"], 26 * k, A.STEEL_D if i == 0 else A.STEEL, A.NIGHT)
		return
	for t0 in [0.03, 0.28, 0.53, 0.78]:
		C.wind(doc, sh, t0, t0 + 0.17, 58 * k, 6, A.CYAN, 0.5)
		C.wind(doc, sh, t0 + 0.04, t0 + 0.15, 66 * k, 3, A.CHROME, 0.35)
	for t in [0.25, 0.75]:
		var sm2: Dictionary = sh.sample(t, 38)
		B.bolt(doc, sm2["p"], sm2["n"], 44 * k, 13 * k, A.CYAN, A.CHROME)
		g.path(doc.poly_d(PackedVector2Array([sm2["p"], sm2["p"] + sm2["n"] * 44 * k])), "none", 'stroke="%s" stroke-width="6" stroke-opacity="0.35"' % A.CYAN)
	A.band(doc, sh, 0, 44, "chrome")
	A.lines(doc, sh, 3, 42, 11, A.CHROME, 0.6, 0.16, A.NIGHT)
	A.rivets(doc, sh, 30, 12, 3.4, "steel", 1.0 / 24.0, [0.25, 0.75])
	B.neon(doc, sh.outline_d(7), A.CYAN, A.CHROME, 3.0)
	B.neon(doc, sh.outline_d(46), A.CYAN, A.CHROME, 1.8)
	for i in 3:
		C.chevron(doc, top["p"] + top["tan"] * (i * 20 - 20) * k + top["n"] * 8 * k, top["tan"], 28 * k, [A.STEEL, A.CHROME, A.CYAN][i], A.NIGHT)
	A.seal(doc, _seal_c(sh), BossFrames.SEAL_R, A.NAVY, A.CYAN, A.CHROME)
	g.stroke(sh.outline_d(7), A.CYAN, 9.0, 0.3)
	g.stroke(sh.outline_d(46), A.CYAN, 6.0, 0.25)
