class_name MetalPlate
extends PanelContainer
## T-328 kit: brushed steel plate with chamfered corners and brass rivets (KitStyle.PLATE). The main panel of a screen
## (one per screen, two at most). Children are laid out inside the plate margins like any PanelContainer.
## `MetalPlate.well()` = a dark glass/LCD window to sink inside a plate (the groups of the result screen).

var style: KitStyle


static func make(tint: Color = KitPalette.STEEL_DARK, rivets: int = 4) -> MetalPlate:
	var p := MetalPlate.new()
	p.style.tint = tint
	p.style.rivets = rivets
	return p


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	style = KitStyle.make(KitStyle.Kind.PLATE)
	add_theme_stylebox_override("panel", style)


## Dark window sunk into a plate (LCD glass): a PanelContainer with KitStyle.GLASS.
static func well(tint: Color = KitPalette.NAVY) -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", KitStyle.make(KitStyle.Kind.GLASS, tint))
	return p
