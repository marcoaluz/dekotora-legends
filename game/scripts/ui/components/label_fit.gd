class_name LabelFit
extends RefCounted
## T-312: a Label that must show its whole text in a box whose width comes from the layout (result screen: the
## record banner, part names in DANOS). Each time the label is resized it picks the largest font size from its base
## size down to `min_px` that fits on one line; if even `min_px` does not fit and `wrap` is on, it breaks into up to
## `max_lines` lines at `min_px` (the ellipsis stays only as a last resort). Width is fixed by the container (the
## label keeps a small minimum width), so changing the font size never changes the width: no layout loop.


## Font size (px) for `text` to fit `width` (pure): base_px .. min_px; min_px when nothing fits.
static func size_for(text: String, font: Font, base_px: int, min_px: int, width: float) -> int:
	if font == null or width <= 1.0:
		return base_px
	var px: int = base_px
	while px > min_px and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > width:
		px -= 1
	return px


## Prepares `l` (its font size override = the base size) and keeps it fitted from now on.
static func attach(l: Label, min_px: int, wrap: bool = false, max_lines: int = 2) -> Label:
	l.set_meta("fit_base_px", l.get_theme_font_size("font_size"))     # the override when there is one
	l.clip_text = true
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.custom_minimum_size.x = maxf(l.custom_minimum_size.x, 10.0)
	l.resized.connect(fit.bind(l, min_px, wrap, max_lines))
	return l


## Fits `l` to its current width (also called by the tests after setting a size).
static func fit(l: Label, min_px: int, wrap: bool = false, max_lines: int = 2) -> void:
	var w: float = l.size.x - 1.0
	if w <= 1.0:
		return
	var font: Font = l.get_theme_font("font")
	var base: int = int(l.get_meta("fit_base_px", 13))
	var px: int = size_for(l.text, font, base, min_px, w)
	var changed: bool = false
	if l.get_theme_font_size("font_size") != px:
		l.add_theme_font_size_override("font_size", px)
		changed = true
	var too_long: bool = font != null and font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > w
	var want_wrap: bool = wrap and too_long
	if want_wrap != (l.autowrap_mode != TextServer.AUTOWRAP_OFF):
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if want_wrap else TextServer.AUTOWRAP_OFF
		l.max_lines_visible = max_lines if want_wrap else -1
		l.clip_text = not want_wrap
		# Godot: a wrapping Label with clip/overrun on reports a 1 px minimum height (the row would never grow).
		l.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING if want_wrap else TextServer.OVERRUN_TRIM_ELLIPSIS
		changed = true
	if changed and l.is_inside_tree():
		# This runs inside the parent's sort, which ignores a new queue_sort: ask again on the next idle so the row
		# takes the new height (2 lines) instead of trimming the second line.
		l.update_minimum_size.call_deferred()


## True when the label shows its whole text at its current size and wrap state (tests).
static func fits(l: Label) -> bool:
	var font: Font = l.get_theme_font("font")
	var px: int = l.get_theme_font_size("font_size")
	if font == null:
		return true
	if l.autowrap_mode == TextServer.AUTOWRAP_OFF:
		return font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x <= l.size.x
	var lh: float = maxf(font.get_height(px), 1.0)
	var lines: int = roundi(font.get_multiline_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, l.size.x, px).y / lh)
	if l.max_lines_visible >= 0 and lines > l.max_lines_visible:
		return false
	var need: float = lines * lh + (lines - 1) * l.get_theme_constant("line_spacing")
	return l.size.y + 1.0 >= need                  # tall enough: the last line is not trimmed
