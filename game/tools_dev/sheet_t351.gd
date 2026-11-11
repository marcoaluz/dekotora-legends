extends SceneTree
## T-351: before x after sheet of the driver's hands (first-person cab prints of tools/capture_t348.sh).
##   godot --headless --path game -s res://tools_dev/sheet_t351.gd -- --antes=DIR --depois=DIR --out=ARQ.jpg
##         [--cases=a,b,c] [--crop=x,y,w,h] [--scale=0.75] [--each=DIR]
## Each row = one case: left the "antes" crop, right the "depois" crop (same region), a thin dark line between.
## --each also writes each pair as DIR/<case>.jpg (small files for docs/; the full prints stay out of the Git).

func _init() -> void:
	var antes: String = ""
	var depois: String = ""
	var out: String = ""
	var each: String = ""
	var cases: PackedStringArray = []
	var crop := Rect2i(380, 430, 840, 470)
	var sc: float = 0.75
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--antes="):
			antes = a.substr(8)
		elif a.begins_with("--depois="):
			depois = a.substr(9)
		elif a.begins_with("--out="):
			out = a.substr(6)
		elif a.begins_with("--each="):
			each = a.substr(7)
		elif a.begins_with("--cases="):
			cases = a.substr(8).split(",")
		elif a.begins_with("--crop="):
			var p: PackedStringArray = a.substr(7).split(",")
			crop = Rect2i(int(p[0]), int(p[1]), int(p[2]), int(p[3]))
		elif a.begins_with("--scale="):
			sc = float(a.substr(8))
	if cases.is_empty():
		for f in DirAccess.get_files_at(depois):
			if f.ends_with(".png") and FileAccess.file_exists(antes.path_join(f)):
				cases.append(f.get_basename())
	var cw: int = int(crop.size.x * sc)
	var ch: int = int(crop.size.y * sc)
	var gap: int = 6
	var sheet := Image.create(cw * 2 + gap, (ch + gap) * cases.size(), false, Image.FORMAT_RGB8)
	sheet.fill(Color(0.08, 0.08, 0.1))
	if each != "":
		DirAccess.make_dir_recursive_absolute(each)
	var row: int = 0
	for c in cases:
		var pair := Image.create(cw * 2 + gap, ch, false, Image.FORMAT_RGB8)
		pair.fill(Color(0.08, 0.08, 0.1))
		for side in 2:
			var path: String = (antes if side == 0 else depois).path_join(c + ".png")
			var img := Image.load_from_file(path)
			if img == null:
				print("SHEET_T351 falta ", path)
				continue
			img.convert(Image.FORMAT_RGB8)
			var r: Rect2i = crop
			if img.get_width() != 1600:                      # phone prints (1200x540): same part of the screen
				var k: float = img.get_width() / 1600.0
				r = Rect2i(int(crop.position.x * k), int(crop.position.y * img.get_height() / 900.0),
						int(crop.size.x * k), int(crop.size.y * img.get_height() / 900.0))
			var part: Image = img.get_region(r)
			part.resize(cw, ch, Image.INTERPOLATE_LANCZOS)
			pair.blit_rect(part, Rect2i(Vector2i.ZERO, part.get_size()), Vector2i(side * (cw + gap), 0))
		sheet.blit_rect(pair, Rect2i(Vector2i.ZERO, pair.get_size()), Vector2i(0, row * (ch + gap)))
		if each != "":
			pair.save_jpg(each.path_join(c + ".jpg"), 0.85)
		row += 1
	print("SHEET_T351 ", out, " casos=", cases.size(), " erro=", sheet.save_jpg(out, 0.85))
	quit()
