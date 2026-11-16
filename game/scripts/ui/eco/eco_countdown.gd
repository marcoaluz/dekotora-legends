class_name EcoCountdown
extends Label
## T-434: a label that counts down to an instant of the economy's clock (repair shop job, next fuel unit), once per
## second. At zero it says the ready text and emits `done` (the garage refreshes: the part is back on the truck).

signal done

var gs: Node = null
var ready_at: int = 0
var fmt_key: String = "eco.in_shop"          # "%s" = the time left
var done_key: String = "eco.shop_ready"
var _acc: float = 1.0
var _fired: bool = false


static func make(g: Node, at: int, key: String = "eco.in_shop", size: int = 13, col: Color = Color.WHITE) -> EcoCountdown:
	var l := EcoCountdown.new()
	l.gs = g
	l.ready_at = at
	l.fmt_key = key
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_font_override("font", KitPalette.mono())
	l._tick()
	return l


func _process(delta: float) -> void:
	_acc += delta
	if _acc >= 1.0:
		_acc = 0.0
		_tick()


func _tick() -> void:
	if gs == null:
		return
	var left: int = ready_at - EcoGame.now(gs)
	if left > 0:
		text = Tr.t(fmt_key, [EcoGame.wait_text(left)])
		return
	text = Tr.t(done_key)
	if not _fired:
		_fired = true
		done.emit()
