class_name GoldFrame
extends PanelContainer
## T-328 kit: bevelled gold frame (light, base, dark, light bands) around a dark centre (KitStyle.GOLD_FRAME): the grade
## seal, portraits, the medal of the result seal. `accent` = the middle band (gold for S, silver A, bronze B, steel C);
## `set_glow(k)` adds a soft outer line in the accent (the S seal shines).

var style: KitStyle


static func make(accent: Color = KitPalette.GOLD, centre: Color = KitPalette.NAVY) -> GoldFrame:
	var g := GoldFrame.new()
	g.style.accent = accent
	g.style.tint = centre
	return g


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	style = KitStyle.make(KitStyle.Kind.GOLD_FRAME, KitPalette.NAVY, KitPalette.GOLD)
	add_theme_stylebox_override("panel", style)


func set_glow(k: float) -> void:
	style.lit = clampf(k, 0.0, 1.0)
