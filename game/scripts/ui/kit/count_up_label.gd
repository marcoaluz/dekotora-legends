class_name CountUpLabel
extends Label
## T-328 kit: a number in panel digits (Share Tech Mono: digits do not dance while counting) that counts up to `target`
## like a slot counter (ease-out). Driven from outside (`set_k(k)`, k 0..1 from a ceremony clock) so the same input
## gives the same picture; `set_k(1)` shows the final value. Formats: yen, +yen, int, +int, race clock, percent.

enum Fmt { YEN, PLUS_YEN, INT, PLUS_INT, CLOCK, PCT }

var target: float = 0.0
var fmt: Fmt = Fmt.INT
var k: float = 1.0


static func make(value: float, fmt_: Fmt = Fmt.INT, px: int = 18, col: Color = KitPalette.LED_AMBER) -> CountUpLabel:
	var c := CountUpLabel.new()
	c.target = value
	c.fmt = fmt_
	c.add_theme_font_size_override("font_size", px)
	c.add_theme_color_override("font_color", col)
	c.add_theme_color_override("font_outline_color", Color(col, 0.22))
	c.add_theme_constant_override("outline_size", 4)
	c.set_k(1.0)
	return c


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_theme_font_override("font", KitPalette.mono())


## Text of a value in a format (pure, tests).
static func format(v: float, f: Fmt) -> String:
	match f:
		Fmt.YEN:
			return Tr.yen(roundi(v))
		Fmt.PLUS_YEN:
			return ("+" + Tr.yen(roundi(v))) if roundi(v) > 0 else Tr.yen(roundi(v))
		Fmt.PLUS_INT:
			return "+%d" % roundi(v)
		Fmt.CLOCK:
			return ResultText.race_clock(v)
		Fmt.PCT:
			return "%d%%" % roundi(v)
	return str(roundi(v))


## Value shown at k (ease-out cubic; exact target at k = 1).
func shown_value() -> float:
	if k >= 1.0:
		return target
	return target * (1.0 - pow(1.0 - clampf(k, 0.0, 1.0), 3.0))


func set_k(v: float) -> void:
	k = clampf(v, 0.0, 1.0)
	text = format(shown_value(), fmt)
