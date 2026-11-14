class_name HudTrim
extends Control
## T-410: a thin decorative strip of the in-game language for the Control screens (pause, results): the same drawing as
## the HUD (HudFrame), as a node that can sit in a VBox. Kinds: "wave" (seigaiha band with gold diamonds at the ends),
## "hazard" (warning tape), "rule" (gold hairline with a diamond and LED dots in the middle). Mouse ignored, no input,
## one `_draw`, redrawn only when resized: no cost while the screen is idle.

var kind: String = "wave"
var tint: Color = KitPalette.GOLD


static func make(kind_: String, height: float = 10.0, tint_: Color = KitPalette.GOLD) -> HudTrim:
	var t := HudTrim.new()
	t.kind = kind_
	t.tint = tint_
	t.custom_minimum_size = Vector2(0, height)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


func _ready() -> void:
	HudFrame.sync()
	resized.connect(queue_redraw)


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	match kind:
		"wave":
			HudFrame.wave_field(self, r.grow_individual(-12.0, 0.0, -12.0, 0.0), Color(tint, 0.28), 11.0)
			HudFrame.diamond(self, Vector2(5.0, r.size.y * 0.5), 3.0, Color(tint, 0.85))
			HudFrame.diamond(self, Vector2(r.size.x - 5.0, r.size.y * 0.5), 3.0, Color(tint, 0.85))
		"hazard":
			HudFrame.hazard(self, r, Color(tint, 0.9), Color(0.05, 0.05, 0.08, 0.9), 4.0)
		"rule":
			if r.size.y < 7.0:
				return
			var y: float = r.size.y - 5.0
			var c: float = r.size.x * 0.5
			draw_line(Vector2(6.0, y), Vector2(c - 22.0, y), Color(tint, 0.55), 1.0)
			draw_line(Vector2(c + 22.0, y), Vector2(r.size.x - 6.0, y), Color(tint, 0.55), 1.0)
			HudFrame.diamond(self, Vector2(c, y), 3.5, tint)
			HudFrame.led_row(self, Vector2(c - 14.0, y), 2, 28.0, 2, KitPalette.NEON, 1.2)
