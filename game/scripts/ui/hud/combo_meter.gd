class_name ComboMeter
extends Control
## T-308 etapa 2 (A1): the style combo on the race HUD (HUD units, scaled by RaceHud like the other pieces): "COMBO"
## and a gold "x12" that pops on every gain, the reason under it ("+3 RENTE!", "TÚNEL x2") fading out, and red
## "COMBO PERDIDO" when a hit breaks the chain. At x5, x10, x15... a gold flare bursts around the number (rays + a
## flickering "x10!" like a tired neon tube). T-309: no Japanese script in the UI.
## Only reads the combo events (StyleCombo, offline or from the server); draws with fixed font sizes (scale = node).

const SIZE := Vector2(104, 44)
const POP_S: float = 0.25
const LABEL_S: float = 1.4
const BREAK_S: float = 1.3
const SEAL_S: float = 0.9
const RAYS: int = 12

var value: int = 0
var last_gain: int = 0
var why: String = ""
var tunnel: bool = false
var very: bool = false
var flare_value: int = 0
var _pop: float = 0.0
var _label_t: float = 0.0
var _break_t: float = 0.0
var _broken_value: int = 0
var _seal_t: float = 0.0
var milestones: int = 0                  # tests


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = SIZE
	size = SIZE


## A "combo" event of this player. Returns the milestone reached (0 = none) so the scene can vibrate / play sounds.
func on_combo(e: Dictionary) -> int:
	var before: int = value
	value = int(e.get("value", 0))
	last_gain = int(e.get("gain", 0))
	why = String(e.get("why", ""))
	tunnel = bool(e.get("tunnel", false))
	very = bool(e.get("very", false))
	_pop = POP_S
	_label_t = LABEL_S
	_break_t = 0.0
	var m: int = StyleCombo.milestone(before, value)
	if m > 0:
		milestones += 1
		flare_value = m
		_seal_t = SEAL_S
	queue_redraw()
	return m


func on_break(e: Dictionary) -> void:
	_broken_value = int(e.get("value", value))
	value = 0
	_break_t = BREAK_S
	_label_t = 0.0
	queue_redraw()


## Text of the reason line (pure, tests).
static func reason_text(why_: String, gain: int, very_: bool, tunnel_: bool) -> String:
	var key: String = "hud.combo_" + ("very" if very_ else why_)
	var t: String = "+%d %s" % [gain, Tr.t(key)]
	if tunnel_:
		t += " · " + Tr.t("hud.combo_tunnel")
	return t


func _process(delta: float) -> void:
	var busy: bool = _pop > 0.0 or _label_t > 0.0 or _break_t > 0.0 or _seal_t > 0.0
	_pop = maxf(_pop - delta, 0.0)
	_label_t = maxf(_label_t - delta, 0.0)
	_break_t = maxf(_break_t - delta, 0.0)
	_seal_t = maxf(_seal_t - delta, 0.0)
	if busy:
		queue_redraw()


func _draw() -> void:
	if value <= 0 and _break_t <= 0.0:
		return
	if _break_t > 0.0:
		var a: float = clampf(_break_t / BREAK_S, 0.0, 1.0)
		HudStyle.panel(self, Rect2(Vector2.ZERO, Vector2(SIZE.x, 30)), Color(HudStyle.BAD_COL, a))
		HudStyle.lbl(self, Vector2(6, 11), Tr.t("hud.combo").to_upper(), 7, Color(1, 1, 1, 0.5 * a))
		HudStyle.num(self, Vector2(6, 26), Tr.t("hud.combo_break"), 13, Color(HudStyle.BAD_COL, a))
		HudStyle.lbl(self, Vector2(SIZE.x - 26, 11), "x%d" % _broken_value, 7, Color(1, 1, 1, 0.5 * a))
		return
	HudStyle.panel(self, Rect2(Vector2.ZERO, Vector2(SIZE.x, 30)), HudStyle.GOLD)
	HudStyle.lbl(self, Vector2(6, 11), Tr.t("hud.combo").to_upper(), 7, HudStyle.PINK)
	var p: float = _pop / POP_S
	var sc: float = 1.0 + 0.35 * p * p
	var txt: String = "x%d" % value
	var px: int = 20
	var w: float = HudStyle.text_width(txt, px)
	var origin := Vector2(SIZE.x - 8.0 - w * 0.5, 23.0)
	if _seal_t > 0.0:
		_draw_flare(origin)
	draw_set_transform(origin, 0.0, Vector2(sc, sc))
	var col: Color = HudStyle.GOLD.lerp(Color.WHITE, 0.6 * p)
	HudStyle.num(self, Vector2(-w * 0.5, 0.0), txt, px, col)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if _label_t > 0.0:
		var a2: float = clampf(_label_t / 0.4, 0.0, 1.0)
		var c2: Color = (HudStyle.PINK if why in ["close", "boss"] or very else HudStyle.CYAN)
		HudStyle.num(self, Vector2(2, 41), reason_text(why, last_gain, very, tunnel), 9, Color(c2, a2))


## Milestone flare: gold rays growing out of the number and "x10!" flickering on for a moment.
func _draw_flare(c: Vector2) -> void:
	var k: float = 1.0 - _seal_t / SEAL_S
	var a: float = clampf(_seal_t / (SEAL_S * 0.5), 0.0, 1.0)
	for i in RAYS:
		var ang: float = TAU * float(i) / float(RAYS) + k * 0.6
		var r0: float = 10.0 + 16.0 * k
		var r1: float = r0 + 8.0 + 10.0 * (1.0 - k)
		var d := Vector2(cos(ang), sin(ang) * 0.6)
		draw_line(c + d * r0, c + d * r1, Color(HudStyle.GOLD, 0.8 * a), 1.5)
	var on: bool = k > 0.3 or int(k * 40.0) % 3 != 0          # tired-neon flicker while it lights up
	if on:
		var t: String = "x%d!" % flare_value
		var w: float = HudStyle.text_width(t, 14)
		HudStyle.num(self, Vector2(c.x - w * 0.5, -4.0), t, 14, Color(1.0, 0.95, 0.75, a))
