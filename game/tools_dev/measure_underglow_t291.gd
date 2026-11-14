extends SceneTree
## T-291: mede, em cada caminhao (todos os encaixes; a carreta guardada tambem), o que esta na linha do neon de chao
## entre as rodas (UnderglowCheck.measure) e grava a tabela UnderglowFit.TABLE. Rode de novo quando mudar a malha de um
## caminhao, os encaixes (build_sockets.py) ou a linha do neon (UnderglowFit: INSET, LIFT, AXLE_GAP, Y_LO/Y_HI, TOP_GAP;
## T-386: tambem o fundo de cima "ceil", ate onde a linha sobe); o teste
## test_underglow_t291 acusa se a tabela ficou velha.
## Uso: godot --headless --path game -s res://tools_dev/measure_underglow_t291.gd [-- --check]  (--check so compara)

func _initialize() -> void:
	var check: bool = "--check" in OS.get_cmdline_user_args()
	var models: Dictionary = {}
	var files: Array = Array(DirAccess.get_files_at(TruckSockets.DIR))
	files.sort()
	for f in files:
		if not String(f).ends_with(".json") or String(f).ends_with(".surf.json"):
			continue
		var stem: String = String(f).get_basename()
		var data: Dictionary = TruckSockets.for_model(stem + ".glb")
		var model: Node3D = PartFit.load_model(TruckNode.MODEL_DIR + stem + ".glb", String(data.get("body", "")), String(data.get("cab", "")))
		var m: Dictionary = UnderglowCheck.measure(model, data)
		models[stem] = m
		print("UG_MEASURE %s ceil=%s r=%s l=%s" % [stem.replace("dekotora_truck_", ""), str(m.get("ceil", "-")),
				JSON.stringify(m.get("r", [])), JSON.stringify(m.get("l", []))])
		model.free()
	var out: Dictionary = {"version": 1, "made_by": "tools_dev/measure_underglow_t291.gd (T-291; ceil T-386)",
		"params": UnderglowFit.params(), "models": models}
	var txt: String = JSON.stringify(out, "  ", true) + "\n"
	if check:
		var same: bool = FileAccess.file_exists(UnderglowFit.TABLE) and FileAccess.get_file_as_string(UnderglowFit.TABLE) == txt
		print("UG_MEASURE CHECK %s" % ("IGUAL" if same else "DIFERENTE"))
		quit(0 if same else 1)
		return
	var fa := FileAccess.open(UnderglowFit.TABLE, FileAccess.WRITE)
	fa.store_string(txt)
	fa.close()
	print("UG_MEASURE gravado %s (%d caminhoes)" % [ProjectSettings.globalize_path(UnderglowFit.TABLE), models.size()])
	quit()
