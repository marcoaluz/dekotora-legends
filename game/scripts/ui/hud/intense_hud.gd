class_name IntenseHud
extends Control
## T-606 (switch corrida_intensa; docs/CORRIDA_E_CHEFES.md 5): two small HUD signs, drawn (no art), child of RaceHud
## (HUD units, the 480x270-style layer):
##  - PRESSURE: an arc at the bottom right corner of the rear mirror. Red fills when a truck is less than 15 m behind
##    you in your lane or the next one for more than 1.5 s; orange when YOU are glued to one ahead the same way.
##    Both empty by themselves when it stops.
##  - SLIPSTREAM: a wind sign to the left of the speedometer while the physics slipstream is on (TruckSim.draft).
## Reads the simulation only. step() is the testable part (no drawing). Prints: --intense-demo holds both arcs and the
## sign lit.

const NEAR_M: float = 15.0
const HOLD_S: float = 1.5
const LANE_X: float = 0.75                 # own lane or the next one (lanes are 0.5 apart)
const FILL_S: float = 0.6                  # seconds to fill / empty an arc
const DRAFT_ON: float = 0.25
const RED := Color("#ff3b30")
const ORANGE := Color("#ff9f1a")
const WIND := Color("#9fe8ff")

var hud: Control                           # RaceHud (mirror, gauge)
var red: float = 0.0                       # 0..1 fill of each arc
var orange: float = 0.0
var draft: float = 0.0
var _behind_t: float = 0.0
var _glued_t: float = 0.0


func _init() -> void:
	name = "IntenseHud"
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func step(sim: RaceSim, player: int, dt: float) -> void:
	if "--intense-demo" in OS.get_cmdline_user_args():
		red = 1.0
		orange = 0.6
		draft = 1.0
		queue_redraw()
		return
	var me: TruckSim = sim.trucks[player]
	var behind: bool = false
	var glued: bool = false
	for k in sim.trucks.size():
		if k == player:
			continue
		var o: TruckSim = sim.trucks[k]
		if absf(o.x - me.x) > LANE_X or o.finish_time >= 0.0:
			continue
		var d: float = me.z - o.z                    # + = he is behind
		if d > 0.0 and d - o.length < NEAR_M:
			behind = true
		elif d < 0.0 and -d - me.length < NEAR_M:
			glued = true
	_behind_t = _behind_t + dt if behind else 0.0
	_glued_t = _glued_t + dt if glued else 0.0
	red = move_toward(red, 1.0 if _behind_t > HOLD_S else 0.0, dt / FILL_S)
	orange = move_toward(orange, 1.0 if _glued_t > HOLD_S else 0.0, dt / FILL_S)
	var nd: float = clampf((me.draft - DRAFT_ON * 0.5) / (1.0 - DRAFT_ON * 0.5), 0.0, 1.0) if me.draft >= DRAFT_ON * 0.5 else 0.0
	if not is_equal_approx(nd, draft) or red > 0.0 or orange > 0.0:
		queue_redraw()
	draft = nd


func _draw() -> void:
	if hud == null:
		return
	var m: Control = hud.get("mirror") as Control
	var corner: Vector2
	if m != null and m.visible:
		corner = m.position + RearMirror.RECT_SIZE + Vector2(-1, -1)   # the arcs go right/down, outside the glass
	else:
		corner = Vector2(hud.size.x * 0.5 + 40.0, 30.0)
	if red > 0.01:
		_arc(corner, 9.0, red, RED)
	if orange > 0.01:
		_arc(corner, 5.5, orange, ORANGE)
	var g: Control = hud.get("gauge") as Control
	if draft > 0.01 and g != null:
		var s: float = g.scale.x
		var at: Vector2 = g.position + Vector2(-17.0, SpeedGauge.R * s * 0.55)
		var a: float = 0.35 + 0.65 * draft
		for i in 3:                                  # three wind streaks, the middle one longer
			var y: float = at.y + float(i) * 4.0
			var w: float = 12.0 if i == 1 else 8.0
			draw_line(Vector2(at.x + 12.0 - w, y), Vector2(at.x + 12.0, y), Color(WIND, a), 1.5, true)
		draw_arc(Vector2(at.x + 12.0, at.y + 2.0), 2.0, -PI * 0.5, PI * 0.5, 6, Color(WIND, a), 1.2, true)


func _arc(c: Vector2, r: float, fill: float, col: Color) -> void:
	draw_arc(c, r, 0.0, PI * 0.5, 12, Color(0, 0, 0, 0.45), 3.0, true)          # track (quarter circle, right/down)
	draw_arc(c, r, PI * 0.5, PI * 0.5 - PI * 0.5 * fill, 12, col, 2.2, true)
