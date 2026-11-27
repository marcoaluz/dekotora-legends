class_name DemoBadge
extends PanelContainer
## T-519: the small, clear notice of the demo ("Demo: chefes 1 a 4"): a dark pill with a gold rim. `make()` returns null in
## the full game (GameEdition), so callers just skip it. Used on the title screen (top centre), the main menu home (bottom centre) and the Campaign header.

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


## Main menu / title: the notice at the top centre of the screen (does not take clicks). A full-width row centres it, so it
## stays centred whatever the parent's size is when it is added (the title screen has no size yet at that moment).
static func attach_top(parent: Control) -> DemoBadge:
	return _attach(parent, false)


## Main menu home: bottom centre (the top has the logo and the plates; the bottom middle is free on PC and phone).
static func attach_bottom(parent: Control) -> DemoBadge:
	return _attach(parent, true)


static func _attach(parent: Control, bottom: bool) -> DemoBadge:
	var b: DemoBadge = make()
	if b == null or parent == null:
		return null
	var row := HBoxContainer.new()
	row.name = "DemoBadgeRow"
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.anchor_left = 0.0
	row.anchor_right = 1.0
	row.anchor_top = 1.0 if bottom else 0.0
	row.anchor_bottom = row.anchor_top
	row.offset_top = -34.0 if bottom else 8.0
	row.offset_bottom = -12.0 if bottom else 30.0
	row.add_child(b)
	parent.add_child(row)
	return b
