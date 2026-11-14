class_name FenderFit
extends RefCounted
## T-272 etapa 4b (docx do Marco, imagem 8: "para-lamas: refazer, mais modelos e alguns com LED; cada carga tem uma
## quantidade de rodas e fica em local diferente"): UM para-lama por eixo de tras e por lado, feito no jogo a partir da
## medida por raios do caminhao (encaixe `fenders_r/l`, blender/scripts/lib/t272b_measure.py):
##  - cada eixo traz o centro e o raio do pneu, a largura do rodado de fora, o lado de dentro do para-lama (pneu + 4,5 cm)
##    e, a cada 5 graus do arco (0 = para tras, 180 = para a frente), o espaco livre ate o fundo da carga, o chassi, o
##    tanque ou o para-barro de fabrica (sem o para-lama de fabrica, que some quando ha um novo: `stock_rings`);
##  - o arco existe onde cabe pelo menos T_MIN; a espessura encolhe onde o espaco aperta (encosta sem entrar) e o arco
##    para antes do que estiver no caminho (nunca atravessa o pneu nem a carga; nunca fica entre as rodas erradas);
##  - desenho no catalogo (`fender`): espessura, material da faixa, friso cromado da borda, frisos em cima, LED em
##    pontos ou neon na face de fora (cor da luz separada, DecoStyle).
## Uma malha por material (FrontMesh), LOD por distancia (FADE_M).

const FITS: Array[String] = ["fender"]
const T_MIN: float = 0.022            # m: arco mais fino que isto nao e feito (o espaco acabou)
const ROOM_GAP: float = 0.006         # m: folga ate o que estiver em volta (fundo da carga, chassi)
const MIN_RUN: int = 3                # trecho de arco com menos raios que isto nao e feito (15 graus)
const FADE_M: float = 120.0
const LIP: float = 0.004              # m: a face de fora sai isto alem do rodado (friso)


static func handles(entry: Dictionary) -> bool:
	return String(entry.get("fit", "")) in FITS


static func socket_name(entry: Dictionary, side: String) -> String:
	if side == "L" and entry.has("socket_left"):
		return String(entry["socket_left"])
	return String(entry.get("socket", ""))


## Monta os para-lamas deste lado (no `node`, filho do SOCKET_fenders_*). Devolve false se nenhum eixo coube.
## `model` (T-381, opcional) = modelo do caminhao: o lado de dentro do arco para antes da parede que sobra do para-lama
## de fabrica (`walls`); sem ele, o arco vai do rodado ate x_in como antes.
static func apply(node: Node3D, data: Dictionary, entry: Dictionary, side: String, model: Node3D = null) -> bool:
	var s: Dictionary = TruckSockets.socket(data, socket_name(entry, side))
	var src: Dictionary = FrontFit._take(node)
	node.scale = Vector3.ONE                       # (o lado esquerdo ja vem medido do lado dele: sem espelho)
	var sx: float = -1.0 if side == "L" else 1.0
	var spec: Dictionary = entry.get("fender", {})
	var mesh := FrontMesh.new()
	var n: int = 0
	var rings: Array = stock_rings(data) if model != null else []
	for a in s.get("axles", []):
		var wall: Array[float] = walls(model, a as Dictionary, sx, rings, outer_radii(a as Dictionary, float(spec.get("t", 0.05))))
		if _axle(mesh, a as Dictionary, sx, spec, wall):
			n += 1
	node.set_meta("fender_axles", n)
	if n == 0:
		node.visible = false
		return false
	var pivot: Vector3 = FrontFit._center(mesh)
	FrontFit._shift(mesh, -pivot)
	node.position = pivot - FrontFit._socket_pos(node)
	var mats: Dictionary = src["mats"]
	for m in mesh.order:
		if not mats.has(m):
			var nm := StandardMaterial3D.new()
			nm.resource_name = m
			mats[m] = nm
	for mi in mesh.commit(node, mats, String(entry.get("id", "fender"))):
		mi.visibility_range_end = FADE_M
		mi.visibility_range_end_margin = 10.0
		mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	node.set_meta("fender_tris", mesh.tris)
	return true


## Raio de fora do arco em cada raio medido (-1 = nao cabe). Contas puras (teste).
static func outer_radii(a: Dictionary, t: float) -> Array[float]:
	var r_in: float = float(a["r_in"])
	var out: Array[float] = []
	for q in a.get("room", []):
		var ro: float = r_in + t if q == null else minf(r_in + t, float(q) - ROOM_GAP)
		out.append(ro if ro - r_in >= T_MIN else -1.0)
	return out


## Trechos [i0, i1] (indices dos raios) onde o arco cabe, com pelo menos MIN_RUN raios.
static func runs(radii: Array[float]) -> Array:
	var out: Array = []
	var start: int = -1
	for i in radii.size() + 1:
		var ok: bool = i < radii.size() and radii[i] > 0.0
		if ok and start < 0:
			start = i
		elif not ok and start >= 0:
			if i - start >= MIN_RUN:
				out.append([start, i - 1])
			start = -1
	return out


static func _p(a: Dictionary, x: float, r: float, ang: float) -> Vector3:
	return Vector3(x, float(a["yc"]) + r * sin(ang), float(a["zc"]) + r * cos(ang))


static func _axle(mesh: FrontMesh, a: Dictionary, sx: float, spec: Dictionary, wall: Array[float] = []) -> bool:
	var t: float = float(spec.get("t", 0.05))
	var radii: Array[float] = outer_radii(a, t)
	var r_in: float = float(a["r_in"])
	var xa0: float = sx * (float(a["x_in"]) - 0.02)
	var xb: float = sx * float(a.get("x_lim", float(a["x_out"]) + 0.03))
	var xs: float = signf(sx)
	var xas: Array[float] = []                        # T-381: lado de dentro em cada raio (parede de fabrica = mais para fora)
	for i in radii.size():
		var xa_i: float = xa0
		if i < wall.size() and wall[i] > 0.0:
			xa_i = sx * maxf(absf(xa0), wall[i])
			if absf(xb) - absf(xa_i) < WALL_MIN_W:     # (sobra pouco por fora da parede: sem arco neste raio)
				radii[i] = -1.0
		xas.append(xa_i)
	var rs: Array = runs(radii)
	if rs.is_empty():
		return false
	var dang: float = deg_to_rad(float(a.get("dang", 5.0)))
	var band: String = String(spec.get("band", "deco_body"))
	var inner: String = String(spec.get("inner", "deco_trim"))
	var face: String = String(spec.get("face", "chrome"))
	for run in rs:
		var prev_xa: float = 0.0
		for i in range(int(run[0]), int(run[1])):
			var a0: float = i * dang
			var a1: float = (i + 1) * dang
			var r0: float = radii[i]
			var r1: float = radii[i + 1]
			var xa: float = xs * maxf(absf(xas[i]), absf(xas[i + 1]))     # (trecho inteiro por fora da parede)
			var nr: Vector3 = Vector3(0, sin((a0 + a1) * 0.5), cos((a0 + a1) * 0.5))
			mesh.quad_n(band, _p(a, xa, r0, a0), _p(a, xb, r0, a0), _p(a, xb, r1, a1), _p(a, xa, r1, a1), nr)
			mesh.quad_n(inner, _p(a, xa, r_in, a0), _p(a, xb, r_in, a0), _p(a, xb, r_in, a1), _p(a, xa, r_in, a1), -nr)
			mesh.quad_n(face, _p(a, xb, r_in, a0), _p(a, xb, r0, a0), _p(a, xb, r1, a1), _p(a, xb, r_in, a1), Vector3(xs, 0, 0))
			mesh.quad_n(inner, _p(a, xa, r_in, a0), _p(a, xa, r0, a0), _p(a, xa, r1, a1), _p(a, xa, r_in, a1), Vector3(-xs, 0, 0))
			_stripes(mesh, a, spec, xa, xb, r0, r1, a0, a1, nr)
			if i > int(run[0]) and absf(xa - prev_xa) > 0.001:   # T-381: degrau entre trechos de largura diferente
				var xw: float = xs * minf(absf(xa), absf(prev_xa))
				var xn: float = xs * maxf(absf(xa), absf(prev_xa))
				# (a face fica na ponta do trecho mais largo, virada para o mais estreito)
				var tn0: Vector3 = Vector3(0, cos(a0), -sin(a0)) * (1.0 if absf(xa) > absf(prev_xa) else -1.0)
				mesh.quad_n(inner, _p(a, xw, r_in, a0), _p(a, xn, r_in, a0), _p(a, xn, r0, a0), _p(a, xw, r0, a0), tn0)
			prev_xa = xa
		for k in [int(run[0]), int(run[1])]:          # tampas das pontas do trecho
			var ang: float = k * dang
			var ro: float = radii[k]
			var kk: int = k if k == int(run[0]) else k - 1
			var xa_k: float = xs * maxf(absf(xas[kk]), absf(xas[mini(kk + 1, xas.size() - 1)]))
			var tn: Vector3 = Vector3(0, cos(ang), -sin(ang)) * (1.0 if k == int(run[0]) else -1.0)
			mesh.quad_n(inner, _p(a, xa_k, r_in, ang), _p(a, xb, r_in, ang), _p(a, xb, ro, ang), _p(a, xa_k, ro, ang), -tn)
		_lights(mesh, a, spec, xb + xs * 0.002, radii, run, dang, xs)
	return true


## T-381 (AUDITORIA_PECAS 5.A.2): em 8 das 10 cargas o para-lama de fabrica e uma caixa larga (alubox, leve...); o jogo
## esconde so o anel dele (`stock_rings`) e as paredes de fora e de cima ficam: o arco novo, que ia do rodado ate x_in,
## ficava DENTRO dessa caixa (5 a 13 cm). Por raio do arco: raios de fora para dentro (x) na altura do arco, contra a
## lataria (sem pecas, sem rodas, sem o anel escondido); a 1a parede = |x| onde o lado de dentro do arco para (+ WALL_GAP).
## -1 = nada no caminho (fica o x_in de sempre). `radii` = raio de fora em cada raio (outer_radii).
const WALL_GAP: float = 0.004
const WALL_MIN_W: float = 0.03        # m: arco mais estreito que isto por fora da parede nao e feito


static func walls(model: Node3D, a: Dictionary, sx: float, rings: Array, radii: Array[float]) -> Array[float]:
	var out: Array[float] = []
	if model == null:
		return out
	var tm: TriangleMesh = PartSnap.truck_mesh(model)
	var tf: PackedVector3Array = PartSnap.truck_faces(model)
	var r_in: float = float(a["r_in"])
	var x_in: float = float(a["x_in"]) - 0.02
	var x_lim: float = float(a.get("x_lim", float(a["x_out"]) + 0.03))
	var dang: float = deg_to_rad(float(a.get("dang", 5.0)))
	for i in radii.size():
		var w: float = -1.0
		if radii[i] > 0.0:
			var ang: float = i * dang
			for rr in [r_in + 0.006, (r_in + radii[i]) * 0.5, radii[i] - 0.004]:
				var o: Vector3 = _p(a, sx * (x_lim + 0.02), float(rr), ang)
				var hx: float = _wall_hit(tm, tf, o, Vector3(-sx, 0.0, 0.0), x_lim + 0.02 - x_in, rings)
				if hx > x_in - 0.001:
					w = maxf(w, hx + WALL_GAP)
		out.append(w)
	return out


## |x| da 1a face no caminho do raio (pula as faces do anel escondido: os 3 vertices no anel); -1 se nada ate `reach`.
static func _wall_hit(tm: TriangleMesh, tf: PackedVector3Array, o: Vector3, d: Vector3, reach: float, rings: Array) -> float:
	var start: Vector3 = o
	for _k in 6:
		var h: Dictionary = tm.intersect_ray(start, d)
		if h.is_empty():
			return -1.0
		var p: Vector3 = h["position"]
		if (p - o).dot(d) > reach:
			return -1.0
		var fi: int = int(h["face_index"])
		var hidden: bool = false
		if not rings.is_empty() and fi >= 0 and fi * 3 + 2 < tf.size():
			hidden = in_ring(tf[fi * 3], rings) and in_ring(tf[fi * 3 + 1], rings) and in_ring(tf[fi * 3 + 2], rings)
		if not hidden:
			return absf(p.x)
		start = p + d * 0.001
	return -1.0


## Frisos em cima da faixa (`stripes`: posicoes de 0 = lado de dentro a 1 = lado de fora, largura `stripe_w`).
static func _stripes(mesh: FrontMesh, a: Dictionary, spec: Dictionary, xa: float, xb: float, r0: float, r1: float,
		a0: float, a1: float, nr: Vector3) -> void:
	var w: float = float(spec.get("stripe_w", 0.014))
	var mat: String = String(spec.get("stripe_mat", "chrome"))
	for f in spec.get("stripes", []):
		var xc: float = lerpf(xa, xb, float(f))
		var lo: float = xc - w * 0.5
		var hi: float = xc + w * 0.5
		mesh.quad_n(mat, _p(a, lo, r0 + 0.004, a0), _p(a, hi, r0 + 0.004, a0), _p(a, hi, r1 + 0.004, a1),
				_p(a, lo, r1 + 0.004, a1), nr)


## LED em pontos (`led`: passo, tamanho) ou neon continuo (`neon`: largura) na face de fora, no meio da espessura.
static func _lights(mesh: FrontMesh, a: Dictionary, spec: Dictionary, x: float, radii: Array[float], run: Array,
		dang: float, xs: float) -> void:
	var r_in: float = float(a["r_in"])
	var led: Dictionary = spec.get("led", {})
	if not led.is_empty():
		var step: float = float(led.get("step", 0.11))
		var size: float = float(led.get("size", 0.03))
		var acc: float = step * 0.5
		for i in range(int(run[0]), int(run[1])):
			var rm: float = (r_in + minf(radii[i], radii[i + 1])) * 0.5
			var seg: float = rm * dang
			while acc <= seg:
				var ang: float = (i + acc / seg) * dang
				var room: float = minf(radii[i], radii[i + 1]) - r_in
				if room >= size * 0.9:
					mesh.led(String(led.get("mat", "deco_led")), _p(a, x, (r_in + minf(radii[i], radii[i + 1])) * 0.5, ang),
							Vector3(xs, 0, 0), minf(size, room * 0.9))
				acc += step
			acc -= seg
	var neon: Dictionary = spec.get("neon", {})
	if not neon.is_empty():
		var w: float = float(neon.get("w", 0.016))
		var mat: String = String(neon.get("mat", "deco_neon"))
		for i in range(int(run[0]), int(run[1])):
			var rm0: float = (r_in + radii[i]) * 0.5
			var rm1: float = (r_in + radii[i + 1]) * 0.5
			var h0: float = minf(w, radii[i] - r_in - 0.006) * 0.5
			var h1: float = minf(w, radii[i + 1] - r_in - 0.006) * 0.5
			if h0 <= 0.002 or h1 <= 0.002:
				continue
			mesh.quad_n(mat, _p(a, x, rm0 - h0, i * dang), _p(a, x, rm0 + h0, i * dang),
					_p(a, x, rm1 + h1, (i + 1) * dang), _p(a, x, rm1 - h1, (i + 1) * dang), Vector3(xs, 0, 0))


## T-272 4b: aneis do para-lama de FABRICA (somem quando ha um para-lama novo: o novo ocupa o mesmo lugar). Um por eixo
## e lado com para-lama de fabrica medido: {zc, yc, r_lo, r_hi, x0, x1} (x com sinal).
static func stock_rings(data: Dictionary) -> Array:
	var out: Array = []
	for side in ["r", "l"]:
		var sx: float = 1.0 if side == "r" else -1.0
		for a in TruckSockets.socket(data, "fenders_" + side).get("axles", []):
			if float(a.get("stock", 0.0)) <= 0.0:
				continue
			var x0: float = sx * (float(a["x_in"]) - 0.08)
			var x1: float = sx * (float(a["x_out"]) + 0.08)
			out.append({"zc": float(a["zc"]), "yc": float(a["yc"]), "r_lo": float(a["r"]) + 0.01,
				"r_hi": float(a["stock"]) + 0.006, "x0": minf(x0, x1), "x1": maxf(x0, x1)})
	return out


static func in_ring(p: Vector3, rings: Array) -> bool:
	for g in rings:
		if p.x < float(g["x0"]) or p.x > float(g["x1"]) or p.y < float(g["yc"]) - 0.05:
			continue
		var d: float = Vector2(p.z - float(g["zc"]), p.y - float(g["yc"])).length()
		if d >= float(g["r_lo"]) and d <= float(g["r_hi"]):
			return true
	return false


## Problemas de encaixe: cada vertice numa caixa do encaixe, fora de toda zona protegida sem isencao e FORA DO PNEU
## (cilindro da zona da roda, mesmo isento na caixa), nunca abaixo de 0,10 m.
static func problems(model: Node3D, data: Dictionary, entry: Dictionary, node: Node3D, side: String) -> Array[String]:
	var probs: Array[String] = StripFit.problems(model, data, entry, node, side)
	var wheels: Array = []
	for z in data.get("protected", {}):
		if String(z).begins_with("wheel_"):
			wheels.append(data["protected"][z])
	var tire: int = 0
	var low: int = 0
	for mi in StripFit._meshes(node):
		var t: Transform3D = PartFit.rel_xform(mi, model)
		for v in mi.mesh.get_faces():
			var w: Vector3 = t * v
			if w.y < 0.10:
				low += 1
			for zv in wheels:
				var rd: Array = (zv as Dictionary).get("round", [])
				var bx: AABB = TruckSockets.aabb_of(zv["box"])
				if rd.size() == 3 and w.x >= bx.position.x and w.x <= bx.end.x \
						and Vector2(w.z - float(rd[0]), w.y - float(rd[1])).length() < float(rd[2]) - 0.002:
					tire += 1
					break
	if tire > 0:
		probs.append("%d vertices dentro do pneu" % tire)
	if low > 0:
		probs.append("%d vertices abaixo de 0,10 m" % low)
	return probs
