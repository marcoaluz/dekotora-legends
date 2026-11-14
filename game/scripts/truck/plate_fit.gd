class_name PlateFit
extends RefCounted
## T-272 etapa 6 (P8 do Marco: caminhao Dekotora vem SEM placa; docx: "algumas placas a colocar... modelos com led e luz"
## e "algo para alterar a placa traseira"): placas compraveis, frente (encaixe `plate_front`, lugar `plate_front`) e tras
## (encaixe `plate_rear`, lugar `plate`). A peca e a MOLDURA (accessories/plate_t272/, build_t272e6_parts.py), feita em
## volta da placa nominal 0,40 x 0,20 m centrada na origem, virada para +Z, costas em z = 0; a placa em si (texto
## ficticio do PlateCatalog) e o quad do LicensePlates do TruckNode, posto dentro da moldura (`plate_z`).
## O lugar e o de sempre das placas (TruckPlateSpots): caixa da placa do para-choque instalado (da oficina ou o classico
## da frente) ou raios na lataria; a moldura encolhe para caber na caixa da placa do para-choque. Sem placa comprada, a
## caixa da placa do para-choque fica na cor de acabamento da peca (nada de retangulo branco vazio).

const NOMINAL := Vector2(0.40, 0.20)          # = LicensePlates.SIZE_TRUCK
const SOCKETS: Array[String] = ["plate_front", "plate_rear"]
const HOLDER_FIT: float = 1.04                # a moldura pode passar isto da caixa da placa do para-choque
const FLOAT_MAX: float = 0.03                 # m: costas da moldura a mais disto da lataria = solta (teste)
const MIN_TOUCH: int = 2                      # pontos das costas encostados para contar como presa (a barra de baixo)
const BRACKET := "plate_bracket"
const BRACKET_T: float = 0.012                # m: espessura da chapa de suporte da placa pendurada


static func handles(e: Dictionary) -> bool:
	return String(e.get("fit", "")) == "plate"


static func is_front(e: Dictionary) -> bool:
	return String(e.get("socket", "")) == "plate_front"


## Moldura montada e visivel no encaixe (null = nenhuma).
static func part_node(model: Node3D, socket: String) -> Node3D:
	var s: Node = model.find_child("SOCKET_" + socket, true, false)
	if s == null:
		return null
	for c in s.get_children():
		if c is Node3D and not c.is_queued_for_deletion() and (c as Node3D).visible and String(c.name).begins_with("acc_"):
			return c as Node3D
	return null


## Lugar da moldura e da placa no espaco de `truck` a partir do ponto do TruckPlateSpots (`spot`: transform do quad).
## Devolve {"frame": Transform3D (moldura, escala uniforme), "plate": Transform3D (quad da placa)}.
static func layout(spot: Transform3D, e: Dictionary, holder: AABB = AABB()) -> Dictionary:
	var k: float = spot.basis.x.length() / NOMINAL.x
	if holder.size != Vector3.ZERO:              # (caixa da placa do para-choque: a moldura cabe nela)
		var dm: Dictionary = e.get("dimensions_m", {})
		var fw: float = float(dm.get("x", NOMINAL.x))
		var fh: float = float(dm.get("y", NOMINAL.y))
		k = minf(k, minf(holder.size.x * HOLDER_FIT / fw, holder.size.y * HOLDER_FIT / fh) * 1.0)
		k = maxf(k, 0.5)
	var rot := Basis(spot.basis.x.normalized(), spot.basis.y.normalized(), spot.basis.z.normalized())
	var out_dir: Vector3 = rot.z
	var pz: float = float(e.get("plate_z", 0.01))
	return {"frame": Transform3D(rot * Basis.from_scale(Vector3.ONE * k), spot.origin),
		"plate": Transform3D(rot * Basis.from_scale(Vector3(NOMINAL.x * k, NOMINAL.y * k, 1.0)), spot.origin + out_dir * pz * k)}


## Poe as molduras montadas no lugar. `spots` = TruckPlateSpots.spots(truck, model, cab) (espaco de `truck`).
## Devolve [quad da frente ou null, quad de tras ou null] (Transform3D no espaco de `truck`).
static func place(truck: Node3D, model: Node3D, spots: Array) -> Array:
	var out: Array = [null, null]
	var cat: AccessoryCatalog = AccessoryCatalog.get_instance()
	var holders: Array = [TruckPlateSpots.front_holder(truck, model), TruckPlateSpots.rear_holder(truck, model)]
	for i in SOCKETS.size():
		var part: Node3D = part_node(model, SOCKETS[i])
		if part == null:
			continue
		var e: Dictionary = cat.entry(String(part.get_meta("acc_id", "")))
		if e.is_empty():
			e = cat.entry(_id_of(part))
		var h: Dictionary = holders[i]
		var lay: Dictionary = layout(spots[i], e, h.get("box", AABB()) as AABB)
		var parent: Node3D = part.get_parent() as Node3D
		part.transform = PlateSpot.rel_transform(parent, truck).affine_inverse() * (lay["frame"] as Transform3D)
		if i == 0:                                   # T-381: a moldura inteira (nao so a placa) na frente do que estiver ali
			var dz: float = front_clear(truck, model, part)
			part.set_meta("plate_clear", dz)
			if dz < 0.0:
				lay["frame"] = (lay["frame"] as Transform3D).translated(Vector3(0.0, 0.0, dz))
				lay["plate"] = (lay["plate"] as Transform3D).translated(Vector3(0.0, 0.0, dz))
				part.transform = PlateSpot.rel_transform(parent, truck).affine_inverse() * (lay["frame"] as Transform3D)
		out[i] = lay["plate"]
		var old: Node = part.get_node_or_null(BRACKET)
		if old != null:
			part.remove_child(old)
			old.free()
		if i == 1 and h.is_empty() and RearFit.part_node(model) == null:
			_bracket(truck, model, part)
	return out


## T-381 (AUDITORIA_PECAS Parte 2): quanto a moldura da FRENTE anda para a frente (z negativo, espaco de `truck`) para
## ficar na frente do que estiver na area dela. A extensao do para-choque (front_lip) passa na frente da metade de baixo
## da caixa da placa e a moldura comprada ficava 2-4 cm dentro dela. 0 = nada na frente; no maximo CLEAR_MAX.
const CLEAR_MAX: float = 0.08


static func front_clear(truck: Node3D, model: Node3D, part: Node3D) -> float:
	var fb: AABB = PartFit.aabb_in(part, truck)
	if fb.size == Vector3.ZERO:
		return 0.0
	# (so as outras PECAS: a lataria de fabrica em volta da caixa da placa ja e o lugar medido pelo TruckPlateSpots)
	var tms: Array = []
	for n in model.find_children("acc_*", "Node3D", true, false):
		if n == part or n.is_queued_for_deletion() or PlateSpot.in_plate(n, model) or String(n.get_parent().name).begins_with("SOCKET_plate_"):
			continue
		var nx: Transform3D = PlateSpot.rel_transform(n as Node3D, truck)
		for e in PlateSpot.triangle_meshes(n):
			e[1] = nx * (e[1] as Transform3D)
			tms.append(e)
	if tms.is_empty():
		return 0.0
	var c: Vector3 = fb.get_center()
	var hit: float = PlateSpot.surface_z(tms, Vector2(c.x, c.y), fb.size.x * 0.45, true, fb.size.y * 0.45)
	if is_nan(hit) or hit >= fb.end.z - 0.003:
		return 0.0
	var dz: float = hit - PlateSpot.GAP - fb.end.z
	return dz if dz >= -CLEAR_MAX else 0.0


## Placa de tras pendurada embaixo da carga (sem para-choque da oficina e sem barra de lanternas atras dela): chapa de
## suporte das costas da moldura ate o fundo da carga (filha da moldura: sai junto com ela).
static func _bracket(truck: Node3D, model: Node3D, part: Node3D) -> void:
	var rm: Dictionary = TruckPlateSpots._rear_measure(model)
	if rm.is_empty():
		return
	var ft: Transform3D = PlateSpot.rel_transform(part, truck)
	var tms: Array = PlateSpot.triangle_meshes(model, ft.origin.y - 0.3, ft.origin.y + 0.7)
	var mt: Transform3D = PlateSpot.rel_transform(model, truck)
	for e in tms:
		e[1] = mt * (e[1] as Transform3D)
	if _touching(tms, ft) >= MIN_TOUCH:
		return                                      # (encostada em algo: barra de lanternas de fabrica)
	var fb: AABB = PartFit.aabb_in(part, truck)
	var sill: float = (mt * Vector3(0.0, float(rm["sill_y"]), float(rm["rear_z"]))).y
	var hw: float = minf(0.16, fb.size.x * 0.35)
	var y0: float = fb.get_center().y
	var du: float = _ray(tms, Vector3(0.0, y0, ft.origin.z - BRACKET_T * 0.5), Vector3.UP, 0.7)
	if du > 0.0:                                    # (o fundo de verdade em cima da chapa: tanque redondo sobe na ponta)
		sill = y0 + du
	var b := AABB(Vector3(-hw, y0, ft.origin.z - BRACKET_T), Vector3(2.0 * hw, sill + 0.003 - y0, BRACKET_T))
	var inv: Transform3D = ft.affine_inverse()
	var k: float = ft.basis.x.length()
	var mi := MeshInstance3D.new()
	mi.name = BRACKET
	var bm := BoxMesh.new()
	bm.size = b.size / k
	bm.material = _trim_of_part(part)
	mi.mesh = bm
	mi.position = inv * b.get_center()
	part.add_child(mi)


## Caixa da placa dos para-choques: com placa comprada fica branca (fundo da placa); sem, na cor de acabamento da peca.
static func tint_holders(truck: Node3D, model: Node3D) -> void:
	var has: Array[bool] = [part_node(model, "plate_front") != null, part_node(model, "plate_rear") != null]
	var hs: Array = [TruckPlateSpots.front_holder(truck, model), TruckPlateSpots.rear_holder(truck, model)]
	for i in 2:
		var mi: MeshInstance3D = (hs[i] as Dictionary).get("mesh", null) as MeshInstance3D
		if mi == null:
			continue
		var over: Material = null if has[i] else _trim_of(mi)
		for s in mi.mesh.get_surface_count():
			mi.set_surface_override_material(s, over)


static func _trim_of_part(part: Node3D) -> Material:
	for n in part.find_children("*", "MeshInstance3D", true, false):
		if n.get_parent() == part and String(n.name) == BRACKET:
			continue
		var m: MeshInstance3D = n as MeshInstance3D
		for s in m.mesh.get_surface_count():
			var mat: Material = m.get_active_material(s)
			if mat != null and mat.resource_name == "deco_trim":
				return mat
	return _trim_of(null)


## Material de acabamento (deco_trim ou plastic_black) da propria peca do para-choque; reserva = preto fosco.
static func _trim_of(mi: MeshInstance3D) -> Material:
	var root: Node = mi.get_parent() if mi != null else null
	while root != null and not String(root.name).begins_with("acc_"):
		root = root.get_parent()
	if root != null:
		for n in root.find_children("*", "MeshInstance3D", true, false):
			var m: MeshInstance3D = n as MeshInstance3D
			for s in m.mesh.get_surface_count():
				var mat: Material = m.get_active_material(s)
				if mat != null and (mat.resource_name == "deco_trim" or mat.resource_name == "plastic_black"):
					return mat
	var d := StandardMaterial3D.new()
	d.albedo_color = Color(0.05, 0.05, 0.06)
	d.roughness = 0.6
	return d


static func _id_of(part: Node) -> String:
	var n: String = String(part.name).trim_prefix("acc_")
	return n.substr(0, n.rfind("_")) if n.rfind("_") > 0 else n


## Conferencia (PartFit.check_part / testes): moldura montada no lugar da placa sem flutuar (raios das costas da moldura
## para dentro encontram a lataria/para-choque a no maximo FLOAT_MAX) e acima do chao. `node` ja montado e posto.
static func problems(model: Node3D, node: Node3D, e: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var b: AABB = PartFit.aabb_in(node, model)
	if b.position.y < 0.14:
		out.append("placa baixa demais (%.2f m do chao)" % b.position.y)
	var t: Transform3D = PlateSpot.rel_transform(node, model)
	var tms: Array = PlateSpot.triangle_meshes(model, b.position.y - 0.3, b.end.y + 0.3)
	var hits: int = _touching(tms, t)
	var br: MeshInstance3D = node.get_node_or_null(BRACKET) as MeshInstance3D
	if hits < MIN_TOUCH and br != null:                     # pendurada: a chapa de suporte encosta no fundo da carga
		var bb: AABB = PlateSpot.rel_transform(br, model) * br.mesh.get_aabb()
		var up: int = 0
		for x in [bb.position.x + 0.02, bb.get_center().x, bb.end.x - 0.02]:
			var du: float = _ray(tms, Vector3(x, bb.end.y - 0.01, bb.get_center().z), Vector3.UP, 0.1)
			if du >= 0.0 and du <= 0.02:
				up += 1
		if up >= 2:
			hits = 5
	if hits < MIN_TOUCH:
		out.append("placa solta (so %d de 5 pontos das costas encostam)" % hits)
	return out


## Quantos de 5 pontos das costas da moldura (cantos e meio) encostam em algo do caminhao (a menos de FLOAT_MAX).
static func _touching(tms: Array, t: Transform3D) -> int:
	var inward: Vector3 = -t.basis.z.normalized()
	var hits: int = 0
	for p in [Vector2(-0.15, -0.06), Vector2(0.15, -0.06), Vector2(0.0, 0.0), Vector2(-0.15, 0.06), Vector2(0.15, 0.06)]:
		var d: float = _ray(tms, t * Vector3(p.x, p.y, 0.002), inward, 0.25)
		if d >= 0.0 and d <= FLOAT_MAX:
			hits += 1
	return hits


static func _ray(tms: Array, from: Vector3, dir: Vector3, reach: float) -> float:
	var best: float = -1.0
	for e in tms:
		var xf: Transform3D = e[1]
		var inv: Transform3D = xf.affine_inverse()
		var r: Dictionary = (e[0] as TriangleMesh).intersect_ray(inv * from, (inv.basis * dir).normalized())
		if r.is_empty():
			continue
		var d: float = from.distance_to(xf * (r["position"] as Vector3))
		if d <= reach and (best < 0.0 or d < best):
			best = d
	return best
