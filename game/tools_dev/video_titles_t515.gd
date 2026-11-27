extends SceneTree
## T-515: letreiros do trailer em PNG transparente (fontes do jogo: Saira ExtraCondensed / Barlow Semi Condensed), para o
## ffmpeg pôr por cima do vídeo com `overlay` (o ffmpeg deste PC não tem drawtext). Precisa de janela (sem --headless).
## Uso: godot --path game -s res://tools_dev/video_titles_t515.gd -- --json=ABS.json --out=ABS_DIR [--w=1920 --h=1080]
## JSON: [{"id": "t01", "title": "TEXTO GRANDE", "line": "frase menor", "pos": "low|center"}, ...] -> ABS_DIR/<id>.png

var _queue: Array = []
var _vp: SubViewport
var _out: String = ""
var _frames: int = 0
var _cur: Dictionary = {}
var _size := Vector2i(1920, 1080)


func _initialize() -> void:
	var json_path: String = ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--json="):
			json_path = a.substr(7)
		elif a.begins_with("--out="):
			_out = a.substr(6)
		elif a.begins_with("--w="):
			_size.x = int(a.substr(4))
		elif a.begins_with("--h="):
			_size.y = int(a.substr(4))
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(json_path))
	if parsed is Array:
		_queue = parsed
	DirAccess.make_dir_recursive_absolute(_out)
	_vp = SubViewport.new()
	_vp.size = _size
	_vp.transparent_bg = true
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_vp)


func _process(_delta: float) -> bool:
	if _frames == 0:
		if _queue.is_empty():
			return true
		_cur = _queue.pop_front()
		_build(_cur)
	_frames += 1
	if _frames >= 4:
		var img: Image = _vp.get_texture().get_image()
		var path: String = "%s/%s.png" % [_out, String(_cur.get("id", "t"))]
		img.save_png(path)
		print("LETREIRO: ", path)
		for c in _vp.get_children():
			c.queue_free()
		_frames = 0
	return false


func _label(text: String, font_path: String, px: int, col: Color, outline: int) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", load(font_path) as Font)
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color("#07080c"))
	l.add_theme_constant_override("outline_size", outline)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 4)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size = Vector2(_size.x, px * 1.5)
	return l


func _build(d: Dictionary) -> void:
	var k: float = minf(_size.y / 1080.0, _size.x / 1920.0 * 1.6)
	if d.has("small"):                              # marca discreta no canto (ex.: imagem ilustrativa)
		var sm := _label(String(d["small"]), "res://assets/fonts/BarlowSemiCondensed-Medium.ttf", int(26 * k), Color(0.91, 0.93, 0.96, 0.8), int(5 * k))
		sm.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		sm.size = Vector2(_size.x - 40 * k, 40 * k)
		sm.position = Vector2(0, _size.y - 64 * k)
		_vp.add_child(sm)
	var title: String = String(d.get("title", ""))
	var line: String = String(d.get("line", ""))
	var y: float = _size.y * (0.70 if String(d.get("pos", "low")) == "low" else 0.40)
	if title != "":
		var t := _label(title, "res://assets/fonts/SairaExtraCondensed-Black.ttf", int(96 * k), Color("#f5cc5a"), int(10 * k))
		t.position = Vector2(0, y)
		_vp.add_child(t)
		y += 118 * k
	if line != "":
		var l := _label(line, "res://assets/fonts/BarlowSemiCondensed-Bold.ttf", int(48 * k), Color("#e9eef5"), int(8 * k))
		l.position = Vector2(0, y)
		_vp.add_child(l)
