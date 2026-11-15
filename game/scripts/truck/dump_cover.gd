class_name DumpCover
extends RefCounted
## T-283 (T-272 etapa 8, D1 do Marco): cacamba TAPADA = lona preta esticada por cima da cacamba, com o rolo da lona
## enrolada na frente, abas caindo nos lados e atras e cintas atravessadas. So visual (carga e contratos iguais). Peca
## gratis "Lona da cacamba" (lugar `dump_cover`, so na cacamba): instalada = tapada, sem ela = aberta. Feita no jogo pela
## caixa da cacamba medida (encaixe `dump_cover.bed`).

const FIT := "dump_cover"
const LIFT: float = 0.015            # m: lona acima do topo da cacamba
const SAG: float = 0.05              # m: barriga no meio (entre as bordas)
const DROP: float = 0.14             # m: aba que cai nos lados e atras
const OVER: float = 0.03             # m: a lona passa isto da borda
const ROLL_R: float = 0.11           # m: rolo da lona na frente
const STRAPS: int = 4


static func handles(entry: Dictionary) -> bool:
	return String(entry.get("fit", "")) == FIT


static func attach(model: Node3D, d: PartDef) -> Node3D:
	var mount: Node = model.find_child("SOCKET_dump_cover", true, false)
	if mount == null:
		return null
	var bed: Dictionary = TruckSockets.socket(mount.get_meta("sockets", {}), "dump_cover").get("bed", {})
	if bed.is_empty():
		return null
	var node: Node3D = build(bed)
	node.name = "acc_%s_R" % String(d.id)
	mount.add_child(node)
	node.position = -(mount as Node3D).position        # (a malha e feita no espaco do modelo)
	return node


## Malha da lona (espaco do modelo) a partir da caixa da cacamba {half_w, top_y, front_z, rear_z}.
static func build(bed: Dictionary) -> Node3D:
	var hw: float = float(bed["half_w"]) + OVER
	var top: float = float(bed["top_y"]) + LIFT
	var z0: float = float(bed["front_z"]) + ROLL_R * 1.6
	var z1: float = float(bed["rear_z"]) + OVER
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx: int = 8
	var nz: int = maxi(4, int((z1 - z0) / 0.5))
	var h := func(x: float, z: float) -> float:
		var fx: float = 1.0 - pow(x / hw, 2.0)
		var fz: float = clampf((z - z0) / 0.4, 0.0, 1.0) * clampf((z1 - z) / 0.4, 0.0, 1.0)
		return top - SAG * fx * fz
	for i in nx:
		for k in nz:
			var xa: float = lerpf(-hw, hw, float(i) / nx)
			var xb: float = lerpf(-hw, hw, float(i + 1) / nx)
			var za: float = lerpf(z0, z1, float(k) / nz)
			var zb: float = lerpf(z0, z1, float(k + 1) / nz)
			_quad(st, Vector3(xa, h.call(xa, za), za), Vector3(xb, h.call(xb, za), za), Vector3(xb, h.call(xb, zb), zb),
					Vector3(xa, h.call(xa, zb), zb), Vector3.UP)
	for sx in [-1.0, 1.0]:                            # abas dos lados
		var x: float = hw * sx
		_quad(st, Vector3(x, top, z0), Vector3(x, top, z1), Vector3(x, top - DROP, z1), Vector3(x, top - DROP, z0), Vector3(sx, 0, 0))
	_quad(st, Vector3(-hw, top, z1), Vector3(hw, top, z1), Vector3(hw, top - DROP, z1), Vector3(-hw, top - DROP, z1), Vector3.BACK)
	var seg: int = 14                                 # rolo da lona enrolada (cilindro deitado de lado a lado)
	var cz: float = z0 - ROLL_R * 0.6
	var cy: float = top + ROLL_R * 0.55
	for s in seg:
		var a0: float = TAU * s / seg
		var a1: float = TAU * (s + 1) / seg
		var p0 := Vector3(0, cy + sin(a0) * ROLL_R, cz + cos(a0) * ROLL_R)
		var p1 := Vector3(0, cy + sin(a1) * ROLL_R, cz + cos(a1) * ROLL_R)
		var nn := Vector3(0, sin((a0 + a1) * 0.5), cos((a0 + a1) * 0.5))
		_quad(st, Vector3(-hw, p0.y, p0.z), Vector3(hw, p0.y, p0.z), Vector3(hw, p1.y, p1.z), Vector3(-hw, p1.y, p1.z), nn)
	var tarp_mesh: ArrayMesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.resource_name = "tarp_black"
	mat.albedo_color = Color(0.035, 0.037, 0.042)
	mat.roughness = 0.92
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	tarp_mesh.surface_set_material(0, mat)
	var st2 := SurfaceTool.new()                     # cintas atravessadas (por cima da lona)
	st2.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in STRAPS:
		var z: float = lerpf(z0 + 0.4, z1 - 0.4, float(k) / maxf(STRAPS - 1, 1))
		for i in nx:
			var xa: float = lerpf(-hw, hw, float(i) / nx)
			var xb: float = lerpf(-hw, hw, float(i + 1) / nx)
			_quad(st2, Vector3(xa, h.call(xa, z - 0.03) + 0.006, z - 0.03), Vector3(xb, h.call(xb, z - 0.03) + 0.006, z - 0.03),
					Vector3(xb, h.call(xb, z + 0.03) + 0.006, z + 0.03), Vector3(xa, h.call(xa, z + 0.03) + 0.006, z + 0.03), Vector3.UP)
		for sx in [-1.0, 1.0]:
			var x: float = (hw + 0.006) * sx
			_quad(st2, Vector3(x, top, z - 0.03), Vector3(x, top, z + 0.03), Vector3(x, top - DROP - 0.02, z + 0.03),
					Vector3(x, top - DROP - 0.02, z - 0.03), Vector3(sx, 0, 0))
	var strap_mesh: ArrayMesh = st2.commit()
	var m2 := StandardMaterial3D.new()
	m2.resource_name = "plastic_black"
	m2.albedo_color = Color(0.16, 0.16, 0.17)
	m2.roughness = 0.7
	m2.cull_mode = BaseMaterial3D.CULL_DISABLED
	strap_mesh.surface_set_material(0, m2)
	var node := Node3D.new()
	for pair in [["tarp", tarp_mesh], ["straps", strap_mesh]]:
		var mi := MeshInstance3D.new()
		mi.name = String(pair[0])
		mi.mesh = pair[1]
		node.add_child(mi)
	node.set_meta("paint", true)                      # (lona: nao amassa nem cai)
	node.set_meta("dump_cover", true)
	node.set_meta("tarp_top_z", Vector2(z0, z1))      # T-398: trecho do teto da lona (sem o rolo) para a estampa (TarpSkin)
	return node


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3) -> void:
	# T-408: a ordem dos vertices segue a normal (o rolo, a aba e as cintas do lado direito vinham ao contrario: com
	# CULL_DISABLED o jogo via a face "de tras" e invertia a luz, rolo escuro de dia)
	var order: Array = [a, b, c, a, c, d]
	if PartOverlap.outward(a, b, c).dot(n) < 0.0:
		order = [a, c, b, a, d, c]
	for v in order:
		st.set_normal(n)
		st.add_vertex(v)
