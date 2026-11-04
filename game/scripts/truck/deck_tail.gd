class_name DeckTail
extends RefCounted
## T-272 etapa 4b (docx do Marco, imagem 7; decisao P10 a): nas cabines com teto fundo (planas HAYATE) o deque ficava na
## frente do teto e sobrava ~1,7 m de teto vazio atras dele ate a carga. Agora o deque ESTICA PARA TRAS: uma plataforma da
## mesma largura e na cor da peca (DecoStyle: deco_body/deco_trim/deco_led), das costas do deque ate o fim do teto da
## cabine (`roof_end_z` do encaixe, medido por raios), assentada no teto real (grade de raios, como o assento do deque).
## So onde o teto passa TAIL_MIN do deque (nas outras cabines o deque ja ocupa o teto). No SEAT_tail (o teste separa).

const TAIL_MIN: float = 0.60          # m: teto livre atras do deque a partir do qual ele estica
const END_GAP: float = 0.02           # m: a plataforma termina isto antes do fim do teto
const H_MAX: float = 0.16             # m: altura maxima da plataforma acima da base do deque
const H_FRAC: float = 0.45            # (no maximo esta fracao da altura do deque)
const LED_STEP: float = 0.16          # m: LEDs na lateral da plataforma (so se o deque tem LED)
const NAME := "SEAT_tail"


## Teto livre atras do deque neste caminhao (m); 0 = nao estica.
static func room(s: Dictionary) -> float:
	if not s.has("roof_end_z") or not s.has("anchor"):
		return 0.0
	var r: float = float(s["roof_end_z"]) - float((s["anchor"] as Array)[2])
	return r if r >= TAIL_MIN else 0.0


## Cria a plataforma no deque `node` (filho do SOCKET_andon `mount`). `surf` = grades do teto (SocketSeat.surfaces).
static func add(node: Node3D, mount: Node3D, s: Dictionary, surf: Dictionary, entry: Dictionary) -> void:
	if room(s) <= 0.0 or not bool(entry.get("deck_tail", true)):   # (T-282: os cilindros de teto nao esticam)
		return
	var anchor: Vector3 = mount.position
	# caixa da PECA (catalogo) no espaco do encaixe: o assento (SEAT_skirt) desce ate o teto e nao conta
	var b: AABB = node.transform * SocketSeat.bounds(entry)
	var hx: float = float((s["box"] as Array)[1][0]) - 0.006 if s.has("box") else 1.2
	var x0: float = maxf(b.position.x, -hx)
	var x1: float = minf(b.end.x, hx)
	var z0: float = b.end.z - 0.01
	var z1: float = float(s["roof_end_z"]) - anchor.z - END_GAP
	if z1 - z0 < 0.25 or x1 - x0 < 0.5:
		return
	var y_top: float = b.position.y + minf(H_MAX, b.size.y * H_FRAC)
	var nz: int = maxi(2, int(ceil((z1 - z0) / 0.1)))
	var inv: Transform3D = node.transform.affine_inverse()
	var mesh := FrontMesh.new()
	var floor_at := func(x: float, z: float) -> float:
		var h: float = SocketSeat.roof_h(surf, anchor.x + x, anchor.z + z)
		return (h - anchor.y - SocketSeat.EMBED) if h > SocketSeat.MISS + 1.0 else y_top - 0.06
	var body: String = "deco_body"
	var trim: String = "deco_trim"
	var band: float = minf(0.03, (y_top - b.position.y) * 0.3)
	for i in nz:
		var za: float = lerpf(z0, z1, i / float(nz))
		var zb: float = lerpf(z0, z1, (i + 1) / float(nz))
		mesh.quad_n(body, Vector3(x0, y_top, za), Vector3(x1, y_top, za), Vector3(x1, y_top, zb), Vector3(x0, y_top, zb), Vector3.UP)
		for side in [-1.0, 1.0]:
			var x: float = x1 if side > 0.0 else x0
			var fa: float = floor_at.call(x, za)
			var fb: float = floor_at.call(x, zb)
			var n := Vector3(side, 0, 0)
			mesh.quad_n(body, Vector3(x, fa, za), Vector3(x, y_top - band, za), Vector3(x, y_top - band, zb), Vector3(x, fb, zb), n)
			mesh.quad_n(trim, Vector3(x + side * 0.003, y_top - band, za), Vector3(x + side * 0.003, y_top + 0.003, za),
					Vector3(x + side * 0.003, y_top + 0.003, zb), Vector3(x + side * 0.003, y_top - band, zb), n)
	var nx: int = maxi(2, int(ceil((x1 - x0) / 0.1)))         # tampa de tras, ate o teto
	for i in nx:
		var xa: float = lerpf(x0, x1, i / float(nx))
		var xb: float = lerpf(x0, x1, (i + 1) / float(nx))
		mesh.quad_n(trim, Vector3(xa, floor_at.call(xa, z1), z1), Vector3(xb, floor_at.call(xb, z1), z1),
				Vector3(xb, y_top, z1), Vector3(xa, y_top, z1), Vector3(0, 0, 1))
	if "deco_led" in (entry.get("materials_used", []) as Array):
		var ly: float = (y_top - band + maxf(floor_at.call(x1, z0), floor_at.call(x1, z1))) * 0.5
		var size: float = minf(0.045, (y_top - band - maxf(floor_at.call(x1, z0), floor_at.call(x1, z1))) * 0.6)
		if size >= 0.02:
			var z: float = z0 + LED_STEP * 0.75
			while z < z1 - LED_STEP * 0.4:
				mesh.led("deco_led", Vector3(x1 + 0.004, ly, z), Vector3.RIGHT, size)
				mesh.led("deco_led", Vector3(x0 - 0.004, ly, z), Vector3.LEFT, size)
				z += LED_STEP
	# malha no espaco do deque (inclinado e escalado pelo assento)
	for k in mesh.order:
		var g: Dictionary = mesh.groups[k]
		var v: PackedVector3Array = g["v"]
		var nn: PackedVector3Array = g["n"]
		for i in v.size():
			v[i] = inv * v[i]
			nn[i] = (inv.basis * nn[i]).normalized()
		g["v"] = v
		g["n"] = nn
	var mats: Dictionary = {}
	for m in mesh.order:
		var nm := StandardMaterial3D.new()
		nm.resource_name = m                           # o DecoStyle troca pela cor da peca
		mats[m] = nm
	var holder := Node3D.new()
	holder.name = NAME
	node.add_child(holder)
	mesh.commit(holder, mats, NAME)
	holder.set_meta("tail_len", z1 - z0)
