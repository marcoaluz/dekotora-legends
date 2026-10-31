extends SceneTree
## T-272 etapa 4b: confere os para-lamas (5 modelos, os 2 lados) em TODOS os caminhoes jogaveis, sem tela.
## Uso (raiz do projeto): godot --headless --path game -s res://tools_dev/probe_side_t272.gd -- [--only=stem1,stem2] [--verbose]
## Imprime uma linha por caminhao (eixos, triangulos do pior para-lama, problemas) e `PROBE_T272E4B ok=N falhou=M`.

const FENDERS: Array[String] = ["fender_extension", "fender_chrome_ribs", "fender_led_dots", "fender_neon_line", "fender_checker_led"]


func _initialize() -> void:
	var only: PackedStringArray = []
	var verbose: bool = false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.get_slice("=", 1).split(",", false)
		elif a == "--verbose":
			verbose = true
	var c := AccessoryCatalog.get_instance()
	var ok: int = 0
	var bad: int = 0
	var worst: Dictionary = {}
	for body in ["leve", "base", "longo", "graneleira", "alubox", "tarp", "pinkbox", "tanker", "dump", "canter"]:
		for cab in (["canter"] if body == "canter" else Array(CabCatalog.IDS)):
			var stem: String = "canter" if body == "canter" else "%s_%s" % [body, cab]
			if not only.is_empty() and not stem in only:
				continue
			var data: Dictionary = TruckSockets.for_model("dekotora_truck_" + stem + ".glb")
			var model: Node3D = PartFit.load_model(TruckNode.MODEL_DIR + "dekotora_truck_" + stem + ".glb", body, cab)
			var probs: Array[String] = []
			var axles: int = 0
			for id in FENDERS:
				for side in ["R", "L"]:
					var n: Node3D = c.attach(model, id, side)
					axles = int(n.get_meta("fender_axles", 0)) if n != null else 0
					worst[id] = maxi(int(worst.get(id, 0)), int(n.get_meta("fender_tris", 0)) if n != null else 0)
					if n != null:
						n.get_parent().remove_child(n)
						n.free()
				probs.append_array(PartFit.check_part(model, data, c, id))
			if probs.is_empty():
				ok += 1
			else:
				bad += 1
			print("%-24s eixos %d  %s" % [stem, axles, "ok" if probs.is_empty() else str(probs) if verbose else "%d problemas" % probs.size()])
			model.free()
	print("PIOR_TRIS ", JSON.stringify(worst))
	print("PROBE_T272E4B ok=%d falhou=%d" % [ok, bad])
	quit()
