extends SceneTree
## T-272 etapa 5: as rodas "deformam" girando? Mede, sem tela, em TODOS os caminhoes jogaveis (10 modelos x cabines,
## 55) com o pneu de fabrica e com cada peca de roda (calotas/rodas da loja), em ANGLES angulos de giro e 4 poses
## (parado, esterçando, carroceria inclinada para um lado e para o outro com esterçamento; balanco da T-219):
##   orto     maior |cos| entre dois eixos da base global de cada malha (0 = ortogonal; > 0 = cisalhamento/"shear")
##   razao    maior / menor eixo da base global (1 = escala uniforme; > 1 = esticada so num eixo)
##   det      determinante da base (negativo = espelhada, o lado esquerdo das pecas; nao deforma)
##   centro   quanto a origem da roda sai do lugar girando (mm; deve ser 0: a roda gira no proprio eixo)
##   fora     centro do contorno de fora (elipse ajustada, plano da roda) ate o eixo de giro (mm): > 0 = gira em orbita
##   elipse   meia diferenca entre os semi-eixos do contorno (mm): > 0 = a roda "respira" girando
##   torto    inclinacao do aro de fora em relacao ao eixo de giro (graus): > 0 = bamboleia de lado girando
##   pivo     (so o pneu) centro da caixa da malha ate a origem do no, no plano da roda (mm)
##   eixo     (so o pneu) angulo entre o eixo da malha (menor medida) e o eixo de giro (graus)
## O giro e rigido (orto/razao/centro), entao a forma e medida uma vez, no espaco da propria roda.
## Uso (raiz do projeto): godot --headless --path game -s res://tools_dev/probe_wheels_t272.gd -- [--only=stem1,stem2]
##   [--parts=id1,id2] [--no-parts] [--verbose]
## Imprime uma linha por caminhao, o pior de cada peca e `PROBE_WHEELS_T272 ok=N falhou=M` (falha = orto > TOL_ORTHO,
## razao > TOL_RATIO, centro/fora/elipse > TOL_MM ou torto > TOL_DEG). Saida 0 = tudo ok.

const BODIES: Array[String] = ["leve", "base", "longo", "graneleira", "alubox", "tarp", "pinkbox", "tanker", "dump", "canter"]
const PARTS: Array[String] = ["hubcap_decorative", "fumi_sport_rims", "jac_steel_rims", "hub_led_ring", "hub_star_gold", "hub_neon_spinner"]
const ANGLES: int = 8
const SECTORS: int = 15              # contorno de fora: 1 vertice a cada 24° (todo aro tem vertice em cada setor)
const TOL_ORTHO: float = 1e-3
const TOL_RATIO: float = 1.002
const TOL_MM: float = 2.0
const TOL_DEG: float = 0.3
const KEYS: Array[String] = ["ortho", "ratio", "center_mm", "offaxis_mm", "ellipse_mm", "tilt_deg", "pivot_mm", "axis_deg"]
## poses: [inclinacao lateral (rad), cabeceio (rad), esterçamento -1..1]
const POSES: Array = [[0.0, 0.0, 0.0], [0.0, 0.0, 1.0], [0.05, 0.03, 0.0], [-0.04, -0.02, -1.0]]

var _only: PackedStringArray = []
var _parts: Array[String] = PARTS.duplicate()
var _verbose: bool = false
var _started: bool = false


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			_only = a.get_slice("=", 1).split(",", false)
		elif a.begins_with("--parts="):
			_parts.assign(a.get_slice("=", 1).split(",", false))
		elif a == "--no-parts":
			_parts.clear()
		elif a == "--verbose":
			_verbose = true


func _process(_d: float) -> bool:
	if _started:
		return false
	_started = true
	var catalog := AccessoryCatalog.get_instance()
	var ok: int = 0
	var bad: int = 0
	var per_part: Dictionary = {}                     # id ("" = pneu) -> pior de cada medida
	for body in BODIES:
		for cab in (["canter"] if body == "canter" else Array(CabCatalog.IDS)):
			var stem: String = "canter" if body == "canter" else "%s_%s" % [body, cab]
			if not _only.is_empty() and not stem in _only:
				continue
			var t := TruckNode.new()
			t.body_kind = body
			t.cab_kind = cab
			root.add_child(t)
			var res: Dictionary = _empty()
			var lines: Array[String] = []
			for id: String in [""] + _parts:
				var nodes: Array[Node3D] = []
				if id != "":
					nodes = t.wheels.attach_part(catalog, id)
				var r: Dictionary = measure(t, id, lines)
				_merge(res, r, stem)
				if not per_part.has(id):
					per_part[id] = _empty()
				_merge(per_part[id], r, stem)
				for n in nodes:
					n.get_parent().remove_child(n)
					n.free()
			var fail: bool = fails(res)
			if fail:
				bad += 1
			else:
				ok += 1
			print("%-22s rodas %2d  orto %.7f  razao %.5f  det %.3f..%.3f  centro %4.1f mm  fora %5.1f mm  elipse %4.1f mm  torto %4.2f°  pivo %4.1f mm  eixo %4.2f°  %s" % [
				stem, t.wheels.wheels.size(), res["ortho"], res["ratio"], res["det_min"], res["det_max"], res["center_mm"],
				res["offaxis_mm"], res["ellipse_mm"], res["tilt_deg"], res["pivot_mm"], res["axis_deg"], "FALHOU" if fail else "ok"])
			if _verbose:
				for l in lines:
					print("    ", l)
			t.get_parent().remove_child(t)
			t.free()
	for id in per_part:
		var p: Dictionary = per_part[id]
		print("PECA %-18s orto %.7f  razao %.5f  centro %4.1f mm  fora %5.1f mm  elipse %4.1f mm  torto %4.2f°  (mais fora em: %s)" % [
			"pneu" if id == "" else id, p["ortho"], p["ratio"], p["center_mm"], p["offaxis_mm"], p["ellipse_mm"], p["tilt_deg"],
			p.get("offaxis_mm_at", "-")])
	print("PROBE_WHEELS_T272 ok=%d falhou=%d" % [ok, bad])
	quit(0 if bad == 0 else 1)
	return false


static func _empty() -> Dictionary:
	return {"ortho": 0.0, "ratio": 1.0, "det_min": INF, "det_max": -INF, "center_mm": 0.0, "offaxis_mm": 0.0,
		"ellipse_mm": 0.0, "tilt_deg": 0.0, "pivot_mm": 0.0, "axis_deg": 0.0}


static func fails(r: Dictionary) -> bool:
	return float(r["ortho"]) > TOL_ORTHO or float(r["ratio"]) > TOL_RATIO or float(r["center_mm"]) > TOL_MM \
		or float(r["offaxis_mm"]) > TOL_MM or float(r["ellipse_mm"]) > TOL_MM or float(r["tilt_deg"]) > TOL_DEG


static func _merge(dst: Dictionary, src: Dictionary, where: String) -> void:
	dst["det_min"] = minf(float(dst["det_min"]), float(src["det_min"]))
	dst["det_max"] = maxf(float(dst["det_max"]), float(src["det_max"]))
	for k in KEYS:
		if float(src[k]) > float(dst[k]):
			dst[k] = src[k]
			dst[k + "_at"] = "%s %s" % [where, src.get(k + "_at", "")]


static func _up(r: Dictionary, k: String, v: float, where: String) -> void:
	if v > float(r[k]):
		r[k] = v
		r[k + "_at"] = where


## Mede os pneus (part = "") ou as malhas da peca `part` presas nas rodas do caminhao `t` (ja na arvore).
## `lines` recebe os detalhes do que passou da tolerancia. Usado tambem pelo teste tests/test_wheels_t272.gd.
static func measure(t: TruckNode, part: String, lines: Array[String]) -> Dictionary:
	var r: Dictionary = _empty()
	var w: TruckWheels = t.wheels
	var inv_t: Transform3D = t.global_transform.affine_inverse()
	for i in w.wheels.size():
		var wheel: Node3D = w.wheels[i]
		var meshes: Array[MeshInstance3D] = _meshes(wheel, part)
		if meshes.is_empty():
			continue
		var tag: String = "%s %s" % [wheel.name, part if part != "" else "pneu"]
		# 1) girando em cada pose: a base de cada malha continua ortonormal (so giro + escala uniforme) e o centro da
		#    roda nao sai do lugar
		for pose in POSES:
			t.set_body_motion(float(pose[0]), float(pose[1]), 0.0, 10.0)
			var c0 := Vector3.INF
			for k in ANGLES:
				w.angles[i] = TAU * float(k) / float(ANGLES) + 0.137
				w.steer_yaw = -float(pose[2]) * TruckWheels.STEER_MAX
				w.apply()
				var c: Vector3 = (inv_t * wheel.global_transform).origin
				if c0 == Vector3.INF:
					c0 = c
				_up(r, "center_mm", (c - c0).length() * 1000.0, tag + " pose " + str(pose))
				for mi in meshes:
					var bs: Basis = (inv_t * mi.global_transform).basis
					var lens: Array[float] = [bs.x.length(), bs.y.length(), bs.z.length()]
					var orth: float = maxf(absf(bs.x.normalized().dot(bs.y.normalized())), maxf(
						absf(bs.x.normalized().dot(bs.z.normalized())), absf(bs.y.normalized().dot(bs.z.normalized()))))
					_up(r, "ortho", orth, tag + " pose " + str(pose))
					_up(r, "ratio", lens.max() / maxf(lens.min(), 1e-9), tag + " pose " + str(pose))
					r["det_min"] = minf(float(r["det_min"]), bs.determinant())
					r["det_max"] = maxf(float(r["det_max"]), bs.determinant())
		t.set_body_motion(0.0, 0.0, 0.0, 10.0)
		w.steer_yaw = 0.0
		w.angles[i] = 0.0
		w.apply()
		# 2) forma, no espaco da propria roda (o giro e rigido, entao vale para qualquer angulo)
		var shape: Dictionary = shape_of(wheel, w.rest[i], meshes)
		_up(r, "offaxis_mm", float(shape["off"]) * 1000.0, tag)
		_up(r, "ellipse_mm", float(shape["ellipse"]) * 1000.0, tag)
		_up(r, "tilt_deg", float(shape["tilt"]), tag)
		if float(shape["off"]) * 1000.0 > TOL_MM or float(shape["ellipse"]) * 1000.0 > TOL_MM or float(shape["tilt"]) > TOL_DEG:
			lines.append("%s: centro %.1f mm fora do eixo, elipse ±%.1f mm, aro torto %.2f°, raio %.0f mm" % [tag,
				float(shape["off"]) * 1000.0, float(shape["ellipse"]) * 1000.0, float(shape["tilt"]), float(shape["r0"]) * 1000.0])
		if part == "":
			var box: AABB = (wheel as MeshInstance3D).mesh.get_aabb()
			var s3: Vector3 = box.size
			var ax_i: int = 0 if s3.x <= s3.y and s3.x <= s3.z else (1 if s3.y <= s3.z else 2)
			var pv: Vector3 = box.get_center()
			pv[ax_i] = 0.0                                       # deslocamento ao longo do eixo (largura) nao importa
			_up(r, "pivot_mm", pv.length() * 1000.0, String(wheel.name))
			var ax_local := Vector3.ZERO
			ax_local[ax_i] = 1.0
			var ax_parent: Vector3 = (w.rest[i] * ax_local).normalized()
			_up(r, "axis_deg", rad_to_deg(acos(clampf(absf(ax_parent.dot(Vector3.RIGHT)), 0.0, 1.0))), String(wheel.name))
	return r


## Malhas medidas: o proprio pneu ou todas as malhas da peca `part` presa nesta roda.
static func _meshes(wheel: Node3D, part: String) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	if part == "":
		if wheel is MeshInstance3D and (wheel as MeshInstance3D).mesh != null:
			out.append(wheel as MeshInstance3D)
		return out
	for c in wheel.get_children():
		if c.has_meta("wheel_part") and String(c.name).begins_with("acc_%s_" % part):
			if c is MeshInstance3D and (c as MeshInstance3D).mesh != null:
				out.append(c as MeshInstance3D)
			for m in c.find_children("*", "MeshInstance3D", true, false):
				if (m as MeshInstance3D).mesh != null:
					out.append(m as MeshInstance3D)
	return out


## Forma vista no plano da roda (espaco local da roda; eixo de giro = rest^-1 * X). Contorno de fora = o vertice mais
## longe do eixo em cada setor; elipse ajustada a esses pontos (conica A u² + B uv + C v² + D u + E v = 1): centro ate o
## eixo (`off`, m), meia diferenca dos semi-eixos (`ellipse`, m), raio medio (`r0`). Aro de fora (raio > 85% do
## maior): plano a = c0 + c1 u + c2 v, inclinacao em graus (`tilt`). Igual ao blender/scripts/lib/wheel_round.py.
static func shape_of(wheel: Node3D, rest: Basis, meshes: Array[MeshInstance3D]) -> Dictionary:
	var axis: Vector3 = (rest.inverse() * Vector3.RIGHT).normalized()
	var u: Vector3 = axis.cross(Vector3.UP if absf(axis.dot(Vector3.UP)) < 0.9 else Vector3.FORWARD).normalized()
	var v: Vector3 = axis.cross(u).normalized()
	var inv: Transform3D = wheel.global_transform.affine_inverse()
	var pts := PackedVector3Array()                       # (u, v, axial)
	for mi in meshes:
		var g: Transform3D = inv * mi.global_transform
		for s in mi.mesh.get_surface_count():
			for p in (mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
				var q: Vector3 = g * p
				pts.append(Vector3(q.dot(u), q.dot(v), q.dot(axis)))
	var best := PackedFloat32Array()
	best.resize(SECTORS)
	best.fill(-1.0)
	var bi := PackedInt32Array()
	bi.resize(SECTORS)
	var rmax: float = 0.0
	for k in pts.size():
		var rr: float = Vector2(pts[k].x, pts[k].y).length()
		rmax = maxf(rmax, rr)
		var sct: int = int(floor((atan2(pts[k].y, pts[k].x) + PI) / TAU * float(SECTORS))) % SECTORS
		if rr > best[sct]:
			best[sct] = rr
			bi[sct] = k
	var ata: Array = _zeros(5)
	var atb := PackedFloat64Array()
	atb.resize(5)
	for sct in SECTORS:
		if best[sct] <= 0.0:
			continue
		var y: float = pts[bi[sct]].x
		var z: float = pts[bi[sct]].y
		var f: Array[float] = [y * y, y * z, z * z, y, z]
		for a in 5:
			atb[a] += f[a]
			var row: PackedFloat64Array = ata[a]
			for b in 5:
				row[b] += f[a] * f[b]
			ata[a] = row
	var pc: PackedFloat64Array = _solve(ata, atb)
	var m00: float = pc[0]
	var m01: float = pc[1] * 0.5
	var m11: float = pc[2]
	var det: float = m00 * m11 - m01 * m01
	var cy: float = -0.5 * (m11 * pc[3] - m01 * pc[4]) / det
	var cz: float = -0.5 * (-m01 * pc[3] + m00 * pc[4]) / det
	var kk: float = 1.0 + (m00 * cy * cy + 2.0 * m01 * cy * cz + m11 * cz * cz)
	var tr: float = m00 + m11
	var disc: float = sqrt(maxf(tr * tr * 0.25 - det, 0.0))
	var a1: float = sqrt(kk / (tr * 0.5 + disc))
	var a2: float = sqrt(kk / (tr * 0.5 - disc))
	var bt: Array = _zeros(3)
	var btb := PackedFloat64Array()
	btb.resize(3)
	for e in pts:
		if Vector2(e.x, e.y).length() > rmax * 0.85:
			var f: Array[float] = [1.0, e.x, e.y]
			for a in 3:
				btb[a] += f[a] * e.z
				var row: PackedFloat64Array = bt[a]
				for b in 3:
					row[b] += f[a] * f[b]
				bt[a] = row
	var pl: PackedFloat64Array = _solve(bt, btb)
	return {"off": Vector2(cy, cz).length(), "ellipse": absf(a1 - a2) * 0.5, "r0": sqrt(a1 * a2),
		"tilt": rad_to_deg(atan(Vector2(pl[1], pl[2]).length()))}


static func _zeros(n: int) -> Array:
	var out: Array = []
	for _i in n:
		var row := PackedFloat64Array()
		row.resize(n)
		out.append(row)
	return out


## Resolve M x = b (eliminacao de Gauss com pivo parcial; M = Array de PackedFloat64Array).
static func _solve(m: Array, b: PackedFloat64Array) -> PackedFloat64Array:
	var n: int = b.size()
	var a: Array = []
	for i in n:
		var row: PackedFloat64Array = (m[i] as PackedFloat64Array).duplicate()
		row.append(b[i])
		a.append(row)
	for c in n:
		var piv: int = c
		for rr in range(c + 1, n):
			if absf((a[rr] as PackedFloat64Array)[c]) > absf((a[piv] as PackedFloat64Array)[c]):
				piv = rr
		var tmp: Variant = a[c]
		a[c] = a[piv]
		a[piv] = tmp
		var pr: PackedFloat64Array = a[c]
		for rr in range(c + 1, n):
			var row: PackedFloat64Array = a[rr]
			var k: float = row[c] / pr[c]
			for j in range(c, n + 1):
				row[j] -= k * pr[j]
			a[rr] = row
	var x := PackedFloat64Array()
	x.resize(n)
	for i in range(n - 1, -1, -1):
		var row: PackedFloat64Array = a[i]
		var s: float = row[n]
		for j in range(i + 1, n):
			s -= row[j] * x[j]
		x[i] = s / row[i]
	return x
