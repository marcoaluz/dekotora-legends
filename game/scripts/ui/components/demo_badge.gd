class_name DemoBadge
extends PanelContainer
## T-519: the small, clear notice of the demo ("Demo: chefes 1 a 4"): a dark pill with a gold rim. `make()` returns null in
## the full game (GameEdition), so callers just skip it. Used in the main menu (top centre) and in the Campaign header.

const SIZE: int = 13


static func make() -> DemoBadge:
	var key: String = GameEdition.current().banner_key
	if not GameEdition.is_demo() or key == "":
		return null
	var b := DemoBadge.new()
	b.name = "DemoBadge"
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_theme_stylebox_override("panel", UiTheme.box(Color(0.03, 0.03, 0.05, 0.82), Color(UiTheme.GOLD, 0.75), 1, 9, 5))
	var l: Label = UiTheme.label(Tr.t(key), SIZE, UiTheme.GOLD)
	l.name = "Text"
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(l)
	return b


## Main menu: the notice at the top centre of the screen, above the menu art (does not take clicks).
static func attach_top(parent: Control) -> DemoBadge:
	var b: DemoBadge = make()
	if b == null or parent == null:
		return null
	parent.add_child(b)
	b.set_anchors_preset(Control.PRESET_CENTER_TOP)
	b.grow_horizontal = Control.GROW_DIRECTION_BOTH
	b.offset_top = 10.0
	return b
