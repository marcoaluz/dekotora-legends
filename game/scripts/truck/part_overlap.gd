class_name PartOverlap
extends RefCounted
## T-373 (auditoria das pecas, parte 1): mede quanto uma malha ENTRA em outra (peca x caminhao, peca x peca) e se a
## peca esta solta no ar. Puro: so sopas de triangulos (PackedVector3Array, 3 vertices por triangulo, frente em sentido
## HORARIO como no Godot) no MESMO espaco; nada de arvore de cena. `faces_of` e o unico ajudante que le nos (sem arvore).
## Usado por tools_dev/audit_parts_t373.gd e por tests/test_part_overlap_t373.gd; a Parte 2 reaproveita para reprovar
## sobreposicao invalida (`verdict`).
##
## Como mede:
##  - dentro/fora: 6 raios nos eixos a partir de cada ponto (vertices + centros dos triangulos da peca). Bater por TRAS
##    num triangulo do "solido" (normal no sentido do raio) = voto de dentro. Dentro = >= 4 votos de dentro e no maximo
##    1 de fora (aguenta malha aberta: janela, fundo do bau). Nao usa a "normal" do TriangleMesh.intersect_ray: o Godot
##    devolve a normal sempre virada contra o raio; a normal vem do sentido do triangulo (`Solid.normals`).
##  - profundidade: distancia exata ate a superficie mais perto (grade de celulas + ponto-triangulo). Ate CONTACT = encosta.
##  - cruzamento: aresta da peca que atravessa um triangulo com as 2 pontas a mais de CONTACT de cada lado do plano
##    (pega chapas finas que se cruzam sem nenhum vertice "dentro").
##  - folga: menor distancia da peca ao solido (so quando nada encosta); acima de GAP = solta no ar.

const CONTACT: float = 0.004       # m: ate aqui e encostar/fixar (nao conta como entrar)
const SINK: float = 0.02           # m: entrou mais que isto = enterrada
const GAP: float = 0.02            # m: nada a menos disto = solta no ar
const MIN_HITS: int = 3            # pontos/arestas que precisam entrar para reprovar (1 ponto sozinho = ruido)
const CELL: float = 0.25           # m: celula da grade de distancia exata
const MAX_POINTS: int = 2500       # pontos por peca (acima disso amostra com passo fixo: deterministico)
const AXES: Array[Vector3] = [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.DOWN, Vector3.BACK, Vector3.FORWARD]


## Malha "solida" (o caminhao ou uma peca) pronta para as perguntas: TriangleMesh (BVH em C++), normal de cada
## triangulo pelo sentido dos vertices e uma grade preguicosa para a distancia exata.
class Solid extends RefCounted:
	var faces: PackedVector3Array
	var normals: PackedVector3Array
	var box: AABB
	var tm: TriangleMesh
	var grid: Dictionary = {}
	var grid_ready: bool = false

	func tri_count() -> int:
		return faces.size() / 3


static func make_solid(faces: PackedVector3Array) -> Solid:
	var s := Solid.new()
	s.tm = TriangleMesh.new()
	if faces.size() >= 3:
		s.tm.create_from_faces(faces)
	s.faces = s.tm.get_faces() if faces.size() >= 3 else PackedVector3Array()   # o indice do raio e o desta lista
	s.normals.resize(s.faces.size() / 3)
	for i in s.normals.size():
		s.normals[i] = outward(s.faces[i * 3], s.faces[i * 3 + 1], s.faces[i * 3 + 2])
	s.box = box_of(s.faces)
	return s


## Normal "de fora" de um triangulo no sentido do Godot (frente = horario visto de fora). Zero se degenerado.
static func outward(a: Vector3, b: Vector3, c: Vector3) -> Vector3:
	var n: Vector3 = (c - a).cross(b - a)
	var l: float = n.length()
	return n / l if l > 1e-12 else Vector3.ZERO


static func box_of(faces: PackedVector3Array) -> AABB:
	if faces.is_empty():
		return AABB()
	var lo: Vector3 = faces[0]
	var hi: Vector3 = lo
	for v in faces:
		lo = lo.min(v)
		hi = hi.max(v)
	return AABB(lo, hi - lo)


## Pontos de teste da malha: vertices sem repetir + centro de cada triangulo (um quadrado grande com os cantos fora e o
## meio dentro tambem conta). Mais que MAX_POINTS = passo fixo.
static func sample(faces: PackedVector3Array) -> PackedVector3Array:
	var seen: Dictionary = {}
	var out := PackedVector3Array()
	for i in range(0, faces.size() - 2, 3):
		for p in [faces[i], faces[i + 1], faces[i + 2], (faces[i] + faces[i + 1] + faces[i + 2]) / 3.0]:
			var k: Vector3i = Vector3i((p as Vector3 * 2000.0).round())     # 0,5 mm
			if not seen.has(k):
				seen[k] = true
				out.append(p)
	if out.size() <= MAX_POINTS:
		return out
	var step: float = float(out.size()) / MAX_POINTS
	var cut := PackedVector3Array()
	for i in MAX_POINTS:
		cut.append(out[int(i * step)])
	return cut


## Votos dos 6 raios: [dentro, fora, menor distancia de batida (INF sem batida)].
static func votes(s: Solid, p: Vector3) -> Array:
	var back: int = 0
	var front: int = 0
	var miss: int = 0
	var near: float = INF
	for d in AXES:
		if miss + front >= 3:                     # ja nao chega a 4 votos de dentro: fora (economiza raios)
			break
		var r: Dictionary = s.tm.intersect_ray(p, d)
		if r.is_empty():
			miss += 1
			continue
		var fi: int = int(r["face_index"])
		var n: Vector3 = s.normals[fi] if fi >= 0 and fi < s.normals.size() else Vector3.ZERO
		near = minf(near, p.distance_to(r["position"]))
		if n == Vector3.ZERO:
			miss += 1
			continue
		if n.dot(d) > 0.0:
			back += 1
		else:
			front += 1
	return [back, front, near]


static func is_inside(v: Array) -> bool:
	return int(v[0]) >= 4 and int(v[1]) <= 1


## Distancia exata do ponto ate a superficie do solido, procurando ate `max_r` m. -1 = nada ate `max_r`.
static func surface_dist(s: Solid, p: Vector3, max_r: float = 0.3) -> float:
	_build_grid(s)
	var best2: float = max_r * max_r
	var found: bool = false
	var lo: Vector3i = Vector3i(((p - Vector3.ONE * max_r) / CELL).floor())
	var hi: Vector3i = Vector3i(((p + Vector3.ONE * max_r) / CELL).floor())
	var done: Dictionary = {}
	for x in range(lo.x, hi.x + 1):
		for y in range(lo.y, hi.y + 1):
			for z in range(lo.z, hi.z + 1):
				var cell: PackedInt32Array = s.grid.get(Vector3i(x, y, z), PackedInt32Array())
				for t in cell:
					if done.has(t):
						continue
					done[t] = true
					var q: Vector3 = closest_on_tri(p, s.faces[t * 3], s.faces[t * 3 + 1], s.faces[t * 3 + 2])
					var d2: float = p.distance_squared_to(q)
					if d2 <= best2:
						best2 = d2
						found = true
	return sqrt(best2) if found else -1.0


static func _build_grid(s: Solid) -> void:
	if s.grid_ready:
		return
	s.grid_ready = true
	for t in s.faces.size() / 3:
		var a: Vector3 = s.faces[t * 3]
		var b: Vector3 = s.faces[t * 3 + 1]
		var c: Vector3 = s.faces[t * 3 + 2]
		var lo: Vector3i = Vector3i((a.min(b).min(c) / CELL).floor())
		var hi: Vector3i = Vector3i((a.max(b).max(c) / CELL).floor())
		for x in range(lo.x, hi.x + 1):
			for y in range(lo.y, hi.y + 1):
				for z in range(lo.z, hi.z + 1):
					var k := Vector3i(x, y, z)
					if not s.grid.has(k):
						s.grid[k] = PackedInt32Array()
					var arr: PackedInt32Array = s.grid[k]
					arr.append(t)
					s.grid[k] = arr                       # (PackedArray tirado do Dictionary e uma copia: grava de volta)


## Ponto mais perto de `p` no triangulo abc (Ericson, Real-Time Collision Detection 5.1.5).
static func closest_on_tri(p: Vector3, a: Vector3, b: Vector3, c: Vector3) -> Vector3:
	var ab: Vector3 = b - a
	var ac: Vector3 = c - a
	var ap: Vector3 = p - a
	var d1: float = ab.dot(ap)
	var d2: float = ac.dot(ap)
	if d1 <= 0.0 and d2 <= 0.0:
		return a
	var bp: Vector3 = p - b
	var d3: float = ab.dot(bp)
	var d4: float = ac.dot(bp)
	if d3 >= 0.0 and d4 <= d3:
		return b
	var vc: float = d1 * d4 - d3 * d2
	if vc <= 0.0 and d1 >= 0.0 and d3 <= 0.0 and absf(d1 - d3) > 1e-12:
		return a + ab * (d1 / (d1 - d3))
	var cp: Vector3 = p - c
	var d5: float = ab.dot(cp)
	var d6: float = ac.dot(cp)
	if d6 >= 0.0 and d5 <= d6:
		return c
	var vb: float = d5 * d2 - d1 * d6
	if vb <= 0.0 and d2 >= 0.0 and d6 <= 0.0 and absf(d2 - d6) > 1e-12:
		return a + ac * (d2 / (d2 - d6))
	var va: float = d3 * d6 - d5 * d4
	if va <= 0.0 and d4 - d3 >= 0.0 and d5 - d6 >= 0.0 and absf((d4 - d3) + (d5 - d6)) > 1e-12:
		return b + (c - b) * ((d4 - d3) / ((d4 - d3) + (d5 - d6)))
	var den: float = va + vb + vc
	if absf(den) < 1e-18:
		return a
	return a + ab * (vb / den) + ac * (vc / den)


## Quanto a malha `faces` entra no solido `s` (e, com `gap`, a folga quando nada encosta). Devolve:
## {n: pontos testados, inside: pontos dentro (alem de CONTACT), contact: pontos encostados, depth_max, depth_avg,
##  sunk_box: AABB dos pontos dentro, gap: menor distancia ao solido (INF = nada perto; 0 se encosta/entra)}
static func penetration(faces: PackedVector3Array, s: Solid, gap: bool = false) -> Dictionary:
	var out: Dictionary = {"n": 0, "inside": 0, "contact": 0, "depth_max": 0.0, "depth_avg": 0.0, "sunk_box": AABB(),
		"gap": INF}
	if faces.is_empty() or s.tri_count() == 0:
		return out
	var near_box: AABB = s.box.grow(GAP * 2.0)
	var pts: PackedVector3Array = sample(faces)
	var sum: float = 0.0
	var first: bool = true
	var ray_gap: float = INF
	var outside_near := PackedVector3Array()
	for p in pts:
		if not near_box.has_point(p):
			continue
		out["n"] += 1
		var v: Array = votes(s, p)
		if is_inside(v):
			var d: float = surface_dist(s, p, 0.3)
			if d < 0.0:
				d = float(v[2])                       # mais de 30 cm dentro: fica a distancia do raio (limite de cima)
			if d <= CONTACT:
				out["contact"] += 1
				continue
			out["inside"] += 1
			sum += d
			out["depth_max"] = maxf(float(out["depth_max"]), d)
			out["sunk_box"] = AABB(p, Vector3.ZERO) if first else (out["sunk_box"] as AABB).expand(p)
			first = false
		else:
			ray_gap = minf(ray_gap, float(v[2]))
			outside_near.append(p)
	if int(out["inside"]) > 0:
		out["depth_avg"] = sum / float(out["inside"])
	if int(out["inside"]) > 0 or int(out["contact"]) > 0:
		out["gap"] = 0.0
	elif gap:
		var g: float = INF                            # exata: so os pontos perto (a grade procura ate 2 x GAP)
		for p in outside_near:
			var d2: float = surface_dist(s, p, GAP * 2.0)
			if d2 >= 0.0:
				g = minf(g, d2)
				if g <= CONTACT:
					break
		if g == INF and not outside_near.is_empty():  # nada ate 2 x GAP: procura ate 30 cm em ate 200 pontos (a folga
			var step: int = maxi(1, outside_near.size() / 200)   #  pelo eixo do raio exagera: 30 cm onde a real e 4)
			for i in range(0, outside_near.size(), step):
				var d3: float = surface_dist(s, outside_near[i], 0.3)
				if d3 >= 0.0:
					g = minf(g, d3)
		out["gap"] = g if g < INF else (ray_gap if ray_gap < INF else INF)
		if g <= CONTACT:
			out["contact"] = 1
	return out


## Arestas de `faces` que atravessam triangulos do solido (as 2 pontas a mais de `min_d` de cada lado do plano).
## Profundidade de cada cruzamento = distancia ate a superficie do MEIO do trecho da aresta que fica dentro (entre a
## 1a batida vinda de cada ponta). Suporte encaixado 5 mm numa chapa: o trecho de dentro fica a 5 mm da face = encosta;
## aresta que passa por uma chapa de uma face so: trecho de comprimento 0 = so "cruza", sem profundidade.
## {edges: quantas, deep: quantas passam de SINK, depth_max, where: AABB dos pontos de cruzamento}
static func crossings(faces: PackedVector3Array, s: Solid, min_d: float = CONTACT) -> Dictionary:
	var out: Dictionary = {"edges": 0, "deep": 0, "depth_max": 0.0, "where": AABB()}
	if faces.is_empty() or s.tri_count() == 0:
		return out
	var near_box: AABB = s.box.grow(min_d)
	var first: bool = true
	for i in range(0, faces.size() - 2, 3):
		for e in 3:
			var a: Vector3 = faces[i + e]
			var b: Vector3 = faces[i + (e + 1) % 3]
			if not near_box.intersects(AABB(a, Vector3.ZERO).expand(b).grow(0.001)):
				continue
			var r: Dictionary = s.tm.intersect_segment(a, b)
			if r.is_empty():
				continue
			var fi: int = int(r["face_index"])
			if fi < 0 or fi >= s.normals.size() or s.normals[fi] == Vector3.ZERO:
				continue
			var n: Vector3 = s.normals[fi]
			var hit: Vector3 = r["position"]
			var da: float = (a - hit).dot(n)
			var db: float = (b - hit).dot(n)
			if not ((da > min_d and db < -min_d) or (da < -min_d and db > min_d)):
				continue
			out["edges"] += 1                         # (aresta de 2 triangulos vizinhos conta 2 vezes: so indicador)
			out["where"] = AABB(hit, Vector3.ZERO) if first else (out["where"] as AABB).expand(hit)
			first = false
			var r2: Dictionary = s.tm.intersect_segment(b, a)
			if r2.is_empty():
				continue
			var hit2: Vector3 = r2["position"]
			if hit.distance_to(hit2) <= 2.0 * CONTACT:
				continue
			var mid: Vector3 = (hit + hit2) * 0.5
			if not is_inside(votes(s, mid)):          # (o meio pode cair num vao oco entre 2 chapas: nao e "dentro")
				continue
			var d: float = surface_dist(s, mid, 0.3)
			if d < 0.0:
				d = 0.3
			out["depth_max"] = maxf(float(out["depth_max"]), d)
			if d > SINK:
				out["deep"] += 1
	return out


## Peca x solido completo: penetracao (pontos da peca dentro do solido E pontos do solido perto da peca dentro da peca:
## parafuso/dobradica da lataria furando uma peca fechada) + cruzamentos nos 2 sentidos + folga, e o veredito.
## `full` = false: so os pontos e as arestas da peca (sem o sentido contrario nem a folga), mais rapido.
static func against(faces: PackedVector3Array, s: Solid, part: Solid = null, full: bool = true) -> Dictionary:
	var p: Dictionary = penetration(faces, s, full)
	var c: Dictionary = crossings(faces, s)
	var rp: Dictionary = {"inside": 0, "depth_max": 0.0, "sunk_box": AABB()}
	var rc: Dictionary = {"edges": 0, "deep": 0, "depth_max": 0.0, "where": AABB()}
	if full:
		var ps: Solid = part if part != null else make_solid(faces)
		var near: PackedVector3Array = near_faces(s, ps.box.grow(CONTACT))
		rp = penetration(near, ps, false)
		rc = crossings(near, ps)
	if not full:
		p["gap"] = 0.0                                # (folga nao medida: nunca "solta" no modo rapido)
	# lataria DENTRO da peca (detalhe escondido embaixo dela) fica so como informacao: nao reprova (nao aparece).
	# O que reprova: a peca entrando na lataria (inside/depth_max) e cruzamentos fundos nos 2 sentidos (fura e aparece).
	p["rev_inside"] = rp["inside"]
	p["rev_depth"] = rp["depth_max"]
	p["cross_edges"] = int(c["edges"]) + int(rc["edges"])
	p["cross_deep"] = int(c["deep"]) + int(rc["deep"])
	p["cross_depth"] = maxf(float(c["depth_max"]), float(rc["depth_max"]))
	p["rev_edges"] = rc["edges"]
	var w: AABB = c["where"]
	if int(rc["edges"]) > 0:
		w = rc["where"] if int(c["edges"]) == 0 else w.merge(rc["where"])
	p["cross_where"] = w
	p["verdict"] = verdict(p)
	p["severity"] = severity(p)
	return p


## Triangulos do solido que tocam a caixa `box` (pela grade).
static func near_faces(s: Solid, box: AABB) -> PackedVector3Array:
	var out := PackedVector3Array()
	if s.tri_count() == 0 or not s.box.intersects(box):
		return out
	_build_grid(s)
	var lo: Vector3i = Vector3i((box.position / CELL).floor())
	var hi: Vector3i = Vector3i((box.end / CELL).floor())
	var done: Dictionary = {}
	for x in range(lo.x, hi.x + 1):
		for y in range(lo.y, hi.y + 1):
			for z in range(lo.z, hi.z + 1):
				for t in s.grid.get(Vector3i(x, y, z), PackedInt32Array()):
					if done.has(t):
						continue
					done[t] = true
					var a: Vector3 = s.faces[t * 3]
					var b: Vector3 = s.faces[t * 3 + 1]
					var c: Vector3 = s.faces[t * 3 + 2]
					if box.intersects(AABB(a, Vector3.ZERO).expand(b).expand(c).grow(0.0005)):
						out.append(a)
						out.append(b)
						out.append(c)
	return out


## Peca x peca, nos 2 sentidos (pontos de cada uma dentro da outra + cruzamentos). `sa`/`sb` = solidos ja feitos
## (cache do chamador) ou null. Entre pecas, nao encostar e normal (nunca "solta").
static func pair(a: PackedVector3Array, b: PackedVector3Array, sa: Solid = null, sb: Solid = null) -> Dictionary:
	if not box_of(a).grow(CONTACT).intersects(box_of(b)):
		return {"n": 0, "inside": 0, "contact": 0, "depth_max": 0.0, "gap": INF, "cross_edges": 0, "cross_deep": 0,
			"cross_depth": 0.0, "verdict": "longe", "severity": ""}
	var s_a: Solid = sa if sa != null else make_solid(a)
	var s_b: Solid = sb if sb != null else make_solid(b)
	var ab: Dictionary = penetration(a, s_b, false)
	var ba: Dictionary = penetration(b, s_a, false)
	var c: Dictionary = crossings(a, s_b)
	var out: Dictionary = {"n": int(ab["n"]) + int(ba["n"]), "inside": int(ab["inside"]) + int(ba["inside"]),
		"contact": int(ab["contact"]) + int(ba["contact"]), "depth_max": maxf(float(ab["depth_max"]), float(ba["depth_max"])),
		"gap": 0.0, "cross_edges": c["edges"], "cross_deep": c["deep"], "cross_depth": c["depth_max"],
		"where": ab["sunk_box"] if int(ab["inside"]) > 0 else (ba["sunk_box"] if int(ba["inside"]) > 0 else c["where"])}
	out["verdict"] = verdict(out)
	out["severity"] = severity(out)
	if out["verdict"] == "solta":
		out["verdict"] = "ok"
	return out


## Gravidade de um resultado "enterrada": "grave" = mais que GRAVE m em MANY pontos/arestas (aparece de longe);
## "leve" = o resto (fixacao funda, pontinha de suporte). Outros vereditos = "".
const GRAVE: float = 0.05
const MANY: int = 10


static func severity(r: Dictionary) -> String:
	if verdict(r) != "enterrada":
		return ""
	var pts: bool = int(r.get("inside", 0)) >= MANY and float(r.get("depth_max", 0.0)) > GRAVE
	var cr: bool = int(r.get("cross_deep", 0)) >= MANY and float(r.get("cross_depth", 0.0)) > GRAVE
	return "grave" if pts or cr else "leve"


## "enterrada" (entrou mais que SINK em MIN_HITS pontos ou cruzamentos), "cruza" (superficies se atravessam em MANY
## arestas sem profundidade: chapa fina; conferir no olho), "encosta" (entra um pouco/encosta), "solta" (folga > GAP:
## no ar) ou "ok".
static func verdict(r: Dictionary) -> String:
	var deep_pts: bool = int(r.get("inside", 0)) >= MIN_HITS and float(r.get("depth_max", 0.0)) > SINK
	var deep_cross: bool = int(r.get("cross_deep", 0)) >= MIN_HITS and float(r.get("cross_depth", 0.0)) > SINK
	if deep_pts or deep_cross:
		return "enterrada"
	if int(r.get("cross_edges", 0)) >= MANY and int(r.get("inside", 0)) == 0 and int(r.get("contact", 0)) == 0:
		return "cruza"                                # (chapas finas: nenhum ponto dentro nem encostado)
	if float(r.get("gap", INF)) > GAP:
		return "solta"
	if int(r.get("inside", 0)) > 0 or int(r.get("cross_edges", 0)) > 0:
		return "encosta"
	return "ok"


## Zonas protegidas (farol, lanterna, seta, placa, para-brisa, porta, roda) com MIN_HITS+ pontos da peca dentro.
## `data` = encaixes do caminhao (TruckSockets). Isencoes da regra (T-373, AUDITORIA_PECAS 4.5/5.A.8): a lista `exempt`
## de cada zona; placa nas zonas de placa (ela E a placa); frisos/extensoes/grades nas zonas `front_lamp_*` (a zona
## engloba as pontas da sobrancelha de luzinhas: armadilha da T-272); peca de roda nas zonas de porta/roda (a zona da
## porta desce ate a roda da frente). Devolve ["zona:pontos", ...].
const LAMP_ZONE_OK: Array[String] = ["front_trim", "front_lip", "grille"]
const PLATE_SLOTS: Array[String] = ["plate", "plate_front", "plate_rear"]
const PLATE_FREE_SLOTS: Array[String] = ["front_lip"]


static func zone_hits(data: Dictionary, slot: String, faces: PackedVector3Array, wheel: bool = false) -> Array:
	var out: Array = []
	var pts: PackedVector3Array = sample(faces)
	var base: String = slot.trim_suffix("_r").trim_suffix("_l")
	for z in data.get("protected", {}):
		var zn: String = String(z)
		var zv: Dictionary = data["protected"][z]
		var ex: Array = zv.get("exempt", [])
		if slot in ex or base in ex:
			continue
		if wheel and (zn.begins_with("door") or zn.begins_with("wheel")):
			continue
		if slot in PLATE_SLOTS and zn.ends_with("_plate"):
			continue
		if slot in PLATE_FREE_SLOTS and zn == "front_plate":   # T-381: caminhao Dekotora sem placa (P8); a moldura comprada
			continue                                         #  vai na frente da extensao (PlateFit; par conferido no teste)
		if slot in LAMP_ZONE_OK and zn.begins_with("front_lamp"):
			continue
		var zb: AABB = TruckSockets.aabb_of(zv["box"])
		if not zb.grow(0.01).intersects(box_of(faces)):
			continue
		var c: int = 0
		for p in pts:
			if PartFit.zone_has(zv, zb, p):
				c += 1
		if c >= MIN_HITS:
			out.append("%s:%d" % [zn, c])
	return out


## Ajudante (le nos, sem arvore): triangulos das malhas visiveis de `nodes` no espaco de `root`. Pula LOD
## (visibility_range_begin > 0 / meta "lod" / nome "_lod"), nos escondidos e, com `skip`, os nos para os quais
## `skip.call(no)` devolve true (e os filhos deles). Transformacao espelhada (det < 0) troca o sentido do triangulo.
## T-381: `original` = usa a malha de antes do FrameFit.hide_stock (meta "stock_mesh"), igual em todo caminhao do modelo.
static func faces_of(nodes: Array, root: Node3D, skip: Callable = Callable(), original: bool = false) -> PackedVector3Array:
	var out := PackedVector3Array()
	for n in nodes:
		_collect(n as Node, root, skip, out, original)
	return out


static func _collect(n: Node, root: Node3D, skip: Callable, out: PackedVector3Array, original: bool = false) -> void:
	if n is Node3D and not (n as Node3D).visible:
		return
	if skip.is_valid() and bool(skip.call(n)):
		return
	if n is MeshInstance3D:
		var m: MeshInstance3D = n as MeshInstance3D
		var lod: bool = m.visibility_range_begin > 0.0 or m.has_meta("lod") or m.has_meta("part_lod") \
			or String(m.name).contains("_lod")
		var src: Mesh = m.get_meta("stock_mesh") as Mesh if original and m.has_meta("stock_mesh") else m.mesh
		if src != null and not lod:
			var t: Transform3D = PartFit.rel_xform(m, root)
			var flip: bool = t.basis.determinant() < 0.0
			var f: PackedVector3Array = src.get_faces()
			for i in range(0, f.size() - 2, 3):
				out.append(t * f[i])
				if flip:
					out.append(t * f[i + 2])
					out.append(t * f[i + 1])
				else:
					out.append(t * f[i + 1])
					out.append(t * f[i + 2])
	for c in n.get_children():
		_collect(c, root, skip, out, original)
