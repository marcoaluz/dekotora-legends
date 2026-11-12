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

## fit -> [direcao, folga que fica, maximo que anda]
const RULES: Dictionary = {
	"bumper": [Vector3.BACK, 0.005, 0.15],
	"horn": [Vector3.DOWN, 0.003, 0.15],
	"stack": [Vector3.BACK, 0.005, 0.10],
}


static func handles(entry: Dictionary) -> bool:
	var fit: String = String(entry.get("fit", ""))
	if fit == "bumper":
		return not BumperWrap.handles(entry)          # (com abas, T-264, o BumperWrap mede o contato dele)
	return RULES.has(fit)


## Encosta pela regra do fit da peca. Devolve quanto andou (m); meta "part_snap" no no.
static func snap_entry(node: Node3D, model: Node3D, entry: Dictionary) -> float:
	var r: Array = RULES[String(entry.get("fit", ""))]
	return snap(node, model, r[0], float(r[1]), float(r[2]))


static func snap(node: Node3D, model: Node3D, dir: Vector3, gap: float, max_move: float) -> float:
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
	var best: float = hits[int(floor((hits.size() - 1) * HIT_Q))]
	var move: float = best - gap
	if move < MIN_MOVE:
		return 0.0
	var parent: Node3D = node.get_parent() as Node3D
	var local: Vector3 = dir * move
	if parent != null:                                   # (o ponto de encaixe pode estar girado/escalado)
		local = PartFit.rel_xform(parent, model).basis.inverse() * (dir * move)
	node.position += local
	node.set_meta("part_snap", move)
	return move


## Malha do caminhao SEM as pecas da oficina (nos `acc_*`), com tudo o que o modelo tem (inclusive o que fica embaixo
## de MOUNT_*: nas HAYATE o para-choque de fabrica fica la). Cache por modelo (meta).
static func truck_mesh(model: Node3D) -> TriangleMesh:
	if model.has_meta("t373_truck_tm"):
		return model.get_meta("t373_truck_tm") as TriangleMesh
	var tm := TriangleMesh.new()
	tm.create_from_faces(PartOverlap.faces_of([model], model, func(n: Node) -> bool: return String(n.name).begins_with("acc_")))
	model.set_meta("t373_truck_tm", tm)
	model.set_meta("t373_truck_tf", tm.get_faces())      # (o face_index do raio e o desta lista)
	return tm


static func truck_faces(model: Node3D) -> PackedVector3Array:
	truck_mesh(model)
	return model.get_meta("t373_truck_tf") as PackedVector3Array
