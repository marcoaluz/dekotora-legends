class_name PaintSplit
extends RefCounted
## T-273 (P17 do Marco): pintura em duas cores, uma para a CABINE e outra para a CARGA.
## As malhas de pintura (`paint_white*`) de alguns caminhoes juntam cabine e carga (o kit da T-240 junta malhas de mesmo
## material). Aqui cada malha e marcada como "cab" ou "body" pelo centro de cada triangulo em relacao a uma linha de corte
## (`cut_z`, entre a traseira do teto da cabine e a frente da carga, medidas dos encaixes); malha que tem triangulos dos
## dois lados vira uma copia com cada superficie dividida em duas (cabine, carga). So roda quando as duas cores diferem
## (bots e rivais de cor unica nao pagam nada). Resultado em cache por malha + corte (as malhas do .glb sao compartilhadas).

const META := "paint_parts"        # PackedStringArray: parte ("cab" | "body") de cada superficie da malha
const CAB := "cab"
const BODY := "body"
const FALLBACK_CUT: float = -8.4   # sem medidas (nao deveria acontecer): o corte do bau medio

static var _cache: Dictionary = {}  # "id_malha|corte|xf" -> [ArrayMesh, PackedStringArray]


## Linha de corte (z do caminhao, frente negativa): 3 cm a frente da carga medida (a traseira da cabine pode passar da
## traseira do teto, ex. cabine curta: o meio do vao cortava a parede de tras da cabine).
const CUT_AHEAD: float = 0.03


static func cut_z(sockets: Dictionary) -> float:
	var meas: Dictionary = sockets.get("measure", {}) as Dictionary
	var box: Dictionary = meas.get("box", {}) as Dictionary
	if not box.has("front_z"):
		return FALLBACK_CUT
	return float(box["front_z"]) - CUT_AHEAD


## Quantos triangulos da malha ficam na cabine (x) e na carga (y) com a transformacao `xf` (malha -> caminhao).
static func count(mesh: Mesh, xf: Transform3D, cut: float) -> Vector2i:
	var out := Vector2i.ZERO
	for si in mesh.get_surface_count():
		var parts: Array[PackedInt32Array] = _sides(mesh, si, xf, cut)
		out.x += parts[0].size() / 3
		out.y += parts[1].size() / 3
	return out


## Marca (e divide, se preciso) todas as malhas de pintura abaixo de `model`. Idempotente.
static func apply(model: Node3D, sockets: Dictionary) -> void:
	var cut: float = cut_z(sockets)
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		if m.mesh == null or not String(m.name).contains("paint_white") or m.has_meta(META):
			continue
		var xf: Transform3D = PartFit.rel_xform(m, model)
		var key: String = "%d|%.3f|%s" % [m.mesh.get_instance_id(), cut, str(xf)]
		if not _cache.has(key):
			_cache[key] = _split(m.mesh, xf, cut)
		var res: Array = _cache[key]
		if res[0] != null:                               # malha nova: o material ativo de cada pedaco vem da superficie de origem
			var act: Array[Material] = []
			for si in m.mesh.get_surface_count():
				act.append(m.get_active_material(si))
			var keep: Material = m.material_override
			m.material_override = null
			m.mesh = res[0] as Mesh
			var src: PackedInt32Array = res[2]
			for k in m.mesh.get_surface_count():
				m.set_surface_override_material(k, act[src[k]] if keep == null else keep)
		m.set_meta(META, res[1])


## Parte de cada superficie da malha (sem marca = tudo carga, como antes).
static func parts_of(m: MeshInstance3D) -> PackedStringArray:
	if m.has_meta(META):
		return m.get_meta(META) as PackedStringArray
	var out := PackedStringArray()
	for si in m.mesh.get_surface_count():
		out.append(BODY)
	return out


static func _split(src: Mesh, xf: Transform3D, cut: float) -> Array:
	var sides: Array = []
	var mixed: bool = false
	for si in src.get_surface_count():
		var p: Array[PackedInt32Array] = _sides(src, si, xf, cut)
		sides.append(p)
		if not p[0].is_empty() and not p[1].is_empty():
			mixed = true
	var tags := PackedStringArray()
	if not mixed:                                    # cada superficie ja e de uma parte so: nao precisa copiar a malha
		for si in src.get_surface_count():
			var p2: Array[PackedInt32Array] = sides[si]
			tags.append(CAB if p2[1].is_empty() and not p2[0].is_empty() else BODY)
		return [null, tags, PackedInt32Array()]
	var am := ArrayMesh.new()
	var origin := PackedInt32Array()                 # superficie de origem de cada superficie nova
	for si in src.get_surface_count():
		var p3: Array[PackedInt32Array] = sides[si]
		var arr: Array = src.surface_get_arrays(si)
		var empty: bool = p3[0].is_empty() and p3[1].is_empty()
		for k in 2:
			if p3[k].is_empty() and not (empty and k == 1):
				continue
			var a2: Array = arr.duplicate()
			a2[Mesh.ARRAY_INDEX] = p3[k] if not p3[k].is_empty() else PackedInt32Array([0, 0, 0])
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a2)
			am.surface_set_material(am.get_surface_count() - 1, src.surface_get_material(si))
			tags.append(CAB if k == 0 else BODY)
			origin.append(si)
	return [am, tags, origin]


## Indices dos triangulos da superficie `si` que ficam na cabine ([0]) e na carga ([1]).
static func _sides(mesh: Mesh, si: int, xf: Transform3D, cut: float) -> Array[PackedInt32Array]:
	var arr: Array = mesh.surface_get_arrays(si)
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	if idx.is_empty():
		for k in verts.size():
			idx.append(k)
	var cab := PackedInt32Array()
	var body := PackedInt32Array()
	for k in range(0, idx.size() - 2, 3):
		var c: Vector3 = xf * ((verts[idx[k]] + verts[idx[k + 1]] + verts[idx[k + 2]]) / 3.0)
		if c.z < cut:
			cab.append_array([idx[k], idx[k + 1], idx[k + 2]])
		else:
			body.append_array([idx[k], idx[k + 1], idx[k + 2]])
	return [cab, body]
