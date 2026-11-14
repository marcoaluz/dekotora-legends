class_name PartNudge
extends RefCounted
## T-381 (auditoria das pecas, parte 2, docs/AUDITORIA_PECAS.md): ajuste FINO de posicao de uma peca num caminhao, lido de
## uma tabela medida (TABLE). So desloca o no da peca (nada de escala, malha ou arte): a peca que ficou solta 2-4 cm no
## ar encosta na lataria mais perto, a que entrou 2-3 cm sai pelo eixo da regra. A tabela e feita por
## tools_dev/gen_part_nudge_t381.gd (mede com PartOverlap, aceita o ajuste so se a peca passa a encostar sem entrar) e
## conferida por tests/test_part_overlap_scene_t373.gd. Mudou o modelo de um caminhao, o encaixe ou a peca: rode a
## ferramenta de novo.
##
## Formato: {"version": 1, "nudge": {"<modelo>": {"<id da peca>": [[dx, dy, dz], ...]}}}; um deslocamento por no montado
## (na ordem em que o TruckNode monta: lado R e depois L), em metros, no espaco do modelo do caminhao.

const TABLE := "res://assets/vehicles/dekotora/truck/part_nudge.json"
const MAX_NUDGE: float = 0.08     # m: mais que isto nao e ajuste fino (a tabela nunca passa disso)

static var _table: Dictionary = {}
static var _loaded: bool = false
static var disabled: bool = false  # (a ferramenta mede a peca sem o ajuste)


static func table() -> Dictionary:
	if not _loaded:
		_loaded = true
		if FileAccess.file_exists(TABLE):
			var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(TABLE))
			if v is Dictionary:
				_table = (v as Dictionary).get("nudge", {})
	return _table


static func reload() -> void:
	_loaded = false
	_table = {}


## Deslocamentos (espaco do modelo) da peca `id` no modelo `stem` (vazio = sem ajuste).
static func offsets(stem: String, id: String) -> Array:
	return (table().get(stem, {}) as Dictionary).get(id, [])


## Aplica o ajuste `index` (ordem de montagem) no no `node` da peca, ja montado no `model`. Devolve o deslocamento.
static func apply(node: Node3D, model: Node3D, stem: String, id: String, index: int) -> Vector3:
	if disabled or node == null:
		return Vector3.ZERO
	var list: Array = offsets(stem, id)
	if index < 0 or index >= list.size():
		return Vector3.ZERO
	var o: Array = list[index]
	var d := Vector3(float(o[0]), float(o[1]), float(o[2]))
	if d.length() > MAX_NUDGE or d == Vector3.ZERO:
		return Vector3.ZERO
	var parent: Node3D = node.get_parent() as Node3D
	var local: Vector3 = d
	if parent != null:                                   # (o ponto de encaixe pode estar girado/escalado)
		local = PartFit.rel_xform(parent, model).basis.inverse() * d
	node.position += local
	node.set_meta("part_nudge", d)
	return d
