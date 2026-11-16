class_name AccessoryCatalog
extends RefCounted
## Catalogo dos acessorios 3D (assets/vehicles/dekotora/catalog.json, gerado pelo Blender).
## Carrega os .glb, monta nos pontos MOUNT_* do caminhao e troca materiais por variantes.
## Nao tem logica de loja/economia: so a biblioteca de modelos (prompt do Marco, etapa 8).

const CATALOG_PATH := "res://assets/vehicles/dekotora/catalog.json"

var data: Dictionary = {}
var by_id: Dictionary = {}
static var _cache: AccessoryCatalog


static func get_instance() -> AccessoryCatalog:
	if _cache == null:
		_cache = AccessoryCatalog.new()
		_cache.reload()
	return _cache


func reload() -> void:
	data = {}
	by_id = {}
	if not FileAccess.file_exists(CATALOG_PATH):
		push_warning("AccessoryCatalog: catalogo nao encontrado: " + CATALOG_PATH)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CATALOG_PATH))
	if parsed is Dictionary:
		data = parsed
		for e in data.get("accessories", []):
			by_id[String(e["id"])] = e


func ids() -> Array:
	return by_id.keys()


func categories() -> Dictionary:
	return data.get("categories", {})


func in_category(category: String) -> Array:
	var out: Array = []
	for e in data.get("accessories", []):
		if String(e["category"]) == category:
			out.append(e)
	return out


func entry(id: String) -> Dictionary:
	return by_id.get(id, {})


func instantiate(id: String) -> Node3D:
	var e: Dictionary = entry(id)
	if e.is_empty() or String(e.get("model", "")) == "":     # T-232: pintura nao tem modelo (PaintFit)
		return null
	var ps: PackedScene = load(String(e["model"])) as PackedScene
	if ps == null:
		return null
	return ps.instantiate() as Node3D


## Monta o acessorio no ponto de encaixe do caminhao. `truck_model` = raiz do .glb do caminhao.
## `side` = "R" ou "L" (so para pecas espelhaveis; "L" usa MOUNT_*_L e escala X = -1).
func attach(truck_model: Node3D, id: String, side: String = "R") -> Node3D:
	var e: Dictionary = entry(id)
	if e.is_empty():
		return null
	var mirror: bool = bool(e.get("mirror_for_left", false))
	var mount_name: String = String(e["mount_point"])
	if mirror and side == "L":
		mount_name = String(e["mount_point_left"])
	var mount: Node = truck_model.find_child(mount_name, true, false)
	if mount == null and e.has("socket"):            # T-231: encaixe que este caminhao nao tem (ex.: foguete na graneleira)
		return null
	if mount == null:
		push_warning("AccessoryCatalog: ponto de montagem ausente: %s (peca %s)" % [mount_name, id])
		return null
	if PaintFit.handles(e):                           # T-232: pintura (mural/traseira/teto) = quadrado no retangulo medido
		var pn: Node3D = PaintFit.build(mount.get_meta("sockets", {}), e, side)
		if pn != null:
			pn.name = "acc_%s_%s" % [id, side]
			mount.add_child(pn)
		return pn
	var node: Node3D = instantiate(id)
	if node == null:
		return null
	node.name = "acc_%s_%s" % [id, side]
	mount.add_child(node)
	add_lod(node, e)                                  # T-416: peca da Meshy com LOD (antes do encaixe: ele ve as duas)
	if mirror and side == "L":
		node.scale = Vector3(-1, 1, 1)
	if mount.has_meta("sockets") and CargoSign.handles(e):     # T-339: placa no teto da carga (frente "F" ou tras "B")
		CargoSign.apply(node, mount.get_meta("sockets"), e, side)
	elif mount.has_meta("sockets") and UnderglowFit.handles(e):  # T-291: neon de chao entre as rodas (pela medida)
		UnderglowFit.apply(node, mount.get_meta("sockets"), e, side)
	elif mount.has_meta("sockets") and StepFit.handles(e):     # T-429: degraus embaixo da porta (pela medida)
		StepFit.apply(node, mount.get_meta("sockets"), e, side)
	elif mount.has_meta("sockets") and FenderFit.handles(e):   # T-272 4b: para-lamas por eixo (pela medida)
		FenderFit.apply(node, mount.get_meta("sockets"), e, side, truck_model)   # T-381: para antes da parede de fabrica
	elif mount.has_meta("sockets") and FrontFit.handles(e):  # T-272 e4a: extensao, farois auxiliares e frisos frontais
		FrontFit.apply(node, truck_model, mount.get_meta("sockets"), e)
	elif mount.has_meta("sockets") and Lot5Fit.handles(e):     # T-234: grade, escapamento e buzina
		Lot5Fit.apply(node, mount.get_meta("sockets"), e, side)
		if PartSnap.handles(e):                       # T-373: buzina no teto, escapamento na cabine (sem ficar no ar)
			PartSnap.snap_entry(node, truck_model, e)
	elif mount.has_meta("sockets") and FrameFit.handles(e):   # T-233: para-choque, retrovisor, escada, saia
		FrameFit.apply(node, mount.get_meta("sockets"), e, side)
		if PartSnap.handles(e):                       # T-373: encosta na lataria real (HAYATE: o ponto ficou a frente)
			PartSnap.snap_entry(node, truck_model, e)
	elif mount.has_meta("sockets") and StripFit.handles(e):   # T-231: foguete/contorno no tamanho do bau (modulos)
		StripFit.apply(node, mount.get_meta("sockets"), e, side)
	elif mount.has_meta("sockets") and RearFit.handles(e):    # T-272 e6: para-choque traseiro (encostado na carga)
		RearFit.apply(node, mount.get_meta("sockets"), e)
	elif PlateFit.handles(e):                         # T-272 e6: placa; o lugar vem depois (TruckNode._place_plates)
		pass
	elif mount.has_meta("sockets"):                   # T-211: encaixe por caminhao, escala pela largura (TruckSockets)
		node.scale = Vector3.ONE * TruckSockets.fit_scale(mount.get_meta("sockets"), e)
		SocketSeat.seat(node, mount as Node3D, mount.get_meta("sockets"), e)   # T-214: assenta no teto/testa real
	return node


## T-416: peca com LOD no catalogo ("model_lod" + "lod_m"; rodas da T-407 usam TruckWheels.attach_part): o modelo cheio
## ate `lod_m` metros, o LOD1 (filho "part_lod1", meta "part_lod": as medidas de encaixe o ignoram) dali ate
## LOD_RANGE_M; na qualidade Baixa so o LOD1. Encaixe, cores e luzes tratam os dois (sao filhos do mesmo no).
const LOD_RANGE_M: float = 90.0


static func add_lod(node: Node3D, e: Dictionary) -> void:
	var p: String = String(e.get("model_lod", ""))
	if p == "" or TruckWheels.is_wheel_part(e) or not ResourceLoader.exists(p):
		return
	var lod: Node3D = (load(p) as PackedScene).instantiate() as Node3D
	if lod == null:
		return
	lod.name = "part_lod1"
	node.add_child(lod)
	set_lod_ranges(node, e)


## Distancias do LOD: malhas fora do filho "part_lod1" = LOD0 (ate `lod_m`), as de dentro = LOD1 (meta "part_lod").
## T-419: chamado de novo depois de um encaixe que junta as malhas (FrameFit "bumper").
static func set_lod_ranges(node: Node3D, e: Dictionary) -> void:
	var lod: Node3D = node.get_node_or_null("part_lod1") as Node3D
	if lod == null:
		return
	var lod_m: float = float(e.get("lod_m", 15.0))
	var low_q: bool = TruckWheels._low_quality()
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		if lod.is_ancestor_of(m):
			m.set_meta("part_lod", true)
			m.visibility_range_begin = 0.0 if low_q else lod_m
			m.visibility_range_begin_margin = 0.0 if low_q else 1.0
			m.visibility_range_end = LOD_RANGE_M
		else:
			m.visibility_range_end = lod_m
			m.visibility_range_end_margin = 1.0
			m.visible = m.visible and not low_q


## Troca o material de todos os MeshInstance3D cujo material tem `from_name` por `to_name`
## (variantes de cor/acabamento sem duplicar geometria).
func swap_material(acc: Node3D, from_name: String, to_name: String) -> void:
	var mat: Material = AccessoryMaterials.make(to_name)
	for mi in acc.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		for s in m.mesh.get_surface_count():
			var cur: Material = m.get_active_material(s)
			if cur != null and cur.resource_name == from_name:
				m.set_surface_override_material(s, mat)


## Aplica as variantes de material de um PartDef ({"main": "...", "accent": "..."}) a um acessorio montado.
func apply_variant(acc: Node3D, id: String, variant: Dictionary) -> void:
	var e: Dictionary = entry(id)
	if e.is_empty() or variant.is_empty():
		return
	var avail: Dictionary = e.get("materials_available", {})
	var used: Array = e.get("materials_used", [])
	for slot in variant:
		var opts: Array = avail.get(slot, [])
		for u in used:
			if String(u) in opts and String(u) != String(variant[slot]):
				swap_material(acc, String(u), String(variant[slot]))
				break
