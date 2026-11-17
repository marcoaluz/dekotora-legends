class_name CrestStack
extends RefCounted
## T-424 (decisao do Marco: "aceita bau sim"): os topos altos dos chefes no Deque frontal (torii do Daichi, leque do Renji,
## 1,24 m; `stack.kind` = "crest" no catalogo) aceitam a Segunda parte do teto (bau/cilindro, `roof_box`). Juntos, o bau
## fica no teto e o topo vai EM CIMA dele (RoofBox "por baixo"), encolhido por igual ate caber na altura maxima do
## encaixe (`stack_max_y`) e centrado na face de cima do bau. Bau sem face plana (os do Daichi: dragao, santuario) apoia
## o estrado do topo no ponto mais alto dele, com 4 pes (ouro no torii, cromo no leque) descendo ate o bau (raio na
## malha dele: o pe para no que encontrar). O topo nunca leva nada em cima e nao vai em cima de outro deque.
## Codigo puro (perfil, servidor, garagem, TruckNode e testes).

const KIND := "crest"
const K_MAX: float = 0.75        # maior escala do topo em cima do bau (proporcao: o topo nao engole o bau)
const K_MIN: float = 0.45        # menor escala que ainda le como o topo do chefe (abaixo disso: nao cabe)
const POST_W: float = 0.045      # m (no caminhao): espessura do pe do estrado (bau sem face plana)
const FOOT_W: float = 0.085      # m: sapata do pe
const POST_INSET: float = 0.10   # (escala da peca de cima) pe para dentro da quina do estrado
const PREFIX := "SEAT_crest_post_"   # (SEAT_: o teste separa o apoio da peca)

static var _faces: Dictionary = {}   # id do bau -> triangulos (espaco do bau, sem LOD/assento): raio dos pes


static func is_crest(entry: Dictionary) -> bool:
	return String(SocketSeat.stack_info(entry).get("kind", "")) == KIND


## Altura (y local da peca de baixo) onde o estrado do topo apoia: a face de cima (stack.top_y) ou o ponto mais alto.
static func support_y(lower: Dictionary) -> float:
	var info: Dictionary = SocketSeat.stack_info(lower)
	if info.has("top_y"):
		return float(info["top_y"])
	return SocketSeat.bounds(lower).end.y


## Escala do topo `upper` em cima do bau `lower` neste caminhao (0 = nao cabe). `lower_scale` = escala da peca de baixo.
static func scale_on(data: Dictionary, lower: Dictionary, upper: Dictionary, lower_scale: float) -> float:
	if not is_crest(upper) or not RoofBox.is_roofbox(lower) or lower_scale <= 0.0:
		return 0.0
	var s: Dictionary = TruckSockets.socket(data, "andon")
	if not s.has("stack_max_y") or not s.has("anchor"):
		return 0.0
	var h: float = SocketSeat.bounds(upper).end.y
	if h <= 0.0:
		return 0.0
	var room: float = (float(s["stack_max_y"]) - float(s["anchor"][1])) / lower_scale - support_y(lower)
	var k: float = minf(K_MAX, room / h)
	return k if k >= K_MIN else 0.0


## O topo cabe em cima do bau neste caminhao?
static func fits(data: Dictionary, lower: Dictionary, upper: Dictionary) -> bool:
	return scale_on(data, lower, upper, TruckSockets.fit_scale(data, lower)) > 0.0


## Poe o topo `upper` (filho de `lower`, ja instanciado) em cima do bau: escala `scale_on`, centrado na face de cima.
static func place(upper: Node3D, lower: Node3D, lower_entry: Dictionary, upper_entry: Dictionary) -> void:
	var mount: Node3D = lower.get_parent() as Node3D
	var data: Dictionary = mount.get_meta("sockets", {}) if mount != null else {}
	var k: float = scale_on(data, lower_entry, upper_entry, maxf(lower.scale.x, 0.01))
	if k <= 0.0:
		k = K_MIN                                         # (sem dados do caminhao: prevista sempre pela regra antes)
	var lb: AABB = SocketSeat.bounds(lower_entry)
	var ub: AABB = SocketSeat.bounds(upper_entry)
	var info: Dictionary = SocketSeat.stack_info(lower_entry)
	var cz: float = lb.get_center().z
	if info.has("top_rect"):
		var r: Array = info["top_rect"]
		cz = (float(r[2]) + float(r[3])) * 0.5
	var z: float = cz - ub.get_center().z * k
	upper.transform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * k), Vector3(0.0, support_y(lower_entry) - SocketSeat.EMBED, z))
	upper.set_meta("crest_scale", k)
	if not info.has("top_y"):
		add_posts(upper, lower, lower_entry, upper_entry, k)


## 4 pes do estrado ate o bau (filhos do topo): cada um desce pela malha do bau ate o primeiro ponto que encontrar.
## T-450: tambem os pes da peca do teto em cima do deque sem face plana (RoofPerch, k = 1).
static func add_posts(upper: Node3D, lower: Node3D, lower_entry: Dictionary, upper_entry: Dictionary, k: float) -> void:
	var faces: PackedVector3Array = _lower_faces(lower, upper, String(lower_entry.get("id", "")))
	var ub: AABB = SocketSeat.bounds(upper_entry)
	var y_top: float = upper.position.y + SocketSeat.EMBED          # fundo do estrado (espaco do bau)
	var wsc: float = maxf(lower.scale.x * k, 0.01)                    # metros do caminhao -> unidades do topo
	var mat: String = "paint_gold" if "paint_gold" in (upper_entry.get("materials_used", []) as Array) else "chrome"
	var n: int = 0
	for sx in [-1.0, 1.0]:
		for zq in [ub.position.z + POST_INSET, ub.end.z - POST_INSET]:
			var ul := Vector3((ub.end.x - POST_INSET) * sx, 0.0, zq)           # pe no espaco do topo (y = fundo do estrado)
			var ll: Vector3 = upper.transform * ul                                # no espaco do bau
			var y_bot: float = _ray_down(faces, Vector3(ll.x, y_top - 0.01, ll.z))
			var len_l: float = (y_top - y_bot) / k
			if len_l < 0.02:
				continue
			upper.add_child(_box(PREFIX + str(n), Vector3(POST_W / wsc, len_l + SocketSeat.EMBED / k, POST_W / wsc),
					Vector3(ul.x, -len_l * 0.5, ul.z), mat))
			upper.add_child(_box(PREFIX + "foot" + str(n), Vector3(FOOT_W / wsc, 0.012 / wsc, FOOT_W / wsc),
					Vector3(ul.x, -len_l + 0.006 / wsc, ul.z), mat))
			n += 1


## Ponto mais alto da malha do bau logo abaixo de `o` (espaco do bau); 0 (base) se nao encontrar nada.
static func _ray_down(faces: PackedVector3Array, o: Vector3) -> float:
	var best: float = 0.0
	for i in range(0, faces.size() - 2, 3):
		var a: Vector3 = faces[i]
		var b: Vector3 = faces[i + 1]
		var c: Vector3 = faces[i + 2]
		if o.x < minf(a.x, minf(b.x, c.x)) or o.x > maxf(a.x, maxf(b.x, c.x)):
			continue
		if o.z < minf(a.z, minf(b.z, c.z)) or o.z > maxf(a.z, maxf(b.z, c.z)):
			continue
		var hit: Variant = Geometry3D.ray_intersects_triangle(o, Vector3.DOWN, a, b, c)
		if hit != null and (hit as Vector3).y > best:
			best = (hit as Vector3).y
	return best


## Triangulos do bau no espaco dele (so a malha da peca: sem LOD1, sem o topo, sem os nos SEAT_ do assento). Guardados
## por id (a malha do catalogo e a mesma em todo caminhao).
static func _lower_faces(lower: Node3D, upper: Node3D, id: String) -> PackedVector3Array:
	if id != "" and _faces.has(id):
		return _faces[id]
	var out := PackedVector3Array()
	var lod: Node = lower.get_node_or_null("part_lod1")
	for mi in lower.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		if m.mesh == null or upper.is_ancestor_of(m) or (lod != null and lod.is_ancestor_of(m)):
			continue
		var skip: bool = false
		var cur: Node = m
		while cur != null and cur != lower:
			if String(cur.name).begins_with(SocketSeat.SEAT_PREFIX):
				skip = true
				break
			cur = cur.get_parent()
		if skip:
			continue
		var xf: Transform3D = PartFit.rel_xform(m, lower)
		for v in m.mesh.get_faces():
			out.append(xf * v)
	if id != "":
		_faces[id] = out
	return out


static func _box(name: String, size: Vector3, center: Vector3, mat_name: String) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = size
	var mat := StandardMaterial3D.new()
	mat.resource_name = mat_name                      # o ChromeMatcap troca pelo cromo/ouro do caminhao
	mat.metallic = 1.0
	mat.roughness = 0.15
	mat.albedo_color = Color("#f0b83a") if mat_name == "paint_gold" else Color(0.9, 0.9, 0.92)
	bm.material = mat
	var mi := MeshInstance3D.new()
	mi.name = name
	mi.mesh = bm
	mi.position = center
	return mi
