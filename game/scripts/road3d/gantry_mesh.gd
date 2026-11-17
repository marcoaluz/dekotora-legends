class_name GantryMesh
extends RefCounted
## T-446: geometry builder of the finish gantry (FinishGantry). One builder = one ArrayMesh = one draw call. Local
## coordinates: X to the right of the arriving driver, Y up, +Z toward the driver (the line is at Z = 0).
## Vertex data read by FinishGantryLook:
## - structure: COLOR = base colour, UV.x = material (CHROME / LACQUER / MATTE), UV2.x = cloth wave weight (0 = rigid),
##   UV2.y = wave phase offset;
## - lights: COLOR = lamp colour, UV.x = phase (bulb index along its row), UV.y = kind (BULB chase / NEON steady / FLAT).

const CHROME: float = 0.0
const LACQUER: float = 1.0
const MATTE: float = 2.0
const BULB: float = 0.0
const NEON: float = 1.0
const FLAT: float = 2.0

var verts := PackedVector3Array()
var norms := PackedVector3Array()
var cols := PackedColorArray()
var uvs := PackedVector2Array()
var uv2s := PackedVector2Array()


func tri_count() -> int:
	return verts.size() / 3


func commit() -> ArrayMesh:
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_TEX_UV2] = uv2s
	var m := ArrayMesh.new()
	if not verts.is_empty():
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


## Triangle a-b-c facing `face` (winding fixed here: Godot's front face is clockwise seen from the front).
func tri(a: Vector3, b: Vector3, c: Vector3, face: Vector3, col: Color, t: Vector2, na: Vector3 = Vector3.ZERO,
		nb: Vector3 = Vector3.ZERO, nc: Vector3 = Vector3.ZERO, w: Vector3 = Vector3.ZERO, ph: float = 0.0) -> void:
	if na == Vector3.ZERO:
		na = face
		nb = face
		nc = face
	if (b - a).cross(c - a).dot(face) > 0.0:
		_v(a, na, col, t, w.x, ph)
		_v(c, nc, col, t, w.z, ph)
		_v(b, nb, col, t, w.y, ph)
	else:
		_v(a, na, col, t, w.x, ph)
		_v(b, nb, col, t, w.y, ph)
		_v(c, nc, col, t, w.z, ph)


func _v(p: Vector3, nn: Vector3, col: Color, t: Vector2, w: float, ph: float) -> void:
	verts.append(p)
	norms.append(nn)
	cols.append(col.srgb_to_linear())          # custom shaders read COLOR as linear
	uvs.append(t)
	uv2s.append(Vector2(w, ph))


## Quad a-b-c-d (in order around the edge) facing `face`.
func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, face: Vector3, col: Color, t: Vector2) -> void:
	tri(a, b, c, face, col, t)
	tri(a, c, d, face, col, t)


## Axis-aligned box (centre, size). `faces` = bitmask of faces to keep (1 +X, 2 -X, 4 +Y, 8 -Y, 16 +Z, 32 -Z).
func box(c: Vector3, s: Vector3, col: Color, mat: float, faces: int = 63) -> void:
	box_t(c, s, col, Vector2(mat, 0.0), faces)


func box_t(c: Vector3, s: Vector3, col: Color, t: Vector2, faces: int = 63) -> void:
	var h: Vector3 = s * 0.5
	for i in 6:
		if faces & (1 << i) == 0:
			continue
		var ax: int = i / 2
		var sg: float = 1.0 if i % 2 == 0 else -1.0
		var nn := Vector3.ZERO
		nn[ax] = sg
		var u := Vector3.ZERO
		var w := Vector3.ZERO
		u[(ax + 1) % 3] = h[(ax + 1) % 3]
		w[(ax + 2) % 3] = h[(ax + 2) % 3]
		var o: Vector3 = c + nn * h[ax]
		quad(o - u - w, o + u - w, o + u + w, o - u + w, nn, col, t)


## Square-section bar from a to b (`th` = side), 4 faces, no caps: bracing of the truss.
func bar(a: Vector3, b: Vector3, th: float, col: Color, mat: float) -> void:
	var d: Vector3 = (b - a).normalized()
	var ref: Vector3 = Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT
	var u: Vector3 = d.cross(ref).normalized() * th * 0.5
	var w: Vector3 = d.cross(u).normalized() * th * 0.5
	var t := Vector2(mat, 0.0)
	for e in [[u, w], [w, -u], [-u, -w], [-w, u]]:
		var p: Vector3 = e[0]
		var q: Vector3 = e[1]
		var nn: Vector3 = (p + q).normalized()
		quad(a + p, b + p, b + q, a + q, nn, col, t)


## Round tube from a to b with smooth normals (chrome posts of the truss), no caps.
func tube(a: Vector3, b: Vector3, r: float, sides: int, col: Color, mat: float) -> void:
	var d: Vector3 = (b - a).normalized()
	var ref: Vector3 = Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT
	var u: Vector3 = d.cross(ref).normalized()
	var w: Vector3 = d.cross(u).normalized()
	var t := Vector2(mat, 0.0)
	for i in sides:
		var a0: float = TAU * float(i) / float(sides)
		var a1: float = TAU * float(i + 1) / float(sides)
		var n0: Vector3 = u * cos(a0) + w * sin(a0)
		var n1: Vector3 = u * cos(a1) + w * sin(a1)
		var face: Vector3 = (n0 + n1).normalized()
		tri(a + n0 * r, b + n0 * r, b + n1 * r, face, col, t, n0, n0, n1)
		tri(a + n0 * r, b + n1 * r, a + n1 * r, face, col, t, n0, n1, n1)


## Cloth in the XY plane (flag, banner): `o` = top-left corner, `size` = (width, height) hanging down, cells nx x ny,
## colour per cell from `paint(ix, iy) -> Color`; the wave weight grows from the fixed edge (`fixed` = "left" or "top").
func cloth(o: Vector3, size: Vector2, nx: int, ny: int, paint: Callable, fixed: String, ph: float) -> void:
	for iy in ny:
		for ix in nx:
			var x0: float = size.x * float(ix) / float(nx)
			var x1: float = size.x * float(ix + 1) / float(nx)
			var y0: float = -size.y * float(iy) / float(ny)
			var y1: float = -size.y * float(iy + 1) / float(ny)
			var col: Color = paint.call(ix, iy)
			var a: Vector3 = o + Vector3(x0, y0, 0.0)
			var b: Vector3 = o + Vector3(x1, y0, 0.0)
			var c: Vector3 = o + Vector3(x1, y1, 0.0)
			var d: Vector3 = o + Vector3(x0, y1, 0.0)
			var wa: float = _wave_w(x0, y0, size, fixed)
			var wb: float = _wave_w(x1, y0, size, fixed)
			var wc: float = _wave_w(x1, y1, size, fixed)
			var wd: float = _wave_w(x0, y1, size, fixed)
			var t := Vector2(MATTE, 0.0)
			tri(a, b, c, Vector3.BACK, col, t, Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3(wa, wb, wc), ph)
			tri(a, c, d, Vector3.BACK, col, t, Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3(wa, wc, wd), ph)


static func _wave_w(x: float, y: float, size: Vector2, fixed: String) -> float:
	if fixed == "left":
		return pow(x / size.x, 1.3)
	if fixed == "right":
		return pow(1.0 - x / size.x, 1.3)
	return pow(-y / size.y, 1.3)


## Lamp: small octahedron (8 triangles) of radius r. `phase` = index along the chase row.
func bulb(p: Vector3, r: float, col: Color, phase: float, kind: float = BULB) -> void:
	var t := Vector2(phase, kind)
	var px: Vector3 = Vector3(r, 0, 0)
	var py: Vector3 = Vector3(0, r, 0)
	var pz: Vector3 = Vector3(0, 0, r)
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				tri(p + px * sx, p + py * sy, p + pz * sz, Vector3(sx, sy, sz).normalized(), col, t)


## Glowing strip (neon tube / LED bar / lit checker square) as a box in the lights mesh.
func strip(c: Vector3, s: Vector3, col: Color, phase: float, kind: float, faces: int = 63) -> void:
	box_t(c, s, col, Vector2(phase, kind), faces)


## Bulbs along the rectangle (x0..x1, y0..y1) at depth z, every `step` m; returns the next phase.
func bulb_frame(x0: float, x1: float, y0: float, y1: float, z: float, step: float, r: float, col: Color, phase: float) -> float:
	var pts: Array[Vector3] = []
	var corners: Array[Vector3] = [Vector3(x0, y0, z), Vector3(x1, y0, z), Vector3(x1, y1, z), Vector3(x0, y1, z)]
	for k in 4:
		var a: Vector3 = corners[k]
		var b: Vector3 = corners[(k + 1) % 4]
		var n: int = maxi(1, roundi(a.distance_to(b) / step))
		for i in n:
			pts.append(a.lerp(b, float(i) / float(n)))
	for p in pts:
		bulb(p, r, col, phase)
		phase += 1.0
	return phase
