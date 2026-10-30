class_name FrontShape
extends RefCounted
## T-272 etapa 4a: contas puras (sem arvore de cena) da extensao do para-choque e dos farois auxiliares sobre a grade
## da frente do para-choque (BumperFace). Usadas na montagem, nos testes e na regra "cabe?" (PartRules: o servidor
## decide se os farois cabem no para-choque de fabrica pela mesma conta).

const LIP_FLOOR: float = 0.14          # m: a extensao nunca desce abaixo disto (vao livre; o bau afunda ate ~0,12 m)
const LIP_BOTTOM_TOL: float = 0.03     # m: coluna cujo fundo fica mais alto que o fundo do meio + isto = sem extensao
const LIP_STEP: float = 0.05           # m: degrau entre colunas maior que isto quebra a extensao em pedacos
const LIP_MIN: float = 0.30            # m: pedaco mais curto que isto nao entra
const AUX_X: Vector2 = Vector2(0.30, 0.88)   # faixa (fracao da meia largura) onde o farol auxiliar pode ficar
const AUX_PREF_X: float = 0.62         # fracao preferida da meia largura
const AUX_MARGIN: float = 0.03         # m: folga em volta do farol sem luz da peca, sem vao e plano
const AUX_FLAT: float = 0.05           # m: variacao maxima do z da frente atras do farol (o farol inclina junto)
const AUX_TOP_GAP: float = 0.02        # m: o farol fica isto abaixo do topo do para-choque
const AUX_R_MIN: float = 0.08          # m: o farol encolhe ate este raio para caber (= o lugar que a regra "cabe?" exige)


## Fundo do meio do para-choque: mediana do fundo das colunas do terco central.
static func mid_bottom(f: Dictionary) -> float:
	var nx: int = int(f["nx"])
	var vals: Array[float] = []
	for i in range(nx / 3, nx - nx / 3 + 1):
		var j: int = BumperFace.bottom_row(f, i)
		if j >= 0:
			vals.append(BumperFace.yj(f, j))
	if vals.is_empty():
		return NAN
	vals.sort()
	return vals[vals.size() / 2]


## Pedacos da extensao: [{i0, i1, y_top, y_bot, z: [z das costas por coluna]}]. A extensao cobre a faixa de baixo da
## frente (`up` m acima do fundo do meio) e desce ate `drop` m abaixo dele (sem passar de LIP_FLOOR); as costas ficam no
## ponto mais a frente de cada coluna nessa faixa (nada entra no para-choque) e so onde a coluna chega ao fundo do meio
## (nada fica pendurado sem para-choque atras).
static func lip_spans(f: Dictionary, up: float, drop: float) -> Array:
	var out: Array = []
	if f.is_empty():
		return out
	var yb: float = mid_bottom(f)
	if is_nan(yb):
		return out
	var y_top: float = yb + up
	var y_bot: float = maxf(LIP_FLOOR, yb - drop)
	var j1: int = BumperFace.row(f, y_top)
	var nx: int = int(f["nx"])
	var cols: Array = []                          # [i, z] das colunas que servem
	for i in nx + 1:
		var jb: int = BumperFace.bottom_row(f, i)
		if jb < 0 or BumperFace.yj(f, jb) > yb + LIP_BOTTOM_TOL:
			cols.append(null)
			continue
		var zmin: float = INF
		var ymin: float = 0.0
		var full: bool = true
		for j in range(jb, j1 + 1):
			var z: float = BumperFace.zat(f, i, j)
			if is_nan(z):
				full = false
				break
			if z < zmin:
				zmin = z
				ymin = BumperFace.yj(f, j)
		cols.append([i, zmin, ymin] if full and zmin < INF else null)
	var cur: Array = []
	for k in cols.size():
		var c: Variant = cols[k]
		if c != null and not cur.is_empty() and absf(float(c[1]) - float(cur[-1][1])) > LIP_STEP:
			_flush(out, cur, f, y_top, y_bot)
			cur = []
		if c != null:
			cur.append(c)
		elif not cur.is_empty():
			_flush(out, cur, f, y_top, y_bot)
			cur = []
	if not cur.is_empty():
		_flush(out, cur, f, y_top, y_bot)
	return _symmetric(out, f)


static func _flush(out: Array, cur: Array, f: Dictionary, y_top: float, y_bot: float) -> void:
	var w: float = BumperFace.xi(f, int(cur[-1][0])) - BumperFace.xi(f, int(cur[0][0]))
	if w < LIP_MIN:
		return
	var zs: Array[float] = []
	var ys: Array[float] = []
	for c in cur:
		zs.append(float(c[1]))
		ys.append(float(c[2]) if c.size() > 2 else (y_top + y_bot) * 0.5)
	out.append({"i0": int(cur[0][0]), "i1": int(cur[-1][0]), "y_top": y_top, "y_bot": y_bot, "z": zs, "zy": ys})


## Fica so o que existe dos dois lados (a extensao e simetrica como o para-choque).
static func _symmetric(spans: Array, f: Dictionary) -> Array:
	var nx: int = int(f["nx"])
	var ok: Array[bool] = []
	ok.resize(nx + 1)
	ok.fill(false)
	var zz: Array = []
	zz.resize(nx + 1)
	var yy: Array = []
	yy.resize(nx + 1)
	for s in spans:
		for i in range(int(s["i0"]), int(s["i1"]) + 1):
			ok[i] = true
			zz[i] = (s["z"] as Array)[i - int(s["i0"])]
			yy[i] = (s["zy"] as Array)[i - int(s["i0"])]
	var out: Array = []
	var cur: Array = []
	for i in nx + 1:
		var good: bool = ok[i] and ok[nx - i]
		if good:                                   # (extensao nos dois lados; o fundo de cada coluna e o deste lado: encosta)
			cur.append([i, float(zz[i]), float(yy[i])])
		if (not good or i == nx) and not cur.is_empty():
			var y_top: float = float(spans[0]["y_top"])
			var y_bot: float = float(spans[0]["y_bot"])
			_flush(out, cur, f, y_top, y_bot)
			cur = []
	return out


## Lugar do farol auxiliar do lado direito (+x) com raio `r` (o esquerdo e o espelho): {x, y, z, yaw, pitch, r} ou {}.
## Procura na faixa AUX_X da meia largura, da metade de baixo ate o topo - raio - AUX_TOP_GAP: a frente atras do farol
## (raio + AUX_MARGIN) tem de existir inteira, sem luz da peca (lanterna, LED, neon, seta, placa), plana ate AUX_FLAT,
## e o espelho do lado esquerdo tambem. Prefere x perto de AUX_PREF_X e y no meio. O farol encolhe ate AUX_R_MIN.
## `y_cap`: o farol nunca passa desta altura (topo do encaixe do para-choque = 3 cm abaixo do farol mais baixo da cabine;
## o para-choque classico de ponto fixo pode ficar na frente do farol nas cabines de farol baixo).
static func aux_spot(f: Dictionary, r: float, y_cap: float = INF) -> Dictionary:
	if f.is_empty():
		return {}
	var rr: float = r
	while rr >= AUX_R_MIN - 1e-4:
		var s: Dictionary = _aux_try(f, rr, y_cap)
		if not s.is_empty():
			return s
		rr -= 0.01
	return {}


static func _aux_try(f: Dictionary, r: float, y_cap: float = INF) -> Dictionary:
	var hw: float = float(f["x"][1])
	var yb: float = mid_bottom(f)
	if is_nan(yb):
		return {}
	var top: float = minf(float(f["y"][1]), y_cap)
	var y_lo: float = yb + r + AUX_MARGIN
	var y_hi: float = top - r - AUX_TOP_GAP
	if y_hi < y_lo:
		return {}
	var best: Dictionary = {}
	var best_cost: float = INF
	var y_mid: float = (y_lo + y_hi) * 0.5
	var nx: int = int(f["nx"])
	for i in nx + 1:
		var x: float = BumperFace.xi(f, i)
		if x < AUX_X.x * hw or x > AUX_X.y * hw:
			continue
		for j in int(f["ny"]) + 1:
			var y: float = BumperFace.yj(f, j)
			if y < y_lo - 1e-4 or y > y_hi + 1e-4:
				continue
			var cost: float = absf(x / hw - AUX_PREF_X) * 2.0 + absf(y - y_mid)
			if cost >= best_cost:
				continue
			var a: Dictionary = _window(f, x, y, r + AUX_MARGIN)
			if a.is_empty():
				continue
			var b: Dictionary = _window(f, -x, y, r + AUX_MARGIN)
			if b.is_empty():
				continue
			best_cost = cost
			best = {"x": x, "y": y, "z": minf(float(a["z"]), float(b["z"])), "yaw": float(a["yaw"]), "pitch": float(a["pitch"]), "r": r,
				"zc": [float(a["zc"]), float(b["zc"])]}           # (z da frente no centro: direita, esquerda)
	return best


## Janela quadrada de meia largura `h` em volta de (x, y): frente inteira, sem luz e plana. Devolve {z mais a frente,
## yaw, pitch (inclinacao da frente, rad)} ou {}.
static func _window(f: Dictionary, x: float, y: float, h: float) -> Dictionary:
	var i0: int = BumperFace.col(f, x - h)
	var i1: int = BumperFace.col(f, x + h)
	var j0: int = BumperFace.row(f, y - h)
	var j1: int = BumperFace.row(f, y + h)
	if BumperFace.xi(f, i0) > x - h + 0.021 or BumperFace.xi(f, i1) < x + h - 0.021:
		return {}                                     # (a janela sai da grade)
	var zmin: float = INF
	var zmax: float = -INF
	var sx: float = 0.0
	var sxx: float = 0.0
	var sxz: float = 0.0
	var sy: float = 0.0
	var syy: float = 0.0
	var syz: float = 0.0
	var sz: float = 0.0
	var n: int = 0
	for j in range(j0, j1 + 1):
		for i in range(i0, i1 + 1):
			var z: float = BumperFace.zat(f, i, j)
			if is_nan(z) or BumperFace.lit_at(f, i, j):
				return {}
			zmin = minf(zmin, z)
			zmax = maxf(zmax, z)
			var dx: float = BumperFace.xi(f, i) - x
			var dy: float = BumperFace.yj(f, j) - y
			sx += dx
			sxx += dx * dx
			sxz += dx * z
			sy += dy
			syy += dy * dy
			syz += dy * z
			sz += z
			n += 1
	if n < 4 or zmax - zmin > AUX_FLAT:
		return {}
	var mz: float = sz / n
	var kx: float = (sxz - sx * mz) / maxf(sxx - sx * sx / n, 1e-6)       # dz/dx
	var ky: float = (syz - sy * mz) / maxf(syy - sy * sy / n, 1e-6)       # dz/dy
	return {"z": zmin, "yaw": atan(kx), "pitch": atan(ky), "zc": BumperFace.zat(f, BumperFace.col(f, x), BumperFace.row(f, y))}


## Topo permitido dos farois auxiliares neste caminhao (encaixe do para-choque; sem ele, sem limite).
static func aux_cap(data: Dictionary) -> float:
	var a: Array = TruckSockets.socket(data, "front_bumper").get("anchor", [])
	return float(a[1]) if a.size() > 1 else INF
