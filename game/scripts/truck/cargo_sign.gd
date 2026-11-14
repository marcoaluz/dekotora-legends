class_name CargoSign
extends RefCounted
## T-339 (pedido do Marco: "colocar as placas na carroceria em cima, como tinha antes, no inicio e fim da carroceria"):
## placas/andons em pe no TETO DA CARGA (lugar `cargo_sign`, "Placas do teto da carga", vai com a CARGA). O encaixe e
## medido por caminhao (blender/scripts/lib/t339_cargo_sign.py: so bau fechado; cargas abertas e tanque nao tem, a loja diz
## "so para bau fechado") e traz os dois pontos: `front` (logo atras da borda da frente do teto) e `rear` (logo antes da
## borda de tras). A peca escolhe onde aparece pelo estilo `pos` (GameState.set_part_pos, acao de rede `set_part_pos`):
##  - "both" (padrao, como os andons de fabrica antigos: um na frente e outro atras);
##  - "front" so na frente; "rear" so atras.
## As placas tem as duas faces iguais; a de tras gira 180 graus (o letreiro le certo para quem vem atras). Nos tetos mais
## estreitos (Canter) a placa encolhe ate caber entre os foguetes. Cresce so a que tem `sign_grow` no catalogo (T-386,
## decisao 3 do Marco: a `csign_classic` era menor que as outras): largura e altura ate esse fator, a espessura nao (a
## caixa do encaixe tem 0,36 m de fundo). Codigo puro (montagem, testes, garagem).

const SLOT := "cargo_sign"
const FIT := "cargo_sign"
const POS_BOTH := "both"
const POS_FRONT := "front"
const POS_REAR := "rear"
const POSITIONS: Array[String] = ["both", "front", "rear"]
const SCALE_MIN: float = 0.80
const ROOF_TOL: float = 0.015                  # m: pes no teto (folga)
const SPOT_TOL: float = 0.05                   # m: centro da placa no ponto do encaixe


static func handles(entry: Dictionary) -> bool:
	return String(entry.get("fit", "")) == FIT


## Posicao escolhida ("both" sem escolha).
static func pos_of(style: Dictionary) -> String:
	var p: String = String(style.get("pos", ""))
	return p if p in POSITIONS else POS_BOTH


## Lados montados ("F" = frente, "B" = tras) para o estilo da peca.
static func sides(style: Dictionary) -> Array:
	match pos_of(style):
		POS_FRONT:
			return ["F"]
		POS_REAR:
			return ["B"]
	return ["F", "B"]


static func spot_of(side: String) -> String:
	return "rear" if side == "B" else "front"


## Escala da placa neste caminhao (largura e altura): encolhe ate caber na largura util do teto; cresce ate `sign_grow`.
static func scale_for(s: Dictionary, entry: Dictionary) -> float:
	var nom: float = float(entry.get("nominal_w", 0.0))
	var half: float = float(s.get("half_w", 0.0))
	var grow: float = maxf(float(entry.get("sign_grow", 1.0)), 1.0)
	if nom <= 0.0 or half <= 0.0:
		return 1.0
	return clampf(2.0 * half / nom, SCALE_MIN, grow)


## Escala completa (x, y, z): a espessura (z) nunca cresce (o fundo da caixa do encaixe e justo).
static func scale_vec(s: Dictionary, entry: Dictionary) -> Vector3:
	var sc: float = scale_for(s, entry)
	return Vector3(sc, sc, minf(sc, 1.0))


## Poe a placa ja instanciada (filha do SOCKET_cargo_sign) no ponto da frente ou de tras.
static func apply(node: Node3D, data: Dictionary, entry: Dictionary, side: String) -> void:
	var s: Dictionary = TruckSockets.socket(data, SLOT)
	if s.is_empty():
		return
	var spot: String = spot_of(side)
	var a: Array = s.get("anchor", [0.0, 0.0, 0.0])
	var p: Array = s.get(spot, a)
	node.position = Vector3(float(p[0]) - float(a[0]), float(p[1]) - float(a[1]), float(p[2]) - float(a[2]))
	node.transform.basis = Basis(Vector3.UP, PI if spot == "rear" else 0.0) * Basis.from_scale(scale_vec(s, entry))
	node.set_meta("cargo_sign_spot", spot)


## Conferencia de uma placa montada (`node`, lado `side`): dentro da caixa do encaixe, pes no teto, no ponto certo e fora
## das zonas protegidas. Lista vazia = cabe.
static func problems(model: Node3D, data: Dictionary, node: Node3D, side: String) -> Array[String]:
	var out: Array[String] = []
	var s: Dictionary = TruckSockets.socket(data, SLOT)
	if s.is_empty():
		return ["sem encaixe cargo_sign"]
	var box: AABB = PartFit.aabb_in(node, model)
	if not PartFit.inside(box, TruckSockets.aabb_of(s["box"])):
		out.append("%s: sai da caixa do encaixe (%s)" % [side, PartFit._fmt(box)])
	if absf(box.position.y - float(s.get("roof_y", 0.0))) > ROOF_TOL:
		out.append("%s: pes fora do teto (base %.3f, teto %.3f)" % [side, box.position.y, float(s.get("roof_y", 0.0))])
	var p: Array = s.get(spot_of(side), [0.0, 0.0, 0.0])
	if absf(box.get_center().z - float(p[2])) > SPOT_TOL or absf(box.get_center().x - float(p[0])) > SPOT_TOL:
		out.append("%s: fora do ponto (%.2f, %.2f)" % [side, box.get_center().x, box.get_center().z])
	for z in data.get("protected", {}):
		if PartFit.zone_overlaps(data["protected"][z], box, 0.002):
			out.append("%s: cobre a zona protegida %s" % [side, z])
	return out
