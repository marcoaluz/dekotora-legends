class_name FrontFit
extends RefCounted
## T-272 etapa 4a (frente; docx do Marco, imagens 4, 5 e 6): pecas que se ajustam ao que esta na frente do caminhao,
## feitas no jogo a partir da medida (uma malha por material, como a saia da T-265):
##  - fit "lip" (extensao do para-choque): perfil (catalogo `lip.profile`) extrudado ao longo do fundo da frente do
##    para-choque INSTALADO (o de fabrica ou a peca da oficina, BumperFace), costas no ponto mais a frente de cada coluna
##    (nao entra nem flutua), so onde o para-choque chega ao fundo; LEDs e enfeites (MOTIF_* do .glb) por cima;
##  - fit "aux" (farois auxiliares): o par de farois do .glb (MOTIF_lamp*) preso na frente do para-choque instalado por um
##    suporte, num lugar plano e sem luz da peca (FrontShape.aux_place), inclinado como a frente; T-281: sem lugar na
##    frente, pendurados embaixo do para-choque ou na frente com folga minima; com a extensao montada, ela conta como
##    frente; sem lugar nenhum = nao monta (a loja mostra "nao cabe", PartRules);
##  - fit "trim" (frisos frontais): frisos cromados/LED nas linhas de chapa medidas na frente da cabine (encaixe
##    `front_trim`, blender/scripts/lib/t272_measure.py), recortados em volta das luzes.
## O .glb traz uma amostra de cada material (MAT_<material>) e os enfeites; o no da peca fica no centro dela (a peca
## quebrada inclina em volta de si, DecoStyle.set_broken) e a malha some de longe (FADE_M).

const FITS: Array[String] = ["lip", "aux", "trim"]
const GAP: float = 0.003               # m: costas a isto da frente medida
const FADE_M: float = 120.0            # m: a malha some daqui em diante (peca pequena; o caminhao tem LOD proprio)
const FADE_TRIM_M: float = 90.0


static func handles(entry: Dictionary) -> bool:
	return String(entry.get("fit", "")) in FITS


## Encaixe que a peca usa (os 3 ficam na origem do modelo).
static func socket_of(entry: Dictionary) -> String:
	return String(entry.get("socket", ""))


## Monta a peca no no `node` (filho do SOCKET_*). `model` = raiz do caminhao. Devolve false se nao coube (o no fica vazio).
static func apply(node: Node3D, model: Node3D, data: Dictionary, entry: Dictionary) -> bool:
	var pid: String = String(entry.get("id", "front"))
	var src: Dictionary = _take(node)
	var mesh := FrontMesh.new()
	mesh.set_meta("contacts", [])                  # pontos da frente/chapa onde a peca encosta (espaco do modelo)
	var pivot := Vector3.ZERO
	var ok: bool = false
	match String(entry.get("fit", "")):
		"lip":
			ok = _lip(mesh, BumperFace.of_model(model, data), entry.get("lip", {}), src["motifs"])
		"aux":                                         # T-281: com a extensao montada, ela conta como parte da frente
			mesh.set_meta("contacts_up", [])
			mesh.set_meta("contacts_down", [])
			ok = _aux(mesh, BumperFace.of_model_with_lip(model, data), entry.get("aux", {}), src["motifs"], FrontShape.aux_cap(data),
					FrontShape.aux_x_cap(data))
			node.set_meta("aux_mode", String((mesh.get_meta("spot", {}) as Dictionary).get("mode", "")))
			node.set_meta("aux_spot", mesh.get_meta("spot", {}))
			node.set_meta("front_contacts_up", mesh.get_meta("contacts_up", []))
			node.set_meta("front_contacts_down", mesh.get_meta("contacts_down", []))
		"trim":
			ok = _trim(mesh, TruckSockets.socket(data, "front_trim"), entry.get("trim", {}))
	node.set_meta("front_ok", ok)
	if not ok:
		node.visible = false
		return false
	pivot = _center(mesh)
	_shift(mesh, -pivot)
	node.position = pivot - _socket_pos(node)
	var mats: Dictionary = src["mats"]
	for m in mesh.order:
		if not mats.has(m):
			var nm := StandardMaterial3D.new()
			nm.resource_name = m
			mats[m] = nm
	var fade: float = FADE_TRIM_M if String(entry.get("fit", "")) == "trim" else FADE_M
	for mi in mesh.commit(node, mats, pid):
		mi.visibility_range_end = fade
		mi.visibility_range_end_margin = 10.0
		mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	node.set_meta("front_tris", mesh.tris)
	node.set_meta("front_contacts", mesh.get_meta("contacts"))
	return true


## Tira as malhas do .glb (amostras de material e enfeites) e devolve {mats: nome -> Material, motifs: nome -> Mesh}.
static func _take(node: Node3D) -> Dictionary:
	var mats: Dictionary = {}
	var motifs: Dictionary = {}
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		if m.mesh == null:
			continue
		for k in m.mesh.get_surface_count():
			var mat: Material = m.mesh.surface_get_material(k)
			if mat != null and not mats.has(mat.resource_name):
				mats[mat.resource_name] = mat
		var nm: String = String(m.name)
		var at: int = nm.find("MOTIF_")
		if at >= 0:                                  # (o Blender pode por sufixo: MOTIF_lamp.001 -> MOTIF_lamp_001)
			var key: String = nm.substr(at + 6)
			var re := RegEx.create_from_string("_[0-9]+$")
			motifs[re.sub(key, "")] = m.mesh
	for c in node.get_children():
		node.remove_child(c)
		c.queue_free()
	return {"mats": mats, "motifs": motifs}


static func _socket_pos(node: Node3D) -> Vector3:
	var p: Node = node.get_parent()
	return (p as Node3D).position if p is Node3D else Vector3.ZERO


static func _center(mesh: FrontMesh) -> Vector3:
	var box := AABB()
	var first: bool = true
	for k in mesh.order:
		for v in (mesh.groups[k]["v"] as PackedVector3Array):
			if first:
				box = AABB(v, Vector3.ZERO)
				first = false
			else:
				box = box.expand(v)
	return box.get_center()


static func _shift(mesh: FrontMesh, d: Vector3) -> void:
	for k in mesh.order:
		var g: Dictionary = mesh.groups[k]
		var v: PackedVector3Array = g["v"]
		for i in v.size():
			v[i] += d
		g["v"] = v


## Copia um enfeite do .glb (malha com 1 material) com a transformacao `t`.
static func _motif(mesh: FrontMesh, motifs: Dictionary, name: String, t: Transform3D) -> void:
	var m: Mesh = motifs.get(name)
	if m == null:
		return
	for s in m.get_surface_count():
		var mat: Material = m.surface_get_material(s)
		var one := ArrayMesh.new()
		one.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m.surface_get_arrays(s))
		mesh.copy(mat.resource_name if mat != null else "chrome", one, t)


# ----------------------------------------------------------------------------- extensao do para-choque

static func _lip(mesh: FrontMesh, f: Dictionary, spec: Dictionary, motifs: Dictionary) -> bool:
	var prof: Array = spec.get("profile", [])
	if f.is_empty() or prof.size() < 3:
		return false
	var spans: Array = FrontShape.lip_spans(f, float(spec.get("up", 0.07)), float(spec.get("drop", 0.10)))
	if spans.is_empty():
		return false
	for s in spans:
		var i0: int = int(s["i0"])
		var y0: float = float(s["y_bot"])
		var y1: float = float(s["y_top"])
		var zs: Array = s["z"]
		var cols: Array = []                       # cada coluna: pontos do perfil em 3D
		for k in zs.size():
			var x: float = BumperFace.xi(f, i0 + k)
			var zb: float = float(zs[k]) - GAP
			if k % 3 == 1:
				(mesh.get_meta("contacts") as Array).append(Vector3(x, float((s["zy"] as Array)[k]), float(zs[k])))
			var pts: Array[Vector3] = []
			for p in prof:
				pts.append(Vector3(x, lerpf(y0, y1, float(p[0])), zb - float(p[1])))
			cols.append(pts)
		var n: int = prof.size()
		for k in cols.size() - 1:
			var a: Array = cols[k]
			var b: Array = cols[k + 1]
			for e in n:
				var e2: int = (e + 1) % n
				var mid: Vector3 = (a[e] + a[e2]) * 0.5
				var cen: Vector3 = _avg(a)
				var along: Vector3 = (b[e] - a[e])
				var edge: Vector3 = a[e2] - a[e]
				var nrm: Vector3 = along.cross(edge).normalized()
				if nrm.dot(mid - cen) < 0.0:
					nrm = -nrm
				mesh.quad_n(String(prof[e][2]), a[e], b[e], b[e2], a[e2], nrm)
		for end in [[cols[0], Vector3.LEFT], [cols[-1], Vector3.RIGHT]]:
			var pts2: Array = end[0]
			var c: Vector3 = _avg(pts2)
			for e in n:
				mesh.tri_n(String(prof[e][2]), c, pts2[e], pts2[(e + 1) % n], end[1])
		for l in spec.get("leds", []):
			_lip_leds(mesh, f, s, l, y0, y1)
		for mo in spec.get("motifs", []):
			_lip_motifs(mesh, f, s, mo, y0, y1, motifs)
	return mesh.tris > 0


static func _avg(pts: Array) -> Vector3:
	var c := Vector3.ZERO
	for p in pts:
		c += p
	return c / maxf(pts.size(), 1)


## z das costas da extensao no x (interpolado entre as colunas do pedaco).
static func _span_z(f: Dictionary, s: Dictionary, x: float) -> float:
	var zs: Array = s["z"]
	var i0: int = int(s["i0"])
	var fx: float = (x - BumperFace.xi(f, i0)) / BumperFace.DX
	var k: int = clampi(int(fx), 0, zs.size() - 2)
	return lerpf(float(zs[k]), float(zs[k + 1]), clampf(fx - k, 0.0, 1.0)) - GAP


static func _lip_leds(mesh: FrontMesh, f: Dictionary, s: Dictionary, l: Dictionary, y0: float, y1: float) -> void:
	var xa: float = BumperFace.xi(f, int(s["i0"])) + float(l.get("inset", 0.06))
	var xb: float = BumperFace.xi(f, int(s["i1"])) - float(l.get("inset", 0.06))
	var step: float = float(l.get("step", 0.08))
	var n: int = int((xb - xa) / step)
	if n < 1:
		return
	var y: float = lerpf(y0, y1, float(l.get("v", 0.5)))
	for k in n + 1:
		var x: float = lerpf(xa, xb, float(k) / n)
		var z: float = _span_z(f, s, x) - float(l.get("d", 0.1)) - 0.002
		mesh.led(String(l.get("mat", "deco_led")), Vector3(x, y, z), Vector3.FORWARD, float(l.get("size", 0.03)))


static func _lip_motifs(mesh: FrontMesh, f: Dictionary, s: Dictionary, mo: Dictionary, y0: float, y1: float, motifs: Dictionary) -> void:
	var xa: float = BumperFace.xi(f, int(s["i0"]))
	var xb: float = BumperFace.xi(f, int(s["i1"]))
	var y: float = lerpf(y0, y1, float(mo.get("v", 0.5)))
	for u in mo.get("u", []):
		var x: float = lerpf(xa, xb, (float(u) + 1.0) * 0.5)
		var z: float = _span_z(f, s, x) - float(mo.get("d", 0.1))
		_motif(mesh, motifs, String(mo.get("name", "")), Transform3D(Basis.IDENTITY, Vector3(x, y, z)))


# ----------------------------------------------------------------------------- farois auxiliares

static func _aux(mesh: FrontMesh, f: Dictionary, spec: Dictionary, motifs: Dictionary, y_cap: float = INF, x_cap: float = INF) -> bool:
	var r: float = float(spec.get("r", 0.09))
	var spot: Dictionary = FrontShape.aux_place(f, r, y_cap, x_cap)
	mesh.set_meta("spot", spot)
	if spot.is_empty():
		return false
	var k: float = float(spot["r"]) / r
	var br: float = float(spec.get("bracket", 0.04))
	var lamp: String = String(spec.get("motif", "lamp"))
	if String(spot.get("mode", "face")) == "under":
		return _aux_under(mesh, spot, spec, motifs, k)
	if String(spot.get("mode", "face")) == "top":
		return _aux_top(mesh, spot, spec, motifs, k)
	for q in 2:
		var sx: float = 1.0 if q == 0 else -1.0
		var yaw: float = float(spot["yaw"]) * sx
		var basis := Basis.from_euler(Vector3(float(spot["pitch"]), -yaw, 0.0)) * Basis.from_scale(Vector3.ONE * k)
		# costas do farol na frente do ponto mais saliente atras dele (nada entra); o suporte vai ate a frente no centro
		var front := Vector3(float(spot["x"]) * sx, float(spot["y"]), float(spot["z"]))
		var face := Vector3(front.x, front.y, float(spot["zc"][q]))
		var back: Vector3 = front + basis * Vector3(0, 0, -br)
		_motif(mesh, motifs, lamp, Transform3D(basis, back))
		(mesh.get_meta("contacts") as Array).append(face)
		_bracket(mesh, String(spec.get("bracket_mat", "deco_trim")), face, back, float(spec.get("bracket_w", 0.05)) * k)
	return mesh.tris > 0


## T-281: farois PENDURADOS embaixo do para-choque (sem lugar na frente): cada farol nivelado, costas UNDER_BACK atras da
## frente do fundo, e uma alca vertical do topo do farol ate o fundo do para-choque (4 mm dentro dele, sem vao).
static func _aux_under(mesh: FrontMesh, spot: Dictionary, spec: Dictionary, motifs: Dictionary, k: float) -> bool:
	var lamp: String = String(spec.get("motif", "lamp"))
	var rr: float = float(spot["r"])
	var w: float = float(spec.get("bracket_w", 0.05)) * k
	for q in 2:
		var sx: float = 1.0 if q == 0 else -1.0
		var yaw: float = float(spot["yaw"]) * sx
		var basis := Basis.from_euler(Vector3(0.0, -yaw, 0.0)) * Basis.from_scale(Vector3.ONE * k)
		var zf: float = float(spot["zc"][q])
		var x: float = float(spot["x"]) * sx
		var back := Vector3(x, float(spot["y"]), zf + FrontShape.UNDER_BACK)
		_motif(mesh, motifs, lamp, Transform3D(basis, back))
		var top := Vector3(x, float(spot["yb"][q]), zf + FrontShape.UNDER_STRAP_Z)
		var low := Vector3(x, float(spot["y"]) + rr * 0.55, top.z)
		(mesh.get_meta("contacts_up") as Array).append(top)
		_bracket(mesh, String(spec.get("bracket_mat", "deco_trim")), top, low, w)
	return mesh.tris > 0


## T-281: farois EM PE no topo do para-choque (os grandes de deque/paineis nas cabines baixas): nivelados, costas TOP_BACK
## atras da frente, pe vertical do fundo do farol ate o topo do para-choque (4 mm dentro).
static func _aux_top(mesh: FrontMesh, spot: Dictionary, spec: Dictionary, motifs: Dictionary, k: float) -> bool:
	var lamp: String = String(spec.get("motif", "lamp"))
	var rr: float = float(spot["r"])
	var w: float = float(spec.get("bracket_w", 0.05)) * k
	for q in 2:
		var sx: float = 1.0 if q == 0 else -1.0
		var yaw: float = float(spot["yaw"]) * sx
		var basis := Basis.from_euler(Vector3(0.0, -yaw, 0.0)) * Basis.from_scale(Vector3.ONE * k)
		var zf: float = float(spot["zc"][q])
		var x: float = float(spot["x"]) * sx
		_motif(mesh, motifs, lamp, Transform3D(basis, Vector3(x, float(spot["y"]), zf + FrontShape.TOP_BACK)))
		var foot := Vector3(x, float(spot["yt"][q]), zf + FrontShape.TOP_IN)
		var high := Vector3(x, float(spot["y"]) - rr * 0.55, foot.z)
		(mesh.get_meta("contacts_down") as Array).append(foot)
		_bracket(mesh, String(spec.get("bracket_mat", "deco_trim")), foot, high, w)
	return mesh.tris > 0


## Suporte (caixa) do farol: das costas do farol ate 4 mm dentro da frente do para-choque (encostado, sem vao).
static func _bracket(mesh: FrontMesh, mat: String, face: Vector3, back: Vector3, w: float) -> void:
	var d: Vector3 = face - back
	var len: float = d.length() + 0.004
	if len < 0.005:
		return
	var axis: Vector3 = d.normalized()
	var side: Vector3 = Vector3.UP if absf(axis.dot(Vector3.UP)) < 0.9 else Vector3.BACK   # (T-281: alca vertical)
	var u: Vector3 = side.cross(axis).normalized()
	var v: Vector3 = axis.cross(u).normalized()
	var h: float = w * 0.5
	var a: Vector3 = back
	var b: Vector3 = back + axis * len
	var cs: Array[Vector3] = [u * h + v * h, -u * h + v * h, -u * h - v * h, u * h - v * h]
	for e in 4:
		var p: Vector3 = cs[e]
		var q: Vector3 = cs[(e + 1) % 4]
		mesh.quad_n(mat, a + p, b + p, b + q, a + q, ((p + q) * 0.5).normalized())


# ----------------------------------------------------------------------------- frisos frontais

## Frisos nas linhas medidas: cada faixa (`strips`: altura h, salto d da chapa, deslocamento dy, material) segue o z da
## chapa ponto a ponto, com chanfro em cima e embaixo (o cromo pega o reflexo); LEDs (`leds`) na frente da faixa.
static func _trim(mesh: FrontMesh, s: Dictionary, spec: Dictionary) -> bool:
	var lines: Array = s.get("lines", [])
	if lines.is_empty():
		return false
	var want: Array = spec.get("lines", [0])
	for li in want:
		if int(li) >= lines.size():
			continue
		var line: Dictionary = lines[int(li)]
		for run in line["runs"]:
			for st in spec.get("strips", []):
				_strip(mesh, run, float(line["y"]) + float(st.get("dy", 0.0)), st)
			for l in spec.get("leds", []):
				_trim_leds(mesh, run, float(line["y"]) + float(l.get("dy", 0.0)), l)
	return mesh.tris > 0


static func _run_pts(run: Dictionary) -> Array:
	var zs: Array = run["z"]
	var x0: float = float(run["x"][0])
	var x1: float = float(run["x"][1])
	var out: Array = []
	for k in zs.size():
		out.append(Vector2(lerpf(x0, x1, float(k) / maxi(zs.size() - 1, 1)), float(zs[k])))
	return out


static func _strip(mesh: FrontMesh, run: Dictionary, yc: float, st: Dictionary) -> void:
	var h: float = float(st.get("h", 0.03))
	var d: float = float(st.get("d", 0.012))
	var bev: float = minf(float(st.get("bevel", 0.25)) * h, d * 0.8)
	var mat: String = String(st.get("mat", "chrome"))
	var pts: Array = _run_pts(run)
	# perfil (y, quanto sai da chapa): embaixo encostado, chanfro, frente, chanfro, em cima encostado
	var prof: Array = [Vector2(yc - h * 0.5, 0.0), Vector2(yc - h * 0.5, d - bev), Vector2(yc - h * 0.5 + bev, d),
		Vector2(yc + h * 0.5 - bev, d), Vector2(yc + h * 0.5, d - bev), Vector2(yc + h * 0.5, 0.0)]
	var cols: Array = []
	for k2 in range(1, pts.size() - 1, 4):
		(mesh.get_meta("contacts") as Array).append(Vector3(float(pts[k2].x), yc, float(pts[k2].y)))
	for p in pts:
		var c: Array[Vector3] = []
		for q in prof:
			c.append(Vector3(p.x, q.x, float(p.y) - q.y - 0.001))
		cols.append(c)
	for k in cols.size() - 1:
		var a: Array = cols[k]
		var b: Array = cols[k + 1]
		for e in prof.size() - 1:
			var nrm: Vector3 = _edge_normal(prof[e], prof[e + 1], yc)
			mesh.quad_n(mat, a[e], b[e], b[e + 1], a[e + 1], nrm)
	for end in [[cols[0], Vector3.LEFT], [cols[-1], Vector3.RIGHT]]:
		var c2: Array = end[0]
		var cen: Vector3 = _avg(c2)
		for e in prof.size() - 1:
			mesh.tri_n(mat, cen, c2[e], c2[e + 1], end[1])


## Normal de um lado do perfil do friso (y, salto): a frente aponta para -z; os lados para cima/baixo; chanfros no meio.
static func _edge_normal(a: Vector2, b: Vector2, yc: float) -> Vector3:
	var t: Vector2 = b - a
	var n := Vector2(-t.y, t.x).normalized()                  # perpendicular no plano (y, salto)
	var mid: Vector2 = (a + b) * 0.5
	if n.dot(mid - Vector2(yc, 0.0)) < 0.0:
		n = -n
	return Vector3(0.0, n.x, -n.y).normalized()


static func _trim_leds(mesh: FrontMesh, run: Dictionary, y: float, l: Dictionary) -> void:
	var pts: Array = _run_pts(run)
	var x0: float = float(run["x"][0]) + float(l.get("inset", 0.03))
	var x1: float = float(run["x"][1]) - float(l.get("inset", 0.03))
	var step: float = float(l.get("step", 0.07))
	var n: int = int((x1 - x0) / step)
	if n < 1:
		return
	for k in n + 1:
		var x: float = lerpf(x0, x1, float(k) / n)
		var z: float = _interp_z(pts, x) - float(l.get("d", 0.014)) - 0.002
		mesh.led(String(l.get("mat", "deco_led")), Vector3(x, y, z), Vector3.FORWARD, float(l.get("size", 0.022)))


static func _interp_z(pts: Array, x: float) -> float:
	for k in pts.size() - 1:
		var a: Vector2 = pts[k]
		var b: Vector2 = pts[k + 1]
		if x <= b.x or k == pts.size() - 2:
			return lerpf(a.y, b.y, clampf((x - a.x) / maxf(b.x - a.x, 1e-6), 0.0, 1.0))
	return float((pts[0] as Vector2).y)


## Pecas na ordem de montagem: a extensao e os farois auxiliares por ultimo (medem o para-choque ja montado).
static func ordered(defs: Array[PartDef], catalog: AccessoryCatalog) -> Array[PartDef]:
	var first: Array[PartDef] = []
	var lips: Array[PartDef] = []
	var auxes: Array[PartDef] = []
	for d in defs:
		var fit: String = String(catalog.entry(d.accessory_id).get("fit", ""))
		if fit == "lip":
			lips.append(d)
		elif fit == "aux":
			auxes.append(d)                             # (T-281: depois da extensao, que conta como frente)
		else:
			first.append(d)
	first.append_array(lips)
	first.append_array(auxes)
	return first



# ----------------------------------------------------------------------------- conferencia (testes e relatorio)

const TOUCH: float = 0.012             # m: folga maxima entre a peca e a frente onde ela encosta
const SINK: float = 0.006              # m: o quanto a frente pode estar NA FRENTE do ponto de contato (peca enterrada)
const UNDER_PROBE: float = 0.04        # m: (T-281) a alca do farol pendurado pode entrar no fundo ate isto (escondida dentro)
const ZONE_EXEMPT: Array[String] = ["front_plate"]   # (sem placa desde a etapa 2; a caixa da placa da peca conta como luz)


## Problemas da peca montada: (1) montou; (2) encosta (raio de 3 cm na frente de cada ponto de contato bate na frente
## medida entre -SINK e +TOUCH); (3) nenhum vertice em zona protegida (farol, lanterna, seta, roda...); (4) extensao acima
## de LIP_FLOOR. `surface` = malha do que esta atras (para-choque montado ou caminhao), no espaco do modelo.
static func problems(model: Node3D, data: Dictionary, entry: Dictionary, node: Node3D) -> Array[String]:
	var out: Array[String] = []
	var fit: String = String(entry.get("fit", ""))
	if not bool(node.get_meta("front_ok", false)):
		return ["nao montou (%s)" % ("sem lugar no para-choque" if fit == "aux" else "sem frente medida")]
	var part: Node3D = BumperFace.installed_part(model) if fit != "trim" else null
	var lip: Node3D = BumperFace.installed_lip(model) if fit == "aux" else null     # T-281: a extensao conta como frente
	var tm: TriangleMesh = null
	if part != null:
		tm = _part_mesh(part, model, [lip] if lip != null else [])
	elif lip != null:                                 # (para-choque de fabrica + extensao)
		tm = _truck_mesh(model, false, lip)
	else:
		tm = _truck_mesh(model, fit == "trim")
	var bad: int = 0
	for c in node.get_meta("front_contacts", []):
		var p: Vector3 = c
		var r: Dictionary = tm.intersect_ray(p - Vector3(0, 0, 0.03), Vector3.BACK)
		var d: float = (r["position"] as Vector3).z - p.z if not r.is_empty() else INF
		if d > TOUCH or d < -SINK:
			bad += 1
			if bad <= 3:
				out.append("%s: contato em (%.2f, %.2f, %.2f) a %.3f m da frente" % [fit, p.x, p.y, p.z, d])
	for c in node.get_meta("front_contacts_up", []):  # T-281: alca do farol pendurado chega ao fundo do para-choque
		var p: Vector3 = c
		var r: Dictionary = tm.intersect_ray(p - Vector3(0, UNDER_PROBE, 0), Vector3.UP)
		var d: float = (r["position"] as Vector3).y - p.y if not r.is_empty() else INF
		if d > TOUCH or d < -UNDER_PROBE + 0.002:
			bad += 1
			if bad <= 3:
				out.append("%s: alca em (%.2f, %.2f, %.2f) a %.3f m do fundo" % [fit, p.x, p.y, p.z, d])
	for c in node.get_meta("front_contacts_down", []):  # T-281: pe do farol em cima chega ao topo do para-choque
		var p: Vector3 = c
		var r: Dictionary = tm.intersect_ray(p + Vector3(0, UNDER_PROBE, 0), Vector3.DOWN)
		var d: float = p.y - (r["position"] as Vector3).y if not r.is_empty() else INF
		if d > TOUCH or d < -UNDER_PROBE + 0.002:
			bad += 1
			if bad <= 3:
				out.append("%s: pe em (%.2f, %.2f, %.2f) a %.3f m do topo" % [fit, p.x, p.y, p.z, d])
	var zones: Dictionary = data.get("protected", {})
	var hits: Dictionary = {}
	var low: float = INF
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		var t: Transform3D = PartFit.rel_xform(m, model)
		for v in m.mesh.get_faces():
			var w: Vector3 = t * v
			low = minf(low, w.y)
			for z in zones:
				if String(z) in ZONE_EXEMPT or (part != null and String(z).begins_with("blinker_front")):
					continue
				if fit == "trim" and String(z).begins_with("front_lamp"):
					continue                              # (zona engloba a sobrancelha de luzinhas; as luzes de verdade
					                                      #  ficam fora das linhas medidas por raios: t272_measure)
				var zv: Dictionary = zones[z]
				if PartFit.zone_has(zv, TruckSockets.aabb_of(zv["box"]), w):
					hits[z] = true
	for z in hits:
		out.append("%s: entra na zona protegida %s" % [fit, z])
	if fit == "lip" and low < FrontShape.LIP_FLOOR - 0.005:
		out.append("lip: desce a %.3f m do chao" % low)
	return out


static var _truck_cache: Dictionary = {}


## Malha do caminhao no espaco do modelo, sem rodas e pecas. `no_lamps`: sem as malhas de luz (as luzinhas da
## sobrancelha saem no jogo, StockClean; o friso encosta na chapa).
static func _truck_mesh(model: Node3D, no_lamps: bool, extra: Node3D = null) -> TriangleMesh:
	var key: String = "%d|%s|%d" % [model.get_instance_id(), no_lamps, extra.get_instance_id() if extra != null else 0]
	if _truck_cache.has(key):
		return _truck_cache[key]
	_truck_cache.clear()
	var faces := PackedVector3Array()
	if extra != null:                               # (T-281: extensao do para-choque junto)
		faces.append_array(_faces_of(extra, model))
	for c in model.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = c as MeshInstance3D
		if mi.mesh == null or PartFitSeat._skip_truck(mi, model) or mi.has_meta("lod"):
			continue
		if no_lamps and (String(mi.name).contains("lamp_") or String(mi.name).contains("glass_lens")):
			continue
		var t: Transform3D = PartFit.rel_xform(mi, model)
		for v in mi.mesh.get_faces():
			faces.append(t * v)
	var tm := TriangleMesh.new()
	tm.create_from_faces(faces)
	_truck_cache[key] = tm
	return tm


static func _part_mesh(part: Node3D, model: Node3D, extra: Array = []) -> TriangleMesh:
	var faces: PackedVector3Array = _faces_of(part, model)
	for e in extra:
		faces.append_array(_faces_of(e as Node3D, model))
	var tm := TriangleMesh.new()
	tm.create_from_faces(faces)
	return tm


static func _faces_of(part: Node3D, model: Node3D) -> PackedVector3Array:
	var faces := PackedVector3Array()
	for c in part.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = c as MeshInstance3D
		if mi.mesh == null or mi.visibility_range_begin > 0.0:
			continue
		var t: Transform3D = PartFit.rel_xform(mi, model)
		for v in mi.mesh.get_faces():
			faces.append(t * v)
	return faces
