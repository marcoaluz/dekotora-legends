class_name TarpSkin
extends RefCounted
## T-398 (pedido do Marco: "customizar a lona e parecer uma lona ainda"): nas cargas LONADAS a pintura vai NA LONA.
##   Lona verde e graneleira: Mural = os dois lados da lona (arte de cada lado), Pintura da traseira = traseira da lona,
##   Pintura do teto = teto da lona. Cacamba tapada: Pintura do teto = em cima da lona preta (com a peca "Lona da cacamba").
## Mesmas pecas, precos e fichas das pinturas do bau (COMPRAR E INSTALAR / REMOVER); a lona sem pintura continua a de fabrica.
## A estampa e uma "pele" 6 mm por fora da lona de fabrica, medida por raios (TarpMeasure): segue arcos, quinas e as dobras
## da graneleira; cordas, arcos, cintas e ferragens continuam POR CIMA. Cara de tecido: rugosidade de lona (fosca, com um
## brilho de borda leve), relevo fino de rugas e trama (textura de detalhe que repete, tarp_t398/), cristas onde os arcos
## levantam a lona (Lona verde), barra dobrada com costura e ilhoses embaixo, costura nas quinas. A noite acende como os
## murais (MuralGlow, a mesma emissao da arte). Uma malha por face e arte, compartilhada entre caminhoes iguais.

const SLOT_FACES: Dictionary = {"mural": ["R", "L"], "rear_paint": ["rear"], "roof_paint": ["top"]}
## Lados do mural (PaintFit/AccessoryCatalog usam "R"/"L") -> face da lona.
const SIDE_FACE: Dictionary = {"R": "R", "L": "L"}
const OFFSET: float = 0.006            # m para fora da lona de fabrica
const OFFSET_COVER: float = 0.003      # cacamba: as cintas ficam 6 mm acima da lona
const RIDGE: float = 0.010             # m: crista em cima de cada arco (Lona verde)
const RIDGE_HALF: float = 0.42         # m: largura da crista para cada lado do arco
const VALLEY_TONE: float = 0.06        # meio do vao entre arcos um pouco mais escuro
const DETAIL_TILE: float = 0.8         # m: um ladrilho da textura de tecido
const ROUGHNESS: float = 0.86
const RIM: float = 0.16                # brilho de borda (tecido)
const STRETCH_MAX: float = 1.2         # esticar a arte no maximo isso; o resto da diferenca de proporcao e cortado
const KEEP_MIN: float = 0.45           # cortar no maximo ate sobrar isso da arte (depois estica de novo)
const GROMMET_STEP: float = 0.45       # m entre ilhoses na barra
const GROMMET_R: float = 0.016
const DETAIL_TEX := "res://assets/vehicles/dekotora/tarp_t398/fabric_detail.png"
const DETAIL_NRM := "res://assets/vehicles/dekotora/tarp_t398/fabric_detail_nrm.png"

static var _mats: Dictionary = {}      # arte -> material de lona
static var _meshes: Dictionary = {}    # modelo|face|arte -> ArrayMesh
static var _grommet_mat: StandardMaterial3D = null


## Esta carga estampa a pintura deste lugar na lona? (Lona verde/graneleira: mural, traseira, teto; cacamba: teto)
static func takes(body: String, slot: String) -> bool:
	var faces: Array = TarpMeasure.faces_of(body)
	for f in SLOT_FACES.get(slot, []):
		if f in faces:
			return true
	return false


## Pecas de pintura desta carga que vao na lona e precisam de outra peca instalada (cacamba: a lona da cacamba).
static func needs_cover(body: String, slot: String) -> bool:
	return body == "dump" and slot == "roof_paint"


## A pintura `entry` (catalogo) deste caminhao vai na lona?
static func wants(entry: Dictionary, slot: String, body: String) -> bool:
	return PaintFit.handles(entry) and takes(body, slot)


## Monta a lona estampada de uma pintura (lado "R"/"L" do mural; traseira/teto = "R"). Filho do modelo. null se o modelo
## nao tem essa face (ou a cacamba esta aberta).
static func attach(model: Node3D, d: PartDef, entry: Dictionary, side: String, body: String, stem: String, box: Dictionary) -> Node3D:
	var faces: Array = SLOT_FACES.get(String(d.slot), [])
	if faces.is_empty():
		return null
	var face: String = String(SIDE_FACE.get(side, faces[0])) if String(d.slot) == "mural" else String(faces[0])
	var data: Dictionary = TarpMeasure.measure(model, body, stem + "|" + body, box)
	var fd: Dictionary = data.get(face, {})
	if fd.is_empty():
		return null
	var ext: Rect2 = _extent(fd)
	var aspect: float = ext.size.x / maxf(ext.size.y, 0.001)
	var art: Dictionary = PaintFit.art_for(entry, side, aspect)
	if art.is_empty() or not ResourceLoader.exists(String(art.get("tex", ""))):
		return null
	var win: Rect2 = window(art, aspect)
	var cover: bool = TarpMeasure.BODIES.get(body, {}).has("cover")
	var key: String = "%s|%s|%s|%s|%s" % [stem, body, face, String(art["tex"]), str(art.get("crop", []))]
	var mesh: ArrayMesh = null if cover else _meshes.get(key) as ArrayMesh
	if mesh == null:
		mesh = build_mesh(fd, art, win, ext, OFFSET_COVER if cover else OFFSET)
		if not cover:
			_meshes[key] = mesh
	var mat: StandardMaterial3D = material(String(art["tex"]), String(art.get("emit", "")))
	var mi := MeshInstance3D.new()
	mi.name = "tarp_art"
	mi.mesh = mesh
	mi.material_override = null
	mesh.surface_set_material(0, mat)
	if mesh.get_surface_count() > 1:
		mesh.surface_set_material(1, _grommet_material())
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var node := Node3D.new()
	node.name = "acc_%s_%s" % [String(d.id), side]
	node.add_child(mi)
	node.set_meta("paint", true)                     # (estampa: nao amassa nem cai)
	node.set_meta("paint_mat", mat)
	node.set_meta("tarp_face", face)
	node.set_meta("paint_window", win)
	model.add_child(node)
	return node


## Janela da arte (UV) para uma face de proporcao `aspect`: estica ate STRETCH_MAX, depois corta (ate KEEP_MIN, centrado no
## `focus` da arte), e so entao estica o resto. A lona e mais comprida que o bau (5:1 a 7:1 nos lados): cortar demais
## perderia o desenho, esticar demais deforma o tigre.
static func window(art: Dictionary, aspect: float) -> Rect2:
	var a: float = maxf(float(art.get("aspect", 1.0)), 0.01)
	var f: Array = art.get("focus", [0.5, 0.5])
	var keep: float = maxf(float(art.get("keep", KEEP_MIN)), KEEP_MIN) if art.has("keep") else KEEP_MIN
	var ratio: float = aspect / a
	if ratio >= 1.0:
		var win_aspect: float = aspect / minf(ratio, STRETCH_MAX)
		var hf: float = clampf(a / win_aspect, keep, 1.0)
		return Rect2(0.0, clampf(float(f[1]) - hf * 0.5, 0.0, 1.0 - hf), 1.0, hf)
	var win_aspect2: float = aspect * minf(1.0 / ratio, STRETCH_MAX)
	var wf: float = clampf(win_aspect2 / a, keep, 1.0)
	return Rect2(clampf(float(f[0]) - wf * 0.5, 0.0, 1.0 - wf), 0.0, wf, 1.0)


## Retangulo (em m, coordenadas a/b da face) que a arte cobre: das bordas medidas.
static func _extent(fd: Dictionary) -> Rect2:
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	var fcs: PackedVector2Array = fd["fc"]
	var ok: PackedByteArray = fd["ok"]
	for i in fcs.size():
		if ok[i] == 1:
			lo = Vector2(minf(lo.x, fcs[i].x), minf(lo.y, fcs[i].y))
			hi = Vector2(maxf(hi.x, fcs[i].x), maxf(hi.y, fcs[i].y))
	return Rect2(lo, hi - lo)


## Malha da estampa de uma face (superficie 0 = lona; 1 = ilhoses da barra, se houver barra).
static func build_mesh(fd: Dictionary, art: Dictionary, win: Rect2, ext: Rect2, offset: float) -> ArrayMesh:
	var face: String = String(fd["face"])
	var fc: Dictionary = TarpMeasure.FACES[face]
	var nface: Vector3 = fc["n"]
	var ax: Vector3 = fc["a"]
	var bx: Vector3 = fc["b"]
	var nc: int = int(fd["cols"])
	var nr: int = int(fd["rows"])
	var src_p: PackedVector3Array = fd["pos"]
	var src_n: PackedVector3Array = fd["nrm"]
	var fcs: PackedVector2Array = fd["fc"]
	var tone: PackedFloat32Array = fd["tone"]
	var ok: PackedByteArray = fd["ok"]
	var ridges: PackedFloat32Array = fd.get("ridges", PackedFloat32Array())
	var pos := PackedVector3Array()
	var cols := PackedColorArray()
	pos.resize(src_p.size())
	cols.resize(src_p.size())
	for i in src_p.size():
		var lift: float = offset
		var shade: float = tone[i]
		if not ridges.is_empty():
			var k: float = _ridge(src_p[i].z, ridges)
			lift += RIDGE * k
			shade *= 1.0 - VALLEY_TONE * (1.0 - k)
		pos[i] = src_p[i] + src_n[i] * lift
		cols[i] = Color(shade, shade, shade)
	# normais suaves pela propria grade (as cristas e dobras pegam luz)
	var nrm := PackedVector3Array()
	var tan := PackedFloat32Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	nrm.resize(pos.size())
	for ci in nc:
		for ri in nr:
			var i: int = ci * nr + ri
			var dc: Vector3 = pos[_idx(ci + 1, ri, nc, nr)] - pos[_idx(ci - 1, ri, nc, nr)]
			var dr: Vector3 = pos[_idx(ci, ri + 1, nc, nr)] - pos[_idx(ci, ri - 1, nc, nr)]
			var n: Vector3 = dc.cross(dr)
			if n.length() < 1e-6 or ok[i] == 0:
				n = src_n[i]
			n = n.normalized()
			if n.dot(nface) < 0.0:
				n = -n
			nrm[i] = n
			var t: Vector3 = (ax - n * ax.dot(n)).normalized()
			tan.append_array([t.x, t.y, t.z, 1.0])
			var s: float = (fcs[i].x - ext.position.x) / maxf(ext.size.x, 0.001)
			var v: float = (fcs[i].y - ext.position.y) / maxf(ext.size.y, 0.001)
			uv.append(PaintFit.tex_uv(art, Vector2(win.position.x + win.size.x * s, win.position.y + win.size.y * (1.0 - v))))
			uv2.append(Vector2(fcs[i].x, -fcs[i].y) / DETAIL_TILE)
	var idx := PackedInt32Array()
	var col_ax: Vector3 = fc[String(fc["col"])]
	var row_ax: Vector3 = bx if String(fc["col"]) == "a" else ax
	var front: bool = col_ax.cross(row_ax).dot(nface) > 0.0
	for ci in nc - 1:
		for ri in nr - 1:
			var d: int = ci * nr + ri                 # (c0, r0)
			var cc: int = d + nr                      # (c1, r0)
			var a: int = d + 1                        # (c0, r1)
			var b: int = cc + 1                       # (c1, r1)
			if ok[d] == 0 or ok[cc] == 0 or ok[a] == 0 or ok[b] == 0:
				continue
			idx.append_array([a, b, cc, a, cc, d] if front else [a, cc, b, a, d, cc])
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pos
	arr[Mesh.ARRAY_NORMAL] = nrm
	arr[Mesh.ARRAY_TANGENT] = tan
	arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_TEX_UV2] = uv2
	arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	if face != "top":
		var g: Array = _grommets(fd, pos, nrm, nc, nr)
		if not g.is_empty():
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, g)
	return mesh


static func _idx(ci: int, ri: int, nc: int, nr: int) -> int:
	return clampi(ci, 0, nc - 1) * nr + clampi(ri, 0, nr - 1)


## 1 em cima do arco, 0 no meio do vao (curva suave).
static func _ridge(z: float, ridges: PackedFloat32Array) -> float:
	var d: float = INF
	for r in ridges:
		d = minf(d, absf(z - r))
	var t: float = clampf(1.0 - d / RIDGE_HALF, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


## Ilhoses na barra de baixo: anel cromado com o furo escuro, a cada GROMMET_STEP (linha do meio da barra).
static func _grommets(fd: Dictionary, pos: PackedVector3Array, nrm: PackedVector3Array, nc: int, nr: int) -> Array:
	var ok: PackedByteArray = fd["ok"]
	var fcs: PackedVector2Array = fd["fc"]
	var face: String = String(fd["face"])
	var fc: Dictionary = TarpMeasure.FACES[face]
	var row: int = 2                                  # linha da barra (HEM[2] = 5,8 cm da borda)
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var colors := PackedColorArray()
	var span: Vector2 = fd["col_span"]
	var n_g: int = maxi(1, int(floor((span.y - span.x - 0.2) / GROMMET_STEP)))
	for k in n_g + 1:
		var t: float = (float(k) + 0.5) / float(n_g + 1)
		var ci: int = clampi(int(round(t * (nc - 1))), 0, nc - 1)
		var i0: int = ci * nr + 1
		var i1: int = ci * nr + row
		if ok[i0] == 0 or ok[i1] == 0:
			continue
		var c: Vector3 = (pos[i0] + pos[i1]) * 0.5
		var n: Vector3 = nrm[i1]
		var u: Vector3 = (fc["a"] as Vector3)
		u = (u - n * u.dot(n)).normalized()
		var v: Vector3 = n.cross(u)
		c += n * 0.002
		var seg: int = 8
		for s in seg:
			var a0: float = TAU * s / seg
			var a1: float = TAU * (s + 1) / seg
			var o0: Vector3 = c + (u * cos(a0) + v * sin(a0)) * GROMMET_R
			var o1: Vector3 = c + (u * cos(a1) + v * sin(a1)) * GROMMET_R
			var i_0: Vector3 = c + (u * cos(a0) + v * sin(a0)) * GROMMET_R * 0.5
			var i_1: Vector3 = c + (u * cos(a1) + v * sin(a1)) * GROMMET_R * 0.5
			for p in [o0, i_0, i_1, o0, i_1, o1]:        # anel (frente para fora: horario visto de fora)
				verts.append(p)
				norms.append(n)
				colors.append(Color(0.86, 0.87, 0.9))
			for p in [c, i_1, i_0]:                     # furo escuro
				verts.append(p - n * 0.0005)
				norms.append(n)
				colors.append(Color(0.08, 0.08, 0.09))
	if verts.is_empty():
		return []
	# (ordem dos vertices: confere o lado da frente pela normal)
	var a: Vector3 = verts[1] - verts[0]
	var b: Vector3 = verts[2] - verts[0]
	if a.cross(b).dot(norms[0]) > 0.0:                # Godot: frente = sentido horario visto de fora
		for i in range(0, verts.size(), 3):
			var tmp: Vector3 = verts[i + 1]
			verts[i + 1] = verts[i + 2]
			verts[i + 2] = tmp
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_COLOR] = colors
	return arr


## Material de lona de uma arte (um por arte, compartilhado): a arte x tom da grade (barra, costura, vaos), fosca com
## brilho de borda, detalhe de tecido (UV2) e a emissao pronta para a noite (MuralGlow, igual aos murais).
static func material(tex_path: String, emit_path: String) -> StandardMaterial3D:
	if _mats.has(tex_path):
		return _mats[tex_path]
	var tex: Texture2D = load(tex_path) as Texture2D
	var emit: Texture2D = load(emit_path) as Texture2D if emit_path != "" and ResourceLoader.exists(emit_path) else null
	var m := StandardMaterial3D.new()
	m.resource_name = "tarp_art"
	m.albedo_texture = tex
	m.vertex_color_use_as_albedo = true
	m.roughness = ROUGHNESS
	m.metallic = 0.0
	m.metallic_specular = 0.22
	m.rim_enabled = true
	m.rim = RIM
	m.rim_tint = 0.65
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if ResourceLoader.exists(DETAIL_TEX) and ResourceLoader.exists(DETAIL_NRM):
		m.detail_enabled = true
		m.detail_uv_layer = BaseMaterial3D.DETAIL_UV_2
		m.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MUL
		m.detail_albedo = load(DETAIL_TEX) as Texture2D
		m.detail_normal = load(DETAIL_NRM) as Texture2D
		m.normal_enabled = true                      # (o detalhe de normais so vale com o mapa de normais ligado)
		m.normal_scale = 0.3
	MuralGlow.setup(m, tex, emit)
	_mats[tex_path] = m
	return m


static func _grommet_material() -> StandardMaterial3D:
	if _grommet_mat == null:
		_grommet_mat = StandardMaterial3D.new()
		_grommet_mat.resource_name = "tarp_grommet"
		_grommet_mat.vertex_color_use_as_albedo = true
		_grommet_mat.metallic = 0.85
		_grommet_mat.roughness = 0.32
	return _grommet_mat
