class_name BoxBatch
extends RefCounted
## T-494: many coloured boxes of a static prop drawn as ONE mesh with at most 4 surfaces (= 4 draw calls, the phone
## counts draw calls): SOLID (lit, colour per vertex), LIT (unshaded, the colour as it is: backlit posters, a lit wall,
## paper), GLOW (unshaded and HDR x GLOW_GAIN: neon tubes, lamps; the glow of the scene picks it up) and GLASS
## (transparent). No texture. Usage: `var b := BoxBatch.new(); b.add(BoxBatch.SOLID, size, centre, colour); b.mesh()`.

enum { SOLID, LIT, GLOW, GLASS }

const GLOW_GAIN: float = 3.0
const GLASS_ALPHA: float = 0.14

var _boxes: Array = [[], [], [], []]       # per kind: [AABB, Color]


func add(kind: int, size: Vector3, centre: Vector3, col: Color) -> void:
	(_boxes[kind] as Array).append([AABB(centre - size * 0.5, size), col])


func count() -> int:
	var n: int = 0
	for k in _boxes:
		n += (k as Array).size()
	return n


## The mesh (empty kinds add no surface).
func mesh() -> ArrayMesh:
	var am := ArrayMesh.new()
	for kind in 4:
		var list: Array = _boxes[kind]
		if list.is_empty():
			continue
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for b in list:
			_box(st, b[0], b[1])
		st.commit(am)
		am.surface_set_material(am.get_surface_count() - 1, material(kind))
	return am


static func material(kind: int) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.6
	match kind:
		LIT:
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		GLOW:
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.albedo_color = Color(GLOW_GAIN, GLOW_GAIN, GLOW_GAIN)
		GLASS:
			m.albedo_color = Color(1, 1, 1, GLASS_ALPHA)
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.roughness = 0.05
			m.metallic_specular = 0.9
	return m


## 6 faces, 2 triangles each, outward normals, the colour on every vertex.
static func _box(st: SurfaceTool, bb: AABB, col: Color) -> void:
	var a: Vector3 = bb.position
	var b: Vector3 = bb.end
	var faces: Array = [
		[Vector3.RIGHT, [Vector3(b.x, a.y, b.z), Vector3(b.x, a.y, a.z), Vector3(b.x, b.y, a.z), Vector3(b.x, b.y, b.z)]],
		[Vector3.LEFT, [Vector3(a.x, a.y, a.z), Vector3(a.x, a.y, b.z), Vector3(a.x, b.y, b.z), Vector3(a.x, b.y, a.z)]],
		[Vector3.UP, [Vector3(a.x, b.y, b.z), Vector3(b.x, b.y, b.z), Vector3(b.x, b.y, a.z), Vector3(a.x, b.y, a.z)]],
		[Vector3.DOWN, [Vector3(a.x, a.y, a.z), Vector3(b.x, a.y, a.z), Vector3(b.x, a.y, b.z), Vector3(a.x, a.y, b.z)]],
		[Vector3.BACK, [Vector3(a.x, a.y, b.z), Vector3(b.x, a.y, b.z), Vector3(b.x, b.y, b.z), Vector3(a.x, b.y, b.z)]],
		[Vector3.FORWARD, [Vector3(b.x, a.y, a.z), Vector3(a.x, a.y, a.z), Vector3(a.x, b.y, a.z), Vector3(b.x, b.y, a.z)]],
	]
	for f in faces:
		var nrm: Vector3 = f[0]
		var q: Array = f[1]
		for i in [0, 2, 1, 0, 3, 2]:                    # clockwise seen from outside = front face in Godot
			st.set_color(col)
			st.set_normal(nrm)
			st.add_vertex(q[i])
