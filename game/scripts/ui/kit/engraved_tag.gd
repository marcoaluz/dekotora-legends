class_name EngravedTag
extends PanelContainer
## T-328 kit: small brass/steel tag with the text ENGRAVED (letters darker than the metal, light line under them,
## like a stamped plate) and a screw at each end. Group titles, field names, "1º LUGAR".

const BRASS := Color("#a27a2c")

var label: Label
var style: KitStyle


static func make(txt: String, px: int = 12, tint: Color = BRASS) -> EngravedTag:
	var t := EngravedTag.new()
	t.set_text(txt)
	t.set_px(px)
	t.set_tint(tint)
	return t


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	style = KitStyle.make(KitStyle.Kind.TAG, BRASS)
	add_theme_stylebox_override("panel", style)
	label = KitPalette.label("", KitPalette.display(), 12, Color.BLACK)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_constant_override("shadow_offset_x", 0)
	label.add_theme_constant_override("shadow_offset_y", 1)
	add_child(label)
	set_tint(BRASS)


func set_text(txt: String) -> void:
	label.text = txt.to_upper()


func set_px(px: int) -> void:
	label.add_theme_font_size_override("font_size", px)


func set_tint(c: Color) -> void:
	style.tint = c
	label.add_theme_color_override("font_color", c.darkened(0.72))            # the cut, in the shade
	label.add_theme_color_override("font_shadow_color", Color(c.lightened(0.55), 0.55))   # lit lower edge of the cut
