class_name CockpitMesh
extends RefCounted
## T-325: small mesh builder for the cab interior (code-made geometry, no asset in the APK). One SurfaceTool per
## material key; `commit()` gives one ArrayMesh with one surface per material (one draw call each) in a fixed order.
## Shapes: smooth tubes along a path (rim, fingers, arms, piping, chains), boxes, ellipsoids, quads/grids, an
## extruded side profile (dashboard) and crystals. UVs are in metres (the procedural shaders tile by real size).

var _st: Dictionary = {}                 # key -> SurfaceTool
var _order: Array[String] = []
var xf: Transform3D = Transform3D.IDENTITY:  # applied to every vertex added from now on
	set(v):
		xf = v
		_nb = v.basis.inverse().transposed()
var _nb: Basis = Basis.IDENTITY          # normal matrix of `xf` (mirrored / scaled transforms)
var tris: int = 0
var color: Color = Color.WHITE           # T-348: vertex colour (R = baked ambient occlusion; white = none)


func _tool(key: String) -> SurfaceTool:
	if not _st.has(key):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_st[key] = st
		_order.append(key)
	return _st[key]


func keys() -> Array[String]:
	return _order


func has_key(key: String) -> bool:
	return _st.has(key)


func _vtx(st: SurfaceTool, p: Vector3, n: Vector3, uv: Vector2, c: Color) -> void:
	st.set_color(c)
	st.set_normal((_nb * n).normalized())
	st.set_uv(uv)
	st.add_vertex(xf * p)


func tri(key: String, a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, nc: Vector3,
		ua: Vector2 = Vector2.ZERO, ub: Vector2 = Vector2.ZERO, uc: Vector2 = Vector2.ZERO,
		ca: Color = Color(0, 0, 0, 0), cb: Color = Color(0, 0, 0, 0), cc: Color = Color(0, 0, 0, 0)) -> void:
	var st: SurfaceTool = _tool(key)
	if ca.a == 0.0:
		ca = color
		cb = color
		cc = color
	# Godot front faces are clockwise seen from the front. The winding is picked from the normals (after `xf`, so a
	# mirrored transform still works), so callers only need correct normals.
	var wa: Vector3 = xf * a
	var nn: Vector3 = _nb * (na + nb + nc)
	if (xf * b - wa).cross(xf * c - wa).dot(nn) > 0.0:
		_vtx(st, a, na, ua, ca)
		_vtx(st, c, nc, uc, cc)
		_vtx(st, b, nb, ub, cb)
	else:
		_vtx(st, a, na, ua, ca)
		_vtx(st, b, nb, ub, cb)
		_vtx(st, c, nc, uc, cc)
	tris += 1


## T-348: adds a surface of an imported mesh (arrays of Mesh.surface_get_arrays) under `key`, through `xf` (after the
## builder's own `xf`). Keeps the UVs and the vertex colour (the kit's baked AO).
func add_arrays(key: String, arr: Array, at: Transform3D) -> void:
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var nrm: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var uvs: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV] if arr[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
	var cols: PackedColorArray = arr[Mesh.ARRAY_COLOR] if arr[Mesh.ARRAY_COLOR] != null else PackedColorArray()
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	if idx.is_empty():
		idx.resize(verts.size())
		for i in verts.size():
			idx[i] = i
	var old: Transform3D = xf
	xf = old * at
	var has_uv: bool = uvs.size() == verts.size()
	var has_c: bool = cols.size() == verts.size()
	for t in range(0, idx.size() - 2, 3):
		var i0: int = idx[t]
		var i1: int = idx[t + 1]
		var i2: int = idx[t + 2]
		tri(key, verts[i0], verts[i1], verts[i2], nrm[i0], nrm[i1], nrm[i2],
				uvs[i0] if has_uv else Vector2.ZERO, uvs[i1] if has_uv else Vector2.ZERO, uvs[i2] if has_uv else Vector2.ZERO,
				_opaque(cols[i0]) if has_c else color, _opaque(cols[i1]) if has_c else color, _opaque(cols[i2]) if has_c else color)
	xf = old


static func _opaque(c: Color) -> Color:
	return Color(c.r, c.g, c.b, 1.0)


## Quad a-b-c-d counter-clockwise seen from where the normal points. UV = metres (or `uv0..uv3`).
func quad(key: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, uvs: PackedVector2Array = PackedVector2Array()) -> void:
	var n: Vector3 = (b - a).cross(d - a).normalized()
	var u: PackedVector2Array = uvs
	if u.size() < 4:
		var ex: Vector3 = (b - a).normalized()
		var ey: Vector3 = n.cross(ex)
		u = PackedVector2Array([Vector2.ZERO, Vector2((b - a).dot(ex), (b - a).dot(ey)),
				Vector2((c - a).dot(ex), (c - a).dot(ey)), Vector2((d - a).dot(ex), (d - a).dot(ey))])
	tri(key, a, b, c, n, n, n, u[0], u[1], u[2])
	tri(key, a, c, d, n, n, n, u[0], u[2], u[3])


## Grid over a bilinear patch (a, b, c, d counter-clockwise), `bulge` pushes the middle out along the normal
## (soft cushions). nx x ny cells.
func patch(key: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, nx: int, ny: int, bulge: float = 0.0) -> void:
	var n0: Vector3 = (b - a).cross(d - a).normalized()
	var pts: Array = []
	for j in ny + 1:
		var row: Array = []
		var v: float = float(j) / float(ny)
		for i in nx + 1:
			var u: float = float(i) / float(nx)
			var p: Vector3 = a.lerp(b, u).lerp(d.lerp(c, u), v)
			p += n0 * bulge * sin(PI * u) * sin(PI * v)
			row.append(p)
		pts.append(row)
	var w: float = a.distance_to(b)
	var h: float = a.distance_to(d)
	for j in ny:
		for i in nx:
			var p00: Vector3 = pts[j][i]
			var p10: Vector3 = pts[j][i + 1]
			var p11: Vector3 = pts[j + 1][i + 1]
			var p01: Vector3 = pts[j + 1][i]
			var nn: Vector3 = (p10 - p00).cross(p01 - p00).normalized()
			if nn.dot(n0) < 0.0:
				nn = -nn
			var u0 := Vector2(w * float(i) / nx, h * float(j) / ny)
			var u1 := Vector2(w * float(i + 1) / nx, h * float(j + 1) / ny)
			tri(key, p00, p10, p11, nn, nn, nn, u0, Vector2(u1.x, u0.y), u1)
			tri(key, p00, p11, p01, nn, nn, nn, u0, u1, Vector2(u0.x, u1.y))


## Axis-aligned box (in the current `xf`), flat faces. `skip` = faces not built ("-x","+x","-y","+y","-z","+z").
func box(key: String, center: Vector3, size: Vector3, skip: PackedStringArray = PackedStringArray()) -> void:
	var h: Vector3 = size * 0.5
	var c: Vector3 = center
	var faces: Array = [
		["+x", Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)],
		["-x", Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)],
		["+y", Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, -1)],
		["-y", Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1)],
		["+z", Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0)],
		["-z", Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)],
	]
	for f in faces:
		if String(f[0]) in skip:
			continue
		var n: Vector3 = f[1]
		var u: Vector3 = f[2]
		var v: Vector3 = f[3]
		var fc: Vector3 = c + n * absf(n.dot(h))
		var eu: Vector3 = u * absf(u.dot(h))
		var ev: Vector3 = v * absf(v.dot(h))
		quad(key, fc - eu - ev, fc + eu - ev, fc + eu + ev, fc - eu + ev)


## Smooth tube through `pts` with a radius per point (parallel-transport frames, no twist). `closed` = ring
## (steering rim, gauge bezels). `caps` = round-ish end caps (fingers). `flat` = ellipse ratio (y radius / x radius).
func tube(key: String, pts: PackedVector3Array, radii: PackedFloat32Array, sides: int = 10, closed: bool = false,
		caps: bool = false, flat: float = 1.0, up_hint: Vector3 = Vector3.UP) -> void:
	var n: int = pts.size()
	if n < 2:
		return
	var tans: Array[Vector3] = []
	for i in n:
		var a: Vector3 = pts[(i - 1 + n) % n] if (closed or i > 0) else pts[i]
		var b: Vector3 = pts[(i + 1) % n] if (closed or i < n - 1) else pts[i]
		var t: Vector3 = (b - a)
		tans.append(t.normalized() if t.length() > 1e-6 else Vector3.FORWARD)
	var nrm: Vector3 = up_hint
	if absf(nrm.dot(tans[0])) > 0.95:
		nrm = Vector3.RIGHT if absf(tans[0].x) < 0.9 else Vector3.FORWARD
	nrm = (nrm - tans[0] * nrm.dot(tans[0])).normalized()
	var frames: Array = []
	for i in n:
		if i > 0:
			var axis: Vector3 = tans[i - 1].cross(tans[i])
			if axis.length() > 1e-6:
				nrm = nrm.rotated(axis.normalized(), tans[i - 1].angle_to(tans[i]))
			nrm = (nrm - tans[i] * nrm.dot(tans[i])).normalized()
		frames.append([nrm, tans[i].cross(nrm).normalized()])
	var dist: Array[float] = [0.0]
	for i in range(1, n):
		dist.append(dist[i - 1] + pts[i].distance_to(pts[i - 1]))
	var rings: Array = []
	for i in n:
		var ring: Array = []
		var fn: Vector3 = frames[i][0]
		var fb: Vector3 = frames[i][1]
		var r: float = radii[mini(i, radii.size() - 1)]
		for s in sides + 1:
			var ang: float = TAU * float(s) / float(sides)
			var dir: Vector3 = fn * cos(ang) + fb * sin(ang) * flat
			var nd: Vector3 = (fn * cos(ang) * flat + fb * sin(ang)).normalized()
			ring.append([pts[i] + dir * r, nd, Vector2(float(s) / float(sides) * TAU * r, dist[i])])
		rings.append(ring)
	var segs: int = n if closed else n - 1
	for i in segs:
		var r0: Array = rings[i]
		var r1: Array = rings[(i + 1) % n]
		for s in sides:
			var a: Array = r0[s]
			var b: Array = r0[s + 1]
			var c: Array = r1[s + 1]
			var d: Array = r1[s]
			tri(key, a[0], b[0], c[0], a[1], b[1], c[1], a[2], b[2], c[2])
			tri(key, a[0], c[0], d[0], a[1], c[1], d[1], a[2], c[2], d[2])
	if caps and not closed:
		_cap(key, pts[0], -tans[0], rings[0], radii[0])
		_cap(key, pts[n - 1], tans[n - 1], rings[n - 1], radii[radii.size() - 1])


func _cap(key: String, c: Vector3, out: Vector3, ring: Array, r: float) -> void:
	var tip: Vector3 = c + out * r * 0.7
	for s in ring.size() - 1:
		var a: Array = ring[s]
		var b: Array = ring[s + 1]
		var mid_a: Vector3 = ((a[0] as Vector3) - c) * 0.72 + c + out * r * 0.45
		var mid_b: Vector3 = ((b[0] as Vector3) - c) * 0.72 + c + out * r * 0.45
		var na: Vector3 = ((a[1] as Vector3) + out).normalized()
		var nb: Vector3 = ((b[1] as Vector3) + out).normalized()
		if out.dot((b[0] as Vector3 - c).cross(a[0] as Vector3 - c)) > 0.0:
			tri(key, a[0], mid_a, mid_b, a[1], na, nb)
			tri(key, a[0], mid_b, b[0], a[1], nb, b[1])
			tri(key, mid_a, tip, mid_b, na, out, nb)
		else:
			tri(key, a[0], mid_b, mid_a, a[1], nb, na)
			tri(key, a[0], b[0], mid_b, a[1], b[1], nb)
			tri(key, mid_a, mid_b, tip, na, nb, out)


## Ellipsoid (rings x segs).
func ellipsoid(key: String, c: Vector3, r: Vector3, rings: int = 8, segs: int = 12) -> void:
	for j in rings:
		var v0: float = PI * float(j) / rings
		var v1: float = PI * float(j + 1) / rings
		for i in segs:
			var u0: float = TAU * float(i) / segs
			var u1: float = TAU * float(i + 1) / segs
			var p: Array = []
			for uv in [Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1)]:
				var s := Vector3(sin(uv.y) * cos(uv.x), cos(uv.y), sin(uv.y) * sin(uv.x))
				p.append([c + s * r, Vector3(s.x / r.x, s.y / r.y, s.z / r.z).normalized(), Vector2(uv.x * r.x, uv.y * r.y)])
			tri(key, p[0][0], p[2][0], p[1][0], p[0][1], p[2][1], p[1][1], p[0][2], p[2][2], p[1][2])
			tri(key, p[0][0], p[3][0], p[2][0], p[0][1], p[3][1], p[2][1], p[0][2], p[3][2], p[2][2])


## Side profile `prof` (Vector2(z, y), counter-clockwise seen from +x) extruded from x0 to x1, with end caps.
## Flat-shaded along the profile edges (`smooth` = average the normals of neighbour edges: rounded dashboards).
func extrude(key: String, prof: PackedVector2Array, x0: float, x1: float, smooth: bool = true, caps: bool = true) -> void:
	var n: int = prof.size()
	var area: float = 0.0
	for i in n:
		area += prof[i].x * prof[(i + 1) % n].y - prof[(i + 1) % n].x * prof[i].y
	var flip: float = 1.0 if area > 0.0 else -1.0      # outward normals for either winding (z right, y up)
	var en: Array[Vector3] = []
	for i in n:
		var a: Vector2 = prof[i]
		var b: Vector2 = prof[(i + 1) % n]
		var e: Vector2 = b - a
		en.append(Vector3(0.0, -e.x, e.y).normalized() * flip)
	var acc: float = 0.0
	for i in n:
		var a: Vector2 = prof[i]
		var b: Vector2 = prof[(i + 1) % n]
		var na: Vector3 = en[i]
		var nb: Vector3 = en[i]
		if smooth:
			var pa: Vector3 = en[(i - 1 + n) % n]
			var pb: Vector3 = en[(i + 1) % n]
			if pa.dot(en[i]) > 0.5:
				na = (pa + en[i]).normalized()
			if pb.dot(en[i]) > 0.5:
				nb = (pb + en[i]).normalized()
		var l: float = a.distance_to(b)
		var A := Vector3(x0, a.y, a.x)
		var B := Vector3(x0, b.y, b.x)
		var C := Vector3(x1, b.y, b.x)
		var D := Vector3(x1, a.y, a.x)
		var w: float = x1 - x0
		tri(key, A, D, C, na, na, nb, Vector2(0, acc), Vector2(w, acc), Vector2(w, acc + l))
		tri(key, A, C, B, na, nb, nb, Vector2(0, acc), Vector2(w, acc + l), Vector2(0, acc + l))
		acc += l
	if caps:
		var idx: PackedInt32Array = Geometry2D.triangulate_polygon(prof)
		for k in range(0, idx.size(), 3):
			for side in [[x0, Vector3(-1, 0, 0)], [x1, Vector3(1, 0, 0)]]:
				var x: float = side[0]
				var nn: Vector3 = side[1]
				var p0 := Vector3(x, prof[idx[k]].y, prof[idx[k]].x)
				var p1 := Vector3(x, prof[idx[k + 1]].y, prof[idx[k + 1]].x)
				var p2 := Vector3(x, prof[idx[k + 2]].y, prof[idx[k + 2]].x)
				var face: Vector3 = (p1 - p0).cross(p2 - p0)
				if face.dot(nn) >= 0.0:
					tri(key, p0, p1, p2, nn, nn, nn, Vector2(p0.z, p0.y), Vector2(p1.z, p1.y), Vector2(p2.z, p2.y))
				else:
					tri(key, p0, p2, p1, nn, nn, nn, Vector2(p0.z, p0.y), Vector2(p2.z, p2.y), Vector2(p1.z, p1.y))


## Cut crystal (a double pyramid with `facets` sides): chandelier drops, the gear knob.
func crystal(key: String, c: Vector3, r: float, h_top: float, h_bot: float, facets: int = 6) -> void:
	var top: Vector3 = c + Vector3.UP * h_top
	var bot: Vector3 = c - Vector3.UP * h_bot
	for i in facets:
		var a0: float = TAU * float(i) / facets
		var a1: float = TAU * float(i + 1) / facets
		var p0: Vector3 = c + Vector3(cos(a0), 0.0, sin(a0)) * r
		var p1: Vector3 = c + Vector3(cos(a1), 0.0, sin(a1)) * r
		var nt: Vector3 = (p1 - p0).cross(top - p0).normalized()
		if nt.dot(p0 - c) < 0.0:
			nt = -nt
		var nb: Vector3 = (bot - p0).cross(p1 - p0).normalized()
		if nb.dot(p0 - c) < 0.0:
			nb = -nb
		tri(key, p0, top, p1, nt, nt, nt, Vector2(0, 0), Vector2(0.5, 1), Vector2(1, 0))
		tri(key, p0, p1, bot, nb, nb, nb, Vector2(0, 0), Vector2(1, 0), Vector2(0.5, -1))


## One ArrayMesh with a surface per key (in `order` if given, else in creation order). Empty keys are skipped.
## Returns [mesh, keys of the surfaces].
func commit(order: Array[String] = []) -> Array:
	var mesh := ArrayMesh.new()
	var used: Array[String] = []
	var ks: Array[String] = order if not order.is_empty() else _order
	for k in ks:
		if not _st.has(k):
			continue
		var st: SurfaceTool = _st[k]
		st.commit(mesh)
		used.append(k)
	return [mesh, used]
