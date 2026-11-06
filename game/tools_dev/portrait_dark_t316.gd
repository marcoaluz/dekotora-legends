extends SceneTree
## T-316: retratos com fundo transparente sobre azul-marinho escuro (como a placa do jogo), lado a lado, com um
## recorte ampliado do rosto embaixo. godot --headless --path game -s res://tools_dev/portrait_dark_t316.gd -- --out=X.png A.png B.png ...
## [--face=X,Y,W,H] (recorte do rosto, em pixels do retrato; padrao 140,120,220,180) [--zoom=2]
func _init() -> void:
	var out: String = ""
	var face := Rect2i(140, 120, 220, 180)
	var zoom: int = 2
	var files: PackedStringArray = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
		elif a.begins_with("--face="):
			var p: PackedStringArray = a.substr(7).split(",")
			face = Rect2i(int(p[0]), int(p[1]), int(p[2]), int(p[3]))
		elif a.begins_with("--zoom="):
			zoom = int(a.substr(7))
		else:
			files.append(a)
	var tiles: Array[Image] = []
	for f in files:
		var src := Image.load_from_file(f)
		src.convert(Image.FORMAT_RGBA8)
		var bg := Image.create(src.get_width(), src.get_height(), false, Image.FORMAT_RGBA8)
		bg.fill(Color("#0c1530"))
		bg.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i.ZERO)
		var crop := bg.get_region(face)
		crop.resize(face.size.x * zoom, face.size.y * zoom, Image.INTERPOLATE_NEAREST)
		var w: int = maxi(bg.get_width(), crop.get_width())
		var t := Image.create(w, bg.get_height() + crop.get_height(), false, Image.FORMAT_RGBA8)
		t.fill(Color("#0c1530"))
		t.blit_rect(bg, Rect2i(Vector2i.ZERO, bg.get_size()), Vector2i.ZERO)
		t.blit_rect(crop, Rect2i(Vector2i.ZERO, crop.get_size()), Vector2i(0, bg.get_height()))
		tiles.append(t)
	var tw: int = 0
	var th: int = 0
	for t in tiles:
		tw += t.get_width() + 8
		th = maxi(th, t.get_height())
	var sheet := Image.create(tw, th, false, Image.FORMAT_RGBA8)
	sheet.fill(Color.WHITE)
	var x: int = 0
	for t in tiles:
		sheet.blit_rect(t, Rect2i(Vector2i.ZERO, t.get_size()), Vector2i(x, 0))
		x += t.get_width() + 8
	sheet.save_png(out)
	print("FOLHA ", out)
	quit()
