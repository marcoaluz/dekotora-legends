class_name ResultBar
extends Control
## T-310: one condition bar of the result screen (Motor / Direção / Carga): label on the left, percentage on the
## right and a bar under them that fills (`fill` 0..1 from the ceremony) up to `pct`. Colours like the HUD/old
## screen: green from 80%, amber from 50%, red below.

const H: float = 22.0

var label: String = ""
var pct: int = 100
var fill: float = 1.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(120, H)


static func color_for(p: int) -> Color:
	return UiTheme.GOOD if p >= 80 else (UiTheme.WARN if p >= 50 else UiTheme.BAD)


func set_fill(k: float) -> void:
	if absf(k - fill) > 0.0005:
		fill = clampf(k, 0.0, 1.0)
		queue_redraw()


## Percentage shown now (counts up with the bar).
func shown_pct() -> int:
	return roundi(float(pct) * fill)


func _draw() -> void:
	var f: Font = UiTheme.heading_font(true)
	var col: Color = color_for(pct)
	draw_string(f, Vector2(0, 12), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, UiTheme.TEXT_DIM)
	draw_string(f, Vector2(0, 12), "%d%%" % shown_pct(), HORIZONTAL_ALIGNMENT_RIGHT, size.x, 14, col)
	var r := Rect2(0, 15, size.x, 5)
	draw_rect(r, Color(1, 1, 1, 0.08))
	var w: float = r.size.x * clampf(float(pct) / 100.0, 0.0, 1.0) * fill
	if w > 0.5:
		draw_rect(Rect2(r.position, Vector2(w, r.size.y)), col)
		draw_rect(Rect2(r.position, Vector2(w, 1.5)), Color(1, 1, 1, 0.25))      # metallic top light
