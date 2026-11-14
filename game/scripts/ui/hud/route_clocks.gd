class_name RouteClocks
extends Control
## T-202: top right of the race HUD. Two clocks with their labels (T-309: the kanji labels of the original were removed):
## TEMPO DE PERCURSO (counts up) and TEMPO RESTANTE (= delivery deadline, counts down; yellow under
## 30 s, red blinking under 15 s). Under them the route progress bar with a numbered marker per truck (1-2 in a duel,
## 3-4 in a convoy: the number is the start slot; you = pink, the route rival = gold) and the finish flag; then the
## distance to the destination and the gap to the rival. Local size HudLayout.CLOCKS (shorter without a deadline).

const BAR_X0: float = 8.0
const BAR_X1: float = HudLayout.CLOCKS.x - 16.0

var sim: RaceSim
var player: int = 0
var rival: int = -1
var _tq: Array = []                         # T-410: text queue (drawn after the shapes, see HudStyle.qtext)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = HudLayout.CLOCKS


func _process(_delta: float) -> void:
	queue_redraw()


func height() -> float:
	return HudLayout.CLOCKS.y if sim != null and sim.deadline > 0.0 else HudLayout.CLOCKS.y - 19.0


func _draw() -> void:
	if sim == null or sim.trucks.is_empty():
		return
	var w: float = HudLayout.CLOCKS.x
	HudFrame.plate(self, Rect2(0, 0, w, height()), KitPalette.GOLD)             # T-410: chamfered plate, gold LED bar
	HudFrame.wave_field(self, Rect2(6, 4, w - 10.0, height() - 8.0), Color(KitPalette.GOLD, 0.075), 10.0)
	var run: float = sim.time if sim.deadline <= 0.0 else minf(sim.time, sim.deadline)
	var y: float = 0.0
	_clock_row(y, "clock", Tr.t("hud.clock.run"), HudStyle.clock(run), Color.WHITE)
	y += 19.0
	if sim.deadline > 0.0:
		var left: float = sim.time_left()
		var col: Color = Color.WHITE
		if left < 15.0:
			col = HudStyle.BAD_COL if int(Time.get_ticks_msec() / 250) % 2 == 0 else Color.WHITE
		elif left < 30.0:
			col = HudStyle.WARN_COL
		_clock_row(y, "hourglass", Tr.t("hud.clock.left"), HudStyle.clock(left), col)
		y += 19.0
	_progress(y + 12.0)
	_footer(y + 30.0)
	HudStyle.flush(self, _tq)


## One clock: icon + label on the left, the value in the LED-display font (Share Tech Mono) with the unlit digits
## ghosted behind it, like the display of a tachograph.
func _clock_row(y: float, icon: String, label: String, value: String, col: Color) -> void:
	HudIcons.draw(self, icon, Vector2(13.0, y + 10.0), 5.0, Color(KitPalette.GOLD, 0.95))
	HudStyle.qtext(_tq, HudFrame.text_font(), Vector2(21.0, y + 13.0), label, 7, KitPalette.TEXT_DIM)
	var f: Font = HudFrame.mono()
	var right: float = HudLayout.CLOCKS.x - 7.0
	var ghost: String = "8:88" if value.length() <= 4 else "88:88"
	HudStyle.qtext(_tq, f, Vector2(0, y + 16.0), ghost, 15, Color(1, 1, 1, 0.07), HORIZONTAL_ALIGNMENT_RIGHT, right, false)
	HudStyle.qtext(_tq, f, Vector2(0, y + 16.0), value, 15, col, HORIZONTAL_ALIGNMENT_RIGHT, right)
	if y > 0.0:
		draw_line(Vector2(8.0, y + 0.5), Vector2(HudLayout.CLOCKS.x - 8.0, y + 0.5), Color(KitPalette.GOLD, 0.16), 1.0)


## Route progress = a strip of asphalt with a dashed centre line; the part already driven lights up in cyan LED.
func _progress(y: float) -> void:
	var me: TruckSim = sim.trucks[player]
	var len_px: float = BAR_X1 - BAR_X0
	draw_rect(Rect2(BAR_X0, y - 2.2, len_px, 4.4), Color(0.03, 0.035, 0.05, 0.9))
	draw_rect(Rect2(BAR_X0, y - 2.2, len_px, 4.4), Color(KitPalette.STEEL, 0.5), false, 1.0)
	for k in 12:                                      # dashed centre line
		draw_line(Vector2(BAR_X0 + 2.0 + len_px * k / 12.0, y), Vector2(BAR_X0 + 2.0 + len_px * (k + 0.5) / 12.0, y), Color(1, 1, 1, 0.25), 0.8)
	var f_me: float = _frac(me.z)
	if f_me > 0.0:
		draw_rect(Rect2(BAR_X0 + 0.5, y - 1.4, (len_px - 1.0) * f_me, 2.8), Color(KitPalette.CYAN, 0.85))
		draw_rect(Rect2(BAR_X0 + 0.5, y - 1.4, (len_px - 1.0) * f_me, 1.0), Color(1, 1, 1, 0.4))
	for k in 5:                                       # quarter ticks
		draw_line(Vector2(BAR_X0 + len_px * k / 4.0, y + 2.2), Vector2(BAR_X0 + len_px * k / 4.0, y + 4.4), Color(KitPalette.GOLD, 0.5), 1.0)
	HudIcons.draw(self, "flag", Vector2(BAR_X1 + 7.0, y - 1.5), 5.0, Color.WHITE)
	var order: Array[int] = []                        # others first, the player on top
	for k in sim.trucks.size():
		if k != player:
			order.append(k)
	order.append(player)
	for k in order:
		var col: Color = HudStyle.PINK if k == player else (HudStyle.GOLD if k == rival else Color("#9cc8ff"))
		_marker(Vector2(BAR_X0 + len_px * _frac(sim.trucks[k].z), y), k + 1, col, k == player)


func _frac(z: float) -> float:
	return clampf(z / maxf(sim.finish_z, 1.0), 0.0, 1.0)


## Numbered marker: the player's sits ABOVE the bar pointing down, the others BELOW pointing up, so a rival right
## beside you is never hidden.
func _marker(at: Vector2, n: int, col: Color, me: bool) -> void:
	var r: float = 4.6 if me else 4.0
	var dir: float = -1.0 if me else 1.0              # -1 = above the bar
	var c: Vector2 = at + Vector2(0, dir * 6.2)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-2.0, -dir * 2.5), c + Vector2(2.0, -dir * 2.5), at + Vector2(0, -dir * 0.6)]), col)
	draw_circle(c + Vector2(0.4, 0.6), r, Color(0, 0, 0, 0.5))
	draw_circle(c, r, col)
	draw_arc(c, r, 0.0, TAU, 14, Color(1, 1, 1, 0.8 if me else 0.4), 0.8)
	HudStyle.qtext(_tq, HudStyle.heading(), c + Vector2(-5.0, 2.6), str(n), 7, Color(0.05, 0.05, 0.1), HORIZONTAL_ALIGNMENT_CENTER, 10.0)


func _footer(y: float) -> void:
	var me: TruckSim = sim.trucks[player]
	var remaining: float = maxf(sim.finish_z - me.z, 0.0)
	HudIcons.draw(self, "pin", Vector2(11.0, y - 2.0), 4.0, Color(KitPalette.GOLD, 0.9))
	var km: String = ("%.1f km" % (remaining / 1000.0)).replace(".", ",")
	HudStyle.qtext(_tq, HudStyle.heading(), Vector2(18.0, y + 1.0), km, 11, Color.WHITE)
	if rival >= 0 and rival < sim.trucks.size() and rival != player:
		var gap_m: float = sim.trucks[rival].z - me.z
		var txt: String = "%s %s%d m" % [Tr.t("hud.rival"), "+" if gap_m >= 0.0 else "-", int(absf(gap_m))]
		HudStyle.qtext(_tq, HudStyle.heading(), Vector2(0, y + 1.0), txt, 10, HudStyle.GOLD if gap_m >= 0.0 else HudStyle.OK_COL,
				HORIZONTAL_ALIGNMENT_RIGHT, HudLayout.CLOCKS.x - 7.0)
