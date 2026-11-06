extends SceneTree
## T-314: "Congelar rivais" sem abrir o editor: valida todos os rivais e grava docs/REPORT_RIVAIS.md (o mesmo do botao).
## Uso (raiz do projeto): godot --headless --path game -s res://tools_dev/freeze_rivals_t314.gd [-- --out=ABS.md]
## Imprime FREEZE_T314 total=N prontos=N niveis_prontos=N problemas=N e cada problema.


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var report: Variant = load("res://scripts/creator/rival_report.gd")   # (carregado na hora: usa os autoloads)
	var out_path: String = report.default_path()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_path = a.substr(6)
	var out: Dictionary = report.freeze(out_path)
	var r: Dictionary = out["result"]
	print("FREEZE_T314 total=%d prontos=%d niveis_prontos=%d problemas=%d arquivo=%s ok=%s" % [int(r["total"]), int(r["ready_rivals"]),
		int(r["levels_ready"]), (r["problems"] as Array).size(), String(out["path"]), str(out["ok"])])
	for p in r["problems"]:
		print("  - ", p)
	quit(0 if bool(out["ok"]) else 1)
