class_name PartSnap
extends RefCounted
## T-373 parte 2 (auditoria, docs/AUDITORIA_PECAS.md 5.A): encosta uma peca ja montada na lataria REAL do modelo,
## andando numa direcao (raios saindo da face da peca que olha para la). Corrige pontos de encaixe medidos no Blender
## que ficaram longe da lataria que sobra no jogo:
##  - para-choque da frente SEM abas (fit "bumper", T-233) nas HAYATE: o ponto ficou 4,9 cm a frente (a medida contava a
##    placa de fabrica, que o jogo tira: P8). Anda para tras (+Z);
##  - buzina do teto (fit "horn") na JAC, curta e Canter: 3,6 a 11 cm acima do teto. Anda para baixo;
##  - escapamento (fit "stack") na curta e no Canter: 4 cm a frente da carga, sem encostar em nada. Anda para tras ate
##    a frente da carga (+Z); onde ja entra um pouco (chata, JAC...), o raio bate por dentro e nada muda.
## Onde a peca ja encosta, nada muda (folga < GAP + MIN_MOVE). Raio que bate POR DENTRO de uma face (a peca ja entrou
## ali) nao conta; com mais raios por dentro que por fora, nao mexe. Distancia = percentil HIT_Q dos raios (um parafuso
## ou suporte pequeno de fabrica na frente nao segura a peca inteira no ar; ele fica escondido atras dela).

const MIN_MOVE: float = 0.01      # m: abaixo disto nao mexe
const HIT_Q: float = 0.10         # percentil dos raios usado como distancia
const MIN_HITS: int = 6           # raios que precisam bater (menos que isto: nada atras, nao mexe)
const BAND: float = 0.04          # m: pontos a ate isto da face da frente da peca (na direcao) definem a grade
const STEP: float = 0.04          # m: passo da grade de raios
const SMALL: float = 0.012        # m: T-381: saliencia ate isto (friso, borracha do teto) segura a peca (para nela)
const HIDE_BACK: float = 0.06     # m: T-381: a caixa do que a peca atravessou vai ate isto atras da face da frente
const HIDE_GROW: float = 0.05     # m: T-381: e passa isto da borda da peca nos outros 2 eixos

## fit -> [direcao, folga que fica, maximo que anda, percentil dos raios]. T-381: a buzina para no 1o toque (percentil 0:
## o teto da chata sobe atras e a buzina afundava 4 cm nele); o para-choque passa pelos suportes pequenos (10%).
const RULES: Dictionary = {
	"bumper": [Vector3.BACK, 0.005, 0.15, HIT_Q],
	"horn": [Vector3.DOWN, 0.008, 0.15, 0.0],  # T-381: 8 mm (a borracha do teto da HAYATE fica 5 mm acima da chapa)
	"stack": [Vector3.BACK, 0.005, 0.10, HIT_Q],
}


static func handles(entry: Dictionary) -> bool:
	var fit: String = String(entry.get("fit", ""))
	if fit == "bumper":
		return not BumperWrap.handles(entry)          # (com abas, T-264, o BumperWrap mede o contato dele)
	return RULES.has(fit)


## Encosta pela regra do fit da peca. Devolve quanto andou (m); meta "part_snap" no no.
static func snap_entry(node: Node3D, model: Node3D, entry: Dictionary) -> float:
	var r: Array = RULES[String(entry.get("fit", ""))]
	return snap(node, model, r[0], float(r[1]), float(r[2]), float(r[3]) if r.size() > 3 else HIT_Q)


static func snap(node: Node3D, model: Node3D, dir: Vector3, gap: float, max_move: float, quant: float = HIT_Q) -> float:
	node.set_meta("part_snap", 0.0)
	var faces: PackedVector3Array = FrontFit._faces_of(node, model)
	if faces.is_empty():
		return 0.0
	var lead: float = -INF                              # face da peca mais adiantada na direcao
	for v in faces:
		lead = maxf(lead, v.dot(dir))
	var u: Vector3 = Vector3.RIGHT if absf(dir.x) < 0.5 else Vector3.UP
	var w: Vector3 = dir.cross(u).normalized()
	u = w.cross(dir).normalized()
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for v in faces:
		if v.dot(dir) >= lead - BAND:
			var q := Vector2(v.dot(u), v.dot(w))
			lo = lo.min(q)
			hi = hi.max(q)
	var tm: TriangleMesh = truck_mesh(model)
	var tf: PackedVector3Array = truck_faces(model)
	var hits: Array[float] = []
	var inside: int = 0
	var nu: int = clampi(int((hi.x - lo.x) / STEP), 1, 80)
	var nw: int = clampi(int((hi.y - lo.y) / STEP), 1, 80)
	for i in nu + 1:
		for j in nw + 1:
			var o: Vector3 = dir * lead + u * lerpf(lo.x, hi.x, float(i) / nu) + w * lerpf(lo.y, hi.y, float(j) / nw)
			var r: Dictionary = tm.intersect_ray(o, dir)
			if r.is_empty():
				continue
			var d: float = ((r["position"] as Vector3) - o).dot(dir)
			if d > max_move:
				continue
			var fi: int = int(r["face_index"])
			if fi >= 0 and fi * 3 + 2 < tf.size():
				var n: Vector3 = PartOverlap.outward(tf[fi * 3], tf[fi * 3 + 1], tf[fi * 3 + 2])
				if n.dot(dir) > 0.0:                    # bateu por dentro: este ponto da peca ja esta na lataria
					inside += 1
					continue
			hits.append(d)
	if hits.size() < MIN_HITS or inside > hits.size():
		return 0.0
	hits.sort()
	var best: float = hits[int(floor((hits.size() - 1) * quant))]
	if best - hits[0] <= SMALL:                          # T-381: saliencia de poucos mm (friso, borracha): para nela
		best = hits[0]
	var move: float = best - gap
	if move < MIN_MOVE:
		return 0.0
	var parent: Node3D = node.get_parent() as Node3D
	var local: Vector3 = dir * move
	if parent != null:                                   # (o ponto de encaixe pode estar girado/escalado)
		local = PartFit.rel_xform(parent, model).basis.inverse() * (dir * move)
	node.position += local
	node.set_meta("part_snap", move)
	if best > hits[0] + SMALL:                           # T-381: passou por um suporte pequeno de fabrica: ele some
		node.set_meta("part_snap_hide", swept_box(faces, dir, lead, move))
	return move


## T-381: caixa (espaco do modelo) do que a peca atravessou ao andar `move` na direcao `dir`: a caixa da peca ja no
## lugar, so na faixa entre a face da frente antes de andar e HIDE_BACK alem da face da frente depois. O que a lataria
## tiver INTEIRO ali dentro (os 3 vertices) e um suporte pequeno que ficou dentro da peca: o TruckNode esconde
## (`_refresh_stock`, como o espelho e o para-lama de fabrica). A chapa grande em volta tem vertice fora e fica.
static func swept_box(faces: PackedVector3Array, dir: Vector3, lead: float, move: float) -> AABB:
	var box: AABB = PartOverlap.box_of(faces)
	box.position += dir * move
	var lo: float = lead - 0.002                         # (face da frente antes de andar)
	var hi: float = lead + move + HIDE_BACK              # (face da frente depois + o que fica atras dela)
	var axis: int = 0 if absf(dir.x) > 0.5 else (1 if absf(dir.y) > 0.5 else 2)
	var s: float = signf(dir[axis])
	var a: float = lo * s
	var b: float = hi * s
	box.position[axis] = minf(a, b)
	box.size[axis] = absf(b - a)
	for k in 3:                                          # (suporte que passa um pouco da borda da peca tambem)
		if k != axis:
			box.position[k] -= HIDE_GROW
			box.size[k] += 2.0 * HIDE_GROW
	return box


## T-381: caixas `part_snap_hide` das pecas montadas em `model` (para o TruckNode esconder o que ficou dentro).
static func hide_boxes(model: Node3D) -> Array[AABB]:
	var out: Array[AABB] = []
	if model == null:
		return out
	for n in model.find_children("acc_*", "Node3D", true, false):
		if n.has_meta("part_snap_hide") and not n.is_queued_for_deletion():
			out.append(n.get_meta("part_snap_hide") as AABB)
	return out


## Malha do caminhao SEM as pecas da oficina (nos `acc_*`), com tudo o que o modelo tem (inclusive o que fica embaixo
## de MOUNT_*: nas HAYATE o para-choque de fabrica fica la). T-381: feita das malhas ORIGINAIS (antes do que o jogo
## esconde: espelho, para-lama, suporte), entao e igual para todo caminhao do mesmo modelo: cache por modelo (estatico,
## ~90 ms no PC para montar; antes era uma vez por caminhao) e no no (meta).
static var _tm_cache: Dictionary = {}       # chave do modelo -> [TriangleMesh, faces]


static func truck_mesh(model: Node3D) -> TriangleMesh:
	if model.has_meta("t373_truck_tm"):
		return model.get_meta("t373_truck_tm") as TriangleMesh
	var key: String = _model_key(model)
	if key == "" or not _tm_cache.has(key):
		var tm := TriangleMesh.new()
		tm.create_from_faces(PartOverlap.faces_of([model], model, func(n: Node) -> bool: return String(n.name).begins_with("acc_"), true))
		var entry: Array = [tm, tm.get_faces()]       # (o face_index do raio e o desta lista)
		if key == "":
			model.set_meta("t373_truck_tm", entry[0])
			model.set_meta("t373_truck_tf", entry[1])
			return tm
		_tm_cache[key] = entry
	model.set_meta("t373_truck_tm", _tm_cache[key][0])
	model.set_meta("t373_truck_tf", _tm_cache[key][1])
	return _tm_cache[key][0] as TriangleMesh


## Chave do modelo do caminhao (TruckNode pai: caminho do modelo + decoracao de fabrica); "" = sem cache estatico.
static func _model_key(model: Node3D) -> String:
	var t: Node = model.get_parent()
	if t == null or not t is TruckNode:
		return ""
	var tn: TruckNode = t as TruckNode
	return "%s|%s" % [TruckNode.model_path(tn.body_kind, tn.cab_kind), tn.factory_deco]


static func truck_faces(model: Node3D) -> PackedVector3Array:
	truck_mesh(model)
	return model.get_meta("t373_truck_tf") as PackedVector3Array
