extends RefCounted
## T-479: ornaments A — palette, band materials (forged iron, chrome, gold, wood, lacquer, rose gold), bevels, rivets,
## twisted rope, paper shide, gothic lace, seigaiha waves, the kanji seal. Every colour is from the kit palette
## (docs/DIRECAO_UI.md) plus ROSE_GOLD (Miyuki, registered in docs/DECISOES.md).

const NIGHT := "#07080c"
const NAVY := "#0b1222"
const NAVY_L := "#14234a"
const WINE := "#5a0f22"
const WINE_L := "#a8343f"
const LACQ := "#2a120c"
const WOOD_L := "#6e4528"
const STEEL_D := "#1b2233"
const STEEL := "#8a93a8"
const CHROME := "#e3e8f2"
const GOLD := "#f5cc5a"
const GOLD_L := "#fff1b8"
const GOLD_D := "#8a5a12"
const BRONZE := "#cf8a4c"
const NEON := "#ff2e88"
const NEON_C := "#ffe1ef"
const CYAN := "#21e6ff"
const AMBER := "#ffb347"
const RED := "#ff3b30"
const PAPER := "#f1e8d2"
const STAMP := "#c8202f"
const ROSE_GOLD := "#e8a48a"

## Material -> gradient stops (top to bottom of the band: light from above).
const MATERIALS: Dictionary = {
	"iron": [[0.0, STEEL, 1.0], [0.18, STEEL_D, 1.0], [0.55, NIGHT, 1.0], [0.8, STEEL_D, 1.0], [1.0, NIGHT, 1.0]],
	"chrome": [[0.0, CHROME, 1.0], [0.3, STEEL, 1.0], [0.48, STEEL_D, 1.0], [0.56, STEEL, 1.0], [0.82, CHROME, 0.95], [1.0, STEEL, 1.0]],
	"gold": [[0.0, GOLD_L, 1.0], [0.25, GOLD, 1.0], [0.5, GOLD_D, 1.0], [0.56, GOLD, 1.0], [0.8, GOLD_D, 1.0], [1.0, LACQ, 1.0]],
	"dark_gold": [[0.0, GOLD, 1.0], [0.3, GOLD_D, 1.0], [0.6, LACQ, 1.0], [0.7, GOLD_D, 1.0], [1.0, NIGHT, 1.0]],
	"wood": [[0.0, BRONZE, 1.0], [0.3, WOOD_L, 1.0], [0.7, LACQ, 1.0], [1.0, LACQ, 1.0]],
	"lacquer": [[0.0, STEEL_D, 1.0], [0.12, NIGHT, 1.0], [0.6, NIGHT, 1.0], [0.85, NAVY, 1.0], [1.0, NIGHT, 1.0]],
	"red_lacquer": [[0.0, WINE_L, 1.0], [0.3, WINE, 1.0], [0.75, LACQ, 1.0], [1.0, NIGHT, 1.0]],
	"navy": [[0.0, NAVY_L, 1.0], [0.5, NAVY, 1.0], [1.0, NIGHT, 1.0]],
	"rose_gold": [[0.0, GOLD_L, 1.0], [0.3, ROSE_GOLD, 1.0], [0.5, BRONZE, 1.0], [0.58, ROSE_GOLD, 1.0], [0.85, BRONZE, 1.0], [1.0, WINE_L, 1.0]],
	"steel": [[0.0, STEEL, 1.0], [0.3, STEEL_D, 1.0], [1.0, NIGHT, 1.0]],
}


## Filled band d0..d1 of a material, with an inset bevel (dark inner top, light outer top).
static func band(doc, sh, d0: float, d1: float, material: String, bevel: bool = true) -> void:
	var yr: Vector2 = sh.y_range(d1)
	doc.evenodd(sh.band_d(d0, d1), doc.lin(Vector2(0, yr.x), Vector2(0, yr.y), MATERIALS[material]))
	if bevel:
		edge(doc, sh, d1, 1.6, true)
		edge(doc, sh, d0, 1.6, false)


## Lit edge line on the outline at d: outer = light on top / dark below; inner (inset) = the opposite.
static func edge(doc, sh, d: float, width: float, outer: bool, light: String = CHROME, dark: String = NIGHT) -> void:
	var yr: Vector2 = sh.y_range(d)
	var a: String = light if outer else dark
	var b: String = dark if outer else light
	doc.stroke(sh.outline_d(d), doc.lin(Vector2(0, yr.x), Vector2(0, yr.y), [[0.0, a, 0.9], [0.5, a, 0.35], [1.0, b, 0.9]]), width)


## Thin lines along the band (brushed metal / pinstripe / wood grain when wavy).
static func lines(doc, sh, d0: float, d1: float, n: int, col: String, width: float, opacity: float, alt: String = "") -> void:
	for i in n:
		var d: float = lerpf(d0, d1, (float(i) + 0.5) / n)
		doc.stroke(sh.outline_d(d), alt if (alt != "" and i % 2 == 1) else col, width, opacity)


## Wavy grain (wood): lines that drift in and out across the band.
static func grain(doc, sh, d0: float, d1: float, n: int, col: String, opacity: float, seed_: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	for i in n:
		var base: float = lerpf(d0 + 2.0, d1 - 2.0, rng.randf())
		var pts := PackedVector2Array()
		var waves: float = rng.randf_range(3.0, 7.0)
		var ph: float = rng.randf() * TAU
		var t0: float = rng.randf()
		var span: float = rng.randf_range(0.25, 0.6)
		for k in 60:
			var u: float = float(k) / 59.0
			var d: float = clampf(base + sin(u * waves * TAU + ph) * (d1 - d0) * 0.18, d0 + 1.0, d1 - 1.0)
			pts.append(sh.at(t0 + u * span, d))
		doc.stroke(doc.poly_d(pts, false), col, rng.randf_range(0.6, 1.4), opacity)


## Hammer dents (forged iron): small dark/light ellipse pairs.
static func dents(doc, sh, d0: float, d1: float, n: int, seed_: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	for i in n:
		var sm: Dictionary = sh.sample(rng.randf(), rng.randf_range(d0 + 4.0, d1 - 4.0))
		var r: float = rng.randf_range(3.0, 6.5)
		var ang: float = rad_to_deg(sm["tan"].angle())
		doc.ellipse(sm["p"] + Vector2(0.8, 1.2), r, r * 0.6, ang, NIGHT, 'opacity="0.35"')
		doc.ellipse(sm["p"], r * 0.8, r * 0.45, ang, CHROME, 'opacity="0.08"')


## Rivet / stud with a point of light.
static func rivet(doc, c: Vector2, r: float, metal: String = "brass") -> void:
	var cols: Array = [GOLD_D, GOLD, GOLD_L] if metal == "brass" else ([STEEL_D, STEEL, CHROME] if metal == "steel" else [NIGHT, STEEL_D, STEEL])
	doc.circle(c + Vector2(0.6, 1.0), r, NIGHT, 'opacity="0.55"')
	doc.circle(c, r, cols[0])
	doc.circle(c, r * 0.78, doc.rad(c - Vector2(r, r) * 0.35, r * 1.4, [[0.0, cols[2], 1.0], [0.45, cols[1], 1.0], [1.0, cols[0], 1.0]]))
	doc.circle(c - Vector2(r, r) * 0.3, r * 0.22, CHROME if metal != "brass" else GOLD_L, 'opacity="0.9"')


static func rivets(doc, sh, d: float, n: int, r: float, metal: String = "brass", t0: float = 0.0, skip: Array = []) -> void:
	for t in sh.spread(n, t0):
		var near: bool = false
		for s in skip:
			near = near or absf(wrapf(t - float(s), -0.5, 0.5)) < 0.03
		if not near:
			rivet(doc, sh.at(t, d), r, metal)


## Twisted rope along the outline (shimenawa): base strip + slanted strands.
static func rope(doc, sh, d: float, w: float, cols: Array, t0: float = 0.0, t1: float = 1.0) -> void:
	var full: bool = is_equal_approx(t1 - t0, 1.0)
	if full:
		doc.evenodd(sh.band_d(d - w * 0.5, d + w * 0.5), cols[0])
	else:
		doc.poly(sh.strip(t0, t1, d, w, w), cols[0])
	var per: float = sh.perimeter(d) * (t1 - t0)
	var n: int = int(per / (w * 0.62))
	for i in n:
		var sm: Dictionary = sh.sample(t0 + (t1 - t0) * (float(i) + 0.5) / n, d)
		var ang: float = rad_to_deg(sm["tan"].angle()) + 38.0
		doc.ellipse(sm["p"], w * 0.52, w * 0.2, ang, cols[1], 'stroke="%s" stroke-width="0.9" stroke-opacity="0.8"' % cols[2])
		doc.ellipse(sm["p"] - sm["n"] * w * 0.08, w * 0.3, w * 0.07, ang, cols[3] if cols.size() > 3 else cols[1], 'opacity="0.8"')


## Paper zigzag (shide) hanging straight down from p.
static func shide(doc, p: Vector2, s: float, edge_col: String = STEEL_D) -> void:
	var pts := PackedVector2Array([p + Vector2(-s * 0.3, 0), p + Vector2(s * 0.3, 0), p + Vector2(s * 0.3, s * 0.8),
		p + Vector2(s * 0.75, s * 0.8), p + Vector2(s * 0.75, s * 1.7), p + Vector2(s * 0.15, s * 1.7), p + Vector2(s * 0.15, s * 2.6),
		p + Vector2(s * 0.6, s * 2.6), p + Vector2(s * 0.6, s * 3.5), p + Vector2(-s * 0.05, s * 3.5), p + Vector2(-s * 0.05, s * 1.0),
		p + Vector2(-s * 0.3, s * 1.0)])
	doc.poly(pts, PAPER, 'stroke="%s" stroke-width="0.8" stroke-opacity="0.6"' % edge_col)


## Gothic lace on the outer edge: scallops with a hole and a picot, then a row of small rings inside the band.
static func lace(doc, sh, d_edge: float, s: float, thread: String, hi: String) -> void:
	var n: int = int(sh.perimeter(d_edge) / (s * 1.7))
	for i in n:
		var sm: Dictionary = sh.sample(float(i) / n, d_edge)
		var c: Vector2 = sm["p"]
		doc.circle(c, s, thread, 'stroke="%s" stroke-width="0.8" stroke-opacity="0.7"' % hi)
		doc.circle(c + sm["n"] * s * 0.15, s * 0.42, WINE, 'opacity="0.9"')
		doc.circle(c + sm["n"] * s * 1.15, s * 0.22, hi)


## Seigaiha waves clipped to the band: rows of concentric circles.
static func seigaiha(doc, sh, d0: float, d1: float, s: float, base: String, line: String) -> void:
	doc.open_g(doc.clip(sh.band_d(d0, d1)).strip_edges())
	doc.evenodd(sh.band_d(d0, d1), base)
	var rows: int = int(ceil((d1 - d0) / (s * 0.5))) + 1
	for row in rows:
		var d: float = d0 + row * s * 0.5
		var n: int = int(sh.perimeter(d) / s)
		for i in n:
			var c: Vector2 = sh.at((float(i) + (0.5 if row % 2 == 1 else 0.0)) / n, d)
			doc.circle(c, s * 0.62, base)
			for k in 3:
				doc.ring(c, s * (0.56 - k * 0.15), line, 1.1, 0.95)
	doc.close_g()


## The kanji seal: plate + border + inner engraved ring. The kanji is a separate layer (BossFrames.show_kanji).
static func seal(doc, c: Vector2, r: float, plate: String, border: String, inner: String) -> void:
	doc.circle(c + Vector2(0, 2), r + 3.0, NIGHT, 'opacity="0.55"')
	doc.circle(c, r + 2.5, border)
	doc.circle(c, r, doc.rad(c - Vector2(0, r * 0.5), r * 1.6, [[0.0, plate, 1.0], [1.0, NIGHT, 1.0]]))
	doc.ring(c, r - 4.0, inner, 1.2, 0.85)
	doc.ring(c, r + 2.5, NIGHT, 0.8, 0.7)
