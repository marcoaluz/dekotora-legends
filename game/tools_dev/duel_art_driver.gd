extends RefCounted
## T-288 (T-192b, Marco: "boneco com cara de manequim"): the driver of the duel bands, our own drawing in the style of
## the duel art (T-204 kit: ink outline, flat fill, a shade crescent and a light crescent per part). Canvas 1024x1024,
## head and shoulders in 3/4 view looking to the LEFT (the band flips it for the player): punch-perm hair, white
## hachimaki with the knot at the back, aviator sunglasses with a neon sheen, thin moustache, firm mouth, gold chain
## over a dark tee, and a happi coat with lapels.
## Two layers, like the T-186 bust: BASE (fixed colours: skin, hair, glasses, tee, chain) and SHIRT (the happi in greys
## + ink; the game multiplies it by the truck colour). Nothing traced or copied: every shape is placed by the
## coordinates below.

const K = preload("res://tools_dev/duel_art_kit.gd")

const VIEW_ORIGIN := Vector2(70, 74)   # the 1024 canvas shows this corner...
const VIEW_ZOOM: float = 1.16          # ...this much bigger (head reads at ~140 px in the band)

const SKIN := Color("#d99a6c")
const SKIN_SH := Color("#a5634a")
const SKIN_LT := Color("#f3c39a")
const HAIR := Color("#241a20")
const HAIR_LT := Color("#4d3b46")
const BAND := Color("#f4f1ea")
const BAND_SH := Color("#b9b2a6")
const LENS := Color("#17122b")
const SHEEN := Color("#7a48c8")
const SHEEN_2 := Color("#35d0e0")
const TEE := Color("#23263c")
const TEE_SH := Color("#13141f")
const GOLD := Color("#f2c04a")
const GOLD_SH := Color("#9a6a1a")
const LIP := Color("#5a241f")
const NONE := Color(0, 0, 0, 0)
# happi coat: greys (white = the truck colour itself, darker = a darker shade of it) and the ink
const SH_BASE := Color(0.95, 0.95, 0.95)
const SH_SHADE := Color(0.68, 0.68, 0.7)
const SH_LIGHT := Color(1, 1, 1)
const SH_LAPEL := Color(0.4, 0.4, 0.42)
const SH_LAPEL_SH := Color(0.28, 0.28, 0.3)
const SH_FOLD := Color(0.6, 0.6, 0.62)


## T-313: expression of the face ("" = the T-288 one = confident; "taunt" = one brow up and a wide smirk; "angry" =
## brows down in a V and the mouth open, shouting). Only brows and mouth change (the glasses hide the eyes).
static var expr: String = ""


static func paint_base(ci: CanvasItem) -> void:
	_neck(ci)
	_tee(ci)
	_chain(ci)
	_face(ci)
	_hair(ci)
	_band(ci)
	_ear(ci)
	_features(ci)


static func paint_shirt(ci: CanvasItem) -> void:
	_happi(ci)


static func _pts(a: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for v in a:
		out.append(v)
	return out


# ---------------------------------------------------------------- body under the coat
static func _neck(ci: CanvasItem) -> void:
	var neck: PackedVector2Array = K.capsule(_pts([Vector2(535, 440), Vector2(542, 520), Vector2(550, 600)]),
		PackedFloat32Array([76.0, 82.0, 96.0]))
	K.part(ci, neck, SKIN, SKIN_SH, NONE, 8.0, Vector2(0, 70))     # shade under the jaw (top of the neck)
	K.brush(ci, _pts([Vector2(596, 486), Vector2(586, 540), Vector2(600, 590)]), 10.0, SKIN_SH, 0.5, 0.3, 0.2)   # tendon


static func _tee(ci: CanvasItem) -> void:
	var tee := _pts([Vector2(280, 1024), Vector2(300, 604), Vector2(420, 559), Vector2(480, 584), Vector2(545, 644),
		Vector2(615, 584), Vector2(680, 559), Vector2(800, 604), Vector2(820, 1024)])
	K.part(ci, tee, TEE, TEE_SH, NONE, 7.0, Vector2(-24, 0))
	K.brush(ci, _pts([Vector2(480, 586), Vector2(545, 650), Vector2(615, 586)]), 12.0, TEE.lightened(0.25), 0.5, 0.6, 0.6)   # collar rib


static func _chain(ci: CanvasItem) -> void:
	for i in 13:
		var u: float = float(i) / 12.0
		var p := Vector2(lerpf(466.0, 624.0, u), 596.0 + sin(u * PI) * 92.0)
		ci.draw_circle(p, 12.0, K.INK)
		ci.draw_circle(p, 8.5, GOLD)
		ci.draw_circle(p + Vector2(-2.5, -2.5), 3.0, GOLD.lightened(0.55))
	var plate: PackedVector2Array = K.ellipse(Vector2(546, 718), 20.0, 26.0, 0.0, 24)
	K.part(ci, plate, GOLD, GOLD_SH, NONE, 6.0, Vector2(6, -6))


# ---------------------------------------------------------------- head
static func _face_poly() -> PackedVector2Array:
	return K.union([K.ellipse(Vector2(500, 330), 124.0, 150.0), K.ellipse(Vector2(472, 438), 102.0, 74.0),
		K.ellipse(Vector2(428, 470), 58.0, 46.0)])


static func _face(ci: CanvasItem) -> void:
	var face: PackedVector2Array = _face_poly()
	K.part(ci, face, SKIN, SKIN_SH, SKIN_LT, 8.0, Vector2(-34, -6), Vector2(16, 14))
	for q in Geometry2D.intersect_polygons(face, K.ellipse(Vector2(462, 488), 120.0, 52.0)):
		K.fill(ci, q, Color(SKIN_SH, 0.28))                          # stubble on the jaw


static func _hair(ci: CanvasItem) -> void:
	var hair: PackedVector2Array = K.union([K.circle(Vector2(398, 238), 52.0), K.circle(Vector2(455, 196), 74.0),
		K.circle(Vector2(540, 180), 86.0), K.circle(Vector2(625, 214), 80.0), K.circle(Vector2(668, 290), 62.0),
		K.circle(Vector2(656, 362), 44.0), K.circle(Vector2(612, 396), 26.0)])
	K.part(ci, hair, HAIR, Color(0, 0, 0, 0.55), HAIR_LT, 8.0, Vector2(-20, 18), Vector2(10, 16))
	var rng := RandomNumberGenerator.new()                           # punch-perm curls
	rng.seed = 288
	var n: int = 0
	var tries: int = 0
	while n < 90 and tries < 2000:
		tries += 1
		var c := Vector2(rng.randf_range(340.0, 730.0), rng.randf_range(100.0, 420.0))
		if not Geometry2D.is_point_in_polygon(c, Geometry2D.offset_polygon(hair, -14.0)[0]):
			continue
		var r: float = rng.randf_range(9.0, 14.0)
		var a0: float = rng.randf_range(0.0, TAU)
		ci.draw_arc(c, r, a0, a0 + 4.4, 12, HAIR_LT, 3.5, true)
		n += 1


static func _band(ci: CanvasItem) -> void:
	var path := _pts([Vector2(370, 296), Vector2(450, 266), Vector2(540, 254), Vector2(630, 266), Vector2(694, 292)])
	var band: PackedVector2Array = K.brush_poly(path, 48.0, 0.5, 0.8, 0.8)
	K.part(ci, band, BAND, BAND_SH, NONE, 7.0, Vector2(0, -14))
	var s: PackedVector2Array = K.smooth(path, 8)
	for i in range(2, s.size() - 2, 3):                             # twisted towel
		var d: Vector2 = (s[i + 1] - s[i - 1]).normalized()
		var nrm := Vector2(-d.y, d.x)
		ci.draw_line(s[i] - nrm * 18.0 - d * 6.0, s[i] + nrm * 18.0 + d * 6.0, BAND_SH, 4.0, true)
	for t in [[_pts([Vector2(700, 300), Vector2(748, 330), Vector2(778, 384)]), 36.0],
			[_pts([Vector2(698, 312), Vector2(728, 362), Vector2(730, 424)]), 30.0]]:
		K.part(ci, K.brush_poly(t[0], t[1], 0.3, 0.8, 0.35), BAND, BAND_SH, NONE, 6.0, Vector2(8, -8))
	K.part(ci, K.circle(Vector2(694, 298), 28.0, 28), BAND, BAND_SH, NONE, 7.0, Vector2(6, -8))   # knot


static func _ear(ci: CanvasItem) -> void:
	var ear: PackedVector2Array = K.ellipse(Vector2(604, 372), 28.0, 42.0, 0.15, 28)
	K.part(ci, ear, SKIN, SKIN_SH, NONE, 7.0, Vector2(-10, -4))
	K.brush(ci, _pts([Vector2(610, 346), Vector2(596, 370), Vector2(606, 396)]), 9.0, SKIN_SH, 0.5, 0.4, 0.3)


static func _features(ci: CanvasItem) -> void:
	# brows (above the glasses)
	if expr == "angry":                                             # V: the inner ends pulled down to the nose
		K.brush(ci, _pts([Vector2(470, 330), Vector2(515, 304), Vector2(570, 292)]), 26.0, K.INK, 0.35, 0.6, 0.2)
		K.brush(ci, _pts([Vector2(390, 306), Vector2(424, 314), Vector2(452, 330)]), 19.0, K.INK, 0.4, 0.5, 0.3)
		K.brush(ci, _pts([Vector2(452, 318), Vector2(458, 336)]), 6.0, SKIN_SH, 0.5, 0.4, 0.3)        # frown crease
	elif expr == "taunt":                                           # the near brow raised high, the far one flat
		K.brush(ci, _pts([Vector2(470, 300), Vector2(515, 276), Vector2(566, 290)]), 24.0, K.INK, 0.35, 0.6, 0.2)
		K.brush(ci, _pts([Vector2(392, 324), Vector2(424, 316), Vector2(450, 318)]), 17.0, K.INK, 0.4, 0.5, 0.3)
	else:
		K.brush(ci, _pts([Vector2(470, 312), Vector2(515, 298), Vector2(566, 306)]), 24.0, K.INK, 0.35, 0.6, 0.2)
		K.brush(ci, _pts([Vector2(392, 320), Vector2(424, 308), Vector2(450, 312)]), 17.0, K.INK, 0.4, 0.5, 0.3)
	# nose (3/4: the tip sticks out to the left), shade under it
	var nose := _pts([Vector2(436, 380), Vector2(410, 410), Vector2(374, 430), Vector2(378, 446), Vector2(418, 450),
		Vector2(440, 438)])
	K.part(ci, nose, SKIN, SKIN_SH, NONE, 6.0, Vector2(10, -10))
	K.brush(ci, _pts([Vector2(392, 452), Vector2(420, 458), Vector2(446, 452)]), 8.0, SKIN_SH, 0.5, 0.4, 0.3)
	# aviator sunglasses: far lens (small, by the nose), near lens, top bar, bridge and the arm to the ear
	var far_l: PackedVector2Array = K.union([K.ellipse(Vector2(416, 352), 30.0, 26.0), K.ellipse(Vector2(420, 368), 24.0, 20.0)])
	var near_l: PackedVector2Array = K.union([K.ellipse(Vector2(516, 352), 50.0, 30.0, -0.06), K.ellipse(Vector2(506, 370), 40.0, 22.0)])
	for lens in [far_l, near_l]:
		K.ink(ci, lens, 7.0)
		K.fill(ci, lens, LENS)
		for q in Geometry2D.intersect_polygons(lens, K.ellipse(Vector2(546, 334), 44.0, 16.0, -0.35)):
			K.fill(ci, q, Color(SHEEN, 0.85))
		for q2 in Geometry2D.intersect_polygons(lens, K.ellipse(Vector2(470, 386), 40.0, 9.0, -0.35)):
			K.fill(ci, q2, Color(SHEEN_2, 0.7))
	K.brush(ci, _pts([Vector2(490, 344), Vector2(520, 336), Vector2(540, 338)]), 5.0, Color(1, 1, 1, 0.85), 0.5, 0.3, 0.2)
	K.brush(ci, _pts([Vector2(388, 338), Vector2(470, 332), Vector2(566, 338)]), 10.0, K.INK, 0.5, 0.8, 0.8)
	K.brush(ci, _pts([Vector2(444, 346), Vector2(458, 342), Vector2(468, 346)]), 8.0, K.INK, 0.5, 0.8, 0.8)
	K.brush(ci, _pts([Vector2(564, 342), Vector2(596, 350), Vector2(616, 362)]), 9.0, K.INK, 0.5, 0.8, 0.5)
	# thin moustache, firm mouth with a small smirk, lower lip shade
	K.brush(ci, _pts([Vector2(380, 466), Vector2(414, 460), Vector2(452, 464), Vector2(472, 476)]), 15.0, HAIR, 0.45, 0.4, 0.3)
	if expr == "angry":                                             # open, shouting: dark mouth with the teeth on top
		var m: PackedVector2Array = K.union([K.ellipse(Vector2(428, 494), 36.0, 20.0, 0.05), K.ellipse(Vector2(438, 502), 26.0, 16.0)])
		K.ink(ci, m, 6.0)
		K.fill(ci, m, Color("#2a0b0c"))
		for q in Geometry2D.intersect_polygons(m, K.ellipse(Vector2(430, 480), 40.0, 9.0)):
			K.fill(ci, q, Color("#f4efe6"))
		for q2 in Geometry2D.intersect_polygons(m, K.ellipse(Vector2(436, 512), 18.0, 7.0)):
			K.fill(ci, q2, Color("#b8474a"))                           # tongue
	elif expr == "taunt":                                           # wide one-sided smirk with a cheek line
		K.brush(ci, _pts([Vector2(392, 490), Vector2(430, 492), Vector2(470, 472)]), 9.0, LIP, 0.5, 0.4, 0.2)
		K.brush(ci, _pts([Vector2(474, 462), Vector2(484, 476), Vector2(480, 490)]), 6.0, SKIN_SH, 0.5, 0.4, 0.3)
		K.brush(ci, _pts([Vector2(412, 504), Vector2(444, 504)]), 6.0, SKIN_SH, 0.5, 0.3, 0.3)
	else:
		K.brush(ci, _pts([Vector2(394, 486), Vector2(428, 490), Vector2(462, 480)]), 9.0, LIP, 0.5, 0.4, 0.2)
		K.brush(ci, _pts([Vector2(410, 502), Vector2(440, 504)]), 6.0, SKIN_SH, 0.5, 0.3, 0.3)
	# cheek and jaw line
	K.brush(ci, _pts([Vector2(566, 420), Vector2(552, 470), Vector2(520, 506)]), 8.0, SKIN_SH, 0.5, 0.3, 0.2)


# ---------------------------------------------------------------- happi coat (tinted in the game)
static func _happi(ci: CanvasItem) -> void:
	var body := _pts([Vector2(140, 1024), Vector2(185, 714), Vector2(245, 612), Vector2(380, 556), Vector2(462, 544),
		Vector2(548, 596), Vector2(628, 544), Vector2(724, 564), Vector2(832, 616), Vector2(892, 728), Vector2(936, 1024)])
	var v_cut := _pts([Vector2(452, 504), Vector2(650, 504), Vector2(560, 810), Vector2(548, 818)])
	for p in Geometry2D.clip_polygons(body, v_cut):
		if Geometry2D.is_polygon_clockwise(p):
			continue                                                # a hole (never here) is skipped
		K.part(ci, p, SH_BASE, SH_SHADE, SH_LIGHT, 8.0, Vector2(-36, -8), Vector2(16, -38))
	for seam in [_pts([Vector2(258, 628), Vector2(236, 804), Vector2(222, 1024)]),
			_pts([Vector2(816, 634), Vector2(842, 804), Vector2(858, 1024)])]:
		K.brush(ci, seam, 9.0, SH_FOLD, 0.5, 0.6, 0.6)
	for fold in [_pts([Vector2(330, 664), Vector2(352, 764), Vector2(360, 844)]),
			_pts([Vector2(706, 704), Vector2(690, 804), Vector2(684, 884)])]:
		K.brush(ci, fold, 8.0, SH_FOLD, 0.4, 0.2, 0.1)
	var lapels: Array = [_pts([Vector2(398, 552), Vector2(458, 542), Vector2(554, 812), Vector2(562, 1024), Vector2(498, 1024)]),
		_pts([Vector2(640, 542), Vector2(704, 558), Vector2(604, 1024), Vector2(560, 1024), Vector2(556, 808)])]
	for l in lapels:
		K.part(ci, l, SH_LAPEL, SH_LAPEL_SH, NONE, 7.0, Vector2(-12, 0))
	K.brush(ci, _pts([Vector2(430, 550), Vector2(506, 764), Vector2(530, 1024)]), 6.0, SH_LIGHT, 0.5, 0.8, 0.8)   # piping
	K.brush(ci, _pts([Vector2(672, 552), Vector2(600, 764), Vector2(582, 1024)]), 6.0, SH_LIGHT, 0.5, 0.8, 0.8)
