extends SceneTree
## T-288: picture of the duel portrait as the band draws it (dark square, base layer, shirt layer x truck colour),
## big (2x the 256 px art) for 3 truck colours, mirrored as the player sees it. Needs a window.
##   godot --path game -s res://tools_dev/shot_bust_t288.gd -- --out=ABS.png [--old]
## --old = the T-186 bust + the T-199 overlay (antes), only while scripts/ui/duel_bust.gd exists.

const NEW_BASE := "res://assets/textures/duel/driver_base.png"
const NEW_SHIRT := "res://assets/textures/duel/driver_shirt.png"
const OLD_BASE := "res://assets/textures/people/bust_base.png"
const OLD_SHIRT := "res://assets/textures/people/bust_shirt.png"
const OLD_OVERLAY := "res://scripts/ui/duel_bust.gd"
const COLS: Array[Color] = [Color("#ff3d9a"), Color("#2f6fe0"), Color("#e8e4da")]
const CELL: float = 512.0

var _out: String = ""
var _old: bool = false


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			_out = a.substr(6)
		elif a == "--old":
			_old = true
	_run.call_deferred()


func _run() -> void:
	var base: Texture2D = _tex(OLD_BASE if _old else NEW_BASE)
	var shirt: Texture2D = _tex(OLD_SHIRT if _old else NEW_SHIRT)
	var overlay: Script = load(OLD_OVERLAY) as Script if (_old and ResourceLoader.exists(OLD_OVERLAY)) else null
	var vp := SubViewport.new()
	vp.size = Vector2i(int(CELL) * COLS.size(), int(CELL))
	vp.disable_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	var c := Control.new()
	c.size = Vector2(vp.size)
	c.draw.connect(func() -> void:
		c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(0.03, 0.02, 0.07))
		for i in COLS.size():
			var col: Color = COLS[i]
			var sq := Rect2(Vector2(CELL * i + 16.0, 16.0), Vector2(CELL - 32.0, CELL - 32.0))
			c.draw_rect(sq, col.darkened(0.55).lerp(Color(0.1, 0.1, 0.16), 0.4))
			c.draw_set_transform(sq.get_center(), 0.0, Vector2(-1.0, 1.0))      # player band: mirrored
			var art := Rect2(-sq.size * 0.5, sq.size)
			c.draw_texture_rect(base, art, false)
			c.draw_texture_rect(shirt, art, false, col.lerp(Color.WHITE, 0.08))
			if overlay != null:
				overlay.call("features", c, art, col.lerp(Color.WHITE, 0.08))
			c.draw_set_transform(Vector2.ZERO)
			c.draw_rect(sq, Color(1, 0.3, 0.6), false, 3.0))
	vp.add_child(c)
	get_root().add_child(vp)
	for i in 4:
		await process_frame
	var img: Image = vp.get_texture().get_image()
	print("BUST_T288 ", _out, " erro=", img.save_png(_out))
	quit()


func _tex(path: String) -> Texture2D:
	return ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path(path)))
