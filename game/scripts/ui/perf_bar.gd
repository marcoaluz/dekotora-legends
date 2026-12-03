class_name PerfBar
extends Control
## T-600: one "before -> after" bar of the Oficina sheet (aceleracao, retomada, aderencia, frenagem, estabilidade,
## resistencia). Amber = what the truck has now; green = what the next level adds (only when it improves). The numbers
## are the real ones measured by PerfStats; `cur`/`nxt` are 0..1 between the all-N1 and the all-N5 truck.

var label: String = ""
var value_text: String = ""
var cur: float = 0.0
var nxt: float = 0.0
var changes: bool = false
var font_px: int = 12


static func make(label_: String, value_text_: String, cur_: float, nxt_: float, changes_: bool) -> PerfBar:
	var b := PerfBar.new()
	b.label = label_
	b.value_text = value_text_
	b.cur = clampf(cur_, 0.0, 1.0)
	b.nxt = clampf(nxt_, 0.0, 1.0)
	b.changes = changes_
	b.custom_minimum_size = Vector2(60, 30)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b


func _draw() -> void:
	var f: Font = KitPalette.display()
	var mono: Font = KitPalette.mono()
	var w: float = size.x
	var col_txt: Color = KitPalette.TEXT if changes else KitPalette.TEXT_DIM
	var vcol: Color = KitPalette.LED_GREEN if changes else KitPalette.LED_AMBER
	var vw: float = mono.get_string_size(value_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_px).x
	draw_string(mono, Vector2(w - vw, font_px + 1), value_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_px, vcol)
	# the name never runs under the number: smaller letter first, then cut with "..."
	var room: float = maxf(w - vw - 6.0, 10.0)
	var name_txt: String = label.to_upper()
	var px: int = font_px
	while px > 9 and f.get_string_size(name_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > room:
		px -= 1
	while name_txt.length() > 1 and f.get_string_size(name_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > room:
		name_txt = name_txt.substr(0, name_txt.length() - 2) + "…"
	draw_string(f, Vector2(0, font_px + 1), name_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, px, col_txt)
	var y: float = font_px + 6.0
	var h: float = maxf(size.y - y - 2.0, 6.0)
	draw_rect(Rect2(0, y, w, h), Color(0.02, 0.03, 0.05, 0.85))
	draw_rect(Rect2(0, y, w, h), KitPalette.STEEL.darkened(0.3), false, 1.0)
	var cw: float = (w - 2.0) * cur
	if cw > 0.5:
		draw_rect(Rect2(1, y + 1, cw, h - 2), KitPalette.LED_AMBER)
	if changes and nxt > cur:
		draw_rect(Rect2(1 + cw, y + 1, (w - 2.0) * (nxt - cur), h - 2), KitPalette.LED_GREEN)
	for i in range(1, 4):                                  # quarter marks (the 5 levels)
		var x: float = 1.0 + (w - 2.0) * float(i) / 4.0
		draw_line(Vector2(x, y + 1), Vector2(x, y + h - 1), Color(0, 0, 0, 0.45), 1.0)
