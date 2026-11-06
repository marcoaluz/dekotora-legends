class_name StatusLed
extends Control
## T-328 kit: one round panel LED in a chrome bezel: OK (green), WARN (amber), BAD (red) or OFF (dark lens). `breathe`
## makes a lit LED pulse slowly (off with "Reduzir efeitos"); `set_on(k)` animates it switching on (k 0..1).

enum State { OFF, OK, WARN, BAD }

@export var state: State = State.OK:
	set(v):
		state = v
		queue_redraw()
@export var radius: float = 5.0
@export var breathe: bool = false:
	set(v):
		breathe = v
		set_process(v)

var on_k: float = 1.0
var _t: float = 0.0


static func make(s: State, r: float = 5.0) -> StatusLed:
	var l := StatusLed.new()
	l.state = s
	l.radius = r
	l.custom_minimum_size = Vector2(r, r) * 2.0 + Vector2(6, 6)
	return l


static func for_pct(pct: float) -> State:
	return State.OK if pct >= 80.0 else (State.WARN if pct >= 50.0 else State.BAD)


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(16, 16)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER


func _ready() -> void:
	set_process(breathe)


func colour() -> Color:
	match state:
		State.OK:
			return KitPalette.LED_GREEN
		State.WARN:
			return KitPalette.LED_AMBER
		State.BAD:
			return KitPalette.LED_RED
	return Color(0.2, 0.22, 0.25)


func set_on(k: float) -> void:
	if absf(k - on_k) > 0.001:
		on_k = clampf(k, 0.0, 1.0)
		queue_redraw()


func _process(delta: float) -> void:
	if breathe and state != State.OFF and not KitPalette.reduced_fx():
		_t += delta
		queue_redraw()


func _draw() -> void:
	var c: Vector2 = size * 0.5
	var lit: float = on_k * (1.0 if state != State.OFF else 0.0)
	if breathe and not KitPalette.reduced_fx():
		lit *= 0.8 + 0.2 * sin(_t * 2.4)
	var col: Color = colour()
	draw_circle(c, radius + 2.2, KitPalette.STEEL.darkened(0.3), true, -1.0, true)          # chrome bezel
	draw_arc(c, radius + 1.6, PI * 1.1, PI * 1.9, 10, Color(1, 1, 1, 0.5), 1.0, true)
	if lit > 0.0:
		draw_circle(c, radius + 4.5, Color(col, 0.12 * lit), true, -1.0, true)               # halo
	draw_circle(c, radius, Color(0.06, 0.06, 0.08).lerp(col, 0.25 + 0.75 * lit), true, -1.0, true)
	draw_circle(c + Vector2(0, radius * 0.15), radius * 0.6, Color(col.lerp(Color.WHITE, 0.35), 0.6 * lit), true, -1.0, true)
	draw_circle(c - Vector2(radius * 0.35, radius * 0.4), radius * 0.28, Color(1, 1, 1, 0.35 + 0.4 * lit), true, -1.0, true)
