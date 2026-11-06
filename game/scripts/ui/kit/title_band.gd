class_name TitleBand
extends PanelContainer
## T-328 kit: the band behind a screen title: lacquer cloth with a double gold rim and folded tabs at both ends
## (KitStyle.BAND), like the painted banners of the menu. Wine for defeat, navy/lacquer for the others. Put the title
## (a GoldText) and, if wanted, a KamonIcon inside (`row`).

var style: KitStyle
var row: HBoxContainer


static func make(tint: Color = KitPalette.NAVY_LIGHT, rim: Color = KitPalette.GOLD) -> TitleBand:
	var b := TitleBand.new()
	b.style.tint = tint
	b.style.accent = rim
	return b


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	style = KitStyle.make(KitStyle.Kind.BAND, KitPalette.NAVY_LIGHT, KitPalette.GOLD)
	add_theme_stylebox_override("panel", style)
	row = HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 10)
	row.alignment = BoxContainer.ALIGNMENT_BEGIN
	add_child(row)
