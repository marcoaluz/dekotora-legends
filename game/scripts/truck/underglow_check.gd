class_name UnderglowCheck
extends RefCounted
## T-291: conferencia e MEDIDA do neon de chao (UnderglowFit) na malha real de cada caminhao, sem tela.
##  - `measure(model, data)`: o que esta na linha do neon (suporte do tanque, para-barro e para-lama de fabrica do Canter,
##    caixa de bateria...) em cada lado -> trechos de z bloqueados (tabela UnderglowFit.TABLE, gravada por
##    tools_dev/measure_underglow_t291.gd; o jogo e o servidor so leem a tabela, nada de raios em tempo de jogo);
##  - T-386: `ceil` = o fundo do que esta EM CIMA da linha (carroceria/chassi), medido por raios para cima ao longo da
##    linha de antes: a altura que cobre a maior parte dela (moda em faixas de CEIL_BIN; a mais baixa das 2 laterais). A
##    linha sobe ate encostar nele (UnderglowFit.layout) e os bloqueios sao medidos JA na altura nova (o que fica mais
##    baixo que o `ceil` - para-lama de fabrica, tanque, travessa - sai da linha);
##  - `problems(...)`: pneu/zonas protegidas, chao e lataria (caixa de cada elemento x triangulos do caminhao).
## Malha do caminhao sem rodas, SOCKET_/MOUNT_/acc_ (pecas montadas), LODs, lampadas (o neon e as luzinhas de fabrica
## saem no jogo, StockClean) e brilhos.

const BLOCK_GAP: float = 0.05        # m de folga de cada lado do que esta na linha do neon
const SLAB_X: float = 0.06           # m para cada lado da linha (canal/trilho de 9 cm + LED)
const SLAB_Y: float = 0.01           # m abaixo de UnderglowFit.Y_LO
const SLAB_TOP: float = 0.001        # m acima de Y_HI (T-386: menor que TOP_GAP, senao o fundo em que a peca encosta bloqueia tudo)
const BAND_X: Vector2 = Vector2(0.45, 1.5)   # |x| da faixa do baixo da lateral (cache de triangulos)
const BAND_Y: Vector2 = Vector2(0.05, 1.3)   # T-386: ate acima do fundo da carroceria (0,84-0,95 m)
const CEIL_BIN: float = 0.01         # m: faixa da moda do fundo de cima
const CEIL_DZ: float = 0.02          # m: passo dos raios ao longo da linha
const CEIL_XS: Array[float] = [-0.06, -0.03, 0.0, 0.03, 0.06]   # x dos raios na largura da laje SLAB_X (o mais baixo vale)

static var _band_key: String = ""
static var _band: Dictionary = {}    # sx -> Array de [a, b, c]


## Trechos bloqueados de cada lado {"r": [[z0, z1]...], "l": [...]} (z do modelo, ja com BLOCK_GAP, juntados) e o fundo
## de cima {"ceil": y} (T-386; sem ele a linha fica onde era).
static func measure(model: Node3D, data: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	var top: float = ceiling(model, data)
	if top > 0.0:
		out["ceil"] = snappedf(top, 0.001)
	for side in ["R", "L"]:
		var lay: Dictionary = UnderglowFit.layout(data, side, false, top if top > 0.0 else UnderglowFit.NO_LIFT)
		if lay.is_empty():
			continue
		var x: float = float(lay["x"])
		var y: float = float(lay["y"])
		var iv: Array = []
		for tr in band_tris(model, float(lay["sx"]), String(data.get("model", ""))):
			var zr: Vector2 = clip_z(tr[0], tr[1], tr[2], x - SLAB_X, x + SLAB_X, y + UnderglowFit.Y_LO - SLAB_Y,
					y + UnderglowFit.Y_HI + SLAB_TOP)
			if zr.x <= zr.y:
				iv.append(Vector2(zr.x - BLOCK_GAP, zr.y + BLOCK_GAP))
		var merged: Array = []
		for v in merge(iv):
			merged.append([snappedf((v as Vector2).x, 0.001), snappedf((v as Vector2).y, 0.001)])
		out[side.to_lower()] = merged
	return out


## T-386: fundo do que esta em cima da linha do neon (os 2 lados; -1 = nada em cima). Raios para cima de CEIL_DZ em CEIL_DZ
## ao longo dos trechos da linha de antes (no x da linha subida, UnderglowFit.line_x), nos CEIL_XS da largura do canal (por z vale o mais baixo); por lado, a faixa de
## CEIL_BIN com mais raios (moda) e o mais baixo dela; do caminhao, o mais baixo dos 2 lados.
static func ceiling(model: Node3D, data: Dictionary) -> float:
	var best: float = INF
	for side in ["R", "L"]:
		var lay: Dictionary = UnderglowFit.layout(data, side, false, UnderglowFit.NO_LIFT)
		if lay.is_empty():
			continue
		var faces := PackedVector3Array()
		for tr in band_tris(model, float(lay["sx"]), String(data.get("model", ""))):
			faces.append_array(PackedVector3Array([tr[0], tr[1], tr[2]]))
		if faces.is_empty():
			continue
		var tm := TriangleMesh.new()
		tm.create_from_faces(faces)
		var x: float = UnderglowFit.line_x(TruckSockets.socket(data, "side_skirts_" + side.to_lower()), float(lay["sx"]), true)
		var y0: float = float(lay["y"]) + UnderglowFit.Y_HI + 0.0005
		var hs: Array[float] = []
		for sp in lay["spans"]:
			var v: Vector2 = sp
			var z: float = v.x + CEIL_DZ * 0.5
			while z < v.y:
				var low: float = INF
				for dx in CEIL_XS:
					var r: Dictionary = tm.intersect_ray(Vector3(x + dx, y0, z), Vector3.UP)
					if not r.is_empty():
						low = minf(low, (r["position"] as Vector3).y)
				if low < INF:
					hs.append(low)
				z += CEIL_DZ
		var m: float = mode_low(hs, CEIL_BIN)
		if m < INF:
			best = minf(best, m)
	return best if best < INF else -1.0


## O mais baixo da faixa (de largura `bin`) com mais valores; empate = a faixa mais baixa. INF se vazio.
static func mode_low(vals: Array[float], bin: float) -> float:
	var count: Dictionary = {}
	var low: Dictionary = {}
	for v in vals:
		var k: int = int(floor(v / bin))
		count[k] = int(count.get(k, 0)) + 1
		low[k] = minf(float(low.get(k, INF)), v)
	var pick: int = 0
	var n: int = 0
	var found: bool = false
	for k in count:
		if int(count[k]) > n or (int(count[k]) == n and int(k) < pick):
			pick = int(k)
			n = int(count[k])
			found = true
	return float(low[pick]) if found else INF


## Junta intervalos (Vector2) que se cruzam; devolve em ordem.
static func merge(iv: Array) -> Array:
	var s: Array = iv.duplicate()
	s.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	var out: Array = []
	for v in s:
		if not out.is_empty() and (v as Vector2).x <= (out[-1] as Vector2).y:
			out[-1] = Vector2((out[-1] as Vector2).x, maxf((out[-1] as Vector2).y, (v as Vector2).y))
		else:
			out.append(v)
	return out


## Faixa [z] do pedaco do triangulo dentro da laje x0..x1, y0..y1 (Sutherland-Hodgman); x > y = nao entra.
static func clip_z(a: Vector3, b: Vector3, c: Vector3, x0: float, x1: float, y0: float, y1: float) -> Vector2:
	var poly: Array[Vector3] = [a, b, c]
	for pl in [[0, x0, 1.0], [0, x1, -1.0], [1, y0, 1.0], [1, y1, -1.0]]:
		var ax: int = int(pl[0])
		var lim: float = float(pl[1])
		var sg: float = float(pl[2])
		var nxt: Array[Vector3] = []
		for i in poly.size():
			var p: Vector3 = poly[i]
			var q: Vector3 = poly[(i + 1) % poly.size()]
			var dp: float = (p[ax] - lim) * sg
			var dq: float = (q[ax] - lim) * sg
			if dp >= 0.0:
				nxt.append(p)
			if (dp >= 0.0) != (dq >= 0.0):
				nxt.append(p.lerp(q, dp / (dp - dq)))
		poly = nxt
		if poly.is_empty():
			return Vector2(1, 0)
	var lo: float = INF
	var hi: float = -INF
	for p in poly:
		lo = minf(lo, p.z)
		hi = maxf(hi, p.z)
	return Vector2(lo, hi)


## Triangulos do caminhao na faixa do baixo da lateral `sx` (cache: um caminhao por vez).
static func band_tris(model: Node3D, sx: float, stem: String) -> Array:
	var key: String = "%d|%s" % [model.get_instance_id(), stem]
	if key != _band_key:
		_band_key = key
		_band.clear()
	if _band.has(sx):
		return _band[sx]
	var region := AABB(Vector3(minf(sx * BAND_X.x, sx * BAND_X.y), BAND_Y.x, -40.0),
			Vector3(BAND_X.y - BAND_X.x, BAND_Y.y - BAND_Y.x, 50.0))
	var out: Array = []
	for c in model.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = c as MeshInstance3D
		if mi.mesh == null or PartFitSeat._skip_truck(mi, model) or mi.has_meta("lod") or not mi.visible:
			continue
		var t: Transform3D = PartFit.rel_xform(mi, model)
		if not (t * mi.mesh.get_aabb()).intersects(region):
			continue
		for s in mi.mesh.get_surface_count():
			var mat: Material = mi.get_active_material(s)
			var nm: String = mat.resource_name if mat != null else ""
			if nm.begins_with("lamp_") or nm.begins_with("glow_"):
				continue
			var arr: Array = mi.mesh.surface_get_arrays(s)
			var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var cnt: int = idx.size() if not idx.is_empty() else v.size()
			for i in range(0, cnt - 2, 3):
				var a: Vector3 = t * v[idx[i] if not idx.is_empty() else i]
				var b: Vector3 = t * v[idx[i + 1] if not idx.is_empty() else i + 1]
				var d: Vector3 = t * v[idx[i + 2] if not idx.is_empty() else i + 2]
				if AABB(a, Vector3.ZERO).expand(b).expand(d).intersects(region):
					out.append([a, b, d])
	_band[sx] = out
	return out


## Problemas de encaixe de um lado montado: (1) nenhum vertice dentro do pneu nem de zona protegida, (2) nada abaixo de
## UnderglowFit.FLOOR_MIN (fora a mancha no chao), (3) nenhuma caixa de elemento cruza a lataria/chassi.
static func problems(model: Node3D, data: Dictionary, node: Node3D, side: String) -> Array[String]:
	var probs: Array[String] = []
	var zones: Array = []
	for z in data.get("protected", {}):
		var zv: Dictionary = data["protected"][z]
		if not PartFit._exempt("underglow", zv):
			zones.append([String(z), TruckSockets.aabb_of(zv["box"]), zv])
	var hit: Dictionary = {}
	var low: int = 0
	var total: int = 0
	var boxes: Array[AABB] = []
	for mi in StripFit._meshes(node):
		var glow: bool = UnderglowFit.is_floor_glow(mi)
		var t: Transform3D = PartFit.rel_xform(mi, model)
		var f: PackedVector3Array = mi.mesh.get_faces()
		for i in f.size():
			var w: Vector3 = t * f[i]
			total += 1
			if not glow and w.y < UnderglowFit.FLOOR_MIN:
				low += 1
			for z in zones:
				if PartFit.zone_has(z[2], z[1], w):
					hit[z[0]] = true
		if not glow:
			boxes.append_array(element_boxes(f, t))
	if total == 0:
		probs.append("peca sem malha")
	if low > 0:
		probs.append("%d vertices abaixo de %.2f m" % [low, UnderglowFit.FLOOR_MIN])
	for z in hit:
		probs.append("cobre a zona protegida %s" % z)
	var n_hit: int = hits(band_tris(model, -1.0 if side == "L" else 1.0, String(data.get("model", ""))), boxes)
	if n_hit > 0:
		probs.append("%d elementos cruzam a lataria/chassi (lado %s)" % [n_hit, side])
	return probs


## Caixas dos elementos soltos da malha: triangulos seguidos que se tocam viram uma caixa (o canal, o tubo e cada LED de
## um trecho; a FrontMesh grava cada elemento de uma vez).
static func element_boxes(f: PackedVector3Array, t: Transform3D) -> Array[AABB]:
	var out: Array[AABB] = []
	var cur := AABB()
	var open: bool = false
	for i in range(0, f.size(), 3):
		var tb := AABB(t * f[i], Vector3.ZERO).expand(t * f[i + 1]).expand(t * f[i + 2])
		if open and tb.grow(0.002).intersects(cur):
			cur = cur.merge(tb)
		else:
			if open:
				out.append(cur)
			cur = tb
			open = true
	if open:
		out.append(cur)
	return out


## Quantas caixas cruzam algum dos triangulos `tris` ([a, b, c]).
static func hits(tris: Array, boxes: Array[AABB]) -> int:
	var n: int = 0
	for b in boxes:
		var bb: AABB = shrunk(b)
		for tr in tris:
			if tri_hits_box(tr[0], tr[1], tr[2], bb):
				n += 1
				break
	return n


## Caixa 1 mm menor de cada lado (encostar nao conta); eixo achatado (LED = quadrado) fica com 2 mm.
static func shrunk(b: AABB) -> AABB:
	var lo: Vector3 = b.position
	var hi: Vector3 = b.end
	for k in 3:
		if hi[k] - lo[k] > 0.004:
			lo[k] += 0.001
			hi[k] -= 0.001
		else:
			var m: float = (lo[k] + hi[k]) * 0.5
			lo[k] = m - 0.001
			hi[k] = m + 0.001
	return AABB(lo, hi - lo)


## O triangulo a-b-c cruza a caixa? (vertice dentro, aresta do triangulo pela caixa ou aresta da caixa pelo triangulo)
static func tri_hits_box(a: Vector3, b: Vector3, c: Vector3, box: AABB) -> bool:
	if not AABB(a, Vector3.ZERO).expand(b).expand(c).intersects(box):
		return false
	if box.has_point(a) or box.has_point(b) or box.has_point(c):
		return true
	if box.intersects_segment(a, b) or box.intersects_segment(b, c) or box.intersects_segment(c, a):
		return true
	var p: Vector3 = box.position
	var e: Vector3 = box.end
	var k: Array[Vector3] = []
	for i in 8:
		k.append(Vector3(e.x if i & 1 else p.x, e.y if i & 2 else p.y, e.z if i & 4 else p.z))
	for pair in [[0, 1], [2, 3], [4, 5], [6, 7], [0, 2], [1, 3], [4, 6], [5, 7], [0, 4], [1, 5], [2, 6], [3, 7]]:
		if Geometry3D.segment_intersects_triangle(k[pair[0]], k[pair[1]], a, b, c) != null:
			return true
	return false
