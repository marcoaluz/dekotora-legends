class_name MeshAudit
extends RefCounted
## T-373 (auditoria das pecas, parte 1): conferencias de uma malha sozinha, sem arvore de cena: triangulos virados
## (sentido do triangulo contra a normal dos vertices = luz invertida), degenerados, faces repetidas/coplanares que
## brigam no z-buffer (z-fighting) e materiais (vazios, copia ".001" do Blender, repetidos em superficies diferentes).
## Usado por tools_dev/audit_parts_t373.gd e tests/test_part_overlap_t373.gd (Parte 2: reprovar peca nova com defeito).

const FLIP_DOT: float = -0.5       # normal do triangulo x media das normais dos vertices abaixo disso = virado
const PLANE_EPS: float = 0.001     # m: duas faces paralelas a menos disto = mesmo plano (z-fighting)
const AREA_EPS: float = 1e-8       # m2: abaixo disso = degenerado
const KEY: float = 0.01            # m: celula do hash dos centros (faces coplanares)


## Triangulos (vertices, normal media, material, superficie) de todas as superficies de `mesh` na transformacao `t`.
static func tris(mesh: Mesh, t: Transform3D = Transform3D.IDENTITY) -> Array:
	var out: Array = []
	if mesh == null:
		return out
	var flip: bool = t.basis.determinant() < 0.0
	var nb: Basis = t.basis.inverse().transposed()
	for s in mesh.get_surface_count():
		if mesh is ArrayMesh and (mesh as ArrayMesh).surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
			continue
		var arr: Array = mesh.surface_get_arrays(s)
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var nrm: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] if arr[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var mat: Material = mesh.surface_get_material(s)
		var mname: String = mat.resource_name if mat != null else ""
		var count: int = idx.size() if not idx.is_empty() else v.size()
		for i in range(0, count - 2, 3):
			var ia: int = idx[i] if not idx.is_empty() else i
			var ib: int = idx[i + 1] if not idx.is_empty() else i + 1
			var ic: int = idx[i + 2] if not idx.is_empty() else i + 2
			var a: Vector3 = t * v[ia]
			var b: Vector3 = t * v[ib]
			var c: Vector3 = t * v[ic]
			if flip:
				var tmp: Vector3 = b
				b = c
				c = tmp
			var n := Vector3.ZERO
			if not nrm.is_empty():
				n = (nb * (nrm[ia] + nrm[ib] + nrm[ic])).normalized()
			out.append([a, b, c, n, mname, s])
	return out


## {tris, flipped, degenerate, flipped_box (AABB dos virados)}
static func winding(list: Array) -> Dictionary:
	var out: Dictionary = {"tris": list.size(), "flipped": 0, "degenerate": 0, "flipped_box": AABB()}
	var first: bool = true
	for t in list:
		var a: Vector3 = t[0]
		var b: Vector3 = t[1]
		var c: Vector3 = t[2]
		if (b - a).cross(c - a).length() * 0.5 < AREA_EPS:
			out["degenerate"] += 1
			continue
		var n: Vector3 = t[3]
		if n == Vector3.ZERO:
			continue
		if PartOverlap.outward(a, b, c).dot(n) < FLIP_DOT:
			out["flipped"] += 1
			var cen: Vector3 = (a + b + c) / 3.0
			out["flipped_box"] = AABB(cen, Vector3.ZERO) if first else (out["flipped_box"] as AABB).expand(cen)
			first = false
	return out


## Faces coplanares que se cobrem (mesmo plano a menos de PLANE_EPS, mesma frente, centro de uma dentro da outra):
## {pairs, mixed (materiais diferentes = z-fighting visivel), same (mesmo material = face repetida), where: AABB}
static func coplanar(list: Array) -> Dictionary:
	var out: Dictionary = {"pairs": 0, "mixed": 0, "same": 0, "where": AABB(), "by_mat": {}}
	var cells: Dictionary = {}
	var info: Array = []
	for i in list.size():
		var t: Array = list[i]
		var a: Vector3 = t[0]
		var b: Vector3 = t[1]
		var c: Vector3 = t[2]
		var n: Vector3 = PartOverlap.outward(a, b, c)
		if n == Vector3.ZERO:
			info.append(null)
			continue
		var cen: Vector3 = (a + b + c) / 3.0
		info.append([n, cen])
		var k: Vector3i = Vector3i((cen / KEY).floor())
		if not cells.has(k):
			cells[k] = []
		(cells[k] as Array).append(i)
	var first: bool = true
	for i in list.size():
		if info[i] == null:
			continue
		var n: Vector3 = info[i][0]
		var cen: Vector3 = info[i][1]
		var k: Vector3i = Vector3i((cen / KEY).floor())
		var hit: int = -1
		for dx in [-1, 0, 1]:
			for dy in [-1, 0, 1]:
				for dz in [-1, 0, 1]:
					for j in cells.get(k + Vector3i(dx, dy, dz), []):
						if int(j) <= i or info[j] == null:
							continue
						var nj: Vector3 = info[j][0]
						if nj.dot(n) < 0.999:
							continue
						var tj: Array = list[j]
						if absf((cen - (tj[0] as Vector3)).dot(nj)) > PLANE_EPS:
							continue
						if _in_tri(cen, tj[0], tj[1], tj[2]) or _in_tri(info[j][1], list[i][0], list[i][1], list[i][2]):
							hit = int(j)
							break
					if hit >= 0:
						break
				if hit >= 0:
					break
			if hit >= 0:
				break
		if hit < 0:
			continue
		out["pairs"] += 1
		var mk: String = " x ".join(PackedStringArray([String(list[i][4]), String(list[hit][4])]))
		out["by_mat"][mk] = int(out["by_mat"].get(mk, 0)) + 1
		if String(list[i][4]) != String(list[hit][4]):
			out["mixed"] += 1
		else:
			out["same"] += 1
		out["where"] = AABB(cen, Vector3.ZERO) if first else (out["where"] as AABB).expand(cen)
		first = false
	return out


static func _in_tri(p: Vector3, a: Vector3, b: Vector3, c: Vector3) -> bool:
	var q: Vector3 = PartOverlap.closest_on_tri(p, a, b, c)
	return p.distance_to(q) <= PLANE_EPS * 1.5 and _strict_inside(p, a, b, c)


static func _strict_inside(p: Vector3, a: Vector3, b: Vector3, c: Vector3) -> bool:
	# baricentricas com margem: tocar so na borda nao e cobrir
	var v0: Vector3 = b - a
	var v1: Vector3 = c - a
	var v2: Vector3 = p - a
	var d00: float = v0.dot(v0)
	var d01: float = v0.dot(v1)
	var d11: float = v1.dot(v1)
	var d20: float = v2.dot(v0)
	var d21: float = v2.dot(v1)
	var den: float = d00 * d11 - d01 * d01
	if absf(den) < 1e-18:
		return false
	var v: float = (d11 * d20 - d01 * d21) / den
	var w: float = (d00 * d21 - d01 * d20) / den
	var u: float = 1.0 - v - w
	return u > 0.02 and v > 0.02 and w > 0.02


## Materiais das superficies de `mesh`: {names, empty (superficie sem material), blender_copy (nome ".001"),
## repeated (mesmo material em 2+ superficies da MESMA malha = chamada de desenho a mais), textured, untextured}
static func materials(mesh: Mesh) -> Dictionary:
	var out: Dictionary = {"names": [], "empty": 0, "blender_copy": [], "repeated": [], "textured": [], "untextured": []}
	if mesh == null:
		return out
	var seen: Dictionary = {}
	var copy_re := RegEx.create_from_string("\\.[0-9]{3}$")
	for s in mesh.get_surface_count():
		var m: Material = mesh.surface_get_material(s)
		if m == null:
			out["empty"] += 1
			continue
		var nm: String = m.resource_name
		(out["names"] as Array).append(nm)
		if copy_re.search(nm) != null:
			(out["blender_copy"] as Array).append(nm)
		if seen.has(nm):
			if not nm in (out["repeated"] as Array):
				(out["repeated"] as Array).append(nm)
		seen[nm] = true
		var tex: bool = m is BaseMaterial3D and (m as BaseMaterial3D).albedo_texture != null
		(out["textured" if tex else "untextured"] as Array).append(nm)
	return out
