class_name RoofPerch
extends RefCounted
## T-450 (pedido do Marco: "quando coloco para instalar POR CIMA ele nao faz nada"): os deques de caixa que nao tem face
## de cima plana livre (`stack.kind` = "box" com `base` = false: o Deque com sobrancelhas neon, com os arcos de neon em
## cima da frente, e a Capa de teto com 3 luzes, baixa e arredondada) passam a aceitar a Segunda parte do teto (bau/
## cilindro, `roof_box`) POR CIMA: a peca fica acima do ponto mais alto do deque, em 4 pes cromados que descem ate ele
## (raio na malha do deque, CrestStack.add_posts). Antes esses deques levavam a peca sempre por baixo, e o botao POR CIMA
## da garagem ficava marcado sem mudar nada. Outro deque em cima deles (deque de 2 niveis, T-215) continua proibido.
## Codigo puro (perfil, servidor, garagem, TruckNode e testes).

const GAP: float = 0.012          # m (escala da peca): folga entre o ponto mais alto do deque e o fundo da peca


## O deque `lower` (entrada do catalogo) leva a peca do teto `upper` em pes, acima dele?
static func applies(lower: Dictionary, upper: Dictionary) -> bool:
	if not RoofBox.is_roofbox(upper):
		return false
	var info: Dictionary = SocketSeat.stack_info(lower)
	return not info.is_empty() and String(info.get("kind", "")) == "box" and not bool(info.get("base", false))


## Altura (y local do deque) onde o fundo da peca fica: acima do ponto mais alto do deque.
static func perch_y(lower: Dictionary) -> float:
	return SocketSeat.bounds(lower).end.y + GAP


## Cabe no caminhao? Topo da peca em pes <= `stack_max_y` do encaixe do deque.
static func fits(data: Dictionary, lower: Dictionary, upper: Dictionary) -> bool:
	if not applies(lower, upper):
		return false
	var s: Dictionary = TruckSockets.socket(data, "andon")
	if not s.has("stack_max_y") or not s.has("anchor"):
		return false
	var sc: float = TruckSockets.fit_scale(data, lower)
	var top: float = float(s["anchor"][1]) + (perch_y(lower) + SocketSeat.bounds(upper).end.y) * sc
	return top <= float(s["stack_max_y"]) + 0.001


## Poe a peca `upper` (filha de `lower`, ja instanciada) acima do deque, alinhada pelas costas como no 2o nivel, e os 4 pes.
static func place(upper: Node3D, lower: Node3D, lower_entry: Dictionary, upper_entry: Dictionary) -> void:
	upper.transform = Transform3D(Basis.IDENTITY, Vector3(0.0, perch_y(lower_entry), float(upper.get_meta("stack_back", 0.0))))
	upper.set_meta("perch", true)
	CrestStack.add_posts(upper, lower, lower_entry, upper_entry, 1.0)
