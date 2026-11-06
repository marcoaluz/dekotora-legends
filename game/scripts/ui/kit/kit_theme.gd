class_name KitTheme
extends RefCounted
## T-328: builds the kit Theme (palette under the type "Kit", the three fonts on Label/Button/LineEdit, sizes of the
## base 960x540). Saved once to game/data/ui/theme.tres by tools_dev/gen_kit_theme_t328.gd; screens load the file
## through KitPalette.theme(). Buttons of the kit draw their own material (KitStyle), so only fonts/colours live here.


static func build() -> Theme:
	var t := Theme.new()
	for k in KitPalette.ALL:
		t.set_color(String(k), "Kit", KitPalette.ALL[k])
	t.set_font("display", "Kit", KitPalette.display())
	t.set_font("display_black", "Kit", KitPalette.display(true))
	t.set_font("text", "Kit", KitPalette.text())
	t.set_font("text_bold", "Kit", KitPalette.text(true))
	t.set_font("mono", "Kit", KitPalette.mono())
	t.default_font = KitPalette.text()
	t.default_font_size = 14
	t.set_color("font_color", "Label", KitPalette.TEXT)
	t.set_font("font", "Button", KitPalette.display())
	t.set_font_size("font_size", "Button", 20)
	t.set_color("font_color", "Button", KitPalette.TEXT)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_focus_color", "Button", Color.WHITE)
	t.set_color("font_pressed_color", "Button", KitPalette.GOLD)
	t.set_color("font_disabled_color", "Button", KitPalette.TEXT_DIM)
	t.set_font("font", "LineEdit", KitPalette.text())
	t.set_constant("separation", "VBoxContainer", 6)
	t.set_constant("separation", "HBoxContainer", 8)
	return t
