class_name BumperFace
extends RefCounted
## T-272 etapa 4a: frente do para-choque instalado, numa grade x * y de raios vindos da frente (espaco do modelo do
## caminhao). A extensao do para-choque (fit "lip") e os farois auxiliares (fit "aux") se ajustam a ela:
##  - sem para-choque da oficina: grade do para-choque de FABRICA medida no Blender (encaixe `front_lip`, campo `face`,
##    blender/scripts/lib/t272_measure.py);
##  - com para-choque da oficina (ou o classico): a peca MONTADA e medida aqui, do mesmo jeito (cache no no da peca).
## Formato: {x: [x0, x1], y: [y0, y1], nx, ny, z: [(ny+1)*(nx+1) valores, null = vao], lit: [1 = luz]} (linha 0 = embaixo).

const DX: float = 0.04
const DY: float = 0.02
const FLOOR: float = 0.10
const LIGHT_PREFIX: Array[String] = ["lamp_", "glass_lens", "deco_led", "deco_neon", "deco_signal", "deco_plate", "acrylic_"]


static func is_light(mat_name: String) -> bool:
	for p in LIGHT_PREFIX:
		if mat_name.begins_with(p):
			return true
	return false


## Grade do para-choque instalado em `model` (a peca no SOCKET_front_bumper, se houver e estiver visivel; senao a de
## fabrica do encaixe `front_lip`). Vazio = nao ha frente medida.
static func of_model(model: Node3D, data: Dictionary) -> Dictionary:
	var part: Node3D = installed_part(model)
	if part != null:
		if not part.has_meta("bumper_face"):
			part.set_meta("bumper_face", measure(part, model))
		return part.get_meta("bumper_face")
	return stock(data)


## T-281: frente onde os farois auxiliares se ajustam = o para-choque instalado + a extensao montada (se houver).
static func of_model_with_lip(model: Node3D, data: Dictionary) -> Dictionary:
	var f: Dictionary = of_model(model, data)
	var lip: Node3D = installed_lip(model)
	return with_overlay(f, lip, model) if lip != null else f


## No da extensao do para-choque montada (fit "lip", filho do SOCKET_front_lip), ou null.
static func installed_lip(model: Node3D) -> Node3D:
	var s: Node = model.find_child("SOCKET_front_lip", true, false)
	if s == null:
		return null
	for c in s.get_children():
		if c is Node3D and not c.is_queued_for_deletion() and String(c.name).begins_with("acc_") and (c as Node3D).visible \
				and bool(c.get_meta("front_ok", false)):
			return c as Node3D
	return null


static func stock(data: Dictionary) -> Dictionary:
	return TruckSockets.socket(data, "front_lip").get("face", {})


## No da peca de para-choque montada (filho do SOCKET_front_bumper que nao esta na fila de apagar), ou null.
## O para-choque classico (fb_basic, kw_bumper) monta no MOUNT_FRONT_BUMPER do .glb.
static func installed_part(model: Node3D) -> Node3D:
	for host in ["SOCKET_front_bumper", "MOUNT_FRONT_BUMPER"]:
		var fb: Node = model.find_child(host, true, false)
		if fb == null:
			continue
		for c in fb.get_children():
			if c is Node3D and not c.is_queued_for_deletion() and String(c.name).begins_with("acc_") and (c as Node3D).visible:
				return c as Node3D
	return null


## Mede a peca `part` (montada em `model`): malha de estrutura e malha de luzes separadas; o primeiro ponto atingido
## vindo da frente decide se e luz.
static func measure(part: Node3D, model: Node3D) -> Dictionary:
	var solid := PackedVector3Array()
	var light := PackedVector3Array()
	var box := AABB()
	var first: bool = true
	for c in part.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = c as MeshInstance3D
		if mi.mesh == null or mi.visibility_range_begin > 0.0 or String(mi.name).contains("_lod1"):
			continue                                   # (so a malha de perto)
		var t: Transform3D = PartFit.rel_xform(mi, model)
		for s in mi.mesh.get_surface_count():
			var mat: Material = mi.mesh.surface_get_material(s)
			var nm: String = mat.resource_name if mat != null else ""
			var arr: Array = mi.mesh.surface_get_arrays(s)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			if idx.is_empty():
				for k in verts.size():
					idx.append(k)
			var dst: PackedVector3Array = light if is_light(nm) else solid
			for k in idx:
				var p: Vector3 = t * verts[k]
				dst.append(p)
				if first:
					box = AABB(p, Vector3.ZERO)
					first = false
				else:
					box = box.expand(p)
	if first:
		return {}
	var tm_s := TriangleMesh.new()
	tm_s.create_from_faces(solid)
	var tm_l := TriangleMesh.new()
	var has_l: bool = not light.is_empty()
	if has_l:
		tm_l.create_from_faces(light)
	var hw: float = maxf(absf(box.position.x), absf(box.end.x))
	var nx: int = maxi(2, roundi(2.0 * hw / DX))
	var y1: float = box.end.y
	var ny: int = maxi(2, roundi((y1 - FLOOR) / DY))
	var zf: float = box.position.z - 1.0
	var z: Array = []
	var lit: Array = []
	for j in ny + 1:
		var y: float = lerpf(FLOOR, y1, float(j) / ny)
		for i in nx + 1:
			var x: float = lerpf(-hw, hw, float(i) / nx)
			var o := Vector3(x, y, zf)
			var hs: Dictionary = tm_s.intersect_ray(o, Vector3.BACK)
			var hl: Dictionary = tm_l.intersect_ray(o, Vector3.BACK) if has_l else {}
			var zs: float = (hs["position"] as Vector3).z if not hs.is_empty() else INF
			var zl: float = (hl["position"] as Vector3).z if not hl.is_empty() else INF
			var zz: float = minf(zs, zl)
			z.append(snappedf(zz, 0.0001) if zz < INF else null)
			lit.append(1 if zl < INF and zl <= zs + 0.002 else 0)
	var out: Dictionary = {"x": [-hw, hw], "y": [FLOOR, y1], "nx": nx, "ny": ny, "z": z, "lit": lit}
	# T-281: fundo exato de cada coluna (raio de baixo para cima, UNDER_STRAP_Z atras da frente no fundo): o suporte do
	# farol pendurado sobe ate ele
	var bot: Array = []
	for i in nx + 1:
		var jb: int = bottom_row(out, i)
		if jb < 0:
			bot.append(null)
			continue
		var o2 := Vector3(xi(out, i), FLOOR - 0.05, zat(out, i, jb) + FrontShape.UNDER_STRAP_Z)
		var hb: Dictionary = tm_s.intersect_ray(o2, Vector3.UP)
		var yb: float = (hb["position"] as Vector3).y if not hb.is_empty() else INF
		bot.append(snappedf(yb, 0.0001) if yb <= yj(out, jb) + 0.001 else null)
	out["bot"] = bot
	# T-281: topo de cada coluna (raio de cima para baixo, TOP_IN atras da frente no topo): farol EM CIMA do para-choque
	var top: Array = []
	for i in nx + 1:
		var jt: int = top_row(out, i)
		if jt < 0:
			top.append(null)
			continue
		var o3 := Vector3(xi(out, i), y1 + 0.5, zat(out, i, jt) + FrontShape.TOP_IN)
		var ht: Dictionary = tm_s.intersect_ray(o3, Vector3.DOWN)
		var hl2: Dictionary = tm_l.intersect_ray(o3, Vector3.DOWN) if has_l else {}
		var yt: float = (ht["position"] as Vector3).y if not ht.is_empty() else -INF
		var ylt: float = (hl2["position"] as Vector3).y if not hl2.is_empty() else -INF
		top.append(snappedf(yt, 0.0001) if yt > -INF and yt >= ylt - 0.002 and yt >= yj(out, jt) - 0.03 else null)
	out["top"] = top
	return out


## T-281: a frente instalada COM a extensao do para-choque (fit "lip") por cima: a mesma grade de `f`, com a extensao
## medida por raios nas mesmas colunas/linhas (o que fica na frente ganha; luz da extensao conta como luz). Os farois
## auxiliares se ajustam a isto (ficam por cima, ao lado ou embaixo da extensao, nunca dentro dela).
static func with_overlay(f: Dictionary, node: Node3D, model: Node3D) -> Dictionary:
	if f.is_empty() or node == null:
		return f
	var solid := PackedVector3Array()
	var light := PackedVector3Array()
	for c in node.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = c as MeshInstance3D
		if mi.mesh == null:
			continue
		var t: Transform3D = PartFit.rel_xform(mi, model)
		for s in mi.mesh.get_surface_count():
			var mat: Material = mi.mesh.surface_get_material(s)
			var dst: PackedVector3Array = light if is_light(mat.resource_name if mat != null else "") else solid
			var arr: Array = mi.mesh.surface_get_arrays(s)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			if idx.is_empty():
				for k in verts.size():
					idx.append(k)
			for k in idx:
				dst.append(t * verts[k])
	if solid.is_empty() and light.is_empty():
		return f
	var tm_s := TriangleMesh.new()
	tm_s.create_from_faces(solid)
	var tm_l := TriangleMesh.new()
	if not light.is_empty():
		tm_l.create_from_faces(light)
	var out: Dictionary = f.duplicate(true)
	var nx: int = int(f["nx"])
	var z: Array = out["z"]
	var lit: Array = out.get("lit", [])
	if lit.size() != z.size():
		lit.resize(z.size())
		lit.fill(0)
	var changed: bool = false
	for j in int(f["ny"]) + 1:
		for i in nx + 1:
			var o := Vector3(xi(f, i), yj(f, j), -40.0)
			var hs: Dictionary = tm_s.intersect_ray(o, Vector3.BACK) if not solid.is_empty() else {}
			var hl: Dictionary = tm_l.intersect_ray(o, Vector3.BACK) if not light.is_empty() else {}
			var zs: float = (hs["position"] as Vector3).z if not hs.is_empty() else INF
			var zl: float = (hl["position"] as Vector3).z if not hl.is_empty() else INF
			var zz: float = minf(zs, zl)
			var k: int = j * (nx + 1) + i
			if zz < INF and (z[k] == null or zz < float(z[k])):
				z[k] = snappedf(zz, 0.0001)
				lit[k] = 1 if zl <= zs + 0.002 else 0
				changed = true
	if not changed:
		return f
	out["z"] = z
	out["lit"] = lit
	out.erase("bot")                                 # (o fundo mudou: volta a ser lido da grade)
	return out                                       # (o topo continua: a extensao fica embaixo)


## T-281: y do topo da coluna i (raio de cima para baixo; so nas pecas medidas no jogo) ou NAN.
static func top_y(f: Dictionary, i: int) -> float:
	var t: Array = f.get("top", [])
	return float(t[i]) if i < t.size() and t[i] != null else NAN


# ----------------------------------------------------------------------------- leitura da grade (contas puras)

static func xi(f: Dictionary, i: int) -> float:
	return lerpf(float(f["x"][0]), float(f["x"][1]), float(i) / int(f["nx"]))


static func yj(f: Dictionary, j: int) -> float:
	return lerpf(float(f["y"][0]), float(f["y"][1]), float(j) / int(f["ny"]))


## z em (i, j), ou NAN onde nao ha frente.
static func zat(f: Dictionary, i: int, j: int) -> float:
	var v: Variant = (f["z"] as Array)[j * (int(f["nx"]) + 1) + i]
	return float(v) if v != null else NAN


static func lit_at(f: Dictionary, i: int, j: int) -> bool:
	var l: Array = f.get("lit", [])
	var k: int = j * (int(f["nx"]) + 1) + i
	return k < l.size() and int(l[k]) != 0


## Coluna mais proxima de x / linha mais proxima de y.
static func col(f: Dictionary, x: float) -> int:
	return clampi(roundi((x - float(f["x"][0])) / maxf(float(f["x"][1]) - float(f["x"][0]), 1e-4) * int(f["nx"])), 0, int(f["nx"]))


static func row(f: Dictionary, y: float) -> int:
	return clampi(roundi((y - float(f["y"][0])) / maxf(float(f["y"][1]) - float(f["y"][0]), 1e-4) * int(f["ny"])), 0, int(f["ny"]))


## Linha mais baixa com frente na coluna i (-1 = coluna vazia).
static func bottom_row(f: Dictionary, i: int) -> int:
	for j in int(f["ny"]) + 1:
		if not is_nan(zat(f, i, j)):
			return j
	return -1


## T-281: y do fundo da coluna i (medido por raio de baixo para cima quando a grade tem "bot"; senao a linha mais baixa
## com frente, que fica no fundo ou ate DY acima dele: o suporte do farol pendurado entra um pouco, nunca fica solto).
static func bottom_y(f: Dictionary, i: int) -> float:
	var b: Array = f.get("bot", [])
	if i < b.size() and b[i] != null:
		return float(b[i])
	var j: int = bottom_row(f, i)
	return yj(f, j) if j >= 0 else NAN


## Linha mais alta com frente na coluna i (-1 = coluna vazia).
static func top_row(f: Dictionary, i: int) -> int:
	for j in range(int(f["ny"]), -1, -1):
		if not is_nan(zat(f, i, j)):
			return j
	return -1
