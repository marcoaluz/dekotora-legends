class_name TarpMeasure
extends RefCounted
## T-398: mede a LONA de fabrica de uma carga lonada por raios (sem Blender, uma vez por modelo, guardado em cache) para a
## lona estampada (TarpSkin) seguir a forma real dela: arcos, quinas arredondadas, barriga e dobras da graneleira, a
## barra irregular que cai na lateral. Cada face (lado direito/esquerdo, traseira, teto) vira uma grade de pontos: colunas
## ao longo do comprimento da face e linhas na altura, cada coluna da barra de baixo ate a quina (onde a normal vira mais
## de 45 graus: dali em diante e da face vizinha). Raios so contra a malha da lona (cordas, arcos e ferragens ficam de fora
## e continuam por cima da estampa).
##
## Fontes (BODIES): Lona verde = malha "truck_tarp" (casca lisa de 188 triangulos) e os arcos "truck_tarp_dark" (cristas);
## graneleira = a lona preta esculpida do modelo de terceiros, dentro de "truck_plastic_trim" (so os triangulos acima das
## tampas e dentro da caixa da carga medida); cacamba tapada = a lona feita no jogo (DumpCover, so o teto, sem o rolo).

const BODIES: Dictionary = {
	"tarp": {"meshes": ["truck_tarp"], "ridges": "truck_tarp_dark", "faces": ["R", "L", "rear", "top"]},
	"graneleira": {"meshes": ["truck_plastic_trim"], "min_y": 1.72, "faces": ["R", "L", "rear", "top"]},
	"dump": {"cover": true, "faces": ["top"]},
}
## Eixos de cada face: n = para fora; a = direita da imagem; b = cima da imagem (iguais aos retangulos das pinturas do bau:
## lado direito com a frente do caminhao a direita da imagem, teto com o alto da imagem para a frente). Colunas ao longo de
## `col` ("a" ou "b"), linhas ao longo do outro.
const FACES: Dictionary = {
	"R": {"n": Vector3(1, 0, 0), "a": Vector3(0, 0, -1), "b": Vector3(0, 1, 0), "col": "a"},
	"L": {"n": Vector3(-1, 0, 0), "a": Vector3(0, 0, 1), "b": Vector3(0, 1, 0), "col": "a"},
	"rear": {"n": Vector3(0, 0, 1), "a": Vector3(1, 0, 0), "b": Vector3(0, 1, 0), "col": "a"},
	"top": {"n": Vector3(0, 1, 0), "a": Vector3(1, 0, 0), "b": Vector3(0, 0, -1), "col": "b"},
}
const OWN_DOT: float = 0.7            # a face e dona do ponto se a normal da lona ali faz menos de ~45 graus com ela
const COL_STEP: float = 0.18          # m entre colunas (celular: ~5 mil triangulos nas 4 faces)
const ROW_STEP: float = 0.22          # m entre linhas (no maximo; barra e costuras tem linhas proprias)
const SCAN: float = 0.03              # m: passo da busca da borda (depois refinada por bissecao)
const BISECT: int = 7
## Barra de baixo (lados e traseira): [distancia da borda em m, tom]. Tom multiplica a arte (barra dobrada = 2 camadas,
## um pouco mais escura; costura escura no alto da barra). Duas linhas no mesmo lugar = troca seca de tom.
const HEM: Array = [[0.0, 0.62], [0.008, 0.8], [0.058, 0.82], [0.058, 0.55], [0.066, 0.55], [0.066, 0.97]]
## Costura da quina (onde a face encontra a vizinha), medida a partir da borda; mais 3 linhas perto da quina para a pele
## acompanhar a curva (com poucas linhas a corda reta entrava na lona de fabrica e o verde aparecia por baixo).
const SEAM: Array = [[0.0, 0.8], [0.012, 0.86], [0.012, 0.62], [0.018, 0.62], [0.018, 0.97], [0.05, 1.0], [0.1, 1.0],
	[0.16, 1.0]]

static var _cache: Dictionary = {}    # chave do modelo -> {face: dados}
static var _tm_cache: Dictionary = {}


## Corpo com lona estampavel? (e quais faces)
static func faces_of(body: String) -> Array:
	return (BODIES.get(body, {}) as Dictionary).get("faces", []) as Array


## Mede as faces da lona deste modelo (cache por `key`, ex.: o .glb + o corpo). `box` = caixa da carga medida
## ({front_z, rear_z, ...} de sockets measure.box). {} se o modelo nao tem lona.
static func measure(model: Node3D, body: String, key: String, box: Dictionary = {}) -> Dictionary:
	if _cache.has(key):
		return _cache[key]
	var spec: Dictionary = BODIES.get(body, {})
	var out: Dictionary = {}
	if spec.is_empty():
		return out
	var src: Dictionary = _source(model, spec, box)
	if src.is_empty():
		return out
	var tm: TriangleMesh = src["tm"]
	var ridges: PackedFloat32Array = _ridges(model, String(spec.get("ridges", "")), src["aabb"])
	for f in spec["faces"]:
		var fd: Dictionary = _face(tm, src["aabb"], String(f), src.get("limit", {}))
		if not fd.is_empty():
			fd["ridges"] = ridges if String(f) != "rear" else PackedFloat32Array()
			out[String(f)] = fd
	if not bool(spec.get("cover", false)):          # (a lona da cacamba e feita no jogo: muda com a peca, nao guardar)
		_cache[key] = out
	return out


## Triangulos da lona (espaco do modelo) -> TriangleMesh + caixa. Cacamba: a lona do DumpCover (sem o rolo da frente).
static func _source(model: Node3D, spec: Dictionary, box: Dictionary) -> Dictionary:
	var faces := PackedVector3Array()
	var limit: Dictionary = {}
	if bool(spec.get("cover", false)):
		var cover: Node3D = _find_meta(model, "dump_cover")
		if cover == null:
			return {}
		var mi: MeshInstance3D = cover.get_node_or_null("tarp") as MeshInstance3D
		if mi == null or mi.mesh == null:
			return {}
		var xf: Transform3D = _xf(mi, model)
		for v in mi.mesh.get_faces():
			faces.append(xf * v)
		var zr: Vector2 = cover.get_meta("tarp_top_z", Vector2.ZERO)
		if zr != Vector2.ZERO:
			limit["b"] = Vector2(-zr.y, -zr.x)         # teto: b = -z (o rolo fica fora)
	else:
		var min_y: float = float(spec.get("min_y", -INF))
		var z0: float = float(box.get("front_z", -INF)) - 0.2
		var z1: float = float(box.get("rear_z", INF)) + 0.25
		for name in spec["meshes"]:
			var mi: MeshInstance3D = model.find_child(String(name), true, false) as MeshInstance3D
			if mi == null or mi.mesh == null:
				continue
			var xf: Transform3D = _xf(mi, model)
			var fs: PackedVector3Array = mi.mesh.get_faces()
			for i in range(0, fs.size(), 3):
				var p0: Vector3 = xf * fs[i]
				var p1: Vector3 = xf * fs[i + 1]
				var p2: Vector3 = xf * fs[i + 2]
				if minf(p0.y, minf(p1.y, p2.y)) < min_y:
					continue
				var cz: float = (p0.z + p1.z + p2.z) / 3.0
				if cz < z0 or cz > z1:
					continue
				faces.append_array([p0, p1, p2])
	if faces.is_empty():
		return {}
	var tm := TriangleMesh.new()
	tm.create_from_faces(faces)
	var aabb := AABB(faces[0], Vector3.ZERO)
	for v in faces:
		aabb = aabb.expand(v)
	return {"tm": tm, "aabb": aabb, "limit": limit}


## Posicoes (z) dos arcos que levantam a lona (cristas), pelo alto da malha dos arcos em x = 0.
static func _ridges(model: Node3D, mesh_name: String, aabb: AABB) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	if mesh_name == "":
		return out
	var mi: MeshInstance3D = model.find_child(mesh_name, true, false) as MeshInstance3D
	if mi == null or mi.mesh == null:
		return out
	var xf: Transform3D = _xf(mi, model)
	var fs: PackedVector3Array = mi.mesh.get_faces()
	for i in fs.size():
		fs[i] = xf * fs[i]
	var tm := TriangleMesh.new()
	tm.create_from_faces(fs)
	var run: Array = []
	var z: float = aabb.position.z
	while z <= aabb.end.z:
		var r: Dictionary = tm.intersect_ray(Vector3(0.0, aabb.end.y + 1.0, z), Vector3.DOWN)
		var hit: bool = not r.is_empty() and float((r["position"] as Vector3).y) > aabb.end.y - 0.08
		if hit:
			run.append(z)
		elif not run.is_empty():
			out.append((float(run[0]) + float(run[-1])) * 0.5)
			run.clear()
		z += 0.02
	if not run.is_empty():
		out.append((float(run[0]) + float(run[-1])) * 0.5)
	return out


## Raio de fora para dentro na posicao (a, b) da face: {} se nao bate ou se a lona ali ja e de outra face.
static func _hit(tm: TriangleMesh, fc: Dictionary, far: float, pa: float, pb: float) -> Dictionary:
	var n: Vector3 = fc["n"]
	var from: Vector3 = (fc["a"] as Vector3) * pa + (fc["b"] as Vector3) * pb + n * far
	var r: Dictionary = tm.intersect_ray(from, -n)
	if r.is_empty():
		return {}
	var nn: Vector3 = (r["normal"] as Vector3).normalized()
	if nn.dot(n) < 0.0:
		nn = -nn
	if nn.dot(n) < OWN_DOT:
		return {}
	return {"p": r["position"], "n": nn}


## (a, b) de uma coluna `c` e linha `r` desta face.
static func _ab(fc: Dictionary, c: float, r: float) -> Vector2:
	return Vector2(c, r) if String(fc["col"]) == "a" else Vector2(r, c)


static func _owned(tm: TriangleMesh, fc: Dictionary, far: float, c: float, r: float) -> bool:
	var ab: Vector2 = _ab(fc, c, r)
	return not _hit(tm, fc, far, ab.x, ab.y).is_empty()


## Maior trecho contiguo [lo, hi] em que a face e dona, varrendo `x` de x0 a x1 com o outro eixo fixo (bissecao nas
## pontas). `along_col` = varre colunas (com a linha `fixed`) ou linhas (com a coluna `fixed`).
static func _span(tm: TriangleMesh, fc: Dictionary, far: float, x0: float, x1: float, fixed: float, along_col: bool) -> Vector2:
	var best := Vector2(1, 0)
	var start: float = NAN
	var x: float = x0
	var prev: float = x0
	var test := func(v: float) -> bool:
		return _owned(tm, fc, far, v, fixed) if along_col else _owned(tm, fc, far, fixed, v)
	while x <= x1 + 0.0001:
		var ok: bool = test.call(x)
		if ok and is_nan(start):
			start = x
		if (not ok or x + SCAN > x1 + 0.0001) and not is_nan(start):
			var end: float = x if ok else prev
			if end - start > best.y - best.x:
				best = Vector2(start, end)
			start = NAN
		prev = x
		x += SCAN
	if best.x > best.y:
		return best
	for k in 2:                                      # refina as duas pontas
		var inside: float = best.x if k == 0 else best.y
		var outside: float = inside - SCAN if k == 0 else inside + SCAN
		for _i in BISECT:
			var m: float = (inside + outside) * 0.5
			if test.call(m):
				inside = m
			else:
				outside = m
		if k == 0:
			best.x = inside
		else:
			best.y = inside
	return best


## Grade de uma face (ver o topo). Vazio se a lona nao tem essa face.
static func _face(tm: TriangleMesh, aabb: AABB, face: String, limit: Dictionary) -> Dictionary:
	var fc: Dictionary = FACES[face]
	var n: Vector3 = fc["n"]
	var far: float = _proj_max(aabb, n) + 0.5
	var col_ax: Vector3 = fc[String(fc["col"])]
	var row_ax: Vector3 = fc["b"] if String(fc["col"]) == "a" else fc["a"]
	var cr: Vector2 = _proj_range(aabb, col_ax)
	var rr: Vector2 = _proj_range(aabb, row_ax)
	var col_key: String = String(fc["col"])
	if limit.has(col_key):
		var lm: Vector2 = limit[col_key]
		cr = Vector2(maxf(cr.x, lm.x), minf(cr.y, lm.y))
	var cols: Vector2 = _span(tm, fc, far, cr.x, cr.y, lerpf(rr.x, rr.y, 0.45), true)
	if cols.y - cols.x < 0.3:
		return {}
	cols = Vector2(cols.x + 0.004, cols.y - 0.004)
	var nc: int = maxi(2, int(ceil((cols.y - cols.x) / COL_STEP)) + 1)
	var spans: Array = []
	var max_len: float = 0.0
	for i in nc:
		var c: float = lerpf(cols.x, cols.y, float(i) / (nc - 1))
		var sp: Vector2 = _span(tm, fc, far, rr.x, rr.y, c, false)
		spans.append(sp)
		max_len = maxf(max_len, sp.y - sp.x)
	if max_len < 0.2:
		return {}
	var lo_band: Array = HEM if face != "top" else SEAM
	var hi_band: Array = SEAM
	var inner: int = maxi(2, int(ceil((max_len - 0.1) / ROW_STEP)))
	var nr: int = lo_band.size() + inner + hi_band.size()
	var pos := PackedVector3Array()
	var nrm := PackedVector3Array()
	var fcs := PackedVector2Array()
	var tone := PackedFloat32Array()
	var ok := PackedByteArray()
	var grom: Array = []
	for i in nc:
		var c: float = lerpf(cols.x, cols.y, float(i) / (nc - 1))
		var sp: Vector2 = spans[i]
		var rows: Array = []
		var good: bool = sp.y - sp.x > 0.12
		var lo_end: float = float(lo_band[-1][0])
		var hi_end: float = float(hi_band[-1][0])
		for e in lo_band:
			rows.append([sp.x + float(e[0]), float(e[1])])
		for k in inner:
			rows.append([lerpf(sp.x + lo_end, sp.y - hi_end, float(k + 1) / (inner + 1)), 1.0])
		for k in range(hi_band.size() - 1, -1, -1):
			rows.append([sp.y - float(hi_band[k][0]), float(hi_band[k][1])])
		var base: int = pos.size()
		for row in rows:
			var ab: Vector2 = _ab(fc, c, float(row[0]))
			var h: Dictionary = _hit(tm, fc, far, ab.x, ab.y) if good else {}
			ok.append(1 if not h.is_empty() else 0)
			pos.append(h.get("p", Vector3.ZERO))
			nrm.append(h.get("n", n))
			fcs.append(ab)
			tone.append(float(row[1]))
		if good:
			_fill_column(pos, nrm, ok, base, rows.size())

	return {"face": face, "cols": nc, "rows": nr, "pos": pos, "nrm": nrm, "fc": fcs, "tone": tone, "ok": ok,
		"col_span": cols, "spans": spans}


## Furo isolado na coluna (raio passou por uma fresta da malha): ponto no meio dos vizinhos validos da mesma coluna.
static func _fill_column(pos: PackedVector3Array, nrm: PackedVector3Array, ok: PackedByteArray, base: int, count: int) -> void:
	for k in range(1, count - 1):
		var i: int = base + k
		if ok[i] == 1:
			continue
		var lo: int = i - 1
		var hi: int = i + 1
		while hi < base + count - 1 and ok[hi] == 0:
			hi += 1
		if ok[lo] == 0 or ok[hi] == 0 or hi - lo > 4:
			continue
		var t: float = float(i - lo) / float(hi - lo)
		pos[i] = pos[lo].lerp(pos[hi], t)
		nrm[i] = nrm[lo].lerp(nrm[hi], t).normalized()
		ok[i] = 1


static func _proj_range(box: AABB, ax: Vector3) -> Vector2:
	var lo: float = INF
	var hi: float = -INF
	for i in 8:
		var d: float = box.get_endpoint(i).dot(ax)
		lo = minf(lo, d)
		hi = maxf(hi, d)
	return Vector2(lo, hi)


static func _proj_max(box: AABB, ax: Vector3) -> float:
	return _proj_range(box, ax).y


static func _xf(n: Node3D, model: Node3D) -> Transform3D:
	var t: Transform3D = Transform3D.IDENTITY
	var c: Node = n
	while c != null and c != model:
		if c is Node3D:
			t = (c as Node3D).transform * t
		c = c.get_parent()
	return t


static func _find_meta(n: Node, meta: String) -> Node3D:
	if n.has_meta(meta) and n is Node3D:
		return n as Node3D
	for c in n.get_children():
		var r: Node3D = _find_meta(c, meta)
		if r != null:
			return r
	return null
