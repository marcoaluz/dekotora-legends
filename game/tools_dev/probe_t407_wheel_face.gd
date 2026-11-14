extends SceneTree
## T-407: perfil da roda de FABRICA no espaco da peca de roda (eixo X = para fora, costas da peca em x = 0, raio na
## escala da roda nominal 0,52): para cada faixa de raio, o ponto mais para fora do pneu/aro/cubo de fabrica. A peca
## nova nao pode ter nada atras disso (senao entra no cubo/pneu). Imprime o pior caso das 7 cabines (rodas de fora).
## Uso: godot --headless --path game -s res://tools_dev/probe_t407_wheel_face.gd

const CABS: Array = [["base", "chata"], ["base", "jac"], ["base", "curta"], ["base", "americana"], ["base", "flat_wide"],
	["base", "flat_quad"], ["canter", "chata"]]
const BINS: int = 24
const R_MAX: float = 0.46


func _initialize() -> void:
	var worst := PackedFloat32Array()
	worst.resize(BINS)
	worst.fill(-1.0)
	for cb in CABS:
		var model: Node3D = TruckNode.instantiate_model(String(cb[0]), String(cb[1]))
		root.add_child(model)
		var tw := TruckWheels.new()
		tw.setup(model, 0.52)
		var line: PackedFloat32Array = PackedFloat32Array()
		line.resize(BINS)
		line.fill(-1.0)
		for w in tw.outer_wheels():
			var i: int = tw.wheels.find(w)
			var pt: Transform3D = tw.part_transform(w)
			pt.basis = pt.basis * Basis.from_scale(Vector3.ONE * (tw.radii[i] / 0.52))
			var inv: Transform3D = pt.affine_inverse()
			var nodes: Array = [w]
			nodes.append_array(w.find_children("*", "MeshInstance3D", true, false))
			for n in nodes:
				if not (n is MeshInstance3D) or (n as MeshInstance3D).mesh == null:
					continue
				var rel := Transform3D.IDENTITY
				var q: Node = n
				while q != w:
					rel = (q as Node3D).transform * rel
					q = q.get_parent()
				var f: PackedVector3Array = (n as MeshInstance3D).mesh.get_faces()
				for v in f:
					var p: Vector3 = inv * (rel * v)
					var r: float = Vector2(p.y, p.z).length()
					var b: int = int(r / R_MAX * BINS)
					if b >= 0 and b < BINS:
						line[b] = maxf(line[b], p.x)
		var txt: String = ""
		for b in BINS:
			txt += "%6.3f" % line[b]
			worst[b] = maxf(worst[b], line[b])
		print("T407_FACE %s/%s %s" % [cb[0], cb[1], txt])
		model.queue_free()
	var out: String = ""
	for b in BINS:
		out += "%6.3f" % worst[b]
	print("T407_FACE r(m) ", " ".join(range(BINS).map(func(b: int) -> String: return "%.3f" % ((b + 1) * R_MAX / BINS))))
	print("T407_FACE PIOR %s" % out)
	quit()
