class_name StepFit
extends RefCounted
## T-429 (decisao 5 da T-408, pedido do Marco): os 5 degraus classicos viraram pecas da oficina, montadas no encaixe
## `steps_r/l` medido em cada caminhao (blender/scripts/lib/t429_steps.py, chamado pelo build_sockets): embaixo da
## porta, colado na lataria, sem passar da roda da frente, do para-choque, dos escapamentos nem da saia.
## O encaixe traz o ponto (topo, costas, meio do comprimento), o comprimento livre `len`, a altura `drop` (do topo
## ate o degrau de baixo) e quanto pode sair para fora `out`. A peca (blender/scripts/build_t429_steps.py) tem a origem
## no mesmo ponto, cresce para fora (+x), para baixo (-y) e no comprimento (z, centrada); aqui ela estica no
## comprimento e na altura (dentro de limites) e so encolhe para fora. O lado L e o R espelhado (mesma medida).
## Codigo puro (montagem, testes, garagem).

const FIT := "step"
const SLOT := "steps"
const LEN_MIN: float = 0.36            # escala minima do comprimento (encaixes curtos: curta, Canter)
const LEN_MAX: float = 1.30
const DROP_MIN: float = 0.75
const DROP_MAX: float = 1.15
const OUT_MIN: float = 0.70
const TOP_TOL: float = 0.012           # m: topo da peca no topo medido (encosta embaixo da lataria)


static func handles(entry: Dictionary) -> bool:
	return String(entry.get("fit", "")) == FIT


static func socket_name(entry: Dictionary, side: String) -> String:
	return String(entry.get("socket_left", "steps_l")) if side == "L" else String(entry.get("socket", "steps_r"))


## Escala (x = para fora, y = altura, z = comprimento) da peca neste encaixe. Sem sinal (o lado L inverte o x).
static func scale_vec(s: Dictionary, entry: Dictionary) -> Vector3:
	var nl: float = float(entry.get("nominal_len", 0.0))
	var nd: float = float(entry.get("nominal_drop", 0.0))
	var no: float = float(entry.get("nominal_out", 0.0))
	if nl <= 0.0 or nd <= 0.0 or no <= 0.0:
		return Vector3.ONE
	return Vector3(clampf(float(s.get("out", no)) / no, OUT_MIN, 1.0),
			clampf(float(s.get("drop", nd)) / nd, DROP_MIN, DROP_MAX),
			clampf(float(s.get("len", nl)) / nl, LEN_MIN, LEN_MAX))


## Poe o degrau ja instanciado (filho do SOCKET_steps_r/l, no ponto do encaixe) no tamanho do encaixe.
static func apply(node: Node3D, data: Dictionary, entry: Dictionary, side: String) -> void:
	var s: Dictionary = TruckSockets.socket(data, socket_name(entry, side))
	if s.is_empty():
		return
	var sc: Vector3 = scale_vec(s, entry)
	if side == "L":
		sc.x = -sc.x
	node.transform = Transform3D(Basis.from_scale(sc), Vector3.ZERO)
	node.set_meta("step_scale", sc)


## Conferencia de um degrau montado: dentro da caixa do encaixe, topo encostado embaixo da lataria (no topo medido),
## lado certo e fora das zonas protegidas (a porta e isenta: o degrau fica embaixo dela). Lista vazia = cabe.
static func problems(model: Node3D, data: Dictionary, entry: Dictionary, node: Node3D, side: String) -> Array[String]:
	var out: Array[String] = []
	var s: Dictionary = TruckSockets.socket(data, socket_name(entry, side))
	if s.is_empty():
		return ["sem encaixe %s" % socket_name(entry, side)]
	var box: AABB = PartFit.aabb_in(node, model)
	if not PartFit.inside(box, TruckSockets.aabb_of(s["box"]), 0.005):
		out.append("%s: sai da caixa do encaixe (%s)" % [side, PartFit._fmt(box)])
	var a: Array = s.get("anchor", [0.0, 0.0, 0.0])
	if absf(box.end.y - float(a[1])) > TOP_TOL:
		out.append("%s: topo %.3f fora do topo medido %.3f" % [side, box.end.y, float(a[1])])
	if (box.get_center().x > 0.0) != (side == "R"):
		out.append("%s: do lado errado (x %.2f)" % [side, box.get_center().x])
	for z in data.get("protected", {}):
		var zv: Dictionary = data["protected"][z]
		if PartFit._exempt(SLOT, zv):
			continue
		if PartFit.zone_overlaps(zv, box, 0.002):
			out.append("%s: cobre a zona protegida %s" % [side, z])
	return out
