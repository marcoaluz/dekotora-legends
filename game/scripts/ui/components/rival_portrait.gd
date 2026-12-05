class_name RivalPortrait
extends PanelContainer
## T-301: the rival's "photo" in the style of the T-300 menu: lacquered plate with a gold frame, a wine seigaiha behind
## the picture, the crest (a gold letter, T-309: no kanji in the UI) and the name / truck underneath. With a 3D figure (RivalDef.figure, e.g. the
## Marco's Rival1) it shows the portrait rendered from that model; without it, the drawn driver of the duel bands
## (T-288: base layer + happi coat tinted with the rival's paint).

const BUST_BASE := "res://assets/textures/duel/driver_base.png"
const BUST_SHIRT := "res://assets/textures/duel/driver_shirt.png"

var rival: RivalDef
var caption: String = ""
var picture: TextureRect
var uses_figure: bool = false
var compact: bool = false                 # small horizontal plate (photo on the left, texts on the right)


static func make(rv: RivalDef, caption_text: String = "", w: float = 150.0, small: bool = false) -> RivalPortrait:
	var p := RivalPortrait.new()
	p.name = "RivalPortrait"
	p.rival = rv
	p.caption = caption_text
	p.compact = small
	p.custom_minimum_size = Vector2(w, 0)
	p.size_flags_vertical = Control.SIZE_SHRINK_BEGIN if not small else Control.SIZE_SHRINK_CENTER
	return p


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb: StyleBoxFlat = UiTheme.box(Color("#2a120c"), UiTheme.GOLD, 2, 6, 6)
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 5
	add_theme_stylebox_override("panel", sb)
	var box: BoxContainer = HBoxContainer.new() if compact else VBoxContainer.new()
	box.add_theme_constant_override("separation", 6 if compact else 2)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)
	var v: BoxContainer = box
	if caption != "" and not compact:
		var cap: Label = UiTheme.label(caption.to_upper(), 10, Color("#d8c39a"))
		cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(cap)
	var frame := Control.new()
	frame.custom_minimum_size = Vector2(40, 48) if compact else Vector2(custom_minimum_size.x - 12.0, (custom_minimum_size.x - 12.0) * 1.2)
	frame.clip_contents = true
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(frame)
	var bg: ColorRect = JpPattern.rect(JpPattern.Kind.SEIGAIHA, Color(0.2, 0.03, 0.07), Color(0.42, 0.1, 0.15), UiTheme.GOLD, 14.0, 0.25)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.add_child(bg)
	var path: String = RivalFigure.portrait_path(rival.figure) if rival != null else ""
	if rival != null and rival.portrait != "" and ResourceLoader.exists(rival.portrait):   # T-314: retrato do editor de rivais
		path = rival.portrait
	uses_figure = path != ""
	picture = TextureRect.new()
	picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(picture)
	if uses_figure:
		picture.texture = load(path) as Texture2D
	elif ResourceLoader.exists(BUST_BASE) and ResourceLoader.exists(BUST_SHIRT):
		picture.texture = load(BUST_BASE) as Texture2D
		var shirt := TextureRect.new()
		shirt.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		shirt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		shirt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		shirt.texture = load(BUST_SHIRT) as Texture2D
		shirt.modulate = rival.paint if rival != null else Color.WHITE
		shirt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.add_child(shirt)
	var edge := ReferenceRect.new()                     # thin inner gold line around the picture
	edge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	edge.border_color = Color(UiTheme.GOLD, 0.8)
	edge.border_width = 1.5
	edge.editor_only = false
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(edge)
	if uses_figure and compact:                         # small plate: the face, not the whole bust
		picture.stretch_mode = TextureRect.STRETCH_SCALE
		var at := AtlasTexture.new()
		at.atlas = picture.texture
		var tw: float = float(picture.texture.get_width())
		var th: float = float(picture.texture.get_height())
		at.region = Rect2(tw * 0.25, tw * 0.1, tw * 0.5, tw * 0.6)
		var key: String = path.get_file().get_basename()
		if CharacterPortrait.FACE.has(key):            # T-618: the common rivals' face sits lower (full-body source)
			var f: Rect2 = CharacterPortrait.face_region(path, tw, th)
			at.region = Rect2(f.position, Vector2(f.size.x, f.size.x * 1.2))
		picture.texture = at
	if rival == null:
		return
	if compact:
		var side := VBoxContainer.new()
		side.add_theme_constant_override("separation", -3)
		side.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		box.add_child(side)
		if caption != "":
			side.add_child(UiTheme.label(caption.to_upper(), 9, Color("#d8c39a")))
		v = side
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	row.alignment = BoxContainer.ALIGNMENT_CENTER if not compact else BoxContainer.ALIGNMENT_BEGIN
	v.add_child(row)
	if rival.crest != "":
		var k := Label.new()
		k.text = rival.crest
		k.add_theme_font_override("font", UiTheme.heading_font(true))
		k.add_theme_font_size_override("font_size", 18)
		k.add_theme_color_override("font_color", UiTheme.GOLD)
		row.add_child(k)
	var names := VBoxContainer.new()
	names.add_theme_constant_override("separation", -4)
	row.add_child(names)
	var n: Label = UiTheme.label(RivalDef.shown_name(rival), 14, UiTheme.TEXT)
	n.add_theme_font_override("font", UiTheme.heading_font(true))
	names.add_child(n)
	if rival.truck_key != "":
		names.add_child(UiTheme.label(Tr.t(rival.truck_key), 10, UiTheme.GOLD.lerp(Color.WHITE, 0.4)))
