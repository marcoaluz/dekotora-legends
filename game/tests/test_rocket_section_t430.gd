extends TestCase
## T-430: os foguetes da Meshy dos chefes (rocket_ryu_missile_daichi, rocket_deco_ship_renji) tem a mesma presenca dos
## foguetes da oficina no encaixe rocket_r: no trecho do meio (35-65% do comprimento), o corte da malha montada tem
## largura e altura de pelo menos 90% / 88% das do rocket_round (0,248 x 0,252 m no jogo) e no maximo 110%, e o corpo
## fica perto do teto (fundo do corte a no maximo 6 cm do teto, mediana). Modelos em blender/scripts/build_t421_parts.py
## (_place_body / _even_body); sonda com os numeros de todos os foguetes: tools_dev/probe_t430.gd.

const PF := preload("res://tests/test_part_fit.gd")
const REF: String = "rocket_round"
const MESHY_ROCKETS: Array[String] = ["rocket_ryu_missile_daichi", "rocket_deco_ship_renji"]
const STEMS: Array[String] = ["dekotora_truck_longo_chata", "dekotora_truck_canter", "dekotora_truck_base_jac"]


## Corte exato (arestas dos triangulos x planos z = const) no trecho do meio: mediana de largura, altura e fundo (acima
## do fundo da caixa do encaixe), em `n` planos.
static func mid_section(model: Node3D, node: Node3D, box: AABB, n: int = 15) -> Vector3:
	var pts := PackedVector3Array()
	for mi in StripFit._meshes(node):
		var p: Node = mi.get_parent()
		var lod: bool = false
		while p != null and p != node:
			lod = lod or String(p.name).begins_with("part_lod")
			p = p.get_parent()
		if lod:
			continue
		var t: Transform3D = PartFit.rel_xform(mi, model)
		for v in mi.mesh.get_faces():
			pts.append(t * v)
	var z0: float = INF
	var z1: float = -INF
	for v in pts:
		z0 = minf(z0, v.z)
		z1 = maxf(z1, v.z)
	var ws: Array[float] = []
	var hs: Array[float] = []
	var bs: Array[float] = []
	for i in n:
		var z: float = lerpf(z0, z1, 0.35 + 0.30 * i / float(n - 1))
		var lo := Vector2(INF, INF)
		var hi := Vector2(-INF, -INF)
		for k in range(0, pts.size() - 2, 3):
			for e in 3:
				var a: Vector3 = pts[k + e]
				var b: Vector3 = pts[k + (e + 1) % 3]
				if (a.z - z) * (b.z - z) > 0.0 or is_equal_approx(a.z, b.z):
					continue
				var q: Vector3 = a.lerp(b, (z - a.z) / (b.z - a.z))
				lo = Vector2(minf(lo.x, q.x), minf(lo.y, q.y))
				hi = Vector2(maxf(hi.x, q.x), maxf(hi.y, q.y))
		if hi.x > lo.x:
			ws.append(hi.x - lo.x)
			hs.append(hi.y - lo.y)
			bs.append(lo.y - box.position.y)
	if ws.is_empty():
		return Vector3.ZERO
	ws.sort()
	hs.sort()
	bs.sort()
	return Vector3(ws[ws.size() / 2], hs[hs.size() / 2], bs[bs.size() / 2])


func test_meshy_rockets_section_like_shop_rockets() -> void:
	var c := AccessoryCatalog.new()
	c.reload()
	var checked: int = 0
	for m in PF.models():
		if not String(m["stem"]) in STEMS:
			continue
		var s: Dictionary = TruckSockets.socket(m["data"], "rocket_r")
		var box: AABB = TruckSockets.aabb_of(s.get("boxes", [s.get("box")])[0])
		var ref := Vector3.ZERO
		for id in [REF] + MESHY_ROCKETS:
			var model: Node3D = PartFit.load_model(m["path"], m["body"], m["cab"])
			var node: Node3D = c.attach(model, id)
			check(node != null, "%s monta em %s" % [id, m["stem"]])
			if node != null:
				var sec: Vector3 = mid_section(model, node, box)
				if id == REF:
					ref = sec
				else:
					var tag: String = "%s em %s: meio %.3f x %.3f m, fundo %.3f (redondo %.3f x %.3f)" % [id, m["stem"],
						sec.x, sec.y, sec.z, ref.x, ref.y]
					check(sec.x >= 0.90 * ref.x and sec.x <= 1.10 * ref.x, tag + ": largura")
					check(sec.y >= 0.88 * ref.y and sec.y <= 1.10 * ref.y, tag + ": altura")
					check(sec.z <= 0.06, tag + ": corpo perto do teto")
					checked += 1
			model.free()
	check(checked == MESHY_ROCKETS.size() * STEMS.size(), "%d medidas" % checked)
