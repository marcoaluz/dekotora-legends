extends SceneTree
## T-479: contact sheets of the boss frames made with the REAL component (BossPortrait + shaders) in an off-screen
## SubViewport, plus a GIF of the N2 animation. Needs a window (not --headless):
##   godot --path game -s res://tools_dev/boss_frames_sheet_t479.gd -- --out=ABS_DIR [--no-gif]
## Writes folha_contato.png (12 frames, N1 next to N2, round and rect, dark and light background), folha_<id>.png (each
## boss big), animacao_n2.gif and animacao_quadro_N.png (4 instants of the same animation).

const Gif := preload("res://tools_dev/gif_writer.gd")
const IDS: Array[String] = ["daigo_tanaka", "reika_nakamura", "takeshi_mori", "ren_kurogane", "miyuki_kanzaki", "renji_kuroda", "daichi_shirogane"]
const STAGE: Dictionary = {1: 1, 2: 6}            # level -> a stage of that level
const T_STILL: float = 2.0                        # instant of the still sheets (no shine crossing, details visible)

var out_dir: String = ""


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.trim_prefix("--out=")
	if out_dir == "":
		push_error("T479 sheet: --out=ABS_DIR is required")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run.call_deferred()


func _run() -> void:
	await _contact_sheet()
	for id in IDS:
		await _boss_sheet(id)
	if not "--no-gif" in OS.get_cmdline_user_args():
		await _gif()
	print("T479 sheets written in ", out_dir)
	quit()


func _vp(sz: Vector2i, bg: Color) -> SubViewport:
	var vp := SubViewport.new()
	vp.size = sz
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var r := ColorRect.new()
	r.color = bg
	r.size = Vector2(sz)
	vp.add_child(r)
	return vp


func _shot(vp: SubViewport, path: String) -> Image:
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var img: Image = vp.get_texture().get_image()
	if path != "":
		img.save_png(path)
	return img


func _label(parent: Node, txt: String, pos: Vector2, px: int, col: Color, w: float = 0.0, bold: bool = false) -> void:
	var l: Label = KitPalette.label(txt, KitPalette.display() if bold else KitPalette.text(true), px, col)
	l.position = pos
	if w > 0.0:
		l.size = Vector2(w, px * 1.6)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(l)


func _portrait(parent: Node, id: String, level: int, shape: BossFrames.Shape, rect: Rect2, t: float = T_STILL) -> BossPortrait:
	var bp := BossPortrait.new()
	bp.position = rect.position
	bp.size = rect.size
	bp.custom_minimum_size = rect.size
	parent.add_child(bp)
	bp.set_frame(BossFrames.for_level(id, level), shape)
	bp.set_reduced(false)
	bp.set_process(false)
	bp.apply_time(t)
	return bp


func _name(id: String) -> String:
	var c: CharacterDef = CharacterRegistry.find(id)
	return c.display_name if c != null else id


func _contact_sheet() -> void:
	var cell_r := Vector2(184, 184)
	var cell_q := Vector2(148, 185)
	var panel_w: float = cell_r.x * 2.0 + cell_q.x * 2.0 + 50.0
	var row_h: float = 214.0
	var vp: SubViewport = _vp(Vector2i(int(170 + panel_w * 2 + 30), int(86 + row_h * 8)), KitPalette.STEEL_DARK)
	var c: Control = vp.get_child(0)
	_label(c, "MOLDURAS DOS CHEFES (T-479) · N1 = fases 1-5 · N2 = fases 6-10 · única = fases 11 e 12", Vector2(20, 4), 22, KitPalette.GOLD, 0.0, true)
	for side in 2:
		var x0: float = 170.0 + side * (panel_w + 15.0)
		var bg := ColorRect.new()
		bg.color = KitPalette.NIGHT if side == 0 else KitPalette.PAPER
		bg.position = Vector2(x0, 66)
		bg.size = Vector2(panel_w, row_h * 8 + 10)
		c.add_child(bg)
		_label(c, "FUNDO ESCURO" if side == 0 else "FUNDO CLARO", Vector2(x0, 42), 15, KitPalette.TEXT_DIM, panel_w)
	for r in IDS.size() + 1:
		var y: float = 76.0 + r * row_h
		var id: String = IDS[r] if r < IDS.size() else "generic"
		_label(c, _name(id) if r < IDS.size() else "moldura genérica do kit", Vector2(12, y + 70), 17, KitPalette.TEXT, 0.0, true)
		_label(c, ("chefe %d" % (r + 1)) if r < IDS.size() else "sem moldura / sem retrato", Vector2(12, y + 96), 13, KitPalette.TEXT_DIM)
		for side in 2:
			var x: float = 180.0 + side * (panel_w + 15.0)
			var ink: Color = KitPalette.TEXT_DIM if side == 0 else KitPalette.INK
			var slots: Array = [[1, BossFrames.Shape.ROUND], [2, BossFrames.Shape.ROUND], [1, BossFrames.Shape.RECT], [2, BossFrames.Shape.RECT]]
			for s in slots:
				var cell: Vector2 = cell_r if s[1] == BossFrames.Shape.ROUND else cell_q
				var single: bool = r == 5 or r == 6
				if r == IDS.size():
					if s[0] == 1:
						_portrait(c, "sem_personagem", 1, s[1], Rect2(Vector2(x, y), cell))
						_label(c, "genérica", Vector2(x, y + cell.y + 2), 12, ink, cell.x)
				elif s[0] == 1 and single:
					_label(c, "só N2\n(nível único)", Vector2(x, y + 70), 13, ink, cell.x)
				else:
					_portrait(c, id, s[0], s[1], Rect2(Vector2(x, y), cell))
					var cap: String = ("única · fase %d" % (11 if r == 5 else 12)) if single else ("N1 · fases 1-5" if s[0] == 1 else "N2 · fases 6-10")
					_label(c, cap, Vector2(x, y + cell.y + 2), 12, ink, cell.x)
				x += cell.x + 12.0
	await _shot(vp, out_dir.path_join("folha_contato.png"))
	vp.queue_free()


func _boss_sheet(id: String) -> void:
	var single: bool = id == "renji_kuroda" or id == "daichi_shirogane"
	var rd := Vector2(360, 360)
	var rq := Vector2(290, 362)
	var vp: SubViewport = _vp(Vector2i(1420 if not single else 760, 470), KitPalette.NIGHT)
	var c: Control = vp.get_child(0)
	_label(c, _name(id) + ("  ·  moldura única (N2)" if single else "  ·  N1 (fases 1-5) e N2 (fases 6-10)"), Vector2(20, 12), 24, KitPalette.GOLD, 0.0, true)
	var x: float = 20.0
	for lvl in ([2] if single else [1, 2]):
		_portrait(c, id, lvl, BossFrames.Shape.ROUND, Rect2(Vector2(x, 70), rd))
		x += rd.x + 20.0
	for lvl in ([2] if single else [1, 2]):
		_portrait(c, id, lvl, BossFrames.Shape.RECT, Rect2(Vector2(x, 70), rq))
		x += rq.x + 20.0
	await _shot(vp, out_dir.path_join("folha_%s.png" % id))
	vp.queue_free()


## 45 frames = one full shine period (4.5 s) at 10 fps: loops without a jump.
func _gif() -> void:
	var cell: float = 150.0
	var vp: SubViewport = _vp(Vector2i(int(IDS.size() * (cell + 10) + 10), int(cell + 20)), KitPalette.NIGHT)
	var c: Control = vp.get_child(0)
	var parts: Array[BossPortrait] = []
	for i in IDS.size():
		parts.append(_portrait(c, IDS[i], 2, BossFrames.Shape.ROUND, Rect2(Vector2(10 + i * (cell + 10), 10), Vector2(cell, cell)), 0.0))
	var gif = Gif.new(vp.size.x, vp.size.y, 10)
	var keep: Array[int] = [3, 6, 10, 25]
	for f in 45:
		for p in parts:
			p.apply_time(f * 0.1)
		var img: Image = await _shot(vp, "")
		gif.add_frame(img)
		if keep.has(f):
			img.save_png(out_dir.path_join("animacao_quadro_%d.png" % keep.find(f)))
	gif.save(out_dir.path_join("animacao_n2.gif"))
	vp.queue_free()
