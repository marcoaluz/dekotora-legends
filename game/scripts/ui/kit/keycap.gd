class_name Keycap
extends Button
## T-328 kit: a chunky panel key (secondary actions, tabs): a top face over a darker skirt, the face sinks when pressed,
## lighter on hover, gold ring on keyboard/controller focus. The Button draws its own text (display font) and icon
## (a KamonIcon texture, tinted gold) on top of the KitStyle boxes, so it behaves like any Button.

var tint: Color = KitPalette.STEEL_DARK


static func make(txt: String, kamon: String = "", min_size: Vector2 = Vector2(150, 46), tint_: Color = KitPalette.STEEL_DARK) -> Keycap:
	var k := Keycap.new()
	k.tint = tint_
	k.text = txt.to_upper()
	k.custom_minimum_size = min_size
	if kamon != "":
		k.icon = KamonIcon.tex(kamon, false)
		k.add_theme_color_override("icon_normal_color", KitPalette.GOLD)
		k.add_theme_color_override("icon_hover_color", KitPalette.GOLD_LIGHT)
		k.add_theme_color_override("icon_pressed_color", KitPalette.GOLD_LIGHT)
		k.add_theme_color_override("icon_focus_color", KitPalette.GOLD_LIGHT)
		k.add_theme_constant_override("icon_max_width", 22)
	k._styles()
	return k


func _init() -> void:
	focus_mode = Control.FOCUS_ALL
	add_theme_font_override("font", KitPalette.display())
	add_theme_font_size_override("font_size", 19)
	add_theme_color_override("font_color", KitPalette.TEXT)
	add_theme_color_override("font_hover_color", Color.WHITE)
	add_theme_color_override("font_focus_color", Color.WHITE)
	add_theme_color_override("font_pressed_color", KitPalette.GOLD)
	add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	add_theme_constant_override("shadow_offset_y", 1)
	add_theme_constant_override("h_separation", 8)
	_styles()


func _styles() -> void:
	var normal := KitStyle.make(KitStyle.Kind.KEYCAP, tint)
	var hover := KitStyle.make(KitStyle.Kind.KEYCAP, tint)
	hover.lit = 1.0
	var down := KitStyle.make(KitStyle.Kind.KEYCAP, tint)
	down.pressed = true
	var off := KitStyle.make(KitStyle.Kind.KEYCAP, tint.darkened(0.4))
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.border_color = KitPalette.GOLD
	focus.set_border_width_all(2)
	focus.set_corner_radius_all(4)
	focus.expand_margin_left = 2
	focus.expand_margin_right = 2
	focus.expand_margin_top = 2
	focus.expand_margin_bottom = 2
	add_theme_stylebox_override("normal", normal)
	add_theme_stylebox_override("hover", hover)
	add_theme_stylebox_override("pressed", down)
	add_theme_stylebox_override("hover_pressed", down)
	add_theme_stylebox_override("disabled", off)
	add_theme_stylebox_override("focus", focus)
