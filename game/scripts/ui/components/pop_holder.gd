class_name PopHolder
extends Control
## T-310: wraps one Control so it can be animated inside a Container (a Container resets the scale and position of
## its own children; this holder takes the child's minimum size and places the child by hand).
## `set_k(k)`: 0 = hidden, 1 = in place. Modes: "impact" (falls from big with a small overshoot), "slide" (comes
## from the left), "slide_r" (comes from the right), "fade" (alpha only), "drop" (T-328: a hung plate that falls from
## above and swings a little on its top edge before it stops, the result panel).

var child: Control
var mode: String = "impact"
var k: float = 1.0


static func wrap(c: Control, mode_: String = "impact") -> PopHolder:
	var h := PopHolder.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.child = c
	h.mode = mode_
	h.add_child(c)
	c.minimum_size_changed.connect(h._fit)
	h.resized.connect(h._place)
	h._fit()
	return h


func _fit() -> void:
	if child != null:
		custom_minimum_size = child.get_combined_minimum_size()
		_place()


func _place() -> void:
	if child == null:
		return
	child.size = size
	child.pivot_offset = size * Vector2(0.0 if mode == "slide" else 0.5, 0.0 if mode == "drop" else 0.5)
	set_k(k)


func set_k(v: float) -> void:
	k = clampf(v, 0.0, 1.0)
	if child == null:
		return
	child.visible = k > 0.0
	var e: float = 1.0 - pow(1.0 - k, 3.0)
	match mode:
		"impact":
			var s: float = lerpf(1.6, 0.96, k / 0.7) if k < 0.7 else lerpf(0.96, 1.0, (k - 0.7) / 0.3)
			child.scale = Vector2(s, s)
			child.position = Vector2.ZERO
			child.modulate.a = clampf(k / 0.3, 0.0, 1.0)
		"drop":
			var fall: float = clampf(k / 0.55, 0.0, 1.0)
			var f: float = fall * fall                           # falls (accelerating) ...
			var swing: float = clampf((k - 0.55) / 0.45, 0.0, 1.0)
			child.scale = Vector2.ONE
			child.position = Vector2(0.0, -70.0 * (1.0 - f))
			child.rotation = 0.035 * sin(swing * PI * 2.5) * (1.0 - swing) if swing > 0.0 and k < 1.0 else 0.0   # ... and swings
			child.modulate.a = clampf(k / 0.25, 0.0, 1.0)
		"slide", "slide_r":
			child.rotation = 0.0
			child.scale = Vector2.ONE
			child.position = Vector2((40.0 if mode == "slide_r" else -24.0) * (1.0 - e), 0.0)
			child.modulate.a = e
		_:
			child.scale = Vector2.ONE
			child.position = Vector2.ZERO
			child.modulate.a = e
