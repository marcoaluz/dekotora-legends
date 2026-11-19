extends SceneTree
## T-485: contact sheet of the avatar gallery (works without a window: only Image). Each avatar twice: the square file
## and the round cut the game shows (AvatarDraw), on the dark navy of the kit, enlarged.
## Usage: godot --headless --path game -s res://tools_dev/avatar_sheet_t485.gd -- --out=ABS.png [--px=192]

const BG := Color("#07080c")


func _initialize() -> void:
	var out: String = ""
	var px: int = 192
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
		elif a.begins_with("--px="):
			px = int(a.substr(5))
	var cat: Resource = load("res://data/profile/avatars.tres")
	var ids: Array = []
	var paths: Array = []
	var crops: Array = []
	if cat != null:
		for e in cat.get("entries"):
			ids.append(String(e.get("id")))
			paths.append(String(e.get("image")))
			crops.append(bool(e.get("face_crop")))
	var cols: int = 6
	var rows: int = ceili(float(ids.size()) / float(cols)) * 2
	var pad: int = 12
	var sheet := Image.create(cols * (px + pad) + pad, rows * (px + pad) + pad, false, Image.FORMAT_RGBA8)
	sheet.fill(BG)
	for i in ids.size():
		var img: Image = _load(String(paths[i]), px, bool(crops[i]))
		if img == null:
			print("AVATAR_SHEET falhou ", paths[i])
			continue
		var col: int = i % cols
		var row: int = (i / cols) * 2
		var at := Vector2i(pad + col * (px + pad), pad + row * (px + pad))
		sheet.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), at)
		var round_img: Image = _round(img)
		sheet.blend_rect(round_img, Rect2i(Vector2i.ZERO, img.get_size()), at + Vector2i(0, px + pad))
	if out == "":
		out = ProjectSettings.globalize_path("user://avatar_sheet_t485.png")
	sheet.save_png(out)
	print("AVATAR_SHEET ", out, " ", ids.size(), " avatares")
	quit()


func _load(path: String, px: int, crop: bool = false) -> Image:
	var img := Image.new()
	if path.ends_with(".svg"):
		var txt: String = FileAccess.get_file_as_string(path)
		if txt == "" or img.load_svg_from_string(txt, float(px) / 256.0) != OK:
			return null
	else:
		var tex: Texture2D = load(path) as Texture2D
		if tex == null:
			return null
		img = tex.get_image()
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	if crop:                                   # AvatarDraw.region: the square of the face, over the kit navy
		var w: int = img.get_width()
		var side: int = int(w * 0.56)
		var face: Image = img.get_region(Rect2i(int(w * 0.22), int(img.get_height() * 0.06), side, side))
		img = Image.create(side, side, false, Image.FORMAT_RGBA8)
		img.fill(Color("#14234a"))
		img.blend_rect(face, Rect2i(Vector2i.ZERO, face.get_size()), Vector2i.ZERO)
	if img.get_width() != px:
		img.resize(px, px, Image.INTERPOLATE_LANCZOS)
	return img


## Round cut with a gold ring (preview of AvatarBadge).
func _round(src: Image) -> Image:
	var n: int = src.get_width()
	var out := Image.create(n, n, false, Image.FORMAT_RGBA8)
	var c: float = (n - 1) / 2.0
	var r: float = n / 2.0 - 3.0
	for y in n:
		for x in n:
			var d: float = Vector2(x - c, y - c).length()
			if d <= r - 4.0:
				out.set_pixel(x, y, src.get_pixel(x, y))
			elif d <= r:
				out.set_pixel(x, y, Color("#f5cc5a"))
	return out
