extends SceneTree
## T-381: o que sobra do para-lama de FABRICA em volta de cada eixo de tras quando ha um para-lama novo (o jogo esconde
## so os triangulos com os 3 vertices no anel FenderFit.stock_rings). Imprime, por material, os triangulos perto do eixo
## (|z - zc| < 0,9 m, y acima do eixo - 5 cm, x no rodado +- 15 cm) que FICARAM e o raio deles (histograma de 5 cm).
## Uso: godot --headless --path game -s res://tools_dev/probe_stock_fender_t381.gd -- --body=alubox --cab=chata
##   [--part=fender_extension] (sem --part: caminhao sem para-lama novo, nada escondido)

var _t: TruckNode
var _f: int = 0
var _a: Dictionary = {"body": "alubox", "cab": "chata", "part": ""}


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--") and a.contains("="):
			_a[a.substr(2, a.find("=") - 2)] = a.get_slice("=", 1)
	_t = TruckNode.new()
	_t.body_kind = String(_a["body"])
	_t.cab_kind = String(_a["cab"])
	root.add_child(_t)


func _process(_d: float) -> bool:
	_f += 1
	if _f == 1:
		var defs: Array[PartDef] = []
		if String(_a["part"]) != "":
			defs.append(root.get_node("GameState").part(String(_a["part"])))
		_t.apply_loadout(defs, {})
		return false
	if _f < 3:
		return false
	var model: Node3D = _t.model
	var data: Dictionary = _t.sockets_data()
	var axles: Array = TruckSockets.socket(data, "fenders_r").get("axles", [])
	for ax in axles:
		var a: Dictionary = ax
		var hist: Dictionary = {}
		for mi in model.find_children("*", "MeshInstance3D", true, false):
			var m: MeshInstance3D = mi as MeshInstance3D
			if m.mesh == null or not m.is_visible_in_tree() or m.has_meta("lod") or m.visibility_range_begin > 0:
				continue
			if String(m.name).begins_with("wheel") or String(model.get_path_to(m)).contains("acc_"):
				continue
			var f: PackedVector3Array = PartOverlap.faces_of([m], model)
			for i in range(0, f.size(), 3):
				var c: Vector3 = (f[i] + f[i + 1] + f[i + 2]) / 3.0
				if c.x < float(a["x_in"]) - 0.15 or c.x > float(a["x_out"]) + 0.15:
					continue
				if absf(c.z - float(a["zc"])) > 0.9 or c.y < float(a["yc"]) - 0.05:
					continue
				var r: float = Vector2(c.z - float(a["zc"]), c.y - float(a["yc"])).length()
				if r < float(a["r"]) or r > float(a["r"]) + 0.45:
					continue
				var k: String = "%s r%.2f" % [m.name, floorf(r / 0.05) * 0.05]
				hist[k] = int(hist.get(k, 0)) + 1
		var keys: Array = hist.keys()
		keys.sort()
		print("EIXO zc=%.2f r=%.3f stock=%.3f r_in=%.3f" % [float(a["zc"]), float(a["r"]), float(a["stock"]), float(a["r_in"])])
		for k in keys:
			print("   %s: %d" % [k, hist[k]])
	quit()
	return true
