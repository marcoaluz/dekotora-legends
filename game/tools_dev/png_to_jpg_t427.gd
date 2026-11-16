extends SceneTree
## T-427: converte os PNG de uma pasta (recursivo) em JPG qualidade 85 e apaga o PNG (capturas grandes demais para o Git).
## Uso: godot --headless --path game -s res://tools_dev/png_to_jpg_t427.gd -- --dir=ABS


func _initialize() -> void:
	var dir: String = ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dir="):
			dir = a.substr(6)
	var n: int = _walk(dir)
	print("JPG_T427 convertidos=", n)
	quit()


func _walk(d: String) -> int:
	var n: int = 0
	for sub in DirAccess.get_directories_at(d):
		n += _walk(d.path_join(sub))
	for f in DirAccess.get_files_at(d):
		if f.ends_with(".png"):
			var img := Image.load_from_file(d.path_join(f))
			if img != null and img.save_jpg(d.path_join(f.get_basename() + ".jpg"), 0.85) == OK:
				DirAccess.remove_absolute(d.path_join(f))
				n += 1
	return n
