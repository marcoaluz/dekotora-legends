extends SceneTree
## T-340: recorta a MESMA regiao de varios quadros e empilha um por linha (ver a onda do sequencial andando). Sem tela.
## Uso: godot --headless --path game -s res://tools_dev/crop_frames_t340.gd -- OUT_ABS.png X Y W H ESCALA IN1_ABS.png IN2_ABS.png ...
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var out: String = a[0]
	var r := Rect2i(int(a[1]), int(a[2]), int(a[3]), int(a[4]))
	var sc: int = int(a[5])
	var ins: Array = a.slice(6)
	var gap: int = 6
	var img := Image.create(r.size.x * sc, (r.size.y * sc + gap) * ins.size() - gap, false, Image.FORMAT_RGB8)
	img.fill(Color(0.1, 0.1, 0.1))
	for i in ins.size():
		var src := Image.load_from_file(String(ins[i]))
		src.convert(Image.FORMAT_RGB8)
		var c := src.get_region(r)
		c.resize(r.size.x * sc, r.size.y * sc, Image.INTERPOLATE_NEAREST)
		img.blit_rect(c, Rect2i(Vector2i.ZERO, c.get_size()), Vector2i(0, i * (r.size.y * sc + gap)))
	img.save_png(out)
	print("CROP ", out)
	quit()
