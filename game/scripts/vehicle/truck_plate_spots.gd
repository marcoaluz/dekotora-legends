class_name TruckPlateSpots
extends RefCounted
## Onde vao as placas de um caminhao (TruckNode): frente no para-choque, traseira no retangulo branco do bau
## (MOUNT_REAR_PLATE). A distancia ate a lataria sai de raios (PlateSpot), entao vale para qualquer cabine,
## bau e peca instalada. So a ALTURA da placa da frente depende da cabine (medida com tools_dev/measure_plates.gd).

## Altura (m) do centro da placa dianteira por cabine mostrada (TruckNode.shown_cab()).
const FRONT_Y: Dictionary = {"chata": 0.775, "jac": 0.70, "curta": 0.62, "americana": 0.50, "canter": 0.60,
		"flat_wide": 0.66, "flat_quad": 0.66}
const DEFAULT_FRONT_Y: float = 0.7
## T-272 e6: placa de tras sem para-choque da oficina: centro HANG_Y abaixo do fundo da carga (cabe a moldura mais alta,
## 0,33 m) e as costas HANG_TUCK para dentro da quina de tras da carga.
const HANG_Y: float = 0.172
const HANG_TUCK: float = 0.035
const HANG_SCAN: float = 0.24                 # m: procura a barra de lanternas de fabrica ate isto abaixo
## T-281 (aprovado pelo Marco em 2026-11-03): no tanque a placa pendurada no meio ficava atras da lanterna vermelha do
## pino; vai para a LATERAL (lado esquerdo do caminhao, ao lado da escada), x do centro da placa por modelo.
const HANG_X: Dictionary = {"tanker": -0.42}


## [transform da placa da frente, transform da traseira, traseira visivel] no espaco de `truck`.
static func spots(truck: Node3D, model: Node3D, cab: String) -> Array:
	var fy: float = float(FRONT_Y.get(cab, DEFAULT_FRONT_Y))
	var rear_mount: Node3D = model.find_child("MOUNT_REAR_PLATE", true, false) as Node3D
	var ry: float = PlateSpot.rel_transform(rear_mount, truck).origin.y if rear_mount != null else 1.0
	var holder: Dictionary = _bumper_plate(truck, model)
	var lo: float = minf(fy, ry) if holder.is_empty() else minf(minf(fy, ry), (holder["box"] as AABB).get_center().y)
	var tms: Array = PlateSpot.triangle_meshes(model, lo - 0.25, maxf(fy, ry) + 0.25)
	for e in tms:                                           # malhas no espaco do TruckNode (o .glb e filho dele)
		e[1] = PlateSpot.rel_transform(model, truck) * (e[1] as Transform3D)
	var size: Vector2 = LicensePlates.SIZE_TRUCK
	var front: Transform3D
	if not holder.is_empty():                               # para-choque com retangulo branco de placa: em cima dele
		var box: AABB = holder["box"]
		var s: float = minf(minf(size.x, box.size.x * 0.92), box.size.y * 2.0 * 1.05)
		var c: Vector3 = box.get_center()
		var z: float = box.position.z
		# T-381: os raios cobrem a placa inteira na altura (meia altura = 0,25 s): a extensao do para-choque (front_lip)
		# passa na frente da metade de baixo da caixa e a placa comprada ficava 2-4 cm dentro dela
		var hit: float = PlateSpot.surface_z(tms, Vector2(c.x, c.y), s * 0.4, true, s * 0.24)
		if not is_nan(hit) and hit < z:                    # algo da peca (luzinhas) na frente do retangulo: passa na frente
			z = hit
		front = Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3(s, s * 0.5, 1.0)), Vector3(c.x, c.y, z - PlateSpot.GAP))
	else:
		var front_z: float = _front_fallback(truck, model)
		front = PlateSpot.plate_transform(tms, fy, size, true, front_z)
	var rear_on: bool = rear_mount == null or rear_mount.get_child_count() == 0   # placa decorativa (rear_plate_custom) toma o lugar
	var rear: Transform3D = PlateSpot.plate_transform(tms, ry, size, false, 0.06)
	var rm: Dictionary = _rear_measure(model)
	if not rm.is_empty():
		# T-272 e6: sem o retangulo branco de fabrica (P8) o raio passava por baixo da carga. Com para-choque traseiro sem
		# caixa da placa (o classico): na face dele; sem nenhum: pendurada embaixo do fundo da carga, recolhida sob a quina
		# de tras (PlateFit poe a chapa de suporte ate o fundo da carga)
		var mt: Transform3D = PlateSpot.rel_transform(model, truck)
		var rpart: Node3D = RearFit.part_node(model)
		if rpart != null:
			var pb: AABB = PartFit.aabb_in(rpart, truck)
			var py: float = clampf((mt * Vector3(0.0, float(rm["sill_y"]) - HANG_Y, 0.0)).y, pb.position.y + 0.11, pb.end.y - 0.11)
			var wz: float = PlateSpot.surface_z_window(tms, Vector2(0.0, py), size.x * 0.4, size.y * 0.35, pb.position.z, pb.end.z + 0.02)
			rear = Transform3D(Basis.from_scale(Vector3(size.x, size.y, 1.0)), Vector3(0.0, py, (pb.end.z if is_nan(wz) else wz) + PlateSpot.GAP))
		else:
			var hx: float = float(HANG_X.get(String(rm.get("body", "")), 0.0))
			var hp: Vector3 = mt * Vector3(hx, float(rm["sill_y"]) - HANG_Y, float(rm["rear_z"]) - HANG_TUCK)
			# (barra de lanternas de fabrica alta logo atras, ate HANG_SCAN abaixo: a placa desce para a face dela)
			var py: float = hp.y
			var pz: float = hp.z
			var dy: float = 0.0
			while dy <= HANG_SCAN + 1e-4:
				var bz: float = PlateSpot.surface_z_window(tms, Vector2(hp.x, hp.y - dy), size.x * 0.4, size.y * 0.35, hp.z, hp.z + 0.45)
				if not is_nan(bz):
					py = hp.y - dy
					pz = bz + PlateSpot.GAP
					break
				dy += 0.02
			rear = Transform3D(Basis.from_scale(Vector3(size.x, size.y, 1.0)), Vector3(hp.x, py, pz))
	var rh: Dictionary = _rear_holder(truck, model)
	if not rh.is_empty():                                   # T-231: para-choque traseiro da oficina com caixa da placa
		var rb: AABB = rh["box"]
		var rs: float = minf(minf(size.x, rb.size.x * 0.92), rb.size.y * 2.0 * 1.05)
		var rc: Vector3 = rb.get_center()
		rear = Transform3D(Basis.from_scale(Vector3(rs, rs * 0.5, 1.0)), Vector3(rc.x, rc.y, rb.end.z + PlateSpot.GAP))
		rear_on = true
	return [front, rear, rear_on]


## T-272 e6: fundo da carga e traseira medidos ({sill_y, rear_z}, espaco do modelo) ou {}.
static func _rear_measure(model: Node3D) -> Dictionary:
	var s: Node = model.find_child("SOCKET_rear_bumper", true, false)
	if s == null or not s.has_meta("sockets"):
		return {}
	var data: Dictionary = s.get_meta("sockets")
	var r: Dictionary = TruckSockets.socket(data, "rear_bumper").get("rear", {})
	var bx: Dictionary = (data.get("measure", {}) as Dictionary).get("box", {})
	if r.is_empty() or bx.is_empty():
		return {}
	return {"sill_y": float(r["sill_y"]), "rear_z": float(bx["rear_z"]), "body": String(data.get("body", ""))}


## T-272 e6 (PlateFit): caixa da placa do para-choque da frente / de tras ({"box", "mesh"} ou {}).
static func front_holder(truck: Node3D, model: Node3D) -> Dictionary:
	return _bumper_plate(truck, model)


static func rear_holder(truck: Node3D, model: Node3D) -> Dictionary:
	return _rear_holder(truck, model)


## Fundo branco da caixa da placa ("deco_plate") de uma peca montada no para-choque traseiro da oficina, se houver.
static func _rear_holder(truck: Node3D, model: Node3D) -> Dictionary:
	var rb: Node = model.find_child("SOCKET_rear_bumper", true, false)
	if rb == null:
		return {}
	for mi in rb.find_children("*deco_plate*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		if m.mesh == null or not m.visible or PlateSpot.dying(m, model):
			continue
		return {"box": PlateSpot.rel_transform(m, truck) * m.mesh.get_aabb(), "mesh": m}
	return {}


## Retangulo branco ("paint_white") de uma peca montada no para-choque dianteiro, se houver.
static func _bumper_plate(truck: Node3D, model: Node3D) -> Dictionary:
	var ofb: Node = model.find_child("SOCKET_front_bumper", true, false)   # T-233: para-choque da oficina (caixa da placa)
	if ofb != null:
		for mi in ofb.find_children("*deco_plate*", "MeshInstance3D", true, false):
			var om: MeshInstance3D = mi as MeshInstance3D
			if om.mesh == null or not om.visible or PlateSpot.dying(om, model):
				continue
			return {"box": PlateSpot.rel_transform(om, truck) * om.mesh.get_aabb(), "mesh": om}
	var fb: Node = model.find_child("MOUNT_FRONT_BUMPER", true, false)
	if fb == null:
		return {}
	for mi in fb.find_children("*paint_white*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		if m.mesh == null or not m.visible or PlateSpot.dying(m, model):
			continue
		var box: AABB = PlateSpot.rel_transform(m, truck) * m.mesh.get_aabb()
		if box.size.x < 0.8 and box.size.y < 0.35:
			return {"box": box, "mesh": m}
	return {}


static func _front_fallback(truck: Node3D, model: Node3D) -> float:
	var fb: Node3D = model.find_child("MOUNT_FRONT_BUMPER", true, false) as Node3D
	return PlateSpot.rel_transform(fb, truck).origin.z if fb != null else -11.6
