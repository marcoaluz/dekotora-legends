extends SceneTree
## T-595: builds game/assets/ui/brand/gdm_logo.png from the company logo the Marco gave (docs/conta/Logo Empresa.jpg,
## 512x512 JPG, black background). The JPG stays untouched. Steps (deterministic, no Pillow):
## 1. crop to the lit part (pixels brighter than CUT), plus a margin;
## 2. black -> transparent: alpha = brightness (max of r, g, b) with the JPG noise floor cut, colour un-multiplied, so
##    over black it looks exactly like the original and over the dark blue screens of the game it has no black box;
## 3. a soft fade on the crop borders (the glow never ends in a hard line).
## Run: godot --headless --path game -s res://tools_dev/make_gdm_logo_t595.gd [-- --src=ABS.jpg --out=res://...png]

const SRC_DEFAULT := "../docs/conta/Logo Empresa.jpg"
const OUT_DEFAULT := "res://assets/ui/brand/gdm_logo.png"
const CUT: float = 0.10          # brightness that counts as "logo" for the crop
const FLOOR: float = 0.035       # JPG noise in the black: fully transparent below this
const MARGIN: int = 10           # pixels kept around the lit part
const FEATHER: float = 18.0      # fade width on the left/right borders (pixels: the smoke reaches them)
const FEATHER_Y: float = 6.0     # top/bottom: the dragon horns are close to the top
const SEPARATOR_AVG: float = 0.008   # row average brightness of the black lines around the panel


func _init() -> void:
	var src: String = ProjectSettings.globalize_path("res://").path_join(SRC_DEFAULT).simplify_path()
	var out: String = OUT_DEFAULT
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--src="):
			src = a.substr(6)
		elif a.begins_with("--out="):
			out = a.substr(6)
	var img := Image.new()
	if img.load(src) != OK:
		push_error("T595 nao abriu %s" % src)
		quit(1)
		return
	img.convert(Image.FORMAT_RGB8)
	var w: int = img.get_width()
	var h: int = img.get_height()
	var band: Vector2i = _main_band(img)          # the JPG is letterboxed: grey bands above/below a black panel
	var x0: int = w
	var y0: int = h
	var x1: int = -1
	var y1: int = -1
	for y in range(band.x, band.y):
		for x in w:
			var c: Color = img.get_pixel(x, y)
			if maxf(c.r, maxf(c.g, c.b)) > CUT:
				x0 = mini(x0, x)
				y0 = mini(y0, y)
				x1 = maxi(x1, x)
				y1 = maxi(y1, y)
	if x1 < 0:
		push_error("T595 imagem sem logo (toda preta)")
		quit(1)
		return
	var r := Rect2i(Vector2i(maxi(x0 - MARGIN, 0), maxi(y0 - MARGIN, band.x)), Vector2i.ZERO)
	r.end = Vector2i(mini(x1 + MARGIN + 1, w), mini(y1 + MARGIN + 1, band.y))
	var crop: Image = img.get_region(r)
	var res := Image.create(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for y in r.size.y:
		for x in r.size.x:
			var c: Color = crop.get_pixel(x, y)
			var m: float = maxf(c.r, maxf(c.g, c.b))
			var a: float = clampf((m - FLOOR) / (1.0 - FLOOR), 0.0, 1.0)
			var ex: float = minf(float(x), float(r.size.x - 1 - x))
			var ey: float = minf(float(y), float(r.size.y - 1 - y))
			a *= smoothstep(0.0, FEATHER, ex) * smoothstep(0.0, FEATHER_Y, ey)
			var col := Color(0, 0, 0, 0)
			if a > 0.0 and m > 0.0:
				col = Color(clampf(c.r / m, 0.0, 1.0), clampf(c.g / m, 0.0, 1.0), clampf(c.b / m, 0.0, 1.0), a)
			res.set_pixel(x, y, col)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out.get_base_dir()))
	var err: int = res.save_png(out)
	print("T595_LOGO %s crop=%s tamanho=%dx%d err=%d" % [out, r, r.size.x, r.size.y, err])
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--preview="):            # the logo over black, the menu blue and grey, side by side
			var pv := Image.create(r.size.x * 3, r.size.y, false, Image.FORMAT_RGBA8)
			var backs: Array[Color] = [Color.BLACK, Color(0.035, 0.05, 0.11), Color(0.35, 0.35, 0.38)]
			for i in 3:
				pv.fill_rect(Rect2i(r.size.x * i, 0, r.size.x, r.size.y), backs[i])
				pv.blend_rect(res, Rect2i(Vector2i.ZERO, r.size), Vector2i(r.size.x * i, 0))
			pv.save_png(a.substr(10))
	quit(0 if err == OK else 1)


## Rows [from, to) of the black panel with the logo: the longest run between almost-black separator rows (the thin black
## lines between the panel and the grey bands of the picture). A picture without bands = all rows.
func _main_band(img: Image) -> Vector2i:
	var best := Vector2i(0, img.get_height())
	var best_len: int = -1
	var start: int = -1
	for y in img.get_height() + 1:
		var sep: bool = true
		if y < img.get_height():
			var total: float = 0.0
			for x in img.get_width():
				var c: Color = img.get_pixel(x, y)
				total += maxf(c.r, maxf(c.g, c.b))
			sep = total / float(img.get_width()) <= SEPARATOR_AVG
		if not sep and start < 0:
			start = y
		elif sep and start >= 0:
			if y - start > best_len:
				best_len = y - start
				best = Vector2i(start, y)
			start = -1
	return best
