extends TestCase
## T-373 (auditoria das pecas, parte 1): medida pura de interpenetracao (PartOverlap) e conferencias de malha
## (MeshAudit) com formas conhecidas. A Parte 2 usa as mesmas funcoes para reprovar sobreposicao invalida.


static func _box(size: Vector3, at: Vector3) -> PackedVector3Array:
	var bm := BoxMesh.new()
	bm.size = size
	var f: PackedVector3Array = bm.get_faces()
	for i in f.size():
		f[i] += at
	return f


static func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> PackedVector3Array:
	return PackedVector3Array([a, b, c, a, c, d])


func test_outward_normals_follow_godot_winding() -> void:
	var s: PartOverlap.Solid = PartOverlap.make_solid(_box(Vector3.ONE * 2.0, Vector3.ZERO))
	var up: int = 0
	for i in s.normals.size():
		var cen: Vector3 = (s.faces[i * 3] + s.faces[i * 3 + 1] + s.faces[i * 3 + 2]) / 3.0
		check(s.normals[i].dot(cen) > 0.0, "normal %d aponta para fora" % i)
		if s.normals[i].is_equal_approx(Vector3.UP):
			up += 1
	check_eq(up, 2, "2 triangulos no topo com normal +Y")
	check(PartOverlap.is_inside(PartOverlap.votes(s, Vector3.ZERO)), "centro dentro")
	check(not PartOverlap.is_inside(PartOverlap.votes(s, Vector3(0, 1.5, 0))), "acima fora")


func test_sunk_box_is_reported_with_depth() -> void:
	var cab: PartOverlap.Solid = PartOverlap.make_solid(_box(Vector3(2, 2, 2), Vector3.ZERO))
	var part: PackedVector3Array = _box(Vector3(0.5, 0.5, 0.5), Vector3(0, 1.25 - 0.10, 0))   # 10 cm dentro do topo
	var r: Dictionary = PartOverlap.against(part, cab)
	check_eq(r["verdict"], "enterrada", "10 cm dentro = enterrada")
	check_near(float(r["depth_max"]), 0.10, 0.011, "profundidade ~10 cm (%.3f)" % float(r["depth_max"]))


func test_touching_and_slightly_embedded_are_not_sunk() -> void:
	var cab: PartOverlap.Solid = PartOverlap.make_solid(_box(Vector3(2, 2, 2), Vector3.ZERO))
	var touch: Dictionary = PartOverlap.against(_box(Vector3(0.5, 0.5, 0.5), Vector3(0, 1.25, 0)), cab)
	check(touch["verdict"] in ["ok", "encosta"], "encostada no topo: %s" % touch["verdict"])
	check(float(touch["gap"]) <= PartOverlap.CONTACT, "sem folga")
	var light: Dictionary = PartOverlap.against(_box(Vector3(0.5, 0.5, 0.5), Vector3(0, 1.25 - 0.01, 0)), cab)
	check_eq(light["verdict"], "encosta", "1 cm dentro = encosta (fixacao)")


func test_floating_part_has_gap() -> void:
	var cab: PartOverlap.Solid = PartOverlap.make_solid(_box(Vector3(2, 2, 2), Vector3.ZERO))
	var r: Dictionary = PartOverlap.against(_box(Vector3(0.5, 0.5, 0.5), Vector3(0, 1.25 + 0.03, 0)), cab)
	check_eq(r["verdict"], "solta", "3 cm acima = solta no ar")
	check_near(float(r["gap"]), 0.03, 0.002, "folga 3 cm (%.3f)" % float(r["gap"]))
	var far: Dictionary = PartOverlap.against(_box(Vector3(0.5, 0.5, 0.5), Vector3(0, 5, 0)), cab)
	check_eq(far["verdict"], "solta", "longe = solta")


func test_thin_plates_crossing_are_caught() -> void:
	var a: PackedVector3Array = _quad(Vector3(-1, 0, -1), Vector3(1, 0, -1), Vector3(1, 0, 1), Vector3(-1, 0, 1))
	var b: PackedVector3Array = _quad(Vector3(-1, -0.5, 0), Vector3(-1, 0.5, 0), Vector3(1, 0.5, 0), Vector3(1, -0.5, 0))
	var r: Dictionary = PartOverlap.pair(a, b)
	check(int(r["cross_edges"]) >= 1, "chapas em X se cruzam (%d arestas)" % int(r["cross_edges"]))
	var c: PackedVector3Array = _quad(Vector3(-1, 0.3, 0), Vector3(-1, 0.8, 0), Vector3(1, 0.8, 0), Vector3(1, 0.3, 0))
	check_eq(int(PartOverlap.pair(a, c)["cross_edges"]), 0, "chapa acima nao cruza")
	check_eq(PartOverlap.pair(_box(Vector3.ONE, Vector3.ZERO), _box(Vector3.ONE, Vector3(5, 0, 0)))["verdict"], "longe", "longe")


func test_pair_of_overlapping_boxes() -> void:
	var r: Dictionary = PartOverlap.pair(_box(Vector3.ONE, Vector3.ZERO), _box(Vector3.ONE, Vector3(0.8, 0, 0)))
	check_eq(r["verdict"], "enterrada", "20 cm de sobreposicao")
	var t: Dictionary = PartOverlap.pair(_box(Vector3.ONE, Vector3.ZERO), _box(Vector3.ONE, Vector3(1.0, 0, 0)))
	check(t["verdict"] in ["ok", "encosta"], "lado a lado: %s" % t["verdict"])


func test_faces_of_handles_mirror_and_lod() -> void:
	var root := Node3D.new()
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3.ONE * 2.0
	mi.mesh = bm
	mi.scale = Vector3(-1, 1, 1)                  # lado esquerdo espelhado
	root.add_child(mi)
	var lod := MeshInstance3D.new()
	lod.mesh = bm
	lod.visibility_range_begin = 30.0
	root.add_child(lod)
	var f: PackedVector3Array = PartOverlap.faces_of([root], root)
	check_eq(f.size(), bm.get_faces().size(), "LOD fica de fora")
	var s: PartOverlap.Solid = PartOverlap.make_solid(f)
	for i in s.normals.size():
		var cen: Vector3 = (s.faces[i * 3] + s.faces[i * 3 + 1] + s.faces[i * 3 + 2]) / 3.0
		check(s.normals[i].dot(cen) > 0.0, "espelhada: normal %d continua para fora" % i)
	var skipped: PackedVector3Array = PartOverlap.faces_of([root], root, func(n: Node) -> bool: return n == mi)
	check(skipped.is_empty(), "skip tira o no")
	root.free()


static func _mesh_from(tris: Array, mat_names: Array) -> ArrayMesh:
	var am := ArrayMesh.new()
	for k in tris.size():
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for t in tris[k]:
			st.set_normal(t[1])
			st.add_vertex(t[0])
		st.commit(am)
		var m := StandardMaterial3D.new()
		m.resource_name = String(mat_names[k])
		am.surface_set_material(k, m)
	return am


func test_mesh_audit_flipped_coplanar_and_materials() -> void:
	# quad no chao com frente para cima (horario visto de cima) e normal +Y; segundo quad igual com normal -Y (virado)
	var good: Array = [[Vector3(0, 0, 0), Vector3.UP], [Vector3(1, 0, 0), Vector3.UP], [Vector3(1, 0, 1), Vector3.UP]]
	var up: Vector3 = PartOverlap.outward(good[0][0], good[1][0], good[2][0])
	if up.y < 0.0:                                   # (garante o sentido do Godot)
		good = [good[0], good[2], good[1]]
	var bad: Array = []
	for g in good:
		bad.append([g[0] + Vector3(3, 0, 0), Vector3.DOWN])
	var same_plane: Array = []
	for g in good:
		same_plane.append([g[0] + Vector3(0, 0.0005, 0), Vector3.UP])
	var mesh: ArrayMesh = _mesh_from([good, bad, same_plane], ["chrome", "chrome.001", "lamp_red"])
	var list: Array = MeshAudit.tris(mesh)
	check_eq(list.size(), 3, "3 triangulos")
	var w: Dictionary = MeshAudit.winding(list)
	check_eq(int(w["flipped"]), 1, "1 triangulo virado")
	var cp: Dictionary = MeshAudit.coplanar(list)
	check_eq(int(cp["mixed"]), 1, "faces no mesmo plano com materiais diferentes = z-fighting")
	var mats: Dictionary = MeshAudit.materials(mesh)
	check_eq((mats["blender_copy"] as Array).size(), 1, "material copia .001")
	check_eq(int(mats["empty"]), 0, "nenhuma superficie sem material")
