class_name WeatherIcon
extends Control
## T-380: drawn icon of the time of day and the weather of a stage (no image file, no text): sun (day), sun on the horizon
## (dusk), moon (night); with rain, a cloud with drops and a lightning bolt in front. Kit colours (docs/DIRECAO_UI.md):
## gold for the sun, cream for the moon, steel for the cloud, cyan drops, amber bolt.

var time_id: String = "night"
var rain: bool = false


static func make(time: String, wet: bool, side: float = 26.0) -> WeatherIcon:
	var w := WeatherIcon.new()
	w.name = "WeatherIcon"
	w.time_id = time
	w.rain = wet
	w.custom_minimum_size = Vector2(side, side)
	w.mouse_filter = Control.MOUSE_FILTER_IGNORE
	w.tooltip_text = Tr.t(RaceClimate.key(time + ("_rain" if wet else "")))
	return w


## Climate id ("day_rain"...) -> icon.
static func of_climate(climate: String, side: float = 26.0) -> WeatherIcon:
	return make(String(RaceClimate.time_id(climate)), RaceClimate.rain(climate), side)


func _draw() -> void:
	var s: float = minf(size.x, size.y)
	var o := Vector2((size.x - s) * 0.5, (size.y - s) * 0.5)
	var gold := Color("#f5cc5a")
	var dark := Color("#8a5a12")
	match time_id:
		"day":
			var c: Vector2 = o + Vector2(s * 0.42, s * 0.40) if rain else o + Vector2(s * 0.5, s * 0.5)
			var r: float = s * (0.17 if rain else 0.22)
			for i in 8:
				var a: float = TAU * float(i) / 8.0
				draw_line(c + Vector2.from_angle(a) * r * 1.35, c + Vector2.from_angle(a) * r * 1.85, gold, maxf(s * 0.06, 1.0), true)
			draw_circle(c, r, gold)
			draw_arc(c, r, 0.0, TAU, 24, dark, maxf(s * 0.04, 1.0), true)
		"dusk", "dawn":                                          # T-518: dawn = the same sun, pale rays and a cool horizon
			var dawn: bool = time_id == "dawn"
			var hz: float = o.y + s * (0.50 if rain else 0.62)
			var c2 := Vector2(o.x + s * 0.5, hz)
			var r2: float = s * 0.24
			draw_arc(c2, r2, PI, TAU, 24, Color("#ffe08a") if dawn else gold, r2, false)   # half sun (filled by a thick arc)
			for i in 5:
				var a2: float = PI + PI * (float(i) + 0.5) / 5.0
				draw_line(c2 + Vector2.from_angle(a2) * r2 * 1.25, c2 + Vector2.from_angle(a2) * r2 * (1.95 if dawn else 1.7),
					Color("#ffd27a") if dawn else Color("#cf8a4c"), maxf(s * 0.05, 1.0), true)
			draw_line(Vector2(o.x + s * 0.1, hz), Vector2(o.x + s * 0.9, hz), Color("#7fb2e0") if dawn else Color("#a8343f"), maxf(s * 0.06, 1.0), true)
		_:
			var c3: Vector2 = o + Vector2(s * 0.40, s * 0.38) if rain else o + Vector2(s * 0.48, s * 0.48)
			var r3: float = s * (0.18 if rain else 0.24)
			draw_circle(c3, r3, Color("#f1e8d2"))
			draw_circle(c3 + Vector2(r3 * 0.55, -r3 * 0.35), r3 * 0.85, Color("#0b1222"))   # crescent: cut by the night colour
	if rain:
		var cloud := Color("#8a93a8")
		var base: float = o.y + s * 0.58
		for b in [[0.36, 0.13], [0.55, 0.17], [0.72, 0.12]]:
			draw_circle(Vector2(o.x + s * b[0], base - s * 0.04), s * b[1], cloud)
		draw_rect(Rect2(o.x + s * 0.24, base - s * 0.06, s * 0.6, s * 0.12), cloud)
		var drop := Color("#21e6ff")
		for d in [0.32, 0.50, 0.68]:
			var p := Vector2(o.x + s * d, base + s * 0.16)
			draw_line(p, p + Vector2(-s * 0.04, s * 0.13), drop, maxf(s * 0.05, 1.0), true)
		var bolt := PackedVector2Array([Vector2(0.62, 0.50), Vector2(0.50, 0.74), Vector2(0.58, 0.74), Vector2(0.50, 0.96),
			Vector2(0.72, 0.66), Vector2(0.63, 0.66), Vector2(0.70, 0.50)])
		for i in bolt.size():
			bolt[i] = o + bolt[i] * s
		draw_colored_polygon(bolt, Color("#ffb347"))
