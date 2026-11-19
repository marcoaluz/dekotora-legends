class_name VoiceWave
extends Control
## T-484: the icon of a voice card: a speaker with 3 sound waves, drawn by code (no image). Idle = steel waves (gold
## speaker when the voice is the chosen one); playing = the waves light up in LED amber one after the other, for the
## length of the sample. "Reduzir efeitos da interface" = all 3 lit while playing, no movement. Processes only while
## playing.

var chosen: bool = false
var _left: float = 0.0                         # seconds of sample still playing
var _t: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(_left > 0.0)


func play_for(secs: float) -> void:
	_left = maxf(secs, 0.0)
	_t = 0.0
	set_process(_left > 0.0)
	queue_redraw()


func playing() -> bool:
	return _left > 0.0


func _process(delta: float) -> void:
	_left -= delta
	_t += delta
	if _left <= 0.0:
		_left = 0.0
		set_process(false)
	queue_redraw()


## How lit wave `i` (0 = the small one) is now: 0..1.
func lit(i: int) -> float:
	if _left <= 0.0:
		return 0.0
	if KitPalette.reduced_fx():
		return 1.0
	var phase: float = fmod(_t * 3.2, 1.6) - float(i) * 0.33
	return clampf(1.0 - absf(phase - 0.35) * 2.2, 0.15, 1.0)


func _draw() -> void:
	var s: float = minf(size.x, size.y)
	var o := Vector2((size.x - s) * 0.5, (size.y - s) * 0.5)
	var u: float = s / 24.0
	var body: Color = KitPalette.GOLD if chosen else KitPalette.CHROME.darkened(0.15)
	var cone := PackedVector2Array([o + Vector2(2, 9) * u, o + Vector2(6, 9) * u, o + Vector2(11, 4) * u,
			o + Vector2(11, 20) * u, o + Vector2(6, 15) * u, o + Vector2(2, 15) * u])
	draw_colored_polygon(cone, Color(0, 0, 0, 0.45))                         # shadow (light comes from above)
	var lifted := PackedVector2Array()
	for p in cone:
		lifted.append(p - Vector2(0, 1))
	draw_colored_polygon(lifted, body)
	var c: Vector2 = o + Vector2(11.5, 12) * u
	for i in 3:
		var r: float = (4.0 + float(i) * 3.6) * u
		var k: float = lit(i)
		var col: Color = Color(KitPalette.STEEL, 0.55).lerp(KitPalette.LED_AMBER, k)
		if k > 0.6:
			draw_arc(c, r, -0.85, 0.85, 12, Color(KitPalette.LED_AMBER, 0.25 * k), 4.0 * u, true)   # glow
		draw_arc(c, r, -0.85, 0.85, 12, col, maxf(1.6 * u, 1.5), true)
