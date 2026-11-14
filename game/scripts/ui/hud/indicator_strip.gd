class_name IndicatorStrip
extends Control
## T-202: the row beside the gauge: two GREEN turn arrows that blink with the lane signal (1st tap turns the signal
## on, 2nd changes lane: TruckSim.signal_dir, same rhythm as the truck lamps and the relay tick: SignalBlink) and, in
## between, the lamps: headlights, hazard, horn, brake. Under them, the 5 lane dots (current lane white; a lane closed
## ahead turns red). Local size HudLayout.STRIP, scaled as a whole. Only reads values.

const BOX_H: float = 13.0
const LAMP_W: float = 14.5
const HEAD_COL := Color("#7fd6ff")

var signal_dir: int = 0
var headlights: bool = false
var hazard: bool = false
var horn: bool = false
var brake_hard: bool = false
var brake_held: bool = false
var lane: int = Lanes.CENTER
var blocked: Array[bool] = [false, false, false, false, false]   # lane closed ahead (Lanes indices)
var amber: float = 0.0
var _blink := SignalBlink.new()
var _hazard_blink := SignalBlink.new()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = HudLayout.STRIP


func _process(_delta: float) -> void:
	_blink.update(signal_dir, SignalBlink.now())
	_hazard_blink.update(2 if hazard else 0, SignalBlink.now())
	queue_redraw()


## Is the arrow of `side` (-1/+1) lit right now (tests)?
func arrow_lit(side: int) -> bool:
	return signal_dir == side and _blink.lit


func _draw() -> void:
	_arrow(Rect2(0, 0, 16, BOX_H), -1)
	_arrow(Rect2(HudLayout.STRIP.x - 16.0, 0, 16, BOX_H), 1)
	var x0: float = 19.0
	for i in 4:
		var r := Rect2(x0 + i * (LAMP_W + 1.0), 0, LAMP_W, BOX_H)
		var c: Vector2 = r.get_center() + Vector2(0, -0.6)
		match i:
			0:
				_lamp(r, c, "headlight", headlights, HEAD_COL)
			1:
				_lamp(r, c, "hazard", hazard and _hazard_blink.lit, HudStyle.BAD_COL)
			2:
				_lamp(r, c, "horn", horn, HudStyle.GOLD)
			3:
				_brake(r, c)
	_lane_dots(Vector2(HudLayout.STRIP.x * 0.5, 19.5))


## T-410: every lamp is a cut-corner glass cell + a detailed icon (HudIcons); lit = icon in colour, glow, LED line under it.
func _lamp(r: Rect2, c: Vector2, id: String, on: bool, col: Color) -> void:
	HudFrame.cell(self, r, col, on)
	if on:
		HudStyle.glow(self, c, 4.0, col)
	HudIcons.draw(self, id, c, 4.6, col if on else HudStyle.LAMP_OFF, on)


func _arrow(r: Rect2, side: int) -> void:
	var on: bool = signal_dir == side
	var lit: bool = on and _blink.lit
	var col: Color = HudStyle.ARROW_ON if lit else (Color(HudStyle.ARROW_ON, 0.35) if on else HudStyle.ARROW_OFF)
	HudFrame.cell(self, r, HudStyle.ARROW_ON, lit)
	var c: Vector2 = r.get_center() + Vector2(0, -0.5)
	if lit:
		HudStyle.glow(self, c, 5.0, col)
	HudIcons.draw(self, "left" if side < 0 else "right", c, 5.4, col, lit)


## Brake: the disc icon (hard braking = bright red + glow, brake held = dim red).
func _brake(r: Rect2, c: Vector2) -> void:
	var col: Color = HudStyle.BAD_COL if brake_hard else (Color(HudStyle.BAD_COL, 0.6) if brake_held else HudStyle.LAMP_OFF)
	HudFrame.cell(self, r, HudStyle.BAD_COL, brake_hard or brake_held)
	if brake_hard:
		HudStyle.glow(self, c, 4.0, col)
	HudIcons.draw(self, "brake", c, 4.6, col, brake_hard or brake_held)


func _lane_dots(c: Vector2) -> void:
	for i in 5:
		var p: Vector2 = c + Vector2((i - 2) * 8.0, 0)
		var road: bool = Lanes.is_road_lane(i)
		var cur: bool = i == lane
		var col: Color = Color(1, 1, 1, 0.28 if road else 0.14)
		if i < blocked.size() and blocked[i]:
			col = Color(HudStyle.BAD_COL, 0.9)
		if cur:
			col = Color.WHITE if not (i < blocked.size() and blocked[i]) else HudStyle.BAD_COL
		draw_circle(p, 2.3 if cur else (1.6 if road else 1.1), col)
