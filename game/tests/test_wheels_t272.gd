extends TestCase
## T-272 etapa 5: rodas sem deformar girando. A sonda tools_dev/probe_wheels_t272.gd mediu as 55 combinacoes: o pneu de
## fabrica sempre girou rigido (base ortonormal, pivo no centro), mas as calotas/rodas da loja (1) giravam em ORBITA
## nas rodas de tras dos caminhoes montados pelo kit com a carga esticada (o ponto MOUNT_WHEEL_* esticava junto com a
## carga: ate 0,21 m fora do eixo na cacamba com a cabine curta) e (2) os aros tirados de modelos de terceiros eram
## ovais e tortos (JAC ±9 mm e 1,3°; Fumi 5,6 mm fora do centro e 0,5°). Estes testes falham se qualquer roda ou peca
## de roda tiver base nao ortonormal girando, sair do proprio eixo ou nao for redonda.

const IN_TREE := true
const Probe := preload("res://tools_dev/probe_wheels_t272.gd")
const BODIES: Array[String] = ["leve", "base", "longo", "graneleira", "alubox", "tarp", "pinkbox", "tanker", "dump", "canter"]
## caminhoes com a carga do kit esticada ate a cabine (o pior caso de antes) + 1 de cada familia
const STRETCHED: Array[String] = ["dump_curta", "dump_chata", "tanker_jac", "alubox_curta", "pinkbox_jac", "tarp_curta",
	"alubox_flat_wide", "canter", "base_chata", "longo_americana", "leve_jac"]


func _truck(stem: String) -> TruckNode:
	var t := TruckNode.new()
	t.body_kind = "canter" if stem == "canter" else stem.get_slice("_", 0)
	t.cab_kind = "canter" if stem == "canter" else stem.substr(stem.find("_") + 1)
	Engine.get_main_loop().root.add_child(t)
	return t


func _drop(t: TruckNode) -> void:
	t.get_parent().remove_child(t)
	t.free()


func _stems() -> Array[String]:
	var out: Array[String] = []
	for body in BODIES:
		for cab in (["canter"] if body == "canter" else Array(CabCatalog.IDS)):
			out.append("canter" if body == "canter" else "%s_%s" % [body, cab])
	return out


func _check_rigid(r: Dictionary, what: String) -> void:
	check(float(r["ortho"]) <= Probe.TOL_ORTHO, "%s: base nao ortonormal girando (|cos| %.6f em %s)" % [what, r["ortho"], r.get("ortho_at", "")])
	check(float(r["ratio"]) <= Probe.TOL_RATIO, "%s: escala desigual girando (razao %.5f em %s)" % [what, r["ratio"], r.get("ratio_at", "")])
	check(float(r["center_mm"]) <= Probe.TOL_MM, "%s: centro da roda anda girando (%.1f mm)" % [what, r["center_mm"]])


func test_every_wheel_keeps_an_orthonormal_basis_while_spinning_in_all_55_trucks() -> void:
	var n: int = 0
	for stem in _stems():
		var t: TruckNode = _truck(stem)
		var lines: Array[String] = []
		var r: Dictionary = Probe.measure(t, "", lines)     # 8 angulos x (parado, esterçando, inclinado, inclinado esterçando)
		_check_rigid(r, stem)
		check(float(r["pivot_mm"]) <= Probe.TOL_MM, "%s: pivo do pneu fora do centro (%.1f mm)" % [stem, r["pivot_mm"]])
		check(float(r["axis_deg"]) <= 0.5, "%s: eixo do pneu torto (%.2f°)" % [stem, r["axis_deg"]])
		check(float(r["offaxis_mm"]) <= Probe.TOL_MM and float(r["ellipse_mm"]) <= Probe.TOL_MM, "%s: pneu fora de forma: %s" % [stem, str(lines)])
		n += 1
		_drop(t)
	check_eq(n, 55, "55 combinacoes jogaveis")


func test_wheel_parts_spin_on_the_axle_even_where_the_kit_stretches_the_cargo() -> void:
	var c := AccessoryCatalog.get_instance()
	for stem in STRETCHED:
		var t: TruckNode = _truck(stem)
		for id in Probe.PARTS:
			var nodes: Array[Node3D] = t.wheels.attach_part(c, id)
			check(nodes.size() >= 4, "%s %s: calota em todas as rodas de fora" % [stem, id])
			var lines: Array[String] = []
			var r: Dictionary = Probe.measure(t, id, lines)
			_check_rigid(r, "%s %s" % [stem, id])
			check(float(r["offaxis_mm"]) <= Probe.TOL_MM, "%s %s: gira fora do eixo (%.1f mm em %s)" % [stem, id, r["offaxis_mm"], r.get("offaxis_mm_at", "")])
			for n in nodes:
				n.get_parent().remove_child(n)
				n.free()
		_drop(t)


func test_third_party_rims_are_round_centered_and_straight() -> void:
	var c := AccessoryCatalog.get_instance()
	for stem in ["base_chata", "canter", "tanker_jac"]:
		var t: TruckNode = _truck(stem)
		for id in ["jac_steel_rims", "fumi_sport_rims"]:
			var nodes: Array[Node3D] = t.wheels.attach_part(c, id)
			var lines: Array[String] = []
			var r: Dictionary = Probe.measure(t, id, lines)
			check(float(r["ellipse_mm"]) <= Probe.TOL_MM, "%s %s: aro oval (±%.1f mm)" % [stem, id, r["ellipse_mm"]])
			check(float(r["tilt_deg"]) <= Probe.TOL_DEG, "%s %s: aro torto (%.2f°)" % [stem, id, r["tilt_deg"]])
			check(float(r["offaxis_mm"]) <= Probe.TOL_MM, "%s %s: aro fora do centro (%.1f mm)" % [stem, id, r["offaxis_mm"]])
			for n in nodes:
				n.get_parent().remove_child(n)
				n.free()
		_drop(t)


func test_kit_stretch_moves_the_cargo_mounts_but_never_the_axle_mounts() -> void:
	check(TruckKit.is_axle_mount("MOUNT_WHEEL_REAR_FACE_R") and TruckKit.is_axle_mount("MOUNT_WHEEL_FRONT_L"), "pontos das rodas = eixo")
	check(not TruckKit.is_axle_mount("MOUNT_SIDE_BOX_R"), "ponto da carga estica")
	var checked: int = 0
	for stem in _stems():
		if stem == "canter":
			continue
		var body: String = stem.get_slice("_", 0)
		var cab: String = stem.substr(stem.find("_") + 1)
		if not TruckKit.uses_kit(body, cab):
			continue
		var m: Node3D = TruckKit.instantiate(body, cab)
		var wheels_z: Array[float] = []
		for w in m.find_children("wheel_r_*", "Node3D", true, false):
			wheels_z.append((w as Node3D).position.z)
		for mt in m.find_children("MOUNT_WHEEL_REAR*", "Node3D", true, false):
			var z: float = (mt as Node3D).position.z
			var best: float = INF
			for wz in wheels_z:
				best = minf(best, absf(wz - z))
			check(best < 0.001, "%s %s: ponto da roda de tras fora do eixo (%.3f m)" % [stem, mt.name, best])
			checked += 1
		m.free()
	check(checked >= 38 * 4, "pontos de roda conferidos em todos os kits (%d)" % checked)


func test_wheel_part_ignores_a_mount_that_is_off_the_axle_in_the_wheel_plane() -> void:
	var t: TruckNode = _truck("base_chata")
	var mount: Node3D = t.model.find_child("MOUNT_WHEEL_REAR_FACE_R", true, false) as Node3D
	var face_x: float = mount.position.x
	mount.position += Vector3(0.0, 0.05, -0.2)            # ponto errado: 5 cm acima e 20 cm a frente do eixo
	var nodes: Array[Node3D] = t.wheels.attach_part(AccessoryCatalog.get_instance(), "hub_star_gold")
	var lines: Array[String] = []
	var r: Dictionary = Probe.measure(t, "hub_star_gold", lines)
	check(float(r["offaxis_mm"]) <= Probe.TOL_MM, "calota continua no eixo (%.1f mm)" % r["offaxis_mm"])
	for n in nodes:
		var w: Node3D = n.get_parent()
		if not TruckWheels.is_front(w) and w.position.x > 0.0:
			var p: Vector3 = (t.model.global_transform.affine_inverse() * n.global_transform).origin
			var c: Vector3 = (t.model.global_transform.affine_inverse() * w.global_transform).origin
			check_near(p.x, face_x, 0.001, "%s: distancia para fora do pneu continua a do ponto" % w.name)
			check_near(Vector2(p.y - c.y, p.z - c.z).length(), 0.0, 0.001, "%s: no centro do eixo" % w.name)
	_drop(t)
