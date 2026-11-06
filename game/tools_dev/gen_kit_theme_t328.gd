extends SceneTree
## T-328: writes the kit Theme (palette under the type "Kit" + the three fonts) to res://data/ui/theme.tres.
## Run once after changing KitPalette/KitTheme:  godot --headless --path game -s res://tools_dev/gen_kit_theme_t328.gd


func _init() -> void:
	var t: Theme = KitTheme.build()
	var err: int = ResourceSaver.save(t, KitPalette.THEME_PATH)
	print("KIT_THEME_T328 ", KitPalette.THEME_PATH, " err=", err, " cores=", t.get_color_list("Kit").size())
	quit(0 if err == OK else 1)
