class_name PortraitBack
extends Control
## T-393: the backdrop behind a character portrait. The portraits are now PNG with transparency (the grey background of
## the Meshy images was removed): without something behind, the bust would float on the box. Like the "photo of the
## driver" of RivalPortrait (docs/DIRECAO_UI.md: lacquered wood, gold), it is a soft studio light: radial gradient a bit
## lighter behind the head, darker at the edges, and (optional) the wine seigaiha very faint. The picture goes on top,
## clipped to the frame. Only visual.

enum Look { LACQUER, NIGHT }

const LOOKS: Dictionary = {
	Look.LACQUER: [Color("#5a2a24"), Color("#2a120c"), Color("#12060a")],   # light behind the head, middle, edge
	Look.NIGHT: [Color("#2c3a5c"), Color("#151d33"), Color("#07080c")],
}

var picture: TextureRect


## Wraps `pic` (its custom_minimum_size becomes the frame's): backdrop + picture on top, clipped.
static func make(pic: TextureRect, look: int = Look.LACQUER, pattern: bool = false) -> PortraitBack:
	var b := PortraitBack.new()
	b.name = "PortraitBack"
	b.custom_minimum_size = pic.custom_minimum_size
	b.size_flags_vertical = pic.size_flags_vertical
	b.size_flags_horizontal = pic.size_flags_horizontal
	b.clip_contents = true
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := TextureRect.new()
	bg.name = "Light"
	bg.texture = light_texture(look)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if pattern:
		var cols: Array = LOOKS[look] as Array
		var pat: ColorRect = JpPattern.rect(JpPattern.Kind.SEIGAIHA, Color(0, 0, 0, 0), Color(cols[0] as Color, 0.35),
			UiTheme.GOLD, 14.0, 0.15)
		pat.modulate = Color(1, 1, 1, 0.5)
		b.add_child(pat)
		pat.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pic.custom_minimum_size = Vector2.ZERO
	pic.size_flags_horizontal = Control.SIZE_FILL
	pic.size_flags_vertical = Control.SIZE_FILL
	b.add_child(pic)
	pic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.picture = pic
	return b


static var _cache: Dictionary = {}


## Radial light (cached per look): centre a little above the middle (behind the head).
static func light_texture(look: int) -> Texture2D:
	if _cache.has(look):
		return _cache[look] as Texture2D
	var cols: Array = LOOKS[look] as Array
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	g.colors = PackedColorArray([cols[0] as Color, cols[1] as Color, cols[2] as Color])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.34)
	t.fill_to = Vector2(1.08, 1.0)
	t.width = 64
	t.height = 80
	_cache[look] = t
	return t
