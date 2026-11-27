extends SceneTree
## T-515: folha de contato COM LEGENDA embaixo de cada imagem (fonte do kit de UI). Precisa de janela (sem --headless).
## Uso: godot --path game -s res://tools_dev/labeled_sheet_t515.gd -- --out=ABS.png [--cols=4] [--w=480] [--title=Texto]
##        "ABS1.png|legenda 1" "ABS2.png|legenda 2" ...

const PAD: int = 6
const LABEL_H: int = 30
const TITLE_H: int = 44

var _out: String = ""
var _frames: int = 0
var _vp: SubViewport


func _initialize() -> void:
	var cols: int = 4
	var w: int = 480
	var title: String = ""
	var items: Array = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			_out = a.substr(6)
		elif a.begins_with("--cols="):
			cols = int(a.substr(7))
		elif a.begins_with("--w="):
			w = int(a.substr(4))
		elif a.begins_with("--title="):
			title = a.substr(8)
		else:
			var p: PackedStringArray = a.split("|")
			items.append([p[0], p[1] if p.size() > 1 else p[0].get_file()])
	var imgs: Array[Image] = []
	var h: int = 0
	for it in items:
		var im := Image.load_from_file(String(it[0]))
		if im == null:
			continue
		im.resize(w, int(round(float(im.get_height()) * w / im.get_width())), Image.INTERPOLATE_LANCZOS)
		h = maxi(h, im.get_height())
		imgs.append(im)
	var rows: int = ceili(float(imgs.size()) / cols)
	var top: int = TITLE_H if title != "" else 0
	var size := Vector2i(cols * (w + PAD) + PAD, top + rows * (h + LABEL_H + PAD) + PAD)
	_vp = SubViewport.new()                         # tamanho exato, sem depender da janela
	_vp.size = size
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_vp)
	var bg := ColorRect.new()
	bg.color = Color("#07080c")
	bg.size = Vector2(size)
	_vp.add_child(bg)
	var font: Font = load("res://assets/fonts/BarlowSemiCondensed-Bold.ttf") as Font
	if title != "":
		var t := Label.new()
		t.text = title
		t.position = Vector2(PAD, 6)
		t.add_theme_font_override("font", font)
		t.add_theme_font_size_override("font_size", 26)
		t.add_theme_color_override("font_color", Color("#f5cc5a"))
		_vp.add_child(t)
	for i in imgs.size():
		var x: int = PAD + (i % cols) * (w + PAD)
		var y: int = top + PAD + (i / cols) * (h + LABEL_H + PAD)
		var tr := TextureRect.new()
		tr.texture = ImageTexture.create_from_image(imgs[i])
		tr.position = Vector2(x, y)
		_vp.add_child(tr)
		var l := Label.new()
		l.text = String(items[i][1])
		l.position = Vector2(x + 2, y + imgs[i].get_height() + 2)
		l.add_theme_font_override("font", font)
		l.add_theme_font_size_override("font_size", 19)
		l.add_theme_color_override("font_color", Color("#e9eef5"))
		_vp.add_child(l)


func _process(_delta: float) -> bool:
	_frames += 1
	if _frames == 6:
		var img: Image = _vp.get_texture().get_image()
		img.save_png(_out)
		print("FOLHA: ", _out, " ", img.get_size())
		return true
	return false
