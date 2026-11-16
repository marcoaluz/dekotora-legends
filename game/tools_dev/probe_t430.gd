extends SceneTree
## T-430: mede a presenca dos foguetes no encaixe rocket_r (lado direito), ja montados (StripFit "stretch"), no espaco
## do modelo. Para cada peca: caixa inteira, e a secao em 3 trechos (cauda = 0-15% do comprimento a partir de tras,
## meio = 35-65%, ponta = 85-100%): largura (x), altura (y), base acima do teto (y min - y do ponto), borda de fora
## (x max - x da borda da caixa do encaixe) e a "area" (largura x altura) do meio. Uso (raiz do projeto):
##   godot --headless --path game -s res://tools_dev/probe_t430.gd -- [--ids=a,b] [--stems=s1,s2]

const PF := preload("res://tests/test_part_fit.gd")
const STD: Array = ["rocket_round", "rocket_twin", "rocket_square", "rocket_flat_neon", "rocket_led", "rocket_neon_dash",
	"rocket_frame", "rocket_ryu_daichi", "rocket_deco_renji", "rocket_ryu_missile_daichi", "rocket_deco_ship_renji"]


func _initialize() -> void:
	var ids: Array = STD
	var stems: Array = ["dekotora_truck_longo_chata", "dekotora_truck_canter", "dekotora_truck_base_jac"]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--ids="):
			ids = Array(a.get_slice("=", 1).split(",", false))
		elif a.begins_with("--stems="):
			stems = Array(a.get_slice("=", 1).split(",", false))
	var c := AccessoryCatalog.new()
	c.reload()
	for m in PF.models():
		if not String(m["stem"]) in stems:
			continue
		var data: Dictionary = m["data"]
		var s: Dictionary = TruckSockets.socket(data, "rocket_r")
		var bx: AABB = TruckSockets.aabb_of(s.get("boxes", [s.get("box")])[0])
		print("== %s  band=%.3f length=%.3f caixa=%s" % [m["stem"], float(s.get("band", 0)), float(s.get("length", 0)), bx])
		for id in ids:
			var model: Node3D = PartFit.load_model(m["path"], m["body"], m["cab"])
			root.add_child(model)
			var node: Node3D = c.attach(model, id)
			if node == null:
				print("  %-26s nao montou" % id)
				model.free()
				continue
			var pts: PackedVector3Array = PackedVector3Array()
			for mi in StripFit._meshes(node):
				if mi.has_meta("part_lod") or _under_lod(mi, node):
					continue
				var t: Transform3D = PartFit.rel_xform(mi, model)
				for v in mi.mesh.get_faces():
					pts.append(t * v)
			var all := AABB(pts[0], Vector3.ZERO)
			for p in pts:
				all = all.expand(p)
			var z0: float = all.position.z
			var zl: float = all.size.z
			var line: String = "  %-26s esc=(%.2f,%.2f) L=%.2f" % [id, node.scale.x, node.scale.y, zl]
			for seg in [["tras", 0.0, 0.15], ["meio", 0.35, 0.65], ["frente", 0.85, 1.0]]:
				var b := AABB()
				var n: int = 0
				for p in pts:
					var f: float = (p.z - z0) / zl
					if f >= seg[1] and f <= seg[2]:
						b = AABB(p, Vector3.ZERO) if n == 0 else b.expand(p)
						n += 1
				if n == 0:
					continue
				line += " | %s w=%.3f h=%.3f base=%.3f topo=%.3f fora=%.3f dentro=%.3f" % [seg[0], b.size.x, b.size.y,
					b.position.y - bx.position.y, b.end.y - bx.position.y, b.end.x - bx.end.x, b.position.x - bx.position.x]
			print(line)
			print("    %s" % _sections(pts, z0, zl, bx))
			model.free()
	quit()


## Corte exato da malha (triangulos de `pts`, 3 em 3) por planos z = const no trecho do meio (30-70%): largura e
## altura do corte em cada plano; devolve mediana, minimo e maximo (o "corpo" que se ve de lado e de cima).
func _sections(pts: PackedVector3Array, z0: float, zl: float, bx: AABB) -> String:
	var ws: Array[float] = []
	var hs: Array[float] = []
	var tops: Array[float] = []
	var outs: Array[float] = []
	var cnts: Array[int] = []
	var n: int = 41
	for i in n:
		var z: float = z0 + zl * (0.30 + 0.40 * i / float(n - 1))
		var b := AABB()
		var got: bool = false
		var cnt: int = 0
		for t in range(0, pts.size() - 2, 3):
			var tri: Array = [pts[t], pts[t + 1], pts[t + 2]]
			for e in 3:
				var a: Vector3 = tri[e]
				var c: Vector3 = tri[(e + 1) % 3]
				if (a.z - z) * (c.z - z) > 0.0 or is_equal_approx(a.z, c.z):
					continue
				var p: Vector3 = a.lerp(c, (z - a.z) / (c.z - a.z))
				b = AABB(p, Vector3.ZERO) if not got else b.expand(p)
				got = true
				cnt += 1
		if got and OS.get_cmdline_user_args().has("--rows"):
			print("      z=%.2f w=%.3f h=%.3f base=%.3f topo=%.3f" % [(z - z0) / zl, b.size.x, b.size.y,
				b.position.y - bx.position.y, b.end.y - bx.position.y])
		if got:
			ws.append(b.size.x)
			hs.append(b.size.y)
			tops.append(b.end.y - bx.position.y)
			outs.append(b.end.x - bx.end.x)
			cnts.append(cnt)
	if ws.is_empty():
		return "corte: vazio"
	ws.sort()
	hs.sort()
	tops.sort()
	outs.sort()
	var md: int = ws.size() / 2
	cnts.sort()
	return "arestas med=%d min=%d | corte meio: w med=%.3f min=%.3f max=%.3f | h med=%.3f min=%.3f max=%.3f | topo med=%.3f | fora med=%.3f" % [
		cnts[md] / 2, cnts[0] / 2, ws[md], ws[0], ws[-1], hs[md], hs[0], hs[-1], tops[md], outs[md]]


func _under_lod(mi: Node, node: Node) -> bool:
	var p: Node = mi.get_parent()
	while p != null and p != node:
		if String(p.name).begins_with("part_lod"):
			return true
		p = p.get_parent()
	return false
