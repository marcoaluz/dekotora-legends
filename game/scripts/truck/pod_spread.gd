class_name PodSpread
extends RefCounted
## T-386 (decisao 3 do Marco: AUMENTAR os canhoes do deque; a auditoria T-373 media 0,44-0,63 da largura da cabine contra
## 0,79 dos outros deques): os canhoes (nos POD* dos deques `stack.kind == "pods"`) se afastam para os lados ate a fileira
## ocupar a largura dos outros deques (DECK_W, o W do blender/scripts/accessories/deck_t211.py), no maximo a largura da
## caixa do encaixe naquele caminhao. Cada canhao continua igual (mesmo tamanho, altura e fundo): so muda o espaco entre eles, entao
## altura da pilha, caixa do encaixe e preco nao mudam. Em cima de uma caixa (2o nivel) a fileira cabe na face de cima da
## caixa de baixo (`fit_on`). Codigo puro (montagem, testes, garagem, servidor nao usa).

const DECK_W: float = 2.14        # m (escala da peca): largura dos deques de caixa (deck_t211.py W)
const MIN_MOVE: float = 0.002     # m: abaixo disto nao mexe
const BOX_MARGIN: float = 0.01    # m: folga de cada lado ate a borda da caixa do encaixe


static func handles(entry: Dictionary) -> bool:
	var st: Variant = entry.get("stack", null)
	return st is Dictionary and String((st as Dictionary).get("kind", "")) == "pods"


## Afasta os canhoes de `node` (ja com a escala do encaixe) ate a largura dos outros deques (limitada pelo encaixe `s`).
## Devolve a largura final da fileira (escala da peca) ou 0 se nao mexeu.
static func apply(node: Node3D, s: Dictionary, entry: Dictionary) -> float:
	if not handles(entry):
		return 0.0
	var sc: float = maxf(absf(node.scale.x), 0.01)
	var target: float = DECK_W
	if s.has("box"):                              # (a caixa do encaixe; o `width` da americana e o do vao estreito)
		target = minf(target, (TruckSockets.aabb_of(s["box"]).size.x - 2.0 * BOX_MARGIN) / sc)
	return spread(node, target)


## Fileira de canhoes de uma peca de cima (2o nivel) dentro da face de cima da de baixo (`top_rect` [x0, x1, ...], na
## escala da peca de baixo; as duas pecas tem a mesma escala).
static func fit_on(upper: Node3D, upper_entry: Dictionary, lower_entry: Dictionary) -> float:
	if not handles(upper_entry):
		return 0.0
	var st: Variant = lower_entry.get("stack", null)
	var rect: Array = (st as Dictionary).get("top_rect", []) if st is Dictionary else []
	if rect.size() < 2:
		return 0.0
	return spread(upper, minf(DECK_W, float(rect[1]) - float(rect[0])))


## Poe a fileira de canhoes de `node` com `width` de largura (espaco da peca), centrada; nunca mais apertada que no
## modelo (parte sempre do lugar original de cada canhao: chamar de novo com outra largura refaz). Devolve a largura
## final, ou 0 se ficou como no modelo.
static func spread(node: Node3D, width: float) -> float:
	var pods: Array[Node3D] = SocketSeat._pods(node)
	if pods.size() < 2:
		return 0.0
	for pod in pods:                              # volta ao lugar do modelo (so x; a altura e do assento)
		if pod.has_meta("pod_home_x"):
			pod.position.x = float(pod.get_meta("pod_home_x"))
		else:
			pod.set_meta("pod_home_x", pod.position.x)
	node.remove_meta("pod_spread")
	var boxes: Array[AABB] = []
	for pod in pods:
		boxes.append(PartFit.rel_xform(pod, node) * SocketSeat._local_aabb(pod))
	var li: int = 0
	var ri: int = 0
	for i in boxes.size():
		if boxes[i].get_center().x < boxes[li].get_center().x:
			li = i
		if boxes[i].get_center().x > boxes[ri].get_center().x:
			ri = i
	var cl: float = boxes[li].get_center().x
	var cr: float = boxes[ri].get_center().x
	var hl: float = cl - boxes[li].position.x
	var hr: float = boxes[ri].end.x - cr
	if cr - cl < 0.01:
		return 0.0
	var k: float = (width - hl - hr) / (cr - cl)
	if k <= 1.0:
		return 0.0
	var lo: float = k * cl - hl                   # fileira nova (antes de centrar)
	var hi: float = k * cr + hr
	var shift: float = -(lo + hi) * 0.5
	for i in pods.size():
		var cx: float = boxes[i].get_center().x
		var dx: float = k * cx + shift - cx
		if absf(dx) < MIN_MOVE:
			continue
		var parent_xf: Transform3D = PartFit.rel_xform(pods[i].get_parent() as Node3D, node)
		pods[i].position += parent_xf.basis.inverse() * Vector3(dx, 0.0, 0.0)
	node.set_meta("pod_spread", snappedf(hi - lo, 0.001))
	return hi - lo
