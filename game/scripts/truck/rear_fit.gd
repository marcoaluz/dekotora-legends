class_name RearFit
extends RefCounted
## T-272 etapa 6 (docx imagem 10: "o para-choque traseiro, o padrao e os comprados, tem que estar junto do caminhao e nao
## flutuando"). Medidas no Blender (blender/scripts/lib/t272e6_measure.py -> encaixe `rear_bumper.rear`):
##  - peca da oficina (e o para-choque classico `rb_decorative`): topo encostado no fundo da carga e frente encostada no
##    que fica do caminhao (ponto do encaixe); o conjunto de fabrica (barra, lanternas, suportes) some (`hide_parts`) e a
##    longarina do chassi continua ate a frente da peca (`rails`; + chapa de pendurar quando a peca fica toda acima ou
##    abaixo da longarina). Lado com `touch` = algo do caminhao ja encosta na peca (ex.: escoras cromadas da cacamba);
##  - sem peca: o para-choque de fabrica fica; o que estava solto ganha suportes (`stock_braces`, caixas medidas);
##  - placa de fabrica (retangulo branco) some sempre (P8 do Marco: caminhao Dekotora sem placa), menos com
##    `factory_deco` (capturas "antes").
## Os suportes sao filhos do modelo (no NODE), na cor do chassi (material plastic_black do proprio modelo), fora da peca
## (o teste de encaixe da peca nao os conta). Peca quebrada que some (classica) = volta o de fabrica (sem buraco).

const NODE := "RB_MOUNT"
const RAIL_GAP: float = 0.015          # m: longarina a menos disto da peca nao precisa continuar
const HANG_T: float = 0.05             # m: espessura da chapa de pendurar
const FADE_END: float = 120.0          # m: suportes somem de longe (a peca fica)


## O encaixe e o para-choque traseiro?
static func handles(e: Dictionary) -> bool:
	return String(e.get("socket", "")) == "rear_bumper"


## Escala pela largura (como o "uniform" de sempre) e, se o catalogo pede (`align: top_front`, o classico
## `rb_decorative`), poe o topo-frente-meio da peca no ponto do encaixe.
static func apply(node: Node3D, data: Dictionary, e: Dictionary) -> void:
	var sc: float = TruckSockets.fit_scale(data, e)
	if String(e.get("align", "")) == "top_front":
		var b: AABB = PartFit.aabb_in(node, node)
		var rb: Dictionary = TruckSockets.socket(data, "rear_bumper")
		if rb.has("box") and b.size.x > 0.0 and b.size.z > 0.0:
			# (o classico tem pontas e e fundo: encolhe por igual ate caber na caixa do encaixe, na largura e no fundo)
			var box: AABB = TruckSockets.aabb_of(rb["box"])
			sc = minf(sc, minf(box.size.x / b.size.x, (box.end.z - float(rb["anchor"][2])) / b.size.z) * 0.995)
		node.scale = Vector3.ONE * sc
		node.position = -Vector3(b.get_center().x, b.end.y, b.position.z) * sc
		return
	node.scale = Vector3.ONE * sc


static func rear(data: Dictionary) -> Dictionary:
	return TruckSockets.socket(data, "rear_bumper").get("rear", {}) as Dictionary


## Caixas (espaco do modelo) e materiais a esconder quando ha peca: o conjunto do para-choque de fabrica (barra,
## lanternas, suportes). Acrescenta em `boxes`/`mats` (mesma ordem; junto com as do espelho, etc.).
static func add_hidden(data: Dictionary, has_part: bool, boxes: Array[AABB], mats: Array[String]) -> void:
	if not has_part:
		return
	for d in rear(data).get("hide_parts", []):
		boxes.append(TruckSockets.aabb_of(d["b"]))
		mats.append(String(d.get("m", "")).trim_prefix("truck_"))


## P8 do Marco: tira de vez (como o StockClean) o retangulo branco da placa de fabrica de todas as malhas do modelo
## (LODs tambem). A placa comprada (T-272 e6) traz o fundo dela. Chame uma vez, logo depois do StockClean.
static func strip_plate(model: Node3D, data: Dictionary) -> int:
	var boxes: Array[AABB] = []
	for d in rear(data).get("plate_parts", []):
		var b: AABB = TruckSockets.aabb_of(d["b"])
		boxes.append(b.grow(0.01))                  # (LOD: a placa simplificada pode passar uns mm)
	if boxes.is_empty():
		return 0
	var n: int = 0
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		if m.mesh == null or FrameFit._in_part(m, model) or not String(m.name).contains("paint_white"):
			continue
		var t: Transform3D = PartFit.rel_xform(m, model)
		var hit: Array[AABB] = []
		for b in boxes:
			if (t * m.mesh.get_aabb()).intersects(b):
				hit.append(b)
		if hit.is_empty():
			continue
		m.mesh = FrameFit._without(m.mesh, t, hit)
		n += 1
	return n


## Caixas dos suportes (espaco do modelo): da peca montada `part` (null = de fabrica).
static func brace_boxes(data: Dictionary, part_box: AABB, has_part: bool) -> Array[AABB]:
	var out: Array[AABB] = []
	var r: Dictionary = rear(data)
	if not has_part:
		for d in r.get("stock_braces", []):
			out.append(TruckSockets.aabb_of(d["b"]))
		return out
	var face: float = part_box.position.z
	var py0: float = part_box.position.y
	var py1: float = part_box.end.y
	for k in (r.get("rails", {}) as Dictionary):
		var rl: Dictionary = r["rails"][k]
		if bool(rl.get("touch", false)):
			continue
		var rz: float = float(rl["z"])
		if face - rz <= RAIL_GAP:
			continue
		var x0: float = float(rl["x0"])
		var x1: float = float(rl["x1"])
		var y0: float = float(rl["y0"])
		var y1: float = float(rl["y1"])
		out.append(_box(x0, y0, rz - 0.01, x1, y1, face + 0.005))
		if py0 > y1 - 0.04:                         # peca toda acima da longarina: chapa subindo ate ela
			out.append(_box(x0, y1 - 0.06, face - HANG_T, x1, py0 + minf(0.10, (py1 - py0) * 0.5), face + 0.005))
		elif py1 < y0 + 0.04:                       # toda abaixo: chapa de pendurar
			out.append(_box(x0, py1 - minf(0.10, (py1 - py0) * 0.5), face - HANG_T, x1, y0 + 0.06, face + 0.005))
	return out


static func _box(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float) -> AABB:
	return AABB(Vector3(minf(x0, x1), minf(y0, y1), minf(z0, z1)), Vector3(absf(x1 - x0), absf(y1 - y0), absf(z1 - z0)))


## Refaz os suportes (no NODE do modelo) para a peca montada no encaixe (ou o de fabrica).
static func update(model: Node3D, data: Dictionary) -> Node3D:
	var old: Node = model.find_child(NODE, true, false)
	if old != null:
		old.get_parent().remove_child(old)
		old.queue_free()
	if rear(data).is_empty():
		return null
	var part: Node3D = part_node(model)
	var pb: AABB = PartFit.aabb_in(part, model) if part != null else AABB()
	var boxes: Array[AABB] = brace_boxes(data, pb, part != null)
	if boxes.is_empty():
		return null
	var host: Node = model.get_child(0) if model.get_child_count() >= 1 and model.get_child(0) is Node3D else model
	var root := Node3D.new()
	root.name = NODE
	host.add_child(root)
	root.transform = PartFit.rel_xform(host as Node3D, model).affine_inverse() if host != model else Transform3D.IDENTITY
	var mat: Material = _chassis_mat(model)
	for i in boxes.size():
		var b: AABB = boxes[i]
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = b.size
		bm.material = mat
		mi.mesh = bm
		mi.name = "brace_%d" % i
		mi.position = b.get_center()
		mi.visibility_range_end = FADE_END
		root.add_child(mi)
	return root


## A peca montada e visivel no encaixe do para-choque traseiro (null = nenhuma).
static func part_node(model: Node3D) -> Node3D:
	var rb: Node = model.find_child("SOCKET_rear_bumper", true, false)
	if rb == null:
		return null
	for c in rb.get_children():
		if c is Node3D and not c.is_queued_for_deletion() and (c as Node3D).visible and String(c.name).begins_with("acc_"):
			return c as Node3D
	return null


static func _chassis_mat(model: Node3D) -> Material:
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		if m.mesh == null or FrameFit._in_part(m, model):
			continue
		for s in m.mesh.get_surface_count():
			var mat: Material = m.mesh.surface_get_material(s)
			if mat != null and mat.resource_name == "plastic_black":
				return mat
	var d := StandardMaterial3D.new()
	d.albedo_color = Color(0.05, 0.05, 0.055)
	d.roughness = 0.6
	return d
