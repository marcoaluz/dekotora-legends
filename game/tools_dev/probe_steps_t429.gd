extends SceneTree
## T-429: sonda dos degraus (sem tela). Monta um degrau num caminhao e mostra o encaixe, a caixa da peca, o veredito
## (PartOverlap: entra/encosta/solta) e o ponto da lataria mais perto de cada lado.
## Uso: godot --headless --path game -s res://tools_dev/probe_steps_t429.gd -- --body=base --cab=curta [--part=kw_steps]

const T := preload("res://tests/test_part_overlap_scene_t373.gd")


func _initialize() -> void:
	var args: Dictionary = {"body": "base", "cab": "chata", "part": "kw_steps"}
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--") and a.contains("="):
			args[a.substr(2).get_slice("=", 0)] = a.get_slice("=", 1)
	call_deferred("_run", args)


func _run(args: Dictionary) -> void:
	var gs: Node = root.get_node("GameState")
	var t: TruckNode = T.make_truck(String(args["body"]), String(args["cab"]))
	var solid: PartOverlap.Solid = T.truck_solid(t)
	for id in String(args["part"]).split(","):
		var d: PartDef = gs.part(id)
		var defs: Array[PartDef] = [d]
		var f: PackedVector3Array = T.mount(t, defs)[id]
		var s: Dictionary = TruckSockets.socket(t.sockets_data(), "steps_r")
		print("STEP %s %s/%s encaixe %s" % [id, args["cab"], args["body"], s])
		for n in t.part_nodes(id):
			var b: AABB = PartFit.aabb_in(n as Node3D, t.model)
			print("  no %s caixa %s escala %s" % [n.name, PartFit._fmt(b), (n as Node3D).get_meta("step_scale", Vector3.ZERO)])
		var r: Dictionary = PartOverlap.against(f, solid)
		print("  veredito %s %s entra %.3f folga %.3f zonas %s" % [r["verdict"], r["severity"], r["depth_max"], r["gap"],
				PartOverlap.zone_hits(t.sockets_data(), String(d.slot), f)])
		var best: float = INF
		var bp: Vector3
		var tp: Vector3
		for i in range(0, f.size(), 3):
			var p: Vector3 = f[i]
			if p.x < 0.0:
				continue
			for j in range(0, solid.faces.size(), 3):
				var q: Vector3 = Geometry3D.get_closest_point_to_segment(p, solid.faces[j], solid.faces[j + 1])
				var dd: float = p.distance_to(q)
				if dd < best:
					best = dd
					bp = p
					tp = q
		print("  mais perto (R): peca %s lataria %s dist %.3f" % [bp, tp, best])
		if args.has("near"):                          # --near=x0,y0,z0,x1,y1,z1: malhas da lataria nessa caixa
			var v: PackedStringArray = String(args["near"]).split(",")
			var nb := AABB(Vector3(float(v[0]), float(v[1]), float(v[2])), Vector3(float(v[3]) - float(v[0]),
					float(v[4]) - float(v[1]), float(v[5]) - float(v[2])))
			for mi in t.model.find_children("*", "MeshInstance3D", true, false):
				var m: MeshInstance3D = mi as MeshInstance3D
				if m.mesh == null or String(m.name).begins_with("acc_") or not m.is_visible_in_tree():
					continue
				var xf: Transform3D = PartFit.rel_xform(m, t.model)
				var fs: PackedVector3Array = m.mesh.get_faces()
				var lo := Vector3.INF
				var hi := -Vector3.INF
				var c: int = 0
				for k in range(0, fs.size(), 3):
					var cc: Vector3 = xf * ((fs[k] + fs[k + 1] + fs[k + 2]) / 3.0)
					if nb.has_point(cc):
						c += 1
						lo = lo.min(cc)
						hi = hi.max(cc)
				if c > 0:
					print("    malha %s: %d triangulos em %s .. %s" % [m.get_path(), c, lo, hi])
		T.unmount(t, defs)
	T.drop_truck(t)
	quit()
