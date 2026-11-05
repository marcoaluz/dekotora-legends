extends SceneTree
## T-300: contact sheet of PNGs (Godot Image, works headless):
##   godot --headless --path game -s res://tools_dev/contact_sheet_t300.gd -- --out=X.png --cols=4 --w=480 A.png B.png ...


func _init() -> void:
	var out: String = ""
	var cols: int = 4
	var w: int = 480
	var files: PackedStringArray = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
		elif a.begins_with("--cols="):
			cols = int(a.substr(7))
		elif a.begins_with("--w="):
			w = int(a.substr(4))
		else:
			files.append(a)
	var imgs: Array[Image] = []
	for f in files:
		var im := Image.load_from_file(f)
		if im == null:
			continue
		im.convert(Image.FORMAT_RGB8)
		im.resize(w, int(round(float(im.get_height()) * w / im.get_width())), Image.INTERPOLATE_LANCZOS)
		imgs.append(im)
	if imgs.is_empty():
		quit(1)
		return
	var h: int = imgs[0].get_height()
	var rows: int = ceili(float(imgs.size()) / cols)
	var sheet := Image.create(cols * w + (cols - 1) * 4, rows * h + (rows - 1) * 4, false, Image.FORMAT_RGB8)
	sheet.fill(Color(0.05, 0.05, 0.07))
	for i in imgs.size():
		sheet.blit_rect(imgs[i], Rect2i(Vector2i.ZERO, imgs[i].get_size()), Vector2i((i % cols) * (w + 4), (i / cols) * (h + 4)))
	sheet.save_png(out)
	print("SHEET: ", out, " ", sheet.get_size())
	quit()
