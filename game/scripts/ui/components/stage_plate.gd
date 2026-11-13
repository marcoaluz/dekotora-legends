class_name StagePlate
extends PanelContainer
## T-370: metal plate with the DURATION of a stage (m:ss; T-380: music + margin = the stage time, read from its music) and the music icon, in the visual language of
## the kit (docs/DIRECAO_UI.md: dark steel plate, gold edge, riveted corners). Used by the stage select and the editor.

var duration_label: Label


## `stage` = the StageDef; `big` = large digits (stage select), small = list row.
static func make(stage: StageDef, big: bool = true) -> StagePlate:
	var p := StagePlate.new()
	p.name = "StagePlate"
	var text: String = stage.stage_time_text() if stage != null and stage.has_music() else "–:––"
	var fs: int = 26 if big else 14
	p.add_theme_stylebox_override("panel", _steel(big))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	p.add_child(h)
	h.add_child(UiKit._icon_rect("volume-2", 20.0 if big else 12.0, UiTheme.GOLD))   # music icon
	p.duration_label = UiKit.heading(text, fs, Color("#f3f6fa"), false)
	p.duration_label.name = "Duration"
	h.add_child(p.duration_label)
	p.tooltip_text = Tr.t("stage.duration_tip")
	return p


static func _steel(big: bool) -> StyleBox:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#3a4150")
	sb.border_color = Color(UiTheme.GOLD, 0.85)
	sb.set_border_width_all(2 if big else 1)
	sb.set_corner_radius_all(4)
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 3
	sb.content_margin_left = 12.0 if big else 6.0
	sb.content_margin_right = sb.content_margin_left
	sb.content_margin_top = 4.0 if big else 1.0
	sb.content_margin_bottom = sb.content_margin_top
	return sb


## Four rivets in the corners (drawn over the steel).
func _draw() -> void:
	var c := Color("#aab2c2")
	for pt in [Vector2(5, 5), Vector2(size.x - 5, 5), Vector2(5, size.y - 5), Vector2(size.x - 5, size.y - 5)]:
		draw_circle(pt, 1.6, c)
