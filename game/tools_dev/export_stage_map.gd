extends SceneTree
## T-380: grava docs/MAPA_FASES_PERSONAGENS.md sem abrir o editor (o mesmo do botao "Exportar mapa" da aba Fases).
## Uso (raiz do projeto): godot --headless --path game -s res://tools_dev/export_stage_map.gd


func _initialize() -> void:
	var ed: GDScript = load("res://scripts/creator/stage_editor.gd")
	var md: String = ed.map_markdown()
	var path: String = ProjectSettings.globalize_path("res://../docs/MAPA_FASES_PERSONAGENS.md")
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	f.store_string(md)
	f.close()
	print("MAPA ", path)
	quit(0)
