extends SceneTree
## T-366 / T-367: cuts the portraits of the characters (docs/Personagens/*.png, concept images made in Meshy) into what the
## game shows (assets/ui/portraits/<id>.png and <id>_<expr>.png, 512x640). The portrait is the IMAGE, never a render of the 3D model.
## godot --headless --path game -s res://tools_dev/make_portraits_t366.gd [-- --only=id1,id2] [--sheet=ABS.png] [--opaque]
## Expressions (T-367): neutral (= <id>.png), talk, win, lose, angry. Sources: docs/Personagens/<id>_<expr>.png (3:4 bust made
## by Meshy image-to-image from the concept image, same face). The image is cut to 4:5 from the TOP (full width).
## No `_neutral` source? Falls back to the old manual bust crop of docs/Personagens/<id>.png (`RECTS`: x, y, width in px).

const SRC_DIR: String = "res://../docs/Personagens/"


## T-380: the Marco moved the images into one folder per character (docs/Personagens/<Nome - apelido>/): looks in the
## folder itself and then in its subfolders. Returns the absolute path (the flat one if nowhere: the caller reports it).
static func src_of(file: String) -> String:
	var root: String = ProjectSettings.globalize_path(SRC_DIR)
	if FileAccess.file_exists(root + file):
		return root + file
	for d in DirAccess.get_directories_at(root):
		if FileAccess.file_exists(root + d + "/" + file):
			return root + d + "/" + file
	return root + file


## T-393: prefer the version WITHOUT background (<name>_semfundo.png, made by blender/scripts/build_t393_semfundo.py next
## to each original); `--opaque` uses the originals (with the grey background) as before.
static var use_cutout: bool = true


## T-617: the 3 common rivals keep the dark studio background (the cutout leaves loose specks around the hair).
const KEEP_BACKGROUND: Array[String] = ["trovao_rosa", "dragao_aco", "lua_cromada"]


static func pick(file: String) -> String:
	if use_cutout and not KEEP_BACKGROUND.has(file.get_basename()):
		var cut: String = src_of(file.get_basename() + "_semfundo.png")
		if FileAccess.file_exists(cut):
			return cut
	return src_of(file)


const OUT_DIR: String = "res://assets/ui/portraits/"
const OUT_W: int = 512
const OUT_H: int = 640
const IDS: Array[String] = ["mechanic", "male_protagonist", "female_protagonist", "boss_kimono", "boss_yakuza",
	"boss_night_drift", "boss_veteran", "boss_punk_goth", "boss_suit", "chefe1",
	"trovao_rosa", "dragao_aco", "lua_cromada"]   # T-617: the 3 common rivals (one image each, no expressions)
const EXPRESSIONS: Array[String] = ["talk", "win", "lose", "angry"]
const RECTS: Dictionary = {
	"mechanic": [186, 0, 480],
	"male_protagonist": [271, 0, 560],
	"female_protagonist": [268, 0, 560],
	"boss_kimono": [253, 0, 600],
	"boss_yakuza": [207, 0, 620],
	"boss_night_drift": [296, 0, 600],
	"boss_veteran": [260, 0, 640],
	"boss_punk_goth": [285, 0, 560],
	"boss_suit": [260, 0, 620],
	"chefe1": [296, 0, 560],
	"trovao_rosa": [325, 45, 260],   # T-617: 896x1200 full body, head and shoulders like the bosses
	"dragao_aco": [320, 35, 260],
	"lua_cromada": [322, 45, 260],
}


func _cut(src_path: String, rect: Array, dst: String) -> Image:
	var img: Image = Image.load_from_file(src_path)
	if img == null:
		push_error("portrait: cannot open " + src_path)
		return null
	var w: int
	var x: int = 0
	var y: int = 0
	if rect.is_empty():
		w = img.get_width()
	else:
		w = int(rect[2])
		x = int(rect[0])
		y = int(rect[1])
	var h: int = int(round(float(w) * 1.25))
	x = clampi(x, 0, maxi(img.get_width() - w, 0))
	y = clampi(y, 0, maxi(img.get_height() - h, 0))
	img.convert(Image.FORMAT_RGBA8)
	var crop: Image = img.get_region(Rect2i(x, y, mini(w, img.get_width() - x), mini(h, img.get_height() - y)))
	crop.resize(OUT_W, OUT_H, Image.INTERPOLATE_LANCZOS)
	crop.save_png(ProjectSettings.globalize_path(OUT_DIR + dst))
	print("PORTRAIT ", dst, " <- ", src_path.get_file())
	return crop


func _initialize() -> void:
	var only: PackedStringArray = PackedStringArray()
	var sheet: String = ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.substr(7).split(",")
		elif a.begins_with("--sheet="):
			sheet = a.substr(8)
		elif a == "--opaque":
			use_cutout = false
	var rows: Array = []   # each: Array[Image] (neutral + expressions)
	for id in IDS:
		if not only.is_empty() and not only.has(id):
			continue
		var row: Array[Image] = []
		var base: String = pick(id + "_neutral.png")
		var neutral: Image
		if FileAccess.file_exists(base):
			neutral = _cut(base, [], id + ".png")
		else:
			neutral = _cut(pick(id + ".png"), RECTS[id] as Array, id + ".png")
		if neutral != null:
			row.append(neutral)
		for ex in EXPRESSIONS:
			var p: String = pick(id + "_" + ex + ".png")
			if FileAccess.file_exists(p):
				var im: Image = _cut(p, [], id + "_" + ex + ".png")
				if im != null:
					row.append(im)
		rows.append(row)
	if sheet != "" and not rows.is_empty():
		var cw: int = 200
		var ch: int = 250
		var cols: int = 5
		var sh := Image.create(cols * cw, rows.size() * ch, false, Image.FORMAT_RGBA8)
		for r in rows.size():
			for c in (rows[r] as Array).size():
				var t: Image = ((rows[r] as Array)[c] as Image).duplicate()
				t.convert(Image.FORMAT_RGBA8)
				t.resize(cw, ch, Image.INTERPOLATE_LANCZOS)
				sh.blit_rect(t, Rect2i(0, 0, cw, ch), Vector2i(c * cw, r * ch))
		sh.save_png(sheet)
		print("SHEET ", sheet)
	quit(0)
